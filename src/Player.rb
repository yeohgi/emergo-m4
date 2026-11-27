class Player
    # This constructor assigns @color and @checkers using the provided parameters. 
    # It assigns @checkers to a new array of @color checkers of size @num_checkers.
    def initialize(color, num_checkers)
        @color = color
        @checkers = Array.new(num_checkers) { Checker.new(@color) }
    end

    # This is a getter for @color variable.
    def color()
        return @color
    end

    # This method counts how many checkers the player has in their hand and returns its value.
    def checkers_in_hand()
        count = 0
        for checker in @checkers
            if !checker.nil?
                count += 1
            end
        end

        return count
    end
    
    # This method removes amount checkers from the player's hand. 
    # It returns the checker(s) removed from the player's hand.
    def remove_checkers(amount)
        return @checkers.pop(amount)      
    end
 
    # This method sets the amount of checkers in a player's hand corresponding to the player's color. 
    # This is used by the EmergoSession to restart the game and give players back their checkers.
    def set_checkers(amount)
        @checkers = Array.new(amount) { Checker.new(@color) }
    end
end