module GamesHelper
  # Takes a coord and checks if a cell is playable to help classify cells
  def cell_playable?(coord)
    (coord.row + coord.col).even?
  end

  #If true, if the capturer, highlight in greend during CAPTURE phase
  def must_capture_cell?(state, viewer_color, coord)
    return false unless state.current_phase == :CAPTURE && state.current_color == viewer_color

    chain = state.chain_capture_cell
    return chain.row == coord.row && chain.col == coord.col if chain

    capture_targets(state, viewer_color, coord).any?
  end

  #If true, Once a possible capturer cell is clcicked,  possible captured are now red.
  def capture_target_cell?(state, viewer_color, starting_stack, coord)
    return false unless starting_stack && state.current_phase == :CAPTURE && state.current_color == viewer_color
    return false unless must_capture_cell?(state, viewer_color, starting_stack)

    capture_targets(state, viewer_color, starting_stack).include?([coord.row, coord.col])
  end

  # [row, col] of each opponent stack that the stack at from_coord could jump over: a diagonal
  # neighbour owned by the opponent with an empty cell directly beyond it (board state only).
  def capture_targets(state, viewer_color, from_coord)
    return [] unless state.cell_owner_at(from_coord) == viewer_color

    rows, cols = state.board_size
    opponent = opposite_color(viewer_color)
    [-1, 1].product([-1, 1]).filter_map do |dr, dc|
      near_r, near_c = from_coord.row + dr, from_coord.col + dc
      far_r,  far_c  = from_coord.row + 2 * dr, from_coord.col + 2 * dc
      next unless far_r.between?(0, rows - 1) && far_c.between?(0, cols - 1)

      if state.cell_owner_at(Coordinate.new(near_r, near_c)) == opponent &&
         state.cell_owner_at(Coordinate.new(far_r, far_c)).nil?
        [near_r, near_c]
      end
    end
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

  def finished_game?(state)
    [:WHITE_WINS, :BLACK_WINS, :DRAW].include?(state.game_result)
  end

  def game_result_text(game, state)
    case state.game_result
    when :WHITE_WINS
      "White (#{username_for_color(game, :WHITE)}) wins."
    when :BLACK_WINS
      "Black (#{username_for_color(game, :BLACK)}) wins."
    when :DRAW
      "The game is a draw."
    end
  end
  
  # Draws the top checker of the stack on a cell, in the owner's colour. The top number is how many
  # checkers in the stack belong to the owner, the bottom number is how many belong to the opponent.
  # Returns an empty string if the cell has no stack.
  def cell_checker(state, coord)
    owner = state.cell_owner_at(coord)
    return "" if owner.nil?

    white_height, black_height = state.white_height_at(coord), state.black_height_at(coord)
    owner_count, opponent_count = owner == :WHITE ? [white_height, black_height] : [black_height, white_height]

    opponent = opposite_color(owner)

    # Each number sits on a chip in the colour of the side it counts
    content_tag(:span, class: "board-checker #{owner.to_s.downcase}") do
      content_tag(:span, owner_count, class: "count-chip #{owner.to_s.downcase}") +
        content_tag(:span, opponent_count, class: "count-chip #{opponent.to_s.downcase}")
    end
  end
end
