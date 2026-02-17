class AddGiftOrSaleToWorks < ActiveRecord::Migration
  def change
    add_column :works, :gift_or_sale, :date
  end
end
