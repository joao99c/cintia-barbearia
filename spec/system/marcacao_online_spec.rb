require "rails_helper"

# E2E num Chrome real, com ecrã de telemóvel (390×844).
RSpec.describe "Marcação online" do
  it "o cliente marca pelo site e confirma com o código; um código errado mostra o aviso" do
    visit root_path
    within("main") { first(:link, "Marcar o meu corte").click }

    within "dialog" do
      click_on "Corte"
      click_on "Rui"
      click_on "10:00" # hoje (terça 1/12), a primeira hora depois da antecedência mínima

      fill_in "Nome", with: "Ana Silva"
      fill_in "Telemóvel", with: "913 000 111"
      check "consent"
      click_on "Continuar"

      expect(page).to have_content("Confirma a marcação")
      code = last_sms_code
      wrong = format("%06d", (code.to_i + 1) % 1_000_000)

      fill_in "Código", with: wrong # envia sozinho aos 6 dígitos (como o preenchimento automático do SMS)
      expect(page).to have_content(I18n.t("commands.verification.check.wrong_code"))

      fill_in "Código", with: code
      expect(page).to have_content("Está marcado!")
      expect(page).to have_content("Rui")
    end

    booking = Client.find_by!(phone: "+351913000111").bookings.sole
    expect(booking).to have_attributes(status: "confirmed", user: users(:colaborador), starts_at: lisbon("2026-12-01 10:00"))
    expect(booking.client.name).to eq "Ana Silva"
  end
end
