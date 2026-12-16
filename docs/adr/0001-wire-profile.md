# ADR 0001: Define the wire profile with separate admission

Status: proposed

## Context

The initial architecture had no payload or request contract. See [design](../DESIGN.md#wire-contract).

## Decision

We propose Ed25519 JWS (RFC 8037) for signed objects, SHA-384 commitments, and a separate admission exchange. The suite `ispp-1` has no algorithm negotiation or fallback.

We preserve existing inference bodies and stream bytes. Evidence chains travel in bounded JSON bodies. A receipt endpoint provides final evidence after a stream ends.

An earlier revision of this record required a post-quantum suite (ML-DSA-65 signatures, hybrid ML-KEM transport, and a PQ-protected hardware trust chain). It was removed on 2026-12-16; the project no longer targets post-quantum resistance.

## Consequences

Clients need a transport adapter. Evidence chains still exceed what headers can carry, so admission stays a separate exchange. The prototype cannot claim full interoperability until vendor evidence profiles are selected and tested.

## Possible future improvements

Add schema and cryptographic vector suites before implementation conformance claims.
