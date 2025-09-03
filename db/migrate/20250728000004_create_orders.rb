class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.string :order_number, null: false, limit: 20
      t.references :user, null: true, foreign_key: true
      t.string :customer_name, null: false
      t.string :customer_phone, null: false
      t.text :delivery_address, null: false
      t.decimal :total_amount, precision: 12, scale: 2, null: false
      t.string :status, null: false, default: 'pending'
      t.string :fulfillment_status, null: false, default: 'unfulfilled'
      t.string :payment_method, default: 'cash_on_delivery'
      t.text :notes
      t.timestamps

      t.index :order_number, unique: true
      t.index :status
      t.index :customer_phone
      t.index [:status, :fulfillment_status]
    end
  end
end 