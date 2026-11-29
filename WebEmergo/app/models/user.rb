class User < ApplicationRecord

  # a user needs both a username and a password, username is not case sensitive
  validates :username, presence: true, uniqueness: { case_sensitive: false }
  validates :password, presence: true

  # always search for username as lowercase, allows us to simplify queries
  normalizes :username, with: ->(name) { name.strip.downcase }

end
