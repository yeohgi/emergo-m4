
class EmergoLogic

    # ------------------------------------------------------------------------
    # public interface:
    # ------------------------------------------------------------------------
    def initialize(board)
        @board = board
    end

    # This method validates whether the player’s request to place a checker
    # on the game board is a valid move within the rules of Emergo.
    def validate_place_checker(context)
        phase = context.get_phase
        if !matching_phase(phase, :PLACE)
            return "This action is invalid, the game phase is not placement."
        end
        if !validate_player_color(context.current_player, context.requesting_player)
            return "This action is invalid, it is not #{context.requesting_player.color}'s turn"
        end
        if !cell_playable?(context.coord)
            return "This action is invalid, a checker cannot be placed on this cell in Emergo, #{context.coord}."
        end
        if cell_occupied?(context.coord)
            return "A checker cannot be placed on this cell as a stack already occupies it."
        end
        if feeding?(context.coord, context.requesting_player)
            return "This action is invalid, requested placement would feed the opponent."
        end
        if !valid_first_placement?(context.coord)
            return "This action is invalid, players may not place a checker in the center on the board on the first turn."
        end
        nil
    end

    # This method validates whether the player’s request to move a stack on
    # the game board is a valid move within the rules of Emergo.
    def validate_move_stack(context)
        phase = context.get_phase
        if !matching_phase(phase, :MOVE)
            return "This action is invalid, the game phase is not movement."
        end
        if !validate_player_color(context.current_player, context.requesting_player)
            return "This action is invalid, it is not #{context.requesting_player.color}'s turn"
        end        
        return validate_move_jump(context.from_coord, context.to_coord, context.requesting_player)
    end

    # This method must validate whether the player's request to capture an
    # opponent's stack on the game board is a valid move within the rules
    # of Emergo.
    def validate_capture_stack(context)
        if !validate_player_color(context.current_player, context.requesting_player)
            return "This action is invalid, it is not #{context.requesting_player.color}'s turn"
        end
        if !matching_phase(context.get_phase, :CAPTURE)
            return "This action is invalid, the game phase is not in capturing."
        end
        if !matches_chain_capture_coord?(context.capturer_coord, context.chain_capture)
            return "This action is invalid, player must move the stack located at #{context.chain_capture.coord} to continue a chain capture."
        end
        validate_capture_jump(context.capturer_coord, context.capturee_stack,
                              context.last_capture_coord, context.requesting_player.color)
    end

    # This method must determine what phase the game is in. This dictates what
    # moves are allowed within that phase in the rules of Emergo.
    def determine_phase(current_player)
        return :CAPTURE if can_player_capture?(current_player.color)
        return :PLACE if current_player.checkers_in_hand > 0
        :MOVE
    end

    # The method checks if the stack at the provided cell is able to capture
    # another stack.
    def can_chain_capture?(cell, last_capturee_coord)
        can_stack_capture?(cell, last_capturee_coord)
    end

    # This method checks if the game has ended to return the current result of
    # the game board.
    def game_result(players, current_player)
        white_stacks = black_stacks = 0  
        
        # count number of stacks each color has
        @board.cell_owners.each do |col|
            white_stacks += col.count(:WHITE)
            black_stacks += col.count(:BLACK)
        end

        # count how many checkers each player has in their hand
        white_hand = players.find { |player| player.color == :WHITE }.checkers_in_hand
        black_hand = players.find { |player| player.color == :BLACK }.checkers_in_hand

        # if a player has no more checkers and stacks they lose
        return :BLACK_WINS if white_stacks == 0 && white_hand == 0
        return :WHITE_WINS if black_stacks == 0 && black_hand == 0

        # if neither player has lost check for a draw
        return :DRAW if draw_if_no_win?(current_player)
        :IN_PROGRESS
    end

    # ------------------------------------------------------------------------
    private
    # ------------------------------------------------------------------------

    def cell_playable?(coord)
        row = coord.row
        col = coord.col
        [row, col].each do |pos|
            return false if (pos < 0 || pos >= @board.size)
        end
        return false if (row + col) % 2 == 1
        true
    end

    def cell_occupied?(coord)
        cell = @board.get_cell(coord)
        cell.nil? ? true : !cell.empty?
    end

    def matching_phase(current_phase, phase)
        current_phase == phase
    end

    def feeding?(placement_coord, requesting_player)
        opponent_color = opposite_color(requesting_player.color)
        return false if can_player_capture?(opponent_color)
        row = placement_coord.row
        col = placement_coord.col
        [1, -1].each do |x|
            [1, -1].each do |y|
                diagonal_coord = Coordinate.new(row + y, col + x)
                next if !color_stack_on_cell?(opponent_color, diagonal_coord)
                return true if empty_cell_across_capturee?(diagonal_coord, placement_coord)
            end
        end
        false
    end

    def validate_player_color(current_player, requesting_player)
        requesting_player.color == current_player.color
    end

    def valid_first_placement?(coord)
        return true if !@board.empty?
        coord.row != 4 || coord.col != 4
    end

    def color_stack_on_cell?(color, coord)
        cell = @board.get_cell(coord)
        !cell.nil? && cell.owner == color
    end

    def verify_diagonal_adjacency?(coord1, coord2)
        [coord1, coord2].each do |coord|
            return false if !cell_playable?(coord)
        end
        @board.diagonally_adjacent?(coord1, coord2)
    end

    def empty_cell_across_capturee?(capturer_coord, capturee_coord)
        delta_x = capturee_coord.col - capturer_coord.col
        delta_y = capturee_coord.row - capturer_coord.row
        across_x = capturee_coord.col + delta_x
        across_y = capturee_coord.row + delta_y
        landing_coord = Coordinate.new(across_y, across_x)
        landing_cell = @board.get_cell(landing_coord)
        landing_cell.nil? ? false : landing_cell.empty?
    end

    def opposite_color(color)
        return :WHITE if color == :BLACK
        :BLACK
    end

    def draw_if_no_win?(player)
        phase = determine_phase(player)
        return false if phase != :MOVE
        color = player.color
        owners = @board.cell_owners
        for x in 0..(@board.size - 1)
            for y in 0..(@board.size - 1)
                next if owners[y][x] != color
                cell_coord = Coordinate.new(y, x)
                [1, -1].each do |dx|
                    [1, -1].each do |dy|
                        diagonal_coord = Coordinate.new(y + dy, x + dx)
                        next if !verify_diagonal_adjacency?(cell_coord, diagonal_coord)
                        result = validate_move_jump(cell_coord, diagonal_coord, player)
                        return false if result.nil?
                    end
                end
            end
        end
        true
    end

    def can_player_capture?(player_color)
        for x in 0..(@board.size - 1)
            for y in 0..(@board.size - 1)
                coord = Coordinate.new(y, x)
                next if !cell_playable?(coord)
                cell = @board.get_cell(coord)
                next if cell.owner != player_color
                return true if can_stack_capture?(cell, nil)
            end
        end
        false
    end

    def can_stack_capture?(cell, last_capturee_coord)
        coords = cell.coord
        color = cell.owner
        col = coords.col
        row = coords.row
        [1, -1].each do |x|
            [1, -1].each do |y|
                diagonal_coord = Coordinate.new(row + y, col + x)
                next if !verify_diagonal_adjacency?(coords, diagonal_coord)
                result = validate_capture_jump(coords, diagonal_coord,
                                               last_capturee_coord, color)
                return true if result.nil?
            end
        end
        false
    end

    def matches_chain_capture_coord?(capturer_coord, chain_capture)
        return true if chain_capture.nil?
        capturer_coord.row == chain_capture.coord.row && capturer_coord.col == chain_capture.coord.col
    end

    def validate_capture_jump(capturer_coord, capturee_coord,
                              last_capturee_coord, player_color)
        if !last_capturee_coord.nil? && capturee_coord.row == last_capturee_coord.row && capturee_coord.col == last_capturee_coord.col
            return "A chain capture cannot jump back over to the stack it just captured at #{capturee_coord}."
        end
        if !verify_diagonal_adjacency?(capturer_coord, capturee_coord)
            return "The capturer and capture are not diagonally adjacent."
        end
        if !color_stack_on_cell?(player_color, capturer_coord)
            return "The player does not own a stack on the coordinate #{capturer_coord}."
        end
        if !color_stack_on_cell?(opposite_color(player_color), capturee_coord)
            return "The opponent does not own a stack on the coordinate #{capturee_coord}."
        end
        if !empty_cell_across_capturee?(capturer_coord, capturee_coord)
            return "The space across the capturee is not empty."
        end
        nil
    end

    def validate_move_jump(from_coord, to_coord, player)
        if !color_stack_on_cell?(player.color, from_coord)
            return "This action is invalid, the player does not own a stack on this cell."
        end
        if !verify_diagonal_adjacency?(from_coord, to_coord)
            return "The coordinate #{to_coord} cannot be moved to that location as it is not diagonal to #{from_coord}"
        end
        if cell_occupied?(to_coord)
            return "This stack at #{from_coord} cannot be moved to that location #{to_coord} as that cell is already occupied."
        end
        nil
    end

end # EmergoLogic

