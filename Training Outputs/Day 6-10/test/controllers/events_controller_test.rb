require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  setup do
    password = "test-password-123"
    user = User.create!(email_address: "events@example.com", password: password)
    post session_path, params: { email_address: user.email_address, password: password }
    @event = Event.create!(title: "Student club meetup", location: "Library", starts_at: 1.day.from_now, ends_at: 2.days.from_now)
  end

  test "should get index" do
    get events_url
    assert_response :success
  end

  test "shows a short description on the dashboard and the full text on the event page" do
    description = "Opening remarks. " * 20 + "Closing notes."
    @event.update_column(:description, description)

    get events_url
    assert_select "#event_#{@event.id} p.line-clamp-3", text: /\AOpening remarks\..*…\z/
    assert_select "#event_#{@event.id} p", text: /Closing notes/, count: 0

    get event_url(@event)
    assert_select "#event_#{@event.id} p", text: description
  end

  test "should get new" do
    get new_event_url
    assert_response :success
    assert_select "textarea[name='event[description]'][maxlength='200']"
  end

  test "should create event" do
    title = "Campus volunteer fair"
    assert_difference("Event.count") do
      post events_url, params: { event: { title: title, location: @event.location, starts_at: @event.starts_at, ends_at: @event.ends_at } }
    end

    assert_redirected_to events_url
  end

  test "should show event" do
    get event_url(@event)
    assert_response :success
  end

  test "shows only the selected event agenda" do
    @event.agenda_items.create!(title: "Check-in", starts_at: Time.current)

    get event_url(@event)
    assert_select "ol li", text: /Check-in/

    other_event = Event.create!(title: "Study group", starts_at: @event.starts_at, ends_at: @event.ends_at)
    get event_url(other_event)
    assert_select "p", text: "No agenda items yet."
  end

  test "should get edit" do
    get edit_event_url(@event), headers: { "Turbo-Frame" => "details_event_#{@event.id}" }
    assert_response :success
    assert_select "turbo-frame#details_event_#{@event.id} form input[name='event[ends_at]']"
    assert_select "turbo-frame#details_event_#{@event.id} input[type=submit][value='Save Changes']"
    assert_select "turbo-frame#details_event_#{@event.id} [data-controller='agenda-form']", count: 0
  end

  test "should update event" do
    patch event_url(@event), params: { event: { description: @event.description, location: @event.location, starts_at: @event.starts_at, title: @event.title } }
    assert_redirected_to event_url(@event)
    follow_redirect!
    assert_select "turbo-frame#details_event_#{@event.id}", text: /Ends/
  end

  test "keeps the inline form open when submitted dates are invalid" do
    frame = "details_event_#{@event.id}"
    patch event_url(@event), params: { event: { title: "Unsaved title", ends_at: @event.starts_at } },
      headers: { "Turbo-Frame" => frame }

    assert_response :unprocessable_content
    assert_select "turbo-frame##{frame} [role=alert]", text: /must be after the start time/
    assert_select "turbo-frame##{frame} input[name='event[ends_at]'][aria-invalid=true]"
    assert_select "turbo-frame##{frame} input[value='Unsaved title']"
    assert_equal "Student club meetup", @event.reload.title
  end

  test "shows one create error beside the actions and marks every invalid field" do
    post events_url, params: { event: { title: "", starts_at: @event.starts_at, ends_at: "" } }

    assert_response :unprocessable_content
    assert_select "form[aria-describedby='event-form-errors'] [role=alert]", count: 1, text: "Please fill in all required fields."
    assert_select "#event-form-errors + div input[value='Create Event']"
    assert_select "input[name='event[title]'][aria-invalid=true]"
    assert_select "input[name='event[ends_at]'][aria-invalid=true]"
    assert_select "input[name='event[starts_at]']:not([aria-invalid])"
  end

  test "creates an event and agenda together and strips the event title" do
    assert_difference({ "Event.count" => 1, "AgendaItem.count" => 1 }) do
      post events_url, params: { event: {
        title: "  Campus book swap  ",
        starts_at: @event.starts_at,
        ends_at: @event.ends_at,
        agenda_items_attributes: {
          "0" => { title: "Doors open", starts_at: @event.starts_at },
          "1" => { title: "", starts_at: "" }
        }
      } }
    end
    assert Event.exists?(title: "Campus book swap")
    assert_redirected_to events_url
    follow_redirect!
    assert_select 'section[aria-labelledby="agenda-heading"] ol li', text: /Doors open.*Campus book swap/m
  end

  test "rejects incomplete agenda items and preserves input" do
    assert_no_difference([ "Event.count", "AgendaItem.count" ]) do
      post events_url, params: { event: {
        title: "Campus book swap",
        starts_at: @event.starts_at,
        ends_at: @event.ends_at,
        agenda_items_attributes: { "0" => { title: "Doors open", starts_at: "" } }
      } }
    end
    assert_response :unprocessable_content
    assert_select "[role=alert]", text: "Please fill in all required fields."
    assert_select 'input[value="Doors open"]'
    assert_select "input[name='event[agenda_items_attributes][0][starts_at]'][aria-invalid=true]"
  end

  test "edits and removes existing agenda items with the event" do
    item = @event.agenda_items.create!(title: "Check-in", starts_at: Time.current)
    other = @event.agenda_items.create!(title: "Welcome", starts_at: Time.current)

    assert_difference("AgendaItem.count", -1) do
      patch event_url(@event), params: { event: {
        agenda_items_attributes: {
          "0" => { id: item.id, title: "Registration" },
          "1" => { id: other.id, _destroy: "1" }
        }
      } }
    end
    assert_redirected_to event_url(@event)
    assert_equal "Registration", item.reload.title
    assert_not AgendaItem.exists?(other.id)
  end

  test "should destroy event" do
    assert_difference("Event.count", -1) do
      delete event_url(@event)
    end

    assert_redirected_to events_url
  end
end
