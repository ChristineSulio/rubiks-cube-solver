# Rubik's Cube Solver

A Rubik's Cube solver that combines an **LLM** with a **Prolog knowledge base**.
The cube is solved stage by stage using the beginner layer-by-layer method. For each stage, the LLM proposes a
sequence of moves, and Prolog applies them, checks whether the stage goal is met, and explains what's wrong if it isn't.

CPSC 583 individual project: Christine Sulio.

> **Status:** environment setup complete. Solver code is in progress.

## Requirements

| Tool | Version tested | Purpose |
|---|---|---|
| Windows 11 | — | Development OS (setup steps below are for Windows/PowerShell) |
| Python | 3.13 | Front end, LLM calls, Prolog bridge |
| SWI-Prolog (64-bit) | 11.0.1 | Knowledge base and reasoner |
| PySwip | latest | Lets Python run Prolog queries |
| OpenAI Python SDK (`openai`) | latest | Sends prompts to the LLM. Used with Google Gemini's OpenAI-compatible endpoint |
| python-dotenv | latest | Loads the API key from `.env` |
| Google Gemini API (free tier) | — | The LLM that proposes moves |

## Setup

### 1. Install SWI-Prolog
```powershell
winget install SWI-Prolog.SWI-Prolog
```
Or download the 64-bit installer from swi-prolog.org and tick **"Add swipl to the system PATH"**.

### 2. Add SWI-Prolog to your PATH
The `winget` install does **not** add Prolog to your PATH. Run this once:
```powershell
[Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path","User") + ";C:\Program Files\swipl\bin", "User")
```
Then **fully quit and reopen VS Code** (or your terminal). Opening a new terminal tab inside VS Code isn't enough,
because it keeps the PATH VS Code started with.

Check it worked:
```powershell
swipl --version
```
Expected output: `SWI-Prolog version 11.0.1 for x64-win64`

### 3. Install the Python packages
```powershell
pip install pyswip openai python-dotenv
```
The `openai` package works with Gemini: Gemini accepts the same request format as OpenAI, so the code only needs
Gemini's URL and key. This also makes it easy to switch providers later (e.g. to a local Ollama model) by changing `.env`.

### 4. Check that Python can talk to Prolog
```powershell
python -c "from pyswip import Prolog; p = Prolog(); print(list(p.query('X is 2 + 3')))"
```
Expected output: `[{'X': 5}]`

### 5. Get a free Gemini API key
1. Sign in to Google AI Studio (aistudio.google.com) with a Google account.
2. Create an API key (free tier; no credit card needed).
3. Create a file named `.env` in the repo root containing:
   ```
   GEMINI_API_KEY=your-key-here
   GEMINI_BASE_URL=https://generativelanguage.googleapis.com/v1beta/openai/
   ```
`.env` is listed in `.gitignore`, so the key is never committed.

> **Free-tier notes:** requests per minute and per day are limited, so long test runs should pause between calls.
> Google may use free-tier prompts to improve its models, so don't send anything private (cube states are fine).

## Troubleshooting

| Problem | Fix |
|---|---|
| `swipl : The term 'swipl' is not recognized...` | Prolog isn't on your PATH. Do step 2, then fully restart VS Code. |
| `swipl` still not found after step 2 | Confirm Prolog is at `C:\Program Files\swipl\bin\swipl.exe`. If it's elsewhere, use that folder in the step 2 command. |
| PySwip can't find SWI-Prolog | Make sure you installed the **64-bit** SWI-Prolog and that `swipl --version` works in the same terminal. |
| Gemini returns a 429 / rate-limit error | You hit the free-tier limit. Wait a minute (or until the daily limit resets) and add a pause between calls. |
