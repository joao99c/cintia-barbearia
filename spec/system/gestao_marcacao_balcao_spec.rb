require "rails_helper"

# E2E (desktop): a Cíntia marca ao balcão um cliente novo para o Rui. Fica logo confirmada, sem código.
RSpec.describe "Gestão: marcação ao balcão", desktop: true do
  it "a Cíntia cria uma marcação para outro colaborador" do
    sign_in_as users(:cintia)
    visit admin_agenda_path
    click_on I18n.t("admin.agenda.show.new_booking")

    # Cada alteração submete o filtro sozinha (auto-submit) e recarrega as horas.
    find("#service_id").find("option", text: /\ABarba ·/).select_option
    expect(page).to have_current_path(/service_id=#{services(:barba).id}/)
    select "Rui Barbeiro", from: "user_id"
    expect(page).to have_current_path(/user_id=#{users(:colaborador).id}/)
    fill_in "date", with: Date.new(2026, 12, 3)
    expect(page).to have_current_path(/date=2026-12-03/)

    find("label", text: "15:00").click
    fill_in I18n.t("admin.bookings.new.client_fields.name"), with: "Pedro Balcão"
    fill_in I18n.t("admin.bookings.new.client_fields.phone"), with: "914 555 222"
    click_on I18n.t("admin.bookings.new.submit")

    expect(page).to have_content(I18n.t("admin.bookings.create.created"))
    expect(page).to have_content("Pedro Balcão")
    expect(page).to have_content("Rui Barbeiro")

    booking = Client.find_by!(phone: "+351914555222").bookings.sole
    expect(booking).to have_attributes(
      status: "confirmed", source: "staff", user: users(:colaborador), service: services(:barba),
      starts_at: lisbon("2026-12-03 15:00")
    )
    expect(sent_sms.map { |sms| sms[:body] }.grep(/\b\d{6}\b/)).to be_empty # sem código de confirmação
  end
end
