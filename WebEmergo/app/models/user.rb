class User < ApplicationRecord

  # Any listening page will reload automatically when the user changes
  broadcasts_refreshes

  # a user needs both a username and a password, username is not case sensitive
  validates :username, presence: true, uniqueness: { case_sensitive: false }
  validates :password, presence: true

  # always search for username as lowercase, allows us to simplify queries
  normalizes :username, with: ->(name) { name.strip.downcase }

  # all of the users games, no matter what color they are assigned
  def games
    Game.where(black: self).or(Game.where(white: self))
  end
end
