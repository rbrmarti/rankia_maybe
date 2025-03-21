class ExchangeRateHistory < ApplicationRecord
  validates :base_currency, :target_currency, :rate, :date, presence: true
  validates :rate, numericality: { greater_than: 0 }
  validates :date, uniqueness: { scope: [ :base_currency, :target_currency ] }
end
