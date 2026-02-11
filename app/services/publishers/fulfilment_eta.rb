# frozen_string_literal: true

module Publishers
  class FulfilmentEta < NonTenanted
    ROUTING_KEY = 'fulfilment_eta.ec.update'
    include RoundUpTime
    alias entities model

    def oms_expiry_time
      DateTime.strptime(entities[:fulfilment][:expiryTime], '%FT%H:%M:%S.%LZ')
    end

    def formatted_expiry_time
      datetime = DateTime.strptime(round_up_to_nearest_quarter(oms_expiry_time).to_s, '%s')
      datetime.strftime('%FT%H:%M:%S.%LZ')
    end

    def request
      {
        fulfilment_eta: formatted_expiry_time,
        ec_order_id: entities[:order][:ref],
        country: entities[:order][:countryCode].upcase,
        tenant: request_tenant(entities[:order][:countryCode])
      }
    end
  end
end
