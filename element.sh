#!/bin/bash
ARGUMENT=$1
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

FUNCTION() {
  if [[ ! $ARGUMENT ]] 
  then
    echo "Please provide an element as an argument."
    return 0
  else
    if [[ $ARGUMENT =~ ^[0-9]$ ]]
    then
      ATOMIC_NUMBER=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements LEFT JOIN properties USING (atomic_number) LEFT JOIN types USING (type_id) WHERE atomic_number = $ARGUMENT;")
      IFS='|' read -r NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$ATOMIC_NUMBER"
      echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
    else
      SYMBOL_NAME=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements LEFT JOIN properties USING (atomic_number) LEFT JOIN types USING (type_id) WHERE symbol = '$ARGUMENT' OR name = '$ARGUMENT';")
      if ! [[ -z $SYMBOL_NAME ]]
      then
        IFS='|' read -r NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$SYMBOL_NAME"
        echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
      else
        echo "I could not find that element in the database."
      fi
    fi
  fi
}

FUNCTION