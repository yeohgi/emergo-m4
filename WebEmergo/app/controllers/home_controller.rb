class HomeController < ApplicationController
  def index
    # The users games as different categories
    @incoming = current_user.games.where(status: "pending").where.not(inviter: current_user)
    @outgoing = Game.where(inviter: current_user, status: "pending")
    @active   = current_user.games.where(status: "active")
    @finished = current_user.games.where(status: "finished")
  end
end
