% algorithms.pl: the beginner-method algorithm library, case recognition, and the fallback solver.
%
% Notation: Prolog move names (r_prime = R', d2 = D2).
% Most guides (like SolveTheCube) hold the cube yellow up for the last layer. This project always holds it
% WHITE up, so the yellow-layer algorithms here are the guide versions flipped upside down
% (turn the cube around the front face: U and D swap, L and R swap, F and B stay).
% Example: the guide's yellow-cross algorithm F R U R' U' F' becomes F L D L' D' F' here.
:- ensure_loaded(stages).

% ---------------------------------------------------------------
% The algorithm library
% algorithm(Stage, Name, Moves, WhenToUse)
% Every algorithm is written with F as the front face.
% ---------------------------------------------------------------

% Stage 1: white cross (intuitive; these are the basic tricks)
algorithm(1, edge_up, [f2],
    'White edge on the bottom layer (D) facing down, right below its spot. F2 brings it up.').
algorithm(1, edge_up_flipped, [d, r, f_prime, r_prime],
    'White edge facing the front (F), right below its spot. The following moves brings it up: D R F'' R''.').
algorithm(1, edge_out_of_middle, [r_prime, d, r],
    'White edge stuck in the front (F) -right middle slot: R'' D R drops it to the bottom layer without moving the top layer.').

% Stage 2: white corners
algorithm(2, corner_trigger, [r_prime, d_prime, r, d],
    'Hold the cube so the white corner''s spot is at the top front right. With the corner right below it (bottom front right), \c
    repeat R'' D'' R D until it is solved: 1 time if white faces right, 3 if white faces down, 5 if white faces front. \c
    To pop a wrong corner off the top, put it at the top front right and do R'' D'' R D once.').
    %'White corner right below its spot (bottom-front-right): repeat R'' D'' R D until it is solved (1 to 5 times). Doing it once also pops a wrong top corner down to the bottom layer.').

% Stage 3: middle layer edges
algorithm(3, insert_right, [d_prime, r_prime, d, r, d, f, d_prime, f_prime],
    'Middle edge (no yellow) on the bottom layer: turn D and spin the cube until its side sticker (f8) \c
    makes a T with the front center. If its bottom sticker (d2) matches the RIGHT center, this puts it \c
    in the front-right slot. To pop out a wrong or flipped middle edge, put it in the front-right slot and do this once.').
algorithm(3, insert_left, [d, l, d_prime, l_prime, d_prime, f_prime, d, f],
    'Same T setup as insert_right. If the bottom sticker (d2) matches the LEFT center, this puts it in \c
    the front-left slot. Can also pop a wrong middle edge out of the front-left slot.').

% Stage 4: yellow cross
algorithm(4, line, [f, l, d, l_prime, d_prime, f_prime],
    'Yellow line on D: turn D so the line goes left-right (d4, d6), then F L D L'' D'' F''.').
algorithm(4, l_shape, [f, d, l, d_prime, l_prime, f_prime],
    'Yellow L-shape on D: turn D so the L uses the back and right stickers (d8, d6), then F D L D'' L'' F''. A dot needs the line algorithm first.').

% Stage 5: yellow edges in place
algorithm(5, swap_yellow_edges, [l, d, l_prime, d, l, d2, l_prime],
    'Goal: each yellow edge''s side color matches the center above it. \c
    Step 1: turn D until two yellow edges match. \c
    Step 2: if the two matching edges are next to each other, spin the whole cube so they are behind you and on your left (back and left). \c
    Then do L D L'' D L D2 L'' and turn D once. Done. \c
    Step 3: if the two matching edges are across from each other, do L D L'' D L D2 L'' once. Then go back to step 1.').

% Stage 6: yellow corners in place
algorithm(6, corner_cycle, [d, l, d_prime, r_prime, d, l_prime, d_prime, r],
    'Goal: each yellow corner is in its spot: it has yellow + the two side colors of its spot. Twists do not matter yet. \c
    Step 1: if no corner is in its spot, do D L D'' R'' D L'' D'' R once from any side. Then one corner will be. \c
    Step 2: spin the whole cube so the corner that is in its spot is at the bottom front left. \c
    Step 3: do D L D'' R'' D L'' D'' R. It keeps that corner where it is and moves the other three. \c
    Repeat step 3 (1 or 2 times) until all four corners are in their spots.').

% Stage 7: yellow corners oriented
algorithm(7, corner_twist, [l_prime, u_prime, l, u],
    'Goal: every yellow corner has yellow facing down (the cube is solved). \c
    Step 1: spin the whole cube so a twisted corner is at the bottom front left. Do not spin the cube again after this. \c
    Step 2: repeat L'' U'' L U until that corner''s yellow faces down (2 or 4 times). The top layers will look broken; that is normal. \c
    Step 3: turn only D to bring the next twisted corner to the bottom front left, and repeat step 2. \c
    Step 4: when all yellow faces down, the top comes back. Turn D until the bottom row matches the centers.').