require "rails_helper"

RSpec.describe Booking do
  describe "restrição na base de dados (bookings_no_overlap)" do
    def create_in_savepoint(&) = Booking.transaction(requires_new: true, &)

    it "impede duas marcações ativas sobrepostas do mesmo colaborador" do
      expect { create_in_savepoint { book(:corte, at: "2026-12-02 10:15") } }.to raise_error(ActiveRecord::ExclusionViolation)
    end

    it "também conta as pendentes" do
      expect { create_in_savepoint { book(:corte, at: "2026-12-02 11:00", with: users(:colaborador)) } }
        .to raise_error(ActiveRecord::ExclusionViolation)
    end

    it "deixa outro colaborador à mesma hora" do
      expect(book(:corte, at: "2026-12-02 10:00", with: users(:colaborador), client: clients(:bloqueado))).to be_persisted
    end

    it "ignora canceladas (a fixture cancelada está à mesma hora da confirmada)" do
      expect(bookings(:cancelada).starts_at).to eq bookings(:confirmada).starts_at
    end

    it "deixa marcar logo a seguir a outra marcação" do
      expect(book(:corte, at: "2026-12-02 10:30")).to be_persisted
    end
  end

  describe "máquina de estados" do
    it "pendente pode ser confirmada, cancelada ou expirar" do
      expect(bookings(:pendente).allowed_transitions).to eq %w[confirmed cancelled expired]
    end

    it "confirmar regista a hora" do
      booking = bookings(:pendente)
      booking.transition_to!("confirmed")
      expect(booking.reload).to have_attributes(status: "confirmed", confirmed_at: Time.current)
    end

    it "recusa transições inválidas" do
      expect { bookings(:cancelada).transition_to!("confirmed") }.to raise_error(Booking::InvalidTransition)
    end
  end

  describe ".expire_stale_holds!" do
    it "expira as reservas pendentes cujo prazo passou" do
      travel_to lisbon("2026-12-01 09:06")
      Booking.expire_stale_holds!
      expect(bookings(:pendente).reload).to be_expired
    end

    it "não mexe nas que ainda estão dentro do prazo" do
      Booking.expire_stale_holds!
      expect(bookings(:pendente).reload).to be_pending
    end
  end

  describe ".occupying" do
    it "inclui confirmadas e pendentes dentro do prazo" do
      expect(Booking.occupying).to contain_exactly(bookings(:confirmada), bookings(:pendente))
    end

    it "deixa de incluir a pendente quando o prazo passa" do
      travel_to lisbon("2026-12-01 09:06")
      expect(Booking.occupying).to contain_exactly(bookings(:confirmada))
    end
  end

  describe "#cancellable_by_client?" do
    it "pode cancelar com mais de 24 horas de antecedência (amanhã às 10:00 = 25 h)" do
      expect(bookings(:confirmada)).to be_cancellable_by_client
    end

    it "não pode com menos de 24 horas (amanhã às 08:00 = 23 h)" do
      expect(book(:corte, at: "2026-12-02 08:00", with: users(:colaborador))).not_to be_cancellable_by_client
    end

    it "não pode depois de cancelada" do
      expect(bookings(:cancelada)).not_to be_cancellable_by_client
    end
  end
end
