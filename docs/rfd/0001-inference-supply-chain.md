# RFD 0001: Accountable inference from hardware to client

State: discussion
Authors: ISPP contributors · Started: 2026-12-04

## Problem

A chip seller, cloud operator, model host, reseller, and API client each see only part of a transaction. The December 3 hearing raises the need to investigate diversion and end-user accountability. See [research](../RESEARCH.md). We want evidence that survives these organizational boundaries.

## Sketch

Use six independently verifiable objects: device evidence, operator credentials, model manifests, workload bindings, agent mandates, and execution receipts. Join them with keys and digests, not mutable names. Keep raw identity claims off public logs. Preserve ordinary inference API payloads through a negotiated transport profile.

Know Your Agent means an agent proves possession of a key and presents a scoped delegation from an accountable principal. Identity alone does not authorize a request. Payment alone does not identify the agent or authorize inference.

A verifier evaluates the entire chain before admission. A completed receipt binds the output after execution. Policy version and evidence references make the decision reproducible for an authorized auditor.

## Open questions

- What can the chip actually attest? Prototype a measured runtime that binds a session key and request commitment to execution. Test relay and substitution attacks.
- Who certifies location and operator ownership? Interview hosting providers and policy authorities. Compare independent facility credentials with network-derived claims.
- What is the privacy budget? Threat-model cross-provider correlation, low-entropy prompt hashes, and compulsory disclosure. Evaluate audience-specific identifiers and private commitments.
- Can clients remain interoperable? Test Chat Completions and Responses adapters, proxies, streaming interruption, retries, and tool calls against SDKs.
- How does admission compose with payment? Prototype PR #389 pre-flight with a short-lived admission ticket. Test revocation between pre-flight and execution.
- What is the cost? Benchmark session attestation amortization and per-request signing. Set latency and evidence-size limits from measurements before freezing the wire format.
- Who maintains trust? Compare multiple accredited verifiers, manufacturer roots, and transparent policy registries. Define appeal and recovery procedures.

- How can training claims be verified? Compare publisher manifests, independent dataset audits, and measured training runs. Test whether deployed weights match the declared lineage without disclosing proprietary datasets.

## Risks

A signed lie remains a lie. Colluding operators can relay requests to an approved device while executing elsewhere unless the measured runtime binds computation. Hardware signing alone cannot prevent smuggling or prove a person's intent. Revocation outages can deny legitimate service. Global identifiers enable surveillance. Centralized trust lists can exclude smaller operators. Offline hardware can bypass a voluntary protocol.

## What we learned

### 2026-12-04

MPP separates payment mechanics from attestations about a payer. ISPP needs an additional execution-evidence direction from provider to client. Existing GPU attestation is a useful starting point, but request-level provenance remains a separate design problem. No architecture decision is accepted yet.
