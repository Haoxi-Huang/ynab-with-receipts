class AddYnabBudgetIdToReceipts < ActiveRecord::Migration[8.1]
  class MigrationReceipt < ActiveRecord::Base
    self.table_name = "receipts"
  end

  def up
    add_column :receipts, :ynab_budget_id, :string
    MigrationReceipt.reset_column_information

    # Everything linked so far came from the single configured plan.
    linked = MigrationReceipt.where.not(ynab_transaction_id: nil)
    linked.update_all(ynab_budget_id: AppConfig.ynab_budget_id) if linked.exists?
  end

  def down
    remove_column :receipts, :ynab_budget_id
  end
end
