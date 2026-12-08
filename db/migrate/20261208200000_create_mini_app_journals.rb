class CreateMiniAppJournals < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_app_journals do |t|
      t.string :visitor_token, null: false
      t.string :mode, null: false, default: "online"
      t.jsonb :completed_stops, null: false, default: []
      t.datetime :signed_at
      t.timestamps
    end
    add_index :mini_app_journals, :visitor_token, unique: true
    create_table :mini_app_observations do |t|
      t.references :mini_app_journal, null: false, foreign_key: true
      t.string :stop_key, null: false
      t.text :body, null: false
      t.string :photo
      t.timestamps
    end
  end
end
