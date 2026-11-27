class PlacementValidationContext

    # ------------------------------------------------------------------------
    # public interface:
    # ------------------------------------------------------------------------
    def initialize(current_player, phase, coord, requesting_player)
        @current_player = current_player
        @phase = phase
        @coord = coord
        @requesting_player = requesting_player
    end


    # Public Methods

    def current_player()
        return @current_player
    end

    def get_phase()
        return @phase
    end

    def coord()
        return @coord
    end

    def requesting_player()
        return @requesting_player
    end

    # Private Methods (N/A)

end # PlacementValidationContext

