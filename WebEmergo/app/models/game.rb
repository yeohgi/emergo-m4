class Game < ApplicationRecord

  # Any listening page will reload automatically when the game changes
  broadcasts_refreshes

  # Declares 'white' and 'black' users (for example the ones used in color_for(user))
  # Added touch: true here, whenever the game is saved touch makes it so that both players updated_at will be updated.
  # What this does is trigger the broadcasts_refreshes in user.rb, which will refresh the home page because it listens with <%= turbo_stream_from current_user %>.
  belongs_to :black, class_name: "User", touch: true
  belongs_to :white, class_name: "User", touch: true
  belongs_to :inviter, class_name: "User"

  validate :different_players

  # The invitee is the opponent of the inviter
  def invitee
    opponent_for(inviter)
  end

  # Marshal turns any object into a string of bytes and vice versa. Using it we can store the state of a game of Emergo
  # Load the saved EmergoSession if there is one. Otherwise, make a new one
  def emergo
    if @emergo == nil
      @emergo = emergo_data ? Marshal.load(emergo_data) : EmergoSession.new
    end
    @emergo
  end

  # Save a game of emergo using Marshal.dump
  def save_emergo!
    # If a game is game over, change its status to finished
    self.status = "finished" if emergo.game_over?
    # Save the game
    update!(emergo_data: Marshal.dump(emergo))
  end

  # Takes a user and checks if they are the white or black user defined at the top of this model
  def color_for(user)
    if user == white
      :WHITE
    elsif user == black
      :BLACK
    end
  end

  # Takes a user and uses white and black variables to get their opponent for the game
  def opponent_for(user)
    user == white ? black : white
  end

  private

  # Validation check so that the same user is not both black and white in the same game
  def different_players
    errors.add(:base, "A user cannot play against themselves") if black_id == white_id
  end
end
