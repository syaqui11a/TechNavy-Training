require "test_helper"

class AgendaItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    user = User.create!(email_address: "agenda@example.com", password: "test-password-123")
    post session_path, params: { email_address: user.email_address, password: "test-password-123" }
    @event = Event.create!(title: "Book club", starts_at: 1.day.from_now, ends_at: 2.days.from_now)
    @frame = "agenda_event_#{@event.id}"
    @headers = { "Turbo-Frame" => @frame }
  end

  test "adds, edits, and deletes items through the event agenda frame" do
    get new_event_agenda_item_path(@event), headers: @headers
    assert_response :success
    assert_select "turbo-frame##{@frame} input[name='agenda_item[title]']"

    assert_difference("AgendaItem.count", 1) do
      post event_agenda_items_path(@event), params: { agenda_item: { title: "Welcome", starts_at: @event.starts_at } }, headers: @headers
    end
    assert_redirected_to event_path(@event, anchor: "agenda-heading")
    item = @event.agenda_items.find_by!(title: "Welcome")

    get edit_event_agenda_item_path(@event, item), headers: @headers
    assert_response :success
    assert_select "turbo-frame##{@frame} li input[value='Welcome']"

    patch event_agenda_item_path(@event, item), params: { agenda_item: { title: "Introductions" } }, headers: @headers
    assert_redirected_to event_path(@event, anchor: "agenda-heading")
    assert_equal "Introductions", item.reload.title

    assert_difference("AgendaItem.count", -1) do
      delete event_agenda_item_path(@event, item), headers: @headers
    end
    assert_redirected_to event_path(@event, anchor: "agenda-heading")
  end

  test "preserves an invalid agenda draft in the agenda frame" do
    assert_no_difference("AgendaItem.count") do
      post event_agenda_items_path(@event), params: { agenda_item: { title: "Welcome", starts_at: "" } }, headers: @headers
    end
    assert_response :unprocessable_content
    assert_select "turbo-frame##{@frame} [role=alert]", text: "Please fill in all required fields."
    assert_select "turbo-frame##{@frame} #agenda-form-error + div input[type=submit]"
    assert_select "turbo-frame##{@frame} input[name='agenda_item[starts_at]'][aria-invalid=true]"
    assert_select "turbo-frame##{@frame} input[value='Welcome']"
  end

  test "cannot edit an agenda item through another event" do
    other_event = Event.create!(title: "Planning", starts_at: 1.day.from_now, ends_at: 2.days.from_now)
    item = other_event.agenda_items.create!(title: "Check-in", starts_at: other_event.starts_at)

    patch event_agenda_item_path(@event, item), params: { agenda_item: { title: "Changed" } }, headers: @headers

    assert_response :not_found
    assert_equal "Check-in", item.reload.title
  end

  test "saves completion and renders the checked state in the agenda frame" do
    item = @event.agenda_items.create!(title: "Welcome", starts_at: @event.starts_at)
    path = event_agenda_item_path(@event, item)
    assert_not item.completed?

    patch path, params: { agenda_item: { completed: "1" } }, headers: @headers
    assert_redirected_to event_path(@event, anchor: "agenda-heading")
    assert item.reload.completed?
    follow_redirect! headers: @headers
    assert_select "turbo-frame##{@frame} input[type=checkbox][checked][aria-label='Mark Welcome incomplete']"

    patch path, params: { agenda_item: { completed: "0" } }, headers: @headers
    assert_redirected_to event_path(@event, anchor: "agenda-heading")
    assert_not item.reload.completed?
  end

  test "saves completion from the dashboard and shares the state with event details" do
    item = @event.agenda_items.create!(title: "Welcome", starts_at: @event.starts_at)
    headers = { "Turbo-Frame" => "dashboard_agenda" }

    patch event_agenda_item_path(@event, item), params: { from_dashboard: "1", agenda_item: { completed: "1" } }, headers: headers
    assert_redirected_to events_path(anchor: "agenda-heading")
    assert item.reload.completed?
    follow_redirect! headers: headers
    assert_select "turbo-frame#dashboard_agenda input[type=checkbox][checked][aria-label='Mark Welcome incomplete']"

    get event_path(@event)
    assert_select "turbo-frame##{@frame} input[type=checkbox][checked]"
  end
end
