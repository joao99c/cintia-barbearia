require "rails_helper"

# E2E (telemóvel): o cliente abre o link que recebeu por SMS e cancela; a hora volta a ficar livre.
RSpec.describe "Cancelamento pelo cliente" do
  let(:at) { "2026-12-03 10:00" } # quinta, bem mais de 24 h depois do "agora"
  let!(:booking) { book(:corte, at: at, with: users(:colaborador)) }

  def free_at?(time)
    Availability::Query.new(service: services(:corte), user: users(:colaborador), date: Date.new(2026, 12, 3))
                       .slots.map(&:starts_at).include?(lisbon(time))
  end

  it "cancela pelo link da marcação e liberta a hora" do
    expect(free_at?(at)).to be false

    visit manage_booking_path(booking.token)
    expect(page).to have_content(I18n.t("widget.manage.show.title"))
    expect(page).to have_content("Rui")

    accept_confirm(I18n.t("widget.manage.show.cancel_confirm")) do
      click_on I18n.t("widget.manage.show.cancel")
    end

    expect(page).to have_content(I18n.t("widget.manage.destroy.cancelled"))
    expect(page).to have_link(I18n.t("widget.manage.show.new_booking"))
    expect(page).to have_no_button(I18n.t("widget.manage.show.cancel"))

    expect(booking.reload).to be_cancelled
    expect(free_at?(at)).to be true
  end

  it "a menos de 24 horas já não deixa cancelar online" do
    soon = book(:corte, at: "2026-12-01 15:00", with: users(:colaborador))

    visit manage_booking_path(soon.token)
    expect(page).to have_content(I18n.t("widget.manage.show.too_late_phone", count: 24, phone: Business.current.phone))
    expect(page).to have_no_link(I18n.t("widget.manage.show.cancel"))
    expect(page).to have_no_button(I18n.t("widget.manage.show.cancel"))
  end
end
