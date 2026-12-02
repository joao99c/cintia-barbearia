class CreateSchedules < ActiveRecord::Migration[8.0]
  def change
    # Horário semanal de cada colaborador. Vários intervalos por dia permitem pausas
    # (ex.: 09:00–13:00 e 14:00–21:00). Minutos desde a meia-noite, na hora de Lisboa.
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

    # Férias, folgas, doença e encerramentos. user_id vazio = toda a barbearia.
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
