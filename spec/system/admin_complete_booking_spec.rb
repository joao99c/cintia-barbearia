require "rails_helper"

# E2E (desktop): a barber signs in, sees the booking in today's agenda and marks it as completed.
RSpec.describe "Admin: complete a booking", desktop: true do
  let(:client) { clients(:joana) }
  let!(:booking) { book(:haircut, at: "2026-12-01 10:00", with: users(:rui), client: client) }

  it "Rui sees the booking in the agenda and marks it as completed" do
    book(:haircut, at: "2026-12-01 11:00", with: users(:cintia), client: clients(:blocked)) # someone else's: Rui doesn't see it

    sign_in_as users(:rui)
    visit admin_agenda_path

    expect(page).to have_content(client.name, count: 1)
    expect(page).to have_no_content(clients(:blocked).name)

    click_on client.name
    expect(page).to have_content(I18n.t("enums.booking_status.confirmed"))

    click_on I18n.t("admin.bookings.show.transitions.completed")

    expect(page).to have_content(I18n.t("admin.bookings.transition.updated", status: I18n.t("enums.booking_status.completed")))
    expect(page).to have_content(I18n.t("admin.bookings.show.closed"))
    expect(booking.reload).to be_completed
  end
end
