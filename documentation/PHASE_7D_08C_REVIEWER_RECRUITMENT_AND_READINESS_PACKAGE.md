# Phase 7D-08C — Reviewer Recruitment and Readiness Package

**Project:** OJEK ONLINE
**Phase:** 7D-08C — Reviewer Recruitment & Validation Readiness
**Date prepared:** 14 Desember 2026
**Mode:** READ-ONLY REVIEW + DOCUMENT PREPARATION
**Prepared by:** Codex documentation preparation (not a reviewer, not a specialist, not an approver)
**Status:** PHASE 7D-08C PREPARED — REVIEWERS NOT YET ASSIGNED — HUMAN VALIDATION PENDING — FINDINGS OPEN — IMPLEMENTATION NOT AUTHORIZED

## 1. Executive Summary

This package prepares the administrative and operational materials needed to obtain qualified human reviewers for Phase 7D findings. It does not assign reviewers, does not record review results, and does not authorize implementation.

Current state is documentation-ready but validation-pending:

- Canonical findings: CR-01 through CR-12 remain OPEN.
- CR-09 and CR-10 remain UNASSESSED / OPEN.
- Source findings: F-SEC-01..08 and F-ARC-01..12 remain OPEN.
- D-01 through D-05 remain unchanged. All TBD values remain TBD.
- 7D-08A validation plan and 7D-08B workbook exist and are verified administratively (both verification reports recorded PARTIAL due worktree baseline attribution limits, not because target content was missing).
- No human reviewer has been assigned, contacted, or recorded by this document.

The next required human action is for the project owner/authority to identify candidate reviewers, confirm independence and competence, obtain consent to be named, and issue review assignments.

## 2. Current Validation Status

| Item | Status | Source |
|---|---|---|
| Canonical findings | CR-01..CR-12 OPEN | 7D-07D reconciliation; 7D-08B workbook |
| CR-09 | UNASSESSED / OPEN | 7D-07D, 7D-08A, 7D-08B |
| CR-10 | UNASSESSED / OPEN | 7D-07D, 7D-08A, 7D-08B |
| Source findings | F-SEC-01..08 and F-ARC-01..12 OPEN | 7D-07D, 7D-08B |
| D-01..D-05 | Unchanged | 7D-06, 7D-08A, 7D-08B |
| TBD values | Unchanged / TBD | 7D-08A, 7D-08B |
| 7D-08A plan | Prepared; verification PARTIAL (worktree baseline limit) | 7D-08A plan + completion verification |
| 7D-08B workbook | Prepared/corrected; verification PARTIAL (worktree baseline limit) | 7D-08B workbook + completion verification |
| Human reviewers assigned | None recorded | This package |
| Human validation performed | Not performed | 7D-08B, this package |
| Implementation authorization | Not granted | All 7D-08 documents |

## 3. Reviewer Role and Qualification Requirements

One person must not be assumed to satisfy all roles. A reviewer may cover more than one role only when the project authority records the competence basis and confirms no conflict of interest.

### 3.1 Security Engineering / Application Security Reviewer

Required competence:
- Practical application security experience.
- Authentication and identity proofing concepts.
- OTP lifecycle risks (expiry, replay, brute force, race conditions, resend abuse).
- Session/JWT security, revocation, token/session boundaries.
- Rate limiting and abuse controls.
- Audit logging/security event design.
- Threat modeling and evidence-based security review.

Expected ability:
- Inspect code/design evidence and explain conclusions.
- Distinguish confirmed issue, missing evidence, and out-of-scope item.
- Record limitations and evidence references.

### 3.2 Backend Engineering / Software Architecture Reviewer

Required competence:
- Practical backend engineering and software architecture experience.
- API contract review.
- Authentication/session lifecycle design.
- Persistence, transactions, atomicity, and concurrency considerations.
- Middleware, authorization boundaries, and error handling.
- Test strategy and verification planning.

Expected ability:
- Assess consistency between policy, contract, and implementation evidence.
- Identify design gaps without claiming runtime behavior that was not observed.
- Provide actionable remediation guidance without authorizing implementation.

### 3.3 Privacy / Legal Reviewer

Required competence:
- Data privacy and information-governance competence relevant to the project context.
- Understanding of personal data minimization, access control, retention, and auditability.
- Ability to review handling of identifiers/contact data and demo/provenance concerns.

Expected ability:
- Identify privacy/governance evidence gaps.
- State limits of legal conclusion when jurisdiction/facts are incomplete.
- Recommend safe evidence handling.

This role is not a substitute for formal legal counsel where formal legal opinion is required.

### 3.4 Product / Operations Reviewer

Required competence:
- Understanding of product flows and operational processes.
- Ability to evaluate registration/login/recovery/demo operational impact.
- Ability to assess user-facing clarity, operational feasibility, and owner-decision implications.

Expected ability:
- Review whether proposed controls are operationally workable.
- Identify where owner decision or operational procedure is needed.
- Record assumptions and unresolved operational dependencies.

## 4. Reviewer Scope Mapping for CR-01 through CR-12

This mapping follows the 7D-08B workbook. "Required" means the role must review the CR before that CR can be considered human-reviewed for that role's scope. "Conditional" means review/decision is required when the stated condition applies.

| CR | Status | Security | Backend/Architecture | Privacy/Legal | Product/Operations | Owner decision |
|---|---|---|---|---|---|---|
| CR-01 | OPEN | Required | Required | Not required | Required (wording/flow) | Conditional (if policy interpretation raised) |
| CR-02 | OPEN | Required | Required | Not required | Not required | Required (production OTP digit count / placeholder contract) |
| CR-03 | OPEN | Required | Required | Not required | Not required | Conditional (if any new threshold proposed) |
| CR-04 | OPEN (High, conditional on unsafe reuse) | Required | Required | Not required | Not required | Not required |
| CR-05 | OPEN (High, design gap) | Required | Required | Not required | Required | Not required |
| CR-06 | OPEN (High, design gap) | Required | Required | Not required | Not required | Not required |
| CR-07 | OPEN | Required | Required | Not required | Not required | Required (token/session policy decisions) |
| CR-08 | OPEN | Required | Required | Required | Not required | Required (retention/reader authority as applicable) |
| CR-09 | UNASSESSED / OPEN | Required | Required | Required | Required (demo isolation) | Conditional (if provenance/build isolation needs owner confirmation) |
| CR-10 | UNASSESSED / OPEN | Required | Required | Required | Required | Required (recovery authority/policy as applicable) |
| CR-11 | OPEN | Required | Required | Not required | Not required | Required (provisioning/permission/MFA authority) |
| CR-12 | OPEN | Required | Required | Not required | Not required | Required (execution scope/authorization) |

Coverage totals (from 7D-08B): Security 12/12, Backend/Architecture 12/12, Privacy/Legal 3/12 (CR-08, CR-09, CR-10), Product/Operations 4/12 (CR-01, CR-05, CR-09, CR-10), Owner decision required/conditional 9/12.

## 5. Reviewer Independence and Conflict-of-Interest Requirements

A candidate reviewer must disclose, before assignment:

- Prior involvement in designing/implementing the specific control under review.
- Employment/contractual relationship that could affect independence.
- Financial interest in the outcome.
- Access to confidential production data not needed for review.
- Any personal relationship with decision makers that could bias the review.

Minimum independence rules:

- Security and Backend/Architecture reviewers should not be the sole author of the same finding's remediation and also the sole validator of closure.
- Privacy/Legal reviewer must be independent from any decision to retain/disclose sensitive data under review.
- Product/Operations reviewer must not approve a flow solely because they requested it; evidence and constraints must be recorded.
- Owner decisions must be recorded separately from reviewer conclusions.

If independence cannot be fully met, the limitation must be documented and accepted by the owner before review starts. Lack of disclosure is a blocker.

## 6. Evidence Package Checklist

Provide evidence by reference first. Do not copy secret values.

| CR | Evidence available (reference) | Evidence missing / needed | Sensitivity note |
|---|---|---|---|
| CR-01 | 7D-07D/07B/07C findings; `BackEnd/src/modules/auth/auth.routes.js`; D-02 in 7D-06 | Corrected contract/spec/tests; proof of D-02-consistent behavior | No secrets/PII required |
| CR-02 | `auth.routes.js` OTP validator evidence; D-02/D-05 TBD boundary | Owner decision on digit count or explicit TBD-safe placeholder; aligned docs/tests | No OTP values |
| CR-03 | `rateLimiter.js` evidence; 7D-07B/07C notes | Layered limit design, storage/distribution model, tests, owner threshold approval if proposed | No runtime secrets |
| CR-04 | `authenticate.js` and `app.js` evidence; D-04 | Fail-closed revocation contract, store design, event coverage, tests | No tokens/secrets |
| CR-05 | Gated auth routes; D-02; 7D-03 design | State model/purpose binding/per-identifier transitions/tests | No PII |
| CR-06 | 7D-03/07C lifecycle gap evidence | Atomic lifecycle design/store, concurrency/idempotency tests | No OTP values |
| CR-07 | `jwt.js`, `authenticate.js`, env TTL evidence | Approved token/session policy, persistence/device/timeout evidence, tests | No JWT secrets/tokens |
| CR-08 | `requestLogger.js`, `errorHandler.js`, `audit.js` evidence | Event taxonomy, allow/deny fields, reader matrix, retention mapping, redaction tests | Avoid real logs with PII/secrets |
| CR-09 | Demo code path/hash references; D-03; 7D-07B values withheld note | Private provenance verification, build isolation evidence, synthetic-fixture policy | Do not copy contact/name-like values |
| CR-10 | TECHNICAL_PLAN threat-model reference; 7D-03 recovery concept; gated reset validators | Threat model, password design/evidence, recovery workflow authority/escalation/privacy evidence | No credentials/PII |
| CR-11 | `authorize.js`/`authenticate.js`; Manager constraints; TD-10/26/29 refs | Permission matrix, provisioning workflow, endpoint coverage, negative tests | No credentials |
| CR-12 | Test source refs (`authAndRbac.test.js`, `securityReview.test.js`); 7D-03 T01-T24; stale T02a note | Updated test/spec matrix, authorized execution results, T02a reconciliation | No secrets in test data |

General evidence package:
- 7D-07D reconciliation (canonical mapping and required closure evidence).
- 7D-08A validation plan (evidence matrix and validation criteria).
- 7D-08B workbook (review capture form).
- 7D-08A/08B/07D completion verification reports (administrative integrity context).
- 7D-06 decision record (D-01..D-05 boundaries).

## 7. Safe Evidence Sharing and Confidentiality Rules

- Share minimum necessary evidence.
- Prefer repository path + commit/file hash + line/section reference over copied screenshots of sensitive content.
- Never include passwords, tokens, secrets, OTP codes, private keys, session cookies, or credentials.
- Never include real personal data, real contact numbers, real emails, or copied demo constants that may be PII.
- If a reviewer needs to inspect sensitive material, use supervised read-only access or redacted view and record what was inspected without copying values.
- Use a private channel agreed by owner for any non-public evidence.
- Reviewer notes must not contain secrets/PII; use identifiers like "redacted value", "contact constant A", or file path references.
- All shared packages must retain the statement: "Evidence is for review only; no implementation authorization."

## 8. Reviewer Invitation Template

Subject: Request for Independent Review — OJEK ONLINE Phase 7D (Documentation/Evidence Review)

Message template (fill placeholders; do not add invented credentials):

> Hello [Reviewer Name],
>
> We are requesting an independent [Security / Backend Architecture / Privacy-Legal / Product-Operations] review for the OJEK ONLINE project (Phase 7D documentation/evidence validation).
>
> Scope: review assigned canonical findings (CR-xx) using the provided workbook and evidence references. This is a documentation/evidence review only. You are not asked to change code, run production systems, or modify databases.
>
> What we will provide: finding summaries, evidence references, workbook (`PHASE_7D_08B_HUMAN_SPECIALIST_REVIEW_WORKBOOK.md`), and safe access instructions for any needed non-public evidence.
>
> What we ask from you:
> - Confirm your role/competence relevant to this review.
> - Disclose any conflict of interest.
> - Record your review result per CR as CONFIRMED, NOT CONFIRMED, NEEDS MORE EVIDENCE, or OUT OF SCOPE.
> - Include evidence references, reasoning, and limitations for each conclusion.
> - State if more evidence is needed; there is no obligation to accept prior conclusions.
>
> Administrative notes:
> - Your identity and qualifications will be recorded only with your consent.
> - Findings remain OPEN/UNASSESSED until reviewed.
> - This review does not authorize implementation.
>
> If you are available, please reply with: availability, role/competence summary, conflict-of-interest disclosure, and consent to be named in the review record.
>
> Regards,
> [Owner/Project Authority Name]

## 9. Review Execution Procedure

1. Owner/authority selects candidate reviewer(s) and records assignment (no assignment recorded yet).
2. Reviewer confirms role, competence basis, independence/conflict disclosure, and consent to be named.
3. Owner provides evidence package index and safe access method.
4. Reviewer reviews assigned CRs using 7D-08B workbook fields only.
5. Reviewer records one result per assigned CR: CONFIRMED / NOT CONFIRMED / NEEDS MORE EVIDENCE / OUT OF SCOPE.
6. Reviewer includes evidence references, reasoning, limitations, and date.
7. Owner/authority collects completed workbook copies/sections and records receipt metadata.
8. Any NEEDS MORE EVIDENCE item remains open and is routed to evidence owner.
9. No closure, gate change, or implementation starts from review completion alone.

## 10. Review Result Recording Procedure

For each reviewed CR, the record must include:

- Reviewer role.
- Reviewer identity (as consented).
- Competence/role basis.
- Date of review.
- CR ID and source finding IDs.
- Result (CONFIRMED / NOT CONFIRMED / NEEDS MORE EVIDENCE / OUT OF SCOPE).
- Evidence references.
- Reasoning.
- Limitations/scope not covered.
- Recommended follow-up (non-authorizing).

Recording rules:
- Use 7D-08B workbook as the primary capture form.
- Do not overwrite another reviewer's entry.
- Do not fill fields for unassigned/unperformed reviews.
- Keep CR-09/CR-10 UNASSESSED/OPEN until actual qualified review evidence is recorded.
- Keep D-01..D-05 and TBD unchanged.

## 11. Escalation and Disagreement Handling

Escalate when:
- Reviewer finds credible critical risk.
- Evidence is missing/sensitive and cannot be safely shared.
- Two reviewers disagree on the same CR.
- Review requires owner policy decision (TBD/gate/authority boundary).

Handling:
1. Mark CR result as NEEDS MORE EVIDENCE or record conflicting conclusions with evidence.
2. Create an escalation note referencing CR, reviewers, evidence, and decision needed.
3. Route security/architecture disagreements to a joint review session.
4. Route privacy/legal uncertainty to qualified privacy/legal reviewer; do not guess.
5. Route policy/TBD/gate matters to owner/gate authority.
6. Do not resolve disagreement by averaging or deleting a conclusion.

## 12. Owner Acceptance Procedure

Owner/gate authority may accept review records administratively only when:

- Reviewer identity/role/competence basis is recorded with consent.
- Conflict-of-interest disclosure is recorded.
- Date and CR scope are recorded.
- Result includes evidence references and reasoning.
- Limitations are stated.
- No secret/PII values are included.

Owner acceptance of a review record is not acceptance of risk, not closure of findings, and not implementation authorization.

## 13. Outstanding Reviewer Assignments

All assignments are currently unassigned.

| Role | Candidate | Contact status | Competence evidence | Conflict disclosure | Consent to be named | Assigned CRs | Assignment status |
|---|---|---|---|---|---|---|---|
| Security Engineering / Application Security | TBD | Not contacted | Not received | Not received | Not received | CR-01..CR-12 | UNASSIGNED |
| Backend Engineering / Software Architecture | TBD | Not contacted | Not received | Not received | Not received | CR-01..CR-12 | UNASSIGNED |
| Privacy / Legal | TBD | Not contacted | Not received | Not received | Not received | CR-08, CR-09, CR-10 | UNASSIGNED |
| Product / Operations | TBD | Not contacted | Not received | Not received | Not received | CR-01, CR-05, CR-09, CR-10 | UNASSIGNED |
| Owner / Gate authority (decision role) | Project owner (existing authority role) | N/A | N/A | N/A | N/A | Decisions for CR-01/02/03/07/08/09/10/11/12 as applicable | NOT REQUESTED IN THIS PACKAGE |

## 14. Readiness Checklist

| Readiness item | Status | Notes |
|---|---|---|
| 7D-07D reconciliation available | READY | Source document found/read. |
| 7D-08A plan available | READY | Source document found/read. |
| 7D-08B workbook available | READY | Source document found/read. |
| Verification reports available | READY | 07D/08A/08B verification reports found. |
| Reviewer roles defined | READY | Section 3. |
| CR mapping defined | READY | Section 4, aligned to 08B. |
| Invitation template prepared | READY | Section 8. |
| Evidence package index prepared | READY | Section 6. |
| Safe-sharing rules prepared | READY | Section 7. |
| Recording procedure prepared | READY | Section 10. |
| Reviewer candidates identified | NOT READY | No candidates recorded. |
| Conflict disclosures collected | NOT READY | No reviewers assigned. |
| Consent to name reviewers collected | NOT READY | No reviewers assigned. |
| Reviews scheduled/performed | NOT READY | Not started. |
| Findings closed / implementation authorized | NOT READY / PROHIBITED | Not allowed in this phase. |

## 15. Authorization Boundaries

- This document is preparation only.
- No reviewer is assigned by this document.
- No review result is recorded by this document.
- No finding is closed, downgraded, or reclassified.
- CR-01..CR-12 remain OPEN.
- CR-09 and CR-10 remain UNASSESSED / OPEN.
- F-SEC-01..08 and F-ARC-01..12 remain OPEN.
- D-01 through D-05 remain unchanged.
- All TBD values remain TBD.
- No gate changes. No implementation authorization.
- No source code, config, dependency, database, schema, migration, or API contract changes.
- 7D-08B workbook remains unchanged.

**PHASE 7D-08C PREPARED — REVIEWERS NOT YET ASSIGNED — HUMAN VALIDATION PENDING — FINDINGS OPEN — IMPLEMENTATION NOT AUTHORIZED**
