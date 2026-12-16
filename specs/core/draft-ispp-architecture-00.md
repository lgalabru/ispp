---
title: "Inference Supply Chain Protocol"
abbrev: "Inference Supply Chain Protocol"
docname: draft-ispp-architecture-00
version: "00"
category: info
ipr: none
submissiontype: independent
consensus: false
author:
  - name: ISPP contributors
--- abstract

Inference Supply Chain Protocol: an exploratory proposal for accountable inference from hardware to client.

--- middle

# Status

This document is an exploratory working draft. It is not an IETF submission or an implemented standard. Requirements describe the proposed design, not current hardware capabilities.

# Scope

ISPP connects device evidence, operator accountability, model provenance, workload identity, agent authority, and request receipts. It assumes hardware can protect signing keys and report measured state. Proving execution additionally requires a measured runtime that binds inputs, model artifacts, and outputs to that state.

# Participants and evidence

A manufacturer endorses device keys. A verifier appraises fresh evidence. An operator identifies the accountable hosting organization. A model publisher signs a manifest of model artifacts and provenance claims. A measured workload binds its session key to loaded artifacts. A principal delegates authority to an agent key. A service admits an authorized request and returns a receipt.

Every evidence object identifies its issuer, subject, audience, validity interval, signature suite, and version. References identify immutable content by digest. The verifier checks issuer authority for the specific claim, key status, freshness, audience, signature, and reference integrity. An unresolved required claim rejects admission.

# Model identity

The workload binds to a manifest digest covering weights, adapters, tokenizer, inference configuration, and relevant executable components. A mutable API model alias is insufficient. The manifest links to training and transformation provenance described in the Model Provenance profile. Provenance claims retain their issuer and verification level throughout the chain.

# Admission and execution

1. The client obtains policy requirements and a fresh challenge.
2. The agent proves key possession and presents a principal's bounded mandate.
3. The service verifies identity claims, mandate scope, operator credentials, device appraisal, model provenance policy, and workload binding.
4. A short-lived admission decision binds the request commitment, model manifest, agent key, policy digest, and session key.
5. The measured runtime executes the admitted request.
6. A signed receipt binds the admission decision, final output commitment, execution status, and usage declaration to the workload session.

Admission is not proof of completion. Receipts distinguish completed, failed, and interrupted execution. Usage accounting is a separate assertion unless the attested runtime measures it. Distributed execution requires evidence for every participating workload and an aggregation rule; a single device signature cannot stand for an entire cluster.

# Know Your Agent

An agent is a key-bearing delegate, not necessarily a legal entity. Its mandate identifies the accountable principal, audience, permitted operations, model restrictions, expiry, and budget limits where applicable. Subdelegation must be explicit, bounded, and no broader than its parent. Verification includes proof of possession for the request and revocation of the mandate chain. A payer key and an agent key may differ; their relationship requires explicit evidence.

# Trust and limits

A device identity does not prove physical location, lawful ownership, training rights, or the truth of generated content. Each requires separate evidence and policy. Operators must not label provider assertions as hardware-attested facts. Verifiers distinguish missing, stale, invalid, and unsupported evidence internally while limiting externally disclosed identity details.

# Security and privacy considerations

Reject replayed challenges and substitutions of model, request, output, or audience. Bind session keys to fresh device evidence to resist relay attacks. Define revocation checks at admission and receipt verification. The Wire Protocol and API draft defines prototype limits, binding bytes, and validation order. The Post-Quantum Security draft defines the required cryptographic suite and remaining release gates.

Prompt and output hashes can reveal low-entropy content. Use privacy-reviewed commitments and access-controlled evidence storage. Public logs must not expose prompts, stable device identifiers, or principal identity. Define retention, audit authority, and deletion policies independently of cryptographic validity.

# IANA considerations

This exploration requests no registrations.

