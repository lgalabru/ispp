# Research

## MPP publishing stack, 2026-12-04

Inspected [tempoxyz/mpp-specs](https://github.com/tempoxyz/mpp-specs/tree/981eec3c16b24e715ecea9ae5fe8cc8417764f0f) at `981eec3c16b24e715ecea9ae5fe8cc8417764f0f` and [paymentauth.org](https://paymentauth.org/). `scripts/gen.sh` compiles Markdown through `kramdown-rfc` and `xml2rfc` into HTML, TXT, XML, and PDF. `scripts/gen_index.py` renders a Jinja index. `pages/templates/base-styles.html` supplies system monospace typography, a 900px content width, and blue links. The index template supplies tree layout and mobile rules.

We retain that stack and CSS, with attribution and licenses. We exclude upstream analytics, payment-specific generators, and draft-submission automation. This is a local scaffold with no configured deployment.

## MPP attestation proposal, 2026-12-04

[PR #389](https://github.com/tempoxyz/mpp-specs/pull/389), by `lgalabru`, was open when inspected. Read the proposed extension at head `812bc9fd01b825b7d0cf7f6c8b61a6bf348f0c88`. It places attestation requirements inside the bound payment request, uses DCQL queries and existing credential formats, supports payer or challenge binding, and verifies before settlement. Early-settling methods use pre-flight. These are proposed semantics, not merged protocol guarantees.

ISPP can compose payer claims with admission. Agent delegation and provider execution evidence remain distinct. The [transport draft](../specs/extensions/draft-ispp-openai-00.md) records the proposed boundary.

## NVIDIA hearing, 2026-12-04

The Senate Banking Committee lists [Protecting America's AI Advantage: Oversight of U.S. Export Controls](https://www.banking.senate.gov/hearings/protecting-americas-ai-advantage-oversight-of-us-export-controls) on 2026-12-03 at 10:00, with Jensen Huang as witness. This confirms the hearing and date referenced in the project brief.

[Senator Banks's account](https://www.banks.senate.gov/news/press-releases/sen-banks-presses-nvidia-ceo-jensen-huang-at-senate-banking-committee-hearing-on-ai-export-controls/) describes questions about chip access, military end use, sales restrictions, and intermediaries. These are the senator's reported questions and allegations, not findings of liability. [ABC's reporting](https://abcnews.com/Politics/live-updates/jensen-huang-testimony-nvidia/?entryId=138636012&id=138611876) covers concerns about diversion through Megaspeed. We do not use personal allegations as protocol requirements.

Our design inference: evidence should connect hardware custody, accountable operators, workload identity, and authorized end users. A voluntary evidence protocol cannot alone stop diversion, establish location, or enforce law. Model training provenance extends this accountability question to the artifacts running on that hardware; it is our proposed scope, not a claim that the committee endorsed ISPP.

## NVIDIA GPU attestation, 2026-12-04

[NVIDIA's Attestation SDK documentation](https://docs.nvidia.com/attestation/attestation-client-tools-sdk/latest/gpu_and_switch_attestation.html) describes local and remote GPU attestation with supported confidential-computing hardware and drivers, including H100 or later supported SKUs. It also describes switch attestation prerequisites. We take this as an existing evidence source to investigate. It does not establish ISPP request receipts, training lineage, or geographical proof.

## OpenAI API surface, 2026-12-04

The [Chat API reference](https://developers.openai.com/api/reference/resources/chat) provides the existing client payload surface. ISPP proposes preserving its bodies and stream framing while an adapter negotiates evidence. The Responses API is also a target, but its event mapping and SDK behavior have not been validated. No current OpenAI support for ISPP is implied.

## Post-quantum standards and events, 2026-12-04

[NIST's statement dated 2026-12-03](https://www.nist.gov/pqc/nist-statement-implications-recent-research-cryptographic-security) responds to recent cryptographic research, maintains confidence in its PQC standards, and urges accelerated migration. It announces reassessment of deprecation timelines. We do not infer that every classical deployment has already been broken or that a replacement deadline has already been finalized.

[NIST IR 8547](https://www.nist.gov/publications/transition-post-quantum-cryptography-standards), published 2026-10-27, describes migration from quantum-vulnerable signatures and key establishment. The December statement is newer and matters when interpreting its planning horizon. Our proposal chooses PQ requirements now instead of using a migration deadline as a reason to retain classical-only protection.

[FIPS 204](https://csrc.nist.gov/pubs/fips/204/final) standardizes ML-DSA signatures. [FIPS 205](https://csrc.nist.gov/pubs/fips/205/final) standardizes SLH-DSA signatures. They serve different deployment tradeoffs. We propose ML-DSA-65 for online evidence and reserve a separate decision for hash-based offline signatures. This parameter choice is ours, not a universal NIST mandate.

[RFC 9964](https://datatracker.ietf.org/doc/html/rfc9964), published 2026-05, defines ML-DSA JOSE and COSE serialization. Its ML-DSA-65 public keys are 1952 bytes and signatures 3309 bytes. It specifies the empty context and AKP key encoding. The proposed wire format uses its existing JWS integration rather than inventing a signature envelope.

[RFC 10024](https://datatracker.ietf.org/doc/rfc10024/), published 2026-08, defines hybrid TLS 1.3 key agreement including X25519MLKEM768. This addresses key establishment; it does not make a classical server certificate quantum-resistant. Our strict profile keeps peer authentication as an independent requirement.

[NIST selected HQC on 2025-03-11](https://www.nist.gov/news-events/news/2025/03/nist-selects-hqc-fifth-algorithm-post-quantum-encryption) as a backup based on different mathematics from ML-KEM. That announcement projected a final standard in 2027. We do not treat selection or the projected schedule as a finalized interoperable profile. HQC is excluded from the initial suite.

Protocol implications: inventory every issuer and hardware trust dependency, reject downgrade, protect stored traffic against later decryption, and retain authenticated historical key status. Wrapping classical evidence in a PQ signature changes who attests to it, not the underlying evidence's forgery resistance. See [ADR 0001](adr/0001-pq-wire-profile.md).

## Inference API conventions and governance, 2026-12-04

[Open Responses](https://www.openresponses.org/) publishes a multi-provider LLM interface derived from the Responses API. Its [repository](https://github.com/openresponses/openresponses) includes OpenAPI schemas, dated schema releases, and compliance tests. This is a concrete specification effort, not just a name for compatible servers.

The [Agentic AI Foundation project page](https://aaif.io/projects/open-responses) confirms Open Responses is hosted there. The [technical charter](https://www.openresponses.org/governance), adopted 2026-10-21, establishes the project under LF Projects, LLC and assigns technical oversight to a TSC. This provides a vendor-neutral project name and foundation governance. It does not imply every inference provider implements the specification or that Chat Completions has been renamed.

[KServe's Open Inference Protocol](https://github.com/kserve/open-inference-protocol) maintains REST and gRPC inference specifications, with community meetings and adoption across serving runtimes. Its model-serving tensor interface is distinct from conversational Responses payloads. The [KServe roadmap](https://github.com/kserve/kserve/blob/master/ROADMAP.md) records GenAI task API extension work, including a community-maintained OpenAI schema. A roadmap records intent, not evidence that a final replacement conversation standard shipped.

The [AAIF project list](https://aaif.io/projects) distinguishes Open Responses from MCP and A2A. MCP concerns application integration with tools and data; A2A concerns agent-to-agent communication. These are adjacent layers, not alternative names for model inference APIs.

We propose the page title `Inference API Profiles`, with separate Open Responses and Chat Completions compatibility sections. The former is the appropriate neutral convention for `/v1/responses`; the latter retains a precise description of its origin. OIP remains a candidate for a future runtime-facing profile. A pinned Open Responses schema release and acceptance-test run are required before claiming implementation conformance.
