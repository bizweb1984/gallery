namespace :photo do
  desc 'Scan unslice zoomable photo and slice it'
  task check_for_zoomable: :environment do
    Photo.zoomable.find_each(&:check_for_zoomable)
  end
end
