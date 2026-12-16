# Phase 7D-17: Owner Decision Matrix

**Project:** OJEK ONLINE  
**Policy under review:** `documentation/SYNTHETIC_DATA_POLICY_DRAFT.md`  
**Current policy status:** APPROVED  
**Decision status:** APPROVE recorded in Phase 7D-18 for the Phase 7D-17 Owner Final Review decision dated 2026-12-14. Approval applies to the Synthetic Data Policy only and does not close evidence gaps or authorize implementation.

| ID | Original Owner direction | Policy section(s) | Supporting text / evidence | Final review result | Remaining issue | Owner choice | Owner notes | Decision date | Decision reference |
|---|---|---|---|---|---|---|---|---|---|
| OQ-16-01 | Keep policy in draft pending explicit Owner final approval. | 1, 15 | Phase 7D-17 reviewed the draft; Phase 7D-18 now records the explicit Owner approval required to change status. | PASS | Policy approval is now recorded; technical evidence gaps and gates remain unchanged. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-02 | Make generated synthetic data the default; prohibit real personal/operational transaction data absent a documented exception. | 2, 4, 12 | Synthetic-only default and pre-use lawful basis, privacy review, scope/safeguards, and explicit Owner approval are stated. | PASS | Any proposed exception needs its own evidence and approval before use. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-03 | Require value-free provenance for every dataset or fixture group. | 5 | Dataset ID, source/generation, dates/revisions, responsible role, application/environment, verification/evidence, and approval/review history are listed. | PASS | Existing datasets remain UNVERIFIED until evidence is assessed; registry role/platform are not assigned. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-04 | Require fit-for-purpose consistency and distinguish placeholders from scenario data. | 3, 6, 9 | Linked entities must be coherent; layout placeholders are identified; synthetic metrics cannot be presented as operational. | PASS | Fixture-by-fixture quality evidence has not been collected in this phase. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-05 | Safeguard realistic fictional identities and identifiers. | 3, 6 | Direct and combined-attribute re-identification is prohibited; reserved patterns require verification; random phone numbers are not presumed unassigned; non-dialable placeholders/omission and no-contact rules apply. | PASS | Reserved patterns remain NOT VERIFIED where field/jurisdiction evidence is absent. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-06 | Separate synthetic-data labeling from simulation disclosure and cover the listed simulated functions. | 7 | Disclosure is visible and understandable before action/confirmation, nearby, and explains the lack of real effect; required feature categories and D-03 limits are listed. | PASS | No product-surface disclosure inspection was performed in this documentation review. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-07 | Preserve CSV constraints, read-only behavior, permitted data, and distinction from operational reports. | 9.1 | Exports may contain only permitted data available to the role; no fabricated rows/totals; export must not mutate operational data. | PASS | No CSV implementation or export was inspected in this phase. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-08 | Govern external use of screenshots, presentations, academic work, portfolios, posters, and similar materials. | 9.2 | Synthetic-only data, no real personal/transaction data, simulation disclosure, review before publication, and no false operational claims are required. | PASS | Reviewer/approval route remains subject to Owner confirmation. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-09 | Define dataset maintenance, history, access, retention, archival, and deletion without inventing periods. | 10, 14 | Controlled review/regeneration/archive/deletion process is stated; access and retention decisions remain TBD for Owner/privacy review. | PASS | Registry platform, access rules, and specific periods/timelines remain TBD. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-10 | Separate proposed responsibilities from formally assigned roles; preserve UNVERIFIED state. | 5, 10, 13, 14 | Proposed role table is explicitly not an assignment; datasets remain UNVERIFIED absent assessed evidence. | PASS | Formal role assignments and registry administrator remain TBD. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |
| OQ-16-11 | Cover all applications/data paths and require evidence-based Demo/Production separation. | 8, 11, 14 | Apps, Backend, seeds, fixtures, mocks, tests, databases, CSV/reports, screenshots/docs, CI/build/release/configuration are in scope; runtime/effective configuration, artifact, provider flags, and secret separation are in review criteria. | PASS | Production artifact and runtime isolation evidence remain NOT ASSESSED / NOT VERIFIED; CR-09 stays open. | [x] APPROVE  [ ] REQUEST REVISION |  |  |  |

## Owner final decision

### Decision recording history

| State | Decision | Date | Reference | Note |
|---|---|---|---|---|
| Before Phase 7D-18 recording | NOT RECORDED; Owner choice fields blank | N/A | N/A | Matrix prepared for Owner decision; no selection or note had been recorded. |
| After Phase 7D-18 recording | APPROVE | 2026-12-14 | Phase 7D-17 Owner Decision Matrix | Saya menyetujui Synthetic Data Policy berdasarkan hasil Phase 7D-17. Evidence teknis yang belum tersedia tetap menjadi pekerjaan lanjutan dan tidak dianggap telah terpenuhi. |

**Final decision:** [x] APPROVE  [ ] REQUEST REVISION  
**Owner notes:** Saya menyetujui Synthetic Data Policy berdasarkan hasil Phase 7D-17. Evidence teknis yang belum tersedia tetap menjadi pekerjaan lanjutan dan tidak dianggap telah terpenuhi.  

**Decision date:** 2026-12-14  
**Decision reference:** Phase 7D-17 Owner Decision Matrix

The recorded final approval covers the policy and the OQ directions represented by this matrix. Per-OQ Owner choice fields record the same overall approval; the per-row review results and evidence findings remain unchanged. The approval does not close CR-09/CR-10, change any gate, establish technical evidence, or authorize implementation.
