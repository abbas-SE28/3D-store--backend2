class RemoveActiveUsersIndex < ActiveRecord::Migration[8.0]
  def change
    remove_index :online_users, name: 'idx_online_users_active'
  end
end
