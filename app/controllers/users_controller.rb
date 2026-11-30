class UsersController < ApplicationController
  skip_before_action :verify_authenticity_token, if: -> { request.format.json? }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      reset_session
      session[:user_id] = @user.id
      respond_to do |format|
        format.html { redirect_to root_path, notice: "Your account has been created." }
        format.json { render json: { token: auth_token_for(@user) }, status: :created }
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.json do
          render json: {
            message: @user.errors.full_messages.to_sentence,
            errors: @user.errors.to_hash
          }, status: :unprocessable_entity
        end
      end
    end
  end

  private

  def user_params
    attributes =
      if request.format.json?
        params.permit(
          :name,
          :email,
          :password,
          :country,
          :organisation,
          :purpose,
          :purpose_for_download,
          :position
        )
      else
        params.expect(
          user: [
            :name,
            :email,
            :password,
            :country,
            :organisation,
            :purpose_for_download,
            :position
          ]
        )
      end

    attributes[:purpose_for_download] ||= attributes.delete(:purpose)
    attributes
  end
end
