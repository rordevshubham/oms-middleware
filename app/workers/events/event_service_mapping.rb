# frozen_string_literal: true

module Events
  module EventServiceMapping
    extend ActiveSupport::Concern

    included do
      const_set(:EVENT_TO_SERVICES_MAPPING, {
                  Events::FraudHoldApprove => [Orders::OrderStatusUpdateService],
                  Events::CollectionOtp => [Orders::SendCollectionOtpService, Tms::LastMileNotification::SendCollectionOtp],
                  Events::CollectionReminder => [Tms::LastMileNotification::CollectionReminder],
                  Events::FulfilmentEta => [Orders::FulfilmentEtaUpdateService, Tms::LastMileNotification::FulfilmentEta],
                  Events::FulfilmentExpired => [Tms::LastMileNotification::Cancelled, Orders::OrderStatusUpdateService],
                  Events::OrderCancelled => [Tms::LastMileNotification::Cancelled, Orders::OrderStatusUpdateService],
                  Events::OrderInTransit => [Orders::OrderStatusUpdateService, Orders::LineItemsUpdateService, Tms::LastMileNotification::InTransit],
                  Events::OrderPendingWave => [Tms::LastMileNotification::StoreNotification],
                  Events::Processing => [Orders::OrderStatusUpdateService],
                  Events::AwaitingCollection => [Orders::LineItemsUpdateService,
                                                 Tms::LastMileNotification::ReadyForPickUp, Orders::OrderStatusUpdateService],
                  Events::OrderCollectedByCustomer => [Orders::OrderStatusUpdateService, Tms::LastMileNotification::CollectedByCustomer],
                  Events::OrderLostInTransit => [Orders::OrderStatusUpdateService, Tms::LastMileNotification::LostInTransit],
                  Events::OrderDamaged => [Orders::OrderStatusUpdateService],
                  Events::OrderCompleted => [Orders::OrderStatusUpdateService],
                  Events::ReturnedToSender => [Orders::OrderStatusUpdateService],
                  Events::Received => [Orders::OrderStatusUpdateService],
                  Events::RemorseHold => [Orders::OrderStatusUpdateService]
                })
    end
  end
end
