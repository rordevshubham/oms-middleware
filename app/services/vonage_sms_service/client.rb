# frozen_string_literal: true

require 'vonage'

module VonageSmsService
  class Client
    def self.client
      Vonage::Client.new(api_key: ENV['VONAGE_API_KEY'], api_secret: ENV['VONAGE_API_SECRET'])
    end
  end
end
