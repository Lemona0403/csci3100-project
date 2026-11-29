class AddConstraintOnAdmin < ActiveRecord::Migration[7.1]
  def change
    add_index :users, :role, unique: true, where: "role = 2"
  end
end
