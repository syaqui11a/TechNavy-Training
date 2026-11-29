require "test_helper"

class AgendaItemTest < ActiveSupport::TestCase
  test "requires a title, start time, and event" do
    item = AgendaItem.new

    assert_not item.valid?
    assert item.errors[:title].present?
    assert item.errors[:starts_at].present?
    assert item.errors[:event].present?
  end
end
