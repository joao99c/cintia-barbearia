class CreateSchedules < ActiveRecord::Migration[8.0]
  def change
    # Each member's weekly schedule. Several ranges per day allow breaks
    # (e.g. 09:00–13:00 and 14:00–21:00). Minutes since midnight, Lisbon time.
    create_table :working_hours do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :wday, null: false
      t.integer :starts_minute, null: false
      t.integer :ends_minute, null: false
      t.timestamps
    end
    add_index :working_hours, %i[user_id wday]
    add_check_constraint :working_hours, "wday BETWEEN 0 AND 6", name: "working_hours_wday"
    add_check_constraint :working_hours, "ends_minute > starts_minute", name: "working_hours_order"

    # Vacations, days off, sick leave and closures. Empty user_id = the whole shop.
    create_table :time_offs do |t|
      t.references :user, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :kind, null: false, default: "vacation"
      t.string :note
      t.timestamps
    end
    add_index :time_offs, %i[starts_at ends_at]
    add_check_constraint :time_offs, "ends_at > starts_at", name: "time_offs_order"
  end
end
