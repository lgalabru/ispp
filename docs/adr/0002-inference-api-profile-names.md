# ADR 0002: Name inference API profiles by their actual conventions

Status: proposed

## Context

The transport page used a vendor name for both supported API families. [Research](../RESEARCH.md#inference-api-conventions-and-governance-2026-12-04) identifies Open Responses as an AAIF-hosted specification with published governance and compliance tooling.

## Decision

We call the page `Inference API Profiles`. We distinguish Open Responses at `/v1/responses` from Chat Completions compatibility at `/v1/chat/completions`. We retain the existing draft filename and URL to preserve links. See [design](../DESIGN.md#client-compatibility).

## Consequences

Readers get a neutral name without conflating two interfaces. We target Open Responses semantics but claim no conformance until we pin a schema and run acceptance tests. OIP, MCP, and A2A remain distinct protocols with different roles. WebSocket and stateful-context evidence need separate work.
