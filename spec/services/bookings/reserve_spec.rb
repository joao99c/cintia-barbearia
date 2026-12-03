require "rails_helper"

RSpec.describe Bookings::Reserve do
  let(:client_attributes) { { name: "Ana Silva", phone: "913 000 111" } }

  def reserve(at: "2026-12-03 10:00", user: users(:cintia), service: services(:corte), **options)
    described_class.call(service: service, user: user, starts_at: lisbon(at), client_attributes: client_attributes, **options)
  end

  context "online, com confirmação por código (as definições da barbearia)" do
    it "guarda a hora como pendente durante 10 minutos" do
      booking = reserve.value
      expect(booking).to be_pending
      expect(booking.hold_expires_at).to eq 10.minutes.from_now
      expect(booking.price_cents).to eq 1400
    end

    it "envia um código de 6 dígitos por SMS para o número normalizado" do
      reserve
      expect(sent_sms.size).to eq 1
      expect(sent_sms.last[:to]).to eq "+351913000111"
      expect(last_sms_code).to match(/\A\d{6}\z/)
    end

    it "guarda só o HMAC do código, nunca o código" do
      booking = reserve.value
      code = booking.verification_codes.sole
      expect(code.code_digest).not_to include(last_sms_code)
      expect(code).to be_matches(last_sms_code)
    end

    it "cria o cliente pelo telemóvel" do
      expect { reserve }.to change(Client, :count).by(1)
      expect(Client.find_by(phone: "+351913000111").name).to eq "Ana Silva"
    end

    it "reaproveita o cliente que já existe com o mesmo telemóvel" do
      client_attributes[:phone] = "912 000 001"
      expect { reserve }.not_to change(Client, :count)
    end
  end

  it "sem confirmação por código nas definições, fica logo confirmada e não envia código" do
    Business.current.update!(require_verification: false)
    expect(reserve.value).to be_confirmed
    expect(sent_sms).to be_empty
  end

  it "ao balcão (gestão) fica logo confirmada" do
    expect(reserve(source: "staff").value).to be_confirmed
  end

  it "recusa números bloqueados" do
    client_attributes[:phone] = "912 000 002"
    result = reserve
    expect(result).to be_failure
    expect(result.error).to eq I18n.t("commands.bookings.reserve.blocked")
  end

  it "recusa uma hora já ocupada" do
    result = reserve(at: "2026-12-02 10:00")
    expect(result.error).to eq I18n.t("commands.bookings.reserve.unavailable")
  end

  it "recusa horas fora do horário" do
    expect(reserve(at: "2026-12-03 08:00")).to be_failure
  end

  it "se outro pedido ocupar a hora no mesmo instante, a base de dados recusa e o cliente é avisado" do
    taken = bookings(:confirmada).starts_at
    allow_any_instance_of(Availability::Query).to receive(:slots).and_return([ Availability::Query::Slot.new(taken, users(:cintia)) ])
    result = reserve(at: "2026-12-02 10:00")
    expect(result.error).to eq I18n.t("commands.bookings.reserve.just_taken")
  end

  it "se o SMS falhar, cancela a reserva para libertar a hora" do
    allow_any_instance_of(Messaging::SmsProviders::Test).to receive(:transmit).and_raise(Messaging::SmsProviders::DeliveryError, "rede")
    result = reserve
    expect(result.error).to eq I18n.t("commands.verification.issue.delivery_failed")
    expect(Client.find_by!(phone: "+351913000111").bookings.sole).to be_cancelled
  end
end
