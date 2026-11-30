class Game < ApplicationRecord

  # Declares 'white' and 'black' users (for example the ones used in color_for(user))
  belongs_to :black, class_name: "User"
  belongs_to :white, class_name: "User"

  validate :different_players

  # Marshal turns any object into a string of bytes and vice versa. Using it we can store the state of a game of Emergo
  # Load a game of Emergo if one exists. Otherwise, make a new game
  def emergo
    if @emergo == nil
      @emergo = emergo_data ? Marshal.load(emergo_data) : EmergoSession.new
    end
    @emergo
  end

  # Save a game of emergo using Marshal.dump
  def save_emergo!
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

  private

  # Validation check so that the same user is not both black and white in the same game
  def different_players
    errors.add(:base, "A user cannot play against themselves") if black_id == white_id
  end
end
