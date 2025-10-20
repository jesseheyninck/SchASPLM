day(1..365).
nurse(1..41).
shift_type(morning, 7).
shift_type(afternoon, 7).
shift_type(night, 10).
shift_type(rest, 0).
shift_type(special_rest, 0).
shift_type(vacation, 0).
nurse_requirement(morning, 6, 9).
nurse_requirement(afternoon, 6, 9).
nurse_requirement(night, 4, 7).
shift_requirement(morning, 74, 82, 78).
shift_requirement(afternoon, 74, 82, 78).
shift_requirement(night, 58, 61, 60).
work_requirement(1687, 1692).


% Generator
{ assigned(Nurse, Shift, Day) : shift_type(Shift,_)}=1 :- nurse(Nurse), day(Day).


% Hard Constraints


% Limits to nurses that must be present for each shift.
:- day(D), #count{N : assigned(N,X,D)} > Max, nurse_requirement(X,Min,Max).
:- day(D), #count{N : assigned(N,X,D)} < Min, nurse_requirement(X,Min,Max).


% Each nurse works at least Min and at most Max hours per year.
:- nurse(N), #sum{H,D : assigned(N,X,D), shift_type(X,H)} > Max, work_requirement(Min,Max).
:- nurse(N), #sum{H,D : assigned(N,X,D), shift_type(X,H)} < Min, work_requirement(Min,Max).


% Nurses are legally guaranteed 30 days of vacation.
vacation_count(Count, Nurse) :- nurse(Nurse), #count{Day : assigned(Nurse, vacation, Day)} = Count.
:- vacation_count(Count, Nurse), Count != 30.


% If a nurse works a night shift, they can not work a morning or afternoon shift the next day
:- assigned(Nurse, night, Day), assigned(Nurse, morning, Day+1).
:- assigned(Nurse, night, Day), assigned(Nurse, afternoon, Day+1).


% If a nurse works an afternoon shift, they cannot work a morning shift the next day.
:- assigned(Nurse, afternoon, Day), assigned(Nurse, morning, Day+1).


% % Each nurse has at least two ordinary rest days for every window of fourteen days
% count(Count, Nurse, Start) :- day(Start), day(End), Start < End, End - Start = 13, nurse(Nurse), #count{D : day(D), Start <= D, D <= End, assigned(Nurse, rest, D)} = Count. 
% :- count(Count, Nurse, Start), Count < 2.


% Nurses working on two consecutive nights deserve one special_rest day in addition to the ordinary rest days
:- assigned(Nurse, night, Day), assigned(Nurse, night, Day+1), not assigned(Nurse, special_rest, Day+2).


% The total number of hours worked by each nurse must be between the specified minimum and maximum
totalhours(TotalHours, Nurse) :- nurse(Nurse), #sum{Hours, Day: assigned(Nurse, Shift, Day), shift_type(Shift, Hours)} = TotalHours.
:- totalhours(TotalHours, Nurse), work_requirement(Min, Max), TotalHours < Min.
:- totalhours(TotalHours, Nurse), work_requirement(Min, Max), TotalHours > Max.




% Soft Constraints

% Nurses work the preferred number of shifts for each shift type
assigned_count(Count, Nurse, Shift) :- nurse(Nurse), shift_type(Shift,_), #count{Day : assigned(Nurse, Shift, Day)} = Count.
penalty(ShiftCount,assigned_count(Count, Nurse, Shift), Count-Preferred*1) :- assigned_count(Count, Nurse, Shift), shift_requirement(Nurse, Shift, _, _, Preferred), Count > Preferred.
penalty(ShiftCount,assigned_count(Count, Nurse, Shift), Preferred-Count*1) :- assigned_count(Count, Nurse, Shift), shift_requirement(Nurse, Shift, _, _, Preferred), Count < Preferred.


% Objective function
#minimize { Penalty,Reason,SoftConstraint : penalty(SoftConstraint,Reason,Penalty) }.
