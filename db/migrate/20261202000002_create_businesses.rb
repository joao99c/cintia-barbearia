class CreateBusinesses < ActiveRecord::Migration[8.0]
  def change
    # Single-business app: this table always has exactly one record
    # (see Business.current). If there are ever several businesses, this is where the tenant begins.
    create_table :businesses do |t|
      t.string :name, null: false
      t.string :tagline
      t.string :phone
      t.string :email
      t.string :address
      t.string :instagram
      t.string :time_zone, null: false, default: "Lisbon"

      # Booking rules
      t.integer :slot_interval_minutes, null: false, default: 15
      t.integer :min_notice_minutes, null: false, default: 60
      t.integer :max_days_ahead, null: false, default: 60
      t.integer :cancellation_notice_hours, null: false, default: 24
      t.integer :hold_minutes, null: false, default: 10
      t.integer :buffer_minutes, null: false, default: 0
      t.boolean :require_verification, null: false, default: true
      t.string :verification_channel, null: false, default: "sms"

      t.timestamps
    end
  end
end
