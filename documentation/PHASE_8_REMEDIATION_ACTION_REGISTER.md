# Phase 8 Remediation Action Register

Coordination register only; these rows reuse existing IDs and do not create official blocker IDs, change gates, or authorize technical work.

| Existing reference | Action | Responsible category | Dependency / required evidence | Approval or review | Current status |
|---|---|---|---|---|---|
| TD-16 / PREQ-DES-001 | Prepare bounded staged schema review package from recorded decisions and explicitly unresolved details. | Documentation / architecture evidence provider | Q-ODR and 8B conceptual baseline; package with traceable review scope. | Architecture and Owner disposition. | NOT APPROVED; documentation work pending. |
| TD17-01 / Q-ODR-016 | Obtain sanitized, dated, target-bound environment confirmation. | Recorded custodian / environment operator | Authorized evidence route and target scope. | Authorized acceptance; custodian appointment is not acceptance. | PENDING. |
| TD-17 / PREQ-ENV-005 | Assemble remaining migration authority and environment/operations approval evidence. | Owner, database/operations providers | TD-16 package and TD17-01 evidence. | Existing TD-17 authority. | PARTIAL APPROVALS ONLY. |
| PREQ-OPS-001–005 | Document migration toolchain/runbook/rollback, backup/restore, integrity, monitoring and incident ownership; later obtain authorized operational evidence. | Database/operations evidence providers | Approved scope/environment; actual operations only if separately authorized. | Owner and qualified specialist as applicable. | PLAN_ONLY / NOT FOUND as detailed in Paket 1C. |
| CR-01–08, CR-11–12; PREQ-SEC | Retain deferred auth boundary; assemble only evidence permitted by existing gate scope; map source/test artifacts without claiming execution. | Security/backend evidence providers | Existing CR criteria and safe scope. | Existing gate authority and appointed reviewer. | OPEN; auth gates BLOCKED. |
| CR-09; G01–G06/G09/G10; PREQ-EVD | Obtain synthetic provenance/isolation, lineage, privacy lifecycle and permitted-data evidence. | Data/release/operations providers | Approved data scope, sanitized evidence and traceability. | Owner acceptance and specialist review where required. | OPEN / NOT MET / unassessed per source. |
| G06/G07; PREQ-ENV-004, PREQ-SEC | Provide effective secret/config boundary evidence without disclosing values. | Authorized environment/security administrator | Environment confirmation and approved submission path. | Specialist/Owner acceptance per criterion. | PENDING / NOT VERIFIED. |
| Q-ODR-017; G09 | Map actual CSV fields and lineage for only MGR-003/004/005/006/007/010. | Reporting/data evidence provider | Actual available permitted data; no fabricated rows/metrics. | Owner/gate acceptance; specialist review as assigned. | Scope recorded; lineage evidence pending. |
| Q-ODR-020 / PREQ-EVD-004 | Owner selects coverage option and appoints reviewer(s); collect qualification, COI, acceptance and access records. | Owner / appointment authority | Approved scope and safe evidence route. | Owner appointment; reviewer acceptance; specialist independence assessment. | PENDING; no identity. |
| CR-01–12; G01–G10 | Evaluate completed evidence and record dispositions only through existing acceptance authorities. | Owner / gate authority; specialist where required | Each criterion's evidence package. | Explicit recorded acceptance. | OPEN / NOT MET. |
| Phase 8 closure | Conduct formal closure review when dependencies are met and approvals are recorded. | Owner | All applicable gate and evidence outcomes, specialist findings. | Explicit Owner closure approval. | NOT CLOSED. |

## Work boundary

This register does not direct execution of migrations, tests, builds, auth, deployment, or database operations. Any technical evidence collection requiring access or approval remains pending until separately authorized. Implementation remains NOT AUTHORIZED.
