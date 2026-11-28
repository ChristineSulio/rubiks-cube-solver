Last updated: November 28, 2026

# Rubik's Cube Solver: Day-by-Day Plan (Nov 26 to Dec 8, 2026)

## Where you are now (Sat Nov 28)
- ✅ **Done:** SWI-Prolog 11.0.1 + PySwip installed and tested; `README.md` setup section written; LLM provider chosen (**Gemini free tier**).
- ⏭️ **Next:** cube notation + piece basics (~45 min) → `cube.pl` (the moves).
- ⚠️ **Behind by ~1.5 days** (cube basics and the beginner method weren't done Thu/Fri). The catch-up schedule below
  shifts that work later and uses up the Dec 5 buffer day, so Flask is the first thing to drop.

## Context
CPSC 583 individual project (see `ref/proposal.md`, `ref/project-requirements.pdf`, `docs/llm-design-notes.md`).
The system uses **Prolog** to represent the cube state, the legal moves and a goal for each
beginner-method stage. An **LLM** proposes moves for one stage at a time. Prolog checks those
moves and sends feedback until the stage is solved.

- **Presentation + demo:** Tue Dec 8 (about 10 min). **Final submission:** Dec 18 (slides + commented code).
- **Your target:** feature-complete by **Fri Dec 4**. Sat Dec 5 is now catch-up time. Dec 6–7 are for slides, rehearsal and demo prep.
- **Grading rubric:** proposal **2**, domain knowledge depth **8**, correctness **4**, presentation **3**, style **3**.
  Most of the points come from how much cube knowledge lives in Prolog: stage goals, explanations of what is wrong, and the algorithm library.
- **Project question** (from the design notes): *can a formal knowledge base (Prolog) make an unreliable LLM trustworthy?*
  The hint-level experiment measures exactly that.
- Assumed time: about 3–4 hrs on weekdays and 5–6 hrs on weekends.

## Target architecture (what you're building)
```
rubiks-cube-solver/
  prolog/
    cube.pl        % state representation + 18 moves (U,U',U2,...)
    stages.pl      % 7 stage goal predicates, current_stage/2, diagnostics
    algorithms.pl  % beginner-method algorithm library + case recognition (knowledge depth)
    verify.pl      % apply_moves/3, verify_stage/4 -> ok | fail(Reasons)
  src/
    prolog_bridge.py  % PySwip wrapper
    cube_display.py   % colored text net of the cube
    scramble.py       % random legal scrambles
    llm_client.py     % Gemini call (via the openai package; URL/key/model read from .env) + move validation
    solver.py         % stage loop: ask LLM -> verify -> feedback -> retry; --hint-level 0-3
    main.py           % CLI entry point
  tests/              % move + stage-goal tests (moves cross-checked against a Python cube library)
  demo/               % curated known-good scrambles + their logs (logs/ itself is gitignored)
  app.py (stretch)    % Flask UI (first thing to drop)
  README.md
```

**Key design choices:**
- **State:** 54 stickers as a Prolog term with 6 faces of 9 stickers (U R F D L B order).
  Each base move is described as a list of **sticker cycles**, e.g. `cycles(u, [[u1,u3,u9,u7],[u2,u6,u8,u4],[f1,l1,b1,r1],...])`,
  and one generic rule applies the cycles to a state. This is easier to check by eye than 54-variable facts and reads well on a slide.
  Prime moves are the base move applied 3×, and double moves are the base move applied 2×.
- **Stages (beginner layer-by-layer):** (1) white cross, (2) white corners, (3) middle-layer edges,
  (4) yellow cross, (5) yellow edges permuted, (6) yellow corners positioned, (7) yellow corners oriented.
  Each goal is **cumulative**: stage N also requires stages 1..N-1 to still be solved.
  - **Stage 7 exception:** the beginner algorithm (`R' D' R D` repeated per corner) *temporarily breaks* the first two layers
    and only restores them once all corners are oriented. So for stage 7, earlier stages are checked only when the stage
    is finished (or the LLM must send the full stage-7 sequence in one reply). Otherwise correct moves get rejected.
    Mention this in the slides as an example of domain knowledge.
- **Piece-by-piece subgoals for stages 1–3:** the white cross has no fixed algorithm (it's intuitive), so it's the hardest
  stage for an LLM. Prolog sets the subgoal one piece at a time ("place the white-red edge") and checks it.
  The LLM works out the moves itself; Prolog's feedback says where the piece ended up and what broke.
- **Hints: don't hand the LLM the answer** (see `docs/llm-design-notes.md`).
  - **Normal mode (Level 2):** the prompt includes the stage's **whole algorithm library**, without saying which case applies.
    The LLM must work out the case, the cube's orientation, the setup turns and which algorithm to use.
  - **Fallback only (Level 3):** Prolog's recognized case + its exact algorithm. Used only when the LLM fails ~5 times,
    and every stage logs `solved_by: "llm"` or `solved_by: "fallback"`.
- **Explained feedback:** when a check fails, Prolog returns reasons like
  `edge(white,red) misoriented at UF` or `stage 1 broken by your moves`. It says *what's wrong*, not *how to fix it*.
  These reasons go back to the LLM, and they also serve as the "automatic summary of reasoning" the course asks for.
- **Progress measured by case, not raw counts:** for the yellow cross, oriented edges go 0 → 2 → 2 → 4 (dot → L → line → cross),
  so a raw count would call a correct move "no progress". Rank the cases instead (dot < L/line < cross).
- **LLM reply format:** structured output (JSON), e.g. `{"moves": ["F","R","U"], "explanation": "..."}`.
  Still check every move is one of the 18 legal moves before Prolog applies them. Show `explanation` beside Prolog's verdict in the log.
- **Make the LLM loop robust:** accept partial progress (e.g. one more cross edge solved), cap retries at ~5, log every attempt,
  and pause a few seconds between calls (Gemini free-tier rate limits).

---

## Day-by-day schedule

### Thu Nov 26: Setup ✅
- [x] Install 64-bit SWI-Prolog, add it to PATH, `pip install pyswip openai python-dotenv`, run a PySwip test query (see README).
- [x] Choose LLM provider: **Gemini free tier**, called through the `openai` package (Gemini's OpenAI-compatible endpoint).
- [x] Write the README setup section.

### Fri Nov 27: (missed; work moved to Sat/Sun)

### Sat Nov 28: Cube basics + Prolog cube model (about 5–6 hrs) ⬅️ **today**
- [ ] **Cube basics (~45 min)** in a simulator (e.g., ruwix.com simulator, alg.cubing.net) or a physical cube:
  - **Notation:** U D L R F B; `'` means counterclockwise and `2` means a half turn.
  - **Pieces:** 6 fixed centers, 12 edges (2 colors each), 8 corners (3 colors each). Centers never move, so they define each face's color.
  - Try `R U R' U'` six times and watch the cube return to solved.
- [ ] Sketch the sticker indexing on paper: number each face's stickers 1–9 and decide which stickers are adjacent across faces.
- [ ] `cube.pl`:
  - `solved/1`
  - 6 base quarter-turn moves (U, D, L, R, F, B) as sticker-cycle lists + one generic `apply_cycles` rule
  - derived prime and double moves
  - `apply_moves/3` over a list
- [ ] Check every move with a physical cube or a simulator: do the move, then compare the sticker colors.
- [ ] Cross-check in `tests/`: apply the same move sequences with an existing Python cube library (e.g. `pycuber` or `magiccube`)
  and assert the sticker states match Prolog's. Add the library to the "libraries used" slide.
- [ ] Sanity tests, all of which must return the solved state:
  - each move 4×
  - any move followed by its inverse
  - `(R U R' U')` ×6
  - a scramble followed by its reversed inverse

### Sun Nov 29: Learn the beginner method + stage goals (about 5–6 hrs)
- [ ] **Learn the beginner method (~2 hrs):** follow a layer-by-layer guide (ruwix "beginner method" or the official rubiks.com guide)
  for all 7 stages. Solve the cube at least once or twice with the guide open.
- [ ] Write `docs/stages.md` in your own words. For each stage, record:
  - what "solved" looks like, in terms of specific stickers
  - which earlier stages must stay intact
  - its algorithms, e.g. `R U R' U'`, `F R U R' U' F'`, `R U R' U R U2 R'` (Sune), the middle-layer insert algs

  This file becomes the spec for `stages.pl`/`algorithms.pl` and later becomes slide content.
- [ ] `stages.pl`:
  - `stage_goal(Stage, State)` for all 7 stages
  - `current_stage(State, Stage)`, which returns the first stage that isn't solved yet
  - `stage_progress(Stage, State, Progress)`: pieces solved for stages 1–3; ranked case for last-layer stages
    (e.g. yellow cross: dot < L/line < cross)
- [ ] `diagnose(Stage, State, Reasons)` returns a readable list of the pieces that are wrong.
- [ ] Test on constructed states. Start from solved and apply only last-layer algorithms, so stages 1–3 hold and stage 4 fails.

### Mon Nov 30: Case recognition + Python bridge (about 4–5 hrs, heavy day)
- [ ] `algorithms.pl` (biggest rubric item, 8 points). It reuses the "where is this piece / how is it oriented" helpers from `diagnose/3`:
  - piece location + orientation helpers (`edge_at/3`, `corner_at/3`)
  - the algorithm library for each stage (goes into the Level 2 prompt)
  - case recognition for each stage, e.g. "yellow L-shape at back-left" + its exact algorithm (used for the Level 3 fallback and in diagnostics)
- [ ] `prolog_bridge.py`: consult the .pl files and expose `apply_moves`, `current_stage`, `verify_stage` and `diagnose`.
- [ ] `scramble.py` (random 20-move legal scrambles with no repeated face in a row) and `cube_display.py` (ANSI-colored net).
- [ ] `main.py`: scramble, print the cube, print the current stage and diagnosis. No LLM yet.
- If you run out of time: `cube_display.py` can be a plain (uncolored) text net for now.

### Tue Dec 1: LLM integration, stage 1 working (about 3–4 hrs)
- [ ] Get a free Gemini API key from Google AI Studio and put it in `.env` (see README step 5).
- [ ] `llm_client.py`:
  - read the base URL, key and model name from `.env`, so switching provider or model is a `.env` edit, not a code change
  - build a prompt from: the cube state (readable face listing), the current subgoal in plain English
    (for stages 1–3, one piece at a time), the hints for the chosen hint level, and the previous feedback
  - ask for a JSON reply (`moves` + `explanation`); reject any move that isn't one of the 18 legal moves
  - pause a few seconds between calls
- [ ] `verify.pl` + `solver.py` loop:
  1. Get the LLM's moves.
  2. Prolog applies and checks them.
  3. If the stage is solved, advance to the next stage.
  4. If there's progress but the stage isn't solved, keep the new state and continue.
  5. If the moves made things worse or broke earlier stages, reject them, send the diagnosis back and retry (max about 5 retries).
- [ ] Goal for today: reliably finish the white cross (edge by edge) on a few scrambles.

### Wed Dec 2: Stages 2–3 + logging + fallback + hint levels (about 3–4 hrs)
- [ ] Get stages 2–3 (white corners, middle-layer edges) working piece by piece, tuning prompts per stage.
  Fill in any missing case-recognition rules in `algorithms.pl` as you hit them.
- [ ] Add a transcript log for each run (prompt, reply, explanation, verdict, reasons, `solved_by`) written to `logs/`.
- [ ] Fallback: if the LLM fails ~5 times, Prolog applies the exact algorithm for the recognized case (Level 3), labeled as a fallback.
- [ ] `--hint-level 0|1|2|3` option in `solver.py` (needed for the Dec 4 experiment):

  | Level | LLM gets |
  |---|---|
  | 0 | cube state + stage goal only |
  | 1 | + Prolog feedback |
  | 2 | + stage's algorithm library (**main demo mode**) |
  | 3 | + exact case and algorithm (= Prolog solving it; upper limit) |

### Thu Dec 3: Stages 4–7 + replay mode (about 3–4 hrs)
- [ ] Get the last-layer stages 4–7 working. Implement the **stage 7 exception** in `verify.pl`
  (earlier stages are checked only once stage 7 is finished).
- [ ] Add `--replay log.json` mode (re-plays a saved run with no API calls), so the demo is protected early.
- [ ] Goal for today: at least 1 full solve from scramble to solved at Level 2. Copy its log into `demo/`.

### Fri Dec 4: Hint-level experiment + feature freeze (about 3–4 hrs) ✅ *target "done" date*
- [ ] **Hint-level experiment:** run the **same ~5 scrambles** at each of Levels 0–3 (about 20 runs). Start early in the day
  so the Gemini daily limit doesn't cut it short. Record per level: stages solved, LLM calls, retries, fallbacks.
  Make a chart of success rate by level; this is likely the strongest slide.
- [ ] Fix bugs: stage-goal edge cases, parser problems, infinite retry loops.
- [ ] Save 2–3 known-good scrambles plus their logs in `demo/`.
- [ ] `README.md`: add how to run (`main.py`, `--hint-level`, `--replay`) and an architecture summary (setup is already written).

### Sat Dec 5: Catch-up + code quality
- [ ] Finish whatever slipped this week (this day is absorbing the 1.5 days you're behind).
- [ ] Add comments to every Prolog predicate and every Python function (this is part of the final submission).
  Remove dead code and keep names consistent.
- [ ] Run the tests one more time and commit a tagged version (`v1.0`).
- [ ] Start the slide outline.
- [ ] Only if everything above is done: a minimal Flask page (scramble button, cube net, live stage log) using the same `solver.py`.

### Sun Dec 6: Slides + backup demo (about 4 hrs)
Suggested ~10-min deck (about 13 slides):
1. Title
2. Problem: 43 quintillion states; how humans solve in stages
3. Project question: can a formal knowledge base make an unreliable LLM trustworthy? (the cube is a testbed where correctness is checkable)
4. Cube basics: notation and pieces, briefly
5. Architecture diagram (Python ↔ Prolog ↔ LLM)
6. Knowledge representation: state and moves in Prolog (show one move rule)
7. Stage goals + diagnostics (show 1–2 rules and an example explanation; mention the stage 7 exception)
8. Algorithm knowledge base / case recognition. Note that this goes beyond the proposal: say how the design evolved.
9. LLM-verify-feedback loop + hint levels
10. **Live demo** (Level 2)
11. Results: success rate by hint level (chart), and % of stages solved by the LLM vs. by the fallback (report this honestly)
12. Limitations, lessons, future work. Include one line on how you learned the beginner method and turned it into rules
    (the requirements ask for knowledge you're the "expert" in).
13. Libraries used (the proposal promised to list them here): PySwip, openai, python-dotenv, the test cube library, Gemini

- [ ] **Record a backup demo video** of a full successful run, in case of network or API failure in class.

### Mon Dec 7: Rehearse
- [ ] Do 2–3 timed run-throughs and aim for about 8 min of talk plus a 2-min demo.
- [ ] Test on the exact laptop you'll present with. Check the API key, Gemini quota, Wi-Fi and terminal font size.
  Practice switching to `--replay` mode if the live LLM is too slow, unpredictable or out of quota.
- [ ] Prepare answers to likely questions:
  - Why Prolog? Why use an LLM at all? (see the presentation line in `docs/llm-design-notes.md`)
  - How do you know a move is correct? (Prolog simulates the moves and checks the goal rules; say "verifies by simulation",
    not "formally proves".)
  - What if the LLM just never solves a stage?
  - How much of the solving is the LLM vs. the fallback?

### Tue Dec 8: Present 🎤
### By Dec 18: Final submission
Submit the slides and the commented code, and apply any feedback from the presentation.

---

## Verification checkpoints
- **Nov 28:** all move-identity tests pass and the moves match the Python cube library. If they don't, stop and fix them before anything else, because every later step depends on correct moves.
- **Nov 29:** each stage goal returns the right answer on hand-built states.
- **Nov 30:** case recognition identifies the yellow-cross cases (dot / L / line / cross) correctly; `main.py` prints a scramble, its stage and diagnosis.
- **Dec 1:** the LLM solves stage 1 on at least 3 scrambles.
- **Dec 3:** at least 1 full solve from scramble to solved, saved in `demo/`; replay mode works.
- **Dec 4:** hint-level results recorded; a fresh clone + README steps runs successfully.

## Risks & mitigations
| Risk | Mitigation |
|---|---|
| Move permutations are wrong, which breaks everything | Sticker-cycle definitions, check against a simulator, cross-check against a Python cube library, identity tests |
| LLM can't solve the white cross (intuitive, no fixed algorithm) | Piece-by-piece subgoals + Prolog feedback; labeled fallback if stuck |
| LLM can't solve the later stages | Algorithm library in the prompt, partial progress measured by case, and the labeled Level 3 fallback |
| Stage 7 algorithm temporarily breaks earlier layers, so correct moves get rejected | Stage 7 exception in `verify.pl`: check earlier stages only once stage 7 is finished |
| Demo looks like Prolog did the solving | Normal mode never gives the exact answer; report LLM vs. fallback percentages and the hint-level chart honestly |
| Gemini free-tier limit reached | Pause between calls; run big batches early; switch to a lighter Gemini model or another provider (GitHub Models, Groq, OpenRouter, Ollama) by editing `.env`; fewer scrambles per level |
| Running behind (already ~1.5 days) | Dec 5 is catch-up. Drop Flask first. A plain-text cube display is fine. Cutting stage 7's fallback is acceptable. |
| Live demo fails (Wi-Fi, API, quota) | Recorded video + replay mode (built Dec 3) + pre-tested scrambles |
