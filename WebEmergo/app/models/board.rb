class Board
    # This constructor assigns @size, and creates a two dimensional array of cells (@size x @size).
    # NOTE: The size of the board is hardcoded inside the constructor; there are no parameters.
    def initialize()
        @size = 9
        @cells = Array.new(@size) { Array.new(@size, nil) }
        
        for x in 0..@size - 1
            for y in 0..@size - 1
                @cells[x][y] = Cell.new(Coordinate.new(x, y))
            end
        end

    end

    # This method is a getter for the @size variable.
    def size()
        return @size
    end

    # This method takes an unverified coordinate on the board and returns a cell if one exists. 
    # If a cell does not exist it returns nil.
    def get_cell(coord)
        if coord.row < 0 || coord.row >= @size || coord.col < 0 || coord.col >= @size
            return nil
        end
        
        return @cells[coord.row][coord.col]
    end

    # This method takes a color and returns a two-dimensional array of the number of that color checkers on each cell.
    # This method is used by EmergoSession to create GameState’s.
    def cell_heights(color)
        cell_counts = Array.new(@size) { Array.new(@size, 0) }

        for x in 0..@size - 1 
            for y in 0..@size - 1
                stack = @cells[x][y].stack()
                
                if stack.nil?
                    cell_counts[x][y] = 0 
                elsif color == :WHITE
                    cell_counts[x][y] = stack.white_height()
                else 
                    cell_counts[x][y] = stack.black_height()
                end
            end
        end

        return cell_counts
    end

    # This method returns a two-dimensional array of the top checker on each stack in each cell. 
    # An empty cell is represented by nil. This method is used by EmergoSession to create GameState’s.
    def cell_owners() 
        cell_owners = Array.new(@size) { Array.new(@size, nil) }

        for x in 0..@size - 1
            for y in 0..@size - 1   
                owner = @cells[x][y].owner()

                if !owner.nil?
                    cell_owners[x][y] = owner                     
                end
            end
        end

        return cell_owners
    end

    # This method loops through every cell on the board and removes the assigned stack
    # from the cell using the method +cell.remove_stack. This is used by the EmergoSession to restart the game
    def clear()
        for x in 0..@size - 1
            for y in 0..@size - 1
                @cells[x][y].remove_stack()
            end
        end
    end

    # This method determines whether the board is empty so that we can stop the player 
    # from placing a checker in the center of the board on the first turn of the game.
    def empty?()
        for x in 0..@size - 1
            for y in 0..@size - 1
                if @cells[x][y].empty?() == false
                    return false
                end
            end
        end

        return true
    end

    # This method calculates if @coord1 is diagonally adjacent to @coord2 in all four directions. 
    # It returns true if the two coordinates are diagonally adjacent, from these conditions:
        # the difference between @coord1’s row and @coord2’s row must be ± 1, AND
        # the difference between @coord1’s col and @coord2’s col must be ± 1.
    # Otherwise it returns false.
    def diagonally_adjacent?(coord1, coord2)
        row_diff = (coord1.row - coord2.row).abs()
        col_diff = (coord1.col - coord2.col).abs()

        if row_diff == 1 && col_diff == 1
            return true
        end

        return false
    end
end