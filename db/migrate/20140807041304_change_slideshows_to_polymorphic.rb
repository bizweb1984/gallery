class ChangeSlideshowsToPolymorphic < ActiveRecord::Migration
  def up
    rename_column :slideshows, :work_id, :sourceable_id
    add_column :slideshows, :sourceable_type, :string
    Slideshow.find_each do |slideshow|
      slideshow.update_attribute(:sourceable_type, "Work")
    end
  end

  def down
    remove_column :slideshows, :sourceable_type, :string
    rename_column :slideshows, :sourceable_id, :work_id
  end
end
