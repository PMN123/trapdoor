"""Network and document helpers for Trapdoor's live rule intake.

This module contains no sample rules or sample findings. It retrieves current
federal regulations from the public eCFR API and extracts text from PDF files
supplied by the user.
"""

from __future__ import annotations

import hashlib
import html
import json
import re
import subprocess
import time
from datetime import UTC, datetime
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from typing import Any, BinaryIO


ECFR_API = "https://www.ecfr.gov/api"
USER_AGENT = "Trapdoor/0.1 rule-analysis research tool"
MAX_PDF_BYTES = 30 * 1024 * 1024
MAX_CHUNK_CHARS = 18_000
CHUNK_OVERLAP = 1_000


def _get_bytes(
    url: str,
    timeout: int = 75,
    attempts: int = 3,
) -> bytes:
    """Fetch an official eCFR resource with bounded retries."""

    request = urllib.request.Request(
        url,
        headers={
            "Accept": "application/json, application/xml, text/xml",
            "Accept-Encoding": "identity",
            "Connection": "close",
            "User-Agent": USER_AGENT,
        },
    )
    last_error: Exception | None = None
    for attempt in range(attempts):
        try:
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return response.read()
        except (TimeoutError, urllib.error.URLError) as error:
            last_error = error
            if attempt < attempts - 1:
                time.sleep(0.4 * (attempt + 1))
    raise RuntimeError(
        f"Official-source request failed after {attempts} attempts: {last_error}"
    )


def _get_json(url: str) -> dict[str, Any]:
    return json.loads(_get_bytes(url).decode("utf-8"))


def _clean_html(value: Any) -> str:
    if not isinstance(value, str):
        return ""
    without_tags = re.sub(r"<[^>]+>", "", value)
    return " ".join(html.unescape(without_tags).split())


def search_ecfr_rules(query: str, limit: int = 8) -> list[dict[str, Any]]:
    """Search current eCFR sections and return unique, selectable rules."""

    clean_query = query.strip()
    if len(clean_query) < 2:
        return []
    bounded_limit = max(1, min(limit, 12))
    params = urllib.parse.urlencode(
        {
            "query": clean_query,
            "per_page": min(40, bounded_limit * 5),
            "page": 1,
        }
    )
    payload = _get_json(f"{ECFR_API}/search/v1/results?{params}")

    unique: dict[tuple[str, str], dict[str, Any]] = {}
    for row in payload.get("results", []):
        hierarchy = row.get("hierarchy") or {}
        headings = row.get("headings") or {}
        title = str(hierarchy.get("title") or "").strip()
        section = str(hierarchy.get("section") or "").strip()
        if not title or not section:
            continue
        key = (title, section)
        if key in unique:
            continue
        heading = _clean_html(headings.get("section"))
        title_name = _clean_html(headings.get("title"))
        citation = f"{title} CFR {section}"
        unique[key] = {
            "title_number": int(title),
            "section_number": section,
            "citation": citation,
            "heading": heading or citation,
            "title_name": title_name,
            "excerpt": _clean_html(row.get("full_text_excerpt")),
            "source_url": (
                f"https://www.ecfr.gov/current/title-{title}/section-{section}"
            ),
        }
        if len(unique) >= bounded_limit:
            break
    return list(unique.values())


def _title_snapshot(title_number: int) -> str:
    payload = _get_json(f"{ECFR_API}/versioner/v1/titles.json")
    for title in payload.get("titles", []):
        if int(title.get("number", -1)) == title_number:
            snapshot = str(title.get("up_to_date_as_of") or "").strip()
            if snapshot:
                return snapshot
    raise ValueError(f"Title {title_number} is not available from eCFR.")


def _local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1].upper()


def _normalized_text(element: ET.Element) -> str:
    return " ".join("".join(element.itertext()).split())


def fetch_ecfr_rule(title_number: int, section_number: str) -> dict[str, Any]:
    """Retrieve one current eCFR section and normalize it to analysis text."""

    if title_number < 1 or title_number > 50:
        raise ValueError("The CFR title number must be between 1 and 50.")
    section = section_number.strip()
    if not re.fullmatch(r"[0-9A-Za-z.-]+", section):
        raise ValueError("The eCFR section identifier is invalid.")

    snapshot = _title_snapshot(title_number)
    params = urllib.parse.urlencode({"section": section})
    url = (
        f"{ECFR_API}/versioner/v1/full/{snapshot}/title-{title_number}.xml"
        f"?{params}"
    )
    try:
        xml_bytes = _get_bytes(url, timeout=10, attempts=2)
        if not xml_bytes.lstrip().startswith(b"<?xml"):
            raise RuntimeError("eCFR returned a non-XML response.")
        document = ET.fromstring(xml_bytes)
    except (RuntimeError, ET.ParseError):
        return _fetch_govinfo_rule(title_number, section)

    section_node: ET.Element | None = None
    for element in document.iter():
        if (
            _local_name(str(element.tag)) == "DIV8"
            and element.get("TYPE") == "SECTION"
            and element.get("N") == section
        ):
            section_node = element
            break
    if section_node is None:
        raise ValueError(
            f"eCFR returned no section {title_number} CFR {section}."
        )

    lines: list[str] = []
    for child in list(section_node):
        value = _normalized_text(child)
        if value:
            lines.append(value)
    body = "\n".join(lines).strip()
    if not body:
        body = _normalized_text(section_node)
    if not body:
        raise ValueError("The selected eCFR section contained no readable text.")

    citation = f"{title_number} CFR {section}"
    return {
        "source_kind": "ECFR",
        "source_name": citation,
        "citation": citation,
        "source_url": (
            f"https://www.ecfr.gov/current/title-{title_number}"
            f"/section-{section}"
        ),
        "snapshot_date": snapshot,
        "text": body,
        "text_sha256": hashlib.sha256(body.encode("utf-8")).hexdigest(),
        "character_count": len(body),
        "page_count": 0,
    }


def _fetch_govinfo_rule(
    title_number: int,
    section_number: str,
) -> dict[str, Any]:
    """Fall back to the latest official annual CFR XML from GovInfo."""

    section_slug = section_number.replace(".", "-")
    current_year = datetime.now(UTC).year
    # The annual edition is commonly published during, rather than before,
    # its cover year. Try the complete prior edition first, then the current
    # and preceding editions.
    for year in (current_year - 1, current_year, current_year - 2):
        for volume in range(1, 41):
            package = f"CFR-{year}-title{title_number}-vol{volume}"
            url = (
                f"https://www.govinfo.gov/content/pkg/{package}/xml/"
                f"{package}-sec{section_slug}.xml"
            )
            try:
                xml_bytes = _get_bytes(url)
            except RuntimeError:
                continue
            if b"<CFRGRANULE" not in xml_bytes[:500]:
                continue
            try:
                document = ET.fromstring(xml_bytes)
            except ET.ParseError:
                continue
            section_node = document.find("SECTION")
            if section_node is None:
                continue
            lines = [
                _normalized_text(child)
                for child in list(section_node)
                if _normalized_text(child)
            ]
            body = "\n".join(lines).strip()
            if not body:
                continue
            date_node = document.find("./FDSYS/DATE")
            snapshot = (
                (date_node.text or "").strip()
                if date_node is not None
                else str(year)
            )
            citation = f"{title_number} CFR {section_number}"
            return {
                "source_kind": "GOVINFO_CFR",
                "source_name": citation,
                "citation": citation,
                "source_url": url,
                "snapshot_date": snapshot,
                "text": body,
                "text_sha256": hashlib.sha256(
                    body.encode("utf-8")
                ).hexdigest(),
                "character_count": len(body),
                "page_count": 0,
            }
    raise RuntimeError(
        "The selected section could not be retrieved from eCFR or the latest "
        "official annual CFR XML on GovInfo."
    )


def _read_upload(upload: BinaryIO) -> bytes:
    upload.seek(0)
    data = upload.read(MAX_PDF_BYTES + 1)
    if len(data) > MAX_PDF_BYTES:
        raise ValueError("PDFs must be 30 MB or smaller.")
    if not data.startswith(b"%PDF-"):
        raise ValueError("The uploaded file is not a valid PDF.")
    return data


def extract_pdf(upload: BinaryIO, filename: str) -> dict[str, Any]:
    """Extract text from an uploaded PDF using the local pdftotext binary."""

    data = _read_upload(upload)
    try:
        completed = subprocess.run(
            ["pdftotext", "-layout", "-", "-"],
            input=data,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
            timeout=90,
        )
    except FileNotFoundError as error:
        raise RuntimeError(
            "PDF text extraction is unavailable because pdftotext is not installed."
        ) from error
    except subprocess.TimeoutExpired as error:
        raise ValueError("The PDF took too long to extract.") from error

    if completed.returncode != 0:
        detail = completed.stderr.decode("utf-8", errors="replace").strip()
        raise ValueError(f"The PDF could not be read. {detail}".strip())

    raw_text = completed.stdout.decode("utf-8", errors="replace")
    pages = raw_text.split("\f")
    clean_pages = [
        re.sub(r"[ \t]+\n", "\n", page).strip()
        for page in pages
        if page.strip()
    ]
    body = "\n\n".join(
        f"[Page {index}]\n{page}"
        for index, page in enumerate(clean_pages, start=1)
    )
    if len(body) < 80:
        raise ValueError(
            "No usable text was found. This may be a scanned PDF; OCR is not "
            "connected yet."
        )

    safe_name = (filename or "Uploaded rule.pdf").strip()
    return {
        "source_kind": "PDF",
        "source_name": safe_name,
        "citation": safe_name,
        "source_url": "",
        "snapshot_date": "",
        "text": body,
        "text_sha256": hashlib.sha256(body.encode("utf-8")).hexdigest(),
        "character_count": len(body),
        "page_count": len(clean_pages),
    }


def extract_upload(file: Any) -> dict[str, Any]:
    """Bridge the server's UploadFile object into the typed PDF helper."""

    return extract_pdf(
        file.file,
        getattr(file, "filename", "") or "Uploaded rule.pdf",
    )


def chunk_text(text: str) -> list[str]:
    """Split long rule text at paragraph boundaries with small overlap."""

    source = text.strip()
    if not source:
        return []
    if len(source) <= MAX_CHUNK_CHARS:
        return [source]

    chunks: list[str] = []
    cursor = 0
    while cursor < len(source):
        target = min(cursor + MAX_CHUNK_CHARS, len(source))
        if target < len(source):
            paragraph = source.rfind("\n\n", cursor + 6_000, target)
            sentence = source.rfind(". ", cursor + 6_000, target)
            split_at = max(paragraph, sentence + 1 if sentence >= 0 else -1)
            if split_at > cursor:
                target = split_at
        chunk = source[cursor:target].strip()
        if chunk:
            chunks.append(chunk)
        if target >= len(source):
            break
        cursor = max(target - CHUNK_OVERLAP, cursor + 1)
    return chunks


def ground_source_quote(source_text: str, proposed_quote: str) -> str:
    """Return a contiguous source-backed quote or reject the proposed evidence."""

    source_words = " ".join(source_text.split()).split()
    proposed_words = " ".join(proposed_quote.split()).split()
    if not source_words or not proposed_words:
        return ""

    normalized_source = " ".join(source_words)
    normalized_proposed = " ".join(proposed_words).strip("\"'“”‘’")
    if normalized_proposed in normalized_source:
        return normalized_proposed

    # Models occasionally wrap exact fragments in a short explanation. Find
    # the longest contiguous token run shared with the official source and
    # return only those source tokens, never the model's surrounding prose.
    best_start = 0
    best_length = 0
    positions: dict[str, list[int]] = {}
    for index, word in enumerate(source_words):
        positions.setdefault(word.lower(), []).append(index)
    for proposed_index, word in enumerate(proposed_words):
        for source_index in positions.get(word.lower(), []):
            length = 0
            while (
                proposed_index + length < len(proposed_words)
                and source_index + length < len(source_words)
                and proposed_words[proposed_index + length].lower().strip(
                    "\"'“”‘’"
                )
                == source_words[source_index + length].lower().strip(
                    "\"'“”‘’"
                )
            ):
                length += 1
            if length > best_length:
                best_start = source_index
                best_length = length
    if best_length < 7:
        return ""
    grounded = " ".join(source_words[best_start : best_start + best_length])
    return grounded if len(grounded) >= 35 else ""
