class AddConstraintOnClaimMessage < ActiveRecord::Migration[7.1]
  def change
    change_column_null :claims, :message, false
  end
end
