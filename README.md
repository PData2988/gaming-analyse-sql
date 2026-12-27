# Plattformübergreifende Gaming-Analyse (SQL)

**Marktanalyse mit über 1 Million Spielerprofilen von Steam, PlayStation und Xbox – welches Spiel sollte ein Studio als Nächstes entwickeln?**

Abschlussprojekt im Modul SQL der Weiterbildung zum Data Analyst (April 2026) · Teamprojekt von **Philipp Merten** und **Norbert Canea** ([@Phantom2796](https://github.com/Phantom2796))

![Spieler pro Plattform](docs/bilder/02_spieler_pro_plattform.png)

📄 [Abschlusspräsentation (PDF)](docs/Gaming_Profiles_Praesentation.pdf)

---

## Fragestellung

Für ein fiktives Spielestudio sollte anhand echter Spielerprofile untersucht werden:

- Wie verteilen sich die Spieler auf die Plattformen?
- Welche Spiele werden pro Plattform am häufigsten gekauft, und welche bringen den höchsten Umsatz?
- Welche Genres sind besonders beliebt?
- Welche Preissegmente gibt es auf den Plattformen?

Daraus sollte eine Empfehlung für ein neues Spiel abgeleitet werden.

## Datenbasis

Öffentlicher Datensatz mit Spielerprofilen, Spielebibliotheken, Achievements und Preisen der drei Plattformen (PostgreSQL-Dump `gamestatshub-20250225.sql`, rund 4 GB). Die Daten sind wegen ihrer Größe nicht im Repository enthalten.

| Plattform | Spielerprofile | Anteil |
|---|---|---|
| Steam | 424.683 | 40,2 % |
| PlayStation | 356.600 | 33,8 % |
| Xbox | 274.450 | 26,0 % |
| **Gesamt** | **1.055.733** | |

## Vorgehen

### 1. Datenbank aufbauen

Die Daten wurden in **PostgreSQL** in drei Schemas importiert:

| Schema | Tabellen |
|---|---|
| `steam` | 9 (u. a. players, games, purchased_games, prices, achievements, history, friends, reviews, private_steamids) |
| `playstation` | 6 (players, games, purchased_games, prices, achievements, history) |
| `xbox` | 6 (players, games, purchased_games, prices, achievements, history) |

| Steam | PlayStation | Xbox |
|---|---|---|
| ![ERD Steam](docs/erd/erd_steam.png) | ![ERD PlayStation](docs/erd/erd_playstation.png) | ![ERD Xbox](docs/erd/erd_xbox.png) |

**Problem beim Import:** Spielebibliotheken, Freundeslisten und Genres lagen als Python-Listen (`['a', 'b']`) in den CSV-Dateien und ließen sich so nicht als PostgreSQL-Arrays importieren. Gelöst haben wir das mit kleinen **Python-Skripten**, die die Listen vorab in das Array-Format (`{"a","b"}`) umwandeln (`Python/`).

![Array-Problem und Lösung](docs/bilder/01_array_problem_python.png)

### 2. Analyse mit SQL

- Spielebibliotheken per `UNNEST` bzw. `JOIN LATERAL` in einzelne Zeilen aufgelöst und mit den Preistabellen verknüpft
- **CTEs** und `UNION` für plattformübergreifende Auswertungen
- **Fensterfunktionen** (`ROW_NUMBER`) für Rankings und die Gegenüberstellung der Top 5 je Plattform
- 22 **Views** und **Materialized Views** für wiederkehrende Auswertungen, z. B. Spieleranteile, Top 5 nach Käufen und Umsatz, Genre-Beliebtheit und die teuersten Spiele je Plattform
- Materialized Views für rechenintensive Auswertungen: Die Kaufpreis-Abfrage über alle Steam-Bibliotheken dauert sonst rund 10 Minuten

## Ergebnisse

### Top 5 meistgekaufte Spiele je Plattform

| PlayStation | Steam | Xbox |
|---|---|---|
| ![Top 5 PlayStation](docs/bilder/03_top5_verkauft_playstation.png) | ![Top 5 Steam](docs/bilder/04_top5_verkauft_steam.png) | ![Top 5 Xbox](docs/bilder/05_top5_verkauft_xbox.png) |
| GTA V, Rocket League, God of War, Horizon Zero Dawn, CoD Modern Warfare | Counter-Strike 2, PUBG, Left 4 Dead 2, Payday 2, Unturned | CoD Black Ops, Halo 3, GTA IV, CoD Modern Warfare 2, GTA V |

### Top 5 nach Umsatz je Plattform

Umsatz hier vereinfacht als aktueller Listenpreis × Anzahl Spieler, die das Spiel besitzen.

| PlayStation | Steam | Xbox |
|---|---|---|
| ![Umsatz PlayStation](docs/bilder/06_top5_umsatz_playstation.png) | ![Umsatz Steam](docs/bilder/07_top5_umsatz_steam.png) | ![Umsatz Xbox](docs/bilder/08_top5_umsatz_xbox.png) |
| Spitze: CoD Black Ops (ca. 2,1 Mio. €) | Spitze: Rust (ca. 1,5 Mio. €) | Spitze: Dead Space (ca. 1,3 Mio. €) |

**Red Dead Redemption 2** ist als einziges Spiel auf allen drei Plattformen unter den Top 5 nach Umsatz.

### Fazit

- Die meistverkauften und umsatzstärksten Titel kommen fast durchgehend aus den Genres **Action, Abenteuer und Shooter**.
- Die Umsatzspitzen liegen im **mittleren bis hohen Preissegment** (ca. 30–80 €), nicht bei den teuersten Titeln.
- Mehrere Top-Titel sind auf allen Plattformen erfolgreich. Ein neues Spiel sollte deshalb **plattformübergreifend** erscheinen.

Als Abschluss haben wir daraus das Konzept für ein fiktives Spiel entwickelt: „Echoes of Aether“, ein Open-World-Action-Adventure für alle drei Plattformen.

## Projektstruktur

```
gaming-analyse-sql/
├── SQL_Scripts/
│   ├── Projekt_Tabellen_erstellen_füllen_verbinden.sql   # erster Import-Ansatz über CSV (Steam)
│   ├── Validierung_der_Tabellen.sql                      # Prüfung der Tabellen nach dem Import
│   ├── Beantwortung_der_Fragestellungen.sql              # Analyse, Views und Materialized Views
│   └── Views.sql                                         # Abfrage aller Views
├── Python/                                               # Umwandlung der Listen in PostgreSQL-Arrays
└── docs/
    ├── erd/                                              # ER-Diagramme der drei Schemas
    └── bilder/                                           # Ergebnisse aus der Präsentation
```

## Tech-Stack

PostgreSQL · pgAdmin · SQL (CTEs, Fensterfunktionen, UNNEST/LATERAL, Views, Materialized Views) · Python
