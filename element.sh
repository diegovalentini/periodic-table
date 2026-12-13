#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=periodic_table --no-align --tuples-only -c"

# Check if an argument was provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit 0
fi

# Determine whether the input is an atomic number, symbol or name
if [[ $1 =~ ^[0-9]+$ ]]
then
  CONDITION="e.atomic_number = $1"
else
  INPUT=${1//\'/\'\'}
  CONDITION="e.symbol = '$INPUT' OR e.name = '$INPUT'"
fi

# Retrieve element information from the database
ELEMENT=$($PSQL "
  SELECT e.atomic_number,
         e.name,
         e.symbol,
         t.type,
         p.atomic_mass,
         p.melting_point_celsius,
         p.boiling_point_celsius
  FROM elements e
  JOIN properties p USING(atomic_number)
  JOIN types t USING(type_id)
  WHERE $CONDITION
")

if [[ -z $ELEMENT ]]
then
  echo "I could not find that element in the database."
else
  IFS="|" read -r NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$ELEMENT"

  echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
fi
