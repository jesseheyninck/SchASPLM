%Generator: assign a match up to some available venues/days.
{assigned(Team1,Team2,Venue,Day): team(Team1), team(Team2), Team1!=Team2}1:- available(Venue,Day).

%% Hard Constraints

% No team plays each other more than once at different gamedays.
:- assigned(Team1, Team2, _, Day1), assigned(Team1, Team2, _, Day2), Day1 != Day2.


% Every team plays every other team at least once.
:- team(Team1), team(Team2), Team1 != Team2, not assigned(Team1, Team2, _, _).


% Soft Constraints

% Teams should play at the same venue as little as possible.
venueUse(Team,Venue,N):- available(Venue,_), team(Team), #count{Day: assigned(Team,_,Venue,Day); Day: assigned(_,Team,Venue,Day)}=N.

#minimize{N: venueUse(Team,Venue,N)}.
