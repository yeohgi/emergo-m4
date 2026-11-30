class Move < ApplicationRecord
  KINDS = %w[place move capture].freeze
  COLORS = %w[WHITE BLACK].freeze

  belongs_to :game

  #prevent multiple of the same moves from existing
  validates :seq, presence: true, uniqueness: { scope: :game_id }
  #match the allowed kinds and colors as above
  validates :kind, inclusion: { in: KINDS }
  validates :color, inclusion: { in: COLORS }
  #need destination coords
  validates :to_row, :to_col, presence: true
  #if our "kind" is place, there's no beginning coordinate
  validates :from_row, :from_col, presence: true, unless: -> { kind == "place" }

  #a helper method that our from coord to a coord object
  def from_coord
    from_row.nil? ? nil : Coordinate.new(from_row, from_col)
  end
  #same for to_coord
  def to_coord
    Coordinate.new(to_row, to_col)
  end

  #apply this move to an EmergoSession (the game logic). Returns the ActionResult.
  #this is what calls the model in gameplay
  def apply_to(session)
    color_sym = color.to_sym
    case kind
    when "place"   then session.place_checker(to_coord, color_sym)
    when "move"    then session.move_stack(from_coord, to_coord, color_sym)
    when "capture" then session.capture_stack(from_coord, to_coord, color_sym)
    end
  end
end
