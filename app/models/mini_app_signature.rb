class MiniAppSignature < ApplicationRecord
  belongs_to :mini_app_petition
  belongs_to :mini_app_journal

  validates :mini_app_journal_id, uniqueness: { scope: :mini_app_petition_id }
end
