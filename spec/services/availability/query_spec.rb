require "rails_helper"

RSpec.describe Availability::Query do
  # Terça 1/12 é o "agora" (09:00). Quarta 2/12 tem a marcação confirmada da Cíntia
  # às 10:00 e a pendente do Rui às 11:00. Quinta 3/12 está livre.
  def times(date, service: services(:corte), user: nil)
    described_class.new(service: service, date: Date.parse(date), user: user).slots
                   .map { |slot| slot.starts_at.in_time_zone(TestClock::ZONE).strftime("%H:%M") }
  end

  it "oferece horas de 15 em 15 minutos até o serviço caber antes do fecho" do
    result = times("2026-12-03", user: users(:cintia))
    expect(result.first(3)).to eq %w[09:00 09:15 09:30]
    expect(result.last).to eq "20:30"
  end

  it "não oferece horas que se sobrepõem a uma marcação confirmada" do
    result = times("2026-12-02", user: users(:cintia))
    expect(result).not_to include("09:45", "10:00", "10:15")
    expect(result).to include("09:30", "10:30")
  end

  it "uma reserva pendente ocupa a hora enquanto está dentro do prazo" do
    expect(times("2026-12-02", user: users(:colaborador))).not_to include("11:00")
  end

  it "quando a reserva pendente expira, a hora volta a ficar livre" do
    travel_to lisbon("2026-12-01 09:06")
    expect(times("2026-12-02", user: users(:colaborador))).to include("11:00")
  end

  it "respeita a antecedência mínima (60 minutos) no próprio dia" do
    expect(times("2026-12-01", user: users(:cintia)).first).to eq "10:00"
  end

  it "não há horas em dias de folga (domingo e segunda)" do
    expect(times("2026-12-06")).to be_empty
    expect(times("2026-12-07")).to be_empty
  end

  it "não deixa marcar para além dos dias de antecedência máxima" do
    expect(times((TestClock::NOW.to_date + 61).iso8601)).to be_empty
  end

  it "férias de um colaborador tiram-lhe as horas, mas não às outras pessoas" do
    TimeOff.create!(user: users(:cintia), kind: "vacation", starts_at: lisbon("2026-12-03 00:00"), ends_at: lisbon("2026-12-04 00:00"))
    expect(times("2026-12-03", user: users(:cintia))).to be_empty
    expect(times("2026-12-03", user: users(:colaborador))).not_to be_empty
  end

  it "um encerramento da barbearia (sem colaborador) tira as horas a todos" do
    TimeOff.create!(user: nil, kind: "closure", starts_at: lisbon("2026-12-03 00:00"), ends_at: lisbon("2026-12-04 00:00"))
    expect(times("2026-12-03")).to be_empty
  end

  it "só oferece quem faz o serviço" do
    slots = described_class.new(service: services(:barba_premium), date: Date.parse("2026-12-03")).slots
    expect(slots.map(&:user).uniq).to eq [ users(:cintia) ]
  end

  it "com qualquer pessoa, atribui a hora a quem tem menos marcações nesse dia" do
    book(:corte, at: "2026-12-03 10:00")
    book(:corte, at: "2026-12-03 11:00")
    slot = described_class.new(service: services(:corte), date: Date.parse("2026-12-03")).slots
                          .find { |candidate| candidate.starts_at == lisbon("2026-12-03 15:00") }
    expect(slot.user).to eq users(:colaborador)
  end

  it "com qualquer pessoa, cada hora aparece uma só vez" do
    slots = described_class.new(service: services(:corte), date: Date.parse("2026-12-03")).slots
    expect(slots.map(&:starts_at)).to eq slots.map(&:starts_at).uniq
  end
end
