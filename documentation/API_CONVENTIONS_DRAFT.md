# Backend API Conventions Draft

**Project:** OJEK ONLINE
**Date:** 13 December 2026
**Status:** DRAFT. This is not the final API contract and does not approve any endpoint.
**Applies to:** Phase 7B backend foundation only.

---

## 1. Scope and authority

This draft documents conventions already visible in the Phase 7B backend. It does not create a contract for business features. Any endpoint, field, status code, or workflow that depends on a TD or CR001 gate remains gated and must not be treated as agreed because it appears here.

The canonical API specification remains `documentation/API_SPECIFICATION.md`. Where this draft and a decision document disagree, the decision document wins.

---

## 2. Base path and versioning

- Canonical prefix: `/api/v1`.
- The prefix is configurable through `API_PREFIX`.
- Health and readiness are also mounted at the root for operational probes.
- No unversioned business API is approved.
- Version negotiation, deprecation policy, and client compatibility windows remain TBD.

---

## 3. Success envelope

Successful JSON responses use:

```json
{
  "data": {},
  "meta": {
    "requestId": "req-example"
  }
}
```

The `data` shape is endpoint-specific. The `meta.requestId` field is always present for the current foundation routes.

---

## 4. Error envelope

Error responses use:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable message.",
    "details": []
  },
  "requestId": "req-example"
}
```

Rules:

- `error.code` is stable and machine-readable.
- `error.message` is safe for clients and must not contain secrets, tokens, SQL, or stack traces.
- `error.details` is optional and must not contain sensitive payload data.
- `requestId` is also returned as the `X-Request-Id` response header.

---

## 5. Request correlation

- Clients may send `X-Request-Id`.
- Accepted characters are letters, digits, dot, underscore, and hyphen, with a maximum length of 128.
- Missing or unsafe values are replaced with a generated UUID.
- The effective value is returned in the `X-Request-Id` response header and in success or error metadata.
- Request IDs must not be treated as authentication or authorization data.

---

## 6. Status codes handled by the current foundation

| Status | Code | Meaning |
|---|---|---|
| 200 | none | Request succeeded. |
| 400 | `INVALID_JSON` | Request body is not valid JSON. |
| 401 | `TOKEN_INVALID` and related codes | Authentication material is missing or invalid. |
| 403 | `FORBIDDEN` | Authenticated actor lacks permission. |
| 403 | `CORS_ORIGIN_DENIED` | Origin is not in the allowlist. |
| 404 | `NOT_FOUND` | Route does not exist. |
| 413 | `PAYLOAD_TOO_LARGE` | Request body exceeds the accepted size. |
| 415 | `UNSUPPORTED_MEDIA_TYPE` | Request media type is not accepted. |
| 422 | `RULES_NOT_CONFIGURED` | Feature exists in design but business rules are not set. |
| 429 | `RATE_LIMIT_EXCEEDED` | Basic rate limit was exceeded. |
| 500 | `INTERNAL_SERVER_ERROR` | Unexpected server error. Details are not exposed. |
| 501 | `DATABASE_NOT_ACTIVE` | Database persistence is not active. |
| 501 | `MIGRATION_TOOL_NOT_CONFIGURED` | Migration tooling is not configured. |
| 501 | `INTEGRATION_NOT_ACTIVE` | Requested integration is not active. |
| 501 | `FEATURE_GATED_TBD` | Feature is gated by an open TD decision. |

This table describes current error-handler behavior. It is not a promise that every code is final for later phases.

---

## 7. Health and readiness

### `GET /health` and `GET /api/v1/health`

Process liveness only. Returns `200` with status `ok`. Does not claim database, migration, or integration readiness.

### `GET /ready` and `GET /api/v1/ready`

Dependency readiness. Returns `200` only when all checks pass. Returns `503` when a dependency is inactive. Current checks cover database, integrations, and migration status. Current expected result is `503` because database and integrations are intentionally inactive.

Clients must not retry readiness blindly or treat `503` as a transient outage when the reasons state that dependencies are not approved.

---

## 8. Request body, security headers, and CORS

- JSON body limit is `100kb`.
- Helmet security headers are applied.
- `X-Powered-By` is disabled.
- CORS uses an explicit allowlist. Wildcard origins are rejected at configuration load.
- Unapproved origins receive a `403` error envelope.
- HTTPS termination, proxy trust, and production TLS are deployment concerns and remain TBD.

---

## 9. Rate limiting

- A basic in-memory limiter is available for the foundation.
- It is keyed by client address and route path.
- It is not a distributed or production-grade limiter.
- The production store, shared counters, and auth-specific thresholds remain TBD.
- A rate limit response must not reveal internal bucket state or credentials.

---

## 10. Logging and observability

- Every request carries a request ID.
- The request logger records method, path without query string or fragment, status code, actor role if available, duration, and timestamp.
- Request and response bodies are not logged.
- Query strings, tokens, passwords, OTP values, cookies, and identity document numbers must not be logged.
- Unexpected errors log the error name and request ID only. Error messages and stacks are not logged because they can contain credentials or payload data.
- Audit redaction remains in force for application-level audit entries.

---

## 11. Gated feature behavior

- A feature that needs an open TD decision returns `501 FEATURE_GATED_TBD` with the responsible gate.
- A feature that needs missing business rules returns `422 RULES_NOT_CONFIGURED` with the responsible gate list.
- A database-dependent operation returns `501 DATABASE_NOT_ACTIVE` while persistence is off.
- A migration operation returns `501 MIGRATION_TOOL_NOT_CONFIGURED` even when a caller claims gate approval, because no tool exists.
- Gate errors must name the gate and must not pretend the feature is temporarily unavailable for an operational reason.

---

## 12. Not yet decided

The following are not finalized by this draft:

- idempotency key policy and replay behavior;
- pagination, filtering, and sorting conventions;
- date, time, currency, and coordinate formats at the API boundary;
- localization and message language policy;
- bulk operations and partial success semantics;
- webhook signature and retry policy;
- file upload and private document access contract;
- authentication and session contract;
- permission registry and manager access contract;
- API documentation generation and contract testing;
- deprecation and version sunset policy.

These items must follow their responsible TD decisions. Do not invent values or behavior in code before those decisions are recorded.

---

## 13. Change control

Phase 7B adds no business endpoint. Any future endpoint must:

1. cite its requirement and gate status;
2. preserve the success and error envelopes;
3. preserve request ID handling;
4. avoid sensitive data in logs and errors;
5. include negative tests for gated or unauthorized behavior;
6. be reviewed against the canonical API specification and decision register.
