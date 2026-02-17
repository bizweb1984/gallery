class HomeController < ApplicationController
  layout 'popup', only: [:popup, :selected_paintings, :selected_drawings, :scrapbook_view]
  include ApplicationHelper

  before_action :set_title_and_meta_tags
  before_action :check_register
  # before_action :make_dzt_file
  before_action :redirect_to_home_home, except: [:home]
  # before_action :redirect_to_home_index, only: [:home]
  before_action :ensure_registered, only: [:exhibition]
  before_action :check_register_prompt, only: [:catalogue_raisonne]
  after_action :store_location, only: [:bibliography, :exhibition, :exhibitions, :catalogue_raisonne, :search_result]

  def index
    @selected_drawings = Slideshow.selected_drawings.sorted
    @litographs = Slideshow.litographs.sorted
    @murals = Slideshow.murals.sorted
    @selected_paintings = Slideshow.selected_paintings.sorted
    @selected_drawing = @selected_drawings.first
    @litograph = @litographs.first
    @mural = @murals.first
    @selected_painting = @selected_paintings.first
    @slideshows = Slideshow.home.sorted
    @slideshow = @slideshows.first
    @timelines = Slideshow.timeline.sorted
    @home_introduction = ContentText.find_by_page_type('home_introduction')
    @home_catalogue_raisonne = ContentText.find_by_page_type('home_catalogue_raisonne')
    @home_life = ContentText.find_by_page_type('home_life')
    @home_current = ContentText.find_by_page_type('home_current')
  end

  def bibliography
    if params[:period].present?
      if params[:period][:end].present?
        params[:year] = params[:period][:begin] + '-' + params[:period][:end]
      else
        params[:year] = params[:period][:begin] if params[:period][:begin].present?
      end
      params.delete :period
    end
    if params[:type] || params[:year] || params[:search]
      @all_type = params[:type] ? nil : 'active'
      @all_year = params[:year] ? nil : 'active'

      @bibliographies = Bibliography.visible.filter(params[:type], params[:year], params[:search]).page(params[:page]).per(24)
    else
      @bibliographies = Bibliography.visible.page(params[:page]).per(24)
      @all_type = @all_year = 'active'
    end
  end

  def catalogue_raisonne
    @catalogue_raisonne_introduction = ContentText.find_by_page_type('catalogue_raisonne_introduction')
  end

  def exhibition
    @exhibition = Exhibition.find(params[:id])
    if @exhibition.is_hidden
      flash[:notice] = 'This Exhibition is not available.'
      redirect_to home_index_url
    end
    if guest_or_visitor? && @exhibition.works.where(is_hidden: false).count == 0
      flash[:notice] = 'This Exhibition is not available.'
      redirect_to home_index_url
    end

    if @exhibition.cover_image.present?
      @installation_photos = @exhibition.photos.unlock.where.not('photos.id = ?', @exhibition.cover_image_id)
    else
      @installation_photos = @exhibition.photos.unlock.where.not(id: nil)
    end
    @exhibition_works = @exhibition.works.visible
    @exhibition_works.each_with_index do |work, index|
      work.popup_position = index
    end
    @venue = @exhibition.venue
    @popup_params = make_array(@exhibition_works)
    @popup_params_exhibition = make_array(@installation_photos, 'installation_photos')
  end

  def exhibitions
    if params[:period].present?
      if params[:period][:end].present?
        params[:year] = params[:period][:begin] + '-' + params[:period][:end]
      else
        params[:year] = params[:period][:begin] if params[:period][:begin].present?
      end
      params.delete :period
    end
    if params[:type] || params[:year] || params[:search] || params[:sort]
      @solo_type = params[:type] ? nil : 'active'
      @all_year = params[:year] ? nil : 'active'
      @exhibitions = Exhibition.filter(params[:type], params[:year], params[:search], params[:sort]).page(params[:page]).per(24)
    else
      @exhibitions = Exhibition.where(group_show: false).page(params[:page]).per(24)
      @solo_type = @all_year = 'active'
    end
  end

  def life_home; end

  def museum_collection; end

  def museum_collection_list
    @grouped_public_collections = Venue.museum_collection_list
  end

  def museum_collection_detail
    @venue = Venue.public_collections.find(params[:id])
    @venue_works = @venue.works.with_sort_weight.visible.reorder('`sort_weight` ASC')
    @venue_works.each_with_index { |work, index| work.popup_position = index }
    @popup_params = make_array(@venue_works)
  end

  def museum_collection_search
    @grouped_public_collections = Venue.search_public(params[:search]).museum_collection_list
    render :museum_collection_list
  end

  def raisonne_view
    if guest_or_visitor?
      begin
        # @work = Work.visible.paintings_only.find(params[:id])
        @work = Work.visible.find(params[:id])
        find_raisonne
      rescue ActiveRecord::RecordNotFound
        work_hidden = true
      end
    else
      begin
        @work = Work.visible.find(params[:id])
        find_raisonne
      rescue ActiveRecord::RecordNotFound
        work_hidden = true
      end
    end

    respond_to do |format|
      if work_hidden
        format.html { redirect_to home_index_url, notice: 'The work you requested is not available.' }
      else
        format.html
        format.js
      end
    end
  end

  def raisonne_view_pdf
    if guest_or_visitor?
      begin
        # @work = Work.visible.paintings_only.find_by!(cr_number: params[:cr])
        @work = Work.visible.find_by!(cr_number: params[:cr])
        find_raisonne
      rescue ActiveRecord::RecordNotFound
        work_hidden = true
      end
    else
      begin
        @work = Work.visible.find_by!(cr_number: params[:cr])
        find_raisonne
      rescue ActiveRecord::RecordNotFound
        work_hidden = true
      end
    end

    respond_to do |format|
      if work_hidden
        format.html { redirect_to home_index_url, notice: 'The work you requested is not available.' }
        format.pdf { redirect_to home_index_url, notice: 'The work you requested is not available.' }
        format.js { redirect_to home_index_url, notice: 'The work you requested is not available.' }

      else
        format.html
        format.pdf do
          render pdf: @work.cr_number,
                 layout: 'pdf.pdf'
        end
        format.js
      end
    end
  end

  def scrapbook
    @slideshows = Slideshow.scrapbook.order(:id)
  end

  def search_result
    limit = params[:limit] || 24
    initial_index_per_page = params[:page].present? ? ((params[:page].to_i - 1) * limit.to_i) : 0
    if params[:search].present?
      search = Work.with_sort_weight
                   .visible
                   .includes(:photos, :attachments, :default_photo)
                   .references(:photos, :attachments, :default_photo)
                   .advanced_search(params[:search])
                   .reorder('`sort_weight` ASC')
    else
      search = Work.with_sort_weight
                   .visible
                   .includes(:photos, :attachments, :default_photo)
                   .references(:photos, :attachments, :default_photo)
                   .reorder('`sort_weight` ASC')
    end

    search = search.paintings_only if guest_or_visitor?
    @total_count = search.length > 250
    @popup_params = make_array(search, 'works')
    @works = Kaminari.paginate_array(search.to_a).page(params[:page]).per(limit)
    @works.each_with_index do |work, index|
      work.popup_position = index + initial_index_per_page
    end

    session[:query] = search.map(&:id)
    session[:search] = params
  end

  def selected_books; end

  def works
    # @slideshows = Slideshow.works.sorted
    @selected_drawings = Slideshow.selected_drawings.sorted
    @litographs = Slideshow.litographs.sorted
    @murals = Slideshow.murals.sorted
    @selected_paintings = Slideshow.selected_paintings.sorted
    @selected_drawing = @selected_drawings.first
    @litograph = @litographs.first
    @mural = @murals.first
    @selected_painting = @selected_paintings.first
    @home_catalogue_raisonne = ContentText.find_by_page_type('home_catalogue_raisonne')
    @home_life = ContentText.find_by_page_type('home_life')
    @home_current = ContentText.find_by_page_type('home_current')
  end

  def popup
    if params[:exhibition].present?
      setup_exhibition_works
    else
      set_popup_art_works
    end
  end

  def selected_paintings
    slideshows = Slideshow.selected_paintings.sorted.pluck(:sourceable_id)
    @works = Work.visible.where(id: slideshows).page(0).per(slideshows.size)
    @work = @works.first
    render :popup
  end

  def selected_drawings
    slideshows = Slideshow.selected_drawings.sorted.pluck(:sourceable_id)
    @works = Work.visible.where(id: slideshows).page(0).per(slideshows.size)
    @work = @works.first
    render :popup
  end

  def select_work_type
    case params[:type]
      when "drawings"
        @slideshows = Slideshow.selected_drawings.sorted
        render partial: "home/swiper_partial", locals: {slideshows: @slideshows}, layout: false
      when "paintings"
        @slideshows = Slideshow.selected_paintings.sorted
        render partial: "home/swiper_partial", locals: {slideshows: @slideshows}, layout: false
      when "lithographs"
        @slideshows = Slideshow.litographs.sorted
        render partial: "home/swiper_partial", locals: {slideshows: @slideshows}, layout: false
      when "murals"
        @slideshows = Slideshow.murals.sorted
        render partial: "home/swiper_partial", locals: {slideshows: @slideshows}, layout: false

    end
  end

  def scrapbook_view
    @slideshow = Slideshow.find(params[:id])
  end

  def a_retrospective_view
    @slideshows = Slideshow.works.visible.sorted
  end

  def get_work_photos
    works = Work.where('id IN(?)', params[:ids].split(','))
    render json: make_array(works)
  end

  def home
    @disable_footer = true
    render layout: 'single'
  end

  private

  def make_array(search, search_type = 'works')
    search.all.map do |result|
      if search_type == 'works'
        title = "<a href=#{raisonne_view_home_index_path(result.id, format: :js)} data-remote=true>" + result.title
        title += ", #{result.circa}" if result.circa.present?
        title += '</a>'
      end
      social_links = {
          facebook: '#',
          pinterest: '#',
          twitter: '#'
      }
      if search_type == 'works'
        [
            default_work_image_url(result),
            title,
            default_work_image_url(result, :thumb2),
            is_zoom(result),
            social_links,
            default_work_image_tilesource(result)
        ]
      else
        [
            default_photo_url(result),
            '',
            default_photo_url(result, :thumb2),
            result.is_zoom_on?,
            social_links,
            result.zoom_tile_source
        ]
      end
    end.to_json
  end

  def set_popup_art_works
    if params[:search_result]
      @works = Work.visible.advanced_search(params[:search_result][:search]).joins(:photos).uniq.order(:id).page(params[:search_result][:page]).per(params[:search_result][:limit] || 6)
    else
      @works = Work.visible.joins(:photos).uniq.order(:id).page(params[:page]).per(5)
    end
    @work = Work.find(params[:id])
    unless params[:search_result]
      if params[:append].present?
        if @works.include?(@work)
          params[:page] = @works.current_page + 1
          set_popup_art_works
        end
        @page = @works.current_page + 1
      else
        unless @works.include?(@work)
          params[:page] = @works.current_page + 1
          set_popup_art_works
        end
        @page = 1
      end
    end
  end

  def setup_exhibition_works
    @exhibition = Exhibition.find(params[:id])
    if params[:work_id]
      @works = @exhibition.works.visible
                   .includes(:photos, :default_photo)
                   .references(:photos, :default_photo).uniq
      @work = Work.find(params[:work_id])
    elsif params[:photo_id]
      if @exhibition.cover_image.present?
        @installation_photos = @exhibition.photos.where.not('photos.id = ?', @exhibition.cover_image_id)
      else
        @installation_photos = @exhibition.photos.where.not(id: nil)
      end
      @photo = Photo.find(params[:photo_id])
    end
  end

  def set_title_and_meta_tags
    @header_title = 'Philip Guston' + case request.path
                                        when ('/home' || '/home/')
                                          ' - Home Page'
                                        when ('/home/works' || '/home/works/')
                                          ' - Work Home Page'
                                        when ('/home/catalogue_raisonne' || '/home/catalogue_raisonne/')
                                          ' - Catalogue Raisonné'
                                        when ('/home/bibliography' || '/home/bibliography/')
                                          ' - Bibliography'
                                        when ('/home/exhibitions' || '/home/exhibitions/')
                                          ' - Exhibitions'
                                        when ('/home/museum_collection_list' || '/home/museum_collection_list/')
                                          ' - Public Collections'
                                        when ('/home/a_retrospective_view' || '/home/a_retrospective_view/')
                                          ' - A Retrospective View'
                                        when ('/home/life_home' || '/home/life_home/')
                                          ' - Life Home Page'
                                        when ('/home/scrapbook' || '/home/scrapbook/')
                                          ' - Scrapbook'
                                        else
                                          ''
                                      end
  end

  def store_location
    session[:previous_url] = request.fullpath unless current_user
  end

  def ensure_registered
    redirect_to home_index_url unless current_user
  end

  def check_register_prompt
    if cookies[:register_prompt] == 'true'
      flash.now[:notice] = 'To access the catalogue, exhibitions and bibliography please log in or register.'
    end
  end

  def check_hidden
    if cookies[:register_prompt] == 'true'
      flash.now[:notice] = 'To access the catalogue, exhibitions and bibliography please log in or register.'
    end
  end

  def redirect_to_home_home
    @enable_home = if ActiveRecord::Base.connection.table_exists? 'global_settings'
                     GlobalSetting.find_by(name: 'home').value
                   else
                     true
                   end
    redirect_to action: :home if @enable_home && !current_user
  end

  def redirect_to_home_index
    @enable_home = if ActiveRecord::Base.connection.table_exists? 'global_settings'
                     GlobalSetting.find_by(name: 'home').value
                   else
                     true
                   end
    redirect_to action: :index unless @enable_home
  end

  def guest_or_visitor?
    current_user.blank? || current_user.has_role?(:visitor)
  end

  def find_raisonne
    @header_title = "Philip Guston - #{@work.title}, #{@work.circa} - #{@work.cr_number}"
    @provenances = @work.provenances.is_public.to_a
    @current_owner = @work.provenances.where(is_owner: true).first
    @exhibitions = @work.exhibitions.not_child
    if current_user && current_user.has_role?(:admin)
      @bibliographies = @work.bibliographies.order(sort_date: :asc)
    else
      @bibliographies = @work.bibliographies.visible.order(sort_date: :asc)
    end
    @unlocked_photos = @work.photos.rank(:thumb_position).unlock
    @unlocked_photos.each_with_index do |photo, idx|
      @index_default_photo = idx
      break if photo == @work.default_photo
    end
    @photos = @unlocked_photos
    @popup_params_raisonne = make_array(@unlocked_photos, 'raisonne_view')

    session[:query] = Work.visible.pluck(:id) if session[:query].blank? || (session[:query].present? && !session[:query].include?(params[:id].to_i))

    if session[:query]
      @next_work = @work.next(session[:query])
      @prev_work = @work.previous(session[:query])
    end
  end

  def make_dzt_file

    # Photo.find_each do |photo|
      photo = Photo.find(15)
      destination = 'tiles'
      host = ENV['CLOUDFRONT']
      source = photo.photo_url
      storage = DZT::S3Storage.new(
          s3_acl: 'public-read-write',
          s3_bucket: ENV['S3_BUCKET'],
          s3_key: destination,
          aws_id: ENV['S3_KEY'],
          aws_secret: ENV['S3_SECRET'],
          region: ENV['S3_REGION'] || 'us-east-1'
      )
      storage_location = "#{host}/#{storage.storage_location}"
      # else
      #   source = photo.photo.path
      #   storage = DZT::FileStorage.new(destination: destination)
      #   storage_location = "/#{destination}"
      # end
      begin
        open(source) do |url_file|
          temp_file = File.open(File.expand_path("#{Rails.root}/public/tempimage/#{File.basename(source)}"), "wb")
          temp_file.write(open(source).read)
          identifier = photo.photo.file.filename.gsub('.' + photo.photo.file.extension, '')
          tiler = DZT::Tiler.new(
              source: temp_file.path,
              identifier: identifier,
              quality: 100,
              storage: storage
          )
          puts "slicing #{identifier} to #{storage_location}"
          tiler.slice! do |path|
            puts path
          end

          puts dzi_location = File.join(storage_location, "#{identifier}.dzi")
          photo.update_column(:zoom_tile_source, dzi_location)
          photo.update_column(:is_zoom_on, true)
          FileUtils.rm_rf(Dir["#{Rails.root}/public/tempimage/#{File.basename(source)}"])
          temp_file.close unless temp_file.nil?
        end
      rescue OpenURI::HTTPError
      end
    # end
  end
end