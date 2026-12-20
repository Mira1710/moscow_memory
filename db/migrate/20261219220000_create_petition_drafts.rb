class CreatePetitionDrafts < ActiveRecord::Migration[8.1]
  def change
    create_table :petition_drafts do |t|
      t.references :user, null: false, foreign_key: true
      t.jsonb :data, default: {}, null: false
      t.jsonb :files, default: [], null: false
      t.integer :step, default: 1, null: false
      t.datetime :submitted_at
      t.timestamps
    end
  end
end
