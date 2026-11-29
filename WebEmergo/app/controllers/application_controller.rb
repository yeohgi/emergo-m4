class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Require a signed in user on everypage except those that declare "skip_before_action :require_login"
  before_action :require_login

  # This method lets views call current_user too, not just controllers
  helper_method :current_user

  private

  # Find the signed-in user from the session, nil if nobody is signed in
  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  # Redirect to sign in page if the current user is not signed in on pages that require it
  def require_login
    redirect_to signin_path, alert: "Please sign in first" if current_user.nil?
  end
end
