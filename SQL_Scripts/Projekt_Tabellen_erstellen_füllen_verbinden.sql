-- ###############################################################
-- ################## SQL Abschlussprojekt #######################
-- ###############################################################

-- TABELLEN erstellen und füllen!!
------------------------------------------------------------------

-- TABELLE achievements

DROP TABLE IF EXISTS achievements;
------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS achievements
	(
		achievementid	TEXT PRIMARY KEY,
		gameid			INT,
		title			TEXT,
		description		TEXT
	)
;

-- Validieren:
SELECT * FROM achievements;

-- ###############################################################

-- TABELLE friends

DROP TABLE IF EXISTS friends;
------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS friends
	(
		playerid	BIGINT,
		friends		TEXT
	)
;

-- Validieren:
SELECT COUNT(*) FROM friends;

SELECT * 
FROM friends LIMIT 100000;

-- ######################################################################

-- TABELLE games 
DROP TABLE IF EXISTS games;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS games
	(
		gameid					BIGINT PRIMARY KEY,
		title					TEXT,
		developers				TEXT,
		publishers				TEXT,
		genres					TEXT,
		supported_languages		TEXT,
		release_date			DATE
	)
;

-- Validieren:
SELECT * FROM games;

-- ######################################################################

-- TABELLE history
DROP TABLE IF EXISTS history;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS history
	(
		playerid			BIGINT ,
		achievementid		TEXT,
		date_acquired		TIMESTAMP
	)
;


-- Validieren:
SELECT * FROM history;

-- ######################################################################

-- TABELLE players
DROP TABLE IF EXISTS players;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS players
	(
		playerid		BIGINT PRIMARY KEY,
		country			VARCHAR(100),
		created			TIMESTAMP
	)
;


-- Validieren:
SELECT * FROM players;

-- ######################################################################

-- TABELLE prices
DROP TABLE IF EXISTS prices;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS prices
	(
		gameid				BIGINT,
		usd					DECIMAL,
		eur					DECIMAL,
		gbp					DECIMAL,
		jpy					DECIMAL,
		rub					DECIMAL,
		date_acquired		DATE
	)
;

-- Validieren:
SELECT * FROM prices;


-- ######################################################################

-- TABELLE private_steamids
DROP TABLE IF EXISTS private_steamids;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS private_steamids
	(
		playerid				BIGINT
	)
;

-- Validieren:
SELECT * FROM private_steamids;



-- ######################################################################

-- TABELLE private_steamids
DROP TABLE IF EXISTS private_steamids;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS private_steamids
	(
		playerid				BIGINT
	)
;

-- Validieren:
SELECT * FROM private_steamids;



-- ######################################################################

-- TABELLE purchased_games
DROP TABLE IF EXISTS purchased_games;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS purchased_games
	(
		playerid				BIGINT,
		library					TEXT []
	)
;

-- Validieren:
SELECT * FROM purchased_games;


-- ######################################################################

-- TABELLE reviews
DROP TABLE IF EXISTS reviews;
-------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS reviews
	(
		reviewid			INT PRIMARY KEY,
		playerid			BIGINT,
		gameid				BIGINT,
		review				TEXT,
		helpful				INT,
		funny				TEXT,
		awards				TEXT,
		posted				DATE
	)
;

-- Validieren:
SELECT * FROM reviews;