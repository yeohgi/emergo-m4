class Cell
    # This constructor assigns @coord using the provided coordinate parameter, 
    # and assigns @stack to be nil since the cell is considered empty when initialized.
    def initialize(coord)
        @coord = coord
        @stack = nil
    end

    # This method is a getter for the @coord variable.
    def coord()
        return @coord
    end
    
    # This method checks if a stack rests on the cell. If a stack does
    # not rest on the cell then the cell is considered to be empty.
    def empty?()
        return @stack.nil?
    end

    # This method is a getter for the @stack variable
    def stack()
        return @stack
    end

    # This method is a setter for the @stack variable.
    def set_stack(stack)
        @stack = stack
    end

    # This method removes the stack that rests on this cell if one
    # exists, making the cell empty. It returns the stack that was removed
    def remove_stack()
        if @stack.nil?
            return nil
        end
        
        tmp_stack = @stack
        @stack = nil

        return tmp_stack
    end


    # This method returns to the top color of the stack placed on this cell if one exists. 
    # This determines the owner of the cell. If there is no stack on the cell 
    # then there is no owner and the method returns nil.
    def owner()
        if @stack.nil?
            return nil
        end

        return @stack.owner()
    end

end