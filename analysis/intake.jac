"""Live regulation intake and candidate-finding analysis.

The endpoints in this module accept only user-selected sources. Nothing here
seeds a finding or silently substitutes demo data.
"""

import os;
import analysis.intake_support as intake_support;
import from fastapi { UploadFile }  # jac:ignore[W1101]
import from jaclang.byllm.lib { Model }


glob analysis_llm: Model = Model(
    model_name=os.getenv("LLM_MODEL", "ollama_chat/qwen3.6")
);


obj RuleSearchResult {
    has title_number: int;
    has section_number: str;
    has citation: str;
    has heading: str;
    has title_name: str;
    has excerpt: str;
    has source_url: str;
}


obj IntakeReceipt {
    has document_id: str;
    has source_kind: str;
    has source_name: str;
    has citation: str;
    has source_url: str;
    has snapshot_date: str;
    has text_sha256: str;
    has character_count: int;
    has page_count: int;
    has chunk_count: int;
}


obj CandidateFinding {
    has title: str;
    has risk_level: str;
    has source_quote: str;
    has source_locator: str;
    has edge_case: str;
    has affected_people: str;
    has failure_mode: str;
    has why_it_matters: str;
    has suggested_test: str;
    has counsel_question: str;
}
sem CandidateFinding.title =
    "A specific, neutral title for one plausible edge-case failure.";
sem CandidateFinding.risk_level =
    "One of HIGH, MEDIUM, or LOW. Rate likelihood and consequence together.";
sem CandidateFinding.source_quote =
    "One short, contiguous, verbatim passage copied from the supplied rule "
    "chunk. Include no preface, summary, quotation marks, ellipsis, or combined passages.";
sem CandidateFinding.source_locator =
    "The section, paragraph, page marker, or other locator visible in the supplied text.";
sem CandidateFinding.edge_case =
    "The uncommon but realistic factual condition that triggers the problem.";
sem CandidateFinding.affected_people =
    "The concrete group of residents, applicants, staff, or regulated parties affected.";
sem CandidateFinding.failure_mode =
    "What the rule, process, or implementation would do incorrectly or fail to decide.";
sem CandidateFinding.why_it_matters =
    "The practical administrative, legal, fiscal, or human consequence.";
sem CandidateFinding.suggested_test =
    "A concise fact pattern or simulation officials can run to verify the risk.";
sem CandidateFinding.counsel_question =
    "A precise question for legislative counsel or the rule owner, not legal advice.";


obj ChunkAnalysis {
    has document_id: str;
    has chunk_index: int;
    has chunk_count: int;
    has model_backend: str;
    has findings: list[CandidateFinding];
}


node IntakeDocument {
    has document_id: str;
    has source_kind: str;
    has source_name: str;
    has citation: str;
    has source_url: str;
    has snapshot_date: str;
    has text: str;
    has text_sha256: str;
    has character_count: int;
    has page_count: int;
    has chunk_count: int;
}

type IntakeValue = str | int;
type IntakePayload = dict[str, IntakeValue];
type SearchRows = list[IntakePayload];


def find_candidate_failures(
    citation: str,
    source_kind: str,
    analysis_focus: str,
    chunk_number: int,
    chunk_count: int,
    rule_text: str,
) -> list[CandidateFinding] by analysis_llm(
    temperature=0.0,
    max_tokens=6000,
    max_output_retries=2,
);
sem find_candidate_failures =
    "Act as a public-sector policy red-team analyst. Inspect only the supplied "
    "rule text for ambiguous boundaries, deadline collisions, missing states, "
    "exception interactions, infeasible administration, and unequal outcomes. "
    "Return only evidence-grounded candidate failures worth human review. "
    "Do not invent facts, law, citations, quotes, or findings. A zero-length "
    "list is correct when this chunk supports no credible issue. This is issue "
    "spotting for officials, not legal advice and not a legal conclusion.";
sem find_candidate_failures.citation =
    "The user-selected source citation or uploaded document name.";
sem find_candidate_failures.source_kind =
    "Whether the user selected an official eCFR section or uploaded a PDF.";
sem find_candidate_failures.analysis_focus =
    "Optional concern supplied by the user. It narrows attention but never replaces the text.";
sem find_candidate_failures.chunk_number =
    "The one-based position of this text chunk in the selected document.";
sem find_candidate_failures.chunk_count =
    "The total number of chunks in the selected document.";
sem find_candidate_failures.rule_text =
    "The exact selected-source text for this chunk. Quotes must come from here.";


def _receipt(document: IntakeDocument) -> IntakeReceipt {
    return IntakeReceipt(
        document_id=document.document_id,
        source_kind=document.source_kind,
        source_name=document.source_name,
        citation=document.citation,
        source_url=document.source_url,
        snapshot_date=document.snapshot_date,
        text_sha256=document.text_sha256,
        character_count=document.character_count,
        page_count=document.page_count,
        chunk_count=document.chunk_count,
    );
}


def _store_document(payload: IntakePayload) -> IntakeReceipt {
    source_text: str = payload["text"] as str;
    chunks: list[str] = intake_support.chunk_text(source_text) as list[str];
    document_id: str = payload["text_sha256"][:16] as str;
    for existing in [root -->][?:IntakeDocument] {
        if existing.document_id == document_id {
            return _receipt(existing);
        }
    }
    created: IntakeDocument = (
        root ++> IntakeDocument(
            document_id=document_id,
            source_kind=payload["source_kind"] as str,
            source_name=payload["source_name"] as str,
            citation=payload["citation"] as str,
            source_url=payload["source_url"] as str,
            snapshot_date=payload["snapshot_date"] as str,
            text=source_text,
            text_sha256=payload["text_sha256"] as str,
            character_count=payload["character_count"] as int,
            page_count=payload["page_count"] as int,
            chunk_count=len(chunks),
        )
    ) as IntakeDocument;
    return _receipt(created);
}


def _find_document(document_id: str) -> IntakeDocument | None {
    for document in [root -->][?:IntakeDocument] {
        if document.document_id == document_id {
            return document;
        }
    }
    return None;
}


def:pub search_ecfr_rules(
    query: str,
    limit: int = 8,
) -> list[RuleSearchResult] {
    rows: SearchRows = intake_support.search_ecfr_rules(
        query,
        limit,
    ) as SearchRows;
    return [
        RuleSearchResult(
            title_number=row["title_number"] as int,
            section_number=row["section_number"] as str,
            citation=row["citation"] as str,
            heading=row["heading"] as str,
            title_name=row["title_name"] as str,
            excerpt=row["excerpt"] as str,
            source_url=row["source_url"] as str,
        )
        for row in rows
    ];
}


def:pub ingest_ecfr_rule(
    title_number: int,
    section_number: str,
) -> IntakeReceipt {
    payload: IntakePayload = intake_support.fetch_ecfr_rule(
        title_number,
        section_number,
    ) as IntakePayload;
    return _store_document(payload);
}


def:pub ingest_pdf(file: UploadFile) -> IntakeReceipt {  # jac:ignore[W1051]
    payload: IntakePayload = intake_support.extract_upload(
        file,  # jac:ignore[W1051]
    ) as IntakePayload;
    return _store_document(payload);
}


def:pub get_intake_document(document_id: str) -> IntakeReceipt {
    document: IntakeDocument | None = _find_document(document_id);
    if document is None {
        raise ValueError("The selected document is not available.");
    }
    return _receipt(document);
}


def:pub analyze_document_chunk(
    document_id: str,
    chunk_index: int,
    analysis_focus: str = "",
) -> ChunkAnalysis {
    document: IntakeDocument | None = _find_document(document_id);
    if document is None {
        raise ValueError("The selected document is not available.");
    }
    chunks: list[str] = intake_support.chunk_text(
        document.text,
    ) as list[str];
    if chunk_index < 0 or chunk_index >= len(chunks) {
        raise ValueError("The requested analysis chunk is out of range.");
    }
    findings: list[CandidateFinding] = find_candidate_failures(
        citation=document.citation,
        source_kind=document.source_kind,
        analysis_focus=analysis_focus,
        chunk_number=chunk_index + 1,
        chunk_count=len(chunks),
        rule_text=chunks[chunk_index],
    );
    grounded_findings: list[CandidateFinding] = [];
    for finding in findings {
        grounded_quote: str = intake_support.ground_source_quote(
            chunks[chunk_index],
            finding.source_quote,
        ) as str;
        if grounded_quote {
            finding.source_quote = grounded_quote;
            grounded_findings.append(finding);
        }
    }
    return ChunkAnalysis(
        document_id=document.document_id,
        chunk_index=chunk_index,
        chunk_count=len(chunks),
        model_backend=os.getenv("LLM_MODEL", "ollama_chat/qwen3.6"),
        findings=grounded_findings,
    );
}
