# frozen_string_literal: true

module Orders
  class EventSelector
    ORDER_STATUS_CHANGE_WEBHOOK = 'OrderStatusChange'
    FRAUD_HOLD_APPROVE_WEBHOOK = 'FraudHoldApprove'

    def initialize(webhook_name, payload_status: nil)
      @webhook_name = webhook_name
      @payload_status = payload_status
    end

    def call
      case @webhook_name
      when ORDER_STATUS_CHANGE_WEBHOOK
        order_status_event
      when FRAUD_HOLD_APPROVE_WEBHOOK
        Events::FraudHoldApprove
      end
    end

    def order_status_event
      case @payload_status
      when 'RECEIVED'
        Events::Received
      when 'REMORSE_HOLD'
        Events::RemorseHold
      when 'BOOKED'
        Events::Processing
      when 'CANCELLED', 'ESCALATED', 'CANCELLED_BY_CS'
        Events::OrderCancelled
      when 'SHIPPED', 'PARTIALLY_SHIPPED'
        Events::OrderInTransit
      end
    end
  end
end
