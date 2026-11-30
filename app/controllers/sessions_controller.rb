class SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token, if: -> { request.format.json? }

  def new
  end

  def create
    credentials =
      if request.format.json?
        params.permit(:email, :password)
      else
        params.expect(session: [ :email, :password ])
      end
    user = User.find_by(email: credentials[:email].to_s.strip.downcase)

    if user&.authenticate(credentials[:password])
      reset_session
      session[:user_id] = user.id
      respond_to do |format|
        format.html { redirect_to root_path, notice: "You are now logged in." }
        format.json { render json: { token: auth_token_for(user) }, status: :ok }
      end
    else
      flash.now[:alert] = "Invalid email or password."
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.json do
          render json: { message: "Invalid email or password." },
            status: :unauthorized
        end
      end
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "You have been logged out."
  end
end
