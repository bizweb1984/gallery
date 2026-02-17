class Admin::SlideshowsController < AdminController
  before_action :get_slideshows, only: [:index, :delete_selected_works, :sort_slideshow]
  before_action :find_slideshow, only: [:edit, :update, :delete_scrapbook]
  # load_and_authorize_resource

  def index
    @new_slideshow = Slideshow.new
  end

  def create
    if params[:slideshow][:place] == 'scrapbook'
      archival_photo = ArchivalPhoto.find(slideshow_params[:archival_photo_id])
      slideshow_params.delete(:archival_photo_id)
      @slideshow = Slideshow.new(slideshow_params)
      @slideshow.sourceable = archival_photo
    else
      work = Work.find(slideshow_params[:work_id])
      slideshow_params.delete(:work_id)
      @slideshow = Slideshow.new(slideshow_params)
      @slideshow.sourceable = work
    end
    changes = @slideshow.changes
    respond_to do |format|
      if @slideshow.save
        slideshow_chg = HistoryChange.new
        slideshow_chg.new_history(changes, current_user, @slideshow)
        slideshow_chg.save

        case @slideshow.place
          when 'home'
            @home_slideshow = Slideshow.home.order(:position)
          when 'works'
            @works_slideshow = Slideshow.works.order(:position)
          when 'selected_paintings'
            @selected_paintings_slideshow = Slideshow.selected_paintings.order(:position)
          when 'selected_drawings'
            @selected_drawings_slideshow = Slideshow.selected_drawings.order(:position)
          when 'litographs'
            @litographs_slideshow = Slideshow.litographs.order(:position)
          when 'murals'
            @murals_slideshow = Slideshow.murals.order(:position)
          when 'timeline'
            @timeline_slideshow = Slideshow.timeline.order(:position)
          else
            @scrapbook_slideshow = Slideshow.scrapbook.order(:position)
        end
        format.js { @success = true }
      else
        format.js { @success = false }
      end
    end
  end

  def edit; end

  def update
    @slideshow.assign_attributes(slideshow_params)
    changes = @slideshow.changes
    if @slideshow.save
      slideshow_chg = HistoryChange.new
      slideshow_chg.edit_history(changes, current_user, @slideshow)
      slideshow_chg.save
      @success = true
    else
      @success = false
    end
  end

  def delete_selected_works
    respond_to do |format|
      unless params[:"#{params[:place]}_slideshow"][:work_ids].all? &:blank?
        params[:"#{params[:place]}_slideshow"][:work_ids].each_with_index do |id, _index|
          @slideshows.where(sourceable_type: 'Work').where(sourceable_id: id).first.destroy if id.present?
        end
        slideshow_chg = HistoryChange.new
        slideshow_chg.delete_works_from_slideshow(current_user, @slideshows.first, params[:"#{params[:place]}_slideshow"][:work_ids], params[:place])
        slideshow_chg.save
      end

      case params[:place]
        when 'home'
          @home_slideshow = Slideshow.home.order(:position)
        when 'works'
          @works_slideshow = Slideshow.works.order(:position)
        when 'selected_paintings'
          @selected_paintings_slideshow = Slideshow.selected_paintings.order(:position)
        when 'selected_drawings'
          @selected_drawings_slideshow = Slideshow.selected_drawings.order(:position)
        else
          @timeline_slideshow = Slideshow.timeline.order(:position)
      end

      format.js { @success = true }
    end
  end

  def delete_scrapbook
    @slideshow.destroy
    slideshow_chg = HistoryChange.new
    slideshow_chg.delete_archival_photos_from_slideshow(current_user, @slideshow, params[:place])
    slideshow_chg.save
    @scrapbook_slideshow = Slideshow.scrapbook.order(:position)

    respond_to do |format|
      format.js { @success = true }
    end
  end

  def sort_slideshow
    if params[:place] == 'scrapbook'
      @slideshows.each_with_index do |slideshow, index|
        slideshow.update_attributes(data_row: params[:gridster_position][index.to_s]['row'], data_col: params[:gridster_position][index.to_s]['col'], position: index + 1)
      end
    else
      params[:work].each_with_index do |id, index|
        @slideshows.where(sourceable_id: id).where(sourceable_type: 'Work').update_all(position: index + 1)
      end
    end
    slideshow_chg = HistoryChange.new
    slideshow_chg.sort_slideshow(current_user, @slideshows.first, params[:place])
    slideshow_chg.save
    render nothing: true
  end

  private

  def slideshow_params
    params.require(:slideshow).permit!
    # (:caption, :place, :archival_photo_id, :position, :delay_time, :transition_time, :sourceable_type, :sourceable_id)
  end

  def get_slideshows
    @slideshows = case params[:place]
                    when 'home'
                      Slideshow.home.order(:position)
                    when 'works'
                      Slideshow.works.order(:position)
                    when 'selected_paintings'
                      Slideshow.selected_paintings.order(:position)
                    when 'selected_drawings'
                      Slideshow.selected_drawings.order(:position)
                    when 'timeline'
                      Slideshow.timeline.order(:position)
                    when 'litographs'
                      Slideshow.litographs.order(:position)
                    when 'murals'
                      Slideshow.murals.order(:position)
                    else
                      Slideshow.scrapbook.order(:id)
                  end
    @slideshow = @slideshows.first
  end

  def find_slideshow
    @slideshow = Slideshow.find(params[:id])
  end
end