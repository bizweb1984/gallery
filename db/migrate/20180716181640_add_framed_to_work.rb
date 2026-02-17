class AddFramedToWork < ActiveRecord::Migration
  def change
    add_column :works, :framed, :string
  end
end
