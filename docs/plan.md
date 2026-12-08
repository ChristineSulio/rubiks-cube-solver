Last updated: December 6, 2026

# Rubik's Cube Solver: Catch-Up Plan (Dec 2 to Dec 8, 2026)

## Where you are now (Sun Dec 6, early morning)
- ✅ **Done:** setup; Gemini chosen; `docs/sticker-map.md`; `cube.pl` Steps 1–4 (state shape, solved cube, U cycles, U as a fact);
  Step 5 pieces 1–2 (the move logic in words, `cycle_step/3`).
- ⏭️ **Next:** Step 5 piece 3 (`source_position/3`), then pieces 4–5 (`apply_move/3`).
- ⚠️ The day-by-day dates below are the original ones. Follow the **revised schedule** instead.

## Revised schedule (agreed Dec 6)
| When | Do | Help style |
|---|---|---|
| **Sun Dec 6** | Finish **Wed** (Steps 5–8), then **Thu** + **Fri** (stages, diagnose, algorithms, verify), then **Sat** (Python + LLM) | Prolog: fully guided. Python (Sat tasks): skeletons from me, you fill in key parts and understand them |
| **Mon Dec 7** | **Sun** tasks (polish, replay, experiment, comments, `v1.0`) + **Mon** tasks (slides, backup video, rehearsal) | Use the cut list early if needed |
| **Tue Dec 8** | Present | |

- **Feature freeze:** still end of **Sun Dec 6**. The code must run end to end by then.

## How we work on the code (guided walkthrough)
1. I explain **one** step: its goal, hints or questions to think about, and how to check it.
2. You write the code and run the check in `swipl` or Python.
3. You show me your code or the error. I say what's right and what's wrong and *why*, without writing the fix.
4. You get a direct answer only if you ask for one or you're stuck after trying.
5. Move to the next step only when the current one works.
If a day is running out, you can choose to ask for more direct help on that piece.

## Context
CPSC 583 individual project (see `ref/proposal.md`, `ref/project-requirements.pdf`, `docs/llm-design-notes.md`).
The system uses **Prolog** to represent the cube state, the legal moves and a goal for each
beginner-method stage. An **LLM** proposes moves for one stage at a time. Prolog checks those
moves and sends feedback until the stage is solved.

- **Presentation:** Tue Dec 8, **6 min total**: 2 min overview, 2 min sped-up demo video (no live run), 2 min questions. **Final submission:** Fri Dec 18 (slides + commented code).
- **Feature freeze:** end of **Sun Dec 6**. Mon Dec 7 is for slides, the backup video and rehearsal.
- **Grading rubric:** proposal **2**, domain knowledge depth **8**, correctness **4**, presentation **3**, style **3**.
  Most of the points come from how much cube knowledge lives in Prolog: stage goals, explanations of what is wrong, and the algorithm library.
- **Project question** (from the design notes): *can a formal knowledge base (Prolog) make an unreliable LLM trustworthy?*

## Target architecture (what you're building)
```
rubiks-cube-solver/
  prolog/
    cube.pl        % state representation + 18 moves (U,U',U2,...)
    stages.pl      % 7 stage goal predicates, current_stage/2, diagnostics
    algorithms.pl  % beginner-method algorithm library + case recognition (knowledge depth)
    verify.pl      % verify_stage/4 -> ok | fail(Reasons), including the stage 7 exception
  src/
    prolog_bridge.py  % PySwip wrapper
    cube_display.py   % plain-text net of the cube (colors are on the cut list)
    scramble.py       % random legal scrambles
    llm_client.py     % Gemini call (via the openai package; URL/key/model read from .env) + move validation
    solver.py         % stage loop: ask LLM -> verify -> feedback -> retry -> fallback; --hint-level, --replay
    main.py           % CLI entry point
  tests/              % move + stage-goal tests
  demo/               % curated known-good scrambles + their logs (logs/ itself is gitignored)
  README.md
```

**Key design choices:**
- **State:** 54 stickers, each with a color, using the numbering in `docs/sticker-map.md`.
  Each base move is described as a list of **sticker cycles** (`[a,b,c,d]` = a moves to b, b to c, c to d, d to a),
  and one general rule applies the cycles to a state. Prime moves = 3 quarter turns; double moves = 2.
- **Stages (beginner layer-by-layer):** (1) white cross, (2) white corners, (3) middle-layer edges,
  (4) yellow cross, (5) yellow edges permuted, (6) yellow corners positioned, (7) yellow corners oriented.
  Each goal is **cumulative**: stage N also requires stages 1..N-1 to still be solved.
  - **Stage 7 exception:** the beginner algorithm (`R' D' R D` repeated per corner) *temporarily breaks* the first two layers.
    So for stage 7, earlier stages are checked only once the stage is finished. Otherwise correct moves get rejected.
- **Piece-by-piece subgoals for stages 1–3:** Prolog sets one piece at a time as the subgoal ("place the white-red edge").
  The LLM works out the moves; Prolog's feedback says where the piece ended up and what broke. (On the cut list.)
- **Hints: don't hand the LLM the answer** (see `docs/llm-design-notes.md`):
  - **Normal mode (Level 2):** the prompt includes the stage's **whole algorithm library**, without saying which case applies.
  - **Fallback only (Level 3):** Prolog's recognized case + its exact algorithm, used after ~5 failed tries.
    Every stage logs `solved_by: "llm"` or `solved_by: "fallback"`.
- **Explained feedback:** when a check fails, Prolog returns reasons like `edge(white,red) misoriented at UF`
  or `stage 1 broken by your moves`. It says *what's wrong*, not how to fix it. This is also the course's "automatic summary of reasoning."
- **Progress measured by case, not raw counts:** e.g. yellow cross ranks dot < L/line < cross.
- **LLM reply format:** JSON, e.g. `{"moves": ["F","R","U"], "explanation": "..."}`. Reject anything not among the 18 legal moves.
  Python translates `U'` → `u_prime` and `U2` → `u2` for Prolog.
- **Robust loop:** accept partial progress, cap retries at ~5, log every attempt, pause a few seconds between calls (free-tier limits).

---

## Day-by-day schedule

### Wed Dec 2: Prolog cube model (finishing Sun Dec 6) (about 5–6 hrs)
Move the empty root `cube.pl` into a new `prolog/` folder. Walkthrough steps, each checked before moving on:
- [x] **Step 1: shape of a state.** Decide how to store 54 stickers + colors in Prolog, so "what color is at u3?" is an easy lookup.
- [x] **Step 2: solved cube.** Facts for each face's color, plus `solved/1`. Check: `?- solved(S).` prints the right 54 stickers.
- [x] **Step 3: one move on paper.** In the simulator, do U on a solved cube and track where the face's corners, its edges
  and the top row of F go. Write them as cycles. (I review.)
- [x] **Step 4: U in Prolog.** Turn the paper cycles into a fact. (I review.)
- [x] **Step 5: general move rule.** Think about it: if the sticker at `a` moves to `b`, what's the new color at `b`?
  What about stickers no cycle touches? Write the rule. Check: one sticker after U matches the simulator.
  - [x] Piece 1: the logic in words (new color at B = old color at A; untouched positions keep their color; read from the old state)
  - [x] Piece 2: `cycle_step(From, To, Cycle)`
  - [x] Piece 3: `source_position(Pos, Cycles, From)`: search all of a move's cycles
  - [x] Piece 4: new color for one position
  - [x] Piece 5: build the whole new state (recursion) + `apply_move/3`
- [x] **Step 6: R, F, D, L, B,** one at a time with the same method. Watch for the B face being seen from behind
  and rows that reverse order. (I review each one; you check one sticker per move against the simulator.)
- [x] **Step 7: prime/double moves + `apply_moves/3`** over a list.
- [x] **Step 8: identity tests**, all of which must return the solved cube: each move 4×; a move followed by its prime;
  `R U R' U'` ×6; a scramble followed by its reversed inverse.

### Thu Dec 3: Learn the method + stage goals (now Sun Dec 6) (about 5–6 hrs)
- [ ] **Learn the beginner method (~1.5–2 hrs)** with SolveTheCube (solvethecube.com), the guide this project's stages follow
  and the simulator. Solve it once with the guide open.
  (Dec 8: did every stage by hand on a real cube; one slip in stage 7. Re-solve once start to finish.)
- [ ] Write a short `docs/stages.md` in your own words. For each stage:
  - what "solved" looks like, in terms of specific stickers (use your sticker numbers)
  - which earlier stages must stay intact
  - its algorithms (e.g. `F R U R' U' F'`, Sune `R U R' U R U2 R'`, the middle-layer inserts, `R' D' R D`)
  This is the spec for `stages.pl`/`algorithms.pl` and later becomes slide content.
- [x] `prolog/stages.pl`:
  - `stage_goal(Stage, State)` for all 7 stages (cumulative)
  - `current_stage(State, Stage)`: the first stage that isn't solved yet
  - `stage_progress(Stage, State, Progress)`: pieces solved for stages 1–3; ranked case for stages 4–7
- [x] Test on hand-built states: the solved cube (all stages pass); the solved cube + only top-layer algorithms
  (stages 1–3 pass, a later stage fails); a scramble (stage 1 fails).
  (Done: solved → `done`; D → stage 5; yellow-cross algorithm → stage 4; R → stage 1.)

### Fri Dec 4: Diagnostics + algorithm knowledge (now Sun Dec 6) (about 5–6 hrs; the biggest grade item)
- [x] Piece helpers: `edge_at/3` and `corner_at/3` ("where is the white-red edge, and which way is it facing?").
  (Done as one predicate, `find_piece/3` in stages.pl, for both edges and corners.)
- [x] `diagnose(Stage, State, Reasons)`: a readable list of the pieces that are wrong for a stage. (In verify.pl.)
- [x] `prolog/algorithms.pl`:
  - the algorithm library per stage (goes into the Level 2 prompt)
  - case recognition for each stage, e.g. yellow dot / L-shape / line / cross, plus that case's exact algorithm (used by the fallback)
  (Done Dec 8: library tested by hand and in Prolog; relabeling; `stage_case`; fallback solves a full 20-move scramble.)
- [x] `prolog/verify.pl`: `verify_stage` → `ok` or `fail(Reasons)`; "made progress" vs. "broke an earlier stage";
  the **stage 7 exception**.
- [x] Test: case recognition on hand-built yellow-cross states; `diagnose` on a cube where you broke one cross edge.
  (Done: line → cross; dot → L → cross; F breaks the cross → "white-green edge should be at [u8,f2] but is at [r4,f6]".)

### Sat Dec 5: Python + LLM, end to end (now Sun Dec 6, with skeletons) (about 5–6 hrs)
- [ ] Get a free Gemini key from Google AI Studio into `.env` (README step 5).
- [ ] `prolog_bridge.py`: consult the .pl files and expose `apply_moves`, `current_stage`, `verify_stage`, `diagnose`.
- [ ] `scramble.py` (random 20-move scrambles, no repeated face in a row) and `cube_display.py` (plain-text net).
- [ ] `llm_client.py`:
  - read the URL, key and model from `.env`
  - build the prompt: the cube state (readable), the current goal in plain English, the hints for the chosen level, the previous feedback
  - ask for JSON (`moves` + `explanation`); reject illegal moves; pause between calls
- [ ] `solver.py` loop:
  1. Get the LLM's moves.
  2. Prolog applies and checks them.
  3. Stage solved → next stage.
  4. Progress but not solved → keep the new state and continue.
  5. Worse or broke an earlier stage → reject, send the diagnosis back, retry (max ~5).
  6. Still failing → labeled Prolog fallback (`solved_by: "fallback"`).
- [ ] Log every run to `logs/` (prompt, reply, explanation, verdict, reasons, `solved_by`).
- [ ] `main.py`: scramble → display → solve → summary.
- [ ] Check: **one full run from scramble to solved** (the fallback is allowed).

### Sun Dec 6: Polish + feature freeze (now Mon Dec 7, together with the slides) (about 5–6 hrs)
- [ ] Tune prompts for the stages that fail most.
- [ ] `--replay log.json` mode (replays a saved run with no API calls).
- [ ] `--hint-level 1|2` option. **Small experiment:** the same 3 scrambles at Level 1 (feedback only) and Level 2
  (+ algorithm library). Record stages solved by the LLM, LLM calls, retries and fallbacks. Start early because of the daily quota.
- [ ] Save 2–3 good runs in `demo/`.
- [ ] Comment every Prolog predicate and Python function. Remove dead code; keep names consistent.
- [ ] README: add "how to run" (`main.py`, `--hint-level`, `--replay`) and a short architecture summary.
- [ ] Commit and tag `v1.0`. **Feature freeze tonight.**
- [ ] Draft the slide outline.

### Mon Dec 7: Slides + video + rehearse (now Tue Dec 8)
**Professor's format (6 min):** 2 min overview and approach (problem, approach, datasets, lessons learned),
2 min code demo as a **sped-up video** (no live run), at least 2 min for questions.

Presentation deck (~4–5 slides for 2 min):
1. Title + problem: 43 quintillion states; people solve it in stages
2. Approach: the LLM proposes moves one stage at a time; Prolog verifies them and explains what's wrong (architecture diagram)
3. "Datasets": no external dataset. A hand-built Prolog knowledge base (stickers, moves, 7 stage goals, algorithm library);
   test data = random scrambles + the saved run logs
4. Results: how many stages the LLM solved vs. the fallback (honestly)
5. Lessons learned + extensions: why Prolog; flipped algorithms caught by testing; formal verification as future work
Then play the video.

Fuller outline (for the Dec 18 final slides):
1. Title
2. Problem: 43 quintillion states; how humans solve in stages
3. Project question: can a formal knowledge base make an unreliable LLM trustworthy?
4. Cube basics: notation and pieces, briefly
5. Architecture diagram (Python ↔ Prolog ↔ LLM)
6. Knowledge representation: state and moves in Prolog (show one cycle fact)
7. Stage goals + diagnostics (1–2 rules + an example explanation; the stage 7 exception)
8. Algorithm library + case recognition (say how the design grew beyond the proposal)
9. The LLM → verify → feedback loop + hint levels
10. **Live demo** (Level 2)
11. Results: Level 1 vs. Level 2, and the LLM vs. fallback % (report honestly)
12. Limitations, lessons, future work (+ one line on how you learned the method and turned it into rules)
13. Libraries used: PySwip, openai, python-dotenv, Gemini

- [ ] Finish the slides (4–5).
- [ ] **Demo video (required):** screen-record a full run (Snipping Tool, or Win + Alt + R), then speed it up to ~2 min (Clipchamp).
- [ ] 2 timed rehearsals of the 2-min talk; check the video plays on the laptop you'll present with.
- [ ] Prepare answers: Why Prolog? Why an LLM at all? How do you know a move is correct ("verified by simulation", not
  "formally proved")? What if the LLM never solves a stage? How much is the LLM vs. the fallback?

### Tue Dec 8: Present 🎤
- [ ] Before class: one rehearsal; check the video plays (keep a second copy on a USB stick or in the cloud).

### Dec 9–18: Final submission
- [ ] Apply the presentation feedback. Polish comments.
- [ ] Optional: add cut items back (more scrambles, hint levels 0 and 3, colored display) and update the results.
- [ ] **Future work: formally verify the move model (~45–60 min).** Write an independent geometric spec (3D coordinates
  for each sticker; a move = a 90° rotation of one layer), then check all 6 moves × 54 stickers = 324 cases against
  `move_cycles` (proof by exhaustive checking). Primes/doubles follow by construction; `apply_moves` by induction on the list.
  Until then, say "verified by simulation and known cube facts" (identity tests, `(R U)` × 105 = solved, piece-integrity
  check on 200 scrambles, real-cube sticker checks).
- [ ] Submit the slides + commented code by **Dec 18**.

---

## Cut list (cut in this order if a day slips)
| # | Cut | What you lose |
|---|---|---|
| 1 | Flask web UI | Nothing graded; the CLI demo is enough |
| 2 | Colored cube display | Looks; a plain-text net works fine |
| 3 | Python-library cross-check of the moves | One extra check; the simulator + identity tests still cover it |
| 4 | Hint levels 0 and 3 in the experiment | Part of the results chart; Level 1 vs. 2 still answers the main question |
| 5 | Piece-by-piece subgoals for stages 1–3 | Some LLM success; use whole-stage goals with feedback instead |
| 6 | Fewer experiment scrambles (e.g. 2) | Weaker numbers; still a real comparison |
| 7 | Prompt tuning for stages 4–7 | More fallbacks in those stages (report them honestly) |

**Never cut:** correct moves, stage goals + `diagnose`, case recognition + the algorithm library, the labeled fallback,
replay mode, the backup video.

## Verification checkpoints
- **Wed Dec 2:** all identity tests pass, and one sticker per move matches the simulator. Don't move on until they do.
- **Thu Dec 3:** each stage goal gives the right answer on hand-built states.
- **Fri Dec 4:** case recognition and `diagnose` give the right answers on hand-built states.
- **Sat Dec 5:** one full scramble → solved run, with a log.
- **Sun Dec 6:** replay works; demo logs saved; experiment numbers recorded; `v1.0` tagged.
- **Mon Dec 7 (now Tue Dec 8):** demo video sped up to ~2 min; talk rehearsed under 2 min.

## Risks & mitigations
| Risk | Mitigation |
|---|---|
| Move cycles are wrong, which breaks everything | Check each move against the simulator + identity tests on Wed before anything else |
| A day slips | Use the cut list in order; don't slide the schedule |
| LLM can't solve a stage | Feedback + algorithm library in the prompt; partial progress; labeled fallback |
| Stage 7 algorithm temporarily breaks earlier layers | Stage 7 exception in `verify.pl` |
| Demo looks like Prolog did the solving | Normal mode never gives the exact answer; show the LLM vs. fallback % and Level 1 vs. 2 honestly |
| Gemini free-tier limit reached | Pause between calls; run the experiment early Sun; switch model/provider in `.env`; fewer scrambles |
| The API fails while recording the demo | Record early; replay mode + saved demo runs can be recorded instead |
| The video won't play in class | Test it on the presenting laptop; keep a second copy on a USB stick or in the cloud |

## After you approve this plan
1. Replace `docs/plan.md` with this plan (so the file in your repo matches).
2. Give you an updated short prompt for your other chat.
3. Start Wed Step 1 of the `cube.pl` walkthrough.
