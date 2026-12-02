class CreateBusinesses < ActiveRecord::Migration[8.0]
  def change
    # Aplicação de uma só empresa: esta tabela tem sempre um único registo
    # (ver Business.current). Se um dia houver várias empresas, é aqui que nasce o tenant.
    create_table :businesses do |t|
      t.string :name, null: false
      t.string :tagline
      t.string :phone
      t.string :email
      t.string :address
      t.string :instagram
      t.string :time_zone, null: false, default: "Lisbon"

      # Regras de marcação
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
