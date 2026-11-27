class Coordinate
    # This constructor assigns @row and @col using the provided row and col parameters
    def initialize(row, col)
        @row = row
        @col = col
    end

    # This method is a getter for @row.
    def row()
        return @row
    end

    # This method is a getter for @col.
    def col()
        return @col
    end 

    def to_s()
        "#{@row},#{@col}"
    end
end