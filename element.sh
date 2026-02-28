#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"
MAIN(){
  if [[ -z $1 ]]
  then
    echo "Please provide an element as an argument."
    exit 1
  else
    PRINT_ELEMENTS $1
  fi
}

PRINT_ELEMENTS(){
  VALUE=$1
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM ELEMENTS WHERE atomic_number::text='$1' OR symbol='$1' OR name='$1'")

  if [[ $ATOMIC_NUMBER ]]
  then
    ELEMENT=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
                  FROM elements e
                  JOIN properties p USING(atomic_number)
                  JOIN types t USING(type_id)
                  WHERE e.atomic_number::text='$ATOMIC_NUMBER'";)
    
    echo "$ELEMENT" | while IFS='|' read atomic_number name symbol type atomic_mass melting_point_celsius boiling_point_celsius
    do 
      echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $atomic_mass amu. $name has a melting point of $melting_point_celsius celsius and a boiling point of $boiling_point_celsius celsius."
    done
  else
    echo "I could not find that element in the database."
  fi
}

MAIN $1