module GamesHelper
  # Takes a coord and checks if a cell is playable to help classify cells
  def cell_playable?(coord)
    (coord.row + coord.col).even?
  end

  # Turns a color symbol (:WHITE / :BLACK) into a display name
  def color_name(color)
    color.to_s.capitalize
  end

  # The opposite color of the one given
  def opposite_color(color)
    color == :WHITE ? :BLACK : :WHITE
  end

  # Username of the player who has the given color in the game
  def username_for_color(game, color)
    color == :WHITE ? game.white.username : game.black.username
  end

  # How many checkers the player of the given color still has in hand
  def checkers_in_hand_for(state, color)
    color == :WHITE ? state.white_checkers_in_hand : state.black_checkers_in_hand
  end

  # Creates a label for a cell given the state and the coordinate of the cell
  def cell_label(state, coord)
    owner = state.cell_owner_at(coord)
    return "" if owner.nil?

    # Extract white and black heights
    white_height, black_height = state.white_height_at(coord), state.black_height_at(coord)

    # Create the label based on the color of the owner
    if owner == :WHITE 
      return "W#{white_height + black_height}/#{black_height}"
    else
      return "B#{white_height + black_height}/#{white_height}"
    end
  end
end
