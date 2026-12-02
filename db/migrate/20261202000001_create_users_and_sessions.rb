class CreateUsersAndSessions < ActiveRecord::Migration[8.0]
  def change
    # Cada colaborador da barbearia é também um utilizador do backoffice.
    create_table :users do |t|
      t.string :name, null: false
      t.string :email_address, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "barber"
      t.string :phone
      t.text :bio
      t.string :photo_path # imagem em app/assets/images (protótipo; depois Active Storage)
      t.string :color, null: false, default: "#0a0a0a"
      t.boolean :bookable, null: false, default: true
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :users, :email_address, unique: true

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end
  end
end
