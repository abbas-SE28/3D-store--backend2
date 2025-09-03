class CreateOnlineUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :online_users do |t|
      t.integer :user_id, null: true            # NULL for guest users
      t.string :session_id, null: false
      t.datetime :last_seen_at, null: false

      t.timestamps
    end

    # Indexes for performance
    add_index :online_users, [:user_id, :session_id], unique: true, name: 'idx_online_users_user_session'
    add_index :online_users, :last_seen_at, name: 'idx_online_users_last_seen'
    
    # Partial index for active users (SQLite compatible)
    add_index :online_users, :last_seen_at, 
              where: "last_seen_at > datetime('now', '-5 minutes')",
              name: 'idx_online_users_active'
  end
end
