# PitchManager - Soccer Tournament Manager

A relational backend for a fictional community soccer tournament application, designed for Python and SQLite.

## App concept

Organizers can maintain teams and partial player rosters, register teams for tournaments, record completed matches, calculate standings, and understand tournament demand. The project covers the database backend, not a complete user interface. All sample names, teams, venues and scores are fictional.

## Schema

| Table | Purpose | Sample rows |
|---|---|---:|
| teams | Team details | 5 |
| players | Players and their current team | 15 |
| tournaments | Tournament dates and venue | 5 |
| registrations | Junction table for tournament-team participation | 12 |
| matches | Completed games and scores | 6 |

**Relationships:** teams 1:N players. Teams M:N tournaments via registrations. Each match references a home registration and an away registration through composite foreign keys. This prevents a team from playing in a tournament it did not enter.

**Normalization:** 1NF: all field values are atomic; no repeated columns or lists. 2NF: registration_date depends on both tournament_id and team_id, the complete composite key. Other tables have single-column primary keys. 3NF: team details appear only in teams; tournament details appear only in tournaments; every non-key attribute depends on a candidate key, not another non-key attribute. Standings and roster totals are calculated instead of stored.

**Scope:** each player belongs to one current team; rosters are partial sample records, not historical match lineups. Only completed matches are stored. Tournament dates and registration timing are managed by the application; DDL checks start/end ordering, scores, opponents, and foreign keys.

## Run in DB Browser for SQLite

1. Open DB Browser for SQLite and choose New Database. Save as pitchmanager.db.
2. If the Create Table dialog appears, cancel it.
3. Open Execute SQL and select the Open SQL File button, then open soccer_tournament.sql.
4. Click Run All, then Write Changes. The script is designed for a new, empty database.
5. Highlight just one query (from WITH or SELECT through the terminating semicolon) and click Execute SQL to display results. Repeat for the other queries.

## Analytical queries and expected results

1. **Winter Cup standings.** Queens Falcons lead with 7 points and +4 goal difference, followed by Brooklyn Strikers (6 points), Manhattan Lions (2), Bronx United (1). A CTE with UNION ALL converts each match to a record for each team, then JOIN, CASE and SUM calculate performance.
2. **Tournament demand.** The Winter Cup has 4 teams and 6 completed matches. Each other tournament has 2 registered teams and no completed matches. COUNT(DISTINCT ...) avoids duplicate counting when combining registrations and games.
3. **Roster composition.** Each Winter Cup team has 3 sample player records, including 1 goalkeeper and 1 forward. Queens and Bronx have a midfielder; Brooklyn and Manhattan have a defender. The roster query helps organizers check recorded position coverage, not complete team eligibility.

## DBML canvas

Open https://dbdiagram.io and create a new diagram. Paste the entire soccer_tournament.dbml file in the DBML editor. Arrange tables as wanted and use Export to PDF if the course requires an actual visual-canvas export. The supplied PDF is a matching rendered ERD, independently drawn from the schema.

## GitHub and submission

Create a new PUBLIC repository in your own GitHub account, e.g. pitchmanager-soccer-database. Upload the DBML, SQL, ERD PDF, and this README. Optionally include the presentation. Commit changes. Copy the actual public repository URL into your assignment submission. Verify it is visible without logging in. Upload the required files in the course portal, then click Submit.

## Five-minute presentation plan

- 0:00-0:40: Introduce PitchManager and why you chose soccer.
- 0:40-1:40: Open the ERD. Explain the five tables and the registrations junction table.
- 1:40-2:15: Explain 3NF, primary keys, composite foreign keys, and NOT NULL constraints.
- 2:15-3:20: Demonstrate Query 1. Explain wins, draws, losses, points and goal difference.
- 3:20-4:10: Demonstrate Query 2. Compare tournament demand.
- 4:10-4:45: Demonstrate Query 3. Explain roster counts and positions.
- 4:45-5:00: Conclude that the database provides a structured backend for a future Python app.

Practice running each SELECT before presenting. Review the SQL and be prepared to explain why the junction table is necessary.
