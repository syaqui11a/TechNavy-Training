require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "requires a title" do
    event = Event.new(title: " ")

    assert_not event.valid?
    assert event.errors[:title].present?
  end

  test "removes agenda items when the event is destroyed" do
    event = Event.create!(title: "Student club meetup", starts_at: 1.day.from_now, ends_at: 2.days.from_now)
    item = event.agenda_items.create!(title: "Check-in", starts_at: Time.current)

    assert_difference("AgendaItem.count", -1) { item.event.destroy! }
    assert_not AgendaItem.exists?(item.id)
  end

  test "requires both times for a new event" do
    event = Event.new(title: "Club meetup")

    assert_not event.valid?
    assert event.errors.added?(:starts_at, :blank)
    assert event.errors.added?(:ends_at, :blank)
  end

  test "rejects past times and impossible calendar dates" do
    event = Event.new(title: "Club meetup", starts_at: 1.day.ago, ends_at: "2099-02-30T09:00")

    assert_not event.valid?
    assert_includes event.errors[:starts_at], "cannot be in the past"
    assert_includes event.errors[:ends_at], "must be a valid date and time"
  end

  test "allows a title edit on an older event with no recorded end time" do
    event = Event.new(title: "Club meetup", starts_at: 1.day.ago)
    event.save!(validate: false)

    assert event.update(title: "Updated club meetup")
  end

  test "limits new descriptions to 200 characters" do
    event = Event.new(title: "Club meetup", starts_at: 1.day.from_now, ends_at: 2.days.from_now)
    event.description = "a" * 200
    assert event.valid?

    event.description += "a"
    assert_not event.valid?
    assert event.errors.added?(:description, :too_long, count: 200)
  end

  test "allows unrelated edits on an event with a legacy long description" do
    description = "Long description\n" * 20
    event = Event.new(title: "Club meetup", starts_at: 1.day.from_now, ends_at: 2.days.from_now, description: description)
    event.save!(validate: false)

    assert event.update(title: "Updated meetup", description: description.gsub("\n", "\r\n"))
    assert_equal description, event.reload.description
    assert_not event.update(description: description + "Extra text")
  end
end
