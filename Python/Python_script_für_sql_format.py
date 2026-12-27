input_file = r"Data Path"
output_file = r"Data Path"

with open(input_file, "r", encoding="utf-8") as infile, \
     open(output_file, "w", encoding="utf-8") as outfile:

    for line in infile:
        line = line.replace("[", "{")
        line = line.replace("]", "}")
        line = line.replace("'", '"')
        line = line.replace('", "', '","')
        outfile.write(line)

print("CSV erfolgreich umgewandelt.")

