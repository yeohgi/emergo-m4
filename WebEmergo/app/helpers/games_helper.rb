module GamesHelper
  # Takes a coord and checks if a cell is playable to help classify cells
  def cell_playable?(coord)
    (coord.row + coord.col).even?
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
