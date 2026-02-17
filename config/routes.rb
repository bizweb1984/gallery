Guston::Application.routes.draw do
  require 'sidekiq/web'

  mount Sidekiq::Web, at: '/sidekiq'
  mount RedactorRails::Engine => '/redactor_rails'
  mount RailsAdmin::Engine => '/admin2', as: 'rails_admin'
  devise_for :users, controllers: {
    sessions: 'sessions',
    confirmations: 'confirmations',
    registrations: 'registrations'
  }

  namespace :admin do
    get 'settings', to: 'settings#index'
    post 'update_settings', to: 'settings#update'

    resources :backups, only: [:index] do
      member do
        delete 'destroy', as: 'destroy'
        get 'restore'
      end
      collection do
        get 'create', as: 'create'
        get 'scoped_search'
        post 'upload'
      end
    end
    resources :works do
      member do
        post 'create_photo'
        get 'default_photo/:photoid', to: 'works#default_photo', as: 'default_photo'
        get 'lock_photo/:photoid', to: 'works#lock_photo', as: 'lock_photo'
        delete 'delete_photo/:photoid', to: 'works#delete_photo', as: 'delete_photo'

        post 'create_attachment'
        get 'lock_attachment/:attachmentid', to: 'works#lock_attachment', as: 'lock_attachment'
        delete 'delete_attachment/:attachmentid', to: 'works#delete_attachment', as: 'delete_attachment'

        get 'new_provenance'
        post 'create_provenance'
        get 'edit_provenance/:provenanceid', to: 'works#edit_provenance', as: 'edit_provenance'
        put 'update_provenance/:provenanceid', to: 'works#update_provenance', as: 'update_provenance'
        post 'delete_provenance'

        post 'create_exhibition'
        post 'create_bibliography'

        get 'search_contact', to: 'works#search_contact', as: 'search_contact'
        get 'new_proverlay'

        get 'history'

        post 'create_archival_photo'
        post 'set_provenance_owner'
        get 'zoom_photo/:photoid', to: 'works#zoom_photo', as: 'zoom_photo'

        post 'upload_provenance_attachment', to: 'works#upload_provenance_attachment'
        delete 'delete_provenance_attachment', to: 'works#delete_provenance_attachment'
        post 'lock_provenance_attachment', to: 'works#lock_provenance_attachment'
      end

      collection do
        post 'create_suggestion'
        # get "autocomplete_contact_name"
        get 'search'
        post 'sort_provenances', to: 'works#sort_provenances'
        post 'sort_photos', to: 'works#sort_photos'
        get 'scoped_search'
        get 'pdfs'
        get 'create_pdfs'
        post 'hide_work'
        post 'show_work'
        get 'medium_types'
        get 'export'
        get 'export_page'
        get 'export_status'
        get 'export_download'
      end
    end

    post 'create_contact', to: 'contacts#create_contact', as: 'create_contact'

    resources :exhibitions do
      member do
        post 'create_photo'
        delete 'delete_photo/:photo_id', to: 'exhibitions#delete_photo', as: 'delete_photo'
        get 'lock_photo/:photo_id', to: 'exhibitions#lock_photo', as: 'lock_photo'
        post 'sort_photos'
        post 'lock_photo_all', to: 'exhibitions#lock_photo_all', as: 'lock_photo_all'
        get 'history'

        post 'create_attachment'
        get 'lock_attachment/:attachmentid', to: 'exhibitions#lock_attachment', as: 'lock_attachment'
        delete 'delete_attachment/:attachmentid', to: 'exhibitions#delete_attachment', as: 'delete_attachment'
        get 'works/:work_id/edit', to: 'exhibitions#edit_note', as: 'edit_note'
        post 'resort'
        delete 'remove_parent_exhibition'
      end
      get 'search_work', to: 'works#search'

      post 'add_selected_works', to: 'works#add_selected_works'
      delete 'delete_selected_works', to: 'works#delete_selected_works'
      post 'sort_works', to: 'works#sort_works'
      collection do
        get 'title_edit', to: 'exhibitions#title_edit'
        get 'scoped_search'
        get 'search'
        post 'save_exhibition_title'
      end
    end

    resources :venues do
      member do
        post 'create_photo'
        get 'default_photo/:photoid', to: 'venues#default_photo', as: 'default_photo'
        delete 'delete_photo/:photoid', to: 'venues#delete_photo', as: 'delete_photo'
        get 'lock_photo/:photoid', to: 'venues#lock_photo', as: 'lock_photo'
        get 'zoom_photo/:photoid', to: 'venues#zoom_photo', as: 'zoom_photo'
      end
      collection do
        get 'search'
        get 'scoped_search'
      end
    end

    resources :bibliographies do
      get 'search_work', to: 'works#search'
      post 'add_selected_works', to: 'works#add_selected_works'
      delete 'delete_selected_works', to: 'works#delete_selected_works'
      post 'sort_works', to: 'works#sort_works'
      member do
        get 'history'
        post 'create_photo'
        get 'works/:work_id/edit', to: 'bibliographies#edit_note', as: 'edit_note'
        post 'save_editor_history'
        post 'delete_editor_history'
      end
      collection do
        post 'update_selected_temp_works'
        get 'scoped_search'
        post 'mark_important'
        get 'editor'
        post 'mark_verbose_entry_complete'
        post 'mark_verbose_entry_as_issue'
        post 'update_verbose_entry'
        post 'update_note_issue'
      end
    end

    resources :contacts do
      collection do
        get 'search'
        get 'scoped_search'
        get 'search_contact_type', to: 'contacts#search_contact_type', as: 'search_contact_type'
        post 'create_from_venue'
      end
      member do
        get 'history'
        delete 'destroy_from_venue'
        delete 'delete_venue'
        post 'add_venue'
      end
    end

    resources :publishers do
      collection do
        get 'search'
      end
    end

    resources :archival_photos do
      get 'search_work', to: 'works#search'
      post 'add_selected_works', to: 'works#add_selected_works'
      delete 'delete_selected_works', to: 'works#delete_selected_works'
      post 'sort_works', to: 'works#sort_works'
      member do
        get 'history'
        post 'create_photo'
      end
      collection do
        get 'scoped_search'
        get 'search'
        post 'create_photo'
      end
    end

    resources :slideshows, only: [:create, :edit, :update] do
      collection do
        post 'sort_slideshow', to: 'slideshows#sort_slideshow'
        delete 'delete_selected_works', to: 'slideshows#delete_selected_works'
        delete '/:id/delete_scrapbook', to: 'slideshows#delete_scrapbook', as: 'delete_scrapbook'
        get '/:place', to: 'slideshows#index', as: 'index'
      end
    end

    resources :content_texts, only: [:index] do
      collection do
        put 'update_texts'
      end
    end

    resources :bibliography_works, only: [:update], to: 'bibliographies#update_note'
    resources :exhibition_works, only: [:update], to: 'exhibitions#update_note'

    resources :saved_searches, only: [:new, :edit, :destroy]
    resources :saved_recordsets, only: [:new, :edit, :destroy]

    resources :inventories, only: [:new, :create] do
      member do
        get 'history'
        delete 'undo'
      end
      collection do
        get 'search_work'
        get 'show_work_info/:work_id', to: 'inventories#show_work_info', as: 'show_work_info'
      end
    end

    resources :inventory_locations do
      member do
        get 'history'
      end
      collection do
        get 'search'
      end
    end
  end

  namespace :api do
    get  'bibliography_types', to: 'bibliography_types#index'
    post 'bibliography_types/new', to: 'bibliography_types#new'
    post 'bibliography_types/:id/edit', to: 'bibliography_types#edit'

    get  'bibliographies', to: 'bibliographies#index'
    post 'bibliographies/new', to: 'bibliographies#new'
    post 'bibliographies/:id/edit', to: 'bibliographies#edit'

    get  'exhibitions', to: 'exhibitions#index'
    post 'exhibitions/new', to: 'exhibitions#new'
    post 'exhibitions/:id/edit', to: 'exhibitions#edit'

    get  'works', to: 'works#index'
    post 'works/new', to: 'works#new'
    post 'works/:id/edit', to: 'works#edit'
    post 'works/:id/new_photo', to: 'works#new_photo'
    get 'works/:id/photo', to: 'works#photo'
    get 'works/:id/delete_photo', to: 'works#delete_photo'

    get  'provenances', to: 'provenances#index'
    post 'provenances/new', to: 'provenances#new'
    post 'provenances/:id/edit', to: 'provenances#edit'

    get  'contacts', to: 'contacts#index'
    post 'contacts/new', to: 'contacts#new'
    post 'contacts/:id/edit', to: 'contacts#edit'
    post 'contacts/:contact_id/new_address', to: 'contacts#new_address'
    post 'contacts/:contact_id/edit_address', to: 'contacts#edit_address'
  end

  resources :home, only: [:index] do
    collection do
      get 'chronology'
      get 'catalogue_raisonne'
      get 'exhibitions/:id', to: 'home#exhibition', as: 'exhibitions'
      get 'exhibitions', to: 'home#exhibitions', as: 'exhibitions_list'
      get 'life_home'
      get 'museum_collection'
      get 'museum_collection_list'
      get 'museum_collection/:id', to: 'home#museum_collection_detail', as: 'museum_collection_detail'
      get 'raisonne_view/:id', to: 'home#raisonne_view', as: 'raisonne_view'
      get 'raisonne_view_pdf/:cr', to: 'home#raisonne_view_pdf', as: 'raisonne_view_pdf'
      get 'scrapbook'
      get 'search_result'
      get 'selected_books'
      get 'works'
      get 'selected_paintings'
      get 'selected_drawings'
      get 'a_retrospective_view'
      get 'bibliography'
      get 'get_work_photos'
      get 'museum_collection_search'
      get 'select_work_type'
    end

    member do
      get 'popup'
      get 'scrapbook_view'
    end
  end

  get '/admin', to: 'admin#index', as: 'admin_root'
  get '/', to: 'home#home', as: 'home_home'
  root 'admin/works#index'
end
