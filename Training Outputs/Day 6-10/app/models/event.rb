class Event < ApplicationRecord
  DESCRIPTION_LIMIT = 200

  has_many :agenda_items, -> { order(:starts_at, :id) }, inverse_of: :event, dependent: :destroy

  accepts_nested_attributes_for :agenda_items, allow_destroy: true, reject_if: :all_blank

  before_validation :strip_title
  normalizes :description, with: ->(value) { value.gsub(/\r\n?/, "\n") }
  validates :title, presence: true
  validates :description, length: { maximum: DESCRIPTION_LIMIT }, if: :description_content_changed?
  validate :validate_schedule

  private
    def description_content_changed?
      new_record? || description != description_in_database&.gsub(/\r\n?/, "\n")
    end

    def validate_schedule
      times = %i[starts_at ends_at]
      schedule_changed = new_record? || times.any? { |attribute| will_save_change_to_attribute?(attribute) }
      now = Time.current

      times.each do |attribute|
        value = self[attribute]
        input = read_attribute_before_type_cast(attribute)

        if input.present? && (value.nil? || invalid_datetime_input?(input))
          errors.add(attribute, "must be a valid date and time")
        elsif schedule_changed && value.nil?
          errors.add(attribute, :blank)
        elsif value && (new_record? || will_save_change_to_attribute?(attribute)) && value < now
          errors.add(attribute, "cannot be in the past")
        end
      end

      if schedule_changed && starts_at && ends_at && ends_at <= starts_at
        errors.add(:ends_at, "must be after the start time")
      end
    end

    def invalid_datetime_input?(input)
      return false unless input.is_a?(String)

      parts = Date._parse(input, false)
      year, month, day, hour, minute = parts.values_at(:year, :mon, :mday, :hour, :min)
      [year, month, day, hour, minute].any?(&:nil?) ||
        !Date.valid_date?(year, month, day) ||
        !(0..23).cover?(hour) || !(0..59).cover?(minute) || !(0..59).cover?(parts.fetch(:sec, 0))
    end

    def strip_title
      self.title = title&.strip
    end
end
