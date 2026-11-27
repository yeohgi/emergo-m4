class EmergoInput 
    def initialize
        @session = EmergoSession.new()
        @display = EmergoDisplay.new()
        @running = true
    end

    def start_game()
        @display.draw_game(@session.game_state()) # Display board before first prompt
        while @running
            input_string = @display.prompt_user()
            success = handle_action_request(input_string)
            if @running && success # Only clear and show a new game when an action is successful
                @display.draw_game(@session.game_state())
            end
        end
    end

    def quit_game()
        @display.display_message("Game quit.")
        @running = false
    end

    private 
    def handle_action_request(action)
        cleaned = action.strip

        if cleaned =~ /^P\s+(\d+),\s*(\d+)$/i
        coord = Coordinate.new($1.to_i, $2.to_i)
        color = @session.game_state().current_color()
        result = @session.place_checker(coord, color)

        elsif cleaned =~ /^M\s+(\d+),\s*(\d+)\s+(\d+),\s*(\d+)$/i
        from_c = Coordinate.new($1.to_i, $2.to_i)
        to_c = Coordinate.new($3.to_i, $4.to_i)
        color = @session.game_state().current_color()
        result = @session.move_stack(from_c, to_c, color)

        elsif cleaned =~ /^C\s+(\d+),\s*(\d+)\s+(\d+),\s*(\d+)$/i
        capturer_c = Coordinate.new($1.to_i, $2.to_i)
        capturee_c = Coordinate.new($3.to_i, $4.to_i)
        color = @session.game_state().current_color()
        result = @session.capture_stack(capturer_c, capturee_c, color)

        elsif cleaned =~ /^R$/i
        @session.restart_game()
        return true

        elsif cleaned =~ /^Q$/i
        quit_game()
        return true

        elsif cleaned =~ /^H$/i
        @display.display_help()
        return false

        else
        @display.display_help()
        return false
        end

        if result.success?()
            return true
        else
            @display.display_message(result.message())
            return false
        end
    end
end