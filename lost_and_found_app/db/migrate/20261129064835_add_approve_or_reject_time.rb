class AddApproveOrRejectTime < ActiveRecord::Migration[7.1]
  def change
    add_column :claims, :resolved_at, :datetime
  end
end
