class User < ApplicationRecord

  # a user needs both a username and a password, username is not case sensitive
  validates :username, presence: true, uniqueness: { case_sensitive: false }
  validates :password, presence: true
  
end
