% verify.pl: checks the LLM's moves and explains what is wrong.
% This is the last file in the chain: loading it loads algorithms.pl, stages.pl and cube.pl.
:- ensure_loaded(algorithms).

% ---------------------------------------------------------------
% Legal moves
% ---------------------------------------------------------------

% legal_move(Move): Move is one of the 18 legal moves.
legal_move(Move) :- move_parts(Move, _Face, _Kind).

% illegal_moves(Moves, Bad): Bad lists the moves that are not legal.
illegal_moves([], []).
illegal_moves([Move | Rest], Bad) :-
        legal_move(Move), !,
        illegal_moves(Rest, Bad).
illegal_moves([Move | Rest], [Move | Bad]) :-
        illegal_moves(Rest, Bad).

% ---------------------------------------------------------------
% Diagnose: say WHAT is wrong (never how to fix it)
% diagnose(Stage, State, Reasons): Reasons is a list of messages about Stage's own goal.
% ---------------------------------------------------------------

diagnose(4, State, [Message]) :- !,
        yellow_cross_case(State, Case),
        yellow_edge_stickers([d2, d4, d6, d8], State, Yellow),
        format(atom(Message),
               'yellow cross case is ~w: yellow edge stickers at ~w, need all of [d2,d4,d6,d8]',
               [Case, Yellow]).
diagnose(6, State, Reasons) :- !,
        stage_pieces(6, Pieces),
        spot_reasons(Pieces, State, Reasons).
diagnose(Stage, State, Reasons) :-              % stages 1, 2, 3, 5, 7
        stage_pieces(Stage, Pieces),
        piece_reasons(Pieces, State, Reasons).

% piece_reasons(Pieces, State, Reasons): one message for each piece that is not solved.
piece_reasons([], _State, []).
piece_reasons([Piece | Rest], State, Reasons) :-
        piece_solved(Piece, State), !,
        piece_reasons(Rest, State, Reasons).
piece_reasons([Piece | Rest], State, [Message | Reasons]) :-
        piece_message(Piece, State, Message),
        piece_reasons(Rest, State, Reasons).

% spot_reasons(Pieces, State, Reasons): like piece_reasons, but twisted pieces are OK (stage 6).
spot_reasons([], _State, []).
spot_reasons([Piece | Rest], State, Reasons) :-
        piece_in_spot(Piece, State), !,
        spot_reasons(Rest, State, Reasons).
spot_reasons([Piece | Rest], State, [Message | Reasons]) :-
        piece_message(Piece, State, Message),
        spot_reasons(Rest, State, Reasons).

% piece_message(Piece, State, Message): a readable sentence about one unsolved piece.
% Positions are listed in the same color order, so the LLM can see the orientation.
piece_message(Piece, State, Message) :-
        piece_in_spot(Piece, State), !,
        home_colors(Piece, Colors),
        piece_name(Colors, Name),
        piece_kind(Piece, Kind),
        format(atom(Message), '~w ~w is in its spot ~w but twisted/flipped', [Name, Kind, Piece]).
piece_message(Piece, State, Message) :-
        home_colors(Piece, Colors),
        piece_name(Colors, Name),
        piece_kind(Piece, Kind),
        find_piece(Colors, State, Location),
        format(atom(Message), '~w ~w should be at ~w but is at ~w', [Name, Kind, Piece, Location]).

% piece_kind(Piece, Kind): edge or corner.
piece_kind([_, _], edge).
piece_kind([_, _, _], corner).


% ---------------------------------------------------------------
% Verify the LLM's moves for one stage
% verify_stage(Stage, Before, Moves, Result)
%   Result = ok                          the stage is finished and earlier stages are intact
%          | progress(Old, New, Reasons) closer to the goal, nothing broken: keep the new state
%          | fail(Reasons)               rejected: keep the old state and send Reasons back
% ---------------------------------------------------------------

verify_stage(_Stage, _Before, Moves, fail([Message])) :-
        illegal_moves(Moves, Bad),
        Bad \== [], !,
        format(atom(Message), 'illegal moves: ~w', [Bad]).
verify_stage(Stage, Before, Moves, Result) :-
        do_moves(Moves, Before, After),
        verdict(Stage, Before, After, Result).

% verdict(Stage, Before, After, Result): the checks run in this order; the first match wins.
% 1. Finished.
verdict(Stage, _Before, After, ok) :-
        stage_goal(Stage, After), !.
% 2. Stage 7 exception: its algorithm breaks the top layers until the very end,
%    so a broken earlier stage is reported as "not finished yet", not as a mistake.
verdict(7, _Before, After, fail([Message | Reasons])) :-
        not(stage_goal(6, After)), !,
        stage_case(7, After, corners_twisted_right(N)),
        format(atom(Message),
        'stage 7 not finished: ~w of 4 yellow corners face down; the top layers are still broken (normal mid-algorithm, they return once every corner is twisted)',
        [N]),
        diagnose(7, After, Reasons).
% 3. Broke an earlier stage.
verdict(Stage, _Before, After, fail([Message | Reasons])) :-
        Earlier is Stage - 1,
        Earlier >= 1,
        not(stage_goal(Earlier, After)), !,
        current_stage(After, Broken),
        stage_name(Broken, Name),
        format(atom(Message), 'your moves broke stage ~w (~w), which was already solved', [Broken, Name]),
        diagnose(Broken, After, Reasons).
% 4. Not finished, but closer than before.
verdict(Stage, Before, After, progress(Old, New, Reasons)) :-
        stage_progress(Stage, Before, Old),
        stage_progress(Stage, After, New),
        New > Old, !,
        diagnose(Stage, After, Reasons).
% 5. No progress.
verdict(Stage, _Before, After, fail([Message | Reasons])) :-
        stage_progress(Stage, After, P),
        format(atom(Message), 'no progress on stage ~w (progress is ~w)', [Stage, P]),
        diagnose(Stage, After, Reasons).