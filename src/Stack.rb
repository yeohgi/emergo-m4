class Stack
    # This constructor assigns @checkers using the provided parameter.
    def initialize(checkers)
        @checkers = checkers
    end

    # This is a getter for @checkers variables.
    def checkers()
        return @checkers
    end

    # This method returns the top color’s checker indicating the owner of the stack.
    def owner()
        return @checkers[0].color()
    end

    # This method removes the top checker of the stack and returns it.
    def remove_top_checker()
        return @checkers.shift()
    end

    # This method adds a checker to the bottom of a stack, increasing either white_height or black_height.
    def add_bottom_checker(checker)
        @checkers.push(checker)
    end
    
    # This method returns false if a stack has any checkers.
    def empty?()
        return @checkers.empty?()
    end

    # This method returns the number of white checkers in the stack
    def white_height()
        white_count = 0
        for checker in @checkers
            if checker.color() == :WHITE
                white_count += 1
            end
        end

        return white_count
    end

    # This method returns the number of black checkers in the stack.
    def black_height()
        black_count = 0
        for checker in @checkers
            if checker.color() == :BLACK
                black_count += 1
            end
        end

        return black_count
    end
end