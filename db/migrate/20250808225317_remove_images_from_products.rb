class RemoveImagesFromProducts < ActiveRecord::Migration[8.0]
  def change
    remove_column :products, :images, :json
  end
end
