# PHASE 8F-R2 Revision 2 Report

**Project:** OJEK ONLINE  
**Date:** 16 December 2026  
**Mode:** Targeted documentation revision  
**Status:** F-01 resolved using existing status vocabulary; no permission approval or implementation authorization added

## 1. Original finding

Final Validation Finding F-01 identified this unsupported matrix entry:

`Admin | Merchant records | MANAGE | ALLOWED (conceptual ownership only)`

Q-ODR-010 establishes that Merchant is Admin-managed, has no independent account in current scope, and has no additional permissions invented. It does not grant an executable `MANAGE` action.

## 2. Pre-edit check and status decision

The required artifacts and decision sources were present and inspected: the R2 matrix, Revision 1 report, Final Validation report, Owner Decision Record, and Owner Decision Master Register. The existing matrix vocabulary defines `TBD` as no explicit action-level grant or denial, with default no grant. That definition unambiguously represents the approved ownership responsibility while leaving executable action authority undecided. Therefore no Owner clarification was required, and no new status was needed.

## 3. Exact change

In `PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md`:

- Changed the revision metadata from Revision 1 to Revision 2 and stated the F-01 correction.
- Changed the Admin/Merchant `MANAGE` status from `ALLOWED (conceptual ownership only)` to `TBD`.
- Clarified the row that Admin-managed ownership is conceptual responsibility only and that executable `MANAGE`, CRUD, and approval permissions remain unresolved; the row grants no action.
- Updated the row justification and dependency to reflect Q-ODR-010 and the unresolved action scope.

The separate Merchant CRUD row remains TBD. R2-TBD-06 and all other unresolved register entries remain unchanged. No unrelated matrix content was intentionally changed.

## 4. Source and rationale

Q-ODR-010 in `PHASE_8_OWNER_DECISION_RECORD.md` states: Merchant is managed by Admin, there is no independent Merchant account/login, and no additional permissions are invented. `PHASE_8_OWNER_DECISION_MASTER_REGISTER.md` row 8B-DEC-010 likewise records Admin-managed ownership and says no Merchant account/login/permissions are invented.

The matrix's existing `TBD` semantics directly fit an action without explicit grant or denial. This preserves the difference between resource ownership/responsibility and permission to execute an action. `TBD` carries the documented default of no grant; it does not create a denial or authorize CRUD.

## 5. Authorization and preservation confirmation

- No Merchant CRUD, approval, or executable `MANAGE` permission was invented or approved.
- No Owner decision was added or altered; Owner clarification was not required under the existing vocabulary.
- The four application roles and Manager read-only boundary are unchanged; Merchant remains without an independent account.
- Authentication remains deferred/BLOCKED; Wallet remains conceptual and simulation-only; Rating remains `INACTIVE_MVP`; notifications remain in-app only; Driver-document privacy remains intact; Manager CSV scope remains MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, and MGR-010 only under existing conditions.
- R2-TBD-01 through R2-TBD-15 are preserved.
- TD-16 remains PROPOSED / NOT APPROVED; TD-08 and TD-09 BLOCKED; TD17-01 PENDING; TD-17 partial approvals only; CR-01 through CR-12 OPEN; CR-09 and CR-10 UNASSESSED; G01 through G10 NOT MET; Independent Specialist Validation PENDING; Phase 8 technical implementation NOT AUTHORIZED.

## 6. Change scope and integrity

Only the matrix was modified. The new focused validation report is a separate documentation artifact. Revision 1 report, Final Validation report, Owner decisions, prerequisites, other source documents, application code/configuration, database, and runtime were not modified.

| Artifact | Before size | Before SHA-256 | After size | After SHA-256 |
|---|---:|---|---:|---|
| `PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` | 46,100 bytes | `9F21F46D4A6F48ED67CF8971B0139841C71FB3AD5BDA2389174CE9373B233B0A` | 46,190 bytes | `1F67DB875902F4A440E63AF0B6462C871FC28667BA245C01D98592F4AC19B676` |

The revision report and focused validation report hashes are recorded with final delivery so they represent their complete saved contents. The worktree was already dirty before this task; its before/after counts and relevant delta are in the focused validation report.
