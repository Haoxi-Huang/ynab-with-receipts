class Receipt < ApplicationRecord
  belongs_to :user
  has_one_attached :image

  validates :image, presence: true
  validates :receipt_date, presence: true

  scope :linked,   -> { where.not(ynab_transaction_id: nil) }
  scope :unlinked, -> { where(ynab_transaction_id: nil) }
  scope :recent,   -> { order(receipt_date: :desc) }

  # Linked receipts without a saved plan belong to the default plan.
  def self.linked_transaction_ids(budget_id)
    budget_ids = budget_id == AppConfig.ynab_budget_id ? [budget_id, nil] : [budget_id]
    linked.where(ynab_budget_id: budget_ids).pluck(:ynab_transaction_id)
  end

  def linked?
    ynab_transaction_id.present?
  end

  def backed_up?
    drive_file_id.present?
  end

  def drive_filename
    ext = image.attached? ? File.extname(image.filename.to_s) : ".jpg"
    date_str = receipt_date.strftime("%Y.%m.%d")
    vendor = store_name.presence || "Unknown"
    "#{date_str} #{vendor}#{ext}"
  end

  def ynab_amount_dollars
    return nil unless ynab_amount
    ynab_amount / 1000.0
  end
end
