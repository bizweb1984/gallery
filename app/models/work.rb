# == Schema Information
#
# Table name: works
#
#  id                  :integer          not null, primary key
#  title               :string(255)
#  date                :date
#  height              :float(24)
#  width               :float(24)
#  dimention_notes     :text
#  art_id              :integer
#  bin                 :string(255)
#  signed              :text
#  condition           :string(255)
#  estate_number       :string(255)
#  mckee_number        :string(255)
#  status              :string(255)
#  is_edition          :boolean
#  inscription         :string(255)
#  raisonne_number     :string(255)
#  created_at          :datetime
#  updated_at          :datetime
#  media_type_id       :integer
#  excerpt_id          :integer
#  last_known_location :string(255)
#  last_known_date     :date
#  medium_type_id      :integer
#  cr_number           :string(255)
#  location_note       :string(255)
#  gift_or_sale        :date
#  is_circa            :boolean
#  default_photo_id    :integer
#  circa_begin         :integer
#  circa_end           :integer
#  private_note        :text
#  is_hidden           :boolean          default(FALSE)
#  old_cr              :string(255)
#

class Work < ActiveRecord::Base
  belongs_to :media_type
  belongs_to :medium_type
  belongs_to :excerpt
  belongs_to :default_photo, class_name: 'Photo', foreign_key: :default_photo_id

  has_one :note, as: :notable
  has_one :work_sort_weight, dependent: :destroy
  has_many :inventories, as: :inventoriable

  has_many :provenances, -> { order(:position) }, dependent: :destroy
  has_many :owners, through: :provenances, source: :contact
  has_many :institutions, through: :provenances, source: :venue

  has_many :exhibition_works
  has_many :exhibitions, through: :exhibition_works

  has_many :bibliography_works
  has_many :bibliographies, through: :bibliography_works

  has_many :archival_photo_works
  has_many :archival_photos, through: :archival_photo_works

  has_many :attachments, as: :attachable
  has_many :photos, as: :photoable

  has_many :editions
  has_many :edition_provenances, through: :editions, source: :provenances
  has_many :edition_owners, through: :edition_provenances, source: :contact

  has_many :work_suggestions
  has_many :history_changes, -> { where(history_type: 'Work') }, foreign_key: :history_id
  has_many :slideshows, as: :sourceable

  # validates :note, presence: true
  validates :cr_number, presence: true, uniqueness: true
  validates :title, presence: true

  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :provenances, allow_destroy: true
  accepts_nested_attributes_for :photos, allow_destroy: true
  accepts_nested_attributes_for :bibliography_works, allow_destroy: true

  acts_as_taggable

  scoped_search on: %i(title cr_number)
  attr_writer :note_content
  attr_accessor :popup_position

  def after_save
    weight = work_sort_weight || build_work_sort_weight
    downcased_cr = cr_number.downcase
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

  def exhibitions_parent
    exhibitions.where('parent_id IS NULL')
  end

  def current_owner
    owner = owners.where('provenances.is_owner is true')
    institution = institutions.where('provenances.is_owner is true')
    if owner.present?
      owner.first
    elsif institution.present?
      institution.first
    else
      owners.order('provenances.date_acquired DESC').first
    end
  end

  def circa
    if circa_end.present?
      (is_circa? ? 'c. ' : '') + circa_begin.to_s + '-' + circa_end.to_s
    else
      if circa_begin.present?
        circa_begin.to_s
      else
        ''
      end
    end
  end

  def circa=(input)
    split_input = input.split('-')
    self.circa_begin = split_input[0].to_i == 0 ? nil : split_input[0].to_i
    self.circa_end = split_input[1].to_i == 0 ? nil : split_input[1].to_i
  end

  def measurement
    if height.present? && width.present?
      "#{width} x #{height}"
    elsif width.present?
      width
    elsif height.present?
      height
    else
      'Dimensions unknown'
    end
  end

  def height_in_cm
    Unit("#{height.to_f} inch").convert_to('cm').to_s('%0.1f')
  end

  def width_in_cm
    Unit("#{width.to_f} inch").convert_to('cm').to_s('%0.1f')
  end

  def measurement_in_cm
    if height.present? && width.present?
      "#{height_in_cm} x #{width_in_cm}"
    elsif width.present?
      width_in_cm
    elsif height.present?
      height_in_cm
    else
      'Dimensions unknown'
    end
  end

  def height_in_fraction
    nearest_number = ((height.to_f * 8).round / 8.0).to_f.to_s.split('.')
    case nearest_number[1].to_i
    when 0
      output = (nearest_number[0]).to_s
    when 125
      output = "#{nearest_number[0]}⅛"
    when 25
      output = "#{nearest_number[0]}¼"
    when 375
      output = "#{nearest_number[0]}⅜"
    when 5
      output = "#{nearest_number[0]}½"
    when 625
      output = "#{nearest_number[0]}⅝"
    when 75
      output = "#{nearest_number[0]}¾"
    when 875
      output = "#{nearest_number[0]}⅞"
    end
    output
  end

  def width_in_fraction
    nearest_number = ((width.to_f * 8).round / 8.0).to_f.to_s.split('.')
    case nearest_number[1].to_i
    when 0
      output = (nearest_number[0]).to_s
    when 125
      output = "#{nearest_number[0]}⅛"
    when 25
      output = "#{nearest_number[0]}¼"
    when 375
      output = "#{nearest_number[0]}⅜"
    when 5
      output = "#{nearest_number[0]}½"
    when 625
      output = "#{nearest_number[0]}⅝"
    when 75
      output = "#{nearest_number[0]}¾"
    when 875
      output = "#{nearest_number[0]}⅞"
    end
    output
  end

  def measurement_in_fraction
    # {}"#{self.width} x #{self.height}"
    output = "#{height_in_fraction} x #{width_in_fraction}"
    output = dimention_notes || 'Dimensions unknown' if output == '0 x 0'

    output
  end

  def measurement_in_fraction_in
    if measurement_in_fraction == 'Dimensions unknown' || measurement_in_fraction == ''
      'Dimensions unknown'
    else
      "#{measurement_in_fraction} in."
    end
  end

  def previous(query)
    unless query.nil?
      index = query.find_index(id)
      prev_id = query[index - 1] unless index.zero?
      self.class.find_by_id(prev_id)
    end
  end

  def next(query)
    unless query.nil?
      index = query.find_index(id)
      next_id = query[index + 1] unless index == query.size
      self.class.find_by_id(next_id)
    end
  end

  def medium_type_display
    if medium_type.present? && medium_type.medium_type.present?
      return medium_type.medium_type
    end
    'Medium Unknown'
  end

  def title_with_year
    result = ''
    result << "#{circa}, " if circa
    result << title
    result
  end

  def year_with_title
    result = ''
    result << title
    result << ", #{circa}" if circa
    result
  end

  def self.api(params)
    if params[:begin]
      offset_begin = params[:begin].to_i
      if params[:end]
        distance = params[:end].to_i - offset_begin
        works = offset(offset_begin).limit(distance)
      else
        works = offset(offset_begin)
      end
    else
      works = where(1)
    end

    if params[:search]
      works = works.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
    end

    works
  end

  def self.search_work(term, filter = 'title', search_form = '')
    if search_form == 'inventory'
      where("(#{filter} like :term OR (circa_begin between :year and :year) OR (circa_end between :year and :year)) AND inventory_id IS NULL", term: '%' + term + '%', year: term)
    else
      where("#{filter} like :term OR (circa_begin between :year and :year) OR (circa_end between :year and :year)", term: '%' + term + '%', year: term)
    end
  end

  def self.search_work_all(term)
    search_work(term) | search_work_by_cr_number(term) | where(':year between circa_begin AND circa_end OR circa_begin = :year OR circa_end = :year', year: term.to_i)
  end

  def self.search_work_by_cr_number(term)
    where(['cr_number like ?', '%' + term + '%']).limit(10)
  end

  def self.visible
    where(is_hidden: false)
  end

  def self.filter(query, order = 'id', direction = 'asc')
    works = case order
            when 'date'
              order("circa_begin #{direction}")
            when 'cr_number_asc'
              order('cr_number asc')
            when 'cr_number_desc'
              order('cr_number desc')
            when 'year_asc'
              order('circa_begin asc')
            when 'year_desc'
              order('circa_begin desc')
            else
              order("#{order} #{direction}")
            end

    if query
      works = works.where('title like ?', '%' + query[:title] + '%') if query[:title].present?
      works = works.where('cr_number like ?', '%' + query[:cr_number] + '%') if query[:cr_number].present?
      works = works.in_year(query[:year]) if query[:year].present?
      works = works.where('media_type_id = ?', query[:media_type]) if query[:media_type].present?
      if query[:medium_type].present?
        searched_medium_type_ids = MediumType.search(query[:medium_type])
        works = works.where(medium_type_id: searched_medium_type_ids)
      end
      works = works.in_measurement(query[:measurement]) if query[:measurement].present?
    end
    works
  end

  def self.order_by_parameter(order = 'id', direction = 'asc')
    works = case order
            when 'date'
              order("circa_begin #{direction}")
            when 'cr_number_asc'
              order('cr_number asc')
            when 'cr_number_desc'
              order('cr_number desc')
            when 'year_asc'
              order('circa_begin asc')
            when 'year_desc'
              order('circa_begin desc')
            else
              order("#{order} #{direction}")
            end

    works
  end

  # def self.in_year(year)
  #   split_year = year.split('-')
  #   if split_year[1].to_i == 0 || split_year[1].include?("_")
  #     where("circa_begin =  ? or circa_begin <= ? <= circa_end", split_year[0].to_i, split_year[0].to_i)
  #   else
  #     where("circa_begin between ? and ? OR circa_end between ? and ?", split_year[0].to_i, split_year[1].to_i, split_year[0].to_i, split_year[1].to_i)
  #   end
  # end

  def self.in_measurement(measurement)
    split_measurement = measurement.split('x')
    if split_measurement[1].to_f == 0
      where('width = ? or height = ?', split_measurement[0].to_f, split_measurement[0].to_f)
    else
      where('(width = ? and height = ?) or width = ? or height = ?', split_measurement[0].to_f, split_measurement[1].to_f, split_measurement[0].to_f, split_measurement[1].to_f)
    end
  end

  def self.in_year(year)
    year_begin = year.split('-')[0]
    year_end = year.split('-')[1]
    if year_end.present? && year_end.to_i > 19
      where(':start_year = circa_begin OR :start_year = circa_end OR :end_year = circa_begin OR :end_year = circa_end OR(circa_begin between :start_year and :end_year) OR (circa_end between :start_year and :end_year)', start_year: year_begin, end_year: year_end)
    else
      if year_begin.to_i > 19
        where(':start_year = circa_begin OR :start_year = circa_end OR (:start_year BETWEEN circa_begin AND circa_end)', start_year: year_begin)
      end
    end
  end

  def self.height_range(height_from, height_to)
    if height_from.present? && !height_to.present?
      where('height >= ?', height_from.to_f)
    else
      where('height BETWEEN ? AND ?', height_from.to_f, height_to.to_f)
    end
  end

  def self.width_range(width_from, width_to)
    if width_from.present? && !width_to.present?
      where('width >= ?', width_from.to_f)
    else
      where('width BETWEEN ? AND ?', width_from.to_f, width_to.to_f)
    end
  end

  def self.advanced_search(query, order = 'works.id', direction = 'asc')
    works = case order
            when 'date'
              order("circa_begin #{direction}")
            when 'cr_number_asc'
              order('cr_number asc')
            when 'cr_number_desc'
              order('cr_number desc')
            when 'year_asc'
              order('circa_begin asc')
            when 'year_desc'
              order('circa_begin desc')
            else
              order("#{order} #{direction}")
            end

    if query
      query.each { |k, v| query[k] = v.tr('+', ' ') if v.is_a?(String) }
      year = [query[:circa_begin], query[:circa_end]].join('-') if query[:circa_begin].present?
      if query[:term]
        works = works.where('title like ? OR cr_number like ?', "%#{query[:term]}%", "%#{query[:term]}%")
      end
      works = assign_query(works, query[:title], 'title')
      works = assign_query(works, query[:cr_number], 'cr_number')
      works = assign_query(works, query[:location_note], 'location_note')
      works = assign_query(works, query[:mckee_number], 'mckee_number')
      works = assign_query(works, query[:estate_number], 'estate_number')
      works = assign_query(works, query[:location], 'last_known_location')
      works = assign_query(works, query[:old_cr], 'old_cr')
      works = works.in_year(query[:date]) if query[:date].present?
      works = works.in_year(year) if year.present?
      works = works.where('media_type_id = ?', query[:media_type]) if query[:media_type].present?
      works = works.height_range(query[:height_from], query[:height_to]) if query[:height_from].present? || query[:height_to].present?
      works = works.width_range(query[:width_from], query[:width_to]) if query[:width_from].present? || query[:width_to].present?
      works = works.tagged_with(query[:tag]) if query[:tag].present?
      works = works.where(id: query[:ids]) if query[:ids].present?
      works = works.where(condition: query[:condition]) if query[:condition].present?
      works = works.where(gift_or_sale: query[:gift_or_sale]) if query[:gift_or_sale].present?
      if query[:framed].present?
        works = works.where(framed: query[:framed])
      else
        works = works.where(framed: [nil, ""])
      end

      if query[:contact_id].present?
        contact = Contact.find(query[:contact_id])
        contact_work_ids = contact.provenances.where(is_owner: true)
                                  .joins(:work).pluck('works.id')
        works = works.where(id: contact_work_ids) if contact_work_ids.present?
      end
      if query[:venue_id].present?
        venue = Venue.find(query[:venue_id])
        venue_work_ids = venue.provenances.where(is_owner: true)
                              .joins(:work).pluck('works.id')
        works = works.where(id: venue_work_ids) if venue_work_ids.present?
      end

      if query[:medium_type].present?
        searched_medium_type_ids = MediumType.search(query[:medium_type])
        works = works.where(medium_type_id: searched_medium_type_ids)
      end
      if query[:status].present?
        works = works.where('status like ?', "%#{query[:status]}%")
      end
    end
    works
  end

  def self.paintings_only
    where(media_type: MediaType.painting)
  end

  def self.with_sort_weight
    joins('LEFT JOIN work_sort_weights ON work_sort_weights.work_id = works.id')
      .select('works.*, COALESCE(work_sort_weights.weight, 4) as sort_weight')
  end

  def self.assign_query(works, query, title)
    if query.present?
      return works.where("#{title} like ?", "%#{query}%") unless query.start_with?('!')
      query[0] = ''
      return works.where.not("#{title} like ?", "%#{query}%")
    end
    works
  end
end
