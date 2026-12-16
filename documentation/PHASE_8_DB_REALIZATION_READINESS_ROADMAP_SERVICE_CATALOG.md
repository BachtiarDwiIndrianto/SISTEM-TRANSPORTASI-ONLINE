# PHASE 8 - DB REALIZATION READINESS ROADMAP (SERVICE CATALOG SLICE)

**Project:** OJEK ONLINE
**Date:** 2026-12-16
**Mode:** Documentation-only roadmap
**Status:** PLANNING - NOT AUTHORIZED - NO DB EXECUTION

## 1. Goal

Provide a practical, gate-aware path from current planning state to the point where a **real database** may be created for the **Service Catalog slice only**. This roadmap does not create the database.

## 2. Current blockers (must be cleared/handled)

- TD-16 PROPOSED / NOT APPROVED.
- TD17-01 PENDING (environment confirmation evidence).
- TD-17 partial approvals only.
- TD-08/TD-09 BLOCKED (auth lifecycle) - must remain out of DB slice.
- CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED.
- G01-G10 NOT MET.
- Independent Specialist Validation PENDING.
- Phase 8 technical implementation NOT AUTHORIZED.

## 3. Step-by-step roadmap

| Step | Action | Output | Owner | Exit criteria |
|---|---|---|---|---|
| R1 | Confirm slice = Service Catalog only | Owner decision record (canonical) | Owner | Scope explicitly recorded |
| R2 | Review TD-16 physical package draft | Review comments/approval record | Owner/Architecture | TD-16 approved for this slice (or revised) |
| R3 | Complete TD17-01 evidence checklist | Evidence bundle (sanitized) | Env owner + custodian coordination + Owner | TD17-01 accepted |
| R4 | Complete TD-17 migration/backup/rollback package | Approved runbook + rollback proof plan | DBA/Owner/Architecture | TD-17 accepted for slice |
| R5 | Security/ISV review as required | Review record | Security + Independent Specialist (when appointed) | No unresolved blocking review for scope |
| R6 | Written implementation authorization | Signed/recorded authorization | Owner | Scope/env/executor/date authorized |
| R7 | Execute in non-production (by authorized executor) | Migration + verification evidence | DBA/authorized executor | Table + 4 canonical rows verified; rollback tested/ready |
| R8 | Post-run review | Evidence package | Owner/Architecture | Decision to keep/promote or rollback |

## 4. Definition of Ready (real DB creation may start)

All must be true:
- [ ] TD-16 approved for Service Catalog slice.
- [ ] TD17-01 accepted with dated/sanitized evidence.
- [ ] TD-17 migration/backup/restore/rollback accepted.
- [ ] Written implementation authorization exists (scope/env/executor/date).
- [ ] Executor is authorized (not the agent; not custodian coordination role).
- [ ] Backup/restore path verified.
- [ ] Dry-run plan approved.
- [ ] No out-of-scope tables/data included.

## 5. Definition of Done (after future authorized execution)

- [ ] `services` table exists only as approved.
- [ ] 4 canonical rows exist (OJEK/MOBIL/FOOD/DELIVERY-Kirim).
- [ ] Constraints/indexes verified.
- [ ] Read query mapping matches 8D/API plan.
- [ ] Sanitized evidence recorded.
- [ ] No secrets/PII exposed.
- [ ] No gate status falsely claimed closed.

## 6. What I can do now (safe)

- Maintain/update TD-16 draft package.
- Maintain TD17-01 evidence checklist.
- Maintain TD-17 migration/rollback plan.
- Prepare Owner decision draft (marked DRAFT/NOT RECORDED).

## 7. What I cannot do now

- Create/connect/activate MySQL database.
- Run SQL/DDL/migration/seed/fixture.
- Handle secrets/credentials/.env.
- Mark gates approved/closed without evidence.
