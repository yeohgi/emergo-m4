class RulesController < ApplicationController
  # Static page explaining the rules of the game
  def show
    # Send the user back to the page they came from,
    # otherwise fall back to home
    referer = request.referer
    @back_path = referer if referer.present? && URI.parse(referer).host == request.host
    @back_path ||= home_path
  rescue URI::InvalidURIError
    @back_path = home_path
  end
end
