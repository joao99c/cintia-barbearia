require "rails_helper"

RSpec.describe Verification::Check do
  let(:reservation) { reserve_online }
  let(:booking) { reservation.first }
  let(:code) { reservation.last }

  def check(value) = described_class.call(booking: booking, code: value)

  def wrong_code = format("%06d", (code.to_i + 1) % 1_000_000)

  it "o código certo confirma a marcação" do
    expect(check(code)).to be_success
    expect(booking.reload).to be_confirmed
  end

  it "confirmar marca o telemóvel do cliente como verificado" do
    check(code)
    expect(booking.client.reload.phone_verified_at).to eq Time.current
  end

  it "aceita o código com espaços (colado do SMS)" do
    expect(check(code.chars.each_slice(3).map(&:join).join(" "))).to be_success
  end

  it "o código errado não confirma e conta a tentativa" do
    result = check(wrong_code)
    expect(result.error).to eq I18n.t("commands.verification.check.wrong_code")
    expect(booking.reload).to be_pending
    expect(booking.verification_codes.sole.attempts).to eq 1
  end

  it "depois de 5 tentativas erradas, nem o código certo serve" do
    5.times { check(wrong_code) }
    expect(check(code).error).to eq I18n.t("commands.verification.check.no_codes")
  end

  it "o código deixa de servir ao fim de 10 minutos" do
    Business.current.update!(hold_minutes: 15)
    booking
    travel 11.minutes
    expect(check(code).error).to eq I18n.t("commands.verification.check.no_codes")
  end

  it "se a reserva temporária expirou, pede para escolher a hora de novo" do
    booking
    travel 11.minutes
    expect(check(code).error).to eq I18n.t("commands.verification.check.expired_hold")
  end

  it "o mesmo código não confirma duas vezes outra marcação (fica gasto)" do
    check(code)
    expect(booking.verification_codes.sole.consumed_at).to be_present
  end
end
