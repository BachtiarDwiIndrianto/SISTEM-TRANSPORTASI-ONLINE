# Phase 7D Consolidated CR-01–CR-12 Reconciliation

**Canonical source:** `documentation/PHASE_7D_07D_CROSS_REVIEW_FINDINGS_RECONCILIATION.md`  
**Owner review source:** `documentation/PHASE_7D_13_OWNER_DECISION_RECORD.md` and workbook history  
**Reconciled snapshot:** 2026-12-15

## 1. Source and method

The Phase 7D-07D consolidated reconciliation contains the canonical finding table. No separate canonical file for each CR was found in the documentation filename review. This report preserves its recorded severity and OPEN status; it does not replace the canonical table or make closure decisions. Phase 7D-13 records all canonical statuses OPEN and Owner Review Results separately.

## 2. Finding reconciliation — current snapshot 2026-12-15

| CR | Canonical severity (7D-07D) | Canonical status | Owner Review Result (7D-13) | Latest evidence position | Closure requirements |
|---|---|---|---|---|---|
| CR-01 | Medium | OPEN | CONFIRMED previously; not reassessed/re-decided in 7D-13 | Validator contract mismatch remains in canonical static evidence. D-02 requires both identifiers at registration; verifying one completes registration and leaves the other unverified. | Align authorized contract/spec/implementation so both identifiers are supplied; verify per-identifier state semantics; tests and Security/Backend review against D-02. |
| CR-02 | Medium | OPEN | CONFIRMED | Production OTP digit count remains TBD; a validator range is not an Owner decision. | Preserve TBD or obtain explicit Owner decision; align contract/docs/implementation/tests; specialist review. |
| CR-03 | Medium | OPEN | CONFIRMED | Generic IP/path limiter does not evidence layered identity/account/source OTP controls. | Approved layered control design without invented thresholds; implementation and negative-test evidence after authorization; review. |
| CR-04 | High (conditional on unsafe reuse) | OPEN | CONFIRMED, conditional risk | Revocation callback default and absent persistence leave revocation rejection unproven if reused. | Fail-closed revocation design, persistent/session store evidence, event coverage, tests and specialist recheck. |
| CR-05 | High (design gap) | OPEN | CONFIRMED | Registration-purpose proof and per-identifier verified-state transitions not evidenced. | D-02-aligned state model, authorization, implementation/test evidence and review. |
| CR-06 | High (design gap) | OPEN | CONFIRMED | OTP atomic lifecycle, expiry, attempts, one-time use, invalidation and cooldown not evidenced. | Approved lifecycle/store/concurrency design and implementation/test evidence; preserve D-03. |
| CR-07 | Medium | OPEN | CONFIRMED | JWT helper exists; issuance/refresh/session persistence/device/timeout policy and implementation not established. | Owner-approved session policy, storage/rotation/revocation design, implementation/tests and specialist review. |
| CR-08 | Medium | OPEN | CONFIRMED | Basic redaction exists; auth event schema, access matrix and retention enforcement remain incomplete. | Event taxonomy, redaction, reader/access controls, Owner/privacy retention decision, implementation and review. |
| CR-09 | UNASSESSED | OPEN | NEEDS MORE EVIDENCE; remains UNASSESSED/OPEN | 7D-23 rechecked path/size metadata only: G01/G02 UNVERIFIED; G03 NOT ASSESSED; G04 source-only partial; G05/G06 NOT ASSESSED; G07 BLOCKED; G08 source-only partial; G09 NOT ASSESSED/seed NOT FOUND in inspected scope; G10 NOT FOUND. No acceptance criterion became VERIFIED. | Meet G01–G10 acceptance criteria with provenance, identifier/re-identification, cross-entity, artifact/runtime/secrets/provider, DB/report/CSV and lifecycle evidence; competent independent review; formal Owner reassessment. |
| CR-10 | UNASSESSED | OPEN | NEEDS MORE EVIDENCE; remains UNASSESSED/OPEN | Argon2id is conceptual only; no completed threat model, hash/verify/rehash implementation, recovery workflow, executed tests, runtime or independent validation evidence. | Complete threat model and Owner decisions; authorized implementation/test evidence for password/OTP/session/recovery/rate/audit/authz controls; independent Security and Backend/Auth validation; Owner reassessment. |
| CR-11 | Medium | OPEN | CONFIRMED | Auth/authz separation and Manager read-only guard source exist; permission matrix wiring and Admin/Manager provisioning unresolved. | Approved authorization/provisioning matrix, endpoint coverage, negative tests and specialist review. |
| CR-12 | Medium | OPEN | CONFIRMED | Test sources exist; execution evidence absent; gaps include D-02 contract, OTP lifecycle, revocation persistence and reset flows. | Updated test/acceptance mapping and separately authorized run results with traceability; review. |

## 3. Status preservation

- CR-01 through CR-12 remain **OPEN**. No finding was closed.
- Owner Review Result is distinct from Canonical Finding Status. Confirmed review results for CR-01–08 and CR-11–12 do not close findings; CR-01 is historical and was not reassessed in Phase 7D-13.
- CR-09 and CR-10 remain **NEEDS MORE EVIDENCE / UNASSESSED / OPEN**.
- No severity was lowered. CR-09/CR-10 remain UNASSESSED severity in the canonical table; no new severity estimate is introduced.
- D-01 through D-05 remain unchanged. TD-08/TD-09 remain IMPLEMENTATION BLOCKED. Independent specialist validation remains PENDING. Technical implementation remains NOT AUTHORIZED.

Cross-reference: Consolidated G01–G10 Assessment for CR-09; Consolidated CR-10 Security Assessment; Remaining Blockers; Owner Gate Recommendation.
