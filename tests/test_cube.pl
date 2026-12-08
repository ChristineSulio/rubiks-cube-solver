% test_cube.pl: identity tests for the move model in prolog/cube.pl.
% Run from the tests folder:  swipl test_cube.pl   then   ?- run_tests_cube.
:- ensure_loaded('../prolog/cube').

% returns_to_solved(Moves): doing Moves on a solved cube gives the solved cube again.
returns_to_solved(Moves) :-
        solved(S),
        apply_moves(Moves, S, New), !,
        New == S.

% repeat_list(N, Moves, Repeated): Moves written out N times in a row.
repeat_list(0, _Moves, []).
repeat_list(N, Moves, Repeated) :-
        N > 0,
        N1 is N - 1,
        repeat_list(N1, Moves, Rest),
        append(Moves, Rest, Repeated).

% test(Name, Moves, Expected): Expected is solved or not_solved.
test(each_move_then_prime,
     [u,u_prime, r,r_prime, f,f_prime, d,d_prime, l,l_prime, b,b_prime], solved).
test(each_double_twice,
     [u2,u2, r2,r2, f2,f2, d2,d2, l2,l2, b2,b2], solved).
test(each_move_four_times,
     [u,u,u,u, r,r,r,r, f,f,f,f, d,d,d,d, l,l,l,l, b,b,b,b], solved).
test(scramble_then_reverse,
     [r, u, f_prime, d2, l, b_prime,   b, l_prime, d2, f, u_prime, r_prime], solved).
test(control_r_u_is_not_solved, [r, u], not_solved).

% r_u_rp_up_6: R U R' U' repeated 6 times is solved (a known cube fact).
test(r_u_rp_up_6, Moves, solved) :- repeat_list(6, [r, u, r_prime, u_prime], Moves).
% r_u_105: R U repeated 105 times is solved, but not after 35 (a known cube fact).
test(r_u_105, Moves, solved)     :- repeat_list(105, [r, u], Moves).
test(r_u_35, Moves, not_solved)  :- repeat_list(35, [r, u], Moves).

% result(Moves, Result): solved or not_solved.
result(Moves, solved)     :- returns_to_solved(Moves), !.
result(_Moves, not_solved).

% run_tests_cube: run every test and print PASS or FAIL for each one.
run_tests_cube :-
        test(Name, Moves, Expected),
        result(Moves, Actual),
        pass_or_fail(Expected, Actual, Verdict),
        format('~w: ~w~n', [Verdict, Name]),
        fail.
run_tests_cube.

% pass_or_fail(Expected, Actual, Verdict)
pass_or_fail(Same, Same, 'PASS') :- !.
pass_or_fail(_Expected, _Actual, 'FAIL').