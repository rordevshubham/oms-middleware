# frozen_string_literal: true

module Orders
  class SendCollectionOtpService
    attr_accessor :order, :fulfilment

    def call(event)
      entities = event.data.fetch(:entities)
      @order = entities[:order]
      @fulfilment = entities[:fulfilment]

      CollectionOtpWorker.perform_async(
        'order_ref' => order[:ref],
        'order_number' => order_number,
        'fulfilment_status' => status,
        'phone_number' => phone_number,
        'valid_number' => phone_object.valid?,
        'otp' => otp,
        'country_code' => country_code
      )
    end

    private

    # Format phone number in E.164 format.
    def phone_number
      phone_object.e164_number
    end

    def otp
      fulfilment[:attributes][:collectionOTP]
    end

    def fulfilment_choice
      order[:fulfilmentChoice]
    end

    def phone_object
      @phone_object ||= TelephoneNumber.parse(delivery_contact, country_code)
    end

    def status
      fulfilment[:status]
    end

    def delivery_contact
      fulfilment_choice[:deliveryContact]
    end

    def country_code
      order[:countryCode].downcase
    end

    def order_number
      order[:attributes][:orderNumber]
    end
  end
end
