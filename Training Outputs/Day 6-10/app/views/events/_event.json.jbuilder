json.extract! event, :id, :title, :location, :starts_at, :ends_at, :description, :created_at, :updated_at
json.url event_url(event, format: :json)
