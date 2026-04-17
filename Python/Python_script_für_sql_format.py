input_file = r"C:\Users\Phili\Desktop\WEITERBILDUNG_DATA_ANALYST\SFC Modul 2 Tagesaufgaben\SQL_Tag_30_Ende_AbschlussProjekt_SQL\Projekt_Quelldaten_Steam\friends.csv"
output_file = r"C:\Users\Phili\Desktop\WEITERBILDUNG_DATA_ANALYST\SFC Modul 2 Tagesaufgaben\SQL_Tag_30_Ende_AbschlussProjekt_SQL\Projekt_Quelldaten_Steam\friends_fixed.csv"

with open(input_file, "r", encoding="utf-8") as infile, \
     open(output_file, "w", encoding="utf-8") as outfile:

    for line in infile:
        line = line.replace("[", "{")
        line = line.replace("]", "}")
        line = line.replace("'", '"')
        line = line.replace('", "', '","')
        outfile.write(line)

print("CSV erfolgreich umgewandelt.")

