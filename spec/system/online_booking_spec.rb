require "rails_helper"

# E2E in a real Chrome, on a phone screen (390×844).
RSpec.describe "Online booking" do
  it "the client books on the website and confirms with the code; a wrong code shows a warning" do
    visit root_path
    within("main") { first(:link, I18n.t("website.book_button_component.label")).click }

    within "dialog" do
      click_on services(:haircut).name
      click_on users(:rui).first_name
      click_on "10:00" # today (Tuesday 1/12), the first time after the minimum notice

      fill_in I18n.t("widget.bookings.details.name"), with: "Ana Silva"
      fill_in I18n.t("widget.bookings.details.phone"), with: "913 000 111"
      check "consent"
      click_on I18n.t("widget.bookings.details.submit")

      expect(page).to have_content(I18n.t("widget.verifications.new.title"))
      code = last_sms_code
      wrong = format("%06d", (code.to_i + 1) % 1_000_000)

      fill_in I18n.t("widget.verifications.new.code"), with: wrong # submits by itself at 6 digits (like SMS autofill)
      expect(page).to have_content(I18n.t("commands.verification.check.wrong_code"))

      fill_in I18n.t("widget.verifications.new.code"), with: code
      expect(page).to have_content(I18n.t("widget.manage.show.booked"))
      expect(page).to have_content(users(:rui).first_name)
    end

    booking = Client.find_by!(phone: "+351913000111").bookings.sole
    expect(booking).to have_attributes(status: "confirmed", user: users(:rui), starts_at: lisbon("2026-12-01 10:00"))
    expect(booking.client.name).to eq "Ana Silva"
  end
end
