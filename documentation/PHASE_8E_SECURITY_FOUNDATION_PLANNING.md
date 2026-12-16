# PHASE 8E - SECURITY FOUNDATION PLANNING

**Project:** OJEK ONLINE
**Phase:** 8E
**Date:** 2026-12-15
**Mode:** READ-ONLY AUDIT + DOCUMENTATION PLANNING
**Status:** SECURITY FOUNDATION PLANNING DOCUMENTED - IMPLEMENTATION NOT AUTHORIZED

## 1. Purpose and Boundary

This document records the Phase 8E security foundation planning review for OJEK ONLINE. It consolidates existing documented security decisions, identifies unresolved security decisions, maps dependencies, and defines evidence requirements before any technical security implementation is considered.

This is a planning artifact only.

- No security mechanism was implemented.
- No backend/frontend source code, configuration, .env, secret, SQL/DDL, migration, schema, seed, fixture, database connection, runtime security configuration, or deployment asset was changed.
- No authentication, authorization, middleware, provider, wallet, notification, or reporting runtime work was performed.
- No intrusive security testing was performed.

## 2. Canonical Sources Reviewed (Read-Only)

| Source | Relevance |
|---|---|
| documentation/PHASE_8_OWNER_SCOPE_DECISION.md | Phase 8 planning-only boundary; OD-8-01..OD-8-10. |
| documentation/PHASE_8_OWNER_DECISION_RECORD.md | Q-ODR-001..Q-ODR-021 recorded decisions and exact reasons. |
| documentation/PHASE_8_OWNER_DECISION_MASTER_REGISTER.md | Decision-to-gate mapping and blocker summary. |
| documentation/PHASE_8_OWNER_DECISION_PRIORITY_MATRIX.md | Dependency-based readiness ordering. |
| documentation/PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md | Pre-authorization prerequisites and non-authorization statement. |
| documentation/PHASE_8_SCOPE_AND_READINESS_PLAN.md | Phase 8 staging and gate baseline. |
| documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md | Backend architecture, API boundary, middleware/error/logging/security planning baseline. |
| documentation/PHASE_8B_01_DATABASE_INVENTORY.md | Sensitive-data inventory and conceptual table/risk notes. |
| documentation/PHASE_8B_02_CONCEPTUAL_ERD.md | Conceptual entity boundaries (wallet/payment/rating/location/docs). |
| documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md | Candidate table-level conceptual security/privacy notes. |
| documentation/PHASE_8B_04_DATABASE_DECISION_REVIEW.md | Database decision conflicts and unresolved items. |
| documentation/PHASE_8C_03_DATABASE_SECURITY_GOVERNANCE_READINESS.md | DB security/governance gaps and UNVERIFIED controls. |
| documentation/PHASE_8C_05_DATABASE_GATE_DECISION_READINESS.md | Gate readiness decision context. |
| documentation/PHASE_8C_FINAL_READINESS_ASSESSMENT.md | Phase 8C no-go readiness verdict. |
| documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md | /api/v1 contract pattern, validation/error/idempotency conventions. |
| documentation/PHASE_7D_07_SECURITY_REVIEW_CHECKLIST.md | Security review checklist baseline (pending evidence). |
| documentation/PHASE_7D_07B_SECURITY_REVIEW_REPORT.md | Prior security review findings and open evidence items. |
| documentation/PHASE_7D_CONSOLIDATED_CR10_SECURITY_ASSESSMENT.md | CR-10 UNASSESSED context. |
| documentation/POST_PHASE_7D_OWNER_REVIEW.md | CR/G/TD baseline and synthetic-data policy context. |

No duplicate Phase 8E canonical document existed before this file was created.

## 3. Architecture Baseline (Preserved)

| Item | Baseline |
|---|---|
| Clients | Customer (Flutter), Driver (Flutter), Admin (React/Vite), Manager (React/Vite, read-only). |
| Backend | Node.js + Express. |
| Database | MySQL. |
| System of record | Backend owns business rules, validation, authorization decisions, state transitions, and audit-relevant definitions. |
| Data access | Clients must not connect directly to MySQL. |
| API prefix | /api/v1. |
| Phase 8 posture | Planning/review/documentation only; no implementation authorization. |

## 4. Owner Decision Baseline Preserved (Q-ODR-001..Q-ODR-021)

All Q-ODR-001 through Q-ODR-021 remain recorded as decided in the Owner Decision Record and Review Package. This Phase 8E plan does not reopen or alter them.

Security-relevant decisions preserved:

| Decision | Recorded choice | Security planning implication |
|---|---|---|
| Q-ODR-011 | OPTION A - Minimal Driver document metadata and controlled private-storage references | Document security must minimize metadata, isolate sensitive content, and prohibit exposure in logs/ordinary responses. No storage implementation authorized. |
| Q-ODR-012 | OPTION A - Four primary roles: Customer, Driver, Admin, Manager read-only | RBAC boundary must be limited to four roles; Manager mutation is prohibited; no permission/middleware implementation authorized. |
| Q-ODR-013 | OPTION A - Authentication lifecycle remains deferred / BLOCKED | Authentication remains deferred/blocked. No password/OTP/session/credential/token runtime work, no implementation-ready auth flow. |
| Q-ODR-014 | OPTION A - Security and Operations as audit co-owners with clear accountability and reviewer separation | Audit governance requires co-ownership and reviewer separation conceptually; no individual appointments/retention periods/operational controls invented. |
| Q-ODR-015 | OPTION A - In-app notifications only | No external push/SMS/WhatsApp/email/provider activation; notification security scope is in-app only. |
| Q-ODR-016 | OPTION A - TD17-01 custodian Bachtiar Dwi Indrianto (coordination/environment confirmation only) | Custodian role does not grant DB activation/admin/credentials/secret/production access/schema/DDL/migration/implementation authority. |
| Q-ODR-018 | OPTION A - Privacy lifecycle policy framework before implementation | Privacy policy framework is required before implementation; no retention durations or legal/compliance approval claimed. |
| Q-ODR-019 | OPTION A - Prepare synthetic-data provenance and isolation evidence package | Evidence package must be prepared; no false real-transaction/integration claims; synthetic business data not labeled DEMO solely because synthetic. |
| Q-ODR-020 | OPTION A - Proceed with independent specialist reviewer appointment | Appointment decision recorded only; reviewer identity "-" is NOT YET IDENTIFIED / PENDING; acceptance PENDING; actual validation PENDING. |
| Q-ODR-021 | OPTION A - Dependency-based readiness sequence; independent documentation may proceed in parallel | Security planning can proceed in parallel with other independent docs; no implementation auto-authorized. |

Related preserved decisions: Q-ODR-005 (Order/Payment lifecycle separated), Q-ODR-007 (percentage-based commission conceptual only), Q-ODR-008 (Wallet conceptual scope, simulation-only), Q-ODR-009 (Rating INACTIVE_MVP), Q-ODR-010 (Merchant Admin-managed, no Merchant account).

## 5. Gate and Risk Baseline (Unchanged)

| Gate / item | Baseline status (unchanged) |
|---|---|
| CR-01 through CR-12 | OPEN |
| CR-09 | UNASSESSED |
| CR-10 | UNASSESSED |
| G01-G10 | NOT MET |
| TD-08 | IMPLEMENTATION BLOCKED |
| TD-09 | IMPLEMENTATION BLOCKED |
| TD-16 | PROPOSED / NOT APPROVED |
| TD17-01 | Custodian recorded (Bachtiar Dwi Indrianto, coordination/environment confirmation only); environment confirmation evidence PENDING |
| TD-17 | Partial approvals only |
| Independent Specialist Validation | PENDING (Q-ODR-020 appointment decision recorded; reviewer identity/acceptance/validation PENDING) |
| Phase 8 technical implementation | NOT AUTHORIZED |

This planning document does not lower severity, close findings, or change any gate status.

## 6. Security Foundation Architecture and Boundaries

### 6.1 Trust boundaries

| Boundary | Trust level | Security requirement (planning) | Status |
|---|---|---|---|
| Customer/Driver Flutter clients | Untrusted | All input validated server-side; no direct DB; no secrets embedded as authority; auth decisions server-side. | Proposed requirement; implementation NOT AUTHORIZED. |
| Admin/Manager React/Vite clients | Untrusted | Same server-side enforcement; Manager UI restrictions are not sufficient alone; backend must enforce read-only. | Proposed requirement; implementation NOT AUTHORIZED. |
| Backend /api/v1 | Trusted enforcement point (design intent) | Centralize validation, authz, error sanitization, audit event emission, rate controls. | Planning baseline exists in 8A; no runtime claim. |
| MySQL | Privileged data store | Least privilege, no client direct access, protected credentials, controlled migrations/backups. | UNVERIFIED/BLOCKED. |
| Controlled private storage for driver docs (future) | Sensitive restricted zone | Private references only, access control, no public URLs by default, no logs/ordinary responses. | Conceptual only; no storage implementation authorized. |
| External providers (payment/bank/QRIS/e-wallet/maps/notification) | Out of scope / inactive | No active integration; no claims of operational connectivity. | Preserved by OD-8-10/Q-ODR-008/Q-ODR-015. |

### 6.2 Security architecture principles (planning)

| Principle | Existing documented decision/baseline | Proposed security requirement | Evidence required | Dependency | Status |
|---|---|---|---|---|---|
| Deny by default | 8A baseline | All protected endpoints deny unless explicitly authenticated/authorized by approved rules. | Endpoint-level authz matrix + review record. | Q-ODR-012, TD-10/26/29, Q-ODR-013 gate path. | Proposed; blocked. |
| Server-side enforcement | 8A/Phase 8 baseline | Client-side role/UI checks are non-authoritative; backend enforces all access. | Code/design review evidence (future). | Backend implementation authorization. | Proposed. |
| Least privilege | 8A/8C-03 | DB/users/services get minimum required access. | Role/grant matrix, secret access records. | TD17-01 env confirmation, TD-17, ops evidence. | UNVERIFIED. |
| Data minimization | Q-ODR-011, Q-ODR-018, 8B inventory | Collect/store only required fields; no sensitive docs in logs/responses. | Field classification + API/schema review. | Q-ODR-018 framework details. | Proposed. |
| Sensitive-data non-disclosure | 8A/8D/7D security review | No secrets/tokens/OTPs/credentials/PII/sensitive doc content in errors/logs. | Logging/error redaction review evidence. | Implementation + review. | Proposed/partially planned. |
| Separation of duties | Q-ODR-014, Q-ODR-016, Q-ODR-020 | Security/Ops audit co-ownership; custodian coordination-only; independent reviewer separate from evidence preparers/approvers. | RACI/governance record, ISV record. | Owner/governance actions. | Partially recorded. |
| Simulation boundary | Q-ODR-005/007/008, OD-8-10 | No real money/provider/gateway/settlement/credentials. | UI/API/doc review evidence. | Product/design review. | Recorded conceptual boundary. |

## 7. Authentication Deferred/Blocker Assessment (Q-ODR-013)

Q-ODR-013 is OPTION A: authentication lifecycle remains deferred / BLOCKED. TD-08 and TD-09 remain IMPLEMENTATION BLOCKED. CR-10 remains UNASSESSED.

### 7.1 Assessment

| Area | Existing documented decision | Proposed security requirement (documentation-only) | Unresolved decision / blocker | Evidence required before reconsideration | Status |
|---|---|---|---|---|---|
| Authentication lifecycle | Q-ODR-013 A (deferred/BLOCKED); TD-08/TD-09 BLOCKED. | Define lifecycle states only in a future approved design package (registration, verification, active, suspended, recovery, revocation) without implementing. | Lifecycle policy, state transitions, actor permissions. | Owner-approved auth design scope, TD-08/TD-09 gate path, CR-10 evidence package, security review. | BLOCKED. |
| Credential handling | No credential runtime approved. | No plaintext credentials; no credentials in logs/docs/UI/errors; secrets handling process required. | Credential types and storage model. | Secret-handling evidence, security review, approved design. | BLOCKED. |
| Password storage | No password implementation approved. | If ever approved later, use industry-standard one-way hashing with per-user salt and approved parameters; never store plaintext/reversible passwords. | Password policy, reset flow, hash parameters, library choice. | Approved security design + independent review + gate reopening. | BLOCKED / NOT DECIDED. |
| Session lifecycle | TD-08/TD-09 BLOCKED. | Sessions/tokens must have defined issuance, expiry, rotation, revocation, and logout semantics before implementation. | Session model (opaque/JWT/hybrid), TTLs, revocation store. | Design decision record, threat review, tests/evidence later. | BLOCKED. |
| Token lifecycle (if applicable) | No token runtime approved. | Short-lived access tokens; revocable refresh/session mechanism if used; no token in URLs/logs. | Token format, TTL, rotation, revocation. | Approved design + security review. | BLOCKED. |
| Login/logout boundaries | No auth runtime. | Explicit login/logout endpoints only after approval; logout invalidates active session/token scope. | Endpoint contracts and failure behavior. | 8D contract + security review. | BLOCKED. |
| Account recovery | Not approved. | Recovery requires verified identity channel and abuse controls; no insecure reset links/tokens. | Recovery channel/policy. | Owner/security decision + evidence. | BLOCKED. |
| OTP boundaries | TD-09/CR-10 context unresolved. | OTP generation/verification/delivery/rate-limit/expiry/attempt limits must be defined and reviewed before any implementation. | OTP channel, TTL, attempts, hashing/storage. | TD-09 decision package, CR-10 evidence, security review. | BLOCKED / UNASSESSED. |
| Authentication failure handling | 8A error-handling baseline exists conceptually. | Generic failure messages; no user-enumeration; consistent codes; audit event on suspicious failures. | Error code catalog for auth states. | Contract review + security testing evidence later. | Proposed; blocked. |
| Account lockout / abuse protection | CR-03/8A mention rate limiting baseline. | Threshold-based lockout/rate limiting/cooldown for login/OTP/recovery; avoid permanent DoS. | Thresholds, unlock process, monitoring. | Security policy + evidence. | UNRESOLVED. |
| Session revocation | 8A mentions revocation hook conceptually. | Support admin/user-initiated revocation and credential-compromise response. | Revocation triggers and propagation. | Design + ops runbook. | BLOCKED. |
| Credential exposure prevention | 8A/7D require redaction. | Redact credentials/secrets/OTP/tokens from logs, traces, errors, analytics, exports. | Logging fields and redaction rules. | Log review evidence. | Proposed. |

### 7.2 Authentication reconsideration prerequisites

Authentication may be reconsidered for design review only when, at minimum: Q-ODR-013 decision remains respected (currently deferred/BLOCKED), TD-08/TD-09 gate path is formally opened by Owner/governance, CR-10 evidence package is prepared and reviewed, threat/privacy review is completed, and independent specialist validation scope includes auth. No implementation authorization is granted by this document.

## 8. Authorization and RBAC Boundary Matrix

Q-ODR-012 establishes four primary roles: Customer, Driver, Admin, Manager read-only. TD-10/TD-26/TD-29 remain unresolved.

### 8.1 Role boundary matrix

| Role | Allowed (conceptual) | Denied (conceptual) | Ownership boundary | Status |
|---|---|---|---|---|
| Customer | Own profile, own orders/payments/wallet history/notifications as approved. | Other users' data; admin/manager functions; driver-only functions; direct DB. | Self-owned records only; backend-enforced ownership. | Decision recorded; implementation NOT AUTHORIZED. |
| Driver | Own profile, own documents metadata/status as permitted, own assigned orders/trips/earnings as approved. | Other drivers/customers data; admin/manager functions; payment/wallet admin actions. | Self-owned and assigned records only. | Decision recorded; implementation NOT AUTHORIZED. |
| Admin | Operational management functions explicitly approved (including Merchant management per Q-ODR-010). | Merchant account impersonation (no merchant account), unauthorized secret/DB access, bypass audit controls. | Admin actions require least privilege and audit logging. | Decision recorded; permission matrix UNRESOLVED. |
| Manager | Read-only operational/business views and approved CSV exports (MGR-003/004/005/006/007/010 when available/implemented). | Any mutation of operational data, status changes, approvals, user/admin actions, configuration changes. | Read scope only; export copies available/authorized data only. | Decision recorded; enforcement UNRESOLVED. |

### 8.2 RBAC requirements

| ID | Requirement | Existing baseline | Unresolved | Evidence required | Dependency | Status |
|---|---|---|---|---|---|---|
| RBAC-01 | Four-role model only | Q-ODR-012 | No merchant role/account | Decision record (exists) | None | Recorded. |
| RBAC-02 | Manager read-only enforcement server-side | Q-ODR-012, 8A, 8D | Endpoint/action matrix | Authz matrix + negative tests evidence (future) | TD-10/26/29, auth gate path | Proposed/blocked. |
| RBAC-03 | Resource ownership checks | 8A conceptual | Ownership rules per resource | Resource matrix + review | Domain contracts | Unresolved. |
| RBAC-04 | Admin privilege boundaries | Q-ODR-010/012 | Permission granularity | Admin permission matrix | TD-10/26/29 | Unresolved. |
| RBAC-05 | Cross-user access prevention | 8A/7D findings | Object-level authorization rules | IDOR-focused review evidence (future) | Implementation auth | Unresolved. |
| RBAC-06 | Separation of duties | Q-ODR-014/016/020 | Named accountable assignees for operations | RACI/evidence records | Governance actions | Partial. |
| RBAC-07 | Deny-by-default for unknown role/client/action | 8A | Default policy implementation details | Code/review evidence (future) | Implementation auth | Proposed. |

## 9. API Security Requirement Matrix (/api/v1)

| ID | Area | Existing baseline | Proposed security requirement | Unresolved decision | Evidence required | Dependency | Status |
|---|---|---|---|---|---|---|---|
| API-01 | Request validation | 8A/8D require schema validation. | Validate path/query/body/content-type/size; reject unknown unsafe fields per contract. | Schema ownership per endpoint. | Contract + validation test evidence (future). | 8D contracts. | Proposed. |
| API-02 | Response minimization | 8A/8D safe response rules. | Return minimum fields required; no internal IDs/secrets/tokens/sensitive docs unless required and authorized. | Field-level response allowlists. | Response schema review. | Domain contracts. | Proposed. |
| API-03 | Error consistency | 8A/8D error envelope. | Stable safe error codes/messages; no stack traces/SQL/secrets/PII; consistent 401/403/404/409/422/429/500 mapping per contract. | Final per-endpoint mapping. | Contract/security review. | 8D. | Proposed. |
| API-04 | Sensitive info disclosure | 7D/8A redaction baseline. | Redact secrets/OTP/tokens/credentials/document contents from logs/errors/responses. | Redaction catalog. | Log/error review evidence. | Logging implementation later. | Proposed. |
| API-05 | Abuse/rate limiting | 8A baseline; CR-03 OPEN. | Rate limit auth-sensitive/public/high-risk endpoints; idempotency for side effects. | Thresholds and store. | Policy + test evidence. | Infra/config decisions. | UNRESOLVED. |
| API-06 | Authorization checks | Q-ODR-012/8A. | Every protected resource enforces authentication (when enabled) + role + ownership + read-only constraints. | Auth gate, permission matrix. | Negative authorization tests. | TD-08/09/10/26/29. | BLOCKED. |
| API-07 | Request tracing | 8A requestId. | Request/correlation ID in logs and error envelope; no PII in IDs. | Log sink/retention. | Observability evidence. | Ops decisions. | Proposed. |
| API-08 | Versioning | /api/v1 baseline. | Security-sensitive changes require contract versioning/review; no silent breaking authz changes. | Version lifecycle policy. | Contract governance record. | 8D/architecture governance. | Proposed. |
| API-09 | CORS/security headers | 8A/8D mention Helmet/CORS. | Explicit origin allowlist per environment; secure default headers; no wildcard CORS with credentials. | Allowed origins per env. | Config review evidence. | Env separation. | Proposed. |
| API-10 | Injection/input handling | 7D checklist/8A. | Parameterized DB access only; no dynamic SQL from untrusted input; strict type/format validation. | Query layer standards. | Code review/SAST evidence later. | Backend implementation. | Proposed. |
| API-11 | Idempotency | 8D/8A. | Mutation endpoints that create side effects define idempotency key behavior. | Storage/TTL semantics. | Contract + tests. | Domain decisions. | Proposed. |
| API-12 | Manager CSV/export boundary | Q-ODR-017, 8A. | CSV exports only for approved Manager screens/data; no fabricated rows/totals; read-only. | Export schema per screen. | Data-lineage/evidence review. | 8D/analytics contracts. | Proposed. |

## 10. Data Protection and Privacy Requirement Matrix (Q-ODR-018)

Q-ODR-018 requires a privacy lifecycle policy framework before implementation. No retention durations or legal/compliance approval are claimed.

| Lifecycle area | Existing baseline | Proposed requirement | Unresolved decision | Evidence required | Dependency | Status |
|---|---|---|---|---|---|---|
| Collection | 8B inventory identifies PII/sensitive domains. | Collect minimum data needed for approved function; classify fields before schema/API implementation. | Field-level data map. | Data classification register. | Q-ODR-018 framework. | Proposed. |
| Purpose/use | Purpose implied by domain docs. | Document purpose per data class; prohibit secondary use without decision. | Purpose registry owner. | Approved policy record. | Owner/Legal/Privacy review. | Unresolved. |
| Minimization | Q-ODR-011 minimal driver metadata. | Store references/metadata, not unnecessary sensitive content. | Allowed metadata fields. | Schema/contract review. | Q-ODR-011, 8B/8D. | Proposed. |
| Access control | Q-ODR-012 RBAC baseline. | Role/ownership-based access; least privilege; Manager read-only. | Access matrix details. | Authz matrix/review. | Q-ODR-012, TD-10/26/29. | Unresolved. |
| Storage protection | 8C-03 UNVERIFIED. | Encryption in transit for network paths; encryption at rest where supported; secret isolation; no sensitive docs in public storage. | Storage controls by environment. | Infra/security evidence. | TD17-01/TD-17/Ops. | UNVERIFIED. |
| Retention | D-05/Q-ODR-018: no durations decided. | Define retention classes and review/approval path before implementation. | Retention durations/owners. | Approved retention schedule. | Owner/Legal/Privacy. | UNRESOLVED. |
| Deletion/anonymization | 8C-03/8B-04 TBD. | Define deletion/anonymization triggers and accountable owner before implementation. | Triggers, legal hold, method. | Policy + runbook evidence. | Q-ODR-018. | UNRESOLVED. |
| Accountability | Q-ODR-014 co-ownership. | Assign accountable owners and reviewer separation for privacy/security decisions. | Named operational assignees. | Governance record. | Owner action. | Partial. |
| Sensitive data handling | 8B identifies PII/docs/location/payment context. | Mask/redact in logs/exports; restrict raw access. | Masking rules. | Log/export review. | 8A/8D implementation later. | Proposed. |
| Privacy incident handling | No evidence. | Define incident reporting/escalation path before production-like operation. | Incident owner/runbook. | Incident procedure record. | Ops/Security. | UNRESOLVED. |

## 11. Driver Document Protection Requirements (Q-ODR-011)

| Requirement | Existing baseline | Proposed control | Evidence required | Dependency | Status |
|---|---|---|---|---|---|
| Minimal metadata only | Q-ODR-011 recorded. | Store only document type, status, verification timestamps/actor refs, and controlled storage reference as approved. | Field allowlist in schema/contract. | 8B/8D decisions. | Recorded/proposed. |
| Controlled private-storage references | Q-ODR-011 recorded. | References point to private controlled storage; no public bucket/object URL by default. | Storage design review + config evidence. | Future storage decision. | NOT AUTHORIZED. |
| Access restrictions | RBAC baseline. | Only authorized Admin/verification workflow roles and owning Driver (metadata/status only) may access as approved. | Access matrix + tests. | Q-ODR-012, TD-10/26/29. | Unresolved. |
| No sensitive content in ordinary API responses | Q-ODR-011. | APIs return metadata/status/reference identifiers only where needed; never raw document content. | Response schema review. | 8D. | Proposed. |
| No sensitive content in logs | Q-ODR-011, 8A. | Logs exclude document images/contents/identifiers beyond safe IDs. | Redaction test/review. | Logging implementation. | Proposed. |
| Verification accountability | 8B/8A conceptual. | Verification actions require actor identity, timestamp, reason/audit event. | Audit event schema. | Q-ODR-014, audit design. | Proposed. |
| Pre-implementation evidence | Q-ODR-011/018/021. | Storage threat review, access policy, retention/deletion decision, and environment controls required before any storage implementation. | Approved review package. | TD-17/ISV/Ops. | Required. |

## 12. Audit and Security Logging Governance (Q-ODR-014)

### 12.1 Governance

| Item | Existing baseline | Proposed requirement | Unresolved | Evidence required | Status |
|---|---|---|---|---|---|
| Co-ownership | Q-ODR-014: Security and Operations co-owners. | Security and Operations jointly own audit policy/governance. | Named assignees not recorded. | RACI/ownership record. | Recorded (conceptual). |
| Accountability | Q-ODR-014 requires clear accountability. | One accountable owner per audit domain (access, retention, review, incident response) documented. | Actual assignees. | Governance record. | Unresolved. |
| Reviewer separation | Q-ODR-014 requires reviewer separation. | Reviewer must be independent from implementer/operator being reviewed. | Reviewer assignment. | Review record. | Unresolved. |
| Retention | D-05/8B-04 TBD. | Retention period decided by Owner/Legal/Security before implementation. | Period and legal basis. | Approved retention policy. | UNRESOLVED. |

### 12.2 Security event categories (planning)

| Category | Examples (conceptual) | Minimum safe fields | Sensitive fields excluded |
|---|---|---|---|
| Authentication/security access | Login success/failure, logout, session revoke, lockout, unauthorized access attempt. | timestamp, requestId, actor role/id (if available), action, result, source IP where lawful/approved. | passwords, OTPs, tokens, secrets, full credentials. |
| Authorization/admin action | Role change attempt, admin data mutation attempt, Manager export request, permission denial. | actor, role, action, target type/id, result, reason code. | sensitive payload content, secrets. |
| Data access/change | Driver document verification status change, sensitive profile access, report export generation. | actor, object type/id, action, before/after status (non-sensitive), timestamp. | document contents, raw PII beyond necessary IDs. |
| Financial simulation events | Simulated top-up/order payment/withdrawal/commission calculation record events. | actor, simulated transaction type/id, status, timestamp, correlation/order id. | real bank/card/credential data (must not exist). |
| System/security ops | Config gate denial, DB-disabled access attempt, rate-limit trigger, integrity alert. | service, event, severity, requestId, timestamp. | secrets, connection strings, PII. |

No operational audit trail is claimed. udit.js helper presence (8A) is not evidence of an operational audit trail.

## 13. Synthetic Data and Environment Isolation (Q-ODR-019)

| Area | Existing baseline | Proposed requirement | Evidence required | Dependency | Status |
|---|---|---|---|---|---|
| Synthetic provenance | Q-ODR-019, CR-09 UNASSESSED. | Evidence package documents source/generation method, approval, scope, and dataset inventory. | Provenance record + artifact hashes/inventory. | Data steward/QA/Owner. | UNRESOLVED. |
| Separation from real data | Q-ODR-019. | Synthetic datasets must not contain real personal/financial data; no production dumps reused without approved anonymization process (none approved). | Data scan/review record. | Privacy review. | UNRESOLVED. |
| Environment isolation | 8C-01/03 UNVERIFIED. | Separate env configs/credentials/data stores; no shared prod/demo DB. | Environment/access evidence. | TD17-01, Ops. | UNVERIFIED. |
| Secret/credential isolation | 8C-03 UNVERIFIED. | Separate secrets per env; no secrets in repo/docs. | Secret manager/process evidence. | Ops/Security. | UNVERIFIED. |
| No accidental real financial transactions | Q-ODR-008 simulation-only, OD-8-10. | No real provider credentials/endpoints; simulated flows clearly labeled; payment/wallet integrations inactive. | Config review + UI/API disclosure review. | Product/Backend review. | Proposed. |
| Evidence acceptance | G01-G10 NOT MET, CR-09 UNASSESSED. | CR-09 evidence reviewed before test-readiness claims. | Review record. | Independent review. | PENDING. |

Synthetic business data must remain realistic and must not be labeled DEMO solely because it is synthetic. Simulated or unavailable functionality must still be disclosed clearly.


## 14. Financial and Wallet Security Boundary (Q-ODR-005 / Q-ODR-007 / Q-ODR-008)

Q-ODR-005 separates Order and Payment lifecycles (conceptual). Q-ODR-007 selects percentage-based platform commission from Order Base Value (conceptual only; no percentage/amount/formula/rounding/settlement/base-value definition approved). Q-ODR-008 approves OJEK Wallet as conceptual scope only and simulation-only.

| Area | Existing documented decision | Proposed security boundary requirement | Unresolved decision / dependency | Evidence required | Status |
|---|---|---|---|---|---|
| Order / Payment lifecycle separation | Q-ODR-005 OPTION A. | Payment state must not be conflated with order fulfillment state; state transitions require explicit rules and audit events. | Final state model and allowed transitions. | State-machine design review. | Recorded conceptual boundary. |
| Commission model | Q-ODR-007 OPTION A. | Commission is conceptual percentage from Order Base Value only; no runtime calculation or settlement. | Base value definition, percentage, rounding, settlement, tax/fee treatment. | Owner/finance decision record. | Recorded conceptual only; UNRESOLVED for implementation. |
| Internal wallet scope | Q-ODR-008 OPTION A. | Wallet is internal simulated ledger-domain concept only; distinct from order payment lifecycle. | Ledger model, balance rules, reconciliation, fraud/abuse controls. | Design + security/privacy review. | Recorded conceptual only. |
| Simulated balance changes | Q-ODR-008 simulation-only. | Any balance change must be labeled/sourced as simulation, traceable to a simulated event, and non-real. | Event model and immutable history rules. | Data model review + disclosure review. | Proposed. |
| Simulated top-ups | Q-ODR-008. | Top-up is simulation via bank transfer/e-wallet external simulation only; no real provider connection or credential. | Simulation flow boundaries and user disclosures. | UI/API contract review. | Proposed. |
| Simulated order payments | Q-ODR-005/008. | Order payment uses simulated internal flow; no real capture/settlement/refund. | Refund/adjustment policy (if ever). | Contract/state-machine review. | Proposed. |
| Simulated withdrawals | Q-ODR-008. | Withdrawal is simulated only; no payout to real bank/e-wallet account. | Withdrawal limits, approval rules, abuse controls. | Policy/design review. | Proposed. |
| Wallet transaction history | Q-ODR-008. | History shows simulated transactions only; immutable auditability preferred in design. | History schema and access rules. | Design review. | Proposed. |
| Real-money prohibition | Q-ODR-008, OD-8-10. | No claims of real money movement, real balance custody, real settlement, or real provider integration. | None (explicitly prohibited). | UI/copy/API review evidence. | Mandatory boundary. |
| Provider/integration prohibition | OD-8-10, Q-ODR-008. | No bank, QRIS, payment gateway, or external e-wallet integration/credentials/endpoints. | None (not authorized). | Config/repo review evidence. | Mandatory boundary. |
| Accounting/ledger finalization | Q-ODR-007/008. | No final ledger/accounting/settlement rules implemented or implied. | Accounting model and controls. | Owner/finance/legal review. | UNRESOLVED. |

## 15. Notification Security Boundary (Q-ODR-015)

Q-ODR-015 selects in-app notifications only. No external push/SMS/WhatsApp/email/provider activation.

| ID | Requirement | Existing baseline | Unresolved decision | Evidence required | Dependency | Status |
|---|---|---|---|---|---|---|
| NOTIF-01 | In-app channel only | Q-ODR-015, OD-8-10. | None. | Contract/config review shows no external provider. | None. | Recorded. |
| NOTIF-02 | Notification ownership | 8B/8D conceptual. | Ownership mapping per user/role. | Authz/resource matrix. | Q-ODR-012. | Proposed. |
| NOTIF-03 | User data isolation | Q-ODR-012. | Tenant/user isolation rules. | Negative access tests (future). | Authz implementation gate. | Proposed. |
| NOTIF-04 | Sensitive content restrictions | 8A/7D redaction. | No secrets/OTP/credentials/document contents/payment credentials in notifications. | Template/content review. | Content policy. | Proposed. |
| NOTIF-05 | Authorization boundaries | Q-ODR-012. | Users see only own notifications; Admin actions audited. | Authz matrix. | TD-10/26/29. | Unresolved. |
| NOTIF-06 | Notification history access | 8B/8D conceptual. | Retention/access period and pagination rules. | Retention decision + API review. | Q-ODR-018. | Unresolved. |
| NOTIF-07 | No external provider activation | Q-ODR-015. | None. | Repo/config review. | None. | Mandatory boundary. |

## 16. Gate and Risk Reconciliation

The following baseline is preserved unchanged. This Phase 8E planning document does not lower severity, close findings, or change gate status.

| Item | Baseline status (unchanged) | 8E reconciliation note |
|---|---|---|
| CR-01 through CR-12 | OPEN | No CR closed. Security planning identifies evidence gaps but does not satisfy CR evidence/acceptance. |
| CR-09 | UNASSESSED | Q-ODR-019 records evidence-package decision only; actual evidence package and review remain required. |
| CR-10 | UNASSESSED | Q-ODR-013 keeps auth lifecycle deferred/BLOCKED; no auth design/implementation evidence produced. |
| G01-G10 | NOT MET | No acceptance evidence completed by this planning. |
| TD-08 | IMPLEMENTATION BLOCKED | Auth lifecycle deferred/blocked. |
| TD-09 | IMPLEMENTATION BLOCKED | OTP/auth lifecycle deferred/blocked. |
| TD-16 | PROPOSED / NOT APPROVED | No physical schema/DB implementation approved. |
| TD17-01 | Custodian recorded (Bachtiar Dwi Indrianto, coordination/environment confirmation only); environment confirmation evidence PENDING | No environment confirmation performed. |
| TD-17 | Partial approvals only | No full DB/migration gate approval. |
| Independent Specialist Validation | PENDING | Q-ODR-020 recorded decision to proceed; reviewer identity "-" NOT YET IDENTIFIED / PENDING; acceptance PENDING; actual validation PENDING. |
| Phase 8 technical implementation | NOT AUTHORIZED | Planning only. |

## 17. Security Risks and Unresolved Decisions Register

| ID | Risk / unresolved item | Source | Impact | Current status | Required next action (planning/evidence) |
|---|---|---|---|---|---|
| SR-01 | Authentication lifecycle deferred/blocked | Q-ODR-013, TD-08/TD-09, CR-10 | No approved identity boundary for protected runtime actions. | BLOCKED / UNASSESSED | Keep deferred; prepare gate-reopening decision package only if Owner requests. |
| SR-02 | No permission matrix / runtime enforcement evidence | Q-ODR-012, TD-10/26/29 | IDOR/cross-role access risk if implemented without matrix. | UNRESOLVED | Define role-resource-action matrix before any authz implementation. |
| SR-03 | No authz middleware/runtime exists (and must not be added now) | 8A/8C-03 | Protected endpoints cannot be considered secure. | NOT AUTHORIZED | Planning only. |
| SR-04 | DB least-privilege and environment isolation unverified | 8C-01/03, TD17-01 | Unauthorized access/data leakage risk. | UNVERIFIED | Environment confirmation + access evidence after gate path. |
| SR-05 | No audit trail operational evidence | Q-ODR-014, 8A/8C-03 | Limited accountability/forensics. | UNRESOLVED | Define audit event catalog and governance evidence. |
| SR-06 | Privacy lifecycle details missing | Q-ODR-018, TD-19/27/28 | Over-collection/retention risk. | UNRESOLVED | Complete privacy framework details and approvals. |
| SR-07 | Driver document storage/handling not implemented or approved | Q-ODR-011 | Sensitive document exposure risk if mishandled later. | NOT AUTHORIZED | Storage threat review + access/retention controls before implementation. |
| SR-08 | Synthetic data provenance/isolation evidence missing | Q-ODR-019, CR-09 | False confidence / contamination risk. | UNASSESSED | Prepare evidence package. |
| SR-09 | Rate-limit/abuse thresholds undefined | CR-03, 8A | Brute force/resource abuse risk. | UNRESOLVED | Define policy and evidence. |
| SR-10 | Financial simulation disclosure/controls can drift | Q-ODR-005/007/008 | Misleading real-money perception. | Controlled by decision; implementation risk remains | Maintain simulation-only labeling and no-provider rule. |
| SR-11 | CSV/reporting data-lineage controls undefined | Q-ODR-017 | Fabricated/misleading reports risk. | UNRESOLVED | Define per-screen data sources and export controls. |
| SR-12 | Independent specialist validation pending | Q-ODR-020, ISV | No independent assurance. | PENDING | Identify reviewer, obtain acceptance, perform validation. |
| SR-13 | TD17-01 environment confirmation pending | Q-ODR-016, TD17-01 | Environment/readiness claims cannot be evidenced. | PENDING | Custodian coordination + environment confirmation evidence. |

## 18. Evidence Acceptance Checklist

| Evidence item | Purpose | Minimum acceptance criteria | Current status |
|---|---|---|---|
| EV-01 Auth gate decision package | Reconsider TD-08/TD-09/CR-10 path | Owner decision record, scope, threat model, no implementation started. | MISSING. |
| EV-02 RBAC matrix | Define allowed/denied actions per role/resource | Covers Customer/Driver/Admin/Manager read-only; includes ownership and negative cases. | MISSING. |
| EV-03 API security contract rules | Standardize validation/error/rate-limit/idempotency | Per-endpoint contract references; no sensitive disclosure. | PARTIAL (8A/8D baseline). |
| EV-04 Privacy lifecycle framework | Q-ODR-018 prerequisite | Collection/use/access/storage/retention/deletion/accountability documented; no false legal approval. | PARTIAL (decision recorded). |
| EV-05 Driver document handling policy | Q-ODR-011 prerequisite | Metadata allowlist, storage reference rules, access/audit rules. | PARTIAL (decision recorded). |
| EV-06 Audit event catalog + governance | Q-ODR-014 prerequisite | Event categories, co-ownership, reviewer separation, redaction rules. | PARTIAL (co-ownership recorded). |
| EV-07 Synthetic data provenance/isolation package | Q-ODR-019 / CR-09 | Inventory, provenance, isolation proof, disclosure rules. | MISSING. |
| EV-08 Environment confirmation record | TD17-01 | Custodian-coordinated evidence of target env state; no secrets exposed. | MISSING. |
| EV-09 Independent specialist validation record | Q-ODR-020 / ISV | Reviewer identified/accepted, scope agreed, report delivered. | MISSING. |
| EV-10 Security review evidence for implementation candidates | CR-02/03/10/12 context | Review notes/tests for authz, validation, logging redaction, rate limits. | MISSING. |

## 19. Dependency-Based Readiness Roadmap (No Implementation)

| Stage | Work (documentation/evidence only) | Depends on | Exit evidence | Blocks |
|---|---|---|---|---|
| S0 (now) | Phase 8E security foundation planning recorded. | Q-ODR baseline. | This document. | None; does not authorize implementation. |
| S1 | Complete RBAC matrix and API security requirement mapping to contracts. | Q-ODR-012, 8D contracts. | EV-02, EV-03. | Any authz implementation planning beyond baseline. |
| S2 | Complete privacy lifecycle framework and driver-doc handling policy details. | Q-ODR-011, Q-ODR-018. | EV-04, EV-05. | Any sensitive-data storage/processing implementation. |
| S3 | Complete audit/logging governance catalog and reviewer-separation record. | Q-ODR-014. | EV-06. | Operational audit claims. |
| S4 | Prepare synthetic-data provenance/isolation evidence package. | Q-ODR-019, TD17-01 coordination. | EV-07. | CR-09 closure/test-readiness claims. |
| S5 | Obtain TD17-01 environment confirmation evidence. | Q-ODR-016 custodian coordination. | EV-08. | DB readiness progression beyond planning. |
| S6 | Appoint/accept independent specialist reviewer and run validation. | Q-ODR-020. | EV-09. | ISV closure/gate movement. |
| S7 | Reconsider auth lifecycle only as decision/gate package. | Q-ODR-013 boundary, TD-08/TD-09, CR-10, S1-S6 evidence as applicable. | EV-01. | Any auth implementation. |
| S8 | Separate formal implementation authorization request (future). | All required gates/evidence/decisions. | Explicit Owner authorization record. | Any technical implementation. |

## 20. Explicit Implementation Authorization Prerequisites

No security implementation is authorized by Phase 8E. Before any future security implementation request may be submitted for formal consideration, the following must exist:

1. Explicit Owner authorization record for the specific implementation scope (separate from planning).
2. Q-ODR-013 gate path resolved for the specific scope (currently deferred/BLOCKED for authentication).
3. TD-08/TD-09/CR-10 status disposition supported by evidence (not by planning text).
4. RBAC/resource-ownership matrix approved for the scope.
5. Privacy lifecycle framework (Q-ODR-018) completed and reviewed.
6. Driver document handling policy and storage controls approved (if in scope).
7. Audit/logging catalog and governance evidence (Q-ODR-014) completed.
8. Synthetic-data provenance/isolation evidence (Q-ODR-019) prepared and reviewed.
9. TD17-01 environment confirmation evidence completed (no secret exposure).
10. Independent specialist validation completed/accepted (Q-ODR-020 actual validation, not decision-only).
11. CR/G/TD gate review confirms no unchanged blocker is contradicted.
12. Security test/review plan approved for the scoped implementation.

Satisfying prerequisites does not itself implement or authorize runtime changes.

## 21. Validation

| Check | Result |
|---|---|
| Q-ODR-001..Q-ODR-021 remain consistent with recorded decisions | PASS (no decision changes made). |
| Q-ODR-013 remains OPTION A and authentication remains deferred / BLOCKED | PASS. |
| Manager remains read-only | PASS. |
| Wallet remains simulation-only | PASS. |
| Rating remains INACTIVE_MVP (Q-ODR-009 preserved) | PASS. |
| In-app notification boundary preserved (Q-ODR-015) | PASS. |
| Existing gates unchanged | PASS (CR-01..CR-12 OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET; TD-08/TD-09 BLOCKED; TD-16 PROPOSED/NOT APPROVED; TD17-01 pending evidence; TD-17 partial; ISV PENDING; Phase 8 technical implementation NOT AUTHORIZED). |
| No implementation files changed | PASS (documentation-only). |
| No secrets/credentials exposed | PASS. |
| No duplicate canonical Phase 8E document created | PASS (new canonical `PHASE_8E_SECURITY_FOUNDATION_PLANNING.md` created once). |
| Proposed requirements distinguished from approved decisions | PASS (tables use existing/proposed/unresolved/evidence/status). |
| Unresolved security issues identified | PASS (Section 17). |

**Phase 8E status:** SECURITY FOUNDATION PLANNING DOCUMENTED - IMPLEMENTATION NOT AUTHORIZED.
