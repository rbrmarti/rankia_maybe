class CreateExchangeRateHistories < ActiveRecord::Migration[7.2]
  def change
    create_table :exchange_rate_histories, id: :uuid do |t|
      t.string :base_currency, null: false
      t.string :target_currency, null: false
      t.decimal :rate, null: false, precision: 15, scale: 6
      t.date :date, null: false

      t.timestamps
    end

    add_index :exchange_rate_histories,
              [ :base_currency, :target_currency, :date ],
              unique: true,
              name: "index_exchange_rates"
  end
end
