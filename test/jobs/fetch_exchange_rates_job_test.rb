require "test_helper"

require "test_helper"

class FetchExchangeRatesJobTest < ActiveJob::TestCase
  test "performs exchange rate fetching for all currency pairs" do
    # Mock de Currency.pairs para devolver pares de prueba
    currency_pairs = [ [ "USD", "EUR" ], [ "EUR", "JPY" ] ]
    Currency.expects(:pairs).returns(currency_pairs)

    # Expectativas para ExchangeRate.find_rate
    currency_pairs.each do |from, to|
      ExchangeRate.expects(:find_rate).with(
        from: from,
        to: to,
        date: Date.current,
        cache: true
      ).once
    end

    # Ejecutar el job
    FetchExchangeRatesJob.perform_now
  end

  test "logs errors but continues processing when a rate fetch fails" do
    # Mock de Currency.pairs
    currency_pairs = [ [ "USD", "EUR" ], [ "EUR", "JPY" ] ]
    Currency.expects(:pairs).returns(currency_pairs)

    # Primera llamada exitosa
    ExchangeRate.expects(:find_rate).with(
      from: "USD",
      to: "EUR",
      date: Date.current,
      cache: true
    ).once

    # Segunda llamada lanza error
    error_message = "API rate limit exceeded"
    ExchangeRate.expects(:find_rate).with(
      from: "EUR",
      to: "JPY",
      date: Date.current,
      cache: true
    ).raises(StandardError.new(error_message))

    # Expectativa para el log de error
    Rails.logger.expects(:error).with(
      "[FetchExchangeRatesJob] Error fetching EUR->JPY: #{error_message}"
    ).once

    # Ejecutar el job - no debería lanzar excepción
    assert_nothing_raised do
      FetchExchangeRatesJob.perform_now
    end
  end
end
