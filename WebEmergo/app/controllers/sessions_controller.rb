class SessionsController < ApplicationController

  # The user does not need to be logged in on signin, signup, or signout
  skip_before_action :require_login

  def new
  end

  def create

    user = User.find_by(username: params[:username])

    if user == nil
      redirect_to signin_path, alert: "User does not exist, please sign up"
    elsif user.password != params[:password]
      redirect_to signin_path, alert: "Password is incorrect"
    else
      session[:user_id] = user.id
      redirect_to signin_path, notice: "Successfully logged in as #{user.username}"
    end

  end

  def destroy
    session.delete(:user_id)
    redirect_to signin_path, notice: "Signed out"
  end
end
