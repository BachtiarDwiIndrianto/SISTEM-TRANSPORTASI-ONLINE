# PHASE 8 - DB ENGINE PATH B (SUPABASE / POSTGRES + PRISMA) PLANNING ADDENDUM

**Project:** OJEK ONLINE
**Date:** 2026-12-16
**Mode:** Documentation-only planning
**Status:** USER CHAT PREFERENCE, NOT A CANONICAL OWNER DECISION, NOT APPROVED, NOT EXECUTED

## 1. What "B" means in this session

- The user selected Path B from `documentation/END_TO_END_INTEGRATION_READINESS_PLAN.md` section 7/8: Supabase/PostgreSQL + Prisma, instead of the documented MySQL baseline.
- This is a **chat-level preference only**. It is not recorded as a canonical Q-ODR / Owner decision, does not approve TD-16, does not close any gate, and does not authorize implementation.
- Scope remains the proposed **Slice 1, Service Catalog read only**. Slice 1 scope itself still needs explicit Owner confirmation.

## 2. Boundary (unchanged)

- Phase 8 technical implementation: NOT AUTHORIZED.
- TD-16: PROPOSED / NOT APPROVED.
- TD17-01: PENDING. TD-17: partial approvals only.
- TD-08 / TD-09: BLOCKED (Q-ODR-013 auth lifecycle deferred).
- CR-01..CR-12: OPEN. CR-09 / CR-10: UNASSESSED. G01-G10: NOT MET. ISV: PENDING.
- Not executed here: `npm install`, `npx prisma init/generate/migrate/db push`, Supabase connection, `.env` creation, secret handling, SQL/DDL, DB activation, runtime tests.

## 3. Impact on existing planning documents

| Document | Effect of choosing Path B |
|---|---|
| `PHASE_8_TD16_SERVICE_CATALOG_PHYSICAL_PACKAGE_DRAFT.md` | Section 5 uses MySQL types. Must be revised to PostgreSQL types before review. |
| `PHASE_8_TD17_SERVICE_CATALOG_MIGRATION_ROLLBACK_PLAN.md` | Must be revised for Supabase migration tooling, backup/PITR, and restore/rollback. |
| `DATABASE_DRAFT_SERVICE_CATALOG.sql` | MySQL flavored draft. Must not be used as-is under Path B. |
| `END_TO_END_INTEGRATION_READINESS_PLAN.md` | Section 7 now has a user chat preference for Path B. Pending canonical decision. |

This addendum amends those documents by reference only. It does not rewrite or delete them.

## 4. Prisma schema draft (documentation only, NOT EXECUTED)

```prisma
// DRAFT - NOT EXECUTED - NO SECRETS
datasource db {
  provider  = "postgresql"
  url       = env("DATABASE_URL")
  directUrl = env("DIRECT_URL")
}

generator client {
  provider = "prisma-client-js"
}

model Service {
  id          BigInt   @id @default(autoincrement()) @map("id") @db.BigInt
  serviceCode String   @unique @map("service_code") @db.VarChar(20)
  displayName String   @map("display_name") @db.VarChar(50)
  serviceType String   @map("service_type") @db.VarChar(20)
  isOfficial  Boolean  @default(true) @map("is_official")
  isActive    Boolean  @default(true) @map("is_active")
  sortOrder   Int      @map("sort_order")
  iconKey     String?  @map("icon_key") @db.VarChar(64)
  createdAt   DateTime @default(now()) @map("created_at") @db.Timestamptz(3)
  updatedAt   DateTime @updatedAt @map("updated_at") @db.Timestamptz(3)

  @@map("services")
}
```

Notes:
- Surrogate `id` plus unique `serviceCode` follows Q-ODR-002.
- `DELIVERY` remains the internal code with display name `Kirim` (Q-ODR-003).
- No auth, user, order, payment, wallet, rating, or driver-document models.
- `DATABASE_URL` and `DIRECT_URL` are variable names only. No values, no credentials.
- Identity strategy (`bigserial` vs identity column) requires Architecture confirmation before any migration.

## 5. Dependency plan (NOT EXECUTED)

| Action | Command for a later authorized executor | Status |
|---|---|---|
| Install Prisma CLI | `npm install prisma --save-dev` | NOT EXECUTED |
| Install Prisma client | `npm install @prisma/client` | NOT EXECUTED |
| Initialize Prisma | `npx prisma init` | NOT EXECUTED |

These change `package.json`/lockfile and must wait for written authorization.

## 6. Environment variable names (no values)

- BackEnd: `DATABASE_URL`, `DIRECT_URL` (plus existing `API_PREFIX`, CORS origins).
- Web: `VITE_API_BASE_URL` (to be introduced when API client work is authorized).
- Do not commit values. Do not paste credentials into chat or docs.

## 7. Path B readiness checklist for TD-16 / TD-17

- [ ] Canonical Owner decision records Path B (not just chat).
- [ ] Slice 1 scope confirmed as Service Catalog read only.
- [ ] TD-16 package revised to PostgreSQL types and approved.
- [ ] TD17-01 evidence accepted for the Supabase target environment.
- [ ] TD-17 migration/backup/PITR/restore/rollback plan revised and accepted.
- [ ] Schema name, table name, identity strategy, check constraints confirmed.
- [ ] UTC/`timestamptz` handling confirmed.
- [ ] Pooled vs direct connection usage confirmed (`DATABASE_URL` vs `DIRECT_URL`).
- [ ] RLS/auth binding left disabled until Q-ODR-013 / TD-08 / TD-09 change; backend only access.
- [ ] Written implementation authorization issued before any execution.

## 8. Gate preservation

This addendum does not approve TD-16/TD-17/TD17-01, does not close CR/G/ISV, and does not authorize implementation. Real database creation, Prisma installation, migration, and Supabase connection remain blocked until the required approvals, evidence, and written authorization exist.

## 9. Audit record

- Created: `documentation/PHASE_8_DB_ENGINE_PATH_B_SUPABASE_PRISMA_PLAN.md`.
- Modified: none.
- No source code, config, `.env`, secret, SQL/DDL/migration/seed/fixture, test, runtime, build, deployment, or database action performed.
- No commit/push/merge/stash/cleanup performed.
