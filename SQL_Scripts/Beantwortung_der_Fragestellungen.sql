

/*
		antworte anhand der Datenbank folgende Fragestellungen:
		1. Welche Tabellen enthält der Datensatz?
		Für jede Tabelle dokumentiere:
		• Primärschlüssel
		• Fremdschlüssel
		• kurze inhaltliche Beschreibung
		2. Erstelle ein ER-Diagramm, das die Beziehungen zwischen den Tabellen darstellt.
		3. Wie viele Spielerprofile enthält der Datensatz insgesamt?
		4. Wie verteilen sich die Spieler auf die Plattformen (z. B. Steam, PlayStation, Xbox)?	
		5. Welche Spiele oder Titel werden am häufigsten über alle Plattformen gespielt?
		6. Wie unterscheiden sich die durchschnittlichen Spielzeiten pro Spieler zwischen
		den Plattformen?
		7. Untersuche die Genre-Beliebtheit:
		• Welche Genres werden am häufigsten gespielt?
		• Welche Genres zeigen im Durchschnitt die längsten Spielzeiten?
		8. Analysiere plattformübergreifende Unterschiede:
		• Spielen Steam-User andere Titel als PlayStation- oder Xbox-User?
		• Gibt es Titel, die nur auf einer Plattform dominieren?
		9. Finde heraus, welche Spieler die höchsten kumulierten Spielzeiten erzielen –
		nach Plattform geordnet.
		10. Gibt es Zusammenhänge zwischen Spielzeit und anderen Attributen (z. B. Genre,
		Bewertung, Kaufdatum)?
		11. Identifiziere mindestens 3 zusätzliche selbst gewählte interessante
		Fragestellungen (z. B. Unterschiede in Spielverhalten nach Genre,
		Spielzeit-Cluster, Plattform-Kombinationen) und beantworte sie.
		(Optional: Erstelle Views, die für typische Auswertungen sinnvoll sind, z. B.
		„Top-10-Spiele nach Spielzeit“, „Spielzeiten je Plattform“,
		„Genre-Beliebtheitsranking“.)
*/
/*
		1. Welche Tabellen enthält der Datensatz?
		Für jede Tabelle dokumentiere:
		• Primärschlüssel
		• Fremdschlüssel
		• kurze inhaltliche Beschreibung


• kurze inhaltliche Beschreibung 
			- lässt sich bei uns durch tabellennamen eigentlich von selbst Beschreiben  :)
			- vielleicht History: Beschreibt das freischalten von Erfolgen pro Spieler und wann dieser sie freigeschalten hat
			- achivments: Zeigt Erfolge in Spielen an, die man erreicht hat
 
===============================================================
-- PLAYSTATION												  |	
	-- Tabellen:											  |
			-- games										  |
				-- PRIMARY KEY: gameid						  |	 
				-- FOREIGN KEY: -							  |
			-- prices										  |
				-- PRIMARY KEY: gameid, date_acquired		  |	
				-- FOREIGN KEY: -							  |
			-- purchased_games								  |	
				-- PRIMARY KEY: playerid					  |	
				-- FOREIGN KEY: -							  |
			-- players										  |
				-- PRIMARY KEY: playerid					  |	
				-- FOREIGN KEY: -							  |
			-- achievments									  | 
				-- PRIMARY KEY: achievmentid				  |
				-- FOREIGN KEY: gameid						  |	
			-- history										  |	
				-- PRIMARY KEY: gameid, achievmentid		  |	
				-- FOREIGN KEY: -							  |							
===============================================================
-- STEAM													  |
	-- Tabellen:										      |
			-- games										  |
				-- PRIMARY KEY: game_id						  |
				-- FOREIGN KEY: -							  |
			-- prices										  |
				-- PRIMARY KEY: game_id, date_acquired		  |
				-- FOREIGN KEY: -							  |
			-- purchased_games								  |
				-- PRIMARY KEY: player_id					  |
				-- FOREIGN KEY: -							  |
			-- players										  |
				-- PRIMARY KEY: player_id					  |
				-- FOREIGN KEY: -							  |
			-- achievments-									  |
				-- PRIMARY KEY: achievmentsid				  |
				-- FOREIGN KEY: player_id					  |
			-- history										  |
				-- PRIMARY KEY: player_id, achievmentid		  |
				-- FOREIGN KEY: -							  |
			-- reviews										  |
				-- PRIMARY KEY: review_id					  |
				-- FOREIGN KEY: player_id, game_id			  |
			-- friends										  |
				-- PRIMARY KEY: player_id					  |
				-- FOREIGN KEY: -							  |
			-- private_steamids								  |
				-- PRIMARY KEY: player_id					  |
				-- FOREIGN KEY: -							  |
===============================================================
-- XBOX														  |
	-- Tabellen:											  |
			-- games										  |
				-- PRIMARY KEY: gameid						  |
				-- FOREIGN KEY: -							  |
			-- prices										  |
				-- PRIMARY KEY: gameid, date_acquired		  |
				-- FOREIGN KEY: -							  |
			-- purchased_games								  |
				-- PRIMARY KEY: playerid					  |
				-- FOREIGN KEY: -							  |
			-- players										  |
				-- PRIMARY KEY: playerid					  |
				-- FOREIGN KEY: -							  |
			-- achievments									  |
				-- PRIMARY KEY: achievmentid				  |
				-- FOREIGN KEY: gameid						  |
			-- history										  |
				-- PRIMARY KEY: player_id, achievmentid		  |
				-- FOREIGN KEY: -							  |
===============================================================
*/





--##############################################################
-- 3. Wie viele Spielerprofile enthält der Datensatz insgesamt?
--##############################################################

CREATE OR REPLACE VIEW playercount_overall AS
WITH counter AS
	(SELECT
		playerid::VARCHAR
	FROM
		playstation.players plp
	UNION
		SELECT player_id FROM steam.players
	UNION
		SELECT playerid::VARCHAR FROM xbox.players
	)
SELECT 
	COUNT (*) AS player_overall
FROM
	counter
;

-- Der Datensatz hat 1.055.733 eingetragene Player, verteilt auf die 3 Plattformen steam/playstation/xbox.

SELECT * FROM playercount_overall;

--########################################################################################
-- 4. Wie verteilen sich die Spieler auf die Plattformen (z. B. Steam, PlayStation, Xbox)?
--########################################################################################

CREATE OR REPLACE VIEW player_counts_percentage AS
SELECT
    ps.player_count AS playstation_count,
	ROUND(ps.player_count * 100.00 / player_overall, 2) AS playstationplayers_percentage,
    st.player_count AS steam_count,
	ROUND(st.player_count * 100.00 / player_overall, 2) AS steamplayers_percentage,
    xb.player_count AS xbox_count,
	ROUND(xb.player_count * 100.00 / player_overall, 2) AS xboxplayers_percentage,
	player_overall
FROM
    (SELECT COUNT(*) AS player_count FROM playstation.players) ps,
    (SELECT COUNT(*) AS player_count FROM steam.players) st,
    (SELECT COUNT(*) AS player_count FROM xbox.players) xb,
	(SELECT * FROM playercount_overall)
;


SELECT * FROM player_counts_percentage;





SELECT * FROM playstation.prices;

SELECT 
	ppg.playerid, 
	UNNEST(library) AS game_ids
FROM 
	playstation.purchased_games ppg
;


--#################################################################################
-- 5. Welche Spiele oder Titel werden am häufigsten über alle Plattformen gespielt?
--#################################################################################

CREATE MATERIALIZED VIEW overview_games_achiev_playstation AS	
SELECT 
	ga.gameid,
	ga.title AS game_title,
	hi.playerid,
	ach.achievementid,
	ach.title AS achiev_title,
	ach.rarity
FROM 
	playstation.history hi
JOIN
	playstation.achievements ach ON hi.achievementid = ach.achievementid
JOIN
	playstation.games ga ON ach.gameid = ga.gameid
;

-- Anzahl Spiele mit erspielten Achievements

SELECT
	*
FROM
	overview_games_achiev_playstation
;


--#################################################################################
-- 6. WIE UNTERSCHEIDEN SICH DIE TOP 5 PRO PLATTFORM AN ANZAHL GEKAUFT?
--#################################################################################

--#################################################################################
-- TOP 5 DER PLAYSTATION SPIELE
--#################################################################################

DROP VIEW IF EXISTS top5_purchased_games_playstation;
-----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW top5_purchased_games_playstation AS
WITH unnest_playstation_purch AS 
	(
	SELECT
		playerid,
		UNNEST(library) AS gamesid
	FROM
		playstation.purchased_games
	GROUP BY 
		playerid
	)
SELECT
	COUNT(playerid) AS purch_count,
	gamesid,
	plg.title
FROM
	unnest_playstation_purch upp
JOIN
	playstation.games plg ON upp.gamesid = plg.gameid
GROUP BY
	gamesid, plg.title
ORDER BY
	purch_count DESC
LIMIT
	5
;

SELECT * FROM top5_purchased_games_playstation;

--#################################################################################
-- TOP 5 DER STEAM SPIELE
--#################################################################################

DROP VIEW IF EXISTS top5_purchased_games_steam;
-----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW top5_purchased_games_steam AS
WITH unnest_steam_purch AS 
	(
	SELECT
		player_id,
		UNNEST(library) AS gamesid
	FROM
		steam.purchased_games
	GROUP BY 
		player_id
	)
SELECT
	COUNT(player_id) AS purch_count,
	gamesid,
	stg.title
FROM
	unnest_steam_purch usp
JOIN
	steam.games stg ON usp.gamesid = stg.game_id
GROUP BY
	gamesid, stg.title
ORDER BY
	purch_count DESC
LIMIT
	5
;

SELECT * FROM top5_purchased_games_steam;


--#################################################################################
-- TOP 5 DER XBOX SPIELE
--#################################################################################

DROP VIEW IF EXISTS top5_purchased_games_xbox;
-----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW top5_purchased_games_xbox AS
WITH unnest_xbox_purch AS 
	(
	SELECT
		playerid,
		UNNEST(library) AS gamesid
	FROM
		xbox.purchased_games
	GROUP BY 
		playerid
	)
SELECT
	COUNT(playerid) AS purch_count,
	gamesid,
	xbg.title
FROM
	unnest_xbox_purch uxp
JOIN
	xbox.games xbg ON uxp.gamesid = xbg.gameid
GROUP BY
	gamesid, xbg.title
ORDER BY
	purch_count DESC
LIMIT
	5
;

SELECT * FROM top5_purchased_games_xbox;

--##############################################
-- TOP 5 OVERVIEW PURCHASED GAMES
--##############################################

DROP MATERIALIZED VIEW top5_purchased_games_overview;

CREATE MATERIALIZED VIEW top5_purchased_games_overview AS
SELECT
    pst.purch_count AS ps_count,
    pst.title AS ps_title,
    stt.purch_count AS steam_count,
    stt.title AS steam_title,
    xbt.purch_count AS xbox_count,
    xbt.title AS xbox_title
FROM
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			top5_purchased_games_playstation
    ) pst
JOIN
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			top5_purchased_games_steam
    ) stt USING (rn)
JOIN
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			top5_purchased_games_xbox
    ) xbt USING (rn)
;


SELECT * FROM top5_purchased_games_overview;

--#####################################################################################################
-- TOP 5 OVERALL RANKING PLATTFORMEN ZUSAMMEN
--#####################################################################################################
DROP VIEW IF EXISTS top5_overall_ranking;


CREATE MATERIALIZED VIEW top5_overall_ranking AS
SELECT
	*,
	CASE
		WHEN gamesid IN (tpx.gamesid) THEN 'XBOX'
	END platform
FROM
	top5_purchased_games_xbox tpx
UNION
	SELECT
		*,
		CASE
			WHEN gamesid IN (tps.gamesid) THEN 'STEAM'
		END platform
	FROM
		top5_purchased_games_steam tps
UNION
	SELECT
		*,
		CASE
			WHEN gamesid IN (tpp.gamesid) THEN 'PLAYSTATION'
		END platform
	FROM
		top5_purchased_games_playstation tpp
ORDER BY
	purch_count DESC
LIMIT 5
;

-- Validieren
SELECT * FROM top5_overall_ranking;


--#####################################################################################################
-- 7. Untersuche die Genre-Beliebtheit
--#####################################################################################################

--#################################
-- Playstation
--#################################

DROP VIEW IF EXISTS genre_popularity_playstation ;
-------------------------------------------------------

CREATE OR REPLACE VIEW genre_popularity_playstation AS
SELECT DISTINCT
	UNNEST (pg.genres) AS Genre,
	COUNT(game_id) AS purchased_per_genre
FROM 
    playstation.purchased_games ppg
JOIN LATERAL UNNEST
	(ppg.library) AS g(game_id) ON TRUE
JOIN 
	playstation.games pg ON g.game_id = pg.gameid
GROUP BY
	genre
ORDER BY
	purchased_per_genre DESC
;

-- Validieren + TOP 5

SELECT 
	* 
FROM 
	genre_popularity_playstation
LIMIT
	10
;

--#################################
-- Steam
--#################################

DROP VIEW IF EXISTS genre_popularity_steam ;
-------------------------------------------------------

CREATE OR REPLACE VIEW genre_popularity_steam AS
SELECT DISTINCT
	UNNEST (sg.genres) AS Genre,
	COUNT(gameid) AS purchased_per_genre
FROM 
    steam.purchased_games spg
JOIN LATERAL UNNEST
	(spg.library) AS g(gameid) ON TRUE
JOIN 
	steam.games sg ON g.gameid = sg.game_id
GROUP BY
	genre
ORDER BY
	purchased_per_genre DESC
;

-- Validieren + TOP 5

SELECT 
	* 
FROM 
	genre_popularity_steam 
LIMIT
	10
;

--#################################
-- XBOX
--#################################

DROP VIEW IF EXISTS genre_popularity_xbox ;
-------------------------------------------------------

CREATE OR REPLACE VIEW genre_popularity_xbox AS
SELECT DISTINCT
	UNNEST (xg.genres) AS Genre,
	COUNT(game_id) AS purchased_per_genre
FROM 
    xbox.purchased_games xpg
JOIN LATERAL UNNEST
	(xpg.library) AS g(game_id) ON TRUE
JOIN 
	xbox.games xg ON g.game_id = xg.gameid
GROUP BY
	genre
ORDER BY
	purchased_per_genre DESC
;

-- Validieren + TOP 5

SELECT 
	* 
FROM 
	genre_popularity_xbox
LIMIT
	10
;

--##############################################
-- TOP 5 OVERVIEW GENRES
--##############################################

DROP MATERIALIZED VIEW top5_genres_overview;

CREATE MATERIALIZED VIEW top5_genres_overview AS
SELECT
    pst.purchased_per_genre AS ps_count,
    pst.genre AS ps_genre,
    stt.purchased_per_genre AS steam_count,
    stt.genre AS steam_genre,
    xbt.purchased_per_genre AS xbox_count,
    xbt.genre AS xbox_genre
FROM
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			genre_popularity_playstation
    ) pst
JOIN
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			genre_popularity_steam
    ) stt USING (rn)
JOIN
    (
        SELECT 
			*,
        	ROW_NUMBER() OVER () AS rn
        FROM 
			genre_popularity_xbox
    ) xbt USING (rn)
;


SELECT * FROM top5_genres_overview LIMIT 5;


--#####################################################################################################
-- TOP 10 OVERALL RANKING GENRE PLATTFORMEN ZUSAMMEN
--#####################################################################################################
DROP MATERIALIZED VIEW IF EXISTS top10_overall_ranking_genre;
--------------------------------------------------

CREATE MATERIALIZED VIEW top10_overall_ranking_genre AS
SELECT 
	*, 'PLAYSTATION' AS platform
FROM 
	genre_popularity_playstation
UNION
	SELECT 
		*, 'STEAM' AS platform
	FROM 
		genre_popularity_steam
UNION
	SELECT 
		*, 'XBOX' AS platform
	FROM 
		genre_popularity_xbox
ORDER BY
	purchased_per_genre DESC
LIMIT
	10
;


-- Validieren
SELECT * FROM top10_overall_ranking_genre;


--#####################################################################################################
-- TOP 5 OVERALL (Plattformübergreifend) Welche Spiele oder Titel wurden am häufigsten gekauft (TOP 5)?
--#####################################################################################################


--#############################################################
-- VIEWS FÜR PREISE 
--#############################################################

-- Für die Plattformen Playstation
DROP VIEW IF EXISTS playstation_purchased_games_prices ;

CREATE OR REPLACE VIEW playstation_purchased_games_prices AS
SELECT DISTINCT
    ppg.playerid,
    g.game_id,
    pp.eur AS euro_price,
	pp.usd AS dollar_price
FROM 
    playstation.purchased_games ppg
-- Entpacke das Array in einzelne Zeilen
JOIN LATERAL UNNEST(ppg.library) AS g(game_id) ON TRUE
-- Join mit der Preistabelle
JOIN 
	playstation.prices pp ON g.game_id = pp.gameid
ORDER BY
	playerid
;

-- Validierung:
SELECT * FROM playstation_purchased_games_prices;

---------------------------------------------------
-- Für Steam 
---------------------------------------------------

SELECT * FROM steam.purchased_games;

SELECT 
	stp.player_id, 
	UNNEST(library) AS game_ids
FROM 
	steam.purchased_games stp
;


CREATE OR REPLACE VIEW steam_purchased_games_prices AS
SELECT DISTINCT
    stp.player_id,
    g.game_id,
    stpr.eur AS euro_price,
	stpr.usd AS dollar_price
FROM 
    steam.purchased_games stp
JOIN LATERAL UNNEST
	(stp.library) AS g(game_id) ON TRUE
JOIN 
	steam.prices stpr ON g.game_id = stpr.game_id
ORDER BY
	player_id
;


-- Validierung:
SELECT * FROM steam_purchased_games_prices;

CREATE INDEX 

---------------------------------------------------------------
-- Für XBox
---------------------------------------------------------------


SELECT * FROM xbox.purchased_games;

SELECT 
	xbp.playerid, 
	UNNEST(library) AS game_ids
FROM 
	xbox.purchased_games xbp
;


CREATE OR REPLACE VIEW xbox_purchased_games_prices AS
SELECT DISTINCT
    xbp.playerid,
    g.game_id,
    xbpr.eur AS euro_price,
	xbpr.usd AS dollar_price
FROM 
    xbox.purchased_games xbp
JOIN LATERAL UNNEST
	(xbp.library) AS g(game_id) ON TRUE
JOIN 
	xbox.prices xbpr ON g.game_id = xbpr.gameid
ORDER BY
	playerid
;

-- Validierung:
SELECT * FROM xbox_purchased_games_prices;

--########################################################
-- TOP 10 TEUERSTEN SPIELE PRO PLATTFORM IN EURO UND DOLLAR
--########################################################

--###############
-- PLAYSTATION
--###############
CREATE MATERIALIZED VIEW top10_priciest_games_playstation AS
WITH game_prices AS 
	(
		SELECT 
			game_id,
			MAX(euro_price) AS euro_price,
			MAX(dollar_price) AS dollar_price
		FROM
			playstation_purchased_games_prices
		GROUP BY game_id
	)
SELECT 
	eu.eu_gameid,
	eu.eu_title,
	eu.euro_price,
	dol.dol_gameid,
	dol.dol_title,
	dol.dollar_price
FROM
	(SELECT 
		gp.game_id AS eu_gameid,
		pg.title AS eu_title,
		euro_price,
		ROW_NUMBER() OVER (ORDER BY euro_price DESC) AS rn 
	 FROM 
	 	game_prices gp
	 JOIN
	 	playstation.games pg ON gp.game_id = pg.gameid
	 WHERE 
	 	euro_price IS NOT NULL 
	 LIMIT 10) eu 
JOIN
	(SELECT 
		gp.game_id AS dol_gameid,
		pg.title AS dol_title,
		dollar_price, 
		ROW_NUMBER() OVER (ORDER BY dollar_price DESC) AS rn
	 FROM 
	 	game_prices gp
	 JOIN
	 	playstation.games pg ON gp.game_id = pg.gameid
	 WHERE 
	 	dollar_price IS NOT NULL 
	 LIMIT 10) dol
	USING (rn)
;

-- Validieren
SELECT * FROM top10_priciest_games_playstation;


--###########
-- STEAM
--###########
CREATE MATERIALIZED VIEW top10_priciest_games_steam AS
WITH game_prices AS 
	(
		SELECT 
			game_id,
			MAX(euro_price) AS euro_price,
			MAX(dollar_price) AS dollar_price
		FROM
			steam_purchased_games_prices
		GROUP BY game_id
	)
SELECT 
	eu.eu_gameid,
	eu.eu_title,
	eu.euro_price,
	dol.dol_gameid,
	dol.dol_title,
	dol.dollar_price
FROM
	(SELECT 
		gp.game_id AS eu_gameid,
		sg.title AS eu_title,
		euro_price,
		ROW_NUMBER() OVER (ORDER BY euro_price DESC) AS rn 
	 FROM 
	 	game_prices gp
	 JOIN
	 	steam.games sg ON gp.game_id = sg.game_id
	 WHERE 
	 	euro_price IS NOT NULL 
	 LIMIT 10) eu 
JOIN
	(SELECT 
		gp.game_id AS dol_gameid,
		sg.title AS dol_title,
		dollar_price, 
		ROW_NUMBER() OVER (ORDER BY dollar_price DESC) AS rn
	 FROM 
	 	game_prices gp
	 JOIN
	 	steam.games sg ON gp.game_id = sg.game_id
	 WHERE 
	 	dollar_price IS NOT NULL 
	 LIMIT 10) dol
	USING (rn)
;

-- Validieren

SELECT * FROM top10_priciest_games_steam;

--###########
-- XBOX
--###########
CREATE MATERIALIZED VIEW top10_priciest_games_xbox AS
WITH game_prices AS 
	(
		SELECT 
			game_id,
			MAX(euro_price) AS euro_price,
			MAX(dollar_price) AS dollar_price
		FROM
			xbox_purchased_games_prices
		GROUP BY game_id
	)
SELECT 
	eu.eu_gameid,
	eu.eu_title,
	eu.euro_price,
	dol.dol_gameid,
	dol.dol_title,
	dol.dollar_price
FROM
	(SELECT 
		gp.game_id AS eu_gameid,
		xg.title AS eu_title,
		euro_price,
		ROW_NUMBER() OVER (ORDER BY euro_price DESC) AS rn 
	 FROM 
	 	game_prices gp
	 JOIN
	 	xbox.games xg ON gp.game_id = xg.gameid
	 WHERE 
	 	euro_price IS NOT NULL 
	 LIMIT 10) eu 
JOIN
	(SELECT 
		gp.game_id AS dol_gameid,
		xg.title AS dol_title,
		dollar_price, 
		ROW_NUMBER() OVER (ORDER BY dollar_price DESC) AS rn
	 FROM 
	 	game_prices gp
	 JOIN
	 	xbox.games xg ON gp.game_id = xg.gameid
	 WHERE 
	 	dollar_price IS NOT NULL 
	 LIMIT 10) dol
	USING (rn)
;

-- Validieren

SELECT * FROM top10_priciest_games_xbox;


--###################################
-- TOP 5 GAMES BY REVENUE
--###################################

-- Überblick:
SELECT * FROM playstation_purchased_games_prices;
SELECT * FROM steam_purchased_games_prices;
SELECT * FROM xbox_purchased_games_prices;


--###############
-- PLAYSTATION
--###############
DROP MATERIALIZED VIEW top5_games_revenue_playstation;

CREATE MATERIALIZED VIEW top5_games_revenue_playstation AS
WITH games_count AS
	(
		SELECT
			game_id,
			COUNT(*) AS quantity,
			MAX(euro_price) AS euro_price,
        	MAX(dollar_price) AS dollar_price
		FROM
			playstation_purchased_games_prices ppgp
		GROUP BY
			game_id
	) 
SELECT
	gc.game_id,
	pg.title,
	pg.genres,
	gc.euro_price,
	gc.dollar_price,
	gc.quantity,
	gc.quantity * gc.euro_price AS euro_total_per_game,
	gc.quantity * gc.dollar_price AS dollar_total_per_game
FROM
	games_count gc
JOIN
	playstation.games pg ON gc.game_id = pg.gameid
WHERE
	euro_price IS NOT NULL AND dollar_price IS NOT NULL
ORDER BY
	euro_total_per_game DESC
LIMIT
	5
;

-- Validieren

SELECT * FROM top5_games_revenue_playstation;

-----------------------------------------------------------------------------------------------------
--###############
-- STEAM
--###############
DROP MATERIALIZED VIEW top5_games_revenue_steam;

CREATE MATERIALIZED VIEW top5_games_revenue_steam AS
WITH games_count AS
	(
		SELECT
			game_id,
			COUNT(*) AS quantity,
			MAX(euro_price) AS euro_price,
        	MAX(dollar_price) AS dollar_price
		FROM
			steam_purchased_games_prices 
		GROUP BY
			game_id
	) 
SELECT
	gc.game_id,
	sg.title,
	sg.genres,
	gc.euro_price,
	gc.dollar_price,
	gc.quantity,
	gc.quantity * gc.euro_price AS euro_total_per_game,
	gc.quantity * gc.dollar_price AS dollar_total_per_game
FROM
	games_count gc
JOIN
	steam.games sg ON gc.game_id = sg.game_id
WHERE
	euro_price IS NOT NULL AND dollar_price IS NOT NULL
ORDER BY
	euro_total_per_game DESC
LIMIT
	5
;

-- Validieren

SELECT * FROM top5_games_revenue_steam;

-----------------------------------------------------------------------------------------------------
--###############
-- XBOX
--###############
DROP MATERIALIZED VIEW top5_games_revenue_xbox;

CREATE MATERIALIZED VIEW top5_games_revenue_xbox AS
WITH games_count AS
	(
		SELECT
			game_id,
			COUNT(*) AS quantity,
			MAX(euro_price) AS euro_price,
        	MAX(dollar_price) AS dollar_price
		FROM
			xbox_purchased_games_prices 
		GROUP BY
			game_id
	) 
SELECT
	gc.game_id,
	xg.title,
	xg.genres,
	gc.euro_price,
	gc.dollar_price,
	gc.quantity,
	gc.quantity * gc.euro_price AS euro_total_per_game,
	gc.quantity * gc.dollar_price AS dollar_total_per_game
FROM
	games_count gc
JOIN
	xbox.games xg ON gc.game_id = xg.gameid
WHERE
	euro_price IS NOT NULL AND dollar_price IS NOT NULL
ORDER BY
	euro_total_per_game DESC
LIMIT
	5
;

-- Validieren

SELECT * FROM top5_games_revenue_xbox;
