%%%%% Generator
N_lectures { assigned(Course, Room, Day, Period) : room(Room,_), day(Day), period(Period) } N_lectures :- course(Course,_,N_lectures,_,_).

%%%%% Hard Constraints
% 1
% All lectures for a course must be scheduled to distinct periods.
:- assigned(Course, Room1, Day, Period), assigned(Course, Room2, Day, Period), Room1 != Room2.

% 2
% Lectures taught by the same teacher must be scheduled to distinct periods.
:- assigned(Course1, _, Day, Period), assigned(Course2, _, Day, Period), course(Course1, Teacher, _, _, _), course(Course2, Teacher, _, _, _), Course1 != Course2.

% Lectures from the same curriculum must be scheduled to distinct periods.
:- assigned(Course1, _, Day, Period), assigned(Course2, _, Day, Period), curriculum(Curriculum, Course1), curriculum(Curriculum, Course2), Course1 != Course2.

% 3
% Only one lecture can be scheduled in a room at a time.
:- assigned(Course1, Room, Day, Period), assigned(Course2, Room, Day, Period), Course1 != Course2.

% 4
% Lectures can not be booked in a period where the teacher is unavailable.
:- assigned(Course,_,Day,Period), unavailability_constraint(Course,Day,Period).


%%%%% Soft Constraints
% 1
% Number of students in a course should be less than or equal to the capacity of the room
penalty("RoomCapacity",assigned(Course,Room,Day,Period),(N_students-Cap)*1) :- assigned(Course,Room,Day,Period), course(Course,_,_,_,N_students), room(Room,Cap), N_students > Cap.

% 2
% Lectures of a course should be scheduled over a minimum number of days
working_day(Course,Day) :- assigned(Course,_,Day,Period).
penalty("MinWorkingDays",course(Course,N_days,N),(N_days-N)*5) :- course(Course,_,_,N_days,_), N = { working_day(Course,Day) }, N < N_days.

% 3
% Lectures in a curriculum should be in adjacent periods.
scheduled_curricula(Curriculum,Day,Period) :- assigned(Course,_,Day,Period), curriculum(Curriculum,Course).
penalty("IsolatedLectures",isolated_lectures(Curriculum,Day,Period),2) :- scheduled_curricula(Curriculum,Day,Period), not scheduled_curricula(Curriculum,Day,Period-1), not scheduled_curricula(Curriculum,Day,Period+1).

% 4
% All lectures of a course should be held in the same room
using_room(Course,Room) :- assigned(Course,Room,Day,Period).
penalty("RoomStability",using_room(Course,N),(N-1)*1) :- course(Course,_,_,_,_), N = { using_room(Course,R) }, N > 1.

% Objective function
#minimize { Penalty,Reason,SoftConstraint : penalty(SoftConstraint,Reason,Penalty) }.

#show assigned/4.