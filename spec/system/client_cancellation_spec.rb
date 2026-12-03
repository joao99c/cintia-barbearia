require "rails_helper"

# E2E (phone): the client opens the link they got by SMS and cancels; the time becomes free again.
RSpec.describe "Client cancellation" do
  let(:at) { "2026-12-03 10:00" } # Thursday, well over 24 h after "now"
  let!(:booking) { book(:haircut, at: at, with: users(:rui)) }

  def free_at?(time)
    Availability::Query.new(service: services(:haircut), user: users(:rui), date: Date.new(2026, 12, 3))
                       .slots.map(&:starts_at).include?(lisbon(time))
  end

  it "cancels from the booking link and frees the time" do
    expect(free_at?(at)).to be false

    visit manage_booking_path(booking.token)
    expect(page).to have_content(I18n.t("widget.manage.show.title"))
    expect(page).to have_content(users(:rui).first_name)

    accept_confirm(I18n.t("widget.manage.show.cancel_confirm")) do
      click_on I18n.t("widget.manage.show.cancel")
    end

    expect(page).to have_content(I18n.t("widget.manage.destroy.cancelled"))
    expect(page).to have_link(I18n.t("widget.manage.show.new_booking"))
    expect(page).to have_no_button(I18n.t("widget.manage.show.cancel"))

    expect(booking.reload).to be_cancelled
    expect(free_at?(at)).to be true
  end

  it "no longer allows cancelling online with less than 24 hours to go" do
    soon = book(:haircut, at: "2026-12-01 15:00", with: users(:rui))

    visit manage_booking_path(soon.token)
    expect(page).to have_content(I18n.t("widget.manage.show.too_late_phone", count: 24, phone: Business.current.phone))
    expect(page).to have_no_link(I18n.t("widget.manage.show.cancel"))
    expect(page).to have_no_button(I18n.t("widget.manage.show.cancel"))
  end
end
