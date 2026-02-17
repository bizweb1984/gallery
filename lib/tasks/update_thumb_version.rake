namespace :photo do
  desc 'update thumb version'
  task update_thumb_version: :environment do
    Photo.find_each do |photo|
      begin
        if photo.photo
          imageWidth = ::MiniMagick::Image.open(photo.photo.thumb.url)[:width]
          imageHeight = ::MiniMagick::Image.open(photo.photo.thumb.url)[:height]
          if imageWidth != 150 || imageHeight != 150
            photo.photo.cache_stored_file!
            photo.photo.recreate_versions!(:thumb)
            puts "\033[32m#{photo.photo.url(:thumb)}\033[0m"
            photo.save!
          else
            puts "\033[2m image with 150px dimession\033[0m"
          end
        else
          puts "\033[2m no image\033[0m"
        end
      rescue
        next
      end
    end
    # photo = Photo.first
    # if photo.photo
    #   photo.photo.cache_stored_file!
    #   photo.photo.recreate_versions!(:thumb)
    #   photo.save!
    # end
  end
end
