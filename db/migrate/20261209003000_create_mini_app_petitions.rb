class CreateMiniAppPetitions < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_app_petitions do |t|
      t.references :place, foreign_key: true
      t.references :mini_app_journal, foreign_key: true
      t.string :seed_key
      t.string :title, null: false
      t.string :place_name, null: false
      t.string :address, null: false
      t.text :description, null: false
      t.string :petition_url
      t.integer :demo_supporters_count, null: false, default: 0
      t.timestamps
    end

    add_index :mini_app_petitions, :seed_key, unique: true

    create_table :mini_app_signatures do |t|
      t.references :mini_app_petition, null: false, foreign_key: true
      t.references :mini_app_journal, null: false, foreign_key: true
      t.timestamps
    end

    add_index :mini_app_signatures,
      [:mini_app_petition_id, :mini_app_journal_id],
      unique: true,
      name: "index_mini_app_signatures_on_petition_and_journal"
  end
end
