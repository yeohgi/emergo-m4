require "minitest/autorun"
require "erb"
require "cgi"
require_relative "../../app/helpers/games_helper"

%w[coordinate checker stack cell board player action_result placement_validation_context movement_validation_context capture_validation_context emergo_logic game_state emergo_session].each do |name|
  require_relative "../../app/models/#{name}"
end

class GameResultDisplayTest < Minitest::Test
  include GamesHelper

  PlayerAccount = Struct.new(:username)
  GameAccounts = Struct.new(:white, :black) do
    def inviter
      white
    end

    def invitee
      black
    end
  end

  # Render the actual template with lightweight stand-ins for Rails URL/form helpers.
  # This tests display branches without a Rails server or database.
  class Page
    include GamesHelper

    def initialize(game, state, viewer_color)
      @game = game
      @state = state
      @current_user_color = viewer_color
      @starting_stack = nil
    end

    def render
      ERB.new(File.read(File.expand_path("../../app/views/games/show.html.erb", __dir__))).result(binding)
    end

    def turbo_stream_from(*)
      ""
    end

    def content_for(*)
      nil
    end

    def alert
      nil
    end

    def notice
      nil
    end

    def link_to(label, path, **options)
      "<a href=\"#{path}\">#{CGI.escapeHTML(label.to_s)}</a>"
    end

    def button_to(label, path, **options)
      "<form action=\"#{path}\"><button>#{CGI.escapeHTML(label.to_s)}</button></form>"
    end

    def rules_path
      "/rules"
    end

    def home_path
      "/home"
    end

    def game_path(*)
      "/games/1"
    end

    def place_game_path(*)
      "/games/1/place"
    end

    def move_game_path(*)
      "/games/1/move"
    end

    def capture_game_path(*)
      "/games/1/capture"
    end
  end

  def setup
    @game = GameAccounts.new(PlayerAccount.new("Alice"), PlayerAccount.new("Bob"))
    @session = EmergoSession.new
  end

  def state(result, phase = :PLACE)
    GameState.new(@session.board, nil, @session.current_player, result, @session.players, phase)
  end

  def test_only_terminal_results_are_finished
    [:WHITE_WINS, :BLACK_WINS, :DRAW].each { |result| assert finished_game?(state(result)) }
    refute finished_game?(state(:IN_PROGRESS))
  end

  def test_white_winner_is_the_white_account_even_when_black_invited
    reversed_game = GameAccounts.new(PlayerAccount.new("Guest"), PlayerAccount.new("Host"))
    assert_equal "White (Guest) wins.", game_result_text(reversed_game, state(:WHITE_WINS))
  end

  def test_black_winner_names_the_black_account
    assert_equal "Black (Bob) wins.", game_result_text(@game, state(:BLACK_WINS))
  end

  def test_draw_has_no_winner
    assert_equal "The game is a draw.", game_result_text(@game, state(:DRAW))
    assert_nil game_result_text(@game, state(:IN_PROGRESS))
  end

  def test_ongoing_game_keeps_turn_and_placement_controls
    html = Page.new(@game, @session.game_state, :WHITE).render
    assert_includes html, "Current turn:"
    assert_includes html, "/games/1/place"
    refute_includes html, "Game over:"
    assert_includes html, "Your checkers in hand"
    assert_includes html, "Opponent's checkers in hand"
  end

  def test_all_results_replace_turn_and_hide_controls_for_both_viewers
    [:WHITE_WINS, :BLACK_WINS, :DRAW].product([:WHITE, :BLACK]).each do |result, viewer|
      html = Page.new(@game, state(result), viewer).render
      assert_includes html, game_result_text(@game, state(result))
      assert_includes html, 'role="status"'
      refute_includes html, "Current turn:"
      refute_includes html, "<form"
      refute_match(%r{href="/games/1}, html)
      assert_includes html, "Your checkers in hand"
      assert_includes html, "Opponent's checkers in hand"
    end
  end

  def test_finished_capture_phase_does_not_request_another_capture
    html = Page.new(@game, state(:DRAW, :CAPTURE), :WHITE).render
    refute_includes html, "must capture"
    refute_includes html, "<form"
    assert_includes html, "The game is a draw."
  end

  def test_occupied_stacks_remain_visible_without_play_links_after_game_end
    @session.board.get_cell(Coordinate.new(0, 0)).set_stack(Stack.new([Checker.new(:WHITE), Checker.new(:BLACK)]))
    html = Page.new(@game, state(:WHITE_WINS, :MOVE), :WHITE).render
    assert_includes html, "W2/1"
    refute_match(%r{href="/games/1}, html)
    refute_includes html, "<form"
  end
end
