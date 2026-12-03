class CreateCalendarConnections < ActiveRecord::Migration[8.0]
  def change
    # Each member's connection to their Google Calendar (encrypted tokens).
    create_table :calendar_connections do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :provider, null: false, default: "google"
      t.string :account_email
      t.string :calendar_id, null: false, default: "primary"
      t.text :access_token
      t.text :refresh_token
      t.datetime :expires_at
      t.timestamps
    end
  end
end
