require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "registration creates an account and starts a session" do
    assert_difference("User.count", 1) do
      post registration_url, params: {
        user: {
          name: "Alex User",
          email: "  Alex@Example.com ",
          password: "a-secure-password",
          country: "Malawi",
          organisation: "Example Org",
          purpose_for_download: "Research",
          position: "Analyst"
        }
      }
    end

    user = User.last
    assert_equal "alex@example.com", user.email
    assert user.authenticate("a-secure-password")
    assert_redirected_to root_url
  end

  test "registration rejects missing required information" do
    assert_no_difference("User.count") do
      post registration_url, params: {
        user: {
          name: "Alex User",
          email: "alex@example.com",
          password: "a-secure-password"
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "JSON registration accepts the frontend payload and returns an auth token" do
    assert_difference("User.count", 1) do
      post registration_url, as: :json, params: {
        name: "Alex User",
        email: "alex@example.com",
        password: "a-secure-password",
        country: "Malawi",
        organisation: "Example Org",
        purpose: "Research",
        position: "Analyst"
      }
    end

    assert_response :created
    assert_predicate response.parsed_body["token"], :present?
    assert_equal "Research", User.last.purpose_for_download
  end

  test "JSON registration returns validation errors" do
    post registration_url, as: :json, params: {
      name: "Alex User",
      email: "alex@example.com",
      password: "short",
      country: "Malawi",
      organisation: "Example Org",
      purpose: "Research",
      position: "Analyst"
    }

    assert_response :unprocessable_entity
    assert_predicate response.parsed_body["message"], :present?
  end
end
