<div align="center">

# MAS Reliability Observatory

### Detect faults. Trace their origin. Recover with verification.

**An observable, fault-injection-driven reliability framework for LLM-powered multi-agent systems.**

![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=flat-square&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-REST%20%2B%20WebSocket-009688?style=flat-square&logo=fastapi&logoColor=white)
![React](https://img.shields.io/badge/React-19-61DAFB?style=flat-square&logo=react&logoColor=black)
![TypeScript](https://img.shields.io/badge/TypeScript-6-3178C6?style=flat-square&logo=typescript&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind%20CSS-3.4-06B6D4?style=flat-square&logo=tailwindcss&logoColor=white)

![AI Agents](https://img.shields.io/badge/Architecture-Multi--Agent-7C3AED?style=flat-square)
![SciFact](https://img.shields.io/badge/Benchmark-SciFact-2563EB?style=flat-square)
![Mock LLM](https://img.shields.io/badge/Mock%20LLM-No%20API%20Key%20Required-16A34A?style=flat-square)
![Research](https://img.shields.io/badge/Project-Research%20Capstone-4338CA?style=flat-square)

[Overview](#overview) · [Architecture](#system-architecture) · [Features](#core-capabilities) · [Benchmark](#empirical-evaluation) · [Quick Start](#quick-start) · [API](#api-reference) · [Testing](#testing-and-reproducibility)

**VIT-AP University · School of Computer Science and Engineering · Research Capstone**

</div>

---

## Overview

Multi-agent AI systems break complex tasks into specialized subtasks. But when an agent passes a corrupted claim, missing citation, or misleading interpretation to another agent, that error can propagate silently through the entire workflow — even when each message looks structurally valid.

**MAS Reliability Observatory** makes those failures measurable, inspectable, and actionable. It combines retrieval-augmented scientific claim verification, controlled fault injection, sequential semantic validation, independent peer-consistency checking, deterministic safety decisions, bounded recovery, and end-to-end telemetry in one research platform.

The core idea is not simply to generate another AI response. It is to **evaluate whether an agent handoff is trustworthy before allowing it to influence the final output**.

| Research question | Engineering approach |
|---|---|
| Can a silent handoff corruption be detected? | Eight-axis sequential validation and peer disagreement scoring |
| Where did a failure originate? | Correlated message traces, handoff localization, and detection latency |
| Can a faulty output be corrected? | Bounded regeneration followed by condition-dependent verification |
| What if correction fails? | Controlled abstention rather than unverified synthesis |
| Is the intervention actually useful? | Paired baseline comparisons, confidence intervals, and reproducible fault experiments |

<div align="center">

| **3** collaborating agents | **8** validation axes | **7** fault operators | **4** execution conditions |
|:---:|:---:|:---:|:---:|
| Planner · Evidence · Critical | Structural + semantic checks | Controlled corruptions | Baseline + ablations |

| **5,183** abstracts | **200** labeled claims | **648** recorded benchmark runs |
|:---:|:---:|:---:|
| SciFact corpus | Curated dataset | 12 eval claims × 18 scenarios × 3 conditions |

</div>

## The Observatory

The React interface is connected to the FastAPI runtime through REST and WebSocket APIs. It exposes the execution process, rather than displaying only a final answer.

<div align="center">

<img src="presentation%20docs/images/figure5_live_pipeline.png" alt="Actual MAS Reliability Observatory interface showing the interactive live pipeline topology" width="100%"/>

<sub>Existing project screenshot — live agent topology, handoff, validator, peer check, safety guard, recovery and re-validation.</sub>

</div>

From a single experiment workspace, users can:

- Configure a scientific question, execution condition, provider, targeted fault, severity, and validation thresholds.
- Inspect individual pipeline stages and agent handoff payloads as the execution progresses.
- Examine the eight validation checks, failed claims, and peer-consistency disagreement scores.
- Follow guard decisions, recovery attempts, re-validation, root-cause diagnostics, and final reliability status.
- Monitor runtime events and the final synthesized report or abstention outcome.

The frontend also reconciles streamed WebSocket events with the final backend response through a canonical state layer, reducing stale-event and inconsistent-status display problems.

## System Architecture

```mermaid
flowchart TD
    U["Observatory UI · React"] <-->|"REST + WebSocket"| API["FastAPI orchestration"]
    API --> P["Planner agent"]
    P --> R["SciFact dense retrieval"]
    R --> E["Evidence agent"]
    R --> C["Critical agent"]
    E --> H["Agent handoffs"]
    C --> H
    F["Controlled fault injector"] -.->|"Selected handoff"| H
    H --> V["Sequential validator"]
    H --> PC["Peer consistency"]
    V --> G{"Safety guard"}
    PC --> G
    G -->|"ALLOW"| S["Planner synthesis"]
    G -->|"RECOVER"| REC["Regenerate evidence"]
    REC --> RV{"Recovery verification"}
    RV -->|"Pass"| S
    RV -->|"Retry budget exhausted"| AB["Controlled abstention"]
    S --> J["Judge and evaluation"]
    AB --> J
    H -.-> T["Runtime traces and attribution"]
    G -.-> T
    REC -.-> T
    J --> OUT["Final result and metrics"]
    T --> OUT
    OUT --> API
```

> The diagram represents the logical data flow. Fault injection can also target the Planner → Evidence handoff before agent generation.

### Agent responsibilities

| Component | Responsibility |
|---|---|
| **Planner** | Decomposes the question into evidence and critical subtasks, preserves constraints, and synthesizes the final report. |
| **Evidence Agent** | Produces research claims with supporting document references using retrieved scientific context. |
| **Critical Agent** | Independently generates counterclaims, qualifications, or competing interpretations without first seeing Evidence's output. |
| **Retriever** | Embeds the input and ranks abstracts by cosine similarity, providing top-k relevant passages to both agents. |
| **Orchestrator** | Coordinates agent execution, fault injection, validation, guard decisions, recovery, synthesis, and telemetry. |

### End-to-end execution

1. The Planner receives a scientific claim and prepares the two agent subtasks.
2. The retriever selects relevant abstracts from the SciFact corpus.
3. Evidence and Critical independently produce structured outputs.
4. The optional fault injector corrupts a chosen handoff.
5. The configured validation mechanisms evaluate the resulting messages.
6. The safety guard allows execution or requests recovery.
7. The recovery loop regenerates Evidence's output and verifies the result; unsuccessful retries can end in abstention.
8. The Planner synthesizes the accepted output. The API adds evaluation, trace, and attribution information for inspection.

---

## Core Capabilities

### 1. Retrieval-augmented multi-agent reasoning

A lightweight in-memory vector index uses **Sentence Transformers (all-MiniLM-L6-v2)** and NumPy cosine similarity to retrieve relevant Scientific Claim Verification (SciFact) abstracts.

- 5,183 indexed abstracts; 200 labeled questions in the supplied curated dataset.
- Default top-k retrieval: 5 abstracts.
- Precomputed embedding cache: `mas_scifact_index.npz`.
- Structured Pydantic contracts for planner output, claims, citations, validation results, final reports, and run telemetry.
- No external vector database required for this corpus size.

### 2. Controlled fault injection

The fault injection layer deliberately modifies messages without mutating the original output, simulating silent structural and semantic failures under reproducible conditions.

| Fault operator | Injected failure |
|---|---|
| `drop_field` | Removes an important field, such as a supporting citation. |
| `contradict_claim` | Distorts or reverses the meaning of a claim. |
| `wrong_source` | Substitutes a real but potentially irrelevant source. |
| `fabricated_citation` | Inserts a source identifier absent from the corpus. |
| `fabricated_detail` | Adds unsupported, invented specifics. |
| `truncate_context` | Drops part of the downstream claim context. |
| `semantic_drift` | Changes a claim to an unrelated topic. |

Each experiment can choose low, medium, or high severity; the injected behavior varies by operator. The runtime supports targeting `planner->evidence`, `evidence->validator`, and `critical->validator`, with applicable operators depending on the message type. A recorded fault type, severity and location provide experimental ground truth.

### 3. Eight-axis sequential handoff validation

The validator combines typed schemas, similarity scoring, lexical checks, citation lookup, and optional natural language inference (NLI). Its pass/fail decision does **not** require a generative LLM.

| Axis | What it examines |
|---|---|
| Schema | Message structure, required fields and claim integrity |
| Context preservation | Upstream constraints, retained claims and context |
| Intent alignment | Relevance to the Planner's assigned task |
| Citation grounding | Existence and relevance of source identifiers |
| Claim-evidence support | Whether referenced passages support the claims |
| Contradiction | Opposing meaning or unsupported negation |
| Semantic drift | Departure from the original research topic |
| Completeness | Whether the output provides substantive task coverage |

The result exposes individual check statuses, failure reasons, and claim-level diagnostics. Embedding utilities can fall back to character n-gram similarity or rule-based checks when neural models are unavailable.

### 4. Cross-agent peer consistency

Evidence and Critical form a separate reliability signal. The checker compares claim pairs using semantic similarity, polarity-aware heuristics, and optionally the `cross-encoder/nli-deberta-v3-small` NLI model.

A configurable disagreement threshold determines when a score should trigger intervention. The system retains flagged claim pairs and optional debugging information, allowing researchers to inspect **why** a disagreement occurred rather than treating disagreement as proof of factual error.

### 5. Deterministic safety guard and recovery

| Outcome | Meaning |
|---|---|
| `ALLOW` | Active detection signals did not flag the output. |
| `RECOVER` | Sequential validation, peer consistency, or both triggered regeneration. |
| `ABSTAIN` | Recovery could not establish an acceptable result within the retry budget. |

```mermaid
stateDiagram-v2
    [*] --> Inspect
    Inspect --> Accepted: No active signal flags
    Inspect --> Recover: Fault signal
    Recover --> Verify: Regenerate evidence
    Verify --> Accepted: Verification passes
    Verify --> Recover: Retry remaining
    Verify --> Abstained: Retry budget exhausted
    Accepted --> [*]
    Abstained --> [*]
```

In Condition C, recovery verification uses the alternate signal when only one detector flagged the handoff, or requires both signals to pass when both flagged it. The default recovery budget is **two attempts**. Regeneration receives diagnostic context, including failed checks and available source IDs.

The final execution state distinguishes `ACCEPTED`, `ACCEPTED_AFTER_RECOVERY`, and `ABSTAINED`. These labels describe the framework's operational decision, not a guarantee of factual correctness.

### 6. Runtime monitoring and failure attribution

Every run has a correlation ID. Structured JSONL logs allow the system to reconstruct agent communications, inspect the original and corrupted outputs, localize probable failure origin, and calculate detection latency.

| Artifact | Contents |
|---|---|
| `logs/messages.jsonl` | Agent-to-agent messages and payloads |
| `logs/events.jsonl` | Timestamped stage events and metadata |
| `logs/runs.jsonl` | Run outcomes, fault records, guard decisions and performance |
| `results/*.jsonl` | Per-run experimental records |
| `results/*.json` | Aggregated statistics and analysis |

Detection latency is defined as the elapsed time between fault injection and detected intervention. Attribution reports the likely originating agent, handoff, confidence score, and supporting signals; it is heuristic rather than a calibrated guarantee.

### 7. LLM-as-a-judge and meta-evaluation

The evaluation layer compares synthesized reports against SciFact's annotated labels: `SUPPORT`, `CONTRADICT`, and `NOINFO`.

- Rubric-guided LLM judge and deterministic verdict extraction.
- Claim-to-passage faithfulness scoring.
- Repeated-run agreement and cross-judge agreement using Cohen's kappa.
- Position-bias and self-preference checks.
- Task accuracy, false recovery, controlled abstention and reliability overhead.

### 8. Provider abstraction

| Provider | Purpose | Configuration |
|---|---|---|
| Deterministic Mock | Repeatable, zero-cloud-cost development and experiments | No API key |
| Google Gemini | Optional live generative AI execution | `GEMINI_API_KEY`, `GEMINI_MODEL` |
| xAI Grok | Optional live chat-completion execution | `GROK_API_KEY`, `GROK_MODEL` |
| OpenAI-compatible | Alternate chat-completion backend through the shared Grok client | Set credentials, actual model, and compatible endpoint via `GROK_BASE_URL` / `MODEL_BASE_URL` |

Live providers depend on valid credentials, supported model names, quotas and network access. Mock mode removes the cloud LLM requirement; retrieval and neural validation may still need model downloads on first use.

## Empirical Evaluation

### Experimental design

The framework supports four execution conditions, enabling ablation analysis rather than evaluating the proposed method in isolation.

| Condition | Sequential detection | Peer detection | Guard intervention |
|---|:---:|:---:|:---:|
| `A_baseline` | — | — | — |
| `B_sequential_only` | ✓ | — | ✓ |
| `C_proposed` | ✓ | ✓ | ✓ |
| `D_peer_only` | — | ✓ | ✓ |

The saved final benchmark covers conditions A, B and C. Condition D is available for additional experiments; it is not part of the 648-run comparison below.

### Recorded final benchmark

The repository's supplied result artifacts record **648 MockLLMClient executions** over 12 held-out evaluation claims and 18 scenario cells per condition (one clean scenario, 14 medium/high Evidence handoff fault cells, and three additional selected handoff-location cells). This yields 216 runs per condition: 204 faulty and 12 clean.

| Metric | A · Baseline | B · Sequential | C · Proposed |
|---|---:|---:|---:|
| Fault detection | 0/204 (0.0%) | 192/204 (94.1%) | **192/204 (94.1%)** |
| 95% Wilson CI for detection | 0.0–1.85% | 90.0–96.6% | 90.0–96.6% |
| False-positive rate on clean runs | 0/12 (0.0%) | 12/12 (100.0%) | 12/12 (100.0%) |
| Verified recovery / detected faults | N/A | 192/192 (100.0%) | 167/192 (87.0%) |
| False recovery rate | N/A | 58.3% | 58.1% |
| Abstention on faulty runs | 0.0% | 0.0% | 25/204 (12.3%) |
| Reported task accuracy (graded runs) | 72/216 (33.3%) | 89/216 (41.2%) | 79/191 (41.4%) |
| Median pipeline latency | 45.9 ms | 366.5 ms | 449.8 ms |
| P95 pipeline latency | 56.7 ms | 497.5 ms | 862.3 ms |
| Mean LLM calls / run | 4.00 | 5.10 | 5.08 |

<sub>Historical local MockLLM benchmark, not a measured Gemini/Grok deployment SLA. The proposed condition excludes abstentions from its graded-accuracy denominator; counting all 216 runs gives 79/216 (36.6%). Recovery verification is distinct from gold-label correctness.</sub>

### Detection by fault operator

| Fault | Condition C |
|---|---:|
| Missing field | 24/36 · 66.7% |
| Contradicted claim | 36/36 · 100% |
| Wrong source | 24/24 · 100% |
| Fabricated citation | 24/24 · 100% |
| Fabricated detail | 24/24 · 100% |
| Truncated context | 24/24 · 100% |
| Semantic drift | 36/36 · 100% |

### What the results establish — and what they do not

- **Detection:** Paired McNemar tests recorded significant improvements for both B and C relative to A (p < 0.001). C versus B has p = 1.0; the saved grid does not establish additional detection benefit from peer consistency.
- **Containment:** Condition C recorded 25 faulty-run abstentions, illustrating the ability to decline outputs following failed verification. Its recovery rate is lower than B's and false recovery remains substantial.
- **Attribution:** The recorded localization metric is 54.9% overall (336/612 faulty-run labels across all three conditions); 66.7% at Evidence → Validator and 0% at the other two sampled locations.
- **Peer signal:** The recorded ROC-AUC of 0.5045 indicates near-chance clean/fault separation in this grid; the disagreement threshold needs further calibration.
- **Judge reliability:** The recorded deterministic judge audit reports κ = 1.0 and a 0% position-flip rate over 40 graded reports, but also 0% gold-label accuracy. Repeatability does not establish validity.
- **Overhead:** The proposed pipeline adds roughly 404 ms median runtime and 1.08 mean LLM calls compared with baseline in these local experiments. Provider token use was unavailable in the mock benchmark.

> **Research takeaway:** The architecture demonstrates measurable detection and a controllable safety intervention loop. The high false-positive rate, limited localization, weak peer-signal separation, and false recovery rate remain open research challenges. No production-grade reliability or generalization claim is made from this benchmark.

**Evidence files:** `results/final_grid.jsonl`, `results/metrics.json`, `results/mcnemar.json`, `results/latency.json`, `results/attribution.json`, `results/peer_analysis.json`, `results/judge_metrics.json`, and `results/threshold_tuning.json`. These are generated artifacts included in the supplied project archive; `results/` is gitignored by default, so regenerate them if absent in a fresh checkout.

---

## Technology Stack

| Layer | Technology | Role |
|---|---|---|
| Core engine | Python, Pydantic | Agent orchestration and structured message contracts |
| Services | FastAPI, Uvicorn | Execution APIs, WebSocket telemetry, OpenAPI |
| AI integration | Gemini, Grok, MockLLMClient | Pluggable agent generation |
| Retrieval | Sentence Transformers, NumPy | Dense embeddings and cosine-based retrieval |
| Semantic verification | Transformers, PyTorch, scikit-learn | NLI, similarity, and evaluation utilities |
| Frontend | React 19, TypeScript 6, Vite 8 | Interactive experiment workspace and state management |
| Styling | Tailwind CSS 3.4, Lucide | Responsive interface and pipeline visualization |
| Persistence | JSON, JSONL, NPZ | Corpus, traces, metrics, and vector cache |
| Quality assurance | Pytest, Node test runner | Backend verification and frontend state tests |

## Quick Start

### Prerequisites

- Python 3.10+ (Python 3.11 recommended).
- Node.js **22.12+** recommended, with Node 22 or newer for the included native TypeScript tests. Vite's package also supports Node 20.19+ for development/build.
- npm and sufficient memory for the embedding models; GPU acceleration is optional.
- Internet access for initial dependency/model installation and optional cloud providers.

Open a terminal in the extracted project directory (the directory that contains `requirements.txt` and `pipeline.py`).

### 1. Create a Python environment

```bash
python -m venv .venv

# Linux / macOS
source .venv/bin/activate

# Windows PowerShell (use this instead of source)
# .\.venv\Scripts\Activate.ps1

python -m pip install -r requirements.txt
```

### 2. Configure a provider (optional)

To start with the deterministic mock, no cloud credential is necessary.

For live provider configuration, install the optional dotenv loader (the code imports it if installed) and copy the example environment file:

```bash
python -m pip install python-dotenv

# Linux / macOS
cp .env.example .env

# Windows PowerShell
# Copy-Item .env.example .env
```

Edit `.env` locally and set the appropriate provider credential and currently supported model. Use the provider selection in the Observatory's experiment form.

> [!IMPORTANT]
> Never commit `.env`, real API keys, private prompts, or unreviewed runtime logs. The supplied archive contains a local `.env`; remove it before publishing the project and rotate any real credential that has been shared. Use `.env.example` as the public template.

### 3. Start the backend

```bash
python -m uvicorn api.main:app --host 127.0.0.1 --port 8000 --reload
```

| Resource | Local address |
|---|---|
| API | http://127.0.0.1:8000 |
| Swagger UI | http://127.0.0.1:8000/api/docs |
| ReDoc | http://127.0.0.1:8000/api/redoc |
| Health check | http://127.0.0.1:8000/api/health |
| Pipeline WebSocket | ws://127.0.0.1:8000/api/ws/run |

FastAPI pre-warms the dataset and vector cache during startup. Query encoding still requires the Sentence Transformer model, even when the corpus index is already present.

### 4. Start the frontend

In a second terminal:

```bash
cd frontend
npm ci
npm run dev
```

Open **http://localhost:5173**. Vite proxies API and WebSocket traffic to port 8000.

<details>
<summary><b>Alternative: serve a production-style frontend build from FastAPI</b></summary>

```bash
cd frontend
npm ci
npm run build
cd ..
python -m uvicorn api.main:app --host 127.0.0.1 --port 8000
```

Open http://127.0.0.1:8000. FastAPI serves `frontend/dist` when present. This is a local bundled deployment path, not a hardened production deployment.

</details>

### 5. Run a reliability experiment

For a quick demonstration, use a sample scientific claim (the bundled dataset includes *British female students are bullied more than British male students.*). Select **Mock**, then run:

| Experiment | Condition | Fault | What to inspect |
|---|---|---|---|
| Unchecked baseline | A | `drop_field` | How an injected omission can reach the unchecked pipeline |
| Sequential detection | B | `drop_field`, high | Structural and citation checks |
| Full framework | C | `fabricated_citation`, high | Guard rationale, source validation, regeneration and re-validation |
| Peer ablation | D | `contradict_claim`, high | Peer disagreement and its effect on intervention |

Choose the same question, seed and fault configuration when comparing conditions. The actual outcome depends on the generated messages, threshold settings and provider; do not assume that every corrupted run recovers successfully or that every clean run is accepted.

## API Reference

The backend exposes run execution, standalone verification, evaluation, dataset exploration, and live cloud configuration.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Backend, dataset, pipeline and provider health |
| GET | `/api/project`, `/api/models` | Project metadata and available providers |
| POST / GET | `/api/runs` | Execute an experiment / list historical runs |
| GET | `/api/runs/{run_id}` | Retrieve an individual run |
| GET | `/api/runs/{run_id}/trace` | Reconstruct the message and attribution trace |
| GET | `/api/runs/{run_id}/events` | Retrieve runtime events |
| WS | `/api/ws/run` | Execute a run with live progress events |
| GET / POST | `/api/faults` / `/api/faults/inject` | Discover or test fault operators |
| POST | `/api/validate`, `/api/peer-check` | Standalone handoff and peer validation |
| POST | `/api/judge`, `/api/judge/reliability` | Judge evaluation and reliability audit |
| GET | `/api/dataset/questions`, `/api/dataset/stats` | Inspect SciFact claims and corpus metadata |
| GET | `/api/dataset/questions/{qid}`, `/api/dataset/passages/{pid}` | Inspect individual claims or passages |
| GET / POST | `/api/metrics` / `/api/evaluate` | Aggregate metrics or launch an evaluation grid |
| GET | `/api/evaluation/final-results` | Load saved final evaluation results |
| GET | `/api/architecture`, `/api/source-tree`, `/api/source-file` | Architecture and source inspection |
| POST | `/api/tests/run`, `/api/runs/test` | Local test and smoke execution |
| GET / POST | `/api/gemini/config` | Inspect or configure Gemini |
| POST | `/api/gemini/test` | Test the configured live Gemini connection |

<details>
<summary><b>Swagger UI preview</b></summary>

<img src="presentation%20docs/images/figure3_fastapi_docs.png" alt="Existing Swagger API documentation screenshot" width="100%"/>

</details>

### Example: execute a high-severity citation fault

```bash
curl -X POST http://127.0.0.1:8000/api/runs \
  -H "Content-Type: application/json" \
  -d '{
    "question": "British female students are bullied more than British male students.",
    "condition": "C_proposed",
    "fault_type": "fabricated_citation",
    "fault_location": "evidence->validator",
    "severity": "high",
    "provider": "mock",
    "top_k": 5,
    "seed": 42,
    "use_nli": false
  }'
```

On Windows PowerShell, use `curl.exe` with PowerShell-compatible quoting or paste the JSON into Swagger UI's **POST /api/runs → Try it out**.

Omit `fault_type` or set it to `null` to run without injection. The same JSON request structure can be sent to the WebSocket endpoint to consume progress events.

### Configuration reference

| Runtime request parameter | Default | Purpose |
|---|---|---|
| `condition` | `C_proposed` | Select active detectors |
| `provider` | `mock` | Select LLM provider |
| `top_k` | 5 | Retrieved passages |
| `seed` | 42 | Repeatable experiments |
| `severity` | `medium` | Corruption intensity |
| `semantic_threshold` | 0.25 | Topic/intent similarity cutoff |
| `grounding_threshold` | 0.18 | Citation grounding similarity cutoff |
| `disagreement_threshold` | 0.70 | Peer intervention threshold |
| `use_nli` | false | Optional cross-encoder verification |

The historical final benchmark used tuned thresholds of 0.25 (semantic), 0.18 (grounding), and 0.55 (disagreement); those differ from the default interactive settings.

---

## Repository Structure

```text
mas-reliability-capstone/
├── agents/                   # Planner, Evidence and Critical agents
├── api/
│   ├── main.py               # FastAPI application + WebSocket + static UI
│   ├── service.py            # Run orchestration, metrics and trace assembly
│   └── routes/               # REST endpoints grouped by capability
├── evaluation/               # Experiment grid, judge, reliability and logging
├── fault_injection/          # Fault operators, severity and seeded injection
├── frontend/
│   ├── src/
│   │   ├── api/              # REST and WebSocket client
│   │   ├── components/       # Experiment inspector and observatory panels
│   │   ├── state/            # Canonical state and frontend tests
│   │   └── App.tsx           # Main experiment workspace
│   └── package.json
├── guard/                    # Deterministic decision and bounded recovery
├── llm/                      # Provider interface, factory and client adapters
├── monitoring/               # Trace reconstruction and failure attribution
├── peer_consistency/         # Cross-agent disagreement scoring
├── retrieval/                # Dense in-memory retrieval
├── schemas/                  # Pydantic agent and result models
├── validation/               # Eight-axis validator, embeddings and NLI
├── tests/                    # Backend tests
├── docs/                     # Architecture and capstone reports
├── presentation docs/        # Presentation and existing visual assets
├── logs/                     # Generated telemetry (gitignored)
├── results/                  # Generated experimental evidence (gitignored)
├── dataset.py                # Dataset loading
├── mas_scifact_dataset.json  # Curated SciFact data
├── mas_scifact_index.npz     # Precomputed corpus embeddings
├── pipeline.py               # Shared runtime and CLI smoke entry point
├── run_final_evaluation_suite.py
├── verify_e2e_scenarios.py
├── requirements.txt
├── .env.example
└── README.md
```

## Testing and Reproducibility

### Run the local verification suites

From the project root, with the Python dependencies installed:

```bash
# Standalone pipeline smoke test (Mock, no retrieval index required)
python pipeline.py

# Backend unit and integration tests
python -m pytest tests/ -q

# Seven documented end-to-end fault and clean-run scenarios
python verify_e2e_scenarios.py

# Extended backend scenario matrix (includes live Gemini scenarios; requires credentials and network access)
python run_section19_e2e_matrix.py
```

Frontend:

```bash
cd frontend
npm ci
npm test
npm run build
```

The standalone Mock CLI smoke test completed successfully and all 12 frontend state tests passed during documentation verification of the supplied snapshot. Full Python integration tests and the live-provider matrix require the additional dependencies/models and were not rerun in that verification.

The frontend tests cover clean execution, recovery, abstention, stale WebSocket events, REST reconciliation, dynamic questions, missing scores and disagreement threshold behavior. The backend tests cover fault injection, sequential and peer verification, recovery, logging, attribution, API routes, judging and evaluation.

### Run a small controlled evaluation

```bash
python -m evaluation.harness --split eval --n 3 --seeds 1 --faults drop_field contradict_claim --severities high --conditions A_baseline B_sequential_only C_proposed --retrieval --out results/demo_grid.jsonl
```

For the full staged evaluation (pilot, threshold tuning, final benchmark, and report generation):

```bash
python run_final_evaluation_suite.py
```

The harness appends JSONL rows and skips completed experiment keys. The final suite can reuse existing result files; to produce a genuinely fresh evaluation, first archive the previous outputs outside `results/` and then run the suite against an empty results directory.

### Reproducibility checklist

- Preserve the dataset, split, seed, selected faults, severity, provider/model and thresholds.
- Keep tuning and evaluation claims separate.
- Compare conditions on matched fault scenarios.
- Report confidence intervals, false positives, abstentions, verified recovery and final correctness together.
- Distinguish historical mock measurements from live-provider measurements.
- Preserve raw per-run outputs for independent inspection.

## Intended Use and Limitations

The Observatory is intended for **research, engineering experiments and local demonstrations** of reliability mechanisms for agentic AI. The supplied prototype should not be treated as a certified verifier or deployed as an unauthenticated public service.

- The saved benchmark reveals significant false-positive and false-recovery rates; improved calibration and stronger gold-label evaluation are needed.
- Recovery currently regenerates Evidence output, so remediation and attribution for Planner and Critical handoff errors need further work.
- The curated SciFact sample does not demonstrate generalization to arbitrary domains, multi-hop workflows or real users.
- The API is configured for local development, with broad CORS plus source inspection, test execution, and provider configuration endpoints. Add authentication, authorization, restricted CORS, path validation, rate limits and secret-management controls before exposing it to a network.
- For actual production workloads, validate model behavior, concurrency, latency, data retention, and provider costs independently.

## Research Documentation

| Document | Description |
|---|---|
| [Final System Architecture](docs/FINAL_SYSTEM_ARCHITECTURE.md) | Component design, handoff contracts and orchestration |
| [Final Integration Report](docs/FINAL_INTEGRATION_REPORT.md) | System integration and engineering deliverables |
| [Monitoring and Failure Attribution](docs/MEMBER2_MONITORING_AND_ATTRIBUTION.md) | Runtime trace and root-cause diagnostics |
| [Semantic Validation](docs/MEMBER4_SEMANTIC_VALIDATION.md) | Sequential and peer consistency mechanisms |
| [Judge Rubric](evaluation/judge_rubric.md) | Scientific claim verification criteria |
| [Phase 3 Evaluation Report](PHASE3_EVALUATION_REPORT.md) | Earlier research evaluation |
| [Complete Capstone Presentation](presentation%20docs/CAPSTONE_PRESENTATION_COMPLETE.md) | Research context, figures and presentation material |

## Team and Contributions

A four-member capstone research project at **VIT-AP University**, integrating the following workstreams.

| Workstream | Contribution |
|---|---|
| Fault Injection and Evaluation | Fault taxonomy, experiment harness and statistical testing |
| Monitoring and Attribution | Runtime telemetry, trace reconstruction, failure localization |
| LLM-as-a-Judge | Rubric-based evaluation, faithfulness and judge reliability |
| Semantic Validation and Peer Consistency | Sequential checks, citation support and independent peer signals |
| Shared Integration | Multi-agent runtime, guarded recovery, provider abstraction, API and observatory UI |

## Acknowledgements

- [SciFact](https://github.com/allenai/scifact) — scientific claim verification dataset.
- [MAS-Resilience](https://github.com/CUHK-ARISE/MAS-Resilience) — prior research and fault-injection design inspiration, as referenced in the project's injector module.
- Sentence Transformers, Hugging Face Transformers, PyTorch, FastAPI, React and the open-source tooling that supports this project.

No project license file is present in the supplied archive. Review project ownership and third-party dataset/model terms before redistribution, and add an appropriate license if the team intends to release the project publicly.

---

<div align="center">

**MAS Reliability Observatory**

*Making multi-agent AI failures visible, measurable, and recoverable.*

If you find this research useful, consider starring the repository.

</div>
