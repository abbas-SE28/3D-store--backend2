class RemoveIpAddressFromOnlineUsers < ActiveRecord::Migration[8.0]
  def change
    remove_column :online_users, :ip_address, :string
  end
end
