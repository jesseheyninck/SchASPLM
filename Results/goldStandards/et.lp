% Generator

1 { assigned(Exam, Period, Room) : period(Period,_,_,_,_,_), room(Room,_,_) } 1 :- exam(Exam,_,_).


% Hard Constraints

% No student sits more than one examination at the same time.
:- student(Student, Exam1), student(Student, Exam2), assigned(Exam1, Period, _), assigned(Exam2, Period, _), Exam1!= Exam2.


% The number of students taking exams in a room at the same time should not exceed the capacity of the room.
:- assigned(Exam, Period, Room), #count{Student : student(Student, Exam)} > Capacity, room(Room, Capacity, _).


% Period Lengths are not violated.
:- assigned(Exam, Period, Room), period(Period, _, _, Duration, _, _), exam(Exam, ExamDuration, _), ExamDuration > Duration.


% Some exams must be before other exams.
:- assigned(Exam1, Period1, _), assigned(Exam2, Period2, _), order_constraint(Exam1, Exam2), Period1 >= Period2.


% Some exams must be at the same time as other exams.
:- assigned(Exam1, Period1, _), assigned(Exam2, Period2, _), same_time_constraint(Exam1, Exam2), Period1!= Period2.


% Some exams must be at a differen time than other exams.
:- assigned(Exam1, Period, _), assigned(Exam2, Period, _), different_time_constraint(Exam1, Exam2), Exam1!= Exam2.


% Some exams must take place in a room with no other exams.
:- assigned(Exam1, Period, Room), assigned(Exam2, Period, Room), Exam1!= Exam2, own_room_constraint(Exam1).




% Soft Constraints

% Students should not have more than one exam in the same day
same_day(Exam1, Exam2, Student) :- student(Student, Exam1), student(Student, Exam2), assigned(Exam1, Period1, _), assigned(Exam2, Period2, _), period(Period1, Date, _, _, _, _), period(Period2, Date, _, _, _, _), Exam1!= Exam2.
consecutive_exams(Exam1, Exam2, Student) :- same_day(Exam1, Exam2, Student), period(Period1, _, Time1, _, _, _), period(Period2, _, Time2, _, _, _), Time1 + 1 = Time2.
penalty("ConsecutiveExams",consecutive_exams(Exam1, Exam2, Student),7) :- consecuitive_exams(Exam1, Exam2, Student).
penalty("SameDayExams",same_day(Exam1, Exam2, Student),5) :- same_day(Exam1, Exam2, Student), not consecuitive_exams(Exam1, Exam2, Student).


% Exams of different lengths should not be scheduled in the same room in the same period
penalty("DifferentLength", assigned(Exam1, Period, Room), 10) :- 
    assigned(Exam1, Period, Room), 
    assigned(Exam2, Period, Room), 
    exam(Exam1, Duration1, _), 
    exam(Exam2, Duration2, _), 
    Exam1!= Exam2, 
    Duration1!= Duration2.


% Some periods have associated penalties
penalty("PeriodPenalty", assigned(Exam,Period,Room), Penalty) :- 
  assigned(Exam,Period,Room), 
  period(Period,_,_,_,_,Penalty), 
  Penalty > 0.


% Some rooms have associated penalties
penalty("RoomPenalty", assigned(Exam, Period, Room), Penalty) :- 
    assigned(Exam, Period, Room), 
    room(Room, _, Penalty), 
    Penalty > 0.


% Students should not have more than one exam within a spread of 7 periods.
has_exam(Student, Period) :- assigned(Exam, Period, Room), student(Student, Exam).
overlapped_exams(Student, Period1, Period2) :- has_exam(Student, Period1), has_exam(Student, Period2), Period1 < Period2, Period2 - Period1 <= 7.
penalty("ExamSpread",overlapped_exams(Student, Period1, Period2),3) :- overlapped_exams(Student, Period1, Period2).


% An exam that is large should not be scheduled in a period that is late.
penalty("LargeExamInLatePeriod", assigned(Exam,Period,Room), 5) :- 
  assigned(Exam,Period,Room), 
  exam(Exam,_,Is_Large), 
  Is_Large = 1, 
  period(Period,_,_,_,Is_Late,_), 
  Is_Late = 1.




% Objective function
#minimize { Penalty,Reason,SoftConstraint : penalty(SoftConstraint,Reason,Penalty) }.
