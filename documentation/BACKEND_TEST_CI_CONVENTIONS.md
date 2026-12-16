# Backend Test and CI Conventions

**Project:** OJEK ONLINE
**Date:** 13 December 2026
**Status:** Convention draft for the non-persistent backend foundation.
**Scope:** `BackEnd` only. Frontend test conventions are out of scope.

---

## 1. Commands

Run from `BackEnd`:

```text
npm run check
npm test
```

Equivalent direct commands:

```text
node --check src/server.js
node --test src/tests/*.test.js
```

`npm run check` validates the entrypoint syntax only. It is not a type check and not a lint pass.

---

## 2. Test framework

- Use the built-in `node:test` runner.
- Use `node:assert/strict` for assertions.
- Do not add a test framework dependency without a separate decision.
- Test files live in `src/tests/` and use the `*.test.js` suffix.
- Tests run in memory and must not require a database, external service, or network access.

---

## 3. Determinism and isolation

- Bind test servers to port `0` and `127.0.0.1`.
- Close every test server in an `after` hook.
- Do not depend on execution order between test files.
- Do not use wall-clock timing assertions beyond broad bounds.
- Do not write to the repository during tests.
- Do not create, read, or mutate a real `.env` file.
- Pass configuration through `loadEnv(overrides)` instead of mutating process state.

---

## 4. Secrets in tests

- Never use a real secret, token, password, OTP, or credential.
- Generate test JWT secrets with `randomBytes(32).toString('base64url')`.
- Use clearly fake request IDs and synthetic identifiers.
- If a test needs to prove redaction, use a fake value and assert that the fake value does not appear in output.
- Do not commit captured logs that contain payload data.

---

## 5. Required test categories

Every change to the foundation must keep or extend these categories:

1. Migration guard:
   - missing batch;
   - unknown batch;
   - known but unregistered approval;
   - unknown approval;
   - missing required gate;
   - all gates approved but tool not configured;
   - deferred table excluded from executable batches;
   - plan errors empty for the checked-in plan.
2. Health and readiness:
   - `/health` is process-only;
   - `/ready` and `/api/v1/ready` return honest dependency state;
   - inactive database and integrations produce a fail-closed result;
   - readiness never claims an inactive integration is active.
3. Environment validation:
   - invalid port, boolean, enum, prefix, origin, rate limit, and secret values are rejected;
   - `DB_ENABLED=true` is rejected;
   - external provider names are rejected while integrations are stubs;
   - production requires JWT secrets;
   - database user and password are not exposed in config.
4. Error handling and observability:
   - standard error envelope;
   - malformed JSON;
   - oversized payload;
   - request ID preservation and sanitization;
   - query string removal from logs;
   - no unexpected error message or stack leakage;
   - audit redaction.
5. Security regressions:
   - existing auth and RBAC tests remain green;
   - CORS allowlist behavior remains green;
   - rate limit behavior remains green.

---

## 6. Negative tests are mandatory

A gate test that only checks the happy path is incomplete. For every gate, include at least one case where the gate is missing, unknown, or unregistered, and assert that execution is refused with the expected code.

A readiness test that only checks `200` is incomplete. While dependencies are inactive, the test must assert `503` and the honest reason list.

An environment test that only checks valid values is incomplete. It must assert that unsafe values fail with a safe message.

---

## 7. What CI must not do in this phase

CI must not:

- start MySQL or any database container;
- run DDL, migration, seed, backup, or restore;
- install a MySQL driver, ORM, or migration tool;
- call external maps, OTP, push, storage, QRIS, E-Wallet, or gateway services;
- use real credentials;
- start a frontend or run browser end-to-end tests;
- generate Manager CSV exports.

If a future phase needs a database service, that is a separate decision with its own gate approval and test plan.

---

## 8. Result reporting

Use these states in reports:

- **PASS**: command ran and every test passed.
- **FAIL**: command ran and at least one test failed.
- **BLOCKED**: command could not run because a required decision, dependency, or environment is missing.
- **NOT RUN**: command was intentionally not run, with the reason stated.

Do not report a category as PASS when it was only inspected. Do not report a database test as PASS when only in-memory tests ran.

---

## 9. Current baseline

At the end of Phase 7B, the backend suite covers the migration guard, health and readiness, environment validation, request ID and log redaction, error envelopes, auth and RBAC, contracts, and security regressions. The suite is in-memory and is not evidence that MySQL, migration, domain APIs, or integrations work.

---

## 10. Change control

When adding a test:

1. name the behavior, not the implementation detail;
2. keep the test deterministic;
3. assert the safe failure path;
4. avoid duplicating an existing test without a new behavior;
5. update this convention if a new category is introduced.
