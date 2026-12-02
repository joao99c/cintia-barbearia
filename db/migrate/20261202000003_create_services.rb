class CreateServices < ActiveRecord::Migration[8.0]
  def change
    create_table :service_categories do |t|
      t.string :name, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    create_table :services do |t|
      t.references :service_category, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :duration_minutes, null: false
      t.integer :price_cents, null: false, default: 0
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end

    # Que colaboradores fazem cada serviço.
    create_table :service_assignments do |t|
      t.references :service, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :service_assignments, %i[service_id user_id], unique: true
  end
end
