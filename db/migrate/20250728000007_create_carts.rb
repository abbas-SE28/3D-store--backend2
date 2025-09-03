class CreateCarts < ActiveRecord::Migration[8.0]
  def change
    create_table :carts do |t|
      t.string :cart_id, null: false
      t.references :user, null: true, foreign_key: true
      t.string :status, null: false, default: 'active'
      t.timestamps
    end

    add_index :carts, :cart_id, unique: true
    add_index :carts, [:user_id, :status]
    add_index :carts, :status
    add_index :carts, :updated_at
  end
end 