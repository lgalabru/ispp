# ADR 0001: Define a strict PQ wire profile with separate admission

Status: proposed

## Context

The initial architecture had no payload or request contract. The project requires post-quantum resistance across the supply chain. [Research](../RESEARCH.md) records current NIST and IETF publications. See [design](../DESIGN.md#wire-contract-and-post-quantum-security).

## Decision

We propose ML-DSA-65 JWS for signed objects, SHA-384 commitments, and a separate admission exchange. We use published hybrid ML-KEM TLS key establishment. Strict assurance also requires PQ authentication and PQ-protected evidence dependencies. We reject classical fallback within the suite.

We preserve existing inference bodies and stream bytes. Large evidence travels in bounded JSON bodies. A receipt endpoint provides final evidence after a stream ends.

## Consequences

Clients need a transport adapter. Signatures add kilobytes, so embedding chains in headers is unsuitable. Current classical hardware evidence cannot satisfy strict PQ assurance. A PQ wrapper does not repair it. The prototype cannot claim full interoperability until peer-authentication and vendor evidence profiles are selected and tested.

## Possible future improvements

Evaluate SLH-DSA for offline roots and archives after defining a reviewed serialization profile. Add schema and cryptographic vector suites before implementation conformance claims.
