class FetchExchangeRatesJob < ApplicationJob
  queue_as :default

  def perform
    Currency.pairs.each do |from, to|
      begin
        ExchangeRate.find_rate(from: from, to: to, date: Date.current, cache: true)
      rescue StandardError => e
        Rails.logger.error "[FetchExchangeRatesJob] Error fetching #{from}->#{to}: #{e.message}"
      end
    end
  end
end
