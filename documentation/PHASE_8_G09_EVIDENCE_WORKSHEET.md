# G09 Evidence Worksheet — Database-to-Manager Report/CSV Lineage

**As of:** 2026-12-16 · **Gate status:** NOT MET · **Evidence position:** NOT ASSESSED; seed subcheck NOT FOUND in scoped audit

## Official acceptance criterion

Seed/source/database to Manager report/API/CSV lineage is traceable; report rows/aggregates are actually available and permitted; Manager stays read-only; no fabricated rows/totals. Source: `PHASE_7D_26_G01_G10_CANONICAL_TRACEABILITY_MATRIX.md` row G09 and 7D-20/24.

## Evidence and gap

- **Found:** schema/migration/client source references, Manager report-page and generic CSV utility references; dedicated seed was not found in inspected source scope. No DB/API/report rows/export were examined.
- **Missing:** seed inventory or authoritative absence statement; authorized non-production data source; field-level source-to-query/API/UI/CSV lineage; actual availability/permission evidence; Manager read-only evidence and sanitized reconciliation.
- **Specific request:** for each approved screen MGR-003/004/005/006/007/010 map report/export field and aggregate to its permitted source, version, query/API and visible/exported field; attach authorized read-only reconciliation results.

**Provider:** Backend/data custodian, Manager engineer/custodian, QA, Data Steward. **Recipient/reviewer:** authorized data/security reviewer and appropriate QA/backend reviewer. **Method/format:** read-only lineage mapping and authorized reconciliation; no Codex DB query, seed execution, or invented rows. Include artifact/version, scope, date and limitations.

**Restrictions:** Manager is read-only; CSV restricted to six approved screens and only actual, available, permitted data; no fabricated rows/totals/metrics; no database access without authority. **Dependencies:** G01/G04; separate data/report access and environment/DB gate. **Completion:** each exported/reported field/aggregate traces to permitted actual data, read-only boundary evidenced, source/version identified and reviewer accepts. **Actual status:** NOT MET.
