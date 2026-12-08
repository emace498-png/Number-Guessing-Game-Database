#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guessing_database -t --no-align -c"
rand_num=$(( RANDOM % 1000 + 1 ))
TRIES=0
echo -e "\nEnter your username:"
read USERNAME
USER_DATA=$($PSQL "SELECT username, games_played, best_game FROM user_data WHERE username = '$USERNAME' ")
if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO user_data(username) VALUES('$USERNAME')")
else
  IFS="|" read username games_played best_game <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $games_played games, and your best game took $best_game guesses."  
fi
echo -e "\nGuess the secret number between 1 and 1000:"
read USER_INPUT
while [[ $USER_INPUT -ne $rand_num ]]
do
  if [[ ! $USER_INPUT =~ ^[0-9]+$ ]]
  then
    echo -e "\nThat is not an integer, guess again:"
    read USER_INPUT
    continue # Skip the rest of the loop and ask again
  fi
  TRIES=$(( TRIES + 1))
  if [[ $rand_num -gt $USER_INPUT ]]
  then
    echo -e "\nIt's higher than that, guess again:"
  else
    echo -e "\nIt's lower than that, guess again:"
  fi

  read USER_INPUT
done

TRIES=$((TRIES + 1))
echo "You guessed it in $TRIES tries. The secret number was $rand_num. Nice job!"
# 1. Increment the total games played
UPDATE_GAMES=$($PSQL "UPDATE user_data SET games_played = games_played + 1 WHERE username = '$USERNAME'")
# 2. Update the best game score
# We only update best_game if the current TRIES is less than the stored best_game, 
# or if best_game is NULL (first time playing).
UPDATE_BEST=$($PSQL "UPDATE user_data SET best_game = LEAST(best_game, $TRIES) WHERE username = '$USERNAME' AND (best_game IS NULL OR best_game > $TRIES)")
