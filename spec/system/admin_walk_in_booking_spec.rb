require "rails_helper"

# E2E (desktop): the owner books a new walk-in client with Rui. It is confirmed at once, with no code.
RSpec.describe "Admin: walk-in booking", desktop: true do
  it "the owner creates a booking for another member" do
    sign_in_as users(:cintia)
    visit admin_agenda_path
    click_on I18n.t("admin.agenda.show.new_booking")

    # Each change submits the filter by itself (auto-submit) and reloads the times.
    find("#service_id").find("option", text: /\A#{services(:beard).name} ·/).select_option
    expect(page).to have_current_path(/service_id=#{services(:beard).id}/)
    select users(:rui).name, from: "user_id"
    expect(page).to have_current_path(/user_id=#{users(:rui).id}/)
    fill_in "date", with: Date.new(2026, 12, 3)
    expect(page).to have_current_path(/date=2026-12-03/)

    find("label", text: "15:00").click
    fill_in I18n.t("admin.bookings.new.client_fields.name"), with: "Pedro Costa"
    fill_in I18n.t("admin.bookings.new.client_fields.phone"), with: "914 555 222"
    click_on I18n.t("admin.bookings.new.submit")

    expect(page).to have_content(I18n.t("admin.bookings.create.created"))
    expect(page).to have_content("Pedro Costa")
    expect(page).to have_content(users(:rui).name)

    booking = Client.find_by!(phone: "+351914555222").bookings.sole
    expect(booking).to have_attributes(
      status: "confirmed", source: "staff", user: users(:rui), service: services(:beard),
      starts_at: lisbon("2026-12-03 15:00")
    )
    expect(sent_sms.map { |sms| sms[:body] }.grep(/\b\d{6}\b/)).to be_empty # no confirmation code
  end
end
