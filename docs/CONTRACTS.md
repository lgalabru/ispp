# ISPP contracts

Status: proposed wire contract, version `ispp/0`. No API server or cryptographic implementation exists in this repository. The local server only serves specifications.

The authoritative payload and HTTP definitions are in [Wire Protocol and API](../specs/core/draft-ispp-wire-00.md). Cryptographic processing is in [Post-Quantum Security](../specs/extensions/draft-ispp-pq-00.md). These drafts define a prototype target, not a production security certification.

| Surface | Contract |
| --- | --- |
| Discovery | `GET /.well-known/ispp` |
| Admission challenge | `POST /ispp/v0/challenges` |
| Agent presentation | `POST /ispp/v0/admissions` |
| Inference | `POST /v1/chat/completions` or `POST /v1/responses` |
| Execution receipt | `GET /ispp/v0/receipts/{id}` |
| Evidence retrieval | `GET /ispp/v0/evidence/{digest}` |
| Issuer keys and status | Configured issuer trust bundle, never an arbitrary payload URL |

Examples use reserved `.example` origins. Angle-bracket strings are explanatory placeholders, not valid signatures, digests, or test vectors. Passing JSON syntax checks does not validate cryptography. Conformance requires cross-implementation signed vectors and attack tests described in the wire draft.
