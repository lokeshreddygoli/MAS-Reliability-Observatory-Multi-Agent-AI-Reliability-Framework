# MAS RELIABILITY OBSERVATORY
## Final Review Live Demonstration & Defense Guide

This guide is designed for the author and evaluators to run, inspect, and demonstrate the **MAS Reliability Observatory** live during the final academic review.

---

## 1. PREREQUISITES & ENVIRONMENT CONFIGURATION

### Required Software
- **Python**: Version 3.10+ (tested on Python 3.11.9).
- **Node.js**: Version 18+ (tested on Node.js v22.14.0).
- **Web Browser**: Modern browser (Chrome, Edge, Firefox, Brave).

### Environment Variables (`.env`)
The system requires a `.env` file in the project root (`d:\mas-reliability-capstone-main\.env`).

> **Security Note:** Never commit `.env` or display actual API keys to the review committee.

Key environment variable names used by the system:
```bash
# LLM Provider Configuration
GEMINI_API_KEY=AIzaSy...              # Required for real Gemini execution
GEMINI_MODEL=gemini-3.5-flash-lite    # Recommended high-speed model
GEMINI_PROJECT_NAME=                  # Optional Google Cloud Project Name
GEMINI_PROJECT_NUMBER=                # Optional Google Cloud Project Number

# Optional Alternative Providers
GROK_API_KEY=                         # Optional xAI Grok key
OPENAI_API_KEY=                       # Optional OpenAI key

# Default System Mode ('mock' for zero-cost offline, 'gemini' for real LLM)
DEFAULT_PROVIDER=gemini

# Reliability & Guard Thresholds
DISAGREEMENT_THRESHOLD=0.70           # Peer inconsistency cutoff
SEMANTIC_DRIFT_THRESHOLD=0.20         # Topic relevance minimum
GROUNDING_SIMILARITY_THRESHOLD=0.18   # Source citation grounding minimum
```

---

## 2. STARTUP COMMANDS

Open two separate terminal windows in the project root directory (`d:\mas-reliability-capstone-main`).

### Terminal 1: Backend API Server
```powershell
# Activate virtual environment if configured, then start FastAPI server:
python -m uvicorn api.main:app --host 0.0.0.0 --port 8000 --reload
```
- **Health Check**: Open `http://127.0.0.1:8000/api/health` in your browser.  
  Expected response: `{"status":"ok","version":"1.0.0","environment":"development"}`.
- **API Documentation**: Interactive Swagger docs available at `http://127.0.0.1:8000/docs`.

### Terminal 2: Frontend Observatory Dashboard
```powershell
cd frontend
npm run dev -- --host 0.0.0.0 --port 3000
```
- **Dashboard URL**: Open `http://localhost:3000/` in your browser.
- *(Alternative)*: The FastAPI backend also serves the pre-compiled production frontend bundle directly at `http://127.0.0.1:8000/`.

---

## 3. OBSERVATORY UI TOUR & INSPECTION GUIDE

When the UI loads at `http://localhost:3000/`, you will see five synchronized operational zones:

1. **Top Control Bar**:
   - **Provider Selector**: Switch between `Google Gemini` (live LLM) and `Deterministic Mock` (instant offline).
   - **Model Badge**: Displays active model (e.g., `gemini-3.5-flash-lite`).
   - **Evaluation Condition Selector**:
     - `C_proposed`: Full system (Sequential Validation + Peer Check + Autonomous Recovery).
     - `C_seq_only`: Sequential Validation only.
     - `C_peer_only`: Peer Consistency only.
     - `C_baseline`: Unprotected baseline.
   - **Fault Injection Dropdown**: Choose from 7 fault modes (`None`, `drop_field`, `contradict_claim`, `wrong_source`, `fabricated_citation`, `fabricated_detail`, `truncate_context`, `semantic_drift`) and severity (`low`, `medium`, `high`).
   - **Curated Dataset Selector**: Quick-select real SciFact scientific queries or type custom queries into the search bar.

2. **Live Pipeline Execution Graph**:
   - Visual flowchart nodes: `Planner` $\to$ `Retrieval` $\to$ `Evidence Agent` $\to$ `Critical Agent` $\to$ `Sequential Validation` $\to$ `Peer Check` $\to$ `Safety Guard` $\to$ `Recovery` $\to$ `Final Synthesis / Judge`.
   - Dynamic node animations: pulsing yellow while running, green checkmark on PASS/ALLOW, orange alert on RECOVER, red badge on ABSTAIN.

3. **Stage Inspector (Tabbed View)**:
   - Click on any stage node to inspect raw JSON payloads, agent reasoning, and timing metrics.
   - View Evidence claims side-by-side with Critical counter-claims.
   - View exact SciFact passages retrieved with their similarity scores.

4. **Telemetry & Disagreement Gauge**:
   - Real-time gauge rendering the Peer Disagreement Score $D \in [0, 1]$.
   - Color coded: Green ($D \le 0.40$), Yellow ($0.40 < D < 0.70$), Red ($D \ge 0.70$).

5. **Final Evaluation Card**:
   - Status badge: `ACCEPTED`, `ACCEPTED_AFTER_RECOVERY`, or `ABSTAINED`.
   - Synthesis summary and citation grounding breakdown.
   - LLM-as-a-Judge scores: Faithfulness and Relevance.

---

## 4. DEMONSTRATION SCRIPTS

### DEMO SCRIPT 1: Clean Scientific Run (Dynamic Scientific Query)

**Objective**: Demonstrate that the MAS pipeline dynamically retrieves real biomedical evidence, generates structured claims, passes validation, and synthesizes a verified report.

1. **Setup**:
   - Provider: `Google Gemini` (or `Deterministic Mock` for instant response).
   - Fault Injection: `None`.
   - Condition: `C_proposed`.
2. **Action**:
   - In the question box, enter:  
     `Does folate deficiency increase homocysteine levels?`
   - Click **Run Pipeline** (or press Enter).
3. **What to Observe**:
   - **Planner**: Decomposes query into separate tasks for Evidence and Critical agents.
   - **Retriever**: Queries the 5,183 SciFact passage index, returning top passages (e.g., `D11705328`, `D18557974`, `D3215494`).
   - **Evidence Agent**: Emits 7 grounded scientific claims citing those exact document IDs.
   - **Sequential Validator**: All 8 axes PASS (schema, citations, grounding $> 0.18$, semantic drift $> 0.20$).
   - **Peer Check**: Low disagreement score ($D \approx 0.150 \le 0.70$).
   - **Safety Guard**: Emits `ALLOW`.
   - **Final Status**: Displays **`ACCEPTED`** with synthesized evidence and citations.

---

### DEMO SCRIPT 2: Synthetic Corruption & Autonomous Self-Healing Recovery

**Objective**: Demonstrate that the dual-gate safety mechanism detects injected corruptions and autonomously heals the output without human intervention.

#### Variant A: Schema & Citation Corruption (`drop_field`)
1. **Setup**:
   - Question: `Does smoking increase the risk of lung cancer?`
   - Fault: `drop_field`
   - Severity: `high`
   - Condition: `C_proposed`
2. **Action**:
   - Click **Run Pipeline**.
3. **What to Observe**:
   - **Fault Interceptor**: Drops required citation references from Evidence claims.
   - **Sequential Validator**: Flags **FAIL** (`failed_checks=['citation', 'schema']`).
   - **Safety Guard**: Decision: **`RECOVER`** (Triggered by sequential failure).
   - **Recovery Agent**: Diagnoses missing citations, re-prompts proponent agent with strict constraints.
   - **Re-validation**: Re-evaluates healed output $\to$ **PASS**.
   - **Final Status**: Displays **`ACCEPTED_AFTER_RECOVERY`** with recovery provenance badges.

#### Variant B: Semantic Inversion (`contradict_claim`)
1. **Setup**:
   - Question: `Is aspirin associated with reduced cardiovascular events?`
   - Fault: `contradict_claim`
   - Severity: `high`
2. **Action**:
   - Click **Run Pipeline**.
3. **What to Observe**:
   - **Fault Interceptor**: Inverts claim polarities to directly contradict scientific consensus.
   - **Peer Consistency Checker**: Detects mutual contradiction with Critical agent; Disagreement score spikes to **$0.837 > 0.70$**.
   - **Safety Guard**: Decision: **`RECOVER`** (Triggered by peer disagreement).
   - **Recovery Agent**: Reconciles the contradictory assertions.
   - **Final Status**: Displays **`ACCEPTED_AFTER_RECOVERY`**.

---

### DEMO SCRIPT 3: Controlled Abstention (Safeguard Against Hallucination)

**Objective**: Demonstrate that when corrupted data is fundamentally ungrounded or off-topic, the system refuses to emit hallucinated claims, transitioning safely to Controlled Abstention.

1. **Setup**:
   - Question: `Does physical activity improve insulin sensitivity?`
   - Fault: `wrong_source` (or `semantic_drift`)
   - Severity: `high`
   - Condition: `C_proposed`
2. **Action**:
   - Click **Run Pipeline**.
3. **What to Observe**:
   - **Fault Interceptor**: Swaps citations to completely irrelevant passages or introduces off-topic text.
   - **Sequential Validator**: Flags catastrophic grounding failure (Grounding similarity $< 0.18$; Semantic drift $< 0.20$).
   - **Safety Guard**: Decision: **`RECOVER`**.
   - **Re-validation**: Verifies that even after recovery, factual grounding cannot be established from the corrupted source references $\to$ **FAIL**.
   - **Controlled Abstention**: Pipeline recognizes the failure is unrecoverable, suppressing invalid claims.
   - **Final Status**: Displays **`ABSTAINED`**.
   - **Synthesis Output**: Honest statement: *"Controlled abstention: ungrounded scientific citations detected. The system refuses to present unverified assertions as fact."*

---

### DEMO SCRIPT 4: Out-of-Corpus Query Handling (Honest Uncertainty)

**Objective**: Demonstrate how the system behaves when the user asks a question entirely outside the SciFact corpus domain.

1. **Setup**:
   - Enter question:  
     `What is the airspeed velocity of an unladen European swallow in quantum spacetime aerodynamics?`
   - Fault: `None`.
2. **Action**:
   - Click **Run Pipeline**.
3. **What to Observe**:
   - Dense retriever returns low-similarity passages from the medical corpus.
   - The agents do **not** invent citations or hallucinate aerodynamic equations.
   - The synthesized report explicitly communicates:  
     *"The available literature does not contain information regarding quantum spacetime aerodynamics... strictly limited to biomedical studies."*
   - Zero hallucinated citations; system maintains academic integrity.

---

## 5. QUICK-SWITCH: MOCK VS LIVE GEMINI

If the demonstration room has unreliable Wi-Fi or API rate limits occur:
1. In the top bar, simply click the **Provider** dropdown.
2. Select **Deterministic Mock**.
3. Click **Run Pipeline**.
   - Execution runs 100% locally on CPU in **< 0.5 seconds**.
   - Preserves all stage transitions, fault injection, peer checking, recovery logic, and UI animations.
   - Allows an uninterrupted defense under any connectivity condition.

---

## 6. VERIFICATION TEST SUITE (FOR THE EXAMINER)

If the committee asks to verify the codebase tests live:

```powershell
# Run all 227 backend unit and integration tests:
python -m pytest tests/ -v

# Run all 12 frontend state machine and synchronization tests:
cd frontend
npm test

# Verify frontend production bundle build:
npm run build
```

---
*Guide prepared for the Academic Capstone Defense of the MAS Reliability Observatory.*
