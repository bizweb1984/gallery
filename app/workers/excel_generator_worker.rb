require 'spreadsheet'

class ExcelGeneratorWorker
  include Sidekiq::Worker

  def perform(id)
    excel_generator = ExcelGenerator.find(id)
    @saved_set = excel_generator.saved_search
    @current_time = Time.zone.now
    params = HashWithIndifferentAccess.new(excel_generator.saved_search.saved_search)
    works = Work.advanced_search(params)
    columns = excel_generator.processed_columns
    # Spreadsheet.client_encoding = 'UTF-8'
    # book = Spreadsheet::Workbook.new
    # sheet = book.create_worksheet
    # sheet.row(0).concat columns
    # (0..(works.length - 1)).each do |row|
    #   pushed_row = []
    #   columns.each do |column|
    #     pushed_row << works[row].send(column)
    #   end
    #   sheet.row(row + 1).concat pushed_row
    # end
    # tmp_path = Rails.root.join('tmp', filename)
    # book.write tmp_path
    Axlsx::Package.new do |p|
      p.use_autowidth = true
      p.workbook.add_worksheet(:name => "Image with Hyperlink") do |sheet|
        styles = p.workbook.styles
        header = styles.add_style(:bg_color => "282C87", :fg_color => 'FFFFFF')
        sheet.add_row ['tumbnails']+columns, :style => header
        (0..(works.length - 1)).each do |row|
          pushed_row = []
          columns.each do |column|
            pushed_row << works[row].send(column)
          end
          sheet.add_row ['           ']+pushed_row, :height => 90
          imagePath = default_work_image_url(works[row], :thumb)
          begin
            open(imagePath) do |url_file|
              temp_file = File.open(File.expand_path("#{Rails.root}/public/tempimage/#{File.basename(imagePath)}_#{Time.now.to_i}#{File.extname(imagePath)}"), "wb")
              temp_file.write(url_file.read)
              sheet.add_image(:image_src => temp_file.path, :noSelect => false, :noMove => false) do |image|
                image.width=120
                image.height=120
                image.start_at 0,row+1
              end
            end
          rescue OpenURI::HTTPError
          end
        end
      end
      tmp_path = Rails.root.join('tmp', filename)
      p.serialize(tmp_path)
      excel_generator.file = tmp_path.open
      excel_generator.finished!
      FileUtils.rm_f tmp_path
      # FileUtils.rm_rf(Dir["#{Rails.root}/public/tempimage/*"])
    end
  end

  def filename
    @saved_set.sanitized_title + @current_time.to_formatted_s(:filename)
  end

  def default_work_image_url(item, size = '')
    if item.photos.present?
      if size.present?
        if item.default_photo.present?
          item.default_photo.photo_url(size)
        else
          if item.class.name == 'Work'
            item.photos.rank(:thumb_position).first.photo_url(size)
          else
            item.photos.first.photo_url(size)
          end
        end
      else
        if item.default_photo.present?
          item.default_photo.photo_url
        else
          if item.class.name == 'Work'
            item.photos.rank(:thumb_position).first.photo_url
          else
            item.photos.first.photo_url
          end
        end
      end
    else
      ActionController::Base.helpers.asset_url('no_image.jpg')
    end
  end
end
