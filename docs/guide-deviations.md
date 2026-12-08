# Differences from the SolveTheCube guide

Use this to explain in the presentation how the project's algorithms relate to the guide (solvethecube.com).
The 7 stages are the same as the guide's 7 steps. The differences are below.

## 1. White stays on top the whole time

- **Guide:** solves the white side first, then **turns the cube over** so yellow is on top for the rest.
- **This project:** keeps **white on top, green in front** for every stage. Yellow is solved on the **bottom (D)**.
- **Why:** cube.pl has the 18 face turns but no whole-cube rotations. Turning the cube over would mean
  renaming every sticker position. Keeping one orientation keeps the state and the moves simple,
  and the LLM never has to track a flip.

## 2. So the yellow-layer algorithms are flipped

Turning the cube upside down (around the front face) swaps:
- top and bottom: **U becomes D**
- right and left: **R becomes L**
- F and B stay the same, and primes stay primes.

| Stage | Guide (yellow on top) | This project (yellow on bottom) | Name in algorithms.pl |
|---|---|---|---|
| 3 middle edge, guide's "right" | U R U' R' U' F' U F | D L D' L' D' F' D F | `insert_left` |
| 3 middle edge, guide's "left" | U' L' U L U F U' F' | D' R' D R D F D' F' | `insert_right` |
| 4 yellow cross, line | F R U R' U' F' | F L D L' D' F' | `line` |
| 4 yellow cross, L-shape | F U R U' R' F' | F D L D' L' F' | `l_shape` |
| 5 yellow edges | R U R' U R U2 R' | L D L' D L D2 L' | `swap_yellow_edges` |
| 6 yellow corners in place | U R U' L' U R' U' L | D L D' R' D L' D' R | `corner_cycle` |
| 7 yellow corners twisted | R' D' R D | L' U' L U | `corner_twist` |

Because right and left swap:
- The guide's **right** insert is our **left** insert (and the other way around).
- Where the guide says to hold a piece on one side (left or right), we hold it on the other side.
  Front and back stay the same.
- Example: for the yellow-cross L-shape, the guide holds the L at the **back and left**; we hold it at the
  **back and right** (d8, d6). That's why the guide's L picture looks backwards (mirrored) compared to ours.
  In code, `cross_shape` (stages.pl) counts any two neighboring yellow edges as `l_shape`, whichever way it points.
- Stage 5 (`swap_yellow_edges`) is held differently from the guide, because the extra turn comes at a different time:
  - **Guide (yellow on top):** the two *wrong* edges go at the **front and right**, and the extra U comes **first**
    ("U R U R' U R U2 R'"). Flipped to our orientation, that's: matching edges at **back and right**, D first, then the 7 moves.
  - **This project:** matching edges at **back and left**, the 7 moves first, then **D**.
  - Both work (tested in Prolog). The first version of our note mixed the two: the guide's back-and-right hold
    with our D-after order, which doesn't work. Caught by testing; the note now says back and left.

Turns of the yellow layer before or after an algorithm (the guide's extra U, e.g. "U R U R' U R U2 R'" for stage 5)
are kept as a **separate step** here ("turn D until ..."), not inside the algorithm, because the right D turn
(D, D', D2 or none) depends on the cube. The 7-move algorithm itself is the same.

Names: algorithms use plain descriptive names (`swap_yellow_edges`, not cubers' nicknames like "Sune"),
so they make sense to a beginner and to the LLM.

Stage 1 and stage 2 are done with white on top in the guide too, so they need no flipping.
Stage 2 uses the guide's R' D' R D exactly as written.

## 3. Things added that the guide doesn't spell out

- **Stage 1 tricks** (`edge_up` F2, `edge_up_flipped` D R F' R', `edge_out_of_middle` R' D R):
  the guide's white cross is mostly "figure it out". These are standard beginner cross moves,
  written down so the LLM and the fallback solver have named tricks to use.
- **Stage 2 round counts:** "1 time if white faces right, 3 if down, 5 if front". Found by repeating
  R' D' R D in Prolog and tracking the corner, then confirmed on a real cube.
- **Popping a wrong piece out** (stages 2 and 3): do the algorithm once with the wrong piece in the slot.
- **The algorithm notes** (the text in each `algorithm/4` fact) are written in my own words, not copied from the guide.
  The LLM reads them in the prompt.

## 4. Turning the cube vs. relabeling faces

- **On a real cube:** you spin the whole cube so the piece you're working on is at the front.
- **In the code:** the cube never spins. Every algorithm is written with F as the front, and
  `rotate_moves` (algorithms.pl) relabels the faces instead. For example, "R' D' R D with red in front"
  becomes "B' D' B D". It's the same idea without changing the state.

## How it was checked

Each flipped algorithm was tested in Prolog against cube.pl (e.g., the line algorithm on a left-right
yellow line gives a yellow cross). Stages 1–4 were also solved by hand on a real cube with these moves.
