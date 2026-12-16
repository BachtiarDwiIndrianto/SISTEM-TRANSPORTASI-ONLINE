# Phase 7B Decision Alignment Notes

**Project:** OJEK ONLINE
**Date:** 13 December 2026
**Status:** Internal alignment note. This document is not a gate approval, not a schema decision, and not a final product contract.
**Scope:** Phase 7B non-persistent backend foundation only.

---

## 1. Purpose

This note records how Phase 7B implements decisions that were already taken, and which decisions remain open. It exists so that code, tests, and reports do not silently imply approvals that the owner has not given.

Phase 7B does not open TD gates, does not create schema, does not connect to MySQL, and does not activate any external integration.

---

## 2. Wallet and payment boundary

### 2.1 Internal OJEK Wallet is closed for MVP

The internal OJEK Wallet is excluded from the MVP by design freeze. Phase 7B does not add wallet balance, top-up, transfer, withdrawal, ledger, or wallet payment code. This decision is treated as settled and is not reopened by this phase.

### 2.2 QRIS and external E-Wallet are product payment methods, not internal wallet

QRIS and external E-Wallet remain part of the product payment scope. They are external payment methods, not an internal balance. Phase 7B does not activate QRIS, E-Wallet, a payment gateway, webhooks, refunds, or settlement. The runtime payment method constant remains `CASH` only.

### 2.3 TD-34 register revision remains open

The technical decision register still records a phase 2 or inactive framing for non-cash payment that conflicts with the Final Requirement Lock. The product direction is confirmed, but the register text still needs an explicit owner-approved revision. This is recorded as **NEEDS OWNER CONFIRMATION**. Phase 7B does not edit the TD register and does not treat the product direction as an integration approval.

---

## 3. Ratings and TD-21 resolution

Before Phase 7B, `ratings` appeared in both `CORE_TABLES` and `DEFERRED_TABLES`, and batch `0005_cr001_and_phase2_deferred` included `ratings` without TD-21 in its batch gates. That was a control conflict.

Phase 7B resolves the runtime manifest conflict as follows:

- `ratings` is removed from `CORE_TABLES`.
- `ratings` remains in `DEFERRED_TABLES` with status `INACTIVE_MVP` and gate `TD-21`.
- No executable migration batch contains `ratings`.
- `pendingDecisions` aggregates every gate required by every batch, so TD-21 remains visible through the complaints batch and the deferred table record.

This is a metadata correction only. It does not approve rating schema, does not open TD-21, does not add rating endpoints, and does not migrate any table. The conceptual historical inventory of 12 entities from the early project document is unchanged as history; the runtime core list now reflects executable MVP candidates only.

---

## 4. Migration guard behavior

The migration guard is now batch-aware:

- A batch name is required.
- Unknown batch names are rejected.
- Every gate in a batch `requiredGates` list must exist in the known gate registry.
- Approvals for unknown gates are rejected.
- Approvals for known gates that are not registered on the requested batch are rejected.
- Missing required gates are rejected.
- Every batch remains `executed: false`.
- `migrationToolConfigured` and `migrationExecutionAllowed` are explicit and both `false`.
- A request with every batch gate approved is still blocked by `MIGRATION_TOOL_NOT_CONFIGURED`.
- The retired `td16Approved` and `td17Approved` flags no longer bypass the batch contract.

No migration runner, MySQL driver, ORM, or migration tool exists in Phase 7B.

---

## 5. Health and readiness semantics

- `/health` reports process liveness only. It does not claim database, migration, or integration readiness.
- `/ready` and `/api/v1/ready` report dependency state honestly.
- Readiness returns `503` while the database and integrations are inactive.
- Readiness lists `DATABASE_INACTIVE` and `INTEGRATIONS_INACTIVE` as reasons.
- Readiness reports database active as `false`, integration active count as `0`, tool configured as `false`, and execution available as `false`.
- Readiness never claims that MySQL, maps, OTP, push, storage, QRIS, E-Wallet, or any gateway is active.

The current 503 is intentional fail-closed behavior, not a defect.

---

## 6. CSV and Manager boundary

The Manager CSV export policy remains unchanged. Manager remains read-only. MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, and MGR-010 retain their existing policy treatment. MGR-006 remains gated by TD-11, TD-14, TD-15, and TD-23. MGR-010 keeps `path: null`.

Phase 7B does not implement CSV export, does not add Manager endpoints, and does not invent business numbers for any export.

---

## 7. Synthetic data policy

A draft policy is recorded in `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md`. The policy distinguishes realistic synthetic data from simulated features that must be disclosed. It also preserves the CSV rule that fictional numbers must not be presented as operational data.

The written policy still **NEEDS OWNER CONFIRMATION** before it is treated as final.

---

## 8. What Phase 7B does not change

Phase 7B does not:

- approve or change any TD or CR001 gate status;
- change schema, DDL, migration, seed, or database state;
- add a database driver, ORM, or migration tool;
- add login, OTP, session, JWT persistence, or permission registry;
- add business CRUD, pricing, matching, order lifecycle, settlement, commission, payment, refund, or dispute endpoints;
- activate QRIS, E-Wallet, gateway, webhook, GPS, maps, push, or OTP providers;
- connect any frontend to the backend;
- implement Manager CSV export;
- invent TBD business values.

---

## 9. Open decisions

The following remain open and are not resolved by Phase 7B:

- TD-16 and TD-17 schema and tooling decisions.
- TD-08, TD-09, TD-26, and TD-29 identity, session, role, and permission decisions.
- TD-11, TD-14, TD-15, and TD-23 pricing, cash confirmation, commission, and reporting gates.
- TD-21 rating and complaint schema and acceptance details.
- TD-27 and TD-36 storage and vehicle decisions.
- TD-34 register revision.
- CR001-TBD-01 through CR001-TBD-11.
- Refund, void, and dispute policy.
- Synthetic data policy confirmation.

These items are blockers for later phases, not for the limited Phase 7B foundation.
