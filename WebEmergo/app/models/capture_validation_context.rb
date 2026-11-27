class CaptureValidationContext

    # ------------------------------------------------------------------------
    # public interface:
    # ------------------------------------------------------------------------
    def initialize(current_player, phase, capturer_coord, capturee_coord, requesting_player, chain_capture, last_capturee_coord)
        @current_player = current_player
        @phase = phase
        @capturer_coord = capturer_coord
        @capturee_coord = capturee_coord
        @requesting_player = requesting_player
        @chain_capture = chain_capture
        @last_capturee_coord = last_capturee_coord
    end


    # Public Methods

    def current_player()
        return @current_player
    end

    def get_phase()
        return @phase
    end

    def capturer_coord()
        return @capturer_coord
    end

    def capturee_stack()
        return @capturee_coord
    end

    def requesting_player()
        return @requesting_player
    end

    def chain_capture()
        return @chain_capture
    end

    def last_capture_coord()
        return @last_capturee_coord
    end

    # Private Methods (N/A)

end # CaptureValidationContext

