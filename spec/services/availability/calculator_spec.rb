require "rails_helper"

# Núcleo do cálculo de horas livres (Ruby puro: horários e ocupações em Time).
RSpec.describe Availability::Calculator do
  min = 60
  day = Time.utc(2026, 12, 8) # terça-feira

  def at(hour, minute = 0) = Time.utc(2026, 12, 8, hour, minute)

  def interval(from, to) = Availability::Interval.new(from, to)

  def slots(opening: [ interval(at(9), at(12)) ], busy: [], duration: 30 * 60, step: 15 * 60, not_before: Time.utc(2026, 12, 8), buffer: 0)
    described_class.new(opening:, busy:, duration:, step:, not_before:, buffer:).slots.map { |time| time.strftime("%H:%M") }
  end

  it "num dia livre oferece todas as horas de 15 em 15 minutos que cabem" do
    expect(slots(opening: [ interval(at(9), at(10)) ])).to eq %w[09:00 09:15 09:30]
  end

  it "o serviço tem de acabar antes do fecho" do
    expect(slots(opening: [ interval(at(9), at(10)) ], duration: 45 * min)).to eq %w[09:00 09:15]
  end

  it "uma marcação bloqueia as horas que se sobrepõem, mas não as que encostam" do
    result = slots(busy: [ interval(at(10), at(10, 30)) ])
    expect(result).not_to include("09:45", "10:00", "10:15")
    expect(result).to include("09:30", "10:30")
  end

  it "a pausa entre clientes afasta as horas vizinhas" do
    result = slots(busy: [ interval(at(10), at(10, 30)) ], buffer: 15 * min)
    expect(result).not_to include("09:30", "10:30")
    expect(result).to include("09:15", "10:45")
  end

  it "a antecedência mínima esconde as horas cedo demais" do
    expect(slots(not_before: at(10, 5)).first).to eq "10:15"
  end

  it "respeita a pausa de almoço" do
    expect(slots(opening: [ interval(at(9), at(10)), interval(at(14), at(15)) ], duration: 60 * min)).to eq %w[09:00 14:00]
  end

  it "uma ausência de dia inteiro não deixa horas" do
    expect(slots(busy: [ interval(day, day + 1.day) ])).to be_empty
  end

  it "recusa durações inválidas" do
    expect { slots(duration: 0) }.to raise_error(ArgumentError)
  end
end
