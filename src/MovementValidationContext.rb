class MovementValidationContext

    # ------------------------------------------------------------------------
    # public interface:
    # ------------------------------------------------------------------------
    def initialize(current_player, phase, to_coord, from_coord, requesting_player)
        @current_player = current_player
        @phase = phase
        @to_coord = to_coord
        @from_coord = from_coord
        @requesting_player = requesting_player
    end


    # Public Methods

    def current_player()
        return @current_player
    end

    def get_phase()
        return @phase
    end

    def to_coord()
        return @to_coord
    end

    def from_coord()
        return @from_coord
    end

    def requesting_player()
        return @requesting_player
    end

    # Private Methods (N/A)

end # MovementValidationContext

