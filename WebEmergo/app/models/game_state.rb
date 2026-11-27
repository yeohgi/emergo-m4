class GameState

    attr_reader :white_checkers_in_hand, :black_checkers_in_hand, :current_color, :current_phase, :game_result, :chain_capture_cell
    #Initializing using board, player and current player information, as well as passed params
    def initialize(board, chain_capture, current_player, game_result, players, phase)
        @cell_owners =  board.cell_owners()
        @white_heights= board.cell_heights(:WHITE)
        @black_heights= board.cell_heights(:BLACK)
        @white_checkers_in_hand = players[0].checkers_in_hand()
        @black_checkers_in_hand = players[1].checkers_in_hand()
        if chain_capture != nil
            @chain_capture_cell=chain_capture.coord()
        else 
            @chain_capture_cell=nil
        end
        @current_color=current_player.color()
        @current_phase=phase
        @game_result=game_result

    end

    #Returns the board_size through getting length of row size and column
    def board_size()
        row_size=@cell_owners[0].length
        column_size=@cell_owners.length
        return row_size, column_size
    end 

    #Returns the cell_owner at designated coordinate
    def cell_owner_at(coord)
        cell_owner=@cell_owners[coord.row()][coord.col()]
    end

    #Returns the amount of white pieces on a given cell
    def white_height_at(coord)
        white_height=@white_heights[coord.row()][coord.col()]
    end

    #Returns the amount of black pieces on a given cell
    def black_height_at(coord)
        black_height=@black_heights[coord.row()][coord.col()]
    end

end