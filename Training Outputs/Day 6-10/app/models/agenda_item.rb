class AgendaItem < ApplicationRecord
  belongs_to :event, inverse_of: :agenda_items

  validates :title, :starts_at, presence: true
end
