# Auxiliares dos E2E (spec/system).
module SystemHelpers
  # Entra no backoffice pelo formulário, como uma pessoa (palavra-passe das fixtures).
  def sign_in_as(user, password: "password123")
    visit new_session_path
    fill_in I18n.t("sessions.new.email"), with: user.email_address
    fill_in I18n.t("sessions.new.password"), with: password
    click_on I18n.t("sessions.new.submit")
    expect(page).to have_content(I18n.t("sessions.create.welcome", name: user.first_name))
  end
end

RSpec.configure do |config|
  config.include SystemHelpers, type: :system
end
