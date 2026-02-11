# frozen_string_literal: true

module Orders
  class WebhookHandler
    def initialize(args)
      @event_name = args[:event_name]
      @order_ref = args[:entity_ref]
      @status = args[:status]
      @retailer_id = args[:retailer_id].to_i
      @attributes = args[:attributes]
    end

    def execute
      return if order[:attributes][:orderChannel] == 'LAZADA'

      publish_events
    end

    def order
      @order ||= Oms.get_order(@order_ref, retailer_id: @retailer_id)
    end

    def entities
      @entities ||= Oms.get_entities(order:)
    end

    def publish_events
      event_klass = event_selector.call
      if event_klass
        event_store.publish(event_klass.new(data: { entities:, attributes: @attributes }))
      else
        Bugsnag.notify("Missing event for order webhook: #{@order_ref} #{@status}")
      end
    end

    def event_selector
      Orders::EventSelector.new(@event_name, payload_status: @status)
    end

    def event_store
      Rails.configuration.event_store
    end
  end
end
