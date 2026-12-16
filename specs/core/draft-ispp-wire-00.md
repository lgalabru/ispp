---
title: "ISPP Wire Protocol and API"
abbrev: "ISPP Wire Protocol and API"
docname: draft-ispp-wire-00
version: "00"
category: info
ipr: none
submissiontype: independent
consensus: false
author:
  - name: ISPP contributors
--- abstract

ISPP Wire Protocol and API: an exploratory proposal for accountable inference from hardware to client.

--- middle

# Status and conventions

This is the proposed `ispp/0` wire contract. There is no API implementation yet. MUST, MUST NOT, SHOULD, and MAY define requirements for a conforming prototype. Examples are abbreviated and use angle-bracket placeholders for cryptographic material. They are not signed test vectors. All endpoints except discovery require existing tenant authentication over HTTPS.

# Encoding and limits

Objects use UTF-8 JSON. Reject duplicate keys, unknown fields, invalid Unicode, non-finite numbers, and integers outside the interoperable JSON range. Signed payloads use RFC 8785 JSON Canonicalization Scheme. Binary fields use unpadded base64url. Digests use `sha384:` followed by 96 lowercase hexadecimal digits. Times are integer Unix seconds. Identifiers are 128-bit random values encoded in 22 base64url characters. Nonces and commitment salts are 32 random bytes encoded in 43 base64url characters.

The following prototype limits bound memory, verification work, and replay storage. They are conservative engineering choices pending benchmarks, not cryptographic recommendations. A deployment MAY lower them in discovery but MUST NOT raise them within this version.

| Limit | Maximum |
| --- | --- |
| Discovery body | 16 KiB |
| Challenge request or response | 16 KiB |
| Single signed evidence envelope | 256 KiB |
| Admission body | 2 MiB |
| Inference request | 16 MiB |
| Inference response stream | 64 MiB |
| JSON nesting | 16 levels |
| Evidence objects per admission | 32 |
| Provenance graph | 256 nodes, depth 16 |
| Mandate chain | 4 objects |
| Challenge lifetime | 120 seconds |
| Admission lifetime before start | 60 seconds |
| Clock skew | 30 seconds |
| Execution duration | 600 seconds |
| Receipt polling | 60 attempts, at least 2 seconds apart |
| Request idempotency retention | 24 hours |
| Receipt availability | At least 24 hours after completion |

Reject oversized bodies before parsing. Bound decompressed bytes too. `ispp/0` inference requires identity content encoding, rejects query strings, and accepts only the two exact inference paths listed below. This removes ambiguous request-target and content normalization.

# Cryptographic suite

`ispp/0` defines one suite, `ispp-1`. There is no algorithm negotiation and no fallback within it.

| Purpose | Required primitive or mechanism |
| --- | --- |
| ISPP object signatures | Ed25519, JWS `EdDSA` per RFC 8037 |
| Artifact and evidence digests | SHA-384 |
| Transport | HTTPS over TLS 1.3 |

Reject unknown algorithms and `none`. Bind the suite into challenge state and signed admission; the client independently pins its minimum acceptable suite and policy digest.

# Signed envelope

Use flattened JWS JSON serialization with exactly `protected`, `payload`, and `signature`. No unprotected header, detached payload, remote key URL, or embedded self-trusted key is allowed. The decoded protected header has exactly these members:

~~~json
{"alg":"EdDSA","kid":"operator-2026-01","typ":"ispp+jws"}
~~~

`payload` is base64url of canonical payload bytes. Sign and verify the standard JWS signing input, ASCII protected encoding, dot, payload encoding, using Ed25519 per RFC 8037. The verifier MUST check that decoded payload bytes equal their canonical encoding. Resolve `kid` only within the configured trust record for `iss`. A signature proves control of a key; the trust record separately authorizes object types and claims.

Every signed payload has these required common fields:

| Field | Type | Meaning |
| --- | --- | --- |
| `version` | string | Exactly `ispp/0` |
| `type` | enum | One of the object types below |
| `id` | identifier | Issuer-unique object identifier |
| `iss` | HTTPS origin | Issuer trust-record identifier |
| `sub` | string, 256 bytes max | Subject identifier within issuer scope |
| `aud` | HTTPS origin | Intended verifier origin |
| `iat`, `exp` | integer | Issued and expiry times, `exp` greater than `iat` |
| `data` | object | Type-specific payload |

A signed-object reference is the SHA-384 digest of the canonical flattened envelope, including its signature. Binary artifact references hash exact artifact bytes. These are different reference kinds and MUST NOT be interchanged. Evidence fetching is tenant-authorized and same-origin; external issuers are resolved through configured trust records.

# Object payloads

Fields in this section are required unless marked optional. Strings are at most 256 UTF-8 bytes unless an explicit field rule overrides this. Encoded keys, signatures, and vendor evidence use their algorithm or envelope limits instead. Arrays contain at most 32 entries unless the graph limit applies. Unknown enum values fail validation. Each evidence reference names a signed envelope digest.

## Model manifest

Type `model-manifest`. `sub` is the immutable model release identifier.

~~~json
{
  "publisher":"https://models.example",
  "release":"atlas-7b-2026-12-04",
  "artifacts":[
    {"role":"weights","digest":"<sha384 digest>","size_bytes":14000000000},
    {"role":"tokenizer","digest":"<sha384 digest>","size_bytes":2000000}
  ],
  "architecture":"decoder-transformer",
  "context_tokens":32768,
  "license_refs":["https://models.example/licenses/atlas"],
  "training_runs":["<signed training-run digest>"],
  "evaluations":["<signed evaluation digest>"],
  "provenance_status":"partial",
  "limitations":["Pretraining dataset membership has not been independently audited."]
}
~~~

Artifact roles are `weights`, `tokenizer`, `adapter`, `configuration`, or `runtime`. Sizes are nonnegative integers. `context_tokens` is a positive integer. `provenance_status` is `complete`, `partial`, or `undisclosed`, reflecting the publisher's declaration, not a verifier conclusion. `limitations` entries have a 1024-byte bound. License URLs are references, never instructions for automatic fetching. Runtime configuration must resolve all execution-affecting settings through the artifact set and request binding.

## Training run

Type `training-run`. `sub` identifies the run. `data` contains `method`, `parents`, `outputs`, `code_digest`, `configuration_digest`, `started_at`, `ended_at`, `datasets`, `teachers`, `evidence_basis`, and `evidence_refs`. Parents and teachers are model-manifest references; outputs are binary artifact digests. Times are Unix seconds and ordered. Methods are `pretraining`, `continued-pretraining`, `fine-tuning`, `preference-optimization`, `distillation`, `merge`, or `quantization`.

Each dataset entry contains `id`, `version`, `commitment`, `rights_basis`, `collection_description`, `filtering_description`, and `disclosure`. Descriptions are bounded to 4096 bytes. Disclosure is `public`, `auditor-only`, or `undisclosed`. The commitment is a SHA-384 digest of a salted private dataset manifest, with its opening retained for authorized auditors. Rights basis is an issuer assertion of at most 1024 bytes, not a legal conclusion. Teachers and datasets may be empty, but a partial history must be declared in the model manifest. Graph cycles are invalid.

`evidence_basis` is `publisher-declaration`, `independent-audit`, or `measured-execution`. The signer must be authorized for the asserted basis. References alone do not establish stronger assurance. An audit must identify the actual audited run and artifacts.

## Evaluation

Type `evaluation`. Required data fields: `model_manifest`, `benchmark`, `benchmark_version`, `harness_digest`, `configuration_digest`, `evaluated_at`, `metrics`, `limitations`, `evidence_basis`, and `evidence_refs`. Metrics is an array of objects with `name`, finite numeric `value`, and `unit`. Evaluator identity comes from `iss`. Results bind to the exact model digest, not its public alias.

## Operator credential

Type `operator-credential`. Data: `operator_id`, `workload_issuer`, `jurisdiction_claims`, `evidence_basis`, `evidence_refs`. Each jurisdiction claim contains `country_code`, `basis`, and `valid_until`; country codes use ISO 3166-1 alpha-2. The trust policy decides which issuers may certify legal entities or facilities. An operator's own location assertion is not independent location evidence.

## Workload binding

Type `workload-binding`. Data: `operator_credential`, `model_manifest`, `session_key_id`, `session_public_key`, `device_evidence`, `verifier_result`, and `runtime_digest`. The public key is an RFC 8037 `OKP` JWK with curve `Ed25519`. Device evidence includes fresh challenge binding and protected session-key binding. A workload signature alone cannot prove those properties.

Vendor evidence bytes live in the evidence store, referenced by artifact digest. Their format and appraisal rules are selected by an out-of-band configured hardware profile. Unsupported hardware profiles reject strict admission. `ispp/0` does not yet define a vendor-specific appraisal implementation.

## Agent mandate

Type `agent-mandate`. Data: `principal_id`, `agent_key_id`, `agent_public_key`, `paths`, `model_manifests`, `max_output_tokens`, `delegation_remaining`, and optional `parent`. Paths are drawn from `/v1/chat/completions` and `/v1/responses`. Models are immutable manifest references. `max_output_tokens` is an integer from 1 through 1048576. `delegation_remaining` is 0 through 3. Parent is an envelope reference. A child must narrow every scope and expiry, preserve principal identity, and decrement delegation_remaining. The parent delegate signs the child. Tenant authentication does not replace mandate validation.

## Agent presentation

Type `agent-presentation`, signed by the mandate's agent key. Data contains `challenge_id`, `nonce`, `request_binding`, `mandate`, and `commitment_salt`. The nonce is server-issued. Expiry cannot exceed challenge expiry. The verifier obtains the agent public key from a validated mandate chain, not from an untrusted presentation.

## Admission

Type `admission`, signed by the provider. Data contains `challenge_id`, `request_binding`, `mandate`, `model_manifest`, `workload_binding`, `policy_digest`, `suite`, and `receipt_id`. Suite is exactly `ispp-1`. Admission expiry is the deadline to start execution, not the final receipt deadline.

## Execution receipt

Type `execution-receipt`, signed by the attested workload session key. Data contains `admission`, `request_binding`, `model_manifest`, `workload_binding`, `status`, `output_commitment`, `output_salt`, `output_bytes`, `usage`, `started_at`, and `finished_at`. Status is `completed`, `failed`, or `interrupted`. Usage contains nonnegative integer `input_tokens`, `output_tokens`, and `basis`, either `runtime-measured` or `provider-declared`. A missing measurement is not zero usage; omit `usage` entirely when unknown, the sole optional receipt data field. `output_bytes` counts committed body bytes. An interrupted receipt never asserts that the client received every emitted byte.

## Decoded receipt example

This is the complete decoded JWS payload shape. Cryptographic strings are placeholders. `iss` identifies the configured workload authority; `kid` in the protected header resolves to the validated workload session key.

~~~json
{
  "version":"ispp/0",
  "type":"execution-receipt",
  "id":"<22-character identifier>",
  "iss":"https://api.example",
  "sub":"execution-example",
  "aud":"https://client.example",
  "iat":1796385602,
  "exp":1796472002,
  "data":{
    "admission":"<signed admission digest>",
    "request_binding":"<sha384 digest>",
    "model_manifest":"<signed model-manifest digest>",
    "workload_binding":"<signed workload-binding digest>",
    "status":"completed",
    "output_commitment":"<sha384 digest>",
    "output_salt":"<43-character salt>",
    "output_bytes":312,
    "usage":{"input_tokens":8,"output_tokens":2,"basis":"runtime-measured"},
    "started_at":1796385600,
    "finished_at":1796385602
  }
}
~~~

Receipt audience is the authenticated client's registered verifier origin. Challenge creation obtains that origin from tenant configuration; a client cannot choose another tenant's audience. Shared model and training records are issued to the provider verifier origin. When clients verify provider-side records for audit, they explicitly validate that recorded audience as the provider's original verification context, not as a credential authorizing the client.

# Exact request and output binding

Let `J(x)` be RFC 8785 canonical UTF-8 and `H(x)` be SHA-384. Concatenation below uses byte strings; quoted labels include the final NUL byte. Let `salt` be decoded commitment_salt. Compute:

~~~
body_commitment = H("ISPP0-BODY\0" || salt || exact_request_body)
request_binding = H("ISPP0-REQUEST\0" || J({
  "origin": "https://api.example",
  "method": "POST",
  "path": "/v1/chat/completions",
  "content_type": "application/json",
  "body_commitment": "sha384:...",
  "model_manifest": "sha384:...",
  "policy_digest": "sha384:...",
  "idempotency_key": "..."
}))
output_commitment = H("ISPP0-OUTPUT\0" || output_salt || body_bytes)
~~~

The request body is committed as sent, not reserialized. Content type MUST be `application/json`. The service rejects alias resolution that differs from the admitted manifest. Body bytes for output are HTTP representation bytes after removing transfer framing, with identity content encoding. For SSE, include all event bytes, separators, and completion markers exactly as emitted. Hash incrementally within the response-size limit. A proxy that rewrites SSE requires a new evidence boundary and cannot preserve the original commitment claim. Salts are private to authorized parties. They prevent public digest guessing only while undisclosed.

# HTTP exchange

## Discovery

`GET /.well-known/ispp` returns 200, `application/json`:

~~~json
{
  "version":"ispp/0",
  "origin":"https://api.example",
  "suites":["ispp-1"],
  "challenge_path":"/ispp/v0/challenges",
  "admission_path":"/ispp/v0/admissions",
  "receipt_path_prefix":"/ispp/v0/receipts/",
  "evidence_path_prefix":"/ispp/v0/evidence/",
  "policy_digest":"<sha384 digest>",
  "inference_paths":["/v1/chat/completions","/v1/responses"]
}
~~~

Discovery does not establish issuer trust or authorize algorithm fallback. Clients pin a minimum policy and trust configuration independently. All advertised paths must remain same-origin.

## Challenge

`POST /ispp/v0/challenges`, `Content-Type: application/json`:

~~~json
{
  "version":"ispp/0",
  "suite":"ispp-1",
  "path":"/v1/chat/completions",
  "model_manifest":"<sha384 digest>",
  "policy_digest":"<sha384 digest>",
  "request_binding":"<sha384 digest>"
}
~~~

201 response:

~~~json
{
  "challenge_id":"<22-character identifier>",
  "nonce":"<43-character nonce>",
  "expires_at":1796385720,
  "suite":"ispp-1",
  "policy_digest":"<sha384 digest>",
  "required_evidence":["agent-mandate","model-manifest","workload-binding"]
}
~~~

The server stores the challenge's tenant, request binding, suite, policy, expiry, and nonce. Required evidence lists object-type names. Missing transitive evidence also rejects admission. The selected policy determines approved issuers and provenance requirements.

## Admission

`POST /ispp/v0/admissions` sends `version`, `presentation`, and `evidence`, where presentation is the signed agent-presentation envelope and evidence is an array of signed envelopes. The service resolves missing provider evidence locally. Request shape:

~~~json
{
  "version":"ispp/0",
  "presentation":{"protected":"<base64url>","payload":"<base64url>","signature":"<base64url>"},
  "evidence":[
    {"protected":"<base64url>","payload":"<base64url>","signature":"<base64url>"}
  ]
}
~~~

On success, return 201:

~~~json
{
  "admission_id":"<22-character identifier>",
  "admission":{"protected":"<base64url>","payload":"<base64url>","signature":"<base64url>"},
  "receipt_path":"/ispp/v0/receipts/<22-character identifier>"
}
~~~

Validate all evidence, key status, scopes, freshness, and policy before atomically consuming the challenge. A repeated identical presentation returns the stored admission within its validity. A different presentation for a consumed challenge returns 409. Admission handles are tenant-bound references, not bearer credentials.

## Inference request and response

~~~
POST /v1/chat/completions HTTP/1.1
Host: api.example
Authorization: Bearer <existing API credential>
Content-Type: application/json
ISPP-Version: ispp/0
ISPP-Admission: <admission_id>
Idempotency-Key: <22-character identifier>

{"model":"atlas-7b","messages":[{"role":"user","content":"Hello"}],"max_completion_tokens":64,"stream":false}
~~~

The service retrieves the admission, rechecks revocation and expiry, recomputes the binding from the received body and stored salt, and atomically starts one execution. The adapter uses the exact body bytes committed at challenge time. It does not add a signature field to the OpenAI body.

~~~
HTTP/1.1 200 OK
Content-Type: application/json
ISPP-Version: ispp/0
ISPP-Receipt: /ispp/v0/receipts/<receipt_id>
Cache-Control: no-store

{"id":"chatcmpl-example","object":"chat.completion","created":1796385600,"model":"atlas-7b","choices":[{"index":0,"message":{"role":"assistant","content":"Hello."},"finish_reason":"stop"}],"usage":{"prompt_tokens":8,"completion_tokens":2,"total_tokens":10}}
~~~

`/v1/responses` uses its existing request and response shapes with the same evidence headers. The request model and output-token limit must satisfy the mandate. SDK adapters must support access to these headers; ordinary SDK compatibility is not yet tested.

An idempotency key is scoped to tenant and retained for 24 hours. Reuse with a different request binding returns 409. Reuse with the same binding returns the existing result or receipt location, never starts another execution. For an active stream, return 409 with `execution-in-progress` and the receipt path; automatic stream resumption is unsupported.

## Receipt and evidence retrieval

`GET /ispp/v0/receipts/{id}` returns 202 with `Retry-After: 2` and `{"status":"pending"}` while execution is active. Once finalized it returns 200 with the flattened execution-receipt JWS, `Content-Type: application/json`, and `Cache-Control: no-store`. Return 404 for unknown or unauthorized IDs without revealing another tenant's existence; return 410 for an authorized receipt removed after retention. The service finalizes an interrupted receipt on timeout. Signing failure yields 503, never an unsigned success receipt.

`GET /ispp/v0/evidence/{digest}` returns 200 with the signed envelope as JSON, or raw vendor bytes as `application/octet-stream` for binary evidence. Clients verify the digest using its declared reference kind. No redirects are followed. All control and evidence responses use `Cache-Control: no-store`. Keys and archived status evidence must remain available for the receipt verification lifetime.

# Errors

Before streaming begins, use `application/problem+json` with `type`, `title`, `status`, and `code`. `type` is `urn:ispp:problem:` plus code. These identifiers are local to this proposal and not registered URI assignments. Optional `receipt_path` points to existing execution state. No error discloses personal claims or raw credentials.

~~~json
{"type":"urn:ispp:problem:request-binding-mismatch","title":"Request does not match admission","status":409,"code":"request-binding-mismatch"}
~~~

| HTTP | Codes |
| --- | --- |
| 400 | `invalid-payload`, `unsupported-version` |
| 401 | `authentication-required` |
| 403 | `policy-denied`, `key-revoked`, `evidence-invalid` |
| 404 | `not-found` |
| 409 | `challenge-consumed`, `request-binding-mismatch`, `idempotency-conflict`, `execution-in-progress` |
| 410 | `expired`, `receipt-expired` |
| 413 | `limit-exceeded` |
| 428 | `admission-required` |
| 429 | `rate-limited` |
| 503 | `verifier-unavailable`, `receipt-unavailable` |

After streaming starts, HTTP status cannot change. Terminate according to the upstream API's framing rules and finalize a failed or interrupted receipt. Clients must not infer a verified completion from HTTP 200 alone. Revocation or verifier unavailability fails closed for new executions.

# Verification order and conformance

Check resource limits and syntax first, then version and allowed algorithm, configured issuer key and status, JWS signature, canonical payload, type-specific fields, validity and audience, referenced evidence, policy, and binding. Only then consume the challenge or start execution. Never execute inference or settle payment merely because JSON parsing succeeds.

A conforming implementation needs cross-implementation positive vectors and negative tests for duplicate keys, signature modification, algorithm substitution, revoked keys, unknown issuers, stale challenges, wrong audiences, substituted models, changed body bytes, excessive graph depth, provenance cycles, cross-tenant receipt access, concurrent replay, and streaming truncation. This repository currently provides the specification, not those cryptographic test vectors.

# IANA considerations

No registrations are requested by this experimental draft. Header names and paths are proposed for prototype use.
