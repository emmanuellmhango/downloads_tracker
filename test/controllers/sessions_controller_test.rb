require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Alex User",
      email: "alex@example.com",
      password: "a-secure-password",
      country: "Malawi",
      organisation: "Example Org",
      purpose_for_download: "Research",
      position: "Analyst"
    )
  end

  test "login accepts a valid email and password" do
    post login_url, params: { session: { email: "ALEX@example.com", password: "a-secure-password" } }

    assert_redirected_to root_url
    follow_redirect!
    assert_response :success
  end

  test "JSON login accepts the frontend payload and returns an auth token" do
    post login_url, as: :json, params: {
      email: "ALEX@example.com",
      password: "a-secure-password"
    }

    assert_response :ok
    assert_predicate response.parsed_body["token"], :present?
  end

  test "JSON login rejects invalid credentials with a message" do
    post login_url, as: :json, params: {
      email: @user.email,
      password: "incorrect-password"
    }

    assert_response :unauthorized
    assert_equal "Invalid email or password.", response.parsed_body["message"]
  end

  test "login rejects an invalid password" do
    post login_url, params: { session: { email: @user.email, password: "incorrect-password" } }

    assert_response :unprocessable_entity
    assert_select '[role="alert"]', "Invalid email or password."
  end

  test "logout clears the session" do
    post login_url, params: { session: { email: @user.email, password: "a-secure-password" } }
    delete logout_url

    assert_redirected_to login_url
    follow_redirect!
    assert_response :success
  end
end
