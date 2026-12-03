require "rails_helper"

RSpec.describe Bookings::Transition do
  it "a gestão marca uma marcação confirmada como concluída" do
    result = described_class.call(booking: bookings(:confirmada), to: "completed")
    expect(result).to be_success
    expect(bookings(:confirmada).reload).to be_completed
  end

  it "recusa estados que não fazem sentido (cancelada → confirmada)" do
    result = described_class.call(booking: bookings(:cancelada), to: "confirmed")
    expect(result).to be_failure
  end

  it "cancelar avisa o cliente" do
    expect { described_class.call(booking: bookings(:confirmada), to: "cancelled") }
      .to have_enqueued_job(BookingMessageJob).with(bookings(:confirmada).id, "cancelled")
  end

  it "o cliente não cancela online com menos de 24 horas" do
    booking = book(:corte, at: "2026-12-02 08:00", with: users(:colaborador))
    result = described_class.call(booking: booking, to: "cancelled", by: :client)
    expect(result.error).to eq I18n.t("commands.bookings.transition.too_late")
  end

  it "a gestão pode cancelar mesmo em cima da hora" do
    booking = book(:corte, at: "2026-12-02 08:00", with: users(:colaborador))
    expect(described_class.call(booking: booking, to: "cancelled", by: :staff)).to be_success
  end
end
