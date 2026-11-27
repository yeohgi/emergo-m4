require_relative 'src/ActionResult'
require_relative 'src/Board'
require_relative 'src/CaptureValidationContext'
require_relative 'src/Cell'
require_relative 'src/Checker'
require_relative 'src/Coordinate'
require_relative 'src/EmergoDisplay'
require_relative 'src/EmergoInput'
require_relative 'src/EmergoLogic'
require_relative 'src/EmergoSession'
require_relative 'src/GameState'
require_relative 'src/MovementValidationContext'

require_relative 'src/PlacementValidationContext'
require_relative 'src/Player'
require_relative 'src/Stack'

game = EmergoInput.new()
game.start_game()