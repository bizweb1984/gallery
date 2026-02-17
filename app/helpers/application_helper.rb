module ApplicationHelper
  def link_to_add_fields(name, f, association)
    new_object = f.object.send(association).klass.new
    id = new_object.object_id
    fields = f.fields_for(association, new_object, child_index: id) do |builder|
      render(association.to_s.singularize + '_fields', f: builder)
    end
    link_to(name, '#', class: 'add_fields', data: { id: id, fields: fields.delete("\n") })
  end

  def bootstrap_class_for(flash_type)
    case flash_type
    when 'success'
      'alert-success'
    when 'error'
      'alert-danger'
    when 'alert'
      'alert-block'
    when 'notice'
      'alert-info'
    else
      flash_type.to_s
    end
  end

  def circa_helper(work)
    if work.circa_begin.present?
      if work.circa_end.present?
        "#{work.circa_begin} - #{work.circa_end}"
      else
        work.circa_begin
      end
    end
  end

  def slashed_date(date)
    date.present? ? date.to_formatted_s(:date_only_slashed) : ''
  end

  def sortable(column, title = nil)
    title ||= column.titleize
    direction = column == params[:order] && params[:direction] == 'asc' ? 'desc' : 'asc'
    link_to title, params.merge(order: column, direction: direction)
  end

  def front_thumbnail(image, artwork_view_url, _raisonne_view_url = '#', popup_position = 0)
    output = "<div class='cursor_pointer'>".html_safe
    output << ActionController::Base.helpers.image_tag(image, :class => 'img-rounded img-responsive art_work_view', :"data-src" => artwork_view_url, :title => 'Click or tap for artwork view', :"data-slideshowindex" => popup_position).html_safe
    # output << (link_to ("<i class='fa fa-lg fa-file-text'></i>").html_safe, raisonne_view_url, :class => 'raisonne_view', :title => "Click or tap for catalogue raisonne view").html_safe
    output << '</div>'.html_safe
  end

  def period_year(period)
    century = (period == 0 || period == 1 ? '20' : '19')
    year_range = "#{century}#{period}0-#{century}#{period}9"
    output = "<ul id='year-option-#{period}' class='dropdown-menu dropdown-menu-period'>".html_safe

    output << "<li class='#{active_class(params.merge(year: year_range))}' style='display:none;'>".html_safe
    output << (link_to "'#{period}0-'#{period}9", params.except(:search, :utf8, :page).merge(year: year_range))
    output << '</li>'.html_safe

    (0..9).each do |n|
      year = century + "#{period}#{n}"
      output << "<li class='#{active_class(params.merge(year: year))}'>".html_safe
      if controller.action_name == 'exhibitions'
        output << (link_to "'#{period}#{n}", params.except(:search, :utf8, :page).merge(year: year))
      else
        output << (link_to "'#{period}#{n}", params.merge(year: year))
      end
      output << '</li>'.html_safe
    end
    output << '</ul>'.html_safe
  end

  def active_class(path)
    'active' if current_page?(path)
  end

  def default_image_url(item, size = '')
    if item.photo.present? && !item.photo.new_record?
      if size.present?
        item.photo.photo_url(size)
      else
        item.photo.photo_url
      end
    else
      ActionController::Base.helpers.asset_url('no_image.jpg')
    end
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

  def default_work_role_image_url(item, size = '')
    if !current_user.has_role?(:visitor)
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
    else
      if item.photos.present?
        if size.present?
          if item.default_photo.present?
            if item.default_photo.is_viewable?
              item.default_photo.photo_url(size)
            else
              ActionController::Base.helpers.asset_url('no_image.jpg')
            end
          else
            if item.class.name == 'Work'
              if item.photos.rank(:thumb_position).first.is_viewable?
                item.photos.rank(:thumb_position).first.photo_url(size)
              else
                ActionController::Base.helpers.asset_url('no_image.jpg')
              end
            else
              if item.photos.first.is_viewable?
                item.photos.first.photo_url(size)
              else
                ActionController::Base.helpers.asset_url('no_image.jpg')
              end
            end
          end
        else
          if item.default_photo.present?
            if item.default_photo.is_viewable?
              item.default_photo.photo_url
            else
              ActionController::Base.helpers.asset_url('no_image.jpg')
            end
          else
            if item.class.name == 'Work'
              if item.photos.rank(:thumb_position).first.is_viewable?
                item.photos.rank(:thumb_position).first.photo_url
              else
                ActionController::Base.helpers.asset_url('no_image.jpg')
              end
            else
              if item.photos.first.is_viewable?
                item.photos.first.photo_url
              else
                ActionController::Base.helpers.asset_url('no_image.jpg')
              end
            end
          end
        end
      else
        ActionController::Base.helpers.asset_url('no_image.jpg')
      end
    end
  end

  def default_work_image_tilesource(item)
    if item.photos.present?
      if item.default_photo.present?
        item.default_photo.zoom_tile_source
      else
        if item.class.name == 'Work'
          item.photos.rank(:thumb_position).first.zoom_tile_source
        else
          item.photos.first.zoom_tile_source
        end
      end
    end
  end

  def is_zoom(item)
    if item.photos.present?
      if item.default_photo.present?
        item.default_photo.is_zoom_on? ? true : false
      else
        if item.class.name == 'Work'
          photo = item.photos.rank(:thumb_position).first
        else
          photo = item.photos.first
        end
        photo.is_zoom_on? ? true : false
      end
    else
      false
    end
  end

  def default_cover_image_url(item, size = '')
    if item.cover_image.present? && !item.cover_image.new_record?
      if size.present?
        item.cover_image.photo_url(size)
      else
        item.cover_image.photo_url
      end
    else
      asset_url('no_image.jpg')
    end
  end

  def default_role_cover_image_url(item, size = '')
    if current_user.has_role?(:visitor)
      if item.cover_image.present? && !item.cover_image.new_record?
        if size.present?
          if item.cover_image.is_viewable?
            item.cover_image.photo_url(size)
          else
            asset_url('no_image.jpg')
          end
        else
          if item.cover_image.is_viewable?
            item.cover_image.photo_url
          else
            asset_url('no_image.jpg')
          end
        end
      else
        asset_url('no_image.jpg')
      end
    else
      if item.cover_image.present? && !item.cover_image.new_record?
        if size.present?
          item.cover_image.photo_url(size)
        else
          item.cover_image.photo_url
        end
      else
        asset_url('no_image.jpg')
      end
    end

  end

  def default_photo_url(photo, size = '')
    if photo.present? && !photo.new_record?
      if size.present?
        photo.photo_url(size)
      else
        photo.photo_url
      end
    else
      ActionController::Base.helpers.asset_url('no_image.jpg')
    end
  end

  def default_role_photo_url(photo, size = '')
    if current_user.has_role?(:visitor)
      if photo.present? && !photo.new_record?
        if size.present?
          photo.photo_url(size)
        else
          photo.photo_url
        end
      else
        ActionController::Base.helpers.asset_url('no_image.jpg')
      end
    else
      if photo.present? && !photo.new_record?
        if size.present?
          if photo.is_viewable?
            photo.photo_url(size)
          else
            ActionController::Base.helpers.asset_url('no_image.jpg')
          end
        else
          if photo.is_viewable?
            photo.photo_url
          else
            ActionController::Base.helpers.asset_url('no_image.jpg')
          end
        end
      else
        ActionController::Base.helpers.asset_url('no_image.jpg')
      end
    end
  end

  def default_photo_filename(photo)
    photo.file.filename.gsub('.' + photo.file.extension, '') if photo.present?
  end

  def image_pdf_path(image, size = '')
    if Rails.env.production? || Rails.env.staging?
      if image.photo.present?
        if size.present?
          image.photo_url(size)
        else
          image.photo_url
        end
      else
        ''
      end
    else
      if image.photo.present?
        if size.present?
          image.photo.send(size).path
        else
          image.photo.path
        end
        image.photo.path
      else
        ''
      end
    end
  end

  def image_pdf_path_with_fallback(work, size = '')
    if work.photos.present?
      if size.present?
        if work.default_photo.present?
          file_path = if Rails.env.production? || Rails.env.staging?
                        work.default_photo.photo_url(size)
                      else
                        work.default_photo.photo.send(size).path
                      end
        else
          file_path = if Rails.env.production? || Rails.env.staging?
                        work.photos.rank(:thumb_position).first.photo_url(size)
                      else
                        work.photos.rank(:thumb_position).first.photo.send(size).path
                      end
        end
      else
        if work.default_photo.present?
          file_path = if Rails.env.production? || Rails.env.staging?
                        work.default_photo.photo_url
                      else
                        work.default_photo.photo.path
                      end
        else
          file_path = if Rails.env.production? || Rails.env.staging?
                        work.photos.rank(:thumb_position).first.photo_url
                      else
                        work.photos.rank(:thumb_position).first.photo.path
                      end
        end
      end

    else
      file_path = wicked_pdf_asset_path('no_image.jpg')
    end
  end

  def image_pdf_role_path_with_fallback(work, size = '')
    if !current_user.has_role?(:visitor)
      if work.photos.present?
        if size.present?
          if work.default_photo.present?
            file_path = if Rails.env.production? || Rails.env.staging?
                          work.default_photo.photo_url(size)
                        else
                          work.default_photo.photo.send(size).path
                        end
          else
            file_path = if Rails.env.production? || Rails.env.staging?
                          work.photos.rank(:thumb_position).first.photo_url(size)
                        else
                          work.photos.rank(:thumb_position).first.photo.send(size).path
                        end
          end
        else
          if work.default_photo.present?
            file_path = if Rails.env.production? || Rails.env.staging?
                          work.default_photo.photo_url
                        else
                          work.default_photo.photo.path
                        end
          else
            file_path = if Rails.env.production? || Rails.env.staging?
                          work.photos.rank(:thumb_position).first.photo_url
                        else
                          work.photos.rank(:thumb_position).first.photo.path
                        end
          end
        end
      else
        file_path = wicked_pdf_asset_path('no_image.jpg')
      end
    else
      if work.photos.present?
        if size.present?
          if work.default_photo.present?
            if work.default_photo.is_viewable?
              file_path = if Rails.env.production? || Rails.env.staging?
                          work.default_photo.photo_url(size)
                        else
                          work.default_photo.photo.send(size).path
                        end
            else
              file_path = wicked_pdf_asset_path('no_image.jpg')
            end
          else
            if work.default_photo.is_viewable?
              file_path = if Rails.env.production? || Rails.env.staging?
                            work.photos.rank(:thumb_position).first.photo_url(size)
                          else
                            work.photos.rank(:thumb_position).first.photo.send(size).path
                          end
            else
              file_path = wicked_pdf_asset_path('no_image.jpg')
            end
          end
        else
          if work.default_photo.present?
            if work.default_photo.is_viewable?
              file_path = if Rails.env.production? || Rails.env.staging?
                            work.default_photo.photo_url
                          else
                            work.default_photo.photo.path
                          end
            else
              file_path = wicked_pdf_asset_path('no_image.jpg')
            end
          else
            if work.photos.rank(:thumb_position).first.is_viewable?
              file_path = if Rails.env.production? || Rails.env.staging?
                            work.photos.rank(:thumb_position).first.photo_url
                          else
                            work.photos.rank(:thumb_position).first.photo.path
                          end
            else
              file_path = wicked_pdf_asset_path('no_image.jpg')
            end
          end
        end
      else
        file_path = wicked_pdf_asset_path('no_image.jpg')
      end
    end

  end

  def title(page_title)
    content_for(:title) { page_title }
  end

  def resource_name
    :user
  end

  def resource
    @resource ||= User.new
  end

  def devise_mapping
    @devise_mapping ||= Devise.mappings[:user]
  end
end
