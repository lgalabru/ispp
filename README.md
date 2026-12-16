# ISPP: Inference Supply Chain Protocol

Working drafts of a protocol that lets an inference client check which model answered, on which hardware, run by whom, on behalf of which agent. Today the client takes all of that on trust. ISPP attaches signed evidence to ordinary OpenAI-compatible calls: clients get per-request receipts that catch model substitution, agents carry scoped mandates that trace back to an accountable principal, operators and model publishers can prove what they serve, and auditors can replay each admission decision. Request and response bodies stay unchanged.

Read it at https://lgalabru.github.io/ispp/.

Start with [the API contracts](docs/CONTRACTS.md), [the design](docs/DESIGN.md), [the exploration](docs/rfd/0001-inference-supply-chain.md), and [the research](docs/RESEARCH.md). This is a proposal, not a deployed protocol or a claim of regulatory compliance.

## Build and preview

```
make docker-build
make build
make site
```

Open http://localhost:8000. The build creates HTML, TXT, XML, and PDF in `artifacts/`. Local builds use `make build-local` after installing the dependencies in `Gemfile.lock` and `requirements.txt`.

## Publishing stack

Adapted from `tempoxyz/mpp-specs` at `981eec3c16b24e715ecea9ae5fe8cc8417764f0f`: kramdown-rfc, xml2rfc, Python, Jinja2, and the original monospace index CSS. Upstream license notices are retained. Analytics and MPP-specific publishing automation are excluded. `.github/workflows/pages.yml` builds `artifacts/` on every push to `main` and publishes it to GitHub Pages at https://lgalabru.github.io/ispp/.
