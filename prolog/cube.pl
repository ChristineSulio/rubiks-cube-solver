% Prolog program for solving the Rubik's cube
% State = list of 54 Position-Color pairs based on docs/sticker-map.md
% Orientation for solved cube is white up, and green on front.

% Faces: u = up, d = down, f = front, b = back, l = left, r = right.
% face_color(Face, Color): the color of each face on a solved cube.
face_color(u, white).
face_color(f, green).
face_color(b, blue).
face_color(l, orange).
face_color(r, red).
face_color(d, yellow).

% solved(State): State is the solved cube, as a list of 54 Position-Color pairs.
% Example: ?- solved(S), member(u1-C, S).
solved([u1-white, u2-white, u3-white, u4-white, u5-white, u6-white, u7-white, u8-white, u9-white,
        f1-green, f2-green, f3-green, f4-green, f5-green, f6-green, f7-green, f8-green, f9-green,
        b1-blue, b2-blue, b3-blue, b4-blue, b5-blue, b6-blue, b7-blue, b8-blue, b9-blue,
        l1-orange, l2-orange, l3-orange, l4-orange, l5-orange, l6-orange, l7-orange, l8-orange, l9-orange,
        r1-red, r2-red, r3-red, r4-red, r5-red, r6-red, r7-red, r8-red, r9-red,
        d1-yellow, d2-yellow, d3-yellow, d4-yellow, d5-yellow, d6-yellow, d7-yellow, d8-yellow, d9-yellow]).

% Move: Each quarter turn (90 degrees) clockwise as a list of position cycles.
% move_cycles(Move, Cycles): Cycles is the list of position cycles for Move.
% A cycle [f1, l1, b1, r1] means the color at front f1 goes to left l1, l1 to b1, b1 to r1, and r1 back to f1.

% U: Up face clockwise quarter turn (90 degrees) as seen from above.
move_cycles(u, [[u1, u3, u9, u7], % U face corners
                [u2, u6, u8, u4], % U face edges
                [f1, l1, b1, r1], % Strips: left spot
                [f2, l2, b2, r2], % Strips: middle spot
                [f3, l3, b3, r3]]). % Strips: right spot

% R: Right face clockwise quarter turn (90 degrees) as seen from the right.
move_cycles(r, [[r1, r3, r9, r7], % R face corners
                [r2, r6, r8, r4], % R face edges
                [f3, u3, b7, d3], % Column: top piece
                [f6, u6, b4, d6], % Column: middle piece
                [f9, u9, b1, d9]]). % Column: bottom piece

% F: Front face clockwise quarter turn (90 degrees) as seen from the front.
move_cycles(f, [[f1, f3, f9, f7], % F face corners
                [f2, f6, f8, f4], % F face edges
                [u7, r1, d3, l9], % Strip: left piece
                [u8, r4, d2, l6], % Strip: middle piece
                [u9, r7, d1, l3]]). % Strip: right piece

% D: Down face clockwise quarter turn (90 degrees) as seen from below.
move_cycles(d, [[d1, d3, d9, d7], % D face corners
                [d2, d6, d8, d4], % D face edges
                [f7, r7, b7, l7], % Strip: left piece of each bottom row
                [f8, r8, b8, l8], % Strip: middle piece
                [f9, r9, b9, l9]]). % Strip: right piece

% L: Left face clockwise quarter turn (90 degrees) as seen from the left.
move_cycles(l, [[l1, l3, l9, l7], % L face corners
                [l2, l6, l8, l4], % L face edges
                [f1, d1, b9, u1], % Column: top piece
                [f4, d4, b6, u4], % Column: middle piece
                [f7, d7, b3, u7]]). % Column: bottom piece

% B: Back face clockwise quarter turn (90 degrees) as seen from behind.
move_cycles(b, [[b1, b3, b9, b7], % B face corners
                [b2, b6, b8, b4], % B face edges
                [u3, l1, d7, r9], % Strip: first piece
                [u2, l4, d8, r6], % Strip: middle piece
                [u1, l7, d9, r3]]). % Strip: last piece

% prime(Move, PrimeName): PrimeName is the counterclockwise version of Move.
prime(u, u_prime).
prime(r, r_prime).
prime(f, f_prime).
prime(d, d_prime).
prime(l, l_prime).
prime(b, b_prime).

% double(Move, DoubleName): DoubleName is the half-turn version of Move.
double(u, u2).
double(r, r2).
double(f, f2).
double(d, d2).
double(l, l2).
double(b, b2).

% Steps of a cycle: which position moves to which.
% cycle_step(From, To, Cycle): in Cycle, the color at the From position moves to To position.
cycle_step(P1, P2, [P1, P2, _, _]).
cycle_step(P2, P3, [_, P2, P3, _]).
cycle_step(P3, P4, [_, _, P3, P4]).
cycle_step(P4, P1, [P1, _, _, P4]).

% color_source(Position, Cycles, From): under Cycles, the color at From moves to Position.
% Position: the position you\'re asking about
% Cycles: the list of cycles to search
% From: the answer (where the color comes from)
color_source(Position, Cycles, From) :- 
        member(Cycle, Cycles), 
        cycle_step(From, Position, Cycle).

% new_color(Position, Cycles, OldState, Color): after the move given by Cycles, Position has Color.

% Position moves and color needs to be updated.
new_color(Position, Cycles, OldState, Color) :-
        color_source(Position, Cycles, From), !,
        member(From-Color, OldState).

% Position does not move and color stays the same.
% Only apply this clause when the position does not move.
% Uses not (negation as failure) to check that no cycle moves the position.
new_color(Position, Cycles, OldState, Color) :- 
        member(Position-Color, OldState),
        not(color_source(Position, Cycles, _From)).

% Recursive predicate to get new color for entire cube (54 positions) after a move
% new_state(Positions, Cycles, OldState, NewState):
%   NewState is the list of new pairs for Positions after the move given by Cycles.

% Base case clause
new_state([], _Cycles, _OldState, []).

% Recursive clause
new_state([Position-_OldColor | Rest], Cycles, OldState, [Position-NewColor | NewRest]) :-
        new_color(Position, Cycles, OldState, NewColor),
        new_state(Rest, Cycles, OldState, NewRest).

% apply_move(Move, State, NewState): NewState is State after doing Move.
% Move can be any of the 18 legal moves (clockwise, prime, or double).
% Clockwise move: apply its cycles directly.
apply_move(Move, State, NewState) :-
        move_cycles(Move, Cycles),
        new_state(State, Cycles, State, NewState). % first State is to walk through, second State is for lookups

% Prime move (counterclockwise): same as 3 clockwise turns of the matching Move.
apply_move(PrimeMove, State, NewState) :-
        prime(Move, PrimeMove),
        apply_move(Move, State, S1),
        apply_move(Move, S1, S2),
        apply_move(Move, S2, NewState).

% Double move (half turn): same as 2 clockwise turns of the matching Move.
apply_move(DoubleMove, State, NewState) :-
        double(Move, DoubleMove),
        apply_move(Move, State, S1),
        apply_move(Move, S1, NewState).

% Applies a list of moves called Moves.
% apply_moves(Moves, State, NewState): NewState is State after doing every move in Moves, in order.
% Base case: no moves left, so nothing changes. State stays the same.
apply_moves([], State, State).

% Recursive case: do the first move, then do the rest of the moves starting from the new state.
apply_moves([Move | Rest], State, NewState) :-
        apply_move(Move, State, S1),
        apply_moves(Rest, S1, NewState).