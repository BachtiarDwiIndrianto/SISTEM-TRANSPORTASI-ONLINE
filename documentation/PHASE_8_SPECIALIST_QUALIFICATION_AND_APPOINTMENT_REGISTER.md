# Phase 8 Specialist Qualification and Appointment Register

**Project:** OJEK ONLINE
**Purpose:** Define reviewer qualifications, independence checks, and neutral appointment slots for future Phase 8 specialist validation.
**Current status:** Reviewer identity **NOT_IDENTIFIED** · Appointment **PENDING** · Acceptance **PENDING** · Conflict assessment **PENDING** · Actual validation **NOT_STARTED**.

This is a preparation register, not an appointment, request, contract, access grant, or validation record. Placeholder slot labels below are not people or official project IDs. No reviewer has been named, contacted, or represented as willing/available.

## 1. Qualification framework

The Owner appoints reviewer coverage through the existing governance process associated with Q-ODR-020. Each reviewer must provide evidence of competence for the assigned area. A reviewer may cover more than one area only where qualifications and independence are shown for each area. Separate reviewers are appropriate where specialized competence, conflict, or evidence authorship requires separation.

| Competency track | Relevant scope | Qualification evidence to request | Independence / review boundary |
|---|---|---|---|
| Privacy, data protection, synthetic provenance | Q-ODR-011/018/019; CR-08/09; G01–G04/G10; PREQ-SEC-003; lifecycle and re-identification | Relevant privacy/security/data-governance experience; examples or credentials supporting risk assessment, data minimization, synthetic-data provenance, identification/linkage analysis, lifecycle and evidence handling | Must be able to challenge data origin and residual risk; not sole source/author of provenance evidence; cannot identify individuals or receive unneeded raw personal data. |
| Backend, API, authentication, authorization, RBAC | Q-ODR-012/013; CR-01–08/10–12; TD-08/09; R2; PREQ-SEC-004 | Relevant backend/API security, identity/session, authorization/RBAC, secure design and test-evidence review competence | Auth remains deferred/BLOCKED; review does not authorize implementation. Do not treat source/test definitions as execution evidence. Reviewer should not be sole implementer/author of reviewed controls. |
| Database architecture and governance | TD-16/17; 8B design; PREQ-DES; database role/access design; migration, integrity and data-model review | Database architecture/schema governance, migration safety, integrity constraints, data lifecycle and design-review competence | No DDL/migration execution. Physical schema remains gated; reviewer cannot approve on behalf of Owner unless formally delegated in existing governance. |
| Operations, release, environment and secret controls | TD17-01; G05–G08; PREQ-ENV; PREQ-OPS; backup/restore, release provenance, effective configuration and operational evidence | Relevant infrastructure/operations/release security, environment separation, secrets governance, backup/restore and incident-control competence | Must inspect only authorized, scoped evidence; no secret values in report. TD17-01 custodian appointment is not environment acceptance. Reviewer cannot attest facts outside their access or role. |
| Data lineage, reporting, CSV and read-only controls | Q-ODR-017; CR-09/11; G04/G09; Manager R2 scope; PREQ-DES-004/PREQ-OPS-006 | Data lineage/reporting, export controls, source-to-output traceability, role/access review competence | Manager remains read-only; CSV limited to MGR-003/004/005/006/007/010 and actual, available, permitted data. No fabricated data/metrics or unauthorized DB/API/export access. |

The five tracks are a coverage model, not a fixed headcount. The final reviewer count and assignments are **PENDING OWNER** after scope, qualifications, workload, independence and conflict review. If one reviewer lacks a required competency, appoint separate specialists. The Owner/Data Steward/internal Reviewer dual role is not independent validation.

## 2. Independence and conflict criteria

Before appointment acceptance, record evidence for each item. Mark unresolved items PENDING; do not infer independence from job title or seniority.

- Reviewer is a different person from the Owner/Data Steward/internal Reviewer.
- Reviewer is not the sole author, implementer, evidence provider, or approver of the material they assess; any overlap is disclosed and mitigated or the scope is reassigned.
- Reviewer has demonstrated competence for each assigned review area and may request additional specialist coverage.
- Reviewer discloses current/recent financial, employment, reporting-line, authorship, personal, vendor, or other interests that could reasonably affect impartiality.
- Reviewer can report adverse findings, limitations, BLOCKED status, and insufficient evidence without pressure to produce a favorable result.
- Reviewer states evidence access, methods, independence basis, scope boundaries, and limitations. They do not claim coverage beyond what they examined.
- Owner records appointment and scope under the existing governance process. Reviewer acceptance is recorded separately from appointment.
- Evidence access is separately authorized by the source owner and applicable governance; appointment alone is not access permission.

## 3. Neutral appointment slots

`UNASSIGNED-*` values below are neutral placeholders only. They must not be interpreted as a real Reviewer ID or appointment. An actual identity may be entered only from a formal Owner appointment record.

| Reviewer slot | Competency area | Qualifications to verify | Conflict declaration | Independence assessment | Appointment authority | Appointment status | Acceptance status | Proposed scope (not assigned) | Evidence access approval | Review start / end | Review completion |
|---|---|---|---|---|---|---|---|---|---|---|---|
| UNASSIGNED-PRIVACY | Privacy, data protection, synthetic provenance | PENDING | PENDING | PENDING | Owner via existing Q-ODR-020 governance path | PENDING | PENDING | CR-08/09; G01–G04/G10; relevant privacy PREQ | PENDING; source-owner approval required | NOT_STARTED / NOT_STARTED | NOT_STARTED |
| UNASSIGNED-BACKEND | Backend/API/Auth/RBAC | PENDING | PENDING | PENDING | Owner via existing governance path | PENDING | PENDING | CR-01–08/10–12; R2; TD-08/09 documentary/source scope | PENDING; auth scope and any technical execution need separate authority | NOT_STARTED / NOT_STARTED | NOT_STARTED |
| UNASSIGNED-DATABASE | DB architecture/schema/migration governance | PENDING | PENDING | PENDING | Owner via existing governance path | PENDING | PENDING | TD-16/17; PREQ-DES; design/readiness evidence | PENDING; no DDL/database operation | NOT_STARTED / NOT_STARTED | NOT_STARTED |
| UNASSIGNED-OPERATIONS | Operations/release/environment/secrets/backup/restore | PENDING | PENDING | PENDING | Owner via existing governance path | PENDING | PENDING | TD17-01; G05–G08; PREQ-ENV/OPS | PENDING; authorized custodian route only | NOT_STARTED / NOT_STARTED | NOT_STARTED |
| UNASSIGNED-DATA-REPORTING | Data lineage/reporting/CSV/read-only | PENDING | PENDING | PENDING | Owner via existing governance path | PENDING | PENDING | Q-ODR-017; G04/G09; R2 Manager CSV; relevant PREQ | PENDING; no DB/API/export access presumed | NOT_STARTED / NOT_STARTED | NOT_STARTED |

These slots can be combined only after the Owner records competence coverage, independence/COI assessment, and formal assignment. The number of actual reviewers remains **NOT DETERMINED**.

## 4. Conflict-of-interest register

| Reviewer slot | Authorship / implementation overlap | Evidence-provider overlap | Reporting/financial/personal interests | Other conflict / mitigation | Assessment result |
|---|---|---|---|---|---|
| UNASSIGNED-PRIVACY | NOT_ASSESSED | NOT_ASSESSED | NOT_ASSESSED | PENDING | PENDING |
| UNASSIGNED-BACKEND | NOT_ASSESSED | NOT_ASSESSED | NOT_ASSESSED | PENDING | PENDING |
| UNASSIGNED-DATABASE | NOT_ASSESSED | NOT_ASSESSED | NOT_ASSESSED | PENDING | PENDING |
| UNASSIGNED-OPERATIONS | NOT_ASSESSED | NOT_ASSESSED | NOT_ASSESSED | PENDING | PENDING |
| UNASSIGNED-DATA-REPORTING | NOT_ASSESSED | NOT_ASSESSED | NOT_ASSESSED | PENDING | PENDING |

The reviewer must supply the declaration; this table does not assert that a conflict exists or that none exists. Any conflict must be assessed by the Owner before access/review begins. If the conflict cannot be mitigated without impairing independence, change reviewer or narrow/reassign scope.

## 5. Actual appointment state

- Reviewer identity: **NOT_IDENTIFIED**.
- Appointment: **PENDING** under the Q-ODR-020 appointment path; no appointment artifact was found in the inspected current package.
- Acceptance: **PENDING**; no reviewer acceptance record was found.
- Conflict-of-interest assessment: **PENDING**; no reviewer-specific declaration exists.
- Evidence access approval: **PENDING** and separate from appointment; no source-owner access grant is inferred.
- Review start/end: **NOT_STARTED**.
- Actual independent validation: **NOT_STARTED / PENDING**.

Source: `PHASE_8_OWNER_DECISION_RECORD.md` §15 Q-ODR-020; `PHASE_8_OWNER_DECISION_MASTER_REGISTER.md` 8B-DEC-022; `PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md` PREQ-OWN-011/PREQ-EVD-004; `PHASE_7D_24_INDEPENDENT_REVIEW_READINESS_PACKAGE.md` §§1,3,6,8; `PHASE_7D_08C_REVIEWER_RECRUITMENT_AND_READINESS_PACKAGE.md`. These are appointment-process/readiness references, not reviewer identity or acceptance evidence.

## 6. Governance boundary

TD-16 remains PROPOSED / NOT APPROVED; TD-08/09 BLOCKED; TD17-01 PENDING; TD-17 partial approvals only; CR-01–12 OPEN with CR-09/10 UNASSESSED; G01–G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 not closed; technical implementation NOT AUTHORIZED. No Q-ODR decision, including Q-ODR-009 Rating deferred / INACTIVE_MVP, is changed by this register.
