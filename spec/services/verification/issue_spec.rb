require "rails_helper"

RSpec.describe Verification::Issue do
  let(:booking) { reserve_online.first }

  it "limita a 5 códigos por hora para o mesmo número" do
    results = Array.new(5) { described_class.call(booking: booking) } # o 1.º foi enviado na reserva
    expect(results.first(4)).to all(be_success)
    expect(results.last.error).to eq I18n.t("commands.verification.issue.too_many")
  end

  it "com verificação por email, envia o código por email e não por SMS" do
    Business.current.update!(verification_channel: "email")
    booking.client.update!(email: "ana@example.com")
    sent_sms.clear
    expect { described_class.call(booking: booking) }.to have_enqueued_mail(BookingMailer, :verification_code)
    expect(sent_sms).to be_empty
  end

  it "com verificação por email mas sem email do cliente, usa o SMS" do
    booking # cria a marcação (e o 1.º SMS) antes de limpar
    Business.current.update!(verification_channel: "email")
    sent_sms.clear
    described_class.call(booking: booking)
    expect(sent_sms.size).to eq 1
  end
end
