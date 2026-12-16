# PHASE 8F-R2 - RBAC Role-Resource-Action Matrix

**Project:** OJEK ONLINE  
**Date:** 16 December 2026  
**Mode:** Read-only audit and documentation only  
**Status:** RBAC boundaries documented; granular permissions and enforcement remain unapproved; implementation not authorized  
**Revision 2:** F-01 corrected; Merchant ownership retained as conceptual responsibility; executable permission remains unresolved; implementation not authorized

## 1. Executive summary

This document records conceptual role, resource, action, ownership, and access boundaries for the four Owner-approved primary roles: Customer, Driver, Admin, and Manager. It is a planning matrix, not an approved permission registry or an implementation specification.

Q-ODR-012 approves the four-role boundary and Manager read-only status. It expressly leaves detailed permissions and enforcement unapproved. Q-ODR-013 keeps authentication deferred/BLOCKED; this matrix does not define an authentication lifecycle or authorize middleware, route guards, permission storage, database changes, or runtime work.

Every action without an explicit decision remains `TBD`, `CONDITIONAL`, or `BLOCKED`; it is not implicitly granted. The only documented CSV scope is conditional and limited to MGR-003, MGR-004, MGR-005, MGR-006, MGR-007, and MGR-010, when implemented and when actual, available, permitted data exists.

## 2. Scope and non-scope

### In scope

- Conceptual access boundaries for Customer, Driver, Admin, and Manager.
- Resource/action mapping grounded in Owner decisions and project documents.
- Ownership categories, sensitive-data boundaries, unresolved permissions, evidence needs, and implementation dependencies.

Project context retained for this matrix: Customer and Driver apps are Flutter; Admin and Manager dashboards are React/Vite; the shared Node.js/Express backend is the system of record for the MySQL database; clients do not access MySQL directly; the documented API namespace is `/api/v1`. This records architecture context only. The official services are Ojek, Mobil, Makanan, and Kirim; Promo is a separate feature, not a fifth service.

### Out of scope

- Authentication lifecycle, login, registration, password, OTP, session, token, recovery, or credential design.
- Permission keys, policy-engine design, middleware, route implementation, role provisioning implementation, or database permission tables.
- Changes to source, configuration, fixtures, tests, API, database, schema, or migrations.
- Actual access, financial operations, document storage, GPS tracking, provider activation, or audit retention decisions.

## 3. Authoritative decisions and source hierarchy

| Decision/source | Recorded boundary used here | Effect on this matrix |
|---|---|---|
| Q-ODR-012 - OPTION A; `PHASE_8_OWNER_DECISION_RECORD.md` Section 15 | Four primary roles only: Customer, Driver, Admin, Manager; Manager read-only; granular permissions and enforcement not approved. | No additional roles are introduced. Read-only is a restriction, not a complete grant of report/data scope. |
| Q-ODR-013 - OPTION A; same record Section 15 | Authentication lifecycle remains deferred/BLOCKED; no auth design or runtime work. | Role rows are conceptual future boundaries only; authenticated enforcement is not ready. |
| Q-ODR-010 - OPTION A; same record Section 15 | Merchant is Admin-managed; no independent Merchant account/login; no additional permissions invented. | Merchant is a resource, not a role. Admin management ownership does not silently approve each CRUD action. |
| Q-ODR-011 - OPTION A; same record Section 15 | Minimal Driver-document metadata and controlled private-storage references; no sensitive contents in logs or ordinary responses; no storage implementation. | Content access and specific verification actions remain gated/TBD. |
| Q-ODR-014 - OPTION A; same record Section 15 | Security and Operations are conceptual audit co-owners with accountability and reviewer separation. No person, retention period, or operational control is appointed/approved by this decision. | Security and Operations are not system roles. Audit-record access remains TBD. |
| Q-ODR-015 - OPTION A; same record Section 15 | In-app notifications only; no external provider activation. | No SMS, WhatsApp, email, or external push permission is granted. |
| Q-ODR-017 - OPTION A; same record Section 15 | Query-on-demand reporting; CSV restricted to actual/available/permitted data on the six named MGR screens when implemented/available; no fabricated rows/totals/metrics. | Manager export is conditional and cannot expand Manager read access. |
| Q-ODR-008 - OPTION A; same record Section 14 | OJEK Wallet is conceptual and simulation-only; no real money, provider, gateway, settlement, or implementation approval. | No debit/credit, withdrawal approval, settlement, or real financial permission is granted. |
| Q-ODR-009 - OPTION A; same record Section 15 | Rating remains deferred / `INACTIVE_MVP`. | No active rating permissions or fabricated rating records. |
| Q-ODR-018 - OPTION A; same record Section 15 | Privacy lifecycle framework required; retention durations and legal/compliance approval not established. | Field-level access, retention, deletion, and lifecycle permissions remain unresolved. |
| Q-ODR-019 - OPTION A; same record Section 15 | Synthetic-data provenance and isolation evidence package required before relying on synthetic-data readiness claims. | No synthetic-data evidence is treated as accepted by this matrix; evidence remains required. |
| Q-ODR-020 - OPTION A; same record Section 15 | Proceed with independent specialist reviewer appointment only; reviewer identity "-" NOT YET IDENTIFIED / PENDING; acceptance PENDING; actual validation PENDING. | No independent review appointment/acceptance/validation is claimed. |
| Q-ODR-021 - OPTION A; same record Section 15 | Dependency-based readiness sequence; independent documentation may proceed in parallel; no implementation auto-authorized. | This documentation task does not authorize implementation or gate movement. |
| Q-ODR-016 - OPTION A; same record Section 15 | TD17-01 custodian recorded as Bachtiar Dwi Indrianto for coordination/environment confirmation only; no activation/access/secret/production/admin/DDL/migration/implementation authority; environment confirmation evidence PENDING. | Environment/DB readiness evidence remains pending; no environment action authorized. |
| Technical/API planning sources | `TECHNICAL_PLAN.md` Section 9.1 calls its initial permission matrix Proposed; `API_SPECIFICATION.md` Section E.2 describes default-deny and Manager restrictions, but the API document is a draft. | These are planning references, not Owner approval of granular permissions. |

If a planning source conflicts with a recorded Owner decision, the Owner decision controls. Presence of a screen, route, candidate table, or proposed endpoint does not grant access.

## 4. Role definitions

| Role | Conceptual purpose | Approved boundary | Not established |
|---|---|---|---|
| Customer | Customer-facing use of services and access to the customer's own relevant records. | Customer is a primary role. Cross-customer private data is denied. | Exact profile fields, order-state actions, payment detail, promotion redemption, notification, and support permissions. |
| Driver | Driver-facing use of assigned/related operational records and own profile/vehicle/document metadata. | Driver is a primary role. Access to other Drivers' private records is denied. | Offer/assignment rules, state-dependent actions, document-content access, location behavior, and financial-detail scope. |
| Admin | Internal operational role; Merchant records are Admin-managed. | Admin is a primary role; Merchant has no independent account in current scope. | Unrestricted sensitive-data access, granular actions, provisioning, approval authority, and financial/Wallet controls. |
| Manager | Management reporting and analytics. | Read-only; no operational mutation. CSV is subject to Q-ODR-017's narrow conditions. | Complete metric/data-source permission registry and enforcement evidence. |

No Merchant, Super Admin, Finance, Support Agent, or System Operator role is created by this matrix. Where a function has no approved role owner, it remains `TBD` pending Owner decision.

## 5. Permission vocabulary and decision statuses

Actions use only the conceptual vocabulary `CREATE`, `READ`, `UPDATE`, `DELETE`, `EXPORT`, `APPROVE`, `ASSIGN`, and `MANAGE`. An action not listed for a resource is not implicitly available.

| Status | Meaning in this document |
|---|---|
| `ALLOWED` | Explicitly supported by an Owner decision, limited to the stated conceptual scope. It is not implementation authorization. |
| `DENIED` | Explicitly prohibited by an Owner decision or the read-only/private-data boundary. |
| `CONDITIONAL` | Supported only within a stated record, purpose, scope, availability, or other documented condition. |
| `TBD` | No explicit action-level grant/denial or sufficient evidence. Default is no grant. |
| `BLOCKED` | The action depends on an unopened gate or explicitly deferred scope; it must not be implemented or exercised. |

The status describes the conceptual decision boundary. Implementation prerequisites are listed separately so that `ALLOWED` or `CONDITIONAL` is never mistaken for an open technical gate.

## 6. Customer role matrix

`Own` means records attributable to that Customer only. A candidate endpoint or product screen is not evidence that the permission was approved.

| Role | Resource | Action | Status | Ownership and scope | Justification | Source | Unresolved dependency |
|---|---|---|---|---|---|---|---|
| Customer | Own profile | READ | TBD | Own record; permitted fields not specified here. | Product scope includes Customer profile, but no field-level grant is recorded. | PRD customer scope; Q-ODR-012 | TD-08/09 deferred; field/privacy policy and permission detail. |
| Customer | Own profile | UPDATE | TBD | Own record only if later approved; fields and protected attributes undefined. | No granular profile-update decision found. | PRD; `TECHNICAL_PLAN.md` Section 9.1 Proposed | Owner approval and data-field rules. |
| Customer | Other Customer profile/private data | READ, EXPORT | DENIED | No access to another Customer's private record. | Cross-customer personal data is outside the permitted own-record boundary. | Q-ODR-012 role boundary; Synthetic Data/Privacy policy context | None to permit under current scope; any exception requires separate decision. |
| Customer | Service catalog | READ | CONDITIONAL | Only published/available catalog information, if approved and available. | 8D documents candidate read-only service catalog contracts; it is not a final active contract. | OD-8-04; `PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | Contract approval, availability semantics, implementation authorization. |
| Customer | Pricing / fare information | READ | TBD | No field/value scope or final pricing disclosure rule assigned here. | Pricing master and fare snapshot are conceptual; amount/formula decisions remain outside this matrix. | Q-ODR-006; TD-11; `DATABASE.md` | Pricing decisions and approved contract. |
| Customer | Own orders / order history | CREATE, READ, UPDATE, DELETE | TBD | Own-order boundary is a proposed ownership concept; state-specific changes and cancellation are not granted here. | Existing API/technical permissions are Proposed; business transitions have unresolved gates. | `TECHNICAL_PLAN.md` Section 9.1 Proposed; `API_SPECIFICATION.md` draft | Order/cancellation rules, TD-08/09 for identity-bound enforcement, data and service gates. |
| Customer | Other Customer orders/history | READ, UPDATE, DELETE, EXPORT | DENIED | No access outside own records. | Private operational records of another Customer are prohibited. | Q-ODR-012; privacy boundary | None to grant under current scope. |
| Customer | Own order payment details | READ | TBD | Own order only; exact payment fields and exposure are not approved. | Order and Payment lifecycles are conceptually separate; real payment integration is not authorized. | Q-ODR-005; Q-ODR-008; TD-14/34 | Payment-state/data contract, financial decisions, TD-08/09 and relevant gates. |
| Customer | Payment action / real payment instrument | CREATE, UPDATE, DELETE, APPROVE | BLOCKED | No real payment or provider operation. | Payment provider/gateway and settlement are not approved; Wallet is simulation-only. | Q-ODR-005/008; TD-14/34 | Separate Owner decisions, security/financial review, gates, authorization. |
| Customer | Own OJEK Wallet history | READ | CONDITIONAL | Only simulated records actually available and permitted; no real balance assertion. | Conceptual Wallet history is in scope, but schema, ledger, balance rules, and access policy remain open. | Q-ODR-008; `PHASE_8E_SECURITY_FOUNDATION_PLANNING.md` | Wallet design, data availability, authorization decision, TD-16/17. |
| Customer | Wallet balance/transactions | CREATE, UPDATE, DELETE, APPROVE, MANAGE | BLOCKED | Simulation-only; no real money movement, debit/credit authority, withdrawal approval, or settlement. | Owner approved conceptual simulation only. | Q-ODR-005/007/008 | Ledger/accounting/security decisions and separate gates; no implementation currently. |
| Customer | Promotion catalog / own redemption | READ, CREATE | TBD | Any redemption is limited to the Customer's own record; rules and state changes are not granted. | Promo is a feature, but eligibility, redemption and operational rules remain unresolved. | PRD; `DATABASE.md`; `TECHNICAL_PLAN.md` | Promotion rules, pricing/order dependencies, approved data contract. |
| Customer | Own in-app notifications | READ, UPDATE, DELETE | TBD | Own notifications only if later scoped; mutation semantics unresolved. | Q-ODR-015 limits channel to in-app; it does not grant per-role action detail. | Q-ODR-015 | Notification data/access rules and relevant gate. |
| Customer | Own complaints / support cases | CREATE, READ, UPDATE, DELETE | TBD | Own case only; permitted content and state transitions unresolved. | Customer support exists in product/API drafts; no granular permission decision found. | PRD; `API_SPECIFICATION.md` support domain | Workflow, privacy and retention decisions; TD-19/28. |
| Customer | Admin operations, Manager analytics, internal audit records | READ, EXPORT, UPDATE, DELETE, APPROVE, MANAGE | DENIED | No internal operational or management scope. | Role separation and data minimization. | Q-ODR-012; `API_SPECIFICATION.md` Section E.2 draft | None to grant under current role scope. |

## 7. Driver role matrix

`Own` means Driver-owned records. `Assigned/related` is a candidate boundary only; assignment and offer lifecycle are not finalized.

| Role | Resource | Action | Status | Ownership and scope | Justification | Source | Unresolved dependency |
|---|---|---|---|---|---|---|---|
| Driver | Own profile | READ, UPDATE | TBD | Own record; fields and protected attributes unspecified. | Product scope includes Driver profile; detailed permission is not approved. | PRD Driver scope; Q-ODR-012 | TD-08/09, privacy and field-level rules. |
| Driver | Other Driver profile/private data | READ, UPDATE, EXPORT | DENIED | No cross-Driver private-record access. | Explicit privacy boundary in this task and role separation. | Q-ODR-012; privacy policy | None to grant under current scope. |
| Driver | Own vehicles | READ, CREATE, UPDATE, DELETE | TBD | Own vehicle records only; approval/state transitions not granted. | Vehicle registration/management is in product/API context, but detailed access and approval are unresolved. | PRD; `API_SPECIFICATION.md` vehicle/driver domains | TD-10/26/29 where applicable; vehicle/document rules. |
| Driver | Other Driver vehicles | READ, UPDATE, DELETE, EXPORT | DENIED | No access to another Driver's private vehicle record. | Own-record boundary. | Q-ODR-012; privacy boundary | None to grant under current scope. |
| Driver | Own driver-document metadata | READ, UPDATE | TBD | Minimal metadata and controlled private-storage references are the only conceptual data boundary; no role-specific action grant is recorded. | Q-ODR-011 constrains the data model, not Driver permissions. | Q-ODR-011; `PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md` | Verification state, access policy, retention, TD-19/27/28/36, private-storage decision. |
| Driver | Own sensitive document content | READ, EXPORT, UPDATE, DELETE | BLOCKED | No ordinary response/log exposure; no storage implementation or content access grant is made here. | Sensitive document content requires controlled handling not yet approved/evidenced. | Q-ODR-011; `PHASE_8E_SECURITY_FOUNDATION_PLANNING.md` | Privacy/Security review and explicit scoped decision. |
| Driver | Other Driver document metadata/content | READ, EXPORT, UPDATE, DELETE | DENIED | No access to other Drivers' documents or private storage references. | Explicit privacy boundary. | Q-ODR-011/012 | None to grant under current scope. |
| Driver | Order offers / assigned orders | READ | CONDITIONAL | Only an offer or assignment demonstrably related to this Driver; not all orders. | Ownership/assignment is a proposed concept; current assignment rules and states are unresolved. | `TECHNICAL_PLAN.md` Section 9.1 Proposed; API order/matching draft | Matching/offer policy, assignment evidence, TD-08/09, service gates. |
| Driver | Order offer response / assigned-order status | UPDATE, APPROVE, ASSIGN | TBD | No status transition, acceptance rule, or self-assignment authority established. | Driver-facing flows are product context, not an accepted permission matrix. | PRD; `API_SPECIFICATION.md`; TD-12/13 | Owner-approved offer/state rules and server-side authorization evidence. |
| Driver | All orders / unassigned orders / other Driver history | READ, EXPORT, UPDATE, DELETE | DENIED | No global order query or cross-Driver history. | Access is not extended beyond a verified own/assigned relation. | Q-ODR-012; `TECHNICAL_PLAN.md` Section 9.1 Proposed ownership boundary | Assignment policy and evidence; no broad access grant. |
| Driver | Own order history | READ | CONDITIONAL | Only own/assigned completed records, if scope and available fields are approved. | Product history is documented; detail-level access is not yet approved. | PRD; `API_SPECIFICATION.md` history domain | Data scope, TD-19/28, TD-08/09, contract approval. |
| Driver | Own earnings / commission | READ | TBD | No final amount, calculation, statement fields, or period scope is granted. | Percentage-based commission is conceptual; base value and formula remain unresolved. | Q-ODR-007; TD-15/23 | Finance/product decision, source lineage, privacy and authorization review. |
| Driver | Earnings or financial records of other Drivers | READ, UPDATE, EXPORT, APPROVE, MANAGE | DENIED | No other-Driver financial access. | Own-record boundary and minimization. | Q-ODR-007/012 | None to grant under current scope. |
| Driver | Own in-app notifications | READ, UPDATE, DELETE | TBD | Own notification records only if later scoped. | Q-ODR-015 determines channel, not role/action detail. | Q-ODR-015 | Notification access and lifecycle decision. |
| Driver | Own complaints / support cases | CREATE, READ, UPDATE, DELETE | TBD | Own case only; no other Driver's case. | No granular support permission is approved. | PRD; `API_SPECIFICATION.md` support domain | Workflow, privacy and retention decisions. |
| Driver | Live GPS/tracking and location records | READ, UPDATE, ASSIGN, EXPORT | BLOCKED | No active tracking or location access is asserted by this matrix. | Location ingestion and privacy scope remain gated/TBD. | OD-8-05; TD-28; Phase 8B ERD review | Separate scope, privacy/lifecycle decision, service gate and implementation authorization. |
| Driver | Admin/Manager operational data and audit records | READ, EXPORT, UPDATE, DELETE, APPROVE, MANAGE | DENIED | No internal role or cross-role access. | Role separation and least privilege. | Q-ODR-012/014; API Section E.2 draft | None to grant under current scope. |

## 8. Admin role matrix

Admin is not a blanket unrestricted-data role. A documented operational purpose does not itself establish field-level access, an approval action, or a permission to export.

| Role | Resource | Action | Status | Ownership and scope | Justification | Source | Unresolved dependency |
|---|---|---|---|---|---|---|---|
| Admin | Customer records | READ, CREATE, UPDATE, DELETE, APPROVE, EXPORT | TBD | Only an explicitly approved operational purpose and minimum fields could be considered; no unrestricted access. | Customer-management screens/product requirements do not settle granular permissions. | PRD; `DESIGN_ADMIN.md` scope (not permission authority); Q-ODR-012 | TD-10/26/29, privacy/lifecycle and Owner decision. |
| Admin | Driver records | READ, CREATE, UPDATE, DELETE, APPROVE, EXPORT | TBD | Scoped operational purpose; no unrestricted sensitive-field access. | Driver management is a documented Admin domain, but action-level grants remain unapproved. | PRD; `DESIGN_ADMIN.md`; Q-ODR-012 | TD-10/26/29; privacy and role/action matrix approval. |
| Admin | Driver-document metadata | READ, APPROVE, UPDATE | TBD | Minimal metadata and controlled references only if an action is later approved; this row grants no present Admin access. | Q-ODR-011; Admin product context includes a document-verification screen, but screens do not grant permissions. | Q-ODR-011; `DESIGN_ADMIN.md` ADM-06 | Exact metadata, access scope, review trail, retention and approval workflow. |
| Admin | Driver-document content/private object | READ, EXPORT, DELETE, MANAGE | BLOCKED | No content in ordinary response/logs; no storage or privileged retrieval implementation is authorized. | Q-ODR-011 restricts content handling and forbids assuming storage implementation. | Q-ODR-011; TD-19/27/28/36 | Explicit privacy/security decision, access evidence, private-storage and lifecycle gates. |
| Admin | Vehicle records | READ, CREATE, UPDATE, DELETE, APPROVE, EXPORT | TBD | Scope and verification state changes are not granted here. | Admin vehicle/document screens are not permission approval. | PRD; `DESIGN_ADMIN.md`; `PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md` | TD-10/26/29, vehicle workflow decisions. |
| Admin | Merchant records | MANAGE | TBD | Admin-managed conceptual ownership/responsibility only. Executable MANAGE and granular CRUD/approval permissions are unresolved; this row grants no action. | Q-ODR-010 approves the ownership arrangement and explicitly says no additional permissions are invented. | Q-ODR-010; `PHASE_8_OWNER_DECISION_MASTER_REGISTER.md` | Owner-approved action scope, merchant lifecycle, fields, and implementation remain TBD/gated. |
| Admin | Merchant records | CREATE, READ, UPDATE, DELETE, APPROVE, EXPORT | TBD | Admin-managed record only; no independent Merchant identity or credentials. | Granular actions were explicitly not invented by Q-ODR-010. | Q-ODR-010; TD-10/26/29 | Owner-approved action scope and data model/gates. |
| Admin | Menus / food catalog | CREATE, READ, UPDATE, DELETE, APPROVE, MANAGE | TBD | No merchant actor or account implied. | Food/menu operations remain subject to service/domain decisions. | PRD; `DATABASE.md`; `TECHNICAL_PLAN.md` | Business lifecycle and authorization decision. |
| Admin | Service catalog | CREATE, READ, UPDATE, DELETE, APPROVE, MANAGE | TBD | No mutation grant inferred from the 8D read-only catalog contract. | OD-8-04 selects documentation domain, not admin mutation rights. | OD-8-04; `PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` | Service activation/availability and Admin permission decisions. |
| Admin | Pricing / fare configuration | READ, CREATE, UPDATE, DELETE, APPROVE, MANAGE, EXPORT | TBD | No tariff edit or approval scope established. | Pricing snapshot concept does not set values, formula, or permission. | Q-ODR-006; TD-11; TD-29 | Owner/product/finance decisions and permission approval. |
| Admin | Promotions | READ, CREATE, UPDATE, DELETE, APPROVE, MANAGE, EXPORT | TBD | No edit, approval, or redemption override authority established. | Promo is in product scope, but rules and access remain unresolved. | PRD; `DATABASE.md`; TD-29 | Promotion policy, data lifecycle, Owner decision. |
| Admin | Orders / assignments / operational status | READ, CREATE, UPDATE, DELETE, APPROVE, ASSIGN, MANAGE, EXPORT | TBD | Purpose, record scope, and allowed state transitions not established. | Admin monitoring/operations screens do not grant actions; assignment workflow remains unresolved. | `DESIGN_ADMIN.md`; `TECHNICAL_PLAN.md` Section 9.1 Proposed; TD-12/13 | Owner-approved workflow, TD-10/26/29, service gates. |
| Admin | Payments / transactions | READ, UPDATE, APPROVE, MANAGE, EXPORT | BLOCKED | No real-money operations, settlement, or unrestricted payment-data access. | Payment and financial policies remain gated; sensitive details need minimization. | Q-ODR-005/008; TD-14/15/34 | Finance/privacy/security decisions, data scope and separate gates. |
| Admin | OJEK Wallet | CREATE, READ, UPDATE, DELETE, APPROVE, MANAGE, EXPORT | BLOCKED | Conceptual simulation-only scope; no debit/credit, withdrawal approval, ledger, settlement, or real money. | Q-ODR-008 and Q-ODR-005 explicitly exclude implementation/financial rules. | Q-ODR-005/007/008; TD-14/15/34 | Ledger/accounting/access decisions and separate approval. |
| Admin | Complaints / support | READ, CREATE, UPDATE, DELETE, APPROVE, MANAGE, EXPORT | TBD | Case-specific minimum data only if approved; no blanket access to all raw personal data. | Admin support function exists in product/API context; detailed authority not approved. | PRD; `API_SPECIFICATION.md` support/Admin domains; TD-10/29 | Workflow, privacy, retention, and action-level approval. |
| Admin | In-app notifications | READ, CREATE, UPDATE, DELETE, MANAGE | TBD | In-app only; no external delivery. | Q-ODR-015 limits channels but not Admin permission scope. | Q-ODR-015 | Notification policy, content/data scope, and role permission. |
| Admin | External notifications/providers | CREATE, MANAGE, APPROVE | DENIED | No SMS, WhatsApp, email, external push, or provider activation. | Explicit Q-ODR-015 boundary. | Q-ODR-015 | Separate Owner decision and gates required before any future reconsideration. |
| Admin | Operational monitoring | READ, EXPORT | TBD | Narrow purpose and minimum necessary data only; no implicit access to every sensitive resource. | Monitoring screens do not approve access to their underlying data. | `DESIGN_ADMIN.md`; Q-ODR-012; TD-10/29 | Approved data/resource list and audit/privacy rules. |
| Admin | Audit records | READ, EXPORT, DELETE, MANAGE | TBD | Security/Operations conceptual co-ownership does not create an Admin permission. | Q-ODR-014 requires accountability and reviewer separation. | Q-ODR-014/018 | Audit event catalog, access role, segregation, retention and specialist review. |
| Admin | Rating | CREATE, READ, UPDATE, DELETE, APPROVE, MANAGE | DENIED | Feature remains inactive; no rating data or permission in current scope. | Explicit Q-ODR-009 decision. | Q-ODR-009 | New Owner decision and gates required for future scope. |

## 9. Manager read-only and CSV matrix

Manager's read-only boundary is explicit. Report access remains limited to an approved, available data source and permitted fields; the role does not gain operational-record access merely because a report aggregates that resource.

| Role | Resource/report | Action | Status | Scope/condition | Source | Unresolved dependency |
|---|---|---|---|---|---|---|
| Manager | Management dashboard / analytics | READ | CONDITIONAL | Only approved screens, actual available data, defined metrics, and permitted fields. | Q-ODR-012/017; `DESIGN_MANAGER.md`; TD-23 | KPI definitions/source lineage and RBAC evidence. |
| Manager | MGR-003 | READ, EXPORT | CONDITIONAL | Export only if screen is implemented and actual, available, permitted data exists; no fabricated rows/totals/metrics. | Q-ODR-017 | Screen/data availability, approved fields, export evidence and access review. |
| Manager | MGR-004 | READ, EXPORT | CONDITIONAL | Same Q-ODR-017 conditions. | Q-ODR-017 | Same; source and metric meaning must be documented. |
| Manager | MGR-005 | READ, EXPORT | CONDITIONAL | Same Q-ODR-017 conditions. | Q-ODR-017 | Same; source and metric meaning must be documented. |
| Manager | MGR-006 | READ, EXPORT | CONDITIONAL | Same Q-ODR-017 conditions. | Q-ODR-017 | Same; source and metric meaning must be documented. |
| Manager | MGR-007 | READ, EXPORT | CONDITIONAL | Same Q-ODR-017 conditions. | Q-ODR-017; `DESIGN_MANAGER.md` | Same; report data is currently not established as operational. |
| Manager | MGR-010 | READ, EXPORT | CONDITIONAL | Same Q-ODR-017 conditions. | Q-ODR-017; `DESIGN_MANAGER.md` | Same; screen/data availability and food-operations definitions. |
| Manager | Any other screen/report | EXPORT | DENIED | No CSV permission outside the six Q-ODR-017 screen IDs. | Q-ODR-017 | New explicit Owner decision required to extend scope. |
| Manager | Own/admin operational records, raw complaints, private Driver documents, individual GPS/contact/address data | READ, EXPORT | DENIED | No raw or unnecessary personal/sensitive data. | `API_SPECIFICATION.md` Section E.2 draft; `DESIGN_MANAGER.md` privacy/read-only boundary | Any proposed exception requires explicit decision and privacy review. |
| Manager | Order, Customer, Driver, payment, Wallet, Merchant, menu, promo, pricing, service, complaint, or notification records outside approved report outputs | CREATE, UPDATE, DELETE, APPROVE, ASSIGN, MANAGE | DENIED | Manager cannot mutate operational data or broaden report access. | Q-ODR-012/017; D-04; `DESIGN_MANAGER.md` | No current permission. |
| Manager | System configuration, role provisioning, permission registry, audit-retention settings | READ, CREATE, UPDATE, DELETE, APPROVE, MANAGE | DENIED | No operational control or admin inheritance. | Q-ODR-012; OD-8-09; TD-10/26/29 | Any future scope requires a separate Owner decision. |

CSV export does not mutate or alter its source data and cannot add rows, totals, derived metrics, or fields that the Manager is not otherwise authorized to read. Export audit and retention details remain TBD; this matrix does not invent them.

## 10. Data ownership and scope matrix

| Data category | Conceptual owner/access | Permitted scope currently supported | Sensitive-field boundary | Approval/evidence status |
|---|---|---|---|---|
| Own record | Customer or Driver, own record only | Candidate self-scope; action-level grants remain TBD. | No access to another person's private data; field list not established. | Proposed ownership principle in `TECHNICAL_PLAN.md` Section 9.1; no accepted enforcement evidence. |
| Assigned/related record | Driver, only an offer/order explicitly related to that Driver | Conditional on approved assignment/offer relationship and state. | No all-orders access or other Driver's history. | Assignment rules and enforcement evidence missing; remains TBD. |
| Operational records | Admin by specifically approved operational purpose | No blanket Admin access; each resource/action scope remains TBD except Admin-managed Merchant ownership concept. | Least data needed; private content and financial data remain gated. | TD-10/26/29 permission decisions and audit evidence required. |
| Aggregate/reporting data | Manager, read-only | Only approved report outputs with defined source, actual available data, and permitted fields; CSV restricted to six named MGR screens. | No raw sensitive fields or fabricated aggregation. | Q-ODR-017 approved conceptual boundary; TD-23 definitions and enforcement evidence missing. |
| Sensitive/private records | Data subjects remain the people represented; operational custody is not an access grant | Driver-document metadata is minimal and controlled; specific access roles/actions are not fully approved. | No sensitive content in logs/ordinary responses; Manager raw documents, individual GPS, and unnecessary contact/address details denied. | Q-ODR-011; privacy framework Q-ODR-018; access and storage evidence pending. |
| Financial records | Customer/Driver own transaction context only as future scoped data; Admin/Manager access not unrestricted | Real-money actions denied/blocked; Wallet remains simulation-only. Manager may see only permitted aggregate fields on approved reports. | No credentials, payment secrets, ledger authority, balance mutations, or other users' financial records. | Q-ODR-005/007/008/017; formulas, lifecycle, access, retention, and source lineage unresolved. |
| Audit/security records | Security and Operations are conceptual co-owners, not primary application roles | No application-role access grant is established. | Reviewer separation and minimization required; no retention interval assigned. | Q-ODR-014/018; event catalog and access decision missing. |

## 11. Sensitive data access boundaries

- **Driver documents:** allow only the conceptual minimum metadata and controlled private-storage references. The matrix grants no document-content retrieval or storage operation. Sensitive contents must not appear in logs or ordinary responses. Q-ODR-011 does not settle which Admin/Driver action may access a protected object.
- **Customer/Driver personal data:** deny cross-person private records. Exact view fields for related service operations remain TBD; screens and routes do not define a grant.
- **Financial data:** no real money movement, gateway/provider, settlement, financial credential, or Wallet ledger permission. Wallet remains simulation-only. Read access to own or aggregate financial values remains conditional/TBD on approved fields and actual data.
- **Location:** no live GPS/tracking permission is established. Location scope, purpose, and lifecycle require separate decisions.
- **Complaints/support:** Manager is not granted raw complaints. Any Admin handling scope must be narrowly defined and reviewed; Customer/Driver own-case actions remain TBD.
- **Notifications:** in-app only. External push, SMS, WhatsApp, and email provider actions are denied under Q-ODR-015.
- **Rating:** remains `INACTIVE_MVP`; no role receives active rating permissions.
- **Audit:** Security and Operations co-own the conceptually defined governance. That does not create either as a login role or grant access to an application role.

## 12. TBD and unresolved permission register

| ID | Unresolved item | Current status | Decision/evidence needed | Dependency |
|---|---|---|---|---|
| R2-TBD-01 | Customer/Driver own-profile fields and mutation boundaries | TBD | Owner-approved field/action matrix with privacy classification. | Q-ODR-013, TD-08/09, Q-ODR-018. |
| R2-TBD-02 | Customer order creation, viewing fields, cancellation/update and own-history scope | TBD | Approved order state/ownership rules and API-to-data mapping. | TD-08/09, service and order/cancellation gates. |
| R2-TBD-03 | Driver offer/assignment visibility, acceptance/rejection, and status changes | TBD | Approved assignment relation and action/state table. | Matching/order decisions and TD-08/09. |
| R2-TBD-04 | Driver-document metadata/content access, review actions, and private references | TBD/BLOCKED | Minimal-field policy, role/action decision, privacy/security review; no storage implementation in this task. | Q-ODR-011; TD-19/27/28/36. |
| R2-TBD-05 | Admin Customer/Driver/Vehicle operational actions | TBD | Resource/action/purpose and field-scope decisions; no unrestricted Admin grant. | TD-10/26/29. |
| R2-TBD-06 | Merchant/menu/service catalog granular actions | TBD | CRUD/approve lifecycle and service activation scope; Merchant stays Admin-managed without account. | Q-ODR-010; TD-10/26/29; service gates. |
| R2-TBD-07 | Pricing, Promo, and order-assignment mutation authority | TBD | Owner-approved business lifecycle and action mapping. | TD-11/12/13/29 and relevant product decisions. |
| R2-TBD-08 | Payment, Wallet, commission, refund, and financial view scope | BLOCKED/TBD | No financial mutation grant; define simulated read model and any future scope after Finance/Security/Owner review. | Q-ODR-005/007/008; TD-14/15/34; TD-16/17. |
| R2-TBD-09 | Complaint/support case visibility, assignment, and resolution actions | TBD | Purpose-limited fields, case ownership, role and workflow decision. | Privacy lifecycle Q-ODR-018; TD-10/29. |
| R2-TBD-10 | In-app notification read/manage actions by role | TBD | Role-specific content and lifecycle permission decision. | Q-ODR-015; TD-18 as applicable. |
| R2-TBD-11 | Manager report fields, metrics, source lineage, and privacy filters | TBD/PARTIAL | Define metric/source/period/field matrix and verify available source data. | Q-ODR-017; TD-23/28/29. |
| R2-TBD-12 | CSV audit, export-event access and retention | TBD | Decide event/access controls and category-specific retention; do not invent periods. | Q-ODR-014/018; TD-19/23/29. |
| R2-TBD-13 | Audit/security record read access and reviewer separation | TBD | Event catalog, accountable roles, reviewer separation, and access decision. | Q-ODR-014/018; independent review remains pending. |
| R2-TBD-14 | Role provisioning, assignment, removal, and privileged-role safeguards | TBD | Owner-approved role lifecycle and authority model; no new roles. | TD-10/26/29; Q-ODR-013. |
| R2-TBD-15 | Delete/export actions for personal, operational, and financial data | TBD/BLOCKED | Category-specific privacy/lifecycle decision and authorized workflow. | Q-ODR-018; TD-19/28; TD-08/09 where identity-bound. |

## 13. Security dependencies and gates

| Dependency/gate | Current recorded status | RBAC impact |
|---|---|---|
| Q-ODR-012 | OPTION A recorded | Establishes four roles and Manager read-only only; detailed permission matrix/enforcement is not approved. |
| Q-ODR-013 | OPTION A; authentication deferred/BLOCKED | No auth-dependent role enforcement or operational use. This matrix does not reopen auth design. |
| TD-08 | BLOCKED | Authentication/OTP-dependent implementation remains blocked. |
| TD-09 | BLOCKED | Session/authorization implementation remains blocked. |
| TD-10 | Detailed Admin/Manager authority unresolved | Admin/Manager action-level permissions remain TBD; Manager read-only retained. |
| TD-16 | PROPOSED / NOT APPROVED | No physical permission registry/schema. |
| TD-17 / TD17-01 | Partial approvals only; TD17-01 environment evidence pending | No database-backed permission or audit store. |
| TD-19 / TD-28 | Privacy/lifecycle/retention requirements unresolved by category | Sensitive data fields, retention, deletion, and location scope not fully approved. |
| TD-23 | Manager KPI/report definitions and sources TBD | Manager access remains restricted to approved, actual, available, permitted report data. |
| TD-26 | Role model/provisioning OPEN/TBD | No role assignment or provisioning authority beyond the four role names. |
| TD-29 | Granular permissions/MFA TBD | All unspecified actions default to no grant; no permission implementation. |
| Independent Specialist Validation | PENDING; reviewer NOT YET IDENTIFIED / PENDING, acceptance PENDING, actual validation PENDING | No independent security acceptance is claimed. |
| CR-01-CR-12 / G01-G10 | CRs OPEN; CR-09/CR-10 UNASSESSED; G01-G10 NOT MET | No finding closure or evidence acceptance follows from this matrix. |

## 14. Evidence acceptance criteria

This R2 artifact can be accepted as **documented** when all of the following are satisfied:

1. Exactly the four approved roles are used; no Merchant or other role is added.
2. Each matrix row names role, resource, action, status, ownership/scope, justification, source, and unresolved dependency.
3. Every `ALLOWED` or `CONDITIONAL` row has an explicit Owner-decision or documented-scope citation; no grant is inferred from a screen, route, candidate table, or proposed matrix.
4. Manager mutation is denied throughout, and Manager CSV is limited to the six Q-ODR-017 screen IDs with actual/available/permitted data conditions.
5. Customer/Driver own-record and assigned-record boundaries, sensitive document protections, and financial/Wallet limits are explicit.
6. Wallet is simulation-only; Rating remains `INACTIVE_MVP`; notifications remain in-app only; Manager remains read-only.
7. Every unresolved action remains `TBD`, `CONDITIONAL`, or `BLOCKED`, with its dependency recorded.
8. The document does not design or implement authentication lifecycle, middleware, permission keys, database schema, or runtime controls.

Documented acceptance does not establish technical enforcement. Future implementation evidence would require separate authorization, approved role/resource/action decisions, source and negative-case review, appropriate runtime/test evidence, and required independent specialist validation. No such evidence is claimed here.

## 15. Implementation prerequisites

Before any later implementation request that includes authorization enforcement:

1. Owner resolves action-level permissions and outstanding data-scope decisions in R2-TBD-01 through R2-TBD-15 as applicable to the bounded feature scope.
2. TD-10, TD-26, and TD-29 are formally dispositioned for the selected Admin/Manager scope; Manager read-only remains invariant.
3. Q-ODR-013 is not silently overridden. Authentication remains deferred/BLOCKED unless a separate explicit Owner decision changes scope and the required TD-08/09, CR-10, and specialist gates are satisfied.
4. Data classification, privacy/lifecycle, document handling, financial boundaries, and report/CSV lineage are approved for the selected resources.
5. TD-16/17 and TD17-01 must be formally dispositioned for a bounded scope where persistence/environment is required; their current recorded statuses remain unchanged.
6. Independent Security/Privacy review is performed by an identified, competent, independent reviewer; Owner's internal role is not independent validation.
7. A bounded implementation authorization is recorded separately by the Owner after evidence and gates are accepted.

## 16. Conclusion and next actions

**R2 status:** `DOCUMENTED - GRANULAR PERMISSIONS NOT APPROVED - ENFORCEMENT NOT IMPLEMENTED`.

Next actions are documentary: Owner review of the `TBD` register for the intended future scope, followed by required Security/Privacy/Architecture input. Q-ODR-013 continues to block authentication lifecycle work. This matrix neither changes that decision nor authorizes the next workstream.

**Expected boundary:** PHASE 8F-R2 RBAC MATRIX DOCUMENTED - UNRESOLVED PERMISSIONS AND EVIDENCE GAPS RECORDED - TECHNICAL IMPLEMENTATION NOT AUTHORIZED.

## 17. References inspected

- `documentation/PHASE_8_OWNER_DECISION_RECORD.md` (Section 14-15; Q-ODR-008-021)
- `documentation/PHASE_8_OWNER_DECISION_MASTER_REGISTER.md` (Q-ODR-009-015, Q-ODR-017-020 mappings; Q-ODR-016/021 recorded context verified in Owner Decision Record)
- `documentation/PHASE_8_OWNER_DECISION_PRIORITY_MATRIX.md` (Q-ODR-012/013 and TD-10/26/29 priorities)
- `documentation/PHASE_8_IMPLEMENTATION_AUTHORIZATION_PREREQUISITES.md`
- `documentation/PHASE_8F_READINESS_CLOSURE_ASSESSMENT.md`
- `documentation/PHASE_8E_SECURITY_FOUNDATION_PLANNING.md` (Section 3-6)
- `documentation/PHASE_8A_BACKEND_FOUNDATION_PLAN.md` (architecture and proposed role boundaries)
- `documentation/PHASE_8B_02_CONCEPTUAL_ERD.md` (conceptual domains only)
- `documentation/PHASE_8B_03_TABLE_STRUCTURE_REVIEW.md` (candidate structures and gates only)
- `documentation/PHASE_8D_SERVICE_CATALOG_API_CONTRACT.md` (candidate read-only catalog contract)
- `documentation/TECHNICAL_PLAN.md` (Section 9.1 Proposed permission matrix; Section 22 TD register)
- `documentation/API_SPECIFICATION.md` (Section E.2 default-deny draft; Admin/Manager and report/CSV boundaries)
- `documentation/PRD_SistemTransportasiOnline.md` (product scope only)
- `documentation/DESIGN_PELANGGAN.md`, `documentation/DESIGN_DRIVER.md`, `documentation/DESIGN_ADMIN.md`, and `documentation/DESIGN_MANAGER.md` (screen/context only, not permission authority)

## 18. Audit record

- Existing dedicated R2 role-resource-action matrix: not found in the inspected documentation listing at initial creation; this file was created as the requested R2 artifact.
- Initial creation: 43,923 bytes (reported in the original R2 delivery); worktree 553 to 554 entries, one new untracked matrix file.
- Revision 1 review: the authoritative-decision table was corrected to include Q-ODR-016, Q-ODR-019, Q-ODR-020, and Q-ODR-021 traceability; garbled section/range separators were normalized; the CR-09/CR-10 gate wording was normalized; stale creation-only audit statements were replaced by this record. No permission status, role boundary, or gate status was changed.
- Files created by Revision 1: `documentation/PHASE_8F_R2_REVISION_1_REPORT.md` (report only).
- Files modified by Revision 1: `documentation/PHASE_8F_R2_RBAC_ROLE_RESOURCE_ACTION_MATRIX.md` (this file).
- Worktree before Revision 1: 554 entries; pre-existing dirty worktree preserved. Worktree after Revision 1: reported in the Revision 1 report.
- Final byte size, SHA-256, and read-back result for this file are reported in the Revision 1 report and delivery response. A self-hash is not embedded because including it would change the file digest.
- No source code, configuration, `.env`, secrets, dependency, test, API, database, schema, migration, fixture, or runtime files were accessed or changed. No server, build, test, database, deployment, or external integration was run.
- No Owner decision, CR, or gate status was changed. No authentication/authorization implementation or independent validation was performed.
