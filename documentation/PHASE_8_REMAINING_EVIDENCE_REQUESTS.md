# Phase 8 Remaining Evidence Requests

**Status:** requests are not evidence; no request is marked sent or fulfilled by this document. Detailed 54-ID request lines remain in `PHASE_8_EVIDENCE_REQUEST_REGISTER.md`.

| Request group / IDs | Evidence still required | Provider category | Acceptance authority | Format / dependency | Owner / specialist? | Status |
|---|---|---|---|---|---|---|
| TD-16; PREQ-DES-001–004; PREQ-EVD-005 | Bounded staged schema package, unresolved-field list, traceable review and formal disposition. | Documentation preparer / architecture evidence provider | Existing Architecture/Owner decision authority | Versioned documents; depends on recorded conceptual decisions. | Owner disposition required; specialist review may be required. | PENDING; TD-16 PROPOSED / NOT APPROVED |
| TD17-01; PREQ-ENV-001–004; G06 | Sanitized target-bound environment identity/separation and effective-configuration evidence; avoid secret values. | Recorded custodian and authorized environment administrator/operator | Authorized Owner/gate reviewer | Signed/dated attestation and sanitized configuration metadata; depends on approved scope. | Custodian/operator confirmation and acceptance required. | PENDING; custodian recorded, environment evidence pending |
| TD-17; PREQ-ENV-005; PREQ-OPS-001–005 | Migration authority/toolchain/runbook, rollback, backup/restore results, integrity and monitoring/incident ownership evidence. | Database/operations custodian or administrator | Existing TD-17 authority / Owner; qualified specialist for technical review | Versioned procedures plus target-bound records; depends on TD-16 and TD17-01. | Owner approval and specialist validation where applicable. | PENDING; partial approvals only |
| CR-01–08, CR-11–12; PREQ-SEC-001–006; G07 | Gate-specific auth/security/audit/access control evidence within authorized scope; do not execute deferred auth. | Security/backend evidence provider | Existing CR/gate authority; specialist for independent assessment | Criterion-indexed source/evidence and authorized results; auth remains deferred/BLOCKED. | Owner/gate acceptance; specialist required for assigned review. | OPEN / blocked as applicable |
| CR-09; G01–06, G08–10; PREQ-EVD-001–003/006; PREQ-OPS-006 | Synthetic-data provenance, isolation, lineage, re-identification, lifecycle, release/config, simulation disclosure and CSV data lineage. | Data/release/operations evidence providers | Owner/gate authority; privacy/security specialist for relevant judgments | Sanitized provenance manifests, attestations, inventories, lineage maps, controlled results; no fabricated records. | Owner acceptance and specialist validation for criteria that require it. | OPEN; gates NOT MET |
| CR-10; PREQ-EVD-002/004; Independent Specialist Validation | Auth/threat assessment evidence only if authorized under existing gate; reviewer qualifications, appointment, acceptance, actual independent findings. | Authorized security provider; Owner-appointed specialist | Owner appoints; existing gate authority accepts | Scoped report with limitations; no auth activation. | Owner decision and independent specialist required. | CR-10 UNASSESSED; specialist PENDING |
| TD-16/TD-17 and G/CR dispositions | Explicit Owner/gate decisions after evidence review; no implicit acceptance. | Owner | Owner / existing designated acceptance authority | Recorded decision with source evidence and scope. | Owner approval required. | PENDING / OPEN / NOT MET |

## Request sequencing

1. Owner confirms bounded evidence scope and any unresolved policy criteria.
2. TD-16 documentation package is prepared; recorded custodian/operator supplies TD17-01 evidence through an approved route.
3. Operations and data/security providers submit sanitized, target-specific evidence after applicable dependencies are authorized.
4. Owner appoints reviewer coverage and records qualifications, COI, appointment, acceptance and evidence access.
5. Reviewers assess only evidence within scope; authorized gate authorities separately record outcomes.

Do not treat this register as evidence of a request being issued, an appointment, access authorization, approval, or gate completion. Do not include secrets, credentials, private keys, tokens, or unnecessary personal information.
