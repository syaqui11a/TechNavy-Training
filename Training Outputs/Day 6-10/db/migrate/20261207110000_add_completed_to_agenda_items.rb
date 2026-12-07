class AddCompletedToAgendaItems < ActiveRecord::Migration[8.1]
  def change
    add_column :agenda_items, :completed, :boolean, default: false, null: false
  end
end
