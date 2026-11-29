require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @password = "test-password-123"
    @user = User.create!(email_address: "student@example.com", password: @password)
  end

  test "requires sign-in for event pages and writes" do
    get new_event_path
    assert_redirected_to new_session_path

    assert_no_difference("Event.count") do
      post events_path, params: { event: { title: "Private event" } }
    end
    assert_redirected_to new_session_path

    assert_difference("Session.count", 1) do
      post session_path, params: { email_address: @user.email_address, password: @password }
    end
    assert_redirected_to new_event_path
    follow_redirect!
    assert_response :success
    assert_select "[role=status]", text: "Signed in successfully."
  end

  test "shows an error without creating a session for an incorrect password" do
    assert_no_difference("Session.count") do
      post session_path, params: { email_address: @user.email_address, password: "wrong-password" }
    end
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "[role=alert]", text: "Email address or password is incorrect."
  end

  test "signs out and revokes the server-side session" do
    post session_path, params: { email_address: @user.email_address, password: @password }
    assert_redirected_to root_path
    follow_redirect!
    assert_select "button", text: "Sign out"

    assert_difference("Session.count", -1) { delete session_path }
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "[role=status]", text: "Signed out."
    assert_select "button", text: "Sign out", count: 0

    get root_path
    assert_redirected_to new_session_path
  end
end
