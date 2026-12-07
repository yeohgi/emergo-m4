class GamesController < ApplicationController

  # Before all of the actions below, do set_game
  before_action :set_game, only: [:show, :accept, :decline, :place, :move, :capture]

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
    # If the game is not active or finished, meaning the game has not been accepted, then go back home
    return redirect_to home_path, alert: "The game has not started yet" unless ["active", "finished"].include?(@game.status)
    
    # Get the state of the game and the users assigned color in order to display them
    @state = @game.emergo.game_state
    @current_user_color = @game.color_for(current_user)

    # If the user is starting a move or capture action then read the initial stack as the starting_stack
    # At this point we do not know if they will be starting a move action (from_coord) or capture action (capturer_coord) 
    # so I made a name that encapsulates both
    if params[:starting_stack_row]
      @starting_stack = Coordinate.new(params[:starting_stack_row].to_i, params[:starting_stack_col].to_i)
    end
  end

  def place
    # If the game is finished then reject the action and tell the user
    return redirect_to game_path(@game), alert: "This game is over" if @game.status == "finished"
    # If the game is not active, meaning the game has not been accepted, then go back home
    return redirect_to home_path, alert: "The game has not started yet" unless @game.status == "active"

    # Request to place a checker
    coord  = Coordinate.new(params[:row].to_i, params[:col].to_i)
    result = @game.emergo.place_checker(coord, @game.color_for(current_user))

    # If successful, save the game
    if result.success?
      @game.save_emergo! 
    end

    redirect_to game_path(@game), (result.success? ? :notice : :alert) => result.message
  end

  def move
    # If the game is finished then reject the action and tell the user
    return redirect_to game_path(@game), alert: "This game is over" if @game.status == "finished"
    # If the game is not active, meaning the game has not been accepted, then go back home
    return redirect_to home_path, alert: "The game has not started yet" unless @game.status == "active"

    # Request to move a stack
    starting_stack_coord  = Coordinate.new(params[:starting_stack_row].to_i, params[:starting_stack_col].to_i)
    to_coord  = Coordinate.new(params[:to_row].to_i, params[:to_col].to_i)
    result = @game.emergo.move_stack(starting_stack_coord, to_coord, @game.color_for(current_user))

    # If successful, save the game
    if result.success?
      @game.save_emergo! 
    end

    redirect_to game_path(@game), (result.success? ? :notice : :alert) => result.message
  end

  def capture
    # If the game is finished then reject the action and tell the user
    return redirect_to game_path(@game), alert: "This game is over" if @game.status == "finished"
    # If the game is not active, meaning the game has not been accepted, then go back home
    return redirect_to home_path, alert: "The game has not started yet" unless @game.status == "active"

    # Request to capture a stack
    starting_stack_coord  = Coordinate.new(params[:starting_stack_row].to_i, params[:starting_stack_col].to_i)
    capturee_coord  = Coordinate.new(params[:capturee_row].to_i, params[:capturee_col].to_i)
    result = @game.emergo.capture_stack(starting_stack_coord, capturee_coord, @game.color_for(current_user))

    # If successful, save the game
    if result.success?
      @game.save_emergo! 
    end

    redirect_to game_path(@game), (result.success? ? :notice : :alert) => result.message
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
