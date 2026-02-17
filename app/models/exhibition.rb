# == Schema Information
#
# Table name: exhibitions
#
#  id                     :integer          not null, primary key
#  exhibition_title       :string(255)
#  description            :text
#  excerpt_id             :integer
#  group_show             :boolean
#  created_at             :datetime
#  updated_at             :datetime
#  venue_id               :integer
#  opening_date           :date
#  closing_date           :date
#  cover_image_id         :integer
#  parent_id              :integer
#  is_exhibition_work     :boolean          default(FALSE)
#  exhibition_date_string :string(255)
#  is_hidden              :boolean          default(FALSE)
#  contact_id             :integer
#

class Exhibition < ActiveRecord::Base
  belongs_to :excerpt
  belongs_to :contact
  belongs_to :cover_image, class_name: 'Photo', foreign_key: :cover_image_id
  belongs_to :previous_exhibition, class_name: 'Exhibition', foreign_key: :parent_id
  belongs_to :venue

  has_one :next_exhibition, class_name: 'Exhibition', foreign_key: :parent_id
  has_one :note, as: :notable

  has_many :attachments, as: :attachable
  has_many :child_exhibitions, class_name: 'Exhibition', foreign_key: :parent_id
  has_many :exhibition_works
  has_many :history_changes, -> { where(history_type: 'Exhibition') }, foreign_key: :history_id
  has_many :photos, -> { order(:position) }, as: :photoable
  has_many :works, through: :exhibition_works

  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :excerpt
  accepts_nested_attributes_for :photos, allow_destroy: true

  validates :exhibition_title, presence: true
  validates :exhibition_title, uniqueness: { scope: :opening_date }
  validate :check_open_close_date

  alias_attribute :title, :exhibition_title

  attr_writer :venue_name, :note_content, :excerpt_content, :original_exhibition

  scoped_search on: [:exhibition_title]
  scoped_search in: :venue, on: :venue_name
  scoped_search in: :child_exhibitions, on: :exhibition_title

  def child_exhibitions_with_certain_work(work)
    child_exhibitions.includes(:works).where(works: {id: work.id})
  end

  def has_child?
    child_exhibitions.any?
  end

  def is_child?
    parent_id?
  end

  def opening_closing
    if exhibition_date_string.present?
      exhibition_date_string
    else
      if closing_date.present?
        "#{opening_date.to_formatted_s(:raisonne)} - #{closing_date.to_formatted_s(:raisonne)}"
      elsif opening_date.present?
        opening_date.to_formatted_s(:raisonne)
      else
        ''
      end
    end
  end

  def resort_works
    new_work_ids = works.with_sort_weight.reorder('`sort_weight` ASC').order(cr_number: :asc)
    new_work_ids.each_with_index do |wid, idx|
      exhibition_works.find_by(work_id: wid).set_list_position(idx + 1)
    end
  end

  def exhibition_list(with_icon = true)
    output = ''
    if venue
      output << venue.venue_name
      output << ", #{venue.address.city_state_country}" if venue.address
    end
    output << ', ' if output.present?
    output << title
    output << ", #{opening_closing}" if opening_closing
    output << "&nbsp;<i class='fa exhibition-icon fa-male'></i>" if with_icon && !group_show
    output.html_safe
  end

  def check_open_close_date
    errors.add('closing_date', 'should be later than opening date') if closing_date.present? &&
                                                                       opening_date.present? &&
                                                                       closing_date <= opening_date
  end

  class << self
    def by_year(term)
      where(':year between YEAR(opening_date) and YEAR(closing_date) OR :year = YEAR(opening_date) OR :year = YEAR(closing_date)', year: term.to_i)
    end

    def not_child
      where(parent_id: nil)
    end

    def not_previous_exhibition
      parent_ids = pluck(:parent_id)
      where.not(id: parent_ids)
    end

    def search_exhibition(term)
      if term.to_i > 1900
        joins(:venue)
          .includes(:venue)
          .references(:venue)
          .order('exhibitions.opening_date asc')
          .where('exhibitions.id = :year OR exhibitions.exhibition_title LIKE :term OR venues.venue_name LIKE :term OR :year between YEAR(exhibitions.opening_date) and YEAR(exhibitions.closing_date) OR :year = YEAR(exhibitions.opening_date) OR :year = YEAR(exhibitions.closing_date)', term: "%#{term}%", year: term.to_i).page(0)
      else
        joins(:venue)
          .includes(:venue)
          .references(:venue)
          .order('exhibitions.opening_date asc')
          .where('exhibitions.id = :id OR exhibitions.exhibition_title LIKE :term OR venues.venue_name LIKE :term', term: "%#{term}%", id: term.to_i).page(0)
      end
    end

    def visible
      where(is_hidden: false)
    end

    def filter(type, year, search, sort)
      exhibitions = order(:updated_at).joins('LEFT JOIN exhibitions AS child_exhibitions ON exhibitions.id = child_exhibitions.parent_id')

      case type
      when 'solo'
        exhibitions = exhibitions.where('exhibitions.group_show = ?', false)
      when 'group'
        exhibitions = exhibitions.where('exhibitions.group_show = ?', true)
      end

      if year
        year_begin = year.split('-')[0]
        year_end = year.split('-')[1]
        if year_end.present?
          exhibitions = exhibitions.where('(extract(year from exhibitions.opening_date) BETWEEN :year_begin AND :year_end) OR (extract(year from child_exhibitions.opening_date) BETWEEN :year_begin AND :year_end)', year_begin: year_begin, year_end: year_end)
        else
          exhibitions = exhibitions.where('extract(year from exhibitions.opening_date) = :year_begin OR extract(year from child_exhibitions.opening_date) = :year_begin', year_begin: year_begin)
        end
      end

      if sort
        if sort == 'asc'
          exhibitions = exhibitions.reorder('exhibitions.group_show ASC, exhibitions.opening_date ASC')
        else
          exhibitions = exhibitions.reorder('exhibitions.group_show ASC, exhibitions.opening_date DESC')
        end
      else
        exhibitions = exhibitions.reorder('exhibitions.group_show ASC, exhibitions.opening_date DESC')
      end

      # exhibitions = exhibitions.search_for(search) if search.present?

      if search.present?
        # scoped_search on: [:exhibition_title]
        # scoped_search in: :venue, on: :venue_name
        # scoped_search in: :child_exhibitions, on: :exhibition_title
        related_venues = Venue.includes(:alias).where('venue_name LIKE ?', "%#{search}%")
        related_venues_id = related_venues.map(&:id)
        related_venues.each { |related_venue| related_venues_id.push(related_venue.alias.pluck(:id)) }
        related_venues_id.flatten!
        related_venues_id.uniq!
        if !related_venues.empty?
          exhibitions = exhibitions.joins('LEFT JOIN venues ON venues.id = exhibitions.venue_id')
                                   .where(is_hidden: false)
                                   .where('exhibitions.exhibition_title LIKE :query OR venues.id IN (:ids)', query: "%#{search}%", ids: related_venues_id)
        else
          exhibitions = exhibitions
                        .where(is_hidden: false).where('exhibitions.exhibition_title LIKE :query', query: "%#{search}%")
        end
      end

      exhibitions.uniq
    end

    def advanced_search(query, order = nil, direction = nil)
      exhibitions = joins(:venue).includes(:venue).references(:venue)
      if order.present? && direction.present?
        exhibitions = exhibitions.order("#{order} #{direction}")
      else
        exhibitions = exhibitions.order('exhibitions.opening_date asc')
      end
      if query
        exhibitions = exhibitions.where('venues.venue_name like ?', '%' + query[:venue] + '%') if query[:venue].present?
        if query[:year].present?
          exhibitions = exhibitions.in_year(query[:year])
        else
          opening_date_from = Date.strptime(query[:opening_date_from], '%m-%d-%Y') if query[:opening_date_from].present?
          opening_date_to = Date.strptime(query[:opening_date_to], '%m-%d-%Y') if query[:opening_date_to].present?
          if query[:opening_date_from].present?
            if query[:opening_date_to].present?
              exhibitions = exhibitions.where('opening_date between ? and ?', opening_date_from, opening_date_to)
            else
              exhibitions = exhibitions.where('opening_date >= ?', opening_date_from)
            end
          else
            exhibitions = exhibitions.where('opening_date <= ?', opening_date_to) if query[:opening_date_to].present?
          end
        end
        exhibitions = exhibitions.where(id: query[:ids]) if query[:ids].present?
        exhibitions = exhibitions.where('group_show = ?', query[:group_show]) if query[:group_show].present?
        exhibitions = exhibitions.where('exhibition_title like ?', '%' + query[:exhibition_title] + '%') if query[:exhibition_title].present?
      end
      exhibitions
    end

    def api(params)
      if params[:begin]
        offset_begin = params[:begin].to_i
        if params[:end]
          distance = params[:end].to_i - offset_begin
          exhibitions = offset(offset_begin).limit(distance)
        else
          exhibitions = offset(offset_begin)
        end
      else
        exhibitions = where(1)
      end

      if params[:search]
        exhibitions = exhibitions.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
      end

      exhibitions
    end

    def in_year(year)
      year_begin = year.split('-')[0]
      year_end = year.split('-')[1]
      year_begin_int = year_begin.to_i
      year_begin_begin = Date.new(year_begin_int).beginning_of_year
      year_begin_end = Date.new(year_begin_int).end_of_year
      if year_end.present?
        year_end_int = year_end.to_i
        year_end_begin = Date.new(year_end_int).beginning_of_year
        year_end_end = Date.new(year_end_int).end_of_year
        where(closing_date: (year_end_begin..year_end_end), opening_date: (year_begin_begin..year_begin_end))
      else
        where(opening_date: (year_begin_begin..year_begin_end))
      end
    end
  end
end
