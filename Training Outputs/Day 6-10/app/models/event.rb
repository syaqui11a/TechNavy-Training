class Event < ApplicationRecord
  has_many :agenda_items, -> { order(:starts_at, :id) }, inverse_of: :event, dependent: :destroy

  accepts_nested_attributes_for :agenda_items, allow_destroy: true, reject_if: :all_blank

  before_validation :strip_title
  validates :title, presence: true

  private
    def strip_title
      self.title = title&.strip
    end
end
