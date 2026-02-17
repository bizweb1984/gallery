namespace :photo do
  desc 'add_thumb_position_to_photos'
  task add_thumb_position: :environment do
    Work.find_each do |work|
      work.photos.each_with_index do |photo, i|
        photo.update_attributes(thumb_position: i)
      end
    end
  end
end
