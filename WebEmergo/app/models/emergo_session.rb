class EmergoSession

  attr_reader :board, :players, :phase, :current_player, :chain_capture, :last_capturee_coord
  def initialize
    @board = Board.new

    @players = [
      Player.new(:WHITE, 12),
      Player.new(:BLACK, 12)
    ]
    @current_player = @players[0] # White
    @logic = EmergoLogic.new(@board)

    @phase = :PLACE
    @game_result = :IN_PROGRESS
    @chain_capture = nil
    @last_capturee_coord = nil
  end

  def place_checker(coord, color)
    requesting_player = get_player(color)
    context = PlacementValidationContext.new(@current_player, @phase, coord, requesting_player)

    valid = @logic.validate_place_checker(context)

    if valid != nil
      result = create_action_result(false, valid)
      return result
    elsif game_over? == true
      result = create_action_result(false, "Game Over")
      return result
    else
      result = create_action_result(true, "Checker Placed")
    end

    opposite = color == :BLACK ? :WHITE : :BLACK
    opposite_player = get_player(opposite)
    opponent_hand = opposite_player.checkers_in_hand()
    acting_hand = requesting_player.checkers_in_hand()

    if opponent_hand == 0 && acting_hand > 1
      stackArray = requesting_player.remove_checkers(acting_hand)
    else
      stackArray = requesting_player.remove_checkers(1)
    end

    newStack = Stack.new(stackArray)

    cell = @board.get_cell(coord)

    cell.set_stack(newStack)

    switch_turns

    update_phase

    result
  end

  def move_stack(from_coord, to_coord, color)
    requesting_player = get_player(color)
    context = MovementValidationContext.new(@current_player, @phase, to_coord, from_coord, requesting_player)

    valid = @logic.validate_move_stack(context)

    if valid != nil
      result = create_action_result(false, valid)
      return result
    elsif game_over? == true
      result = create_action_result(false, "Game Over")
      return result
    else
      result = create_action_result(true, "Stack Moved")
    end

    from_cell = @board.get_cell(from_coord)
    to_cell = @board.get_cell(to_coord)

    stack = from_cell.remove_stack()
    to_cell.set_stack(stack)

    switch_turns

    update_phase

    result



  end

  def capture_stack(capturer_coord, capturee_coord, color)
    requesting_player = get_player(color)
    context = CaptureValidationContext.new(@current_player, @phase, capturer_coord, capturee_coord, requesting_player, @chain_capture, @last_capturee_coord)
    valid = @logic.validate_capture_stack(context)

    if valid != nil
      result = create_action_result(false, valid)
      return result
    elsif game_over? == true
      result = create_action_result(false, "Game Over")
      return result
    else
      result = create_action_result(true, "Stack Captured")
    end

    capturer_cell = @board.get_cell(capturer_coord)
    capturee_cell = @board.get_cell(capturee_coord)

    capturer_stack = capturer_cell.stack()
    capturee_stack = capturee_cell.stack()

    capturee_x = capturee_coord.row()
    capturee_y = capturee_coord.col()

    capturer_x = capturer_coord.row()
    capturer_y = capturer_coord.col()

    landing_x = capturee_x + (capturee_x - capturer_x)
    landing_y = capturee_y + (capturee_y - capturer_y)

    landing_coord = Coordinate.new(landing_x, landing_y)
    landing_cell = @board.get_cell(landing_coord)

    prisoner = capturee_stack.remove_top_checker()
    capturer_stack.add_bottom_checker(prisoner)

    stackempty = capturee_stack.empty?()

    if stackempty
      capturee_cell.remove_stack()
    end

    stack = capturer_cell.remove_stack()
    landing_cell.set_stack(stack)

    @last_capturee_coord = capturee_coord
    @chain_capture = landing_cell

    canCap = @logic.can_chain_capture?(landing_cell, @last_capturee_coord)

    if canCap == false
      switch_turns
      @last_capturee_coord = nil
      @chain_capture = nil
    end

    update_phase

    result
  end

  def game_state()
    game_result = @logic.game_result(@players, @current_player)
    GameState.new(@board, @chain_capture, @current_player, game_result, @players, @phase)
  end

  def restart_game()
    @board.clear()
    @last_capturee_coord = nil
    @chain_capture = nil
    @players[0].set_checkers(12)
    @players[1].set_checkers(12)
    @current_player = get_player(:WHITE)
    @phase = :PLACE
    @game_result = :IN_PROGRESS
    nil
  end

  def game_over?()
    @game_result = @logic.game_result(@players, @current_player)
    if @game_result == :IN_PROGRESS
      false
    else
      true
    end
  end


  private

  def switch_turns()
    @current_player = @players.find { |player| player.color != @current_player.color }
    @current_player.color
  end

  def get_player(color)
    @players.find { |player| player.color == color }
  end

  def create_action_result (success, message)
    ActionResult.new(success, message)
  end

  def update_phase()
    @phase = @logic.determine_phase(@current_player)
  end


end
