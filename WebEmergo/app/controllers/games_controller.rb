class GamesController < ApplicationController

  # Before every show, accept, and decline action, do set_game
  before_action :set_game, only: [:show, :accept, :decline]

  def new
  end

  def create

    # Find the opponent the user wants to challenge
    opponent = User.find_by(username: params[:username])

    # If they do not exist, raise an alert
    if opponent == nil
      return redirect_to new_game_path, alert: "No user named #{params[:username]}"
    end

    # Check what color the user/inviter selected
    color = params[:color]
    color = ["white", "black"].sample unless ["white", "black"].include?(color)

    # Create a new game based on the color the user/inviter selected
    if color == "white"
      game = Game.new(white: current_user, black: opponent, inviter: current_user)
    else
      game = Game.new(white: opponent, black: current_user, inviter: current_user)
    end

    # Save the game, which makes the game exist in a pending state as an invitation
    if game.save
      redirect_to home_path, notice: "Invite sent to #{opponent.username}"
    else
      redirect_to new_game_path, alert: game.errors.full_messages.to_sentence
    end
  end

  def accept
    # If the player accepting the game was invited and the game is in a pending state then change the status of the game to active and save it
    if invited_and_pending?
      @game.status = "active"
      @game.save_emergo! # Saves the new status and creates a new EmergoSession because a pending game doesn't have a EmergoSession saved yet
      redirect_to game_path(@game), notice: "Started game!"
    else
      redirect_to home_path, alert: "The game you accepted is either not yours or not pending"
    end
  end

  def decline
    # If the player declining the game was invited and the game is in a pending state then change the status of the game to declined and save it
    if invited_and_pending?
      @game.status = "declined"
      @game.save! # Saves only the new status. Since a declined game is never played it doesn't need an EmergoSession like in the accepted case above
      redirect_to home_path, notice: "Invite declined"
    else
      redirect_to home_path, alert: "The game you declined is either not yours or not pending"
    end
  end

  def show
    # To be done still...
  end

  private

  # Loads the game and validates that it is the current users game
  def set_game
    @game = Game.find(params[:id])
    if @game.color_for(current_user).nil?
      redirect_to home_path, alert: "That isn't your game"
    end
  end

  # Checks if the current user is an invitee of a pending game
  def invited_and_pending?
    @game.invitee == current_user && @game.status == "pending"
  end

end
