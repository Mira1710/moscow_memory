class LinkJournalsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :mini_app_journals, :user, foreign_key: true, index: { unique: true }
  end
end
