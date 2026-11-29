class UpdateRoleCheck < ActiveRecord::Migration[7.1]
  def change
    remove_check_constraint :users, name: "role_check_for_user"

    add_check_constraint :users,
                        "(role = 2 AND facility_id IS NULL) OR " \
                        "(role = 1 AND facility_id IS NOT NULL) OR " \
                        "(role = 0 AND facility_id IS NULL)" \
  end
end
