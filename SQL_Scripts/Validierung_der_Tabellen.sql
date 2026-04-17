


/*
####################################################################################
####################################################################################
######################## VALIDIEREN NACH SQL IMPORT ################################
####################################################################################
####################################################################################
*/

-- #################################################
-- Achievements 
SELECT * FROM playstation.achievements;
SELECT * FROM steam.achievements;
SELECT * FROM xbox.achievements;

-- #################################################
-- Games 
SELECT * FROM playstation.games;
SELECT * FROM steam.games;
SELECT * FROM xbox.games;

-- #################################################
-- History
SELECT * FROM playstation.history;
SELECT * FROM steam.history;
SELECT * FROM xbox.history;

-- #################################################
-- Players
SELECT * FROM playstation.players;
SELECT * FROM steam.players;
SELECT * FROM xbox.players;

SELECT * FROM steam.players WHERE country LIKE 'Germany' ORDER BY created;


-- #################################################
-- Prices
SELECT * FROM playstation.prices;
SELECT * FROM steam.prices;
SELECT * FROM xbox.prices;

-- #################################################
-- Purchased_games
SELECT * FROM playstation.purchased_games;
SELECT * FROM steam.purchased_games;
SELECT * FROM xbox.purchased_games;

-- #################################################
-- Steam spezifische Tabellen validieren

SELECT * FROM steam.private_steamids;
SELECT * FROM steam.reviews;


SELECT * FROM steam.history JOIN steam.players USING (player_id);

