require "minitest/autorun"

%w[coordinate checker stack cell board player action_result placement_validation_context movement_validation_context capture_validation_context emergo_logic game_state emergo_session].each do |name|
  require_relative "../../app/models/#{name}"
end

class EmergoSessionTest < Minitest::Test
  def setup
    @session = EmergoSession.new
  end

  def test_invalid_opening_actions_preserve_the_game
    original = Marshal.dump(@session)
    [[0, 0, :BLACK], [4, 4, :WHITE], [0, 1, :WHITE], [-1, -1, :WHITE], [9, 9, :WHITE]].each do |row, col, color|
      refute @session.place_checker(coord(row, col), color).success?
      assert_equal original, Marshal.dump(@session)
    end
  end

  def test_placement_alternates_players_and_rejects_duplicate_submission
    assert @session.place_checker(coord(0, 0), :WHITE).success?
    assert_equal :BLACK, @session.current_player.color
    assert_equal 11, @session.players.first.checkers_in_hand
    refute @session.place_checker(coord(2, 2), :WHITE).success?
    refute @session.place_checker(coord(0, 0), :BLACK).success?
    assert @session.place_checker(coord(8, 8), :BLACK).success?
    assert_equal :WHITE, @session.current_player.color
    assert_equal 11, @session.players.last.checkers_in_hand
  end

  def test_placement_cannot_feed_an_opponent
    assert @session.place_checker(coord(2, 2), :WHITE).success?
    refute @session.place_checker(coord(3, 3), :BLACK).success?
    assert @session.board.get_cell(coord(3, 3)).empty?
    assert_equal 12, @session.players.last.checkers_in_hand
    assert_equal :BLACK, @session.current_player.color
  end

  def test_shadowpiece_uses_all_remaining_checkers
    @session.players.last.set_checkers(0)
    stack_at(8, 8, :BLACK)
    assert @session.place_checker(coord(0, 0), :WHITE).success?
    assert_equal 12, @session.board.get_cell(coord(0, 0)).stack.white_height
    assert_equal 0, @session.players.first.checkers_in_hand
    assert_equal :MOVE, @session.phase
  end

  def test_moving_preserves_the_whole_stack_and_survives_serialization
    prepare_position(:MOVE)
    stack_at(2, 2, :WHITE, :BLACK)
    stack_at(8, 8, :BLACK)
    assert @session.move_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    restored = Marshal.load(Marshal.dump(@session))
    assert restored.board.get_cell(coord(2, 2)).empty?
    assert_equal [:WHITE, :BLACK], restored.board.get_cell(coord(3, 3)).stack.checkers.map(&:color)
    assert_equal :BLACK, restored.current_player.color
    assert_equal :IN_PROGRESS, restored.game_state.game_result
    assert restored.move_stack(coord(8, 8), coord(7, 7), :BLACK).success?
    assert_equal :WHITE, restored.current_player.color
  end

  def test_invalid_movement_preserves_position_and_turn
    prepare_position(:MOVE)
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :WHITE)
    stack_at(8, 8, :BLACK)
    original = Marshal.dump(@session)
    [[2, 4], [4, 4], [3, 3]].each do |row, col|
      refute @session.move_stack(coord(2, 2), coord(row, col), :WHITE).success?
      assert_equal original, Marshal.dump(@session)
    end
    refute @session.move_stack(coord(8, 8), coord(7, 7), :BLACK).success?
    assert_equal original, Marshal.dump(@session)
  end

  def test_capture_removes_only_the_top_checker_and_reveals_ownership
    prepare_position(:CAPTURE)
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :BLACK, :WHITE)
    stack_at(8, 8, :BLACK)
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    assert_equal :WHITE, @session.board.get_cell(coord(3, 3)).owner
    assert_equal [:WHITE], @session.board.get_cell(coord(3, 3)).stack.checkers.map(&:color)
    assert_equal [:WHITE, :BLACK], @session.board.get_cell(coord(4, 4)).stack.checkers.map(&:color)
    assert @session.board.get_cell(coord(2, 2)).empty?
    assert_equal :BLACK, @session.current_player.color
  end

  def test_chain_capture_persists_and_requires_the_same_stack
    prepare_position(:CAPTURE)
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :BLACK)
    stack_at(5, 5, :BLACK)
    stack_at(0, 0, :WHITE)
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    @session = Marshal.load(Marshal.dump(@session))
    assert_equal :WHITE, @session.current_player.color
    assert_equal :CAPTURE, @session.phase
    assert_equal [4, 4], [@session.chain_capture.coord.row, @session.chain_capture.coord.col]
    original = Marshal.dump(@session)
    refute @session.capture_stack(coord(0, 0), coord(1, 1), :WHITE).success?
    assert_equal original, Marshal.dump(@session)
    assert @session.capture_stack(coord(4, 4), coord(5, 5), :WHITE).success?
    assert_equal :WHITE_WINS, @session.game_state.game_result
    assert_equal 2, @session.board.get_cell(coord(6, 6)).stack.black_height
    assert_nil @session.chain_capture
    refute @session.move_stack(coord(6, 6), coord(7, 7), :WHITE).success?
  end

  def test_capture_has_priority_over_placement
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :BLACK)
    @session.instance_variable_set(:@phase, :CAPTURE)
    refute @session.place_checker(coord(0, 0), :WHITE).success?
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    assert_equal 12, @session.players.first.checkers_in_hand
    assert_equal :IN_PROGRESS, @session.game_state.game_result
  end

  def test_chain_cannot_immediately_recapture_the_previous_stack
    prepare_position(:CAPTURE)
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :BLACK, :BLACK)
    stack_at(5, 5, :BLACK)
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    original = Marshal.dump(@session)
    refute @session.capture_stack(coord(4, 4), coord(3, 3), :WHITE).success?
    assert_equal original, Marshal.dump(@session)
    assert @session.capture_stack(coord(4, 4), coord(5, 5), :WHITE).success?
    assert_equal :IN_PROGRESS, @session.game_state.game_result
  end

  def test_a_blocked_landing_prevents_capture_and_produces_a_draw
    prepare_position(:MOVE)
    stack_at(0, 0, :WHITE)
    stack_at(1, 1, :BLACK)
    stack_at(2, 2, :BLACK)
    assert_equal :DRAW, @session.game_state.game_result
    original = Marshal.dump(@session)
    refute @session.capture_stack(coord(0, 0), coord(1, 1), :WHITE).success?
    assert_equal original, Marshal.dump(@session)
  end

  def test_black_wins_after_capturing_the_final_white_stack
    prepare_position(:CAPTURE)
    @session.instance_variable_set(:@current_player, @session.players.last)
    stack_at(2, 2, :BLACK)
    stack_at(3, 3, :WHITE)
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :BLACK).success?
    assert_equal :BLACK_WINS, @session.game_state.game_result
    assert_equal [:BLACK, :WHITE], @session.board.get_cell(coord(4, 4)).stack.checkers.map(&:color)
  end

  def test_restart_clears_position_and_capture_state
    prepare_position(:CAPTURE)
    stack_at(2, 2, :WHITE)
    stack_at(3, 3, :BLACK)
    stack_at(5, 5, :BLACK)
    assert @session.capture_stack(coord(2, 2), coord(3, 3), :WHITE).success?
    @session.restart_game
    assert @session.board.empty?
    assert_equal [12, 12], @session.players.map(&:checkers_in_hand)
    assert_equal :WHITE, @session.current_player.color
    assert_equal :PLACE, @session.phase
    assert_equal :IN_PROGRESS, @session.game_state.game_result
    assert_nil @session.chain_capture
    assert_nil @session.last_capturee_coord
  end

  private

  def coord(row, col)
    Coordinate.new(row, col)
  end

  def stack_at(row, col, *colors)
    @session.board.get_cell(coord(row, col)).set_stack(Stack.new(colors.map { |color| Checker.new(color) }))
  end

  def prepare_position(phase)
    @session.players.each { |player| player.set_checkers(0) }
    @session.instance_variable_set(:@phase, phase)
  end
end
