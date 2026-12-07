class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> {
    redirect_to new_session_path, flash: { sign_in_error: "Too many attempts. Try again later." }, status: :see_other
  }

  def new
  end

  def create
    credentials = params.permit(:email_address, :password)
    @email_address = credentials[:email_address].to_s.strip
    password = credentials[:password]
    @sign_in_errors = {}
    @sign_in_errors[:password] = t("forms.required_fields") if password.blank?

    if @email_address.empty?
      @sign_in_errors[:email_address] = t("forms.required_fields")
    elsif !URI::MailTo::EMAIL_REGEXP.match?(@email_address)
      @sign_in_errors[:email_address] = "Enter a valid email address."
    end
    if @sign_in_errors.any?
      render :new, status: :unprocessable_content
    elsif user = User.authenticate_by(email_address: @email_address, password: password)
      destination = after_authentication_url
      reset_session
      start_new_session_for user
      redirect_to destination, notice: "Signed in successfully.", status: :see_other
    else
      message = "Email address or password is incorrect."
      @sign_in_errors = { email_address: message, password: message }
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    reset_session
    redirect_to new_session_path, notice: "Signed out.", status: :see_other
  end
end
