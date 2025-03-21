require "test_helper"

class ExchangeRateHistoryTest < ActiveSupport::TestCase
  setup do
    @valid_attributes = {
      base_currency: "USD",
      target_currency: "EUR",
      rate: 0.85,
      date: Date.today
    }
  end

  test "should be valid with valid attributes" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes)
    assert exchange_rate.valid?
  end

  test "should require base_currency" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes.merge(base_currency: nil))
    assert_not exchange_rate.valid?
    assert_not_empty exchange_rate.errors[:base_currency]
  end

  test "should require target_currency" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes.merge(target_currency: nil))
    assert_not exchange_rate.valid?
    assert_not_empty exchange_rate.errors[:target_currency]
  end

  test "should require rate" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes.merge(rate: nil))
    assert_not exchange_rate.valid?
    assert_not_empty exchange_rate.errors[:rate]
  end

  test "should require date" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes.merge(date: nil))
    assert_not exchange_rate.valid?
    assert_not_empty exchange_rate.errors[:date]
  end

  test "rate should be greater than 0" do
    exchange_rate = ExchangeRateHistory.new(@valid_attributes.merge(rate: 0))
    assert_not exchange_rate.valid?
    assert_not_empty exchange_rate.errors[:rate]
  end

  test "should enforce uniqueness of date scoped to currencies" do
    # Crear un registro primero
    ExchangeRateHistory.create!(@valid_attributes)

    # Intentar crear otro con los mismos valores
    duplicate = ExchangeRateHistory.new(@valid_attributes)
    assert_not duplicate.valid?
    assert_not_empty duplicate.errors[:date]

    # Debería permitir el mismo día con diferentes monedas
    different_currencies = ExchangeRateHistory.new(
      @valid_attributes.merge(target_currency: "GBP")
    )
    assert different_currencies.valid?
  end
end
