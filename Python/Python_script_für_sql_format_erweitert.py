input_file = r"C:\Users\Phili\Desktop\WEITERBILDUNG_DATA_ANALYST\SFC Modul 2 Tagesaufgaben\SQL_Tag_30_Ende_AbschlussProjekt_SQL\Projekt_Quelldaten_Steam\games.csv"
output_file = r"C:\Users\Phili\Desktop\WEITERBILDUNG_DATA_ANALYST\SFC Modul 2 Tagesaufgaben\SQL_Tag_30_Ende_AbschlussProjekt_SQL\Projekt_Quelldaten_Steam\games_fixed.csv"

import re

def fix_arrays(line):
    """
    Wandelt Python-Listen in PostgreSQL-kompatible Arrays um.
    - [] → {}
    - Entfernt vorhandene einfache Quotes '
    - Jede Value wird doppelt gequoted
    ['English','Russian'] -> {""English"",""Russian""}
    """

    # 1. [] → {}
    line = line.replace("[", "{").replace("]", "}")

    # 2. Alle Arrays { ... } finden und jede Value doppelt gequotet ersetzen
    def replace_values(match):
        values = match.group(1).split(",")  # Werte trennen
        fixed_values = []
        for v in values:
            v_clean = v.strip().strip("'").strip('"')  # einfache und evtl. vorhandene doppelte Quotes entfernen
            fixed_values.append(f'""{v_clean}""')     # jedes Value doppelt gequoted
        return "{" + ",".join(fixed_values) + "}"

    # Regex: find all {...} und Werte anpassen
    line = re.sub(r"\{([^}]*)\}", replace_values, line)

    return line

with open(input_file, "r", encoding="utf-8") as infile, \
     open(output_file, "w", encoding="utf-8") as outfile:

    for idx, line in enumerate(infile):
        line = line.rstrip("\n")
        # Header unverändert lassen
        if idx == 0:
            outfile.write(line + "\n")
            continue

        fixed_line = fix_arrays(line)
        outfile.write(fixed_line + "\n")

print("CSV erfolgreich konvertiert – Arrays mit jedem Value doppelt gequoted und einfache Quotes entfernt!")