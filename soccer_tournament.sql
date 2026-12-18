-- PitchManager: Soccer Tournament Database
-- SQLite / DB Browser for SQLite | Run in a NEW, empty database.
-- PHASE 2: Data Definition Language
PRAGMA foreign_keys = ON;

CREATE TABLE teams (
    team_id INTEGER NOT NULL PRIMARY KEY,
    team_name VARCHAR(80) NOT NULL UNIQUE,
    city VARCHAR(60) NOT NULL
);

CREATE TABLE players (
    player_id INTEGER NOT NULL PRIMARY KEY,
    team_id INTEGER NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(20) NOT NULL
        CHECK (position IN ('Goalkeeper','Defender','Midfielder','Forward')),
    jersey_number INTEGER NOT NULL CHECK (jersey_number BETWEEN 1 AND 99),
    UNIQUE (team_id, jersey_number),
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE tournaments (
    tournament_id INTEGER NOT NULL PRIMARY KEY,
    tournament_name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL CHECK (end_date >= start_date),
    venue VARCHAR(100) NOT NULL
);

CREATE TABLE registrations (
    tournament_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    registration_date DATE NOT NULL,
    PRIMARY KEY (tournament_id, team_id),
    FOREIGN KEY (tournament_id) REFERENCES tournaments(tournament_id),
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE matches (
    match_id INTEGER NOT NULL PRIMARY KEY,
    tournament_id INTEGER NOT NULL,
    home_team_id INTEGER NOT NULL,
    away_team_id INTEGER NOT NULL,
    match_date DATE NOT NULL,
    home_goals INTEGER NOT NULL CHECK (home_goals >= 0),
    away_goals INTEGER NOT NULL CHECK (away_goals >= 0),
    CHECK (home_team_id <> away_team_id),
    FOREIGN KEY (tournament_id, home_team_id)
        REFERENCES registrations(tournament_id, team_id),
    FOREIGN KEY (tournament_id, away_team_id)
        REFERENCES registrations(tournament_id, team_id)
);

-- PHASE 3: Sample data (fictional)
INSERT INTO teams (team_id, team_name, city) VALUES
(1,'Queens Falcons','Queens'),
(2,'Brooklyn Strikers','Brooklyn'),
(3,'Bronx United','Bronx'),
(4,'Manhattan Lions','Manhattan'),
(5,'Sunnyside FC','Queens');

INSERT INTO players (player_id, team_id, first_name, last_name, position, jersey_number) VALUES
(1,1,'Alex','Rai','Goalkeeper',1),
(2,1,'Daniel','Park','Midfielder',8),
(3,1,'Samir','Thapa','Forward',9),
(4,2,'Mateo','Reyes','Goalkeeper',1),
(5,2,'Jordan','Lee','Defender',4),
(6,2,'Luis','Vega','Forward',10),
(7,3,'Noah','Martin','Goalkeeper',1),
(8,3,'Ethan','Singh','Midfielder',7),
(9,3,'Adam','Diallo','Forward',11),
(10,4,'Omar','Hassan','Goalkeeper',1),
(11,4,'Liam','Chen','Defender',5),
(12,4,'Isaac','Rivera','Forward',9),
(13,5,'Rohan','Gurung','Goalkeeper',1),
(14,5,'David','Kim','Midfielder',6),
(15,5,'Aaron','Shrestha','Forward',10);

INSERT INTO tournaments (tournament_id, tournament_name, start_date, end_date, venue) VALUES
(1,'Queens Winter Cup','2026-12-05','2026-12-13','Queens Community Field'),
(2,'Brooklyn Indoor Cup','2026-12-19','2026-12-20','Brooklyn Sports Hall'),
(3,'Bronx Spring Cup','2027-03-20','2027-03-21','Bronx Community Field'),
(4,'Manhattan Community Cup','2027-04-10','2027-04-11','Manhattan Sports Field'),
(5,'Sunnyside Summer Cup','2027-06-12','2027-06-13','Sunnyside Community Field');

INSERT INTO registrations (tournament_id, team_id, registration_date) VALUES
(1,1,'2026-11-18'),(1,2,'2026-11-19'),
(1,3,'2026-11-20'),(1,4,'2026-11-22'),
(2,2,'2026-12-02'),(2,5,'2026-12-03'),
(3,1,'2026-12-04'),(3,3,'2026-12-04'),
(4,4,'2026-12-05'),(4,2,'2026-12-07'),
(5,1,'2026-12-08'),(5,5,'2026-12-09');

INSERT INTO matches (match_id, tournament_id, home_team_id, away_team_id, match_date, home_goals, away_goals) VALUES
(1,1,1,2,'2026-12-05',3,1),
(2,1,3,4,'2026-12-05',2,2),
(3,1,1,3,'2026-12-09',2,0),
(4,1,2,4,'2026-12-09',1,0),
(5,1,1,4,'2026-12-13',1,1),
(6,1,2,3,'2026-12-13',2,1);

-- QUERY 1: Tournament standings (3 points per win, 1 per draw).
-- Each match becomes one record from each team's perspective.
WITH team_results AS (
    SELECT tournament_id, home_team_id AS team_id,
           home_goals AS goals_for, away_goals AS goals_against
    FROM matches
    UNION ALL
    SELECT tournament_id, away_team_id,
           away_goals, home_goals
    FROM matches
)
SELECT t.team_name,
       COUNT(r.team_id) AS played,
       SUM(CASE WHEN r.goals_for > r.goals_against THEN 1 ELSE 0 END) AS wins,
       SUM(CASE WHEN r.goals_for = r.goals_against THEN 1 ELSE 0 END) AS draws,
       SUM(CASE WHEN r.goals_for < r.goals_against THEN 1 ELSE 0 END) AS losses,
       COALESCE(SUM(r.goals_for - r.goals_against),0) AS goal_difference,
       SUM(CASE WHEN r.goals_for > r.goals_against THEN 3
                WHEN r.goals_for = r.goals_against THEN 1 ELSE 0 END) AS points
FROM registrations reg
JOIN teams t ON t.team_id = reg.team_id
LEFT JOIN team_results r
    ON r.tournament_id = reg.tournament_id AND r.team_id = reg.team_id
WHERE reg.tournament_id = 1
GROUP BY t.team_id, t.team_name
ORDER BY points DESC, goal_difference DESC, t.team_name;

-- QUERY 2: Tournament demand and match activity for planning.
SELECT t.tournament_name,
       COUNT(DISTINCT r.team_id) AS registered_teams,
       COUNT(DISTINCT m.match_id) AS completed_matches
FROM tournaments t
LEFT JOIN registrations r ON r.tournament_id = t.tournament_id
LEFT JOIN matches m ON m.tournament_id = t.tournament_id
GROUP BY t.tournament_id, t.tournament_name
ORDER BY registered_teams DESC, t.tournament_name;

-- QUERY 3: Roster composition for registered teams in the Winter Cup.
SELECT t.team_name,
       COUNT(p.player_id) AS recorded_players,
       SUM(CASE WHEN p.position = 'Goalkeeper' THEN 1 ELSE 0 END) AS goalkeepers,
       SUM(CASE WHEN p.position = 'Defender' THEN 1 ELSE 0 END) AS defenders,
       SUM(CASE WHEN p.position = 'Midfielder' THEN 1 ELSE 0 END) AS midfielders,
       SUM(CASE WHEN p.position = 'Forward' THEN 1 ELSE 0 END) AS forwards
FROM registrations r
JOIN teams t ON t.team_id = r.team_id
LEFT JOIN players p ON p.team_id = t.team_id
WHERE r.tournament_id = 1
GROUP BY t.team_id, t.team_name
ORDER BY recorded_players DESC, t.team_name;
