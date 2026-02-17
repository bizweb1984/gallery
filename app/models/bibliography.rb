# == Schema Information
#
# Table name: bibliographies
#
#  id                       :integer          not null, primary key
#  work_id                  :integer
#  entity_id                :integer
#  bibliography             :string(255)
#  type_id                  :integer
#  author_id                :integer
#  publish_date             :date
#  volume                   :string(255)
#  part                     :string(255)
#  edition                  :string(255)
#  pages                    :string(255)
#  excerpt_id               :integer
#  created_at               :datetime
#  updated_at               :datetime
#  bibliography_type_id     :integer
#  reference_number         :string(255)
#  owned                    :boolean
#  in_out                   :boolean
#  sort_date                :date
#  virtual_entry            :text
#  venue_id                 :integer
#  comment                  :text
#  verbose_entry            :text
#  is_process_verbose_entry :boolean          default(TRUE)
#  short_entry              :text
#  is_bibliography_work     :boolean          default(FALSE)
#  is_important             :boolean          default(FALSE)
#  issue                    :boolean          default(FALSE)
#  note_issue               :text
#  is_complete              :boolean          default(FALSE)
#  is_hidden                :boolean          default(FALSE)
#

class Bibliography < ActiveRecord::Base
  belongs_to :bibliography_type
  belongs_to :excerpt
  belongs_to :entity, class_name: 'Publisher', foreign_key: 'entity_id'
  belongs_to :author, class_name: 'Contact', foreign_key: 'author_id'
  belongs_to :venue

  has_one :note, as: :notable
  has_one :photo, as: :photoable

  has_many :bibliography_works
  has_many :works, through: :bibliography_works
  has_many :history_changes, -> { where(history_type: 'Bibliography') }, foreign_key: :history_id
  has_many :original_verbose_entries

  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :excerpt
  accepts_nested_attributes_for :entity
  accepts_nested_attributes_for :author

  # validate :note, :presence => true
  validates :bibliography_type_id, presence: true
  validates :bibliography, presence: true
  validates :verbose_entry, presence: true

  before_save :set_virtual_entry, if: :is_process_verbose_entry

  alias_attribute :title, :bibliography

  attr_writer :publication_date, :publication_city, :auction_date, :university, :journal_name, :caption,
              :mag_or_newspaper_name, :url, :date_accessed, :ref_book_title, :scene, :distributor, :auction_title,
              :editor, :section, :sponsor, :duration, :size, :medium, :contributor, :details, :original_pub_date,
              :venue_name, :author_name, :note_content, :excerpt_content, :entity_name, :updated_time, :created_time,
              :book_title, :exhibition_catalogue_title, :exhibition_catalogue_date_from, :exhibition_catalogue_date_to

  scoped_search on: [:bibliography]

  def self.api(params)
    if params[:begin]
      offset_begin = params[:begin].to_i
      if params[:end]
        distance = params[:end].to_i - offset_begin
        bibliographies = offset(offset_begin).limit(distance)
      else
        bibliographies = offset(offset_begin)
      end
    else
      bibliographies = where(1)
    end

    if params[:search]
      bibliographies = bibliographies.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
    end

    bibliographies
  end

  def self.advanced_search(query)
    bibliographies = order('bibliographies.id')
    if query

      bibliographies = bibliographies.where('verbose_entry like ?', '%' + query[:verbose_entry] + '%') if query[:verbose_entry].present?
      bibliographies = bibliographies.where('short_entry like ?', '%' + query[:short_entry] + '%') if query[:short_entry].present?
      bibliographies = bibliographies.where('bibliography like ?', '%' + query[:bibliography] + '%') if query[:bibliography].present?
      bibliographies = bibliographies.joins(:author).where("contacts.first_name like ? or contacts.last_name like ? or concat(contacts.first_name, ' ', contacts.last_name) like ?", '%' + query[:author] + '%', '%' + query[:author] + '%', '%' + query[:author] + '%') if query[:author].present?
      bibliographies = bibliographies.joins(:entity).where('publishers.publisher_name like ?', '%' + query[:publisher] + '%') if query[:publisher].present?
      bibliographies = bibliographies.joins(:venue).where('venues.venue_name like ?', '%' + query[:venue] + '%') if query[:venue].present?
      bibliographies = bibliographies.where('bibliography_type_id = ?', query[:bibliography_type]) if query[:bibliography_type].present?
      bibliographies = bibliographies.where('publish_date = ?', Date.strptime(query[:published_date], '%m-%d-%Y')) if query[:published_date].present?
      bibliographies = bibliographies.where('sort_date = ?', Date.strptime(query[:sort_date], '%m-%d-%Y')) if query[:sort_date].present?
      bibliographies = bibliographies.where(id: query[:ids]) if query[:ids].present?
    end
    bibliographies
  end

  def self.visible
    where(is_hidden: false)
  end

  def publication_date
    @publication_date ||
      if virtual_entry.present?
        if bibliography_type_id == BibliographyType::TypeId::BOOK_PRINT
          virtual_entry.split('|')[7].strip if virtual_entry.present? && virtual_entry.split('|')[7].present?
        else
          match = virtual_entry.match(/((?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|Tues|Thur|Thurs|Sun|Mon|Tue|Wed|Thu|Fri|Sat),\s)?(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:tember)?|Sept|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)?(\s\d{1,2},)?(\s\d{4})/)
          if match.present?
            case bibliography_type_id
            when BibliographyType::TypeId::AUCTION_CATALOGUE, BibliographyType::TypeId::DICTIONARY_PRINT
              match[3].strip
            else
              match[0].strip
            end
          end
        end
      end
  end

  def publication_city
    if virtual_entry
      @publication_city || case bibliography_type_id
                           when BibliographyType::TypeId::BOOK_PRINT
                             virtual_entry.split('|')[10].strip if virtual_entry.present? && virtual_entry.split('|')[10].present?
                           when BibliographyType::TypeId::AUCTION_CATALOGUE
                             virtual_entry.split('|')[3].strip if virtual_entry.split('|')[1].present?
                           when BibliographyType::TypeId::PHD_DISSERTATION_PRINT, BibliographyType::TypeId::DICTIONARY_PRINT
                             virtual_entry.split('|')[3].strip if virtual_entry.split('|')[3].present?
                           when BibliographyType::TypeId::LECTURE
                             virtual_entry.split('|')[2].strip if virtual_entry.split('|')[2].present?
                           when BibliographyType::TypeId::VIDEO, BibliographyType::TypeId::OTHER_MEDIA
                             virtual_entry.split('|')[7].strip if virtual_entry.split('|')[7].present?
        end
    end
  end

  def mag_or_newspaper_name
    @mag_or_newspaper_name || (virtual_entry.split('|')[2].strip if virtual_entry.present? && virtual_entry.split('|')[2].present? && (bibliography_type_id == BibliographyType::TypeId::MAGAZINE_PRINT || bibliography_type_id == BibliographyType::TypeId::MAGAZINE_WEB || bibliography_type_id == BibliographyType::TypeId::NEWSPAPER_PRINT || bibliography_type_id == BibliographyType::TypeId::NEWSPAPER_WEB))
  end

  def caption
    @caption || (virtual_entry.split('|')[4].strip.tr('"', '') if virtual_entry.present? && virtual_entry.split('|')[4].present? && (bibliography_type_id == BibliographyType::TypeId::JOURNAL_PRINT || bibliography_type_id == BibliographyType::TypeId::MAGAZINE_PRINT || bibliography_type_id == BibliographyType::TypeId::MAGAZINE_WEB))
  end

  # Auction
  def auction_date
    @auction_date || (virtual_entry.split('|')[6].to_date if virtual_entry.present? && virtual_entry.split('|')[6].present? && bibliography_type_id == BibliographyType::TypeId::AUCTION_CATALOGUE)
  end

  def auction_title
    @auction_title || (virtual_entry.split('|')[5].strip if virtual_entry.present? && virtual_entry.split('|')[5].present? && bibliography_type_id == BibliographyType::TypeId::AUCTION_CATALOGUE)
  end

  # Book
  def editor
    @editor || (virtual_entry.split('|')[2].strip if virtual_entry.present? && virtual_entry.split('|')[2].present? && (bibliography_type_id == BibliographyType::TypeId::BOOK_PRINT || bibliography_type_id == BibliographyType::TypeId::AUCTION_CATALOGUE))
  end

  def original_pub_date
    @original_pub_date || (virtual_entry.split('|')[4].strip if virtual_entry.present? && virtual_entry.split('|')[4].present? && bibliography_type_id == BibliographyType::TypeId::BOOK_PRINT)
  end

  def book_title
    @book_title || (virtual_entry.split('|')[8].strip if virtual_entry.present? && virtual_entry.split('|')[8].present? && bibliography_type_id == BibliographyType::TypeId::BOOK_PRINT)
  end

  # Journal
  def journal_name
    @journal_name || (virtual_entry.split('|')[2].strip if virtual_entry.present? && virtual_entry.split('|')[2].present? && bibliography_type_id == BibliographyType::TypeId::JOURNAL_PRINT)
  end

  # Lecture
  def sponsor
    @sponsor || (virtual_entry.split('|')[4].strip if virtual_entry.present? && virtual_entry.split('|')[4].present? && bibliography_type_id == BibliographyType::TypeId::LECTURE)
  end

  # Dictionary
  def ref_book_title
    @ref_book_title || (virtual_entry.split('|')[1].strip if virtual_entry.present? && virtual_entry.split('|')[1].present? && bibliography_type_id == BibliographyType::TypeId::DICTIONARY_PRINT)
  end

  # Video
  def distributor
    @distributor || (virtual_entry.split('|')[3].strip if virtual_entry.present? && virtual_entry.split('|')[3].present? && (bibliography_type_id == BibliographyType::TypeId::VIDEO || bibliography_type_id == BibliographyType::TypeId::OTHER_MEDIA))
  end

  def contributor
    @contributor || (virtual_entry.split('|')[4].strip if virtual_entry.present? && virtual_entry.split('|')[4].present? && bibliography_type_id == BibliographyType::TypeId::VIDEO)
  end

  def medium
    @medium || (virtual_entry.split('|')[6].strip if virtual_entry.present? && virtual_entry.split('|')[6].present? && (bibliography_type_id == BibliographyType::TypeId::VIDEO || bibliography_type_id == BibliographyType::TypeId::OTHER_MEDIA))
  end

  # PhD
  def university
    @university || (virtual_entry.split('|')[2].strip if virtual_entry.present? && virtual_entry.split('|')[2].present? && bibliography_type_id == BibliographyType::TypeId::PHD_DISSERTATION_PRINT)
  end

  def scene
    @scene || (virtual_entry.split('|')[1].strip if virtual_entry.present? && virtual_entry.split('|')[1].present? && (bibliography_type_id == BibliographyType::TypeId::OTHER_MEDIA || bibliography_type_id == BibliographyType::TypeId::VIDEO))
  end

  # Newapaper
  def section
    @section || (virtual_entry.split('|')[5].strip if virtual_entry.present? && virtual_entry.split('|')[5].present? && (bibliography_type_id == BibliographyType::TypeId::NEWSPAPER_PRINT || bibliography_type_id == BibliographyType::TypeId::NEWSPAPER_WEB))
  end

  # Web
  def url
    if virtual_entry
      @url || case bibliography_type_id
              when BibliographyType::TypeId::MAGAZINE_WEB
                virtual_entry.split('|')[5].strip if virtual_entry.split('|')[5].present?
              when BibliographyType::TypeId::NEWSPAPER_WEB
                virtual_entry.split('|')[6].strip if virtual_entry.split('|')[6].present?
              when BibliographyType::TypeId::WEBSITE
                virtual_entry.split('|')[4].strip if virtual_entry.split('|')[4].present?
              when BibliographyType::TypeId::OTHER_MEDIA
                virtual_entry.split('|')[9].strip if virtual_entry.split('|')[4].present?
        end
    end
  end

  def details
    @details || (virtual_entry.split('|')[3].strip if virtual_entry.present? && virtual_entry.split('|')[3].present? && bibliography_type_id == BibliographyType::TypeId::WEBSITE)
  end

  def date_accessed
    @date_accessed || if virtual_entry.present?
                        match = virtual_entry.match(/(accessed: ((?:January|February|March|April|May|June|July|August|September|October|November|December)?(\s\d{1,2},)?(\s\d{4})))/)
                        if match.present?
                          if BibliographyType::TypeId::MAGAZINE_WEB || BibliographyType::TypeId::NEWSPAPER_WEB || BibliographyType::TypeId::WEBSITE || BibliographyType::TypeId::OTHER_MEDIA
                            match[2].strip.to_date
                          end
                        end
    end
  end

  # Other
  def duration
    @duration || (virtual_entry.split('|')[4].strip if virtual_entry.present? && virtual_entry.split('|')[4].present? && bibliography_type_id == BibliographyType::TypeId::OTHER_MEDIA)
  end

  def size
    @size || (virtual_entry.split('|')[5].strip if virtual_entry.present? && virtual_entry.split('|')[5].present? && bibliography_type_id == BibliographyType::TypeId::OTHER_MEDIA)
  end

  def show_virtual_entry
    virtual_entry.split(' |').delete_if(&:blank?).join(',') if virtual_entry.present?
  end

  # Exhibition Catalogue
  def exhibition_catalogue_title
    @exhibition_catalogue_title || (virtual_entry.split('|')[5].strip if virtual_entry.present? && virtual_entry.split('|')[5].present? && bibliography_type_id == BibliographyType::TypeId::EXHIBITION_CATALOGUE)
  end

  def exhibition_catalogue_date_from
    @exhibition_catalogue_date_from ||
      if virtual_entry.present?
        if virtual_entry.split('|')[6].present?
          if bibliography_type_id == BibliographyType::TypeId::EXHIBITION_CATALOGUE
            date_from = virtual_entry.split('|')[6]
            date_from.split('-')[0].to_date if date_from.split('-')[0].present?
          end
        end
      end
  end

  def exhibition_catalogue_date_to
    @exhibition_catalogue_date_to ||
      if virtual_entry.present?
        if virtual_entry.split('|')[6].present?
          if bibliography_type_id == BibliographyType::TypeId::EXHIBITION_CATALOGUE
            date_from = virtual_entry.split('|')[6]
            date_from.split('-')[1].to_date if date_from.split('-')[1].present?
          end
        end
      end
  end

  def icon
    case bibliography_type_id
    when BibliographyType::TypeId::BOOK_PRINT
      'icons/icons_2.png'
    when BibliographyType::TypeId::AUCTION_CATALOGUE
      'icons/icons_2.png'
    when BibliographyType::TypeId::PHD_DISSERTATION_PRINT
      'icons/icons_10.png'
    when BibliographyType::TypeId::JOURNAL_PRINT
      'icons/icons_3.png'
    when BibliographyType::TypeId::MAGAZINE_PRINT
      'icons/icons_4.png'
    when BibliographyType::TypeId::MAGAZINE_WEB
      'icons/icons_4.png'
    when BibliographyType::TypeId::NEWSPAPER_PRINT
      'icons/icons_5.png'
    when BibliographyType::TypeId::NEWSPAPER_WEB
      'icons/icons_5.png'
    when BibliographyType::TypeId::LECTURE
      'icons/icons_9.png'
    when BibliographyType::TypeId::DICTIONARY_PRINT
      'icons/icons_2.png'
    when BibliographyType::TypeId::OTHER_MEDIA
      'icons/icons_2.png'
    when BibliographyType::TypeId::VIDEO
      'icons/icons_7.png'
    when BibliographyType::TypeId::WEBSITE
      'icons/icons_8.png'
    when BibliographyType::TypeId::EXHIBITION_CATALOGUE
      'icons/icons_13.png'
    end
  end

  def verbose_entry_plus(work)
    result = verbose_entry
    if bibliography_works.present?
      associated_work = bibliography_works.where(work_id: work.id).first
      if associated_work.note.present?
        result.chomp!('.') if result.end_with?('.')
        result << ', ' if result.present?
        result << associated_work.note.note
      end
    end
    result
  end

  def self.filter(type, year, search)
    bibliographies = order(:sort_date)
    case type
    when 'books'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::BOOK_PRINT)
    when 'journals'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::JOURNAL_PRINT)
    when 'magazines'
      bibliographies = bibliographies.where('bibliography_type_id IN (?)', [BibliographyType::TypeId::MAGAZINE_PRINT, BibliographyType::TypeId::MAGAZINE_WEB])
    when 'newspapers'
      bibliographies = bibliographies.where('bibliography_type_id IN (?)', [BibliographyType::TypeId::NEWSPAPER_PRINT, BibliographyType::TypeId::NEWSPAPER_WEB])
    when 'catalogues'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::AUCTION_CATALOGUE)
    when 'video'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::VIDEO)
    when 'web'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::WEBSITE)
    when 'lectures'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::LECTURE)
    when 'writings'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::PHD_DISSERTATION_PRINT)
    when 'exhibitions'
      bibliographies = bibliographies.where('bibliography_type_id = ?', BibliographyType::TypeId::EXHIBITION_CATALOGUE)
    end

    if year
      year_begin = year.split('-')[0]
      year_end = year.split('-')[1]
      if year_end.present?
        bibliographies = bibliographies.where('extract(year from sort_date) BETWEEN ? AND ?', year_begin, year_end)
      else
        bibliographies = bibliographies.where('extract(year from sort_date) = ?', year_begin)
      end
    end

    bibliographies = bibliographies.where('verbose_entry LIKE ?', '%' + search + '%') if search

    bibliographies
  end

  def self.editor_search(params)
    bibliographies = self
    if params
      bibliographies = bibliographies.where('id = ?', params[:biblio_id]) if params[:biblio_id].present?
      bibliographies = bibliographies.where('bibliography like ?', '%' + params[:bibliography] + '%') if params[:bibliography].present?
      bibliographies = bibliographies.where('issue = ?', true) if params[:issue].present?
    end
    bibliographies
  end

  private

  def set_virtual_entry
    entry = []
    author_name = Contact.find(author_id) if author_id.present?
    venue = Venue.find(venue_id) if venue_id.present?
    publisher = Publisher.find(entity_id) if entity_id.present?

    case bibliography_type_id
    when BibliographyType::TypeId::BOOK_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << bibliography
      entry << editor
      entry << part
      entry << original_pub_date
      entry << edition
      entry << volume
      entry << publication_date
      entry << book_title
      entry << pages
      entry << publication_city

    when BibliographyType::TypeId::AUCTION_CATALOGUE
      entry << if venue_id.present?
                 "\"#{bibliography}\" held at #{venue.venue_name}"
               else
                 "\"#{bibliography}\""
               end
      entry << publication_date
      entry << editor
      entry << publication_city
      entry << (entity_id.present? ? publisher.publisher_name : '')
      entry << auction_title
      entry << auction_date.to_formatted_s(:long) if auction_date.present?

    when BibliographyType::TypeId::PHD_DISSERTATION_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\" PhD diss."
      entry << university
      entry << publication_city
      entry << publication_date
      entry << pages

    when BibliographyType::TypeId::JOURNAL_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << journal_name
      entry << volume
      entry << caption
      entry << "(#{publication_date})" if publication_date.present?

    when BibliographyType::TypeId::MAGAZINE_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << mag_or_newspaper_name
      entry << publication_date
      entry << caption

    when BibliographyType::TypeId::MAGAZINE_WEB
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << mag_or_newspaper_name
      entry << (publication_date.present? ? "(#{publication_date}):" : '')
      entry << (caption.present? ? "\"#{caption}\"" : '')
      entry << url
      entry << "(accessed: #{date_accessed.to_formatted_s(:long)})" if date_accessed.present?

    when BibliographyType::TypeId::NEWSPAPER_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << mag_or_newspaper_name
      entry << publication_date
      entry << edition
      entry << section
      entry << pages

    when BibliographyType::TypeId::NEWSPAPER_WEB
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << mag_or_newspaper_name
      entry << publication_date
      entry << edition
      entry << section
      entry << url
      entry << "(accessed: #{date_accessed.to_formatted_s(:long)})" if date_accessed.present?

    when BibliographyType::TypeId::LECTURE
      entry << (author_id.present? ? author_name.name_only : '')
      entry << "\"#{bibliography}\""
      entry << publication_city
      entry << publication_date
      entry << sponsor

    when BibliographyType::TypeId::DICTIONARY_PRINT
      entry << (author_id.present? ? author_name.name_only : '')
      entry << ref_book_title
      entry << "\"#{bibliography}\""
      entry << publication_city
      entry << publication_date

    when BibliographyType::TypeId::OTHER_MEDIA
      entry << (author_id.present? ? author_name.name_only : '')
      entry << scene
      entry << bibliography
      entry << distributor
      entry << duration
      entry << size
      entry << medium
      entry << publication_city
      entry << publication_date
      entry << url
      entry << "(accessed: #{date_accessed.to_formatted_s(:long)})" if date_accessed.present?

    when BibliographyType::TypeId::VIDEO
      entry << (author_id.present? ? author_name.name_only : '')
      entry << scene
      entry << "\"#{bibliography}\""
      entry << distributor
      entry << contributor
      entry << volume
      entry << medium
      entry << publication_city
      entry << publication_date

    when BibliographyType::TypeId::WEBSITE
      entry << (venue_id.present? ? venue.venue_name : '')
      entry << "\"#{bibliography}\""
      entry << publication_date
      entry << details
      entry << url
      entry << "(accessed: #{date_accessed.to_formatted_s(:long)})" if date_accessed.present?

    when BibliographyType::TypeId::EXHIBITION_CATALOGUE
      entry << if venue_id.present?
                 "\"#{bibliography}\" held at #{venue.venue_name}"
               else
                 "\"#{bibliography}\""
               end
      entry << publication_date
      entry << editor
      entry << publication_city
      entry << (entity_id.present? ? publisher.publisher_name : '')
      entry << exhibition_catalogue_title
      if exhibition_catalogue_date_from.present?
        if exhibition_catalogue_date_to.present?
          entry << "#{exhibition_catalogue_date_from.to_formatted_s(:long)} - #{exhibition_catalogue_date_to.to_formatted_s(:long)}"
        else
          entry << exhibition_catalogue_date_from.to_formatted_s(:long)
        end
      end

    end
    self.virtual_entry = entry.join(' | ')
  end
end
