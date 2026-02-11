# frozen_string_literal: true

module Fulfilments
  class EventSelector
    SEND_FULFILMENT_STATUS_WEBHOOK = 'FulfilmentStatusChanged'
    SEND_FULFILMENT_EXPIRY_WEBHOOK = 'SendFulfilmentExpiryDate'
    SEND_COLLECTION_OTP_WEBHOOK    = 'CollectionOTP'
    SEND_COLLECTION_REMINDER_WEBHOOK = 'SendCollectionReminder'

    def initialize(webhook_name, payload_status: nil, order: nil)
      @webhook_name = webhook_name
      @payload_status = payload_status
      @order = order
    end

    def call
      case @webhook_name
      when SEND_FULFILMENT_STATUS_WEBHOOK
        fulfilment_status_event
      when SEND_FULFILMENT_EXPIRY_WEBHOOK
        Events::FulfilmentEta

      when SEND_COLLECTION_OTP_WEBHOOK
        Events::CollectionOtp

      when SEND_COLLECTION_REMINDER_WEBHOOK
        Events::CollectionReminder
      end
    end

    def fulfilment_status_event
      case @payload_status
      when 'ESCALATED'
        Events::OrderCancelled if cancelled_or_escalated_fulfilments
      when 'EXPIRED'
        Events::FulfilmentExpired

      when 'AWAITING_COLLECTION'
        Events::AwaitingCollection

      when 'PROCESSING'
        Events::Processing

      when 'COLLECTED'
        Events::OrderCollectedByCustomer

      when 'LOST_IN_TRANSIT'
        Events::OrderLostInTransit

      when 'DAMAGED'
        Events::OrderDamaged

      when 'COMPLETED'
        Events::OrderCompleted

      when 'RETURNED_TO_SENDER'
        Events::ReturnedToSender
      end
    end

    def cancelled_or_escalated_fulfilments
      return true if @order[:status].in?(Oms::CANCELLED_STATES)
      return false unless @order[:fulfilments].present?

      fulfilments = @order[:fulfilments][:edges]
      fulfilments.all? { |fulfilment| fulfilment[:node][:status].in?(Oms::CANCELLED_STATES) }
    end
  end
end
