# frozen_string_literal: true

module Orders
  class LineItemsUpdateService
    # event.data is a hash with the following keys:
    #   :entities
    def call(event)
      fulfilments = event.data.dig(:entities, :fulfilments)
      order = event.data.dig(:entities, :order)
      order_id = order[:ref]
      routing_country_code = order[:countryCode]
      Publishers::OrderLineItems.new(fulfilments, order_id:, routing_country_code:).publish if fulfilments
    end
  end
end
