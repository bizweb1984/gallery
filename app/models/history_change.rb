# == Schema Information
#
# Table name: history_changes
#
#  id           :integer          not null, primary key
#  user_id      :integer
#  history_id   :integer
#  content      :text
#  created_at   :datetime
#  updated_at   :datetime
#  history_type :string(255)
#

class HistoryChange < ActiveRecord::Base
  belongs_to :work
  belongs_to :user
  belongs_to :exhibition
  belongs_to :venue

  def new_history(text, user, history)
    html = "#{user.email} created new #{history.class.name.titleize.downcase} titled: #{history.title} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, history
  end

  def new_provenance(text, user, work)
    html = "#{user.email} created new provenance for work titled: #{work.title} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, work
  end

  def edit_history(text, user, history)
    html = "#{user.email} updated #{history.class.name.titleize.downcase} titled: #{history.title} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, history
  end

  def edit_provenance(text, user, work, provenance_id)
    html = "#{user.email} updated provenance #{provenance_id} for work titled: #{work.title} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, work
  end

  def delete_history(user, history)
    html = "#{user.email} deleted #{history.class.name.titleize.downcase} titled: #{history.title}"
    set_content html, user, history
  end

  def new_photo(user, history)
    html = "#{user.email} added new photo for #{history.class.name.titleize.downcase} titled: #{history.title}"
    set_content html, user, history
  end

  def default_photo(user, work, photo_id)
    html = "#{user.email} set photo #{photo_id} as a default for work titled: #{work.title}"
    set_content html, user, work
  end

  def new_attachment(user, work)
    html = "#{user.email} added new attachment for work titled: #{work.title}"
    set_content html, user, work
  end

  def delete_photo(user, history, photo_id)
    html = "#{user.email} deleted photo #{photo_id} for #{history.class.name.titleize.downcase} titled: #{history.title}"
    set_content html, user, history
  end

  def delete_attachment(user, work, attachment_id)
    html = "#{user.email} deleted attachment #{attachment_id} for work titled: #{work.title}"
    set_content html, user, work
  end

  def lock_photo(user, history, locked, photo_id)
    if locked == 'locked'
      html = "#{user.email} locked photo #{photo_id} for #{history.class.name.titleize.downcase} titled: #{history.title}"
    else
      html = "#{user.email} unlocked photo #{photo_id} for #{history.class.name.titleize.downcase} titled: #{history.title}"
    end
    set_content html, user, history
  end

  def zoom_photo(user, history, zoomed, photo_id)
    if zoomed == 'can be zoomed'
      html = "#{user.email} allowed photo #{photo_id} to be zoomed for #{history.class.name.titleize.downcase} titled: #{history.title}"
    else
      html = "#{user.email} not allowed photo #{photo_id} to be zoomed for #{history.class.name.titleize.downcase} titled: #{history.title}"
    end
    set_content html, user, history
  end

  def lock_attachment(user, work, locked, attachment_id)
    if locked == 'locked'
      html = "#{user.email} locked attachment #{attachment_id} for work titled: #{work.title}"
    else
      html = "#{user.email} unlocked attachment #{attachment_id} for work titled: #{work.title}"
    end
    set_content html, user, work
  end

  def new_cover_image(user, exhibition, photo_id)
    html = "#{user.email} added new cover image #{photo_id} for exhibition titled: #{exhibition.title}"
    set_content html, user, exhibition
  end

  def add_works_to_association(user, association, work_ids)
    html = "#{user.email} added selected works #{work_ids - ['']} for #{association.class.name.titleize.downcase} titled: #{association.title}"
    set_content html, user, association
  end

  def delete_works_from_association(user, association, work_ids)
    html = "#{user.email} deleted selected works #{work_ids - ['']} for #{association.class.name.titleize.downcase} titled: #{association.title}"
    set_content html, user, association
  end

  def delete_works_from_slideshow(user, slideshow, work_ids, location)
    html = "#{user.email} deleted selected works #{work_ids - ['']} for #{location} slideshow"
    set_content html, user, slideshow
  end

  def delete_archival_photos_from_slideshow(user, slideshow, location)
    html = "#{user.email} deleted selected archival photos #{slideshow.id} for #{location} slideshow"
    set_content html, user, slideshow
  end

  def sort_photos(user, exhibition)
    html = "#{user.email} sorted photos for exhibition titled: #{exhibition.title}"
    set_content html, user, exhibition
  end

  def sort_photo_thumbs(user, work)
    html = "#{user.email} sorted photo thumbs for work titled: #{work.title}"
    set_content html, user, work
  end

  def sort_works(user, association)
    html = "#{user.email} sorted works for #{association.class.name.titleize.downcase} titled: #{association.title}"
    set_content html, user, association
  end

  def sort_provenances(user, work)
    html = "#{user.email} sorted provenances for work titled: #{work.title}"
    set_content html, user, work
  end

  def delete_provenance(user, history, provenance_id)
    html = "#{user.email} deleted provenance #{provenance_id} for #{history.class.name.titleize.downcase} titled: #{history.title}"
    set_content html, user, history
  end

  def sort_slideshow(user, slideshow, location)
    html = "#{user.email} sorted works for #{location} slideshow"
    set_content html, user, slideshow
  end

  def new_venue(text, user, venue)
    html = "#{user.email} created new venue named: #{venue.venue_name} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, venue
  end

  def edit_venue(text, user, venue)
    html = "#{user.email} updated venue named: #{venue.venue_name} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, venue
  end

  def new_publisher(text, user, publisher)
    html = "#{user.email} created new publisher named: #{publisher.publisher_name} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, publisher
  end

  def new_contact(text, user, contact)
    html = "#{user.email} created new contact named: #{contact.name_only} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, contact
  end

  def edit_contact(text, user, contact)
    html = "#{user.email} updated contact named: #{contact.name_only} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, contact
  end

  def delete_contact(user, contact)
    html = "#{user.email} deleted contact named: #{contact.name_only}"
    set_content html, user, contact
  end

  def delete_venue(user, venue)
    html = "#{user.email} deleted venue named: #{venue.venue_name}"
    set_content html, user, venue
  end

  def edit_associated_work_note(text, user, associated_work, association)
    html = "#{user.email} updated note of work: \"##{associated_work.id} - #{associated_work.title}\" for #{association.class.name} titled: #{association.title} with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, association
  end

  def show_work(user, work)
    html = "#{user.email} show work titled: #{work.title}"
    set_content html, user, work
  end

  def hide_work(user, work)
    html = "#{user.email} hide work titled: #{work.title}"
    set_content html, user, work
  end

  def new_inventory(text, user, inventory)
    html = "#{user.email} created new inventory: with the following data:<br/>"
    text.each do |key, value|
      html << "#{key} = #{value}<br/>"
    end
    set_content html, user, inventory
  end

  def undo_inventory(user, inventory)
    html = "#{user.email} undo inventory with the following data:<br/>"
    column_names = Inventory.column_names.collect(&:to_sym)
    column_names.each do |column|
      html << "#{column} : #{inventory.send(column)}<br/>"
    end
    set_content html, user, inventory
  end

  def mark_important_biblio(user, biblio)
    if biblio.is_important?
      html = "#{user.email} has marked bibliography titled: #{biblio.title} important"
    else
      html = "#{user.email} has marked bibliography titled: #{biblio.title} not important"
    end
    set_content html, user, biblio
  end

  def mark_as_issue_verbose_entry_biblio(user, biblio)
    if biblio.issue?
      html = "#{user.email} has marked verbose entry of bibliography titled: #{biblio.title} as issue"
    else
      html = "#{user.email} has marked verbose entry of bibliography titled: #{biblio.title} not as issue"
    end
    set_content html, user, biblio
  end

  def mark_complete_verbose_entry_biblio(user, biblio)
    if biblio.is_complete?
      html = "#{user.email} has marked verbose entry of bibliography titled: #{biblio.title} completed"
    else
      html = "#{user.email} has marked verbose entry of bibliography titled: #{biblio.title} pending"
    end
    set_content html, user, biblio
  end

  private

  def set_content(html, user, history)
    self.content = html
    self.user_id = user.id
    self.history_id = history.id
    self.history_type = history.class.name
  end
end
