class Admin::SettingsController < AdminController
  def index
    @global_settings = GlobalSetting.all
  end

  def update
    if params['home']
      GlobalSetting.find_by(name: 'home').update(value: true)
    else
      GlobalSetting.find_by(name: 'home').update(value: false)
    end

    if params['register']
      GlobalSetting.find_by(name: 'register').update(value: true)
    else
      GlobalSetting.find_by(name: 'register').update(value: false)
    end
    redirect_to action: :index
  end
end