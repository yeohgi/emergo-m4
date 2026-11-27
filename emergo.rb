# from rails app
require_relative 'WebEmergo/app/models/action_result'
require_relative 'WebEmergo/app/models/board'
require_relative 'WebEmergo/app/models/capture_validation_context'
require_relative 'WebEmergo/app/models/cell'
require_relative 'WebEmergo/app/models/checker'
require_relative 'WebEmergo/app/models/coordinate'
require_relative 'WebEmergo/app/models/emergo_logic'
require_relative 'WebEmergo/app/models/emergo_session'
require_relative 'WebEmergo/app/models/game_state'
require_relative 'WebEmergo/app/models/movement_validation_context'
require_relative 'WebEmergo/app/models/placement_validation_context'
require_relative 'WebEmergo/app/models/player'
require_relative 'WebEmergo/app/models/stack'

# terminal specific
require_relative 'src/EmergoDisplay'
require_relative 'src/EmergoInput'

game = EmergoInput.new()
game.start_game()