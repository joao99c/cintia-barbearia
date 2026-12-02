# Marca o envio do lembrete da véspera, para nunca ser enviado duas vezes
# (ex.: a tarefa corre de novo depois de um reinício).
class AddReminderSentAtToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :reminder_sent_at, :datetime
  end
end
