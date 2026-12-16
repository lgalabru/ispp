---
title: "ISPP Post-Quantum Security"
abbrev: "ISPP Post-Quantum Security"
docname: draft-ispp-pq-00
version: "00"
category: info
ipr: none
submissiontype: independent
consensus: false
author:
  - name: ISPP contributors
--- abstract

ISPP Post-Quantum Security: an exploratory proposal for accountable inference from hardware to client.

--- middle

# Status and threat model

This proposed profile targets post-quantum resistance using published algorithms. It is not a proof of security, a validated implementation, or a guarantee against future cryptanalysis. An attacker may record traffic now, attempt later decryption, forge classical signatures after a cryptanalytic breakthrough, substitute evidence, or force downgrade. Hardware compromise and dishonest issuers remain separate threats.

# Suite ispp-pq-1

| Purpose | Required primitive or mechanism |
| --- | --- |
| ISPP object signatures | ML-DSA-65, FIPS 204, JWS per RFC 9964 |
| Artifact and evidence digests | SHA-384 |
| Transport key establishment | TLS 1.3 X25519MLKEM768 per RFC 10024 |
| TLS record encryption | TLS_AES_256_GCM_SHA384 |
| Transport peer authentication | Independently trusted PQ-capable authentication required for strict end-to-end assurance |
| Nonces and private commitment salts | 32 bytes from a cryptographically secure generator |

These choices are the ISPP prototype policy, not a claim that NIST mandates this exact combination. SHA-384 provides margin for quantum collision search. ML-KEM is a key-encapsulation mechanism, not a signature algorithm. AES-256 protects symmetric traffic keys; it does not replace authenticated key establishment.

Use the RFC 9964 `ML-DSA-65` algorithm identifier and empty ML-DSA context. Do not substitute prehashed ML-DSA or sign a digest in place of the specified JWS input. Public JWKs contain `kty: AKP`, `alg: ML-DSA-65`, `pub`, and `kid`; reject `priv` on all public interfaces. The public key is 1952 bytes and signature is 3309 bytes before base64url encoding. Match key algorithm and signature algorithm exactly.

# Transport authentication boundary

Hybrid key exchange protects session key establishment even though one component is classical. A classical certificate chain still leaves active server impersonation exposed to a sufficiently capable quantum adversary. Strict `pq-end-to-end` service MUST use PQ-capable peer authentication, including every certification dependency, or an independently provisioned authenticated PQ peer key supported by its TLS implementation. App-level receipt signatures do not retroactively protect prompts sent to an impersonator.

The precise interoperable PQ TLS authentication deployment profile remains a release blocker. A service with hybrid exchange and classical certificates can be described as having hybrid transport confidentiality, but MUST NOT advertise full end-to-end PQ assurance. TLS termination at a gateway is part of the security boundary. Every internal hop carrying plaintext prompts or evidence needs equivalent protection or a documented trusted local boundary. Disable TLS 0-RTT for admission and inference to prevent replay.

# Evidence trust closure

The strict profile requires PQ protection of manufacturer endorsements, device evidence, verifier results, workload bindings, operator credentials, model manifests, training and audit records relied upon by policy, agent mandates, receipts, issuer-key distribution, and revocation records. Required evidence with an RSA, ECDSA, or Ed25519-only trust dependency fails strict admission.

An ML-DSA verifier signing a classical device report authenticates the verifier's assertion. It does not repair the report's original forgery resistance. Such deployments label assurance `classical-dependency` and cannot satisfy `ispp-pq-1` strict policy. Likewise, wrapping a classical MPP payment or identity credential does not upgrade its underlying assurance. External payment guarantees must be assessed separately; payment is never evidence of PQ-safe identity.

# Key lifecycle and status

Trust bundles are provisioned through an independently authenticated administrative channel. Each record binds issuer, key id, public key, permitted object types, validity interval, and status authority. First-use network discovery does not establish a root. Keys are separated by role and environment. An authenticated key update cannot broaden issuer authority without administrative approval.

Before new admission and execution, verify signed status no older than 300 seconds, with at most 30 seconds of clock skew. This prototype freshness limit bounds revocation exposure and needs operational testing. Unknown or unavailable status fails closed. Key ids are never reused. Retain old public keys and status history for the audit lifetime. Receipt verification distinguishes historical validity at execution time from current key compromise; a current good status cannot establish past validity.

Rotation requires a PQ-authenticated trust update; a classical cross-signature alone is insufficient. Compromise revokes the key and affected workload sessions. Persist revocation and challenge-consumption state across restarts. Maintain authenticated time and rollback-resistant state at verifier boundaries.

# Agility and downgrade resistance

Bind `ispp-pq-1` into challenge state and signed admission. The client independently pins its minimum acceptable suite and policy digest. Reject unknown algorithms and `none`; do not negotiate the weakest shared option. A future algorithm change receives a new suite identifier, new test vectors, and a transition policy. There is no classical fallback inside this suite.

SLH-DSA, standardized in FIPS 205, offers a different mathematical basis for signatures. It is a candidate for a future offline-root or archive profile, not an implicit alternative accepted by `ispp-pq-1`. HQC selection is not a reason to invent a new KEM wire format. Use finalized, reviewed profiles when adopting additional algorithms.

# Archive and implementation requirements

Audit retention can outlive algorithms and keys. Preserve signed payload bytes, issuer status history, policy versions, and evidence openings in access-controlled archives. Renew archive attestations before an algorithm becomes untrustworthy. Renewal after compromise cannot establish that an old forged record was authentic. Long-term timestamp and archive formats need a separate profile.

Use maintained cryptographic libraries with published FIPS vectors and side-channel protections. Do not implement lattice arithmetic in application code. Validate exact key and signature lengths, encoding, canonicalization, random generation, malformed inputs, and fault behavior. FIPS algorithm selection is not FIPS module validation.

# Cost and release gates

A single ML-DSA-65 signature becomes 4412 base64url characters. Thirty-two signatures contribute about 138 KiB before payloads and keys. This is why evidence travels in bounded bodies and cached immutable references rather than HTTP headers. Session evidence can be reused only within freshness and revocation policy; each request retains its own binding and receipt.

Before release, measure signing and verification latency, evidence graph size, network overhead, and hardware key throughput. Required gates are independent cryptographic review, cross-language vectors, replay and downgrade tests, measured workload binding, a vendor hardware profile, and a selected interoperable PQ peer-authentication profile. This document does not claim those gates have passed.

# References

- [FIPS 204: ML-DSA](https://csrc.nist.gov/pubs/fips/204/final).
- [FIPS 205: SLH-DSA](https://csrc.nist.gov/pubs/fips/205/final).
- [RFC 9964: ML-DSA for JOSE and COSE](https://datatracker.ietf.org/doc/html/rfc9964).
- [RFC 10024: Hybrid key agreement for TLS 1.3](https://datatracker.ietf.org/doc/rfc10024/).
- [NIST statement, 2026-12-03](https://www.nist.gov/pqc/nist-statement-implications-recent-research-cryptographic-security).

# IANA considerations

This experimental profile requests no registrations.
