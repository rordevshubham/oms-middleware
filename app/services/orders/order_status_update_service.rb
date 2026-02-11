# frozen_string_literal: true

module Orders
  class OrderStatusUpdateService
    STATE_MAPPING = {
      Events::FraudHoldApprove => 'fraud_hold_approve',
      Events::Processing => 'process',
      Events::FulfilmentExpired => 'cancel',
      Events::OrderCancelled => 'cancel',
      Events::OrderInTransit => 'ship',
      Events::AwaitingCollection => 'pack',
      Events::OrderCollectedByCustomer => 'deliver',
      Events::OrderLostInTransit => 'lost',
      Events::OrderDamaged => 'damage',
      Events::OrderCompleted => 'deliver',
      Events::ReturnedToSender => 'return',
      Events::Received => 'receive',
      Events::RemorseHold => 'remorse_hold'
    }.freeze

    AUDITABLE_EVENTS = [
      Events::OrderInTransit,
      Events::OrderCollectedByCustomer,
      Events::OrderCompleted
    ].freeze

    def call(event)
      @order = event.data.dig(:entities, :order)
      @fulfilment = event.data.dig(:entities, :fulfilment)
      @event_klass = event.class
      @transition_event = STATE_MAPPING[@event_klass]
      @attributes = event.data.fetch(:attributes, {})

      update_ecomm_order_state
    end

    private

    def update_ecomm_order_state
      Publishers::StateTransitions.new(@order, options).publish
    end

    def options
      {
        event: @transition_event,
        timestamp: status_updated_on(@event_klass),
        **@attributes
      }
    end

    def status_updated_on(event_klass)
      return unless AUDITABLE_EVENTS.include?(event_klass)

      timestamp = timestamp_service.call(event_klass)

      Bugsnag.notify("Order #{@order[:ref]} does not have status audit for #{event_klass} state") if timestamp.blank?

      timestamp
    end

    def timestamp_service
      @timestamp_service ||= Fulfilments::TimestampService.new(@fulfilment)
    end
  end
end
