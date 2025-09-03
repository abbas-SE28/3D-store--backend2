class AddDetailFieldsToOnlineUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :online_users, :ip_address, :string
    add_column :online_users, :user_agent, :text
    add_column :online_users, :path, :string
    add_column :online_users, :method, :string
  end
end
