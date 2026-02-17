class AddDelayAndTransitionTimeToSlideshows < ActiveRecord::Migration
  def change
    add_column :slideshows, :delay_time, :integer
    add_column :slideshows, :transition_time, :integer
  end
end
