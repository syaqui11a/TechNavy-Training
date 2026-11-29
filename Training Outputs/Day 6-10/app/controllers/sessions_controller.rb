class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Try again later." }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      destination = after_authentication_url
      reset_session
      start_new_session_for user
      redirect_to destination, notice: "Signed in successfully.", status: :see_other
    else
      redirect_to new_session_path, alert: "Email address or password is incorrect.", status: :see_other
    end
  end

  def destroy
    terminate_session
    reset_session
    redirect_to new_session_path, notice: "Signed out.", status: :see_other
  end
end
