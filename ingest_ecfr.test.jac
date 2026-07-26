glob EMBEDDED_SECTION_XML: str = """
<ECFR>
  <DIV8 N="274a.12" TYPE="SECTION">
    <HEAD>§ 274a.12 Other section.</HEAD>
    <P>Text that must never enter the target artifact.</P>
  </DIV8>
  <DIV8 N="274a.13" TYPE="SECTION">
    <HEAD>§ 274a.13 Application for employment authorization.</HEAD>
    <P>(a) Ordinary clause text <XREF>POST-2022 AMENDMENT <I>87 FR 26651</I></XREF> remains after the cross-reference.</P>
    <P>(b) <I>Ordinary emphasis remains.</I> Federal Register notice remains substantive text.</P>
    <EFFDNOTE>
      <P>LEAKED EFFECTIVE DATE TEXT <CITA>88 FR 99999</CITA></P>
    </EFFDNOTE>
    <CITA>DIRECT AMENDMENT HISTORY 85 FR 38628</CITA>
    <P>(c) Final ordinary clause remains.</P>
  </DIV8>
</ECFR>
""";


glob NAMESPACED_SECTION_XML: str = """
<ecfr:ECFR xmlns:ecfr="urn:ecfr">
  <ecfr:DIV8 N="274a.13" TYPE="SECTION">
    <ecfr:HEAD>§ 274a.13 Namespaced test section.</ecfr:HEAD>
    <ecfr:P>(d) Opening clause <ecfr:XREF>HIDDEN XREF <ecfr:CITA>HIDDEN NESTED CITA</ecfr:CITA></ecfr:XREF> still applies after omitted history.</ecfr:P>
    <ecfr:EFFDNOTE>HIDDEN NOTE <ecfr:XREF>HIDDEN NESTED XREF</ecfr:XREF></ecfr:EFFDNOTE>
    <ecfr:P>(e) Following clause is preserved.</ecfr:P>
  </ecfr:DIV8>
</ecfr:ECFR>
""";


test "forbidden elements and descendants disappear offline" {
    sanitized: SanitizedSection = sanitize_section_xml(
        EMBEDDED_SECTION_XML
    );
    assert sanitized.removal_counts["XREF"] == 1;
    assert sanitized.removal_counts["EFFDNOTE"] == 1;
    assert sanitized.removal_counts["CITA"] == 2;
    assert sanitized.stripped_count == 4;
    assert "<XREF" not in sanitized.sanitized_xml;
    assert "<EFFDNOTE" not in sanitized.sanitized_xml;
    assert "<CITA" not in sanitized.sanitized_xml;
    assert "POST-2022 AMENDMENT" not in sanitized.body;
    assert "87 FR 26651" not in sanitized.body;
    assert "LEAKED EFFECTIVE DATE TEXT" not in sanitized.body;
    assert "88 FR 99999" not in sanitized.body;
    assert "DIRECT AMENDMENT HISTORY" not in sanitized.body;
    assert "85 FR 38628" not in sanitized.body;
}


test "namespaces cannot bypass nested stripping or erase clause tails" {
    sanitized: SanitizedSection = sanitize_section_xml(
        NAMESPACED_SECTION_XML
    );
    assert sanitized.removal_counts["XREF"] == 2;
    assert sanitized.removal_counts["EFFDNOTE"] == 1;
    assert sanitized.removal_counts["CITA"] == 1;
    assert sanitized.stripped_count == 4;
    assert "XREF" not in sanitized.sanitized_xml;
    assert "EFFDNOTE" not in sanitized.sanitized_xml;
    assert "CITA" not in sanitized.sanitized_xml;
    assert "HIDDEN XREF" not in sanitized.body;
    assert "HIDDEN NESTED CITA" not in sanitized.body;
    assert "HIDDEN NOTE" not in sanitized.body;
    assert "HIDDEN NESTED XREF" not in sanitized.body;
    assert "(d) Opening clause still applies after omitted history." in sanitized.body;
    assert "(e) Following clause is preserved." in sanitized.body;
}


test "ordinary clause text and forbidden tails remain offline" {
    sanitized: SanitizedSection = sanitize_section_xml(
        EMBEDDED_SECTION_XML
    );
    assert "§ 274a.13 Application for employment authorization." in sanitized.body;
    assert "(a) Ordinary clause text remains after the cross-reference." in sanitized.body;
    assert "(b) Ordinary emphasis remains." in sanitized.body;
    assert "Federal Register notice remains substantive text." in sanitized.body;
    assert "(c) Final ordinary clause remains." in sanitized.body;
    assert "Other section" not in sanitized.body;
}


test "fixture schema and digest are deterministic offline" {
    fixture: FixtureData = build_fixture(EMBEDDED_SECTION_XML);
    body: str = fixture["body"] as str;
    counts: dict[str, int] = fixture["removal_counts"] as dict[str, int];
    stripped_elements: list[str] =
        fixture["stripped_elements"] as list[str];
    assert fixture["citation"] == CITATION;
    assert fixture["snapshot_date"] == SNAPSHOT_DATE;
    assert fixture["source_url"] == SOURCE_URL;
    assert fixture["ingest_mode"] == "INGESTED";
    assert stripped_elements == ["XREF", "EFFDNOTE", "CITA"];
    assert counts == {"XREF": 1, "EFFDNOTE": 1, "CITA": 2};
    assert fixture["stripped_count"] == 4;
    assert fixture["provenance_note"] == PROVENANCE_NOTE;
    assert fixture["body_sha256"] == sha256(
        body.encode("utf-8")
    ).hexdigest();
}


test "committed EAD fixture is sanitized and historically bounded" {
    fixture_text: str = Path(FIXTURE_PATH).read_text(encoding="utf-8");
    fixture: FixtureData = json.loads(fixture_text) as FixtureData;
    body: str = fixture["body"] as str;
    counts: dict[str, int] = fixture["removal_counts"] as dict[str, int];
    assert fixture["citation"] == "8 CFR 274a.13";
    assert fixture["snapshot_date"] == "2022-01-01";
    assert fixture["source_url"] == SOURCE_URL;
    assert fixture["ingest_mode"] == "INGESTED";
    assert counts == {"XREF": 0, "EFFDNOTE": 0, "CITA": 1};
    assert fixture["stripped_count"] == 1;
    assert fixture["body_sha256"] ==
        "9124bf81a28322ac3e2407a0a0dec9937d0d9d8f2e7b7e52573a2ee340f1f9a0";
    assert fixture["body_sha256"] == sha256(
        body.encode("utf-8")
    ).hexdigest();
    assert body.startswith(
        "§ 274a.13 Application for employment authorization."
    );
    assert "not to exceed 180 days" in body;
    assert "Federal Register notice" in body;
    assert "52 FR 16221" not in body;
    assert "85 FR 38628" not in body;
    assert "as amended at" not in body;
    assert "540 days" not in body;
}
