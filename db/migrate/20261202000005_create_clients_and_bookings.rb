class CreateClientsAndBookings < ActiveRecord::Migration[8.0]
  def change
    enable_extension "btree_gist"

    create_table :clients do |t|
      t.string :name, null: false
      t.string :phone, null: false
      t.string :email
      t.datetime :phone_verified_at
      t.datetime :blocked_at
      t.text :notes
      t.timestamps
    end
    add_index :clients, :phone, unique: true

    create_table :bookings do |t|
      t.references :client, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :service, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :status, null: false, default: "pending"
      t.string :source, null: false, default: "online"
      t.integer :price_cents, null: false, default: 0
      t.string :token, null: false
      t.datetime :hold_expires_at
      t.datetime :confirmed_at
      t.datetime :cancelled_at
      t.text :notes
      t.string :calendar_event_id
      t.timestamps
    end
    add_index :bookings, :token, unique: true
    add_index :bookings, %i[user_id starts_at]
    add_index :bookings, %i[status starts_at]

    # Garantia na própria base de dados: o mesmo colaborador nunca tem duas
    # marcações ativas sobrepostas, mesmo com pedidos simultâneos.
    add_exclusion_constraint :bookings,
      "user_id WITH =, tsrange(starts_at, ends_at) WITH &&",
      using: :gist,
      where: "status IN ('pending', 'confirmed')",
      name: "bookings_no_overlap"

    create_table :verification_codes do |t|
      t.references :booking, null: false, foreign_key: true
      t.string :channel, null: false
      t.string :destination, null: false
      t.string :code_digest, null: false
      t.integer :attempts, null: false, default: 0
      t.datetime :expires_at, null: false
      t.datetime :consumed_at
      t.timestamps
    end
    add_index :verification_codes, %i[destination created_at]
  end
end
