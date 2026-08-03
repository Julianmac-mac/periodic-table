#!/bin/bash

# Variable para conectar a la base de datos
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Comprobamos que haya pasado un argumento
if [[ -z $1 ]]
then
  # Si no paso ningún argumento, le devolvemos un mensaje
  echo "Please provide an element as an argument."
  exit
else
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    # Es un número, buscas por atomic_number
    ELEMENT=$($PSQL "SELECT elements.atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE elements.atomic_number = $1");
  else
    # Es un texto, buscas por symbol o name
    ELEMENT=$($PSQL "SELECT elements.atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1'");
  fi
fi

# Comprobamos si el elemento existe en la base de datos
if [[ -z $ELEMENT ]]
then
  # Si no existe, le devolvemos un mensaje.
  echo "I could not find that element in the database."
else
  # Si existe, lo recorremos con un while
  echo "$ELEMENT" | while IFS='|' read ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT
  do
    # Mostramos el mensaje por pantalla
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  done
fi