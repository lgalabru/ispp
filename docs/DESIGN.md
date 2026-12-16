# ISPP design

ISPP explores verifiable accountability across the inference supply chain. The protocol is a working proposal. Hardware signatures are an explicit assumption; arbitrary signed bytes do not prove execution.

## Evidence flow

```
Manufacturer trust root -> device evidence -> verifier result
                                               |
Operator credential -> workload/session key ----+
                                               |
Principal mandate -> agent key -> request -> execution receipt
                                               |
                                      policy verifier / auditor
```

A manufacturer certifies hardware keys. An independent verifier appraises device evidence against approved measurements. An operator binds a workload session to that evidence. A principal delegates scoped authority to an agent. A receipt binds the authorized request and resulting output to the workload session.

Each arrow needs cryptographic binding, freshness, issuer trust, and revocation semantics. A provider cannot upgrade its own assertion into hardware evidence. Location and beneficial ownership require distinct accountable issuers.

## Model provenance

A signed model manifest identifies weights, tokenizer, adapters, configuration, and publisher. Its lineage links base checkpoints, training runs, datasets, transformations, and evaluations. Each claim distinguishes publisher declarations, independent audit, and measured execution evidence. The workload binds the exact loaded artifacts to this manifest. See [the model provenance draft](../specs/extensions/draft-ispp-model-provenance-00.md). Unknown training history remains explicit.

## Client compatibility

The proposed profiles preserve Open Responses and Chat Completions request bodies and response streams. [Inference API Profiles](../specs/extensions/draft-ispp-openai-00.md) includes requests, response examples, streaming, and receipt retrieval. Open Responses is the neutral specification name for the Responses interface; it does not rename Chat Completions. See [ADR 0002](adr/0002-inference-api-profile-names.md). Opt-in HTTP headers negotiate evidence. An authenticated receipt endpoint carries evidence too large for headers and final stream receipts. Existing clients can consume ordinary inference; evidence-required deployments need an aware transport adapter. Compatibility has not been tested against SDKs.

## Policy boundary

ISPP transports evidence and records policy decisions. Authorities define acceptable issuers, jurisdictions, workloads, delegation scopes, and audit access. This proposal does not define law or make nonparticipating hardware enforce it. See [the exploration](rfd/0001-inference-supply-chain.md) for unresolved choices and [research](RESEARCH.md) for sources.

## Publishing

Markdown specifications compile through kramdown-rfc and xml2rfc. Jinja renders the index with the CSS used by paymentauth.org. The generated site is static. Network and PDF tooling dominate build time; the serving path requires no application server, database, or JavaScript.

## Wire contract and post-quantum security

[CONTRACTS.md](CONTRACTS.md) points to the proposed payload and HTTP definitions. Admission is a separate authenticated exchange so large signatures stay out of headers. Requests and output streams bind to exact representation bytes. The strict profile uses ML-DSA-65 signatures, SHA-384 commitments, and hybrid ML-KEM transport key establishment. Full PQ assurance also requires PQ peer authentication and a PQ-protected hardware trust chain. Classical dependencies reject strict admission. These requirements are specified but not implemented.

See [ADR 0001](adr/0001-pq-wire-profile.md) for the proposed choices and [research](RESEARCH.md) for the dated standards review.
