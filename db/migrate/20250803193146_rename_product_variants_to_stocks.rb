class RenameProductVariantsToStocks < ActiveRecord::Migration[8.0]
  def change
    rename_table :product_variants, :stocks
  end
end
