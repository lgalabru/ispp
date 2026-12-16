---
title: "Model Provenance and Training Lineage"
abbrev: "Model Provenance and Training Lineage"
docname: draft-ispp-model-provenance-00
version: "00"
category: info
ipr: none
submissiontype: independent
consensus: false
author:
  - name: ISPP contributors
--- abstract

Model Provenance and Training Lineage: an exploratory proposal for accountable inference from hardware to client.

--- middle

# Status

This profile is a design proposal. It defines the evidence we want to exchange before selecting a serialization or credential format.

# Model manifest

A signed manifest identifies the publisher, immutable release identifier, artifact digests, architecture declaration, tokenizer, adapters, quantization, inference configuration, license references, and intended-use declarations. A hosted model name maps to a manifest digest at execution time. Proprietary artifacts may remain private, but verification requires an accountable party able to inspect their binding.

# Training lineage

The provenance graph links a released model to base checkpoints and transformation runs. Each run records its accountable operator, parent artifacts, output artifacts, training method, code and configuration digests, time interval, and evidence references. Methods include pretraining, continued pretraining, supervised fine-tuning, preference optimization, distillation, merging, and quantization. A production schema will assign versioned identifiers to these methods.

Training declarations include dataset version commitments, collection and filtering methods, synthetic-data origin, licenses or rights assertions, consent or opt-out handling where applicable, and known gaps. Distillation identifies teacher models and versions where disclosed. Compute and hardware claims name their evidence source. Sensitive data remains in access-controlled records; a commitment supports later checking without publishing the dataset.

A signed training-run record proves who made the declaration. It does not establish that the declared dataset was actually used. Stronger evidence needs measured training execution, trustworthy data ingestion, reproducible runs where feasible, and independent audit. Nondeterministic training requires an explicit verification method rather than an assumption of bit-for-bit reproducibility.

# Evaluations

Evaluation records bind to the exact evaluated artifact and identify the evaluator, benchmark version, harness digest, parameters, date, results, and limitations. Publishers disclose known contamination and overlap assessments. Evaluation claims are not general guarantees of safety, truthfulness, or legal compliance.

# Evidence quality

Each claim carries its origin and verification basis: publisher declaration, independent audit, or measured execution evidence. These are distinct kinds of support, not a universal ranking. A verifier reports unknown provenance explicitly. Missing ancestors must not silently become verified ancestry. A valid signature on a manifest does not validate its contents.

# Inference binding

The measured runtime binds the loaded artifact set to the manifest digest. Each receipt references that digest, including adapters and transformations. Routing between models produces separate evidence for the actual selected artifacts. A model alias change cannot preserve a prior manifest binding.

# Lifecycle and policy

Supersession and withdrawal records reference immutable earlier manifests. Key revocation and claim correction are distinct events. Policy may require specific training disclosures, independent audits, evaluation freshness, or a prohibited-data assertion, but the verifier records which evidence supports the decision. No disclosure is treated as proof of absence.

# Security and privacy considerations

Dataset digests do not prove licensing or absence of personal information. Public lineage can expose trade secrets and enable membership inference. Selective disclosure and auditor-only access must preserve enough binding to detect substitutions. Bound graph traversal and detect cycles before accepting lineage. A future wire profile must set concrete graph and evidence limits.

# IANA considerations

This exploration requests no registrations.

