namespace :work do
  desc 'add_sort_weight_to_works'
  task add_sort_weight: :environment do
    Work.find_each do |work|
      weight = work.work_sort_weight || work.build_work_sort_weight
      downcased_cr = work.cr_number.downcase
      if downcased_cr.start_with?('p')
        weight.weight = 1
      elsif downcased_cr.start_with?('d')
        weight.weight = 2
      elsif downcased_cr.start_with?('l')
        weight.weight = 3
      else
        weight.weight = 4
      end
      weight.save if weight.changed?
    end
  end
end
