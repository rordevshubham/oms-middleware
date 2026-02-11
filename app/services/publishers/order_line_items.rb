# frozen_string_literal: true

module Publishers
  class OrderLineItems < Tenanted
    ROUTING_KEY = 'line_item.ec.update'

    # 'fulfilments' is fetched via Oms.get_order and formatted using SDK's standardize method
    alias fulfilments model

    def request
      fulfilments
        .flat_map { |f| f[:items] }
        .each_with_object({}) do |fulfilment_item, hash|
          next if fulfilment_item[:orderItem][:ref].include?('_')

          hash[fulfilment_item[:orderItem][:ref]] = {
            ec_order_id: options[:order_id],
            ec_line_item_id: fulfilment_item[:orderItem][:ref],
            fulfilled_quantity: fulfilment_item[:filledQuantity],
            country_code: options[:routing_country_code]
          }
        end.values
    end
  end
end
