# frozen_string_literal: true

require 'vonage'

module VonageSmsService
  class OtpService
    attr_accessor :phone_number, :otp, :order_number, :country_code

    def initialize(phone_number, otp, order_number, country_code)
      @phone_number = phone_number
      @otp = otp
      @order_number = order_number
      @country_code = country_code
    end

    def call
      client.sms.send(
        from: sender,
        to: phone_number,
        text:
      )
    end

    private

    def client
      @client ||= VonageSmsService::Client.client
    end

    def text
      "This One-Time Password (OTP) is to authorise collection of your Click & Collect order number #{order_number}\nYour OTP is: #{otp}"
    end

    def sender
      country_code == 'my' ? 123456 : 'Test'
    end
  end
end
