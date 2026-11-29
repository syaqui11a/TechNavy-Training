class CreateAgendaItems < ActiveRecord::Migration[8.1]
  def change
    create_table :agenda_items do |t|
      t.references :event, null: false, foreign_key: true
      t.string :title, null: false
      t.datetime :starts_at, null: false

      t.timestamps
    end
  end
end
