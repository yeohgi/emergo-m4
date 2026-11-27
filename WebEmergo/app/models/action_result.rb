class ActionResult
    attr_reader :success, :message
    def initialize(success, message)
        @success=success
        @message=message
    end

    def success?()
        return @success
    end

    def message?()
        return @message
    end

end