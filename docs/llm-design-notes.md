# LLM Design Notes

Notes on the LLM's role in the project and how Prolog helps it.

## Why use an LLM at all?

If the only goal were to solve the cube, Prolog alone would be better: faster, free, and always correct.
The LLM is not there to make solving better. The project asks a question:

> **Can a formal knowledge base (Prolog) make an unreliable LLM trustworthy?**

The cube is a good testbed because "correct" is completely clear, so the LLM's accuracy can be measured exactly
with and without Prolog's help.

- **What the LLM adds:** it proposes moves. It can be flexible in situations Prolog's rules don't cover (but don't overclaim this).
- **What the LLM does not add:** speed, efficiency, correctness, or shorter solutions. All of the correctness comes from Prolog.

Presentation line:
> "The point isn't that an LLM is the best way to solve a cube. It isn't. The cube is a testbed where correctness
> can be checked perfectly. That lets me measure how much a logic-based knowledge base improves an LLM that's
> unreliable on its own. Prolog provides the rules, the checking and the explanations; the LLM provides the proposed moves."

## Three ways Prolog helps the LLM

### 1. Prolog feedback: after the LLM tries
Prolog applies the LLM's moves, checks the stage goal, and reports exactly what's wrong (the `diagnose` predicate).
That message goes into the next prompt.

> LLM: `F R U`
> Prolog: "Not solved. White-red edge is in place, but white-blue is upside down at front-right,
> and your moves broke white-green, which was already solved."

It says *what's wrong*, not *how to fix it*.

### 2. Case recognition: Prolog identifies the situation
Each stage has a few standard **cases**. For example, the top face during the yellow cross stage:

| Case | Top face |
|---|---|
| Dot | only the center is yellow |
| L-shape | two yellow edges next to each other |
| Line | two yellow edges opposite each other |
| Cross | done |

LLMs are bad at picturing a cube from 54 colors; Prolog does the "looking."

### 3. Algorithm hints: the known move sequences for a stage
An **algorithm** is a memorized move sequence that solves one case, stored in `algorithms.pl`:

| Case | Algorithm |
|---|---|
| L-shape (held at back-left) | `F U R U' R' F'` |
| Line (held horizontally) | `F R U R' U' F'` |
| Dot | line algorithm, then L algorithm |

### Feedback vs. general hints

| | Feedback | General hints |
|---|---|---|
| When | *after* the LLM tries | *before* the LLM tries |
| What it says | what's wrong with the cube now | how this stage is usually solved |
| About | this particular cube | the stage in general |
| Like | a teacher marking your answers | a textbook page you read first |
| Prolog knowledge used | stage goal rules | algorithm library |

## Caution: don't hand the LLM the answer

If Prolog recognizes the exact case **and** gives the exact algorithm, Prolog has already solved it and the LLM
just copies. So:

- **Give general hints:** the stage's whole algorithm library, without saying which one applies. The LLM must work out
  the case, how the cube is rotated, the setup turns (`U`, `U'`, `U2`), and which algorithm to use.
- **Intuitive stages have no algorithm to hand over:** the white cross (and largely the white corners and middle edges)
  are solved by intuition. The LLM does real problem-solving there; Prolog only checks and gives feedback.

## Experiment: hint levels

Run the same scrambles at each level and compare success rates. Each level includes the ones before it.

| Level | LLM gets | Measures |
|---|---|---|
| 0 | cube state only | can the LLM solve it alone? |
| 1 | + Prolog feedback | does correction help? |
| 2 | + stage's algorithm library (general hints) | does domain knowledge help? |
| 3 | + exact case and algorithm | this is just Prolog solving it (upper limit) |

- **Main demo mode:** Level 2.
- **Level 3** is used only as the labeled fallback when the LLM gets stuck.
- Do this during Dec 3 testing. A results chart across levels is likely the strongest slide.

## The fallback: report it honestly

If the LLM fails a stage ~5 times, Prolog applies the algorithm itself so the demo doesn't get stuck.
That stage was solved by Prolog, not the LLM, so track it:

- `solver.py` logs `solved_by: "llm"` or `solved_by: "fallback"` for every stage.
- Results slide shows a table per stage, e.g. "LLM solved 75% of stages by itself; fallback handled the rest."

Expect the grader to ask "How much was the LLM?" Showing the numbers yourself is better than having them dug out.

## LLM provider and reply format

- **Pick one provider** (OpenAI or Anthropic, whichever API key you have). Supporting both is extra work for no benefit.
- **Use structured output** (a.k.a. tool use / function calling) so the reply is machine-readable instead of free text:

  ```json
  {"moves": ["F", "R", "U", "R'", "U'"], "explanation": "Insert the white-red edge"}
  ```

  Code reads `reply["moves"]` directly. Still check each move is one of the 18 legal moves before Prolog applies them.
- Print `explanation` in the demo log beside Prolog's verdict, so the audience sees the LLM's reasoning next to the check.
