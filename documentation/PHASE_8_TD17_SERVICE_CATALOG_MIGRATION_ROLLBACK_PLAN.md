# PHASE 8 - TD-17 SERVICE CATALOG MIGRATION / BACKUP / ROLLBACK PLAN

**Project:** OJEK ONLINE
**Phase:** 8 (DB readiness planning)
**Scope:** Service Catalog slice only (single table `services` candidate)
**Date:** 2026-12-16
**Mode:** Documentation-only - NO EXECUTION
**Status:** PLAN / DRAFT - NOT APPROVED - NOT EXECUTED

## 1. Purpose

Define a controlled migration, backup, restore, and rollback plan for the proposed Service Catalog slice. This is a readiness document only. It does not authorize or execute any database action.

## 2. Hard boundaries

- No SQL/DDL/migration/seed/fixture execution.
- No DB connection/activation.
- No environment changes, no credentials/secrets.
- TD-16 must be approved for this scope before any execution.
- TD17-01 environment confirmation evidence must be accepted before any execution.
- TD-17 remains partial approvals only until evidence is reviewed.
- Phase 8 technical implementation remains NOT AUTHORIZED.

## 3. Scope

### Included
- One candidate table: `services` (canonical service catalog).
- Four canonical rows (data spec): OJEK/Ojek, MOBIL/Mobil, FOOD/Makanan, DELIVERY/Kirim.

### Excluded
- All other domains/tables (users, auth, orders, payments, wallet, drivers, vehicles, merchants, menus, promos, notifications, locations, ratings, audit logs).
- Data migration from production/real personal/financial sources.
- Performance tuning beyond minimal indexes in TD-16 proposal.

## 4. Preconditions (must all be true before execution)

| ID | Precondition | Status |
|---|---|---|
| P1 | TD-16 approved for Service Catalog slice | NOT MET |
| P2 | TD17-01 evidence accepted for target environment | NOT MET |
| P3 | Authorized executor named (not agent; custodian not executor) | NOT MET |
| P4 | Backup/snapshot method verified | NOT MET |
| P5 | Rollback owner and stop criteria approved | NOT MET |
| P6 | Migration artifact reviewed (SQL draft or tool migration) | NOT MET |
| P7 | Dry-run window approved for non-production | NOT MET |
| P8 | Implementation authorization recorded in writing | NOT MET |

If any precondition is missing: **NO-GO**.

## 5. Proposed migration sequence (documentation only)

### M1 - Pre-check
- Confirm target environment matches TD17-01 evidence.
- Confirm backup completed and restore point identified.
- Confirm schema/object name does not conflict.
- Confirm authorized executor is present.

### M2 - Create schema object (single table)
- Create `services` table per approved TD-16 spec.
- Apply PK (`id` surrogate), unique (`service_code`), NOT NULL constraints, defaults/timestamps.
- Apply approved checks/indexes only.

### M3 - Load canonical reference rows (controlled)
- Insert exactly 4 canonical rows:
  - `OJEK`, `Ojek`, `RIDE`, official true
  - `MOBIL`, `Mobil`, `RIDE`, official true
  - `FOOD`, `Makanan`, `FOOD`, official true
  - `DELIVERY`, `Kirim`, `DELIVERY`, official true
- No other rows.

### M4 - Verification
- Row count = 4.
- `service_code` unique and contains only OJEK,MOBIL,FOOD,DELIVERY.
- `DELIVERY` display name is `Kirim`.
- No unexpected columns/data.
- Read query used by backend contract shape returns expected mapping.

### M5 - Evidence capture (sanitized)
- Record date/time/environment/scope/executor.
- Record migration artifact version/hash (if approved).
- Record verification results.
- Do not record secrets/credentials/PII.

## 6. Backup / restore plan

### Backup before M2
- Take environment-approved backup/snapshot before schema change.
- Record backup ID, timestamp, location reference (sanitized), and responsible owner.
- Confirm backup is restorable (per environment policy/evidence).

### Restore
- If M2/M3/M4 fails and rollback script is unsafe/unavailable, restore backup/snapshot per environment procedure.
- Verify restored state matches pre-migration baseline.

## 7. Rollback plan

### Rollback triggers (stop criteria)
- Wrong environment/scope.
- Table/constraint mismatch from approved TD-16 spec.
- Row count != 4 or canonical values incorrect.
- Unauthorized data appears.
- Verification failure.
- Missing evidence/approval discovered mid-run.

### Rollback actions
1. Stop further DB actions.
2. If transactionally safe and approved: rollback migration transaction (if used).
3. If post-commit: execute approved rollback artifact to remove `services` table created by this slice only (only if safe and approved).
4. If uncertainty remains: restore backup/snapshot.
5. Record incident/evidence and return status to NO-GO.

### Rollback verification
- Confirm `services` slice object/data no longer exists (if rollback objective was removal), or baseline restored.
- Confirm no unrelated schema objects changed.

## 8. Dry-run plan (non-production only)

- Run rehearsal only after P1-P8 are met.
- Use non-production environment confirmed by TD17-01 evidence.
- Use no real personal/financial data.
- Capture sanitized logs/evidence.
- A dry-run pass does **not** authorize production execution.

## 9. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Wrong environment | High | TD17-01 scoped confirmation + pre-check gate |
| Unauthorized execution | High | Named executor + written authorization + no agent execution |
| Schema drift vs TD-16 | Medium | Review hash/version of approved spec before run |
| Bad canonical data | Medium | Fixed 4-row spec + post-check |
| Secret leakage in logs | High | Sanitized evidence rule |
| No rollback confidence | High | Backup/restore verified before change |

## 10. Evidence to collect after any future authorized run

- Approved TD-16 package reference.
- TD17-01 evidence reference.
- TD-17 approval record.
- Implementation authorization record.
- Backup ID/timestamp.
- Migration artifact hash/version.
- Verification results (row count, constraints, canonical values).
- Rollback/dry-run result.
- Sanitized execution log.

## 11. Gate preservation

This plan does not execute or authorize migration. TD-16 PROPOSED/NOT APPROVED; TD17-01 PENDING; TD-17 partial; TD-08/TD-09 BLOCKED; CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET; ISV PENDING; Phase 8 implementation NOT AUTHORIZED.
