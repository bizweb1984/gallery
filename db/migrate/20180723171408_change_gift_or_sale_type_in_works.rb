class ChangeGiftOrSaleTypeInWorks < ActiveRecord::Migration
  def change
    change_column :works, :gift_or_sale, :string
  end
end
