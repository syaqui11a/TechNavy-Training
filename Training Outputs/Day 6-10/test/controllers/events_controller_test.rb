require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  setup do
    password = "test-password-123"
    user = User.create!(email_address: "events@example.com", password: password)
    post session_path, params: { email_address: user.email_address, password: password }
    @event = Event.create!(title: "Student club meetup", location: "Library", starts_at: Time.current)
  end

  test "should get index" do
    get events_url
    assert_response :success
  end

  test "should get new" do
    get new_event_url
    assert_response :success
  end

  test "should create event" do
    title = "Campus volunteer fair"
    assert_difference("Event.count") do
      post events_url, params: { event: { title: title, location: @event.location, starts_at: @event.starts_at } }
    end

    assert_redirected_to event_url(Event.find_by!(title: title))
  end

  test "should show event" do
    get event_url(@event)
    assert_response :success
  end

  test "shows only the selected event agenda" do
    @event.agenda_items.create!(title: "Check-in", starts_at: Time.current)

    get event_url(@event)
    assert_select "ol li", text: /Check-in/

    other_event = Event.create!(title: "Study group")
    get event_url(other_event)
    assert_select "p", text: "No agenda items yet."
  end

  test "should get edit" do
    get edit_event_url(@event)
    assert_response :success
  end

  test "should update event" do
    patch event_url(@event), params: { event: { description: @event.description, location: @event.location, starts_at: @event.starts_at, title: @event.title } }
    assert_redirected_to event_url(@event)
  end

  test "should destroy event" do
    assert_difference("Event.count", -1) do
      delete event_url(@event)
    end

    assert_redirected_to events_url
  end
end
