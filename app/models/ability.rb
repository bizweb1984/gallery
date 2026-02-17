class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, :all                   # allow everyone to read everything
    if user && user.is_admin?
      can :access, :rails_admin       # only allow admin users to access Rails Admin
      can :dashboard                  # allow access to dashboard
      can :edit_cover_images
      cannot :editor, Bibliography
      if user.is_superadmin?
        can :manage, :all             # allow superadmins to do anything
        if user.is_bibliography_editor?
          editor
        else
          cannot :editor, Bibliography
          cannot :title_edit, Exhibition
        end
      elsif user.is_manager?
        #can :manage, [User, Product]  # allow managers to do anything to products and users
      end
    elsif user.is_bibliography_editor?
      editor
      cannot :read, :all
    end
    if user.is_reference_user?
      can :edit, :all
      can :create_attachment, :all
      can :search, Work
      can :add_selected_works, :all
      can :delete_selected_works, :all
    end
    if user.is_exhibition_photo_editor?
      cannot :read, :all
      can :index, Exhibition
      can :edit, Exhibition
      can :edit_photo, Exhibition
      can :create_photo, Exhibition
      can :delete_photo, Exhibition
      can :lock_photo, Exhibition
      can :sort_photos, Exhibition
    end
  end

  def editor
    can :editor, Bibliography
    can :history, Bibliography
    can :update_verbose_entry, Bibliography
    can :mark_verbose_entry_as_issue, Bibliography
    can :mark_verbose_entry_complete, Bibliography
    can :update_note_issue, Bibliography
    can :title_edit, Exhibition
  end
end
