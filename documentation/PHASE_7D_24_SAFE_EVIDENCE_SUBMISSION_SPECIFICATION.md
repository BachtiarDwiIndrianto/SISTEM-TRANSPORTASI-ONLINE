# Phase 7D-24 — Safe Evidence Submission Specification

**Project:** OJEK ONLINE  
**Date:** 2026-12-15  
**Status:** Proposed handling specification; no evidence submission channel is designated by this document.

## 1. Purpose and limits

This specification defines a minimum safe format for future CR-09 evidence. It is not an upload request, access grant, system instruction, or permission to collect protected data. Use only an organization-approved, access-controlled channel selected by the authorized evidence owner. If no such channel is designated, evidence remains PENDING/BLOCKED.

## 2. Permitted evidence packages

Use the smallest applicable set of:

- Approved policy or governance decision reference.
- Value-free dataset registry metadata and dataset IDs.
- Source paths, file names, version/commit references and non-sensitive file metadata.
- Attestation from an authorized role describing source, scope, generation, environment, review and limits.
- Redacted configuration summary containing target/environment classification, effective mode, source precedence and feature/simulation state, without values classified as secret.
- Build/artifact metadata: artifact identifier/hash, variant, environment, pipeline reference and scan scope; no artifact credential contents.
- Sanitized relationship/lineage map with synthetic-safe reference IDs only.
- Redacted review/test result approved for sharing, with method, scope, date, result and limitations. A source test file is not an executed test result.
- Reviewer finding/acceptance record, including NOT ENOUGH EVIDENCE where applicable.

## 3. Required metadata envelope

Each submitted evidence item should include only:

| Field | Requirement |
|---|---|
| Evidence ID | Stable, non-sensitive reference. |
| Related gap/criterion | G01–G10 and exact acceptance item. |
| Evidence type | Policy, registry metadata, source reference, attestation, artifact metadata, configuration summary, review result, etc. |
| Source role and authority | Role providing evidence and reference to authorization; no invented identity. |
| Scope and environment | Exact assessed target and boundary, without disclosing secret endpoints or identifiers. |
| Collection method/date | How and when authorized read-only observation occurred; do not infer dates. |
| Redaction statement | Categories withheld and whether that limits the conclusion. |
| Verification and outcome | Method, result, exceptions, reviewer role and status. |
| Integrity reference | Safe document version/hash only where it does not fingerprint sensitive or low-entropy values; do not hash sensitive source content by default. |
| Retention/access | Approved handling classification and authorized destination; if undecided, mark TBD/BLOCKED. |

## 4. Prohibited submissions

Do not request, transmit, paste, attach, or include:

- Passwords, OTPs, tokens, credentials, private keys, certificates with private material, secret values, raw environment files or secret-store exports.
- Real personal data or operational production records unless a separate lawful basis, Privacy review and explicit Owner exception are approved before any use; no such exception is currently authorized.
- Full production database dumps, raw CSV exports, unredacted screenshots, customer/driver contact information, identity documents, private location traces, or unnecessary record-level data.
- Provider account payloads, signed URLs, connection strings or configuration that enables access.
- A screenshot or log where sensitive values can be recovered by cropping/overlay; redact at source or submit a safe attestation instead.

No real identifier should be sent to a test endpoint, provider or person. Do not contact an identity found in source data.

## 5. Redaction and minimization rules

1. Prefer a role attestation and evidence reference to copying data.
2. Remove direct identifiers and secrets before capture; do not rely on visual overlays alone.
3. For re-identification assessment, specialist may inspect a scoped dataset in an authorized controlled environment and return only method, aggregate risk result, mitigations and limitation. Do not transmit raw values to this workspace.
4. Avoid small groups, rare combinations, precise location/time, or fingerprints that could reveal a person or secret.
5. Preserve evidence traceability with opaque IDs and source references that do not expose sensitive values.
6. If safe redaction prevents a reliable conclusion, record NOT ASSESSED or BLOCKED rather than overstate certainty.

## 6. Role and channel constraints

Evidence may be provided only by an authorized source owner through the approved organizational channel. This document does not identify that channel or appoint a reviewer. OD20-04 provides no direct Codex access. The Owner may receive sanitized summaries in the Data Steward/internal Reviewer roles, but cannot be treated as an independent specialist. Independent reviewers may inspect protected evidence directly only under their own formal authorization and applicable policy.

## 7. Acceptance of a submission

Receipt is not acceptance. A reviewer records whether the item is relevant, traceable, sufficiently scoped, current, safely redacted and adequate for the criterion. Missing origin, authorization, method, environment, artifact identity, or reviewer independence remains an explicit limitation. A gap may become VERIFIED only after the full criterion and required review are satisfied.
