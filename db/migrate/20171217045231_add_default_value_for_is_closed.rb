class AddDefaultValueForIsClosed < ActiveRecord::Migration
  def change
    change_column :venues, :is_closed, :boolean, default: false
  end
end
