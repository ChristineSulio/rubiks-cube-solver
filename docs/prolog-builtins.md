# Prolog: what's from class vs. new built-ins

Use this if the professor asks "did you use anything we didn't cover?"
Slide numbers are from **Week 5 Prolog.pdf**.

## Short answer for Q&A
> "All the reasoning uses what we covered: facts, rules, recursion, backtracking, cut, and negation as failure.
> I used a few standard SWI-Prolog built-ins for arithmetic, list handling, and building text messages."

## From class

| Concept | Slide | Where it's used |
|---|---|---|
| Facts, rules, queries | p14–25 | Everywhere (`move_cycles`, `edge`, `stage_pieces`, ...) |
| Variables (uppercase, `_`) | p9 | Everywhere |
| `consult`, `make.`, `halt.` | p12 | Loading and reloading files |
| Python as the UI, Prolog as the "inference engine" (PySwip) | p11 | The whole architecture (`src/prolog_bridge.py`) |
| Recursion (base case + recursive case) | p28–30 | `new_state`, `apply_moves`, `colors_at`, `stage_goal`, `count_solved`, ... |
| Backtracking | p34–38 | `current_stage`, `find_piece`, the fallback solver (generate and test) |
| Lists `[H\|T]`, `member` | p40 | Everywhere |
| Cut `!` | p45–52 | `new_color`, `find_piece`, `current_stage`, `cross_shape`, ... |
| `fail` | p54 | `run_tests_cube` (tests/test_cube.pl) |
| `not` / `\+` (negation as failure) | p55–56 | `new_color`, `current_stage`, `first_unsolved`, `verdict` |
| Comparisons `>=`, `<`, `>` | p49–51 | `stage_goal` (`Stage > 1`), `repeat_moves` |
| Closed-world assumption | p63 | `current_stage`: "not provable" counts as "not finished". Safe here because every sticker in the state is known. |
| Backward chaining | p67 | Every query: Prolog starts from a goal like `stage_goal(3, S)` and works back to the sticker facts. |

## New built-ins (not in the slides)

| Built-in | File(s) | What it does | Why it's needed |
|---|---|---|---|
| `is` | stages.pl, algorithms.pl, verify.pl, test_cube.pl | Arithmetic: `N is N0 + 1` computes the number and stores it in `N`. | Counting solved pieces, `Stage - 1`. It's the only way to do arithmetic in Prolog. |
| `==` | test_cube.pl, test queries | True if two terms are exactly identical. | Checking that a cube equals the solved cube. |
| `\==` | verify.pl | True if two terms are not identical. | Checking that the list of illegal moves isn't empty. |
| `append/3` | algorithms.pl, test_cube.pl | Joins lists: `append([a,b], [c], X)` gives `X = [a,b,c]`. | Building move sequences (setup + algorithm). |
| `length/2` | algorithms.pl | List length: `length([a,b], N)` gives `N = 2`. | Counting yellow corners facing down (stage 7). |
| `permutation/2` | stages.pl | True if two lists have the same items in any order. | `piece_in_spot` (right piece, any orientation) and `find_piece`. |
| `format/2`, `format/3` | test_cube.pl, verify.pl | Prints or builds text with values filled in, like a Python f-string. `format(atom(A), ...)` stores the text in `A`. | PASS/FAIL lines in tests; readable feedback sentences for the LLM. |
| `atomic_list_concat/3` | algorithms.pl | Joins words: `[white, green]` with `'-'` gives `'white-green'`. | Piece names in feedback messages. |
| `ensure_loaded/1` | stages.pl, algorithms.pl, verify.pl, test_cube.pl | Like `consult`, but loads a file only once. | Each file loads the one it depends on (stages.pl loads cube.pl, etc.). |
| Quoted atoms `'white cross'`, `''` | stages.pl, algorithms.pl | Quotes allow spaces in an atom; `''` writes an apostrophe inside one. | Stage names, descriptions, and algorithm notes. |
| `\c` inside quotes | algorithms.pl | Continues a quoted atom on the next line: skips the line break and the spaces after it. | Splitting long algorithm notes across lines so they're readable, while the LLM still gets one clean sentence. |
| Failure-driven loop | test_cube.pl | Uses `fail` (p54) on purpose so Prolog backtracks through every test. | Running all tests with one query. A new *use* of a covered idea, not a new built-in. |
