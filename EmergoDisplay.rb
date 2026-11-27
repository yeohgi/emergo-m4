class EmergoDisplay
    WIDTH = 6
    def initialize #empty so done?
    end

    def prompt_user
        print "Input Action:\n>> " ##double check ui, think this is right?
        gets.chomp
    end

    def draw_game(game_state) #refresh the canvas and draw the game board and status panel
        refresh_canvas()
        draw_game_board(game_state)
        draw_status_panel(game_state)
    end

    def display_help() #done
        puts "To place a checker: P <placement coordinate> (Ex. P 0,0)"
        puts "To move a stack: M <from_coordinate> <to_coordinate> (Ex. M 0,0 1,1)"
        puts "To capture a stack: C <capturer_coordinate> <capturee_coordinate> (Ex. C 1,1 2,2)"
        puts "To restart the game: R"
        puts "To quit the game: Q"
    end

    def display_message(err_msg) #done??
        puts "\n--- Error Message ---"
        puts err_msg
        puts "-------------------\n"
    end

    private
    def draw_game_board(game_state) #corrected and used to actual functions required!! my bad

        size = board_size(game_state)
        puts "\n--- Game Board ---"
        border = '   +' + (['-' * WIDTH] * size).join('+') + '+'
        puts ('   ' + size.times.map { |col| col.to_s.center(WIDTH) }.join(' ')).rstrip
        puts border
        size.times do |row|
            cells = size.times.map do |col|
                coord = Coordinate.new(row, col)
                @current_coord = coord
                format_checker(game_state).center(WIDTH)
            end
            puts "#{row} |" + cells.join('|') + '|'
            puts border
        end
    end

    def draw_status_panel(game_state) #adjusted to display results and called format_player
        result_text = case game_state.game_result.to_s.upcase
            when 'WHITE_WINS'
                'White wins!'
            when 'BLACK_WINS'
                'Black wins!'
            when 'DRAW'
                'Draw.'
            else
                'In progress.'
            end
        puts "\n--- Game Status ---"
        puts "Phase: #{game_state.current_phase}"
        puts "Turn: #{game_state.current_color}"
        puts format_player(game_state) #format player call isntead
        puts "Game status: #{result_text}"
        puts "-------------------\n"
    end

    def display_welcome_screen() #done
        puts <<~TEXT
        Welcome to Emergo.
        Objective: capture all opponent's pieces.
        Win: capture all opposing stacks.
        Draw: no legal moves left.

        Rules
        - The top checker of a stack owns it and may move it.
        - Phases: PLACE checkers, then MOVE stacks.
        - White goes first, cannot place in the center on the first move.
        - Capture by jumping diagonally onto an empty cell, take top checker as prisoner.
        - Capturing is mandatory, continue a chain if possible (no going backwards).

        Commands
        - place     type: row,col
        - move      type: row,col(from) row,col(to)
        - capture   type: row,col(capturer) row,col(capturee)
        - help      show these instructions again
        - restart   restart the game
        - quit      end the program

        Board Legend
        - blank     = empty playable cell
        - ##        = unplayable cell
        - W1/0      = White on top, amount 1, prisoners 0
        - B2/1      = Black on top, amount 2, prisoners 1
    TEXT
    end

    def format_checker(game_state) #changed for it to be stack, should be right now?
        coord = @current_coord

        return '##' unless (coord.row + coord.col).even?
        owner = game_state.cell_owner_at(coord)
        return '  ' if owner.nil?
        white_height = game_state.white_height_at(coord)
        black_height = game_state.black_height_at(coord)
        total = white_height + black_height

        if owner.to_s.upcase == 'WHITE'
            "W#{total}/#{black_height}"
        elsif owner.to_s.upcase == 'BLACK'
            "B#{total}/#{white_height}"
        else
            ''
        end

    end

    def format_player(game_state) #changed argument to game_state instead of gameState bc i suspect that was a typo in the document
        "White hand: #{game_state.white_checkers_in_hand} | Black hand: #{game_state.black_checkers_in_hand}" 
    end

    def refresh_canvas() #done
        system("clear") || system("cls")
    end

    def board_size(game_state) #just grabs the first integar aka the # of rows
        game_state.board_size.first
    end
end