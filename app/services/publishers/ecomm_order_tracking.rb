# frozen_string_literal: true

module Publishers
  class EcommOrderTracking < NonTenanted
    ROUTING_KEY = 'ec.orders.tracking_states.update'
    PAYLOAD_FIELDS = %i[
      id
      country
      state
      trackingNumber
      url
      shippitTrackingNumber
      timestamp
    ].freeze

    alias tms_data model

    def request
      tms_data.slice(*PAYLOAD_FIELDS)
    end
  end
end
