class CreateArticleComments < ActiveRecord::Migration[8.1]
  def change
    create_table :article_comments do |table|
      table.references :user, null: false, foreign_key: true
      table.string :subject, null: false
      table.text :body, null: false
      table.timestamps
    end
    add_index :article_comments, [:subject, :created_at]
  end
end
