class CreateRaces < ActiveRecord::Migration[7.1]
  def change
    create_table :races do |t|
      t.string :name, null: false
      t.datetime :race_date
      t.string :status, default: "pending", null: false

      t.timestamps
    end

    add_index :races, :status
  end
end
