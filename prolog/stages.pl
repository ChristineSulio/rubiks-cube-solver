% stages.pl: the 7 stage goals of the beginner (layer-by-layer) method.
% The cube is always held white up, green front (same as cube.pl).
% Because white stays on top, the yellow layer is solved on the D (bottom) face.
:- ensure_loaded(cube).

% ---------------------------------------------------------------
% Pieces
% A piece is written as the list of its sticker positions.
% Edges have 2 stickers, corners have 3.
% ---------------------------------------------------------------

% edge(Positions): the 12 edge pieces.
edge([u8, f2]).  edge([u6, r2]).  edge([u2, b2]).  edge([u4, l2]).   % top layer
edge([f6, r4]).  edge([r6, b4]).  edge([b6, l4]).  edge([l6, f4]).   % middle layer
edge([d2, f8]).  edge([d6, r8]).  edge([d8, b8]).  edge([d4, l8]).   % bottom layer

% corner(Positions): the 8 corner pieces.
corner([u9, f3, r1]).  corner([u3, r3, b1]).  corner([u1, b3, l1]).  corner([u7, l3, f1]).  % top layer
corner([d3, f9, r7]).  corner([d9, r9, b7]).  corner([d7, b9, l7]).  corner([d1, l9, f7]).  % bottom layer

% piece(Positions): any edge or corner.
piece(P) :- edge(P).
piece(P) :- corner(P).

% ---------------------------------------------------------------
% Reading colors
% ---------------------------------------------------------------

% colors_at(Positions, State, Colors): Colors are the colors at Positions, in the same order.
colors_at([], _State, []).
colors_at([Position | Rest], State, [Color | Colors]) :-
        member(Position-Color, State),
        colors_at(Rest, State, Colors).

% home_colors(Positions, Colors): the colors Positions have on a solved cube.
home_colors(Positions, Colors) :-
        solved(Solved),
        colors_at(Positions, Solved, Colors).

% piece_solved(Piece, State): every sticker of Piece has its solved color
% (right spot AND right orientation).
piece_solved(Piece, State) :-
        home_colors(Piece, Colors),
        colors_at(Piece, State, Colors).

% piece_in_spot(Piece, State): the right piece is in this spot, but it may be swapped (edge and/or corner)
% permutation/2 is a built-in: the two lists have the same items in any order.
piece_in_spot(Piece, State) :-
        home_colors(Piece, Home),
        colors_at(Piece, State, Colors),
        permutation(Colors, Home).

% all_solved(Pieces, State): every piece in the list is solved.
all_solved([], _State).
all_solved([Piece | Rest], State) :-
        piece_solved(Piece, State),
        all_solved(Rest, State).

% all_in_spot(Pieces, State): every piece in the list is in its spot (swaps allowed).
all_in_spot([], _State).
all_in_spot([Piece | Rest], State) :-
        piece_in_spot(Piece, State),
        all_in_spot(Rest, State).

% find_piece(Colors, State, Location): the piece with these Colors is at Location.
% Location lists the positions in the same order as Colors, so it also shows the orientation.
% Example: solved(S), apply_move(f, S, S1), find_piece([white, green], S1, L).   gives L = [r4, f6]
find_piece(Colors, State, Location) :-
        piece(Positions),
        permutation(Positions, Location),
        colors_at(Location, State, Colors), !.

% ---------------------------------------------------------------
% What each stage must solve
% ---------------------------------------------------------------

% stage_name(Stage, Name)
stage_name(1, 'white cross').
stage_name(2, 'white corners').
stage_name(3, 'middle layer edges').
stage_name(4, 'yellow cross').
stage_name(5, 'yellow edges in place').
stage_name(6, 'yellow corners in place').
stage_name(7, 'yellow corners solved (cube solved)').

% stage_description(Stage, Text): the goal in plain English (used to prompt the LLM).
stage_description(1, 'Make a white cross on the U face: the 4 white edges on U, each with its other color matching the center of its side face.').
stage_description(2, 'Keep the white cross and put the 4 white corners in place, so the whole U face is white and the top row of each side matches its center.').
stage_description(3, 'Keep the white layer and put the 4 middle-layer edges (no white, no yellow) in place, so the top two layers are solved.').
stage_description(4, 'Keep the top two layers and make a yellow cross on the D (bottom) face. Only the 4 edge stickers d2, d4, d6, d8 must be yellow; corners do not matter yet.').
stage_description(5, 'Keep everything above and turn the yellow edges so each one''s side color matches its side center (f8 green, r8 red, b8 blue, l8 orange).').
stage_description(6, 'Keep everything above and move each yellow corner into its correct spot. Corners may still be twisted.').
stage_description(7, 'Twist the yellow corners so the whole cube is solved. The top layers break in the middle of the algorithm and come back at the end.').

% stage_pieces(Stage, Pieces): the pieces a stage has to solve.
stage_pieces(1, [[u8, f2], [u6, r2], [u2, b2], [u4, l2]]).                      % white edges
stage_pieces(2, [[u9, f3, r1], [u3, r3, b1], [u1, b3, l1], [u7, l3, f1]]).      % white corners
stage_pieces(3, [[f6, r4], [r6, b4], [b6, l4], [l6, f4]]).                      % middle edges
stage_pieces(4, [[d2, f8], [d6, r8], [d8, b8], [d4, l8]]).                      % yellow edges (only the yellow side matters)
stage_pieces(5, [[d2, f8], [d6, r8], [d8, b8], [d4, l8]]).                      % yellow edges (both sides)
stage_pieces(6, [[d3, f9, r7], [d9, r9, b7], [d7, b9, l7], [d1, l9, f7]]).      % yellow corners
stage_pieces(7, [[d3, f9, r7], [d9, r9, b7], [d7, b9, l7], [d1, l9, f7]]).      % yellow corners

% stage_own_goal(Stage, State): the stage's own condition, ignoring earlier stages.
stage_own_goal(1, State) :- stage_pieces(1, Pieces), all_solved(Pieces, State).
stage_own_goal(2, State) :- stage_pieces(2, Pieces), all_solved(Pieces, State).
stage_own_goal(3, State) :- stage_pieces(3, Pieces), all_solved(Pieces, State).
stage_own_goal(4, State) :- yellow_cross_case(State, cross).
stage_own_goal(5, State) :- stage_pieces(5, Pieces), all_solved(Pieces, State).
stage_own_goal(6, State) :- stage_pieces(6, Pieces), all_in_spot(Pieces, State).
stage_own_goal(7, State) :- stage_pieces(7, Pieces), all_solved(Pieces, State).

% stage_goal(Stage, State): Stage is finished AND all earlier stages are still finished (cumulative).
stage_goal(1, State) :-
        stage_own_goal(1, State).
stage_goal(Stage, State) :-
        Stage > 1,
        stage_own_goal(Stage, State),
        Earlier is Stage - 1,
        stage_goal(Earlier, State).

% current_stage(State, Stage): the first stage that is not finished yet, or done if the cube is solved.
current_stage(State, Stage) :-
        member(Stage, [1, 2, 3, 4, 5, 6, 7]),
        not(stage_own_goal(Stage, State)), !.
current_stage(_State, done).

% ---------------------------------------------------------------
% Yellow cross cases (stage 4)
% ---------------------------------------------------------------

% yellow_edge_stickers(Positions, State, Yellow): Yellow is the list of Positions that are yellow.
yellow_edge_stickers([], _State, []).
yellow_edge_stickers([P | Rest], State, [P | Yellow]) :-
        member(P-yellow, State), !,
        yellow_edge_stickers(Rest, State, Yellow).
yellow_edge_stickers([_P | Rest], State, Yellow) :-
        yellow_edge_stickers(Rest, State, Yellow).

% yellow_cross_case(State, Case): Case is dot, l_shape, line or cross.
yellow_cross_case(State, Case) :-
        yellow_edge_stickers([d2, d4, d6, d8], State, Yellow),
        cross_shape(Yellow, Case).

% cross_shape(YellowPositions, Case): which shape the yellow edge stickers make on D.
cross_shape([], dot).
cross_shape([_], other).                     % 1 or 3 yellow edges: only happens when the top two layers are broken
cross_shape([d2, d8], line) :- !.            % front and back: opposite each other
cross_shape([d4, d6], line) :- !.            % left and right: opposite each other
cross_shape([_, _], l_shape).                % any other pair is next to each other
cross_shape([_, _, _], other).
cross_shape([_, _, _, _], cross).

% ---------------------------------------------------------------
% Progress inside a stage (used to accept partial progress)
% ---------------------------------------------------------------

% count_solved(Pieces, State, N): N pieces in the list are solved.
count_solved([], _State, 0).
count_solved([Piece | Rest], State, N) :-
        piece_solved(Piece, State), !,
        count_solved(Rest, State, N0),
        N is N0 + 1.
count_solved([_Piece | Rest], State, N) :-
        count_solved(Rest, State, N).

% count_in_spot(Pieces, State, N): N pieces in the list are in their spot (flips/twists allowed).
count_in_spot([], _State, 0).
count_in_spot([Piece | Rest], State, N) :-
        piece_in_spot(Piece, State), !,
        count_in_spot(Rest, State, N0),
        N is N0 + 1.
count_in_spot([_Piece | Rest], State, N) :-
        count_in_spot(Rest, State, N).

% case_rank(Case, Rank): yellow cross cases from worst to best.
case_rank(other, 0).
case_rank(dot, 0).
case_rank(l_shape, 1).
case_rank(line, 1).
case_rank(cross, 2).

% stage_progress(Stage, State, Progress): a number; bigger means closer to finishing the stage.
stage_progress(4, State, Progress) :- !,
        yellow_cross_case(State, Case),
        case_rank(Case, Progress).
stage_progress(6, State, Progress) :- !,
        stage_pieces(6, Pieces),
        count_in_spot(Pieces, State, Progress).
stage_progress(Stage, State, Progress) :-      % stages 1, 2, 3, 5, 7: count solved pieces
        stage_pieces(Stage, Pieces),
        count_solved(Pieces, State, Progress).

% ---------------------------------------------------------------
% Helper for the other files
% ---------------------------------------------------------------

% do_moves(Moves, State, NewState): like apply_moves, but gives only one answer.
% The cut stops Prolog from retrying apply_moves when a later goal fails (faster searching).
do_moves(Moves, State, NewState) :-
        apply_moves(Moves, State, NewState), !.