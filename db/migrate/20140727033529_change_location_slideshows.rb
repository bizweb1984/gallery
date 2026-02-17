class ChangeLocationSlideshows < ActiveRecord::Migration
  def up
    add_column :slideshows, :place, :integer, :default => 0
    Slideshow.find_each do |slideshow|
      if slideshow.location == "works"
        slideshow.place = :works
      else
        slideshow.place = :home
      end
      slideshow.save
    end
    remove_column :slideshows, :location, :string
  end

  def down
    add_column :slideshows, :location, :string
    Slideshow.find_each do |slideshow|
      if slideshow.works?
        slideshow.location = "works"
      else
        slideshow.location = "home"
      end
      slideshow.save
    end
    remove_column :slideshows, :place, :integer, :default => 0
  end
end
