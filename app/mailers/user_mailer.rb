class UserMailer < ActionMailer::Base
  default from: "admin@philipguston.org"

  def suggest_work_changes(work, message)
    @work_changes = Work.find(work)
    admins = User.with_role(:admin).pluck(:email).join(',')
    @message = message
    mail :to => admins, :subject => "Someone suggested correction for work titled: #{@work_changes.title}"
  end

  def test_email(email)
    mail to: email, subject: "Test Email from Philip Guston Website"
  end
end
