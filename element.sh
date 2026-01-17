#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -X -t --no-align -c"

# no argument
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# determine condition
if [[ $1 =~ ^[0-9]+$ ]]
then
  CONDITION="e.atomic_number = $1"
elif [[ ${#1} -le 2 ]]
then
  CONDITION="e.symbol ILIKE '$1'"
else
  CONDITION="e.name ILIKE '$1'"
fi

# query and trim output
RESULT=$($PSQL "
SELECT e.atomic_number, e.name, e.symbol, t.type,
       p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE $CONDITION;
" | sed '/^$/d')

# not found
if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
  exit
fi

# parse result
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$RESULT"

# output
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."

# feature commit
# minor feature update
