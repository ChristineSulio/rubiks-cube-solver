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

% ---------------------------------------------------------------
% Using an algorithm on another side
% An algorithm written for front F can be used with any side as the front
% by relabeling the faces (like spinning the whole cube with white still on top).
% ---------------------------------------------------------------

% right_of(Face, Right): when you look at Face, Right is the face on your right.
right_of(f, r).
right_of(r, b).
right_of(b, l).
right_of(l, f).

% relabel(Front, Face, NewFace): Face in an algorithm written for F becomes NewFace when Front is the front.
relabel(Front, f, Front).
relabel(Front, r, Right) :- right_of(Front, Right).
relabel(Front, b, Back)  :- right_of(Front, Right), right_of(Right, Back).
relabel(Front, l, Left)  :- right_of(Left, Front).
relabel(_Front, u, u).
relabel(_Front, d, d).

% move_parts(Move, Face, Kind): Move turns Face; Kind is cw (clockwise), prime or double.
move_parts(Move, Move, cw)       :- move_cycles(Move, _Cycles).
move_parts(Move, Face, prime)    :- prime(Face, Move).
move_parts(Move, Face, double)   :- double(Face, Move).

% rotate_moves(Front, Moves, NewMoves): NewMoves is Moves relabeled so Front is the front.
% Example: ?- rotate_moves(r, [r_prime, d_prime, r, d], M).   gives M = [b_prime, d_prime, b, d]
rotate_moves(_Front, [], []).
rotate_moves(Front, [Move | Rest], [NewMove | NewRest]) :-
        move_parts(Move, Face, Kind),
        relabel(Front, Face, NewFace),
        move_parts(NewMove, NewFace, Kind), !,
        rotate_moves(Front, Rest, NewRest).

% side(Face): the four side faces.
side(f).  side(r).  side(b).  side(l).

% d_turn(Moves): the 4 ways to turn the D layer (including not turning it).
d_turn([]).
d_turn([d]).
d_turn([d2]).
d_turn([d_prime]).

% repeat_moves(N, Moves, Repeated): Moves written out N times in a row.
repeat_moves(0, _Moves, []).
repeat_moves(N, Moves, Repeated) :-
        N > 0,
        N1 is N - 1,
        repeat_moves(N1, Moves, Rest),
        append(Moves, Rest, Repeated).

% ---------------------------------------------------------------
% Case recognition
% stage_case(Stage, State, Case): what situation the current stage is in.
% Used in the logs and by the fallback (Level 3). Never put in the Level 2 prompt.
% ---------------------------------------------------------------

% piece_name(Colors, Name): e.g. [white, green] gives 'white-green'.
piece_name(Colors, Name) :- atomic_list_concat(Colors, '-', Name).

% face_positions(Face, Positions): the 9 stickers of a face.
face_positions(u, [u1, u2, u3, u4, u5, u6, u7, u8, u9]).
face_positions(d, [d1, d2, d3, d4, d5, d6, d7, d8, d9]).

% layer(Location, Layer): which layer a piece at Location is in (top, middle or bottom).
layer(Location, top)    :- face_positions(u, U), member(P, Location), member(P, U), !.
layer(Location, bottom) :- face_positions(d, D), member(P, Location), member(P, D), !.
layer(_Location, middle).

% piece_situation(Piece, State, Situation): where a piece is compared to its spot.
piece_situation(Piece, State, solved) :-
        piece_solved(Piece, State), !.
piece_situation(Piece, State, twisted_in_its_spot) :-
        piece_in_spot(Piece, State), !.
piece_situation(Piece, State, in_layer(Layer, Location)) :-
        home_colors(Piece, Colors),
        find_piece(Colors, State, Location),
        layer(Location, Layer).

% first_unsolved(Pieces, State, Piece): the first piece in the list that is not solved.
first_unsolved([Piece | _Rest], State, Piece) :-
        not(piece_solved(Piece, State)), !.
first_unsolved([_Piece | Rest], State, Piece) :-
        first_unsolved(Rest, State, Piece).

% Stages 1-3: the case is about the next unsolved piece.
stage_case(Stage, State, next_piece(Name, Situation)) :-
        member(Stage, [1, 2, 3]),
        stage_pieces(Stage, Pieces),
        first_unsolved(Pieces, State, Piece),
        home_colors(Piece, Colors),
        piece_name(Colors, Name),
        piece_situation(Piece, State, Situation), !.
% Stages 4-7: the case is a shape or a count.
stage_case(4, State, Case) :-
        yellow_cross_case(State, Case).
stage_case(5, State, edges_in_place(N)) :-
        stage_pieces(5, Pieces), count_solved(Pieces, State, N).
stage_case(6, State, corners_in_place(N)) :-
        stage_pieces(6, Pieces), count_in_spot(Pieces, State, N).
stage_case(7, State, corners_twisted_right(N)) :-
        yellow_edge_stickers([d1, d3, d7, d9], State, Yellow),
        length(Yellow, N).

% ---------------------------------------------------------------
% Fallback solver (Level 3): Prolog finds the moves itself.
% Used only when the LLM fails a stage ~5 times; logged as solved_by: fallback.
%
% Idea: don't search all 18 moves blindly (far too many sequences).
% Only try the stage's own algorithms with small setup turns, and let
% Prolog's backtracking test each choice until the goal is reached.
% ---------------------------------------------------------------

% fallback_moves(Stage, State, Moves): Moves finish Stage from State without breaking earlier stages.
fallback_moves(Stage, State, Moves) :-
        member(Stage, [1, 2, 3]), !,
        stage_pieces(Stage, Pieces),
        earlier_pieces(Stage, Keep),
        place_pieces(Pieces, Stage, Keep, State, Moves).
fallback_moves(4, State, Moves) :- !,
        improve_until_done(4, State, Moves).
fallback_moves(5, State, Moves) :- !,
        finish_edges(State, Moves).
fallback_moves(6, State, Moves) :- !,
        finish_corner_spots(State, Moves).
fallback_moves(7, State, Moves) :-
        twist_corners(State, Moves).

% earlier_pieces(Stage, Pieces): pieces from earlier stages that must not be broken.
earlier_pieces(1, []).
earlier_pieces(2, Pieces) :- stage_pieces(1, Pieces).
earlier_pieces(3, Pieces) :-
        stage_pieces(1, P1),
        stage_pieces(2, P2),
        append(P1, P2, Pieces).

% --- Stages 1-3: one piece at a time ---

% place_pieces(Pieces, Stage, Keep, State, Moves): solve each piece in turn; Keep = pieces already done.
place_pieces([], _Stage, _Keep, _State, []).
place_pieces([Piece | Rest], Stage, Keep, State, Moves) :-
        piece_solved(Piece, State), !,
        place_pieces(Rest, Stage, [Piece | Keep], State, Moves).
place_pieces([Piece | Rest], Stage, Keep, State, Moves) :-
        place_piece(Stage, Piece, Keep, State, PieceMoves),
        do_moves(PieceMoves, State, NewState),
        place_pieces(Rest, Stage, [Piece | Keep], NewState, RestMoves),
        append(PieceMoves, RestMoves, Moves).

% place_piece(Stage, Piece, Keep, State, Moves): generate and test.
%   1. maybe take the piece out of a wrong spot first (Extract),
%   2. turn D so it lines up (Setup),
%   3. use an insert algorithm (Insert),
%   4. test: the piece is solved and every Keep piece is still solved.
place_piece(Stage, Piece, Keep, State, Moves) :-
        extract_option(Stage, Extract),
        do_moves(Extract, State, S1),
        all_solved(Keep, S1),
        d_turn(Setup),
        do_moves(Setup, S1, S2),
        insert_option(Stage, Piece, Insert),
        do_moves(Insert, S2, S3),
        piece_solved(Piece, S3),
        all_solved(Keep, S3), !,
        append(Extract, Setup, M1),
        append(M1, Insert, Moves).

% extract_option(Stage, Moves): nothing first, then each way to pop a piece out of a wrong spot.
extract_option(_Stage, []).
extract_option(1, Moves) :- side(Front), rotate_moves(Front, [f2], Moves).
extract_option(1, Moves) :- side(Front), algorithm(1, edge_out_of_middle, Alg, _), rotate_moves(Front, Alg, Moves).
extract_option(2, Moves) :- side(Front), algorithm(2, corner_trigger, Alg, _), rotate_moves(Front, Alg, Moves).
extract_option(3, Moves) :- side(Front), algorithm(3, insert_left, Alg, _), rotate_moves(Front, Alg, Moves).

% piece_front(Piece, Front): the side used as "front" when inserting this stage 1 or 2 piece.
piece_front([u8, f2], f).       piece_front([u6, r2], r).
piece_front([u2, b2], b).       piece_front([u4, l2], l).
piece_front([u9, f3, r1], f).   piece_front([u3, r3, b1], r).
piece_front([u1, b3, l1], b).   piece_front([u7, l3, f1], l).

% insert_option(Stage, Piece, Moves): the insert algorithms to try for a piece.
insert_option(1, Piece, Moves) :-
        piece_front(Piece, Front),
        member(Name, [edge_up, edge_up_flipped]),
        algorithm(1, Name, Alg, _),
        rotate_moves(Front, Alg, Moves).
insert_option(2, Piece, Moves) :-
        piece_front(Piece, Front),
        algorithm(2, corner_trigger, Alg, _),
        rotate_moves(Front, Alg, Trigger),
        member(N, [1, 2, 3, 4, 5]),
        repeat_moves(N, Trigger, Moves).
insert_option(3, _Piece, Moves) :-
        side(Front),
        member(Name, [insert_right, insert_left]),
        algorithm(3, Name, Alg, _),
        rotate_moves(Front, Alg, Moves).

% --- Stage 4: keep improving the yellow cross case ---

% improve_until_done(Stage, State, Moves): repeat steps that make progress until the stage is done.
improve_until_done(Stage, State, []) :-
        stage_goal(Stage, State), !.
improve_until_done(Stage, State, Moves) :-
        stage_progress(Stage, State, Before),
        Earlier is Stage - 1,
        d_turn(Setup),
        member(Name, [line, l_shape]),
        algorithm(Stage, Name, Alg, _),
        append(Setup, Alg, Step),
        do_moves(Step, State, NewState),
        stage_goal(Earlier, NewState),
        stage_progress(Stage, NewState, After),
        After > Before, !,
        improve_until_done(Stage, NewState, Rest),
        append(Step, Rest, Moves).

% --- Stage 5: D turns + swap_yellow_edges, at most twice ---

% finish_edges(State, Moves)
finish_edges(State, Moves) :-
        algorithm(5, swap_yellow_edges, Swap, _),
        edge_plan(Swap, Moves),
        do_moves(Moves, State, NewState),
        stage_goal(5, NewState), !.

% edge_plan(Swap, Moves): candidate move lists, shortest first.
edge_plan(_Swap, Moves) :-
        d_turn(Moves).
edge_plan(Swap, Moves) :-
        d_turn(A), d_turn(B),
        append([A, Swap, B], Moves).
edge_plan(Swap, Moves) :-
        d_turn(A), d_turn(B), d_turn(C),
        append([A, Swap, B, Swap, C], Moves).

% --- Stage 6: the corner cycle from different sides, at most 3 times ---

% finish_corner_spots(State, Moves)
finish_corner_spots(State, Moves) :-
        algorithm(6, corner_cycle, Alg, _),
        corner_plan(Alg, Moves),
        do_moves(Moves, State, NewState),
        stage_goal(6, NewState), !.

% corner_plan(Alg, Moves): 0, 1, 2 or 3 corner cycles, each with any side as front.
corner_plan(_Alg, []).
corner_plan(Alg, Moves) :-
        side(F1), rotate_moves(F1, Alg, Moves).
corner_plan(Alg, Moves) :-
        side(F1), rotate_moves(F1, Alg, M1),
        side(F2), rotate_moves(F2, Alg, M2),
        append(M1, M2, Moves).
corner_plan(Alg, Moves) :-
        side(F1), rotate_moves(F1, Alg, M1),
        side(F2), rotate_moves(F2, Alg, M2),
        side(F3), rotate_moves(F3, Alg, M3),
        append([M1, M2, M3], Moves).

% --- Stage 7: twist one corner at a time (the beginner way) ---

% twist_corners(State, Moves):
%   all 4 yellow corners face down -> turn D until the cube is solved;
%   otherwise turn D to bring a twisted corner to front-left (d1), twist it, repeat.
twist_corners(State, Moves) :-
        yellow_edge_stickers([d1, d3, d7, d9], State, Yellow),
        length(Yellow, 4), !,
        d_turn(Moves),
        do_moves(Moves, State, NewState),
        stage_goal(7, NewState), !.
twist_corners(State, Moves) :-
        d_turn(Setup),
        do_moves(Setup, State, S1),
        not(member(d1-yellow, S1)), !,
        twist_front_left(S1, Twist),
        do_moves(Twist, S1, S2),
        twist_corners(S2, Rest),
        append([Setup, Twist, Rest], Moves).

% twist_front_left(State, Moves): corner_twist twice or four times, until d1 is yellow.
twist_front_left(State, Moves) :-
        algorithm(7, corner_twist, Twist, _),
        member(N, [2, 4]),
        repeat_moves(N, Twist, Moves),
        do_moves(Moves, State, NewState),
        member(d1-yellow, NewState), !.