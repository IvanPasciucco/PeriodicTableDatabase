#!/bin/bash

# Display usage message if no argument provided
if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit
fi

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Check if input is numeric (atomic number) or text (symbol or name)
# Numeric input searches by atomic number
# Text input searches by symbol or name
if [[ $1 =~ ^[0-9]+$ ]]; then
  # Search by atomic number
  ELEMENT=$($PSQL "SELECT e.atomic_number, e.symbol, e.name, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius, t.type FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id WHERE e.atomic_number = $1;")
else
  # Search by symbol or name
  ELEMENT=$($PSQL "SELECT e.atomic_number, e.symbol, e.name, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius, t.type FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id WHERE e.symbol = '$1' OR e.name = '$1';")
fi

if [[ -z $ELEMENT ]]; then
  echo "I could not find that element in the database."
else
  IFS="|" read -r atomic_number symbol name atomic_mass melting_point boiling_point type <<< "$ELEMENT"
  # Trim whitespace from all fields for clean output
  atomic_number=$(echo "$atomic_number" | xargs)
  symbol=$(echo "$symbol" | xargs)
  name=$(echo "$name" | xargs)
  atomic_mass=$(echo "$atomic_mass" | xargs)
  melting_point=$(echo "$melting_point" | xargs)
  boiling_point=$(echo "$boiling_point" | xargs)
  type=$(echo "$type" | xargs)
  echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $atomic_mass amu. $name has a melting point of $melting_point celsius and a boiling point of $boiling_point celsius."
fi
