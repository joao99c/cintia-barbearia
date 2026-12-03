require "rails_helper"

# E2E (desktop): o barbeiro entra na gestão, vê a marcação na agenda de hoje e marca-a como concluída.
RSpec.describe "Gestão: concluir uma marcação", desktop: true do
  let!(:booking) { book(:corte, at: "2026-12-01 10:00", with: users(:colaborador), client: clients(:joana)) }

  it "o Rui vê a marcação na agenda e marca-a como concluída" do
    book(:corte, at: "2026-12-01 11:00", with: users(:cintia)) # de outra pessoa: o Rui não a vê

    sign_in_as users(:colaborador)
    visit admin_agenda_path

    expect(page).to have_content("Joana Costa", count: 1)
    expect(page).to have_no_content("Cíntia Silva")

    click_on "Joana Costa"
    expect(page).to have_content(I18n.t("enums.booking_status.confirmed"))

    click_on I18n.t("admin.bookings.show.transitions.completed")

    expect(page).to have_content(I18n.t("admin.bookings.transition.updated", status: I18n.t("enums.booking_status.completed")))
    expect(page).to have_content(I18n.t("admin.bookings.show.closed"))
    expect(booking.reload).to be_completed
  end
end
