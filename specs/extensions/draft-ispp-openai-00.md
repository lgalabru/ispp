---
title: "Inference API Profiles"
abbrev: "Inference API Profiles"
docname: draft-ispp-openai-00
version: "00"
category: info
ipr: none
submissiontype: independent
consensus: false
author:
  - name: ISPP contributors
--- abstract

Inference API Profiles: an exploratory proposal for accountable inference from hardware to client.

--- middle

# Status

This is a proposed transport profile. The Wire Protocol and API draft now defines the proposed headers, paths, payloads, binding bytes, limits, and errors. Names remain unregistered. SDK compatibility requires implementation testing.

# Compatibility target

Preserve existing Chat Completions and Responses request bodies, response bodies, and server-sent event framing. Keep existing API authorization intact. Negotiate evidence through additional HTTP headers and an authenticated sidecar resource. The transport adapter handles challenges without requiring applications to rewrite prompts or parse custom stream events.

# Naming and standards alignment

This page defines proposed ISPP bindings for two inference API families. It does not claim conformance certification.

| Profile | Endpoint | Convention |
| --- | --- | --- |
| Open Responses | `/v1/responses` | Published multi-provider specification, with schemas and acceptance tests |
| Chat Completions compatibility | `/v1/chat/completions` | Widely implemented OpenAI-origin API shape; provider behavior still varies |

[Open Responses](https://www.openresponses.org/specification) is the appropriate vendor-neutral name for the Responses profile. It is an [Agentic AI Foundation project](https://aaif.io/projects/open-responses), with a [technical charter adopted 2026-10-21](https://www.openresponses.org/governance). Its name does not rename Chat Completions, and a server supporting one endpoint does not necessarily support the other.

[KServe's Open Inference Protocol](https://github.com/kserve/open-inference-protocol) defines REST and gRPC model-serving interfaces. Its tensor-oriented inference API is distinct from these conversational formats. KServe's roadmap also records GenAI task API work. We should evaluate it for a future runtime-facing ISPP profile rather than call the current endpoints OIP.

The Agentic AI Foundation also hosts MCP for application/tool and data integration and A2A for communication between agents. Neither name describes the model inference request body in this profile. ISPP adds evidence and admission around inference; it does not replace these upstream API conventions.

# Request examples

These examples target a hypothetical provider at `https://api.example`. The local ISPP site serves documentation only. Tokens, admissions, and signatures below are placeholders. Examples require an ISPP-aware adapter to complete challenge and admission first, as specified in the Wire Protocol and API draft.

For each request, serialize the body once, compute its request binding, and obtain an admission for that exact body, endpoint, model manifest, policy, and idempotency key. `--data-binary` preserves the saved bytes. Editing the file or changing `stream` after admission requires a new admission. Each example is a separate request.

## Open Responses request

Save this JSON as `response-request.json` before computing the admission binding:

~~~json
{
  "model": "atlas-7b",
  "input": [
    {
      "role": "user",
      "content": [
        {"type": "input_text", "text": "Explain inference provenance in one sentence."}
      ]
    }
  ],
  "max_output_tokens": 128,
  "store": false,
  "stream": false
}
~~~

After admission, send the saved bytes:

~~~sh
curl --include 'https://api.example/v1/responses' \
  --header 'Authorization: Bearer <api-token>' \
  --header 'Content-Type: application/json' \
  --header 'ISPP-Version: ispp/0' \
  --header 'ISPP-Admission: <admission-id>' \
  --header 'Idempotency-Key: <bound-idempotency-key>' \
  --data-binary @response-request.json
~~~

The provider returns its normal Open Responses body and adds receipt metadata in headers:

~~~text
HTTP/1.1 200 OK
Content-Type: application/json
ISPP-Version: ispp/0
ISPP-Receipt: /ispp/v0/receipts/<receipt-id>
Cache-Control: no-store
~~~

The following is an excerpt of the response body, not a complete conformance fixture:

~~~json
{
  "id": "resp_example",
  "object": "response",
  "status": "completed",
  "model": "atlas-7b",
  "output": [
    {
      "id": "msg_example",
      "type": "message",
      "role": "assistant",
      "status": "completed",
      "content": [
        {
          "type": "output_text",
          "text": "Inference provenance connects a result to its model, runtime, and authorization.",
          "annotations": []
        }
      ]
    }
  ]
}
~~~

Model aliases are convenient request names. The signed admission and receipt bind the immutable model manifest, including weights and adapters. Neither an alias nor this response excerpt establishes training provenance.

## Chat Completions request

Save as `chat-request.json`, then obtain a separate admission:

~~~json
{
  "model": "atlas-7b",
  "messages": [
    {"role": "user", "content": "Explain inference provenance in one sentence."}
  ],
  "max_completion_tokens": 128,
  "stream": false
}
~~~

~~~sh
curl --include 'https://api.example/v1/chat/completions' \
  --header 'Authorization: Bearer <api-token>' \
  --header 'Content-Type: application/json' \
  --header 'ISPP-Version: ispp/0' \
  --header 'ISPP-Admission: <chat-admission-id>' \
  --header 'Idempotency-Key: <chat-bound-idempotency-key>' \
  --data-binary @chat-request.json
~~~

Illustrative response body, accompanied by the same ISPP receipt headers:

~~~json
{
  "id": "chatcmpl-example",
  "object": "chat.completion",
  "created": 1796385600,
  "model": "atlas-7b",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Inference provenance connects a result to its model, runtime, and authorization."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {"prompt_tokens": 14, "completion_tokens": 16, "total_tokens": 30}
}
~~~

Token counts are illustrative, not measured. Providers differ in supported fields and model behavior. Compatibility testing must include output limits, tool calls, errors, and streaming rather than only endpoint names.

## Streaming request

Save an Open Responses request with `stream: true` as `stream-request.json` and obtain a new admission for those bytes:

~~~json
{
  "model": "atlas-7b",
  "input": "Say hello.",
  "max_output_tokens": 32,
  "store": false,
  "stream": true
}
~~~

~~~sh
curl --no-buffer --dump-header stream-headers.txt \
  'https://api.example/v1/responses' \
  --header 'Authorization: Bearer <api-token>' \
  --header 'Content-Type: application/json' \
  --header 'ISPP-Version: ispp/0' \
  --header 'ISPP-Admission: <stream-admission-id>' \
  --header 'Idempotency-Key: <stream-bound-idempotency-key>' \
  --data-binary @stream-request.json \
  --output stream-body.sse
~~~

The response uses `Content-Type: text/event-stream`. Open Responses uses typed lifecycle events; Chat Completions uses its own chunk format. Preserve the upstream format. The adapter commits the exact SSE body bytes without mixing response headers into the output commitment. A final API event describes API completion, while the signed ISPP receipt separately establishes verified execution status.

This profile covers HTTP JSON and HTTP SSE. Open Responses WebSocket transport is outside `ispp/0`; it needs separate per-turn admission and output-binding rules. Stateful continuation, remote media, and hosted tools also require evidence for resolved context and external effects before making a complete-input provenance claim. A request-byte commitment alone does not attest those hidden inputs.

## Retrieve execution evidence

Read the same-origin receipt path from the response headers. A handle is not authorization:

~~~sh
curl --include \
  'https://api.example/ispp/v0/receipts/<receipt-id>' \
  --header 'Authorization: Bearer <api-token>'
~~~

While execution is pending, the service returns 202 and `Retry-After: 2`:

~~~json
{"status":"pending"}
~~~

After finalization, 200 carries the flattened JWS envelope:

~~~json
{
  "protected": "<base64url-protected-header>",
  "payload": "<base64url-canonical-receipt-payload>",
  "signature": "<base64url-ML-DSA-65-signature>"
}
~~~

The adapter verifies the signature, trusted workload key, admission reference, model manifest, output commitment, and status according to the wire and PQ profiles. Decoding the payload is not verification. Follow the receipt's model manifest to inspect training lineage and issuer claims; the receipt does not turn those claims into independently audited facts.

## Admission failure

A strict ISPP endpoint rejects inference without valid admission before executing the model:

~~~text
HTTP/1.1 428 Precondition Required
Content-Type: application/problem+json
Cache-Control: no-store
~~~

~~~json
{
  "type": "urn:ispp:problem:admission-required",
  "title": "ISPP admission is required",
  "status": 428,
  "code": "admission-required"
}
~~~

These control failures are an ISPP extension. An ordinary inference SDK may need an adapter to interpret them and perform admission. No SDK interoperability claim is made by these examples.

# Streaming

An initial response cannot attest the final output. Keep stream bytes unchanged, then finalize a receipt that commits to an explicitly defined ordered stream representation. An interrupted stream yields an interrupted receipt, never a completed one. The Wire Protocol and API draft requires identity encoding and commits to the exact emitted representation bytes, including SSE separators. SDK and proxy behavior still require interoperability tests.

# Payment composition

MPP PR #389 proposes payer attestations in payment challenges, using issuer constraints and verification before settlement. It remains an open proposal. ISPP can reuse that admission mechanism when payment is required, while provider execution evidence flows in the opposite direction. An agent mandate remains separate from facts about a payer.

For methods that settle before server verification, use the proposal's pre-flight pattern. Bind the resulting admission ticket to the inference request and expire it promptly. Recheck required revocation before execution. Settlement, execution failure, and refunds require explicit commercial semantics; a payment receipt is not an execution receipt.

# Failures and retries

Evidence-required requests fail before inference when required evidence is absent or invalid. A legacy client may use a separate optional-evidence policy, but must never receive a falsely verified result. Define idempotency across admission, payment, and execution before automatic retries. Tool calls attest model output only; tool execution needs its own evidence.

# Security considerations

Bind headers to the admitted request so proxies cannot strip required policy. Test SDK header access, gateway limits, buffering, stream termination, and cross-tenant receipt access before claiming compatibility.

# IANA considerations

This exploration requests no registrations.

