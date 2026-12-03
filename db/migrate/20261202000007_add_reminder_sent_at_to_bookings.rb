# Records that the day-before reminder was sent, so it is never sent twice
# (e.g. the job runs again after a restart).
class AddReminderSentAtToBookings < ActiveRecord::Migration[8.0]
  def change
    add_column :bookings, :reminder_sent_at, :datetime
  end
end
