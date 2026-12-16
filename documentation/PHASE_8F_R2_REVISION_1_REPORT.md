# PHASE 8F-R2 - REVISION 1 REPORT

**Project:** OJEK ONLINE
**Phase:** 8F-R2
**Task:** Revision 1 - RBAC Role-Resource-Action Matrix documentation review and controlled revision
**Mode:** READ-ONLY AUDIT + CONTROLLED DOCUMENTATION REVISION
**Date:** 16 December 2026
**Status:** PHASE 8F-R2 REVISION 1 COMPLETED - DOCUMENTATION REVIEWED AND CORRECTED WHERE EVIDENCE SUPPORTS - UNRESOLVED PERMISSIONS PRESERVED - FINAL VALIDATION PENDING - TECHNICAL IMPLEMENTATION NOT AUTHORIZED.

## 1. Executive summary

The Phase 8F-R2 RBAC matrix was reviewed against the recorded Owner decisions, phase prerequisites, readiness assessments, technical/API drafts, and product/design context. Four confirmed documentation defects were corrected: omission of Q-ODR-016/019/020/021 from the authoritative-decision table, incomplete traceability note in the references section, garbled section/range separators in decision and gate tables, and a stale creation-only audit record. No permission status was promoted, no role was added, no gate was changed, and no technical implementation was performed.

Unresolved permissions R2-TBD-01 through R2-TBD-15 remain unresolved with their original IDs and dependencies. Evidence gaps remain recorded rather than filled by assumption.

## 2. Status before and after revision

| Item | Before Revision 1 | After Revision 1 |
|---|---|---|
| Matrix status | RBAC boundaries documented; granular permissions and enforcement remain unapproved; implementation not authorized | Same boundary, plus Revision 1 review note: evidence-reviewed and corrected where supported; unresolved permissions preserved; final validation pending |
| Matrix size | 43,923 bytes (initial R2 creation; the original audit record quoted 43,936, which was itself stale) | 46,100 bytes |
| Matrix SHA-256 | `0EE0708C0EAE89DE8B9650676952A25B209C17BAEC6A70903B7A9E7773926267` | `9F21F46D4A6F48ED67CF8971B0139841C71FB3AD5BDA2389174CE9373B233B0A` |
| Gate/readiness status | Unchanged | Unchanged |
| Owner decisions | Q-ODR-001..021 recorded | Unchanged; no new decision made |

## 3. Source documents inspected

All required sources were present and read; no missing-source evidence gap was found.

| # | Document | Use in this review |
|---|---|---|
| 1 | `documentation/PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` | Target artifact; read in full before and after revision. |
| 2 | `documentation/PHASE_8_OWNER_DECISION_RECORD.md` | Authoritative source for Q-ODR-005/007/008/009/010/011/012/013/014/015/016/017/018/019/020/021 boundaries. |
| 3 | `documentation/PHASE_8_OWNER_DECISION_MASTER_REGISTER.md` | Consolidated 8B-DEC/Q-ODR register; confirmed four-role boundary, deferred auth, MGR screen list, ISV and sequencing rows. |
| 4 | `documentation/PHASE_8_OWNER_DECISION_PRIORITY_MATRIX.md` | P1/P2 priorities for Q-ODR-012/013 and TD-10/26/29 dependencies. |
| 5 | `documentation/PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md` | Non-authorization boundary and prerequisites. |
| 6 | `documentation/PHASE_8F_READINESS_CLOSURE_ASSESSMENT.md` | Conclusion NOT READY; material evidence/blockers; implementation NOT AUTHORIZED. |
| 7 | `documentation/PHASE_8E_SECURITY_FOUNDATION_PLANNING.md` | RBAC boundary, Manager read-only requirement, Driver-document protection, Wallet/notification/reporting constraints. |
| 8 | `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` | Architecture context: Flutter clients, React/Vite dashboards, Node.js/Express backend, MySQL system of record, `/api/v1`. |
| 9 | `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md` | Conceptual domains only; not physical schema authority. |
| 10 | `documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md` | Candidate structures and gates only. |
| 11 | `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | Candidate read-only service catalog contract; four official services; Promo not a fifth service. |
| 12 | `documentation/TECHNICAL_PLAN.md` | Section 9.1 proposed permission matrix; Section 22 TD register; proposals are not approvals. |
| 13 | `documentation/API_SPECIFICATION.md` | Section E.2 default-deny draft; Admin/Manager separation; conditional CSV policy. |
| 14 | `documentation/PRD_SistemTransportasiOnline.md` | Product scope context only. |
| 15 | `documentation/DESIGN_PELANGGAN.md` | Customer screen context; not permission authority. |
| 16 | `documentation/DESIGN_DRIVER.md` | Driver screen context; not permission authority. |
| 17 | `documentation/DESIGN_ADMIN.md` | Admin screen context (including document verification); not permission authority. |
| 18 | `documentation/DESIGN_MANAGER.md` | Manager screens and MGR identifiers; not permission authority. |

Owner Decision Record remained controlling wherever a draft or proposed source was less restrictive. No screen, route, candidate table, or proposed endpoint was treated as an approved permission.

## 4. Audit findings, evidence and locations

| ID | Classification | Finding and evidence | Location in target | Action |
|---|---|---|---|---|
| F-01 | Confirmed documentation defect | The authoritative-decision table listed Q-ODR-012/013/010/011/014/015/017/008/009/018 but omitted Q-ODR-016, Q-ODR-019, Q-ODR-020, and Q-ODR-021 even though Section 17 claimed the Owner Decision Record Sections 14-15 were inspected and the task requires those decisions to be preserved and traceable. Owner Decision Record rows confirm: Q-ODR-016 custodian coordination/environment confirmation only; Q-ODR-019 synthetic-data evidence package; Q-ODR-020 reviewer identity "-" NOT YET IDENTIFIED / PENDING; Q-ODR-021 dependency-based readiness with no auto-authorization. | Section 3, decision table | Corrected: four rows added with exact recorded boundaries. No decision content invented. |
| F-02 | Missing traceability | Section 17 described the Master Register as covering Q-ODR-009-015 and Q-ODR-017-020 only, while Section 3 now cites Q-ODR-016 and Q-ODR-021. Master Register rows 54/71/102/103 do record those items. | Section 17, references | Corrected: note added that Q-ODR-016/021 recorded context was verified in the Owner Decision Record. |
| F-03 | Inconsistency / ambiguity | Decision and gate tables contained display-mangled section markers and en-dash ranges (`Q-ODR-012 — ... §15`, `CR-01–CR-12`, `G01–G10`, `CR-09/10`). Rendering was inconsistent with the rest of the document and obscured gate wording. | Sections 3 and 13 | Corrected: normalized to ASCII `-`, `Section`, `CR-09/CR-10`, `CR-01-CR-12`, `G01-G10`. Status meaning unchanged. |
| F-04 | Confirmed documentation defect | Section 18 still described the file as newly created, "Files modified: none", size 43,936 bytes, and worktree 553 to 554. After Revision 1 these statements were false. | Section 18, audit record | Corrected: revision-aware record now distinguishes initial creation from Revision 1 modifications and defers final hashes to the delivery response. |
| F-05 | Owner decision required | R2-TBD-01..15 remain unresolved. No Owner decision exists to promote them to ALLOWED, including profile fields, order state transitions, driver document access, Admin granular actions, financial scope, report lineage, CSV audit/retention, role provisioning, and deletion/export rights. | Section 12 | Not changed. Each ID, description, status, needed decision, and dependency preserved. |
| F-06 | Evidence gap | TD17-01 environment confirmation evidence is still pending; independent reviewer identity/acceptance/actual validation are pending; CR-09 synthetic-data provenance/isolation evidence is not accepted; TD-16 physical schema package is not approved. | Sections 3, 13, 15 | Not changed. Recorded as gaps; no evidence invented. |
| F-07 | Conflict check | Technical Plan Section 9.1 is explicitly `Proposed`; API Specification Section E.2 is a default-deny draft. Neither conflicts with Owner decisions because the matrix treats them as context only. | Sections 3, 5, 14, 17 | No change required. Source hierarchy statement retained. |

No defect was fixed by changing a permission status, adding a role, or altering a gate.

## 5. Changes performed

1. Section 1 header: added a Revision 1 status note while preserving the original non-authorization boundary.
2. Section 3: added Q-ODR-016, Q-ODR-019, Q-ODR-020, and Q-ODR-021 rows to the authoritative-decision table.
3. Section 3/13: normalized mangled section markers, dashes, and CR-09/CR-10 wording.
4. Section 17: expanded the Master Register reference to note that Q-ODR-016/021 were verified in the Owner Decision Record.
5. Section 18: replaced the stale creation-only audit record with a revision-aware record.

No other section was substantively changed.

## 6. Findings not changed because an Owner decision is required

- All of R2-TBD-01 through R2-TBD-15 (see Section 7).
- Any expansion of the four roles or of Merchant permissions.
- Any Merchant login/account or Merchant as primary role.
- Any authentication lifecycle design or reopening of TD-08/TD-09.
- Any real-money, provider, settlement, ledger, withdrawal, or financial credential rule.
- Any active rating permission or fabricated rating record.
- Any external notification provider activation.
- Any retention period, deletion procedure, reviewer appointment, or operational audit approval.
- Any change to TD-16/TD-17/TD17-01/CR/G/ISV statuses.

## 7. Status of R2-TBD-01 through R2-TBD-15

| ID | Status after Revision 1 | Changed? |
|---|---|---|
| R2-TBD-01 Customer/Driver own-profile fields and mutation boundaries | TBD | No |
| R2-TBD-02 Customer order creation/viewing/cancellation/history scope | TBD | No |
| R2-TBD-03 Driver offer/assignment visibility, acceptance/rejection, status changes | TBD | No |
| R2-TBD-04 Driver-document metadata/content access, review actions, private references | TBD/BLOCKED | No |
| R2-TBD-05 Admin Customer/Driver/Vehicle operational actions | TBD | No |
| R2-TBD-06 Merchant/menu/service catalog granular actions | TBD | No |
| R2-TBD-07 Pricing, Promo, and order-assignment mutation authority | TBD | No |
| R2-TBD-08 Payment, Wallet, commission, refund, financial view scope | BLOCKED/TBD | No |
| R2-TBD-09 Complaint/support case visibility, assignment, resolution | TBD | No |
| R2-TBD-10 In-app notification read/manage actions by role | TBD | No |
| R2-TBD-11 Manager report fields, metrics, source lineage, privacy filters | TBD/PARTIAL | No |
| R2-TBD-12 CSV audit, export-event access, retention | TBD | No |
| R2-TBD-13 Audit/security record read access and reviewer separation | TBD | No |
| R2-TBD-14 Role provisioning, assignment, removal, privileged safeguards | TBD | No |
| R2-TBD-15 Delete/export actions for personal, operational, financial data | TBD/BLOCKED | No |

No new TBD item was required; the existing 15 IDs cover the gaps found in this review.

## 8. Gate and status preservation

| Gate/status | Required recorded state | State after Revision 1 |
|---|---|---|
| TD-16 | PROPOSED / NOT APPROVED | Preserved |
| TD-08 | BLOCKED | Preserved |
| TD-09 | BLOCKED | Preserved |
| TD17-01 | PENDING environment confirmation evidence | Preserved |
| TD-17 | partial approvals only | Preserved |
| CR-01 - CR-12 | OPEN | Preserved |
| CR-09 / CR-10 | UNASSESSED | Preserved |
| G01 - G10 | NOT MET | Preserved |
| Independent Specialist Validation | PENDING | Preserved |
| Phase 8 technical implementation | NOT AUTHORIZED | Preserved |

No closure, downgrade, approval, appointment, or validation was claimed.

## 9. Acceptance-criteria revalidation

| Criterion | Result | Basis |
|---|---|---|
| Matrix traceable to authoritative sources | PASS | Section 3 now includes all required Q-ODR items; Section 17 lists all inspected sources. |
| Four roles only; Merchant is a resource, not a role | PASS | Sections 4, 6-9, 11, 14; no Merchant/Super Admin/Finance/Support/System Operator role created. |
| Manager read-only consistent | PASS | Section 9 denies all mutation; Q-ODR-012 row and dependency sections retain the restriction. |
| Admin not unrestricted | PASS | Section 8 introduction and per-row TBD/BLOCKED/DENIED; Merchant ownership row is explicitly conceptual only. |
| Customer/Driver ownership boundaries | PASS | Sections 6, 7, 10; cross-person private data denied; assigned/related records conditional/TBD. |
| Manager CSV limited to six screens | PASS | MGR-003/004/005/006/007/010 only; any other export denied; no fabricated rows/totals/metrics. |
| Wallet simulation-only | PASS | Q-ODR-005/007/008 rows; financial actions BLOCKED/DENIED. |
| Rating INACTIVE_MVP | PASS | Q-ODR-009 row and Admin rating DENIED row. |
| Driver-document protection | PASS | Q-ODR-011 row, Driver/Admin document rows, Section 11; no sensitive content in logs/ordinary responses; no storage design. |
| Authentication deferred/BLOCKED | PASS | Q-ODR-013 row, TD-08/TD-09 rows, non-scope, prerequisites; no auth lifecycle design. |
| TBD and evidence gaps explicit | PASS | Section 12 and Section 13 unchanged in substance; F-05/F-06 recorded. |
| No Owner decision created by this revision | PASS | Only documentation defects fixed; all undecided items remain undecided. |
| No gate status changed | PASS | Section 8 of this report; target Section 13 unchanged except wording normalization. |
| No technical changes | PASS | Documentation-only files; no code/config/DB/runtime/test/deployment touched. |
| Revision report complete and readable | PASS | This report was read back after writing; target file was read back after revision. |

## 10. Files created / modified

- Modified: `documentation/PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md`
- Created: `documentation/PHASE_8F_R2_REVISION_1_REPORT.md`
- No other file created, modified, moved, or deleted by this task.

## 11. Byte size and SHA-256

| File | Bytes | SHA-256 |
|---|---:|---|
| `documentation/PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` (before) | 43,923 | `0EE0708C0EAE89DE8B9650676952A25B209C17BAEC6A70903B7A9E7773926267` |
| `documentation/PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` (after) | 46,100 | `9F21F46D4A6F48ED67CF8971B0139841C71FB3AD5BDA2389174CE9373B233B0A` |
| `documentation/PHASE_8F_R2_REVISION_1_REPORT.md` | See delivery response | See delivery response |

A self-hash is not embedded in this report because adding it would change the file digest; the final size and digest of the report are reported in the delivery response, following the same convention used by the Phase 8F-R2 matrix artifact.

## 12. Git worktree before / after

- Before Revision 1: 554 entries captured with `git status --short --untracked-files=all`; dirty/pre-existing state preserved.
- After Revision 1: reported in the delivery response.
- File-list delta: one new untracked file, this report; the matrix remains the previously created untracked artifact with revised content. No other path added or removed.
- No commit, push, merge, stash, or worktree cleanup was performed.

## 13. Confirmation of no technical changes

No source code, configuration, `.env`, secret, dependency, SQL, DDL, migration, fixture, test, API implementation, database, or runtime artifact was created or changed. No server, build, test, database, deployment, or external integration was run. No authentication/authorization middleware, permission service, or access-control runtime was designed or implemented. No R2 final validation, R3, R4, R5, R6, or Phase 9 was started.

## 14. Conclusion and next steps

Revision 1 is complete for the documentation review scope. The matrix is more fully traceable to Q-ODR-016/019/020/021 and contains no confirmed factual inconsistency in the audited boundaries. Unresolved permissions and evidence gaps remain exactly that, and final validation remains pending Owner review.

Next step: await Owner/user direction. Do not begin final R2 validation, R3-R6, Phase 9, or any implementation work from this report.

**PHASE 8F-R2 REVISION 1 COMPLETED - DOCUMENTATION REVIEWED AND CORRECTED WHERE EVIDENCE SUPPORTS - UNRESOLVED PERMISSIONS PRESERVED - FINAL VALIDATION PENDING - TECHNICAL IMPLEMENTATION NOT AUTHORIZED.**
