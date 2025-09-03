class CreateCategories < ActiveRecord::Migration[7.1]
    def change
      create_table :categories do |t|
        t.string :name, null: false, index: { unique: true }
        t.text :description
        t.boolean :is_active, default: true, null: false, index: true
  
        t.timestamps
      end
    end
  end 