require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "requires a title" do
    event = Event.new(title: " ")

    assert_not event.valid?
    assert event.errors[:title].present?
  end

  test "removes agenda items when the event is destroyed" do
    event = Event.create!(title: "Student club meetup")
    item = event.agenda_items.create!(title: "Check-in", starts_at: Time.current)

    assert_difference("AgendaItem.count", -1) { item.event.destroy! }
    assert_not AgendaItem.exists?(item.id)
  end
end
