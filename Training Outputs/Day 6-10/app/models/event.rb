class Event < ApplicationRecord
  has_many :agenda_items, -> { order(:starts_at, :id) }, inverse_of: :event, dependent: :destroy

  validates :title, presence: true
end
