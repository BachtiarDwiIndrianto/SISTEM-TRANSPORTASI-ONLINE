# Phase 7D-16 — Synthetic Data Policy Owner Review

**Project:** OJEK ONLINE  
**Phase:** 7D-16 — Synthetic Data Policy Owner Review  
**Date:** 2026-12-14  
**Mode:** READ-ONLY REVIEW + OWNER DECISION PREPARATION  
**Draft status:** NEEDS OWNER CONFIRMATION

## 1. Executive summary

The synthetic-data draft makes a useful distinction between fictional records and simulated actions. It prohibits real personal data without a lawful basis, warns against fictional business figures being presented as operational, and requires disclosure where an action could be mistaken for real authentication, payment, location, notification, or provider behavior.

The draft is **not an approved policy**. Its own status is DRAFT / NEEDS OWNER CONFIRMATION and Section 9 lists eight open decisions. It also lacks a concrete provenance and maintenance process, does not explicitly cover every data path and environment, and does not provide evidence that existing fixtures are synthetic or excluded from production builds. The prior 7D-15 evidence collection found no fixture-specific provenance and no production application artifact; this review found no contrary evidence.

No policy approval, Owner decision, technical authorization, or specialist validation is created by this review. Codex recommends that the Owner keep the document in draft until the questions in Section 7 are answered and the missing evidence is addressed.

Current boundaries remain unchanged:

- CR-09 and CR-10 remain **OPEN / NEEDS MORE EVIDENCE / UNASSESSED**.
- TD-08 and TD-09 remain **IMPLEMENTATION BLOCKED**.
- Independent specialist validation remains **PENDING**.
- Technical implementation remains **NOT AUTHORIZED**.
- D-01 through D-05 and prior Owner decisions are not changed or reinterpreted.

## 2. Sources examined

### 2.1 Required sources

| Source | Result | Use in this review |
|---|---|---|
| `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` | FOUND / READ | Draft text, scope, disclosures, identifier guidance, and eight open Owner questions |
| `documentation/PHASE_7D_15_CR09_CR10_OWNER_EVIDENCE_COLLECTION.md` | FOUND / READ | Current evidence gaps, Owner questions, specialist status, and CR/gate boundaries |
| `documentation/PHASE_7D_14_CR09_CR10_EVIDENCE_GAP_RESOLUTION_PLAN.md` | FOUND / READ | Evidence acceptance criteria and CR-09/CR-10 status |
| `documentation/PHASE_7D_13_OWNER_DECISION_RECORD.md` | FOUND / READ | Recorded Owner decisions, canonical finding statuses, and authorization boundary |
| `documentation/PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md` | FOUND / READ | Owner Review Result vs Canonical Finding Status; review limitations and open findings |
| `documentation/PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` | **NOT FOUND** | Exact requested file name was checked and is absent |

The workbook points to `documentation/PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md`, a differently named artifact. It is not treated here as a substitute for the missing requested file. The D/gate consistency review below is limited to what the available 7D-13/7D-15 records explicitly state. Direct inspection of the requested 7D-06 decision-and-gate record is **NOT VERIFIED**.

### 2.2 Additional cross-reference facts

- The draft is dated 13 December 2026 and explicitly says **DRAFT / NEEDS OWNER CONFIRMATION**.
- The 7D-15 evidence collection says the draft does not establish provenance for existing fixtures. It identifies source-level demo markers and says production artifact exclusion remains unassessed.
- The 7D-13 record says CR-09 and CR-10 remain NEEDS MORE EVIDENCE / UNASSESSED / OPEN, all canonical findings remain OPEN, no implementation is authorized, and TD-08/TD-09 remain blocked.
- The 7D-08D workbook says approval of the earlier recommendations is not independent specialist validation and that a separate Owner evidence-inspection log was not provided.
- No application build, test, server, database, deployment, external service, or fixture edit was performed for this review.

## 3. Review findings by aspect

Labels below distinguish **facts from reviewed documents**, **Codex recommendations**, and **Owner decisions still required**. Classification terms follow the requested vocabulary.

### A. Source and authenticity of data

**Facts found:** The draft’s scope names demo fixtures, UI sample data, documentation examples, tests, and simulated flows. It says synthetic records must not contain real personal data or be derived from real people without a lawful basis; it says not to use real personal identifiers and that synthetic identifiers should not collide with production identifiers. The draft does not define a provenance record, a data-generation registry, an evidence owner, or a fixture-specific attestation process. The 7D-15 review found no provenance proof for the current customer authentication constants and other cited fixtures, and no proof that every fixture is synthetic. No transaction-source attestation was found either.

**Classification:** `NEEDS MORE EVIDENCE` and `NEEDS OWNER DECISION`.

**Codex recommendation:** State a clear default that test, seed, mock, demo, and documentation datasets use generated synthetic data, with no real personal or operational transaction data. If an exception is ever proposed, require a separate lawful-basis, privacy, and Owner approval record before use. Define a value-free provenance record for each fixture set: source, generation method, creation/revision date, responsible role, intended environments, and review status. Do not put raw fixture values into routine provenance reports.

**Owner-only decision:** Decide whether the draft becomes policy and who owns fixture provenance and approval. The presence of a synthetic-looking label does not answer whether a current value is synthetic.

### B. Shape and quality of data

**Facts found:** The draft allows realistic-looking fictional data and distinguishes synthetic records from simulated actions. It does not set a minimum standard for internal consistency or relationships among customers, drivers, vehicles, merchants, menus, orders, transactions, and reports. It does not define when an intentionally incomplete placeholder is acceptable or how placeholder data differs from representative synthetic data.

**Classification:** `NEEDS OWNER DECISION`.

**Codex recommendation:** Require fixtures to be internally consistent enough for the scenario they represent, while keeping identifiers synthetic and non-colliding. Mark deliberately incomplete placeholders as such in the fixture contract or scenario. Keep numeric demo reports visibly non-operational. Define the required realism by use (layout-only placeholder vs flow/relationship fixture) rather than requiring every sample to mimic production data.

**Owner-only decision:** Decide the intended quality threshold and whether realistic personal-looking formats may appear in public demonstrations. Technical reviewers can advise on test coverage and consistency; they do not approve the data policy.

### C. Data labels and simulated features

**Facts found:** The draft explicitly says fictional data does not require a DEMO label solely because it is fictional. Separately, it requires a clear, adjacent disclosure when an action could be mistaken for a real offer, payment, refund, OTP, GPS movement, notification, report, or provider integration. This distinction is consistent with the D-03 boundary recorded in the available 7D materials: OTP simulation is local-only, no real messages are sent, and simulation must look different from real authentication.

The draft’s examples cover payments and refunds generically but do not name QRIS, e-wallets, or OJEK Wallet. Its GPS, notification, and provider examples are also generic. This review does not establish whether any named product integration is active. No claim is made that a simulated payment moves money, that a refund occurs, or that a real OTP/location/notification is delivered.

**Classification:** `SUPPORTED BY EXISTING OWNER DECISION` for the local-only/no-real-message OTP boundary; `CONSISTENT — OWNER CONFIRMATION REQUIRED` for the broader disclosure policy.

**Codex recommendation:** Preserve the distinction between a fictional record and a simulated action. Require disclosure at the point of interaction or in an adjacent readable notice for any non-operational OTP, QRIS/e-wallet/wallet, payment/refund, GPS/tracking, notification, or external-provider flow. Keep fictional metrics visibly non-operational in UI, exports, screenshots, and documentation.

**Owner-only decision:** Confirm the label threshold, public-demo rules, and whether realistic-looking identifiers are acceptable. Do not weaken D-03’s explicit OTP boundary.

### D. Scope and production boundary

**Facts found:** The draft’s stated scope covers demo fixtures, UI sample data, documentation examples, tests, and simulated feature flows. It does not explicitly enumerate Customer, Driver, Admin, Manager, Backend, seed data, mock API responses, caches/logs, screenshots, test databases, CI artifacts, or production bundles. It states that a demo environment must be labeled, but does not define a production build guard or prove data/configuration separation.

The 7D-15 evidence collection reports generic build scripts and no production application artifact inspected. It states that build/release isolation is not established and artifact exclusion remains NOT ASSESSED. That finding is consistent with this draft’s lack of an enforcement mechanism.

**Classification:** `NEEDS MORE EVIDENCE`; `NEEDS OWNER DECISION` for the complete policy scope.

**Codex recommendation:** Explicitly list all apps, backend fixtures, seeds, mock responses, test environments, reports/CSV, screenshots, and release artifacts in the policy scope. Require production release evidence that demo-only data and configuration are excluded or otherwise subject to an explicit, reviewed, fail-closed boundary. A source comment, `.env.example`, or generic build script is not proof of production isolation.

**Owner-only decision:** Decide whether policy scope includes every product and environment and what release evidence is required. Security/Architecture specialists should propose and verify controls; they cannot substitute for Owner policy approval.

### E. Audit, ownership, and maintenance

**Facts found:** The draft raises retention/deletion, shared registry, fixture approval, and current-fixture disposition as open questions. It does not define who records provenance, who reviews changes, how data is regenerated, when obsolete fixtures are deleted, who can access any registry, or what audit record is retained. Retention and access are not set. The 7D-15 report notes source-level audit redaction helper evidence, but that does not establish a synthetic-data audit process or an operational audit sink.

**Classification:** `NEEDS OWNER DECISION` and `NEEDS MORE EVIDENCE`.

**Codex recommendation:** Define an accountable role for creation, review, approval, periodic audit, revision, regeneration, and deletion. Record metadata and provenance without copying sensitive fixture values. Set access and retention only after an Owner decision and privacy review; do not invent periods.

**Owner-only decision:** Decide whether a shared registry is required, which role approves fixtures before external use, what retention/deletion rules apply, and how the draft interacts with the Manager CSV policy.

## 4. Decision and gate consistency matrix

| Item | Evidence in available records | Classification | Impact / limitation |
|---|---|---|---|
| D-01 | 7D-13 records D-01..D-05 unchanged and implementation not authorized; 7D-15 records the auth scaffold as gated/non-production | `SUPPORTED BY EXISTING OWNER DECISION` | Draft must not be read as approval to activate auth, use production secrets, or enter an operational environment |
| D-02 | 7D-15 summarizes the registration identity boundary and says it remains unchanged | `SUPPORTED BY EXISTING OWNER DECISION` | Synthetic-data policy cannot change registration proof or identity-state semantics |
| D-03 | 7D-15 and 7D-13 preserve local demo OTP/no real messages and no provider authorization | `SUPPORTED BY EXISTING OWNER DECISION` | Draft disclosure rule is consistent; a demo code or UI notice is not evidence of production delivery |
| D-04 | 7D-13 says D-01..D-05 unchanged and no auth/session authorization; 7D-15 repeats the middleware/JWT boundary | `CONSISTENT — OWNER CONFIRMATION REQUIRED` | Requested 7D-06 record is missing, so direct validation against that exact record is NOT VERIFIED |
| D-05 | 7D-13/7D-15 retain security corrections as prerequisites and no implementation authorization | `SUPPORTED BY EXISTING OWNER DECISION` | This review cannot bypass prerequisites or fill TBDs |
| CR-09 | 7D-13, 7D-14, 7D-15 preserve NEEDS MORE EVIDENCE / UNASSESSED / OPEN | `SUPPORTED BY EXISTING OWNER DECISION` | Missing provenance and build isolation keep reassessment open |
| CR-10 | 7D-13, 7D-14, 7D-15 preserve NEEDS MORE EVIDENCE / UNASSESSED / OPEN | `SUPPORTED BY EXISTING OWNER DECISION` | Draft synthetic-data review does not supply threat-model/password/recovery evidence |
| TD-08 / TD-09 | 7D-13 and 7D-15 state IMPLEMENTATION BLOCKED | `SUPPORTED BY EXISTING OWNER DECISION` | No gate or implementation authorization is changed here |
| Independent specialist validation | 7D-13/7D-15 state PENDING; 08D says owner self-review is not independent validation | `SUPPORTED BY EXISTING OWNER DECISION` | No specialist validation is claimed; full status remains pending |
| Requested `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` | Exact path not found; workbook references a differently named 7D-06 document | `NOT ASSESSED` | Do not infer that the alternate-name document is the requested source; direct review of the named record remains outstanding |

No `CONFLICT WITH EXISTING DECISION` was identified in the available records. This is a bounded consistency result, not proof against the missing named 7D-06 record or other unavailable evidence.

## 5. Findings requiring more evidence

1. Provenance and synthetic/non-operational confirmation for current fixtures, including the demo authentication fields identified in Phase 7D-15. No fixture values are reproduced here.
2. Inventory of where fixtures and simulation configuration are used across all apps, backend, seed/mock/test/report flows, and release targets.
3. Existing production build/release artifacts and evidence that demo values/configuration are not included. No production application artifact was examined in this review.
4. Evidence that the disclosure is visible in every relevant simulated flow and that product surfaces do not imply a live provider, payment, refund, GPS, or notification.
5. A provenance, approval, change, regeneration, retention, access, and deletion process after Owner decisions.
6. The exact requested 7D-06 decision-and-gate file; it was not found under that name.

## 6. Codex recommendations (not Owner decisions)

- Keep `SYNTHETIC_DATA_POLICY_DRAFT.md` marked DRAFT until the Owner answers the questions below. Do not change it to approved during this phase.
- Make the default rule explicit: generated synthetic data for tests, seeds, mocks, demos, screenshots, documentation, and reports; no real personal or operational transaction data absent a separately documented lawful basis and explicit approval.
- Add a provenance record requirement that stores dataset metadata and responsible roles without copying raw identity or credential values into routine reports.
- Define fit-for-purpose data quality: coherent relationships for scenarios that test linked entities; clearly marked minimal placeholders for layout-only scenarios; synthetic identifiers that do not collide with production identifiers.
- Keep record labeling separate from feature disclosure. A fictional record need not carry a DEMO badge solely because it is fictional; a simulated action must be clearly disclosed at the point of use.
- Enumerate all application roles and data paths, including Backend, seed/mock data, test environments, CSV/report outputs, screenshots, and release artifacts.
- Require production/demo separation evidence and per-target artifact review before any claim that demo values cannot ship. Treat missing artifact evidence as NOT ASSESSED.
- Assign responsibility for provenance, fixture approvals, audit, revision, regeneration, and deletion only after the Owner decides the role model and retention approach.
- Keep CR-09/CR-10 open and implementation unauthorized until evidence, required decisions, and specialist validation are separately complete.

## 7. Owner decision questions

No question below is answered by this document. The recommendation is Codex’s non-binding view; only the Owner can decide policy.

| ID | Policy section | Facts and evidence | Choices/aspects for Owner | Codex recommendation and reason | Impact if undecided |
|---|---|---|---|---|---|
| OQ-16-01 | Whole policy | Draft is explicitly DRAFT / NEEDS OWNER CONFIRMATION | Approve after revision; request a revised draft; or keep draft pending evidence | Keep it draft until scope, provenance, disclosure, and ownership gaps below are resolved; current evidence does not support approval | Teams may treat principles as approved policy when they are not |
| OQ-16-02 | §§2, 6, 8: data source | Draft says no real personal data or derivation without lawful basis; it does not clearly impose a universal synthetic-only rule for every test/seed/transaction fixture | Set a synthetic-only default; define whether any exception is possible and its approval/legal basis | Default to synthetic-only and prohibit real personal/operational transaction records absent separately documented lawful basis and Owner/privacy approval | Real data may enter test or demo data without traceable authority |
| OQ-16-03 | §§2, 6: provenance | Current fixtures lack provenance proof; labels do not prove origin | Require a record for source, generation, date/revision, responsible role, use scope, and review state; decide who owns it | Require value-free, traceable metadata for every dataset | Existing/future fixtures cannot be verified as synthetic or removed on request |
| OQ-16-04 | §3: form and quality | Draft permits realistic-looking fictional data but gives no relational quality standard or placeholder distinction | Decide fit-for-purpose consistency across customer, driver, vehicle, merchant, menu, order, transaction, and report fixtures | Require linked consistency where the scenario tests relationships and identify layout-only placeholders as such | Scenarios may be misleading or fail to test important relationships |
| OQ-16-05 | §§3, 6: realistic identifiers | Draft asks if realistic names, addresses, and phone-like formats are acceptable in public demos | Allow, constrain, or prohibit realistic-looking personal fields in public contexts | Prefer clearly fictional/reserved patterns; do not use real people’s information | Privacy and mistaken-identity risk remains unclear |
| OQ-16-06 | §§3, 4, 7: labels and disclosure | Draft separates fictional data from simulated action; D-03 requires local OTP simulation/no real messages and visibly distinct simulation | Set label threshold for records; require point-of-use disclosure for each simulated action and public screenshot | Preserve the distinction and require prominent disclosure for simulated OTP, payment/QRIS/e-wallet/wallet, GPS, notification, refund, or provider flows | Users may mistake simulation for operational service or transaction |
| OQ-16-07 | §5: CSV/reporting | Draft refers to Manager CSV policy but leaves edge cases open | Decide treatment of synthetic data in CSV, analytics, summaries, screenshots, and external reports | Never present fictional metrics as operational; do not export synthetic figures as business reports | Simulated totals or transactions could be treated as real business activity |
| OQ-16-08 | §§6–7: external presentation | Draft asks whether realistic synthetic data can appear in marketing/screenshots/presentations | Set external-use conditions and disclosure requirements | Require review and visible simulation disclosure before external use | Audience may infer live customers, orders, payments, or integrations |
| OQ-16-09 | §§6, 9: maintenance | Draft asks about retention/deletion and shared registry | Decide whether a registry is required, retention/deletion rules, and who may access it | Use a minimal metadata registry if Owner chooses; do not store raw values unnecessarily; do not invent retention periods | Provenance cannot be maintained, stale records remain, or data is retained too long |
| OQ-16-10 | §9: accountability | Draft asks who approves fixture before external presentation and whether current fixtures violate the draft | Assign responsible roles for fixture creation, review, approval, audit, regeneration, deletion; decide disposition only after evidence | Require designated role approval and provenance review before external use; classify current fixtures as unverified until checked | No accountable party can attest, correct, or retire a fixture |
| OQ-16-11 | Scope / production boundary | Draft scope names several categories but not every app, backend, seed/mock/test environment, or release artifact; Phase 7D-15 found no production artifact proof | Confirm full scope across Customer, Driver, Admin, Manager, Backend and all data/config paths; set required release evidence | Include every role and artifact path; require per-target production/demo isolation proof | Demo fixtures or configuration may be bundled into a production build without evidence |

Some decisions, especially public-use, privacy, retention, and CSV questions, should receive specialist recommendations before the Owner decides. Silence or “continue” does not answer any individual question.

## 8. Reviewer roles and limitations

- **Owner:** decides whether to approve/revise the policy and resolves the policy questions in Section 7. No answers were supplied or recorded in this review.
- **Security / Privacy / Legal reviewers:** advise on provenance evidence, real-person data risks, public disclosures, and lawful-basis exceptions. No such validation was performed here.
- **Product / Operations reviewers:** advise on simulation wording and whether screens/reports could be mistaken for real service activity.
- **Backend / Architecture reviewers:** map fixture sources, mocks/seeds, environment selection, release configuration, and artifact evidence. Their technical review does not itself approve policy or open a gate.

Independent specialist validation remains **PENDING**. This document does not claim that a specialist was appointed, contacted, or approved the policy.

## 9. Final status and boundaries

- **Phase 7D-16 status:** REVIEW COMPLETE / OWNER DECISION PREPARATION COMPLETE; policy remains DRAFT / NEEDS OWNER CONFIRMATION.
- **Owner questions:** 11 unanswered questions (OQ-16-01 through OQ-16-11).
- **CR-09:** OPEN / NEEDS MORE EVIDENCE / UNASSESSED.
- **CR-10:** OPEN / NEEDS MORE EVIDENCE / UNASSESSED.
- **TD-08 / TD-09:** IMPLEMENTATION BLOCKED.
- **Independent specialist validation:** PENDING.
- **Technical implementation:** NOT AUTHORIZED.
- **Owner decisions:** UNCHANGED; no new approval or policy decision recorded.
- **Draft:** unchanged. No source, fixture, config, dependency, API, database, schema, migration, or test was edited.

**PHASE 7D-16 REVIEW COMPLETE — OWNER DECISIONS PENDING — CR-09/CR-10 OPEN — SPECIALIST VALIDATION PENDING — IMPLEMENTATION NOT AUTHORIZED**
