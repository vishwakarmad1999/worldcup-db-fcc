#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

echo $($PSQL "truncate teams, games")

# Do not change code above this line. Use the PSQL variable above to query your database.
cat games.csv | while IFS="," read YEAR ROUND WINNER OPP WGOALS OGOALS
do
  if [[ $YEAR != "year" ]]
  then
    # fetch winner
    WINNER_ID=$($PSQL "select team_id from teams where name='$WINNER'")
    if [[ -z $WINNER_ID ]]
    then
      # insert winner into teams
      INSERT_WINNER=$($PSQL "insert into teams (name) values('$WINNER')")
      WINNER_ID=$($PSQL "select team_id from teams where name='$WINNER'")
    fi

    # fetch opponent
    OPP_ID=$($PSQL "select team_id from teams where name='$OPP'")
    if [[ -z $OPP_ID ]]
    then 
      # insert opponent into teams
      INSERT_OPP=$($PSQL "insert into teams (name) values('$OPP')")
      OPP_ID=$($PSQL "select team_id from teams where name='$OPP'")
    fi

    # insert a game record
    INSERT_GAME=$($PSQL "insert into games (year, round, winner_id, opponent_id, winner_goals, opponent_goals) values ($YEAR, '$ROUND', $WINNER_ID, $OPP_ID, $WGOALS, $OGOALS)")
  fi
done

echo "teams and games have been added successfully!"