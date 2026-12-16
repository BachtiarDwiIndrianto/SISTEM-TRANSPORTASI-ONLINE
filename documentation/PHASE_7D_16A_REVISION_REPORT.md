# Phase 7D-16A: Revision Report

**Project:** OJEK ONLINE  
**Mode:** CONTROLLED DOCUMENT REVISION  
**Policy status:** DRAFT / PENDING OWNER FINAL REVIEW  
**Date:** 2026-12-14

## 1. Summary

Revised `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md` to apply Owner revision directions OQ-16-01 through OQ-16-11. The revision expands the short draft into a 15-section policy draft covering data sources, provenance, data quality, identity safeguards, simulation disclosures, application scope, CSV and external use, responsibilities, maintenance, production separation evidence, exceptions, audit, open gaps, and Owner approval history.

The revision is not policy approval. The draft remains **DRAFT / PENDING OWNER FINAL REVIEW**. No implementation is authorized, no CR finding is closed, no D decision or TD gate is changed, and no specialist validation is claimed.

## 2. Required source cross-check

| Source | Result | Use / limitation |
|---|---|---|
| `SYNTHETIC_DATA_POLICY_DRAFT.md` | FOUND / READ | Baseline draft before revision |
| `PHASE_7D_16_SYNTHETIC_DATA_POLICY_OWNER_REVIEW.md` | FOUND / READ | Review findings, evidence gaps, and OQ-16 context |
| `PHASE_7D_16_COMPLETION_VERIFICATION_REPORT.md` | FOUND / READ | Prior status and worktree limitations |
| `PHASE_7D_15_CR09_CR10_OWNER_EVIDENCE_COLLECTION.md` | FOUND / READ | Current CR status, evidence gaps, and D/gate boundaries |
| `PHASE_7D_14_CR09_CR10_EVIDENCE_GAP_RESOLUTION_PLAN.md` | FOUND / READ | Evidence criteria and unresolved CR-09/CR-10 gaps |
| `PHASE_7D_13_OWNER_DECISION_RECORD.md` | FOUND / READ | Canonical finding and authorization status |
| `PHASE_7D_08D_OWNER_LED_SELF_REVIEW_WORKBOOK.md` | FOUND / READ | Workbook status distinction and reference to the 7D-06 artifact |
| Exact filename `PHASE_7D_06_OWNER_DECISION_AND_GATE_RECORD.md` | NOT FOUND | Not treated as available evidence |
| Workbook-referenced filename `PHASE_7D_06_OWNER_DECISION_RECORD_AND_CONSISTENCY_AUDIT.md` | FOUND / READ | Inspected for D-03 limits; not assumed equivalent to the missing exact filename |

The actual workbook-referenced 7D-06 file records D-03 local OTP simulation limits and says TD-08/TD-09 remain blocked. It also contains a broad Phase 7D status of `NOT STARTED / NOT AUTHORIZED`. Later 7D-13 and 7D-15 records distinguish completed review/documentation from implementation that remains unauthorized. The old 7D-06 status wording was not edited or used to reinterpret D-01 through D-05. This is a cross-reference limitation, not a change to any decision.

## 3. OQ mapping to revised sections

| Owner direction | Revised section(s) | Applied provision |
|---|---|---|
| OQ-16-01 | 1, 15 | Draft status set to DRAFT / PENDING OWNER FINAL REVIEW; explicit approval required before APPROVED |
| OQ-16-02 | 2, 4, 12 | Synthetic-only default across specified uses; real personal and operational transaction data prohibited by default; documented lawful basis, privacy review, and explicit Owner approval required for exceptions |
| OQ-16-03 | 5 | Value-free provenance fields required for each dataset/fixture group; sensitive raw values excluded |
| OQ-16-04 | 3, 6, 9 | Fit-for-purpose realism, coherent linked scenarios, placeholder distinction, and no fictional operational metrics |
| OQ-16-05 | 6 | Safeguards against imitating real people; controlled/reserved patterns where available; no random personal phone numbers; uncertainty recorded |
| OQ-16-06 | 7 | Record labels separated from simulation disclosure; OTP, payments, QRIS, e-wallet, OJEK Wallet, refunds, GPS, notifications, integrations, and reporting covered; D-03 preserved |
| OQ-16-07 | 9.1 | CSV permitted-data boundary, no fabricated rows/totals, read-only export, role access, and synthetic/operational distinction |
| OQ-16-08 | 9.2 | External materials require synthetic data, disclosures, review before publication, and no false operational claims |
| OQ-16-09 | 10, 14 | Ownership, history, review, regeneration, archival/deletion, access, and retention process; unspecified periods remain TBD |
| OQ-16-10 | 5, 10, 13 | Proposed roles and responsibilities distinguished from formally assigned roles; unverified datasets stay UNVERIFIED |
| OQ-16-11 | 8, 11, 14 | Full application/data/artifact scope enumerated; artifact-based separation evidence required; unavailable evidence marked NOT ASSESSED / NOT VERIFIED |

## 4. Important provisions added or clarified

- Dataset labels do not establish provenance. Current datasets without assessed evidence remain UNVERIFIED.
- Synthetic records do not automatically need a DEMO badge; simulated or unavailable actions require clear disclosure where used.
- D-03 local-only OTP simulation, no real messages, demo-only cooldown, production cooldown, TBD digit count, and visible distinction from real authentication are preserved as recorded.
- Simulated cash/payment, QRIS, external e-wallet, internal wallet, refund/status, GPS/tracking, notification/integration, and reports are not represented as active or moving real money.
- Manager CSV remains read-only and subject to existing role and CSV requirements. This revision does not grant access or authorize data mutation.
- Demo/Production separation must be established with evidence for the target release artifact and configuration. Comments, folder names, `.env.example`, or generic scripts alone do not prove isolation.
- Proposed responsibilities do not assert that any role or registry administrator has been formally assigned.
- Retention periods, metadata access rules, safe reserved identifier patterns where unverified, and publication approval roles remain TBD or NOT VERIFIED.

## 5. Unresolved evidence gaps

1. Provenance and non-operational origin of existing fixtures are not established; the revision does not claim they are synthetic.
2. Evidence that no existing data derives from real people or transactions remains unavailable.
3. Complete inventory of fixtures, seeds, mocks, screenshots, reports, and configuration paths is not verified.
4. Production release artifacts were not reviewed for demo data/configuration exclusion; separation remains NOT ASSESSED / NOT VERIFIED where evidence is unavailable.
5. Safe reserved identifier patterns have not been verified for every relevant field or jurisdiction.
6. No evidence establishes formal assignment of the proposed policy roles or registry administrator.
7. Retention periods, registry access rules, external publication approval, and some CSV/report edge cases remain TBD pending Owner/privacy review.
8. Independent specialist validation remains PENDING.

## 6. Owner decisions still required

- Explicit final approval or requested further revision of the policy. Until approval is recorded, status remains DRAFT / PENDING OWNER FINAL REVIEW.
- Formal assignment of responsible roles, including any designated project administrator and external publication reviewer.
- Registry platform and access rules, retention periods, archival/deletion timelines, and any applicable privacy review outcomes.
- Acceptance of safe identifier patterns where no reserved pattern has been verified.
- Any exception proposal, which requires its own documented lawful basis, privacy review, and explicit Owner approval before use.
- Resolution of remaining publication and CSV/report edge cases.

This report does not fill these decisions or treat silence, prior recommendation approval, or this revision as approval.

## 7. Status and boundary verification

- Policy: **DRAFT / PENDING OWNER FINAL REVIEW**.
- CR-09: **OPEN / NEEDS MORE EVIDENCE / UNASSESSED**.
- CR-10: **OPEN / NEEDS MORE EVIDENCE / UNASSESSED**.
- TD-08 / TD-09: **IMPLEMENTATION BLOCKED**.
- Independent specialist validation: **PENDING**.
- Technical implementation: **NOT AUTHORIZED**.
- D-01 through D-05: unchanged; D-03 limits preserved.
- No fixture, code, configuration, dependency, API, database, schema, migration, or test was changed.

**PHASE 7D-16A REVISION COMPLETE: POLICY DRAFT PENDING OWNER FINAL REVIEW; CR-09/CR-10 OPEN; SPECIALIST VALIDATION PENDING; IMPLEMENTATION NOT AUTHORIZED**
