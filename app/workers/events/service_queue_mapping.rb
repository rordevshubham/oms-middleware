# frozen_string_literal: true

module Events
  module ServiceQueueMapping
    extend ActiveSupport::Concern

    CRITICAL = 'critical'
    PRIORITY = 'priority'
    DEFAULT = 'default'

    included do
      const_set(:SERVICE_TO_QUEUE_MAPPING, {
                  Orders::SendCollectionOtpService => CRITICAL,
                  Orders::FulfilmentEtaUpdateService => PRIORITY,
                  Orders::OrderStatusUpdateService => PRIORITY,
                  Orders::LineItemsUpdateService => PRIORITY,
                  Tms::LastMileNotification::InTransit => PRIORITY,
                  Tms::LastMileNotification::Cancelled => PRIORITY,
                  Tms::LastMileNotification::FulfilmentEta => PRIORITY,
                  Tms::LastMileNotification::ReadyForPickUp => PRIORITY,
                  Tms::LastMileNotification::StoreNotification => DEFAULT,
                  Tms::LastMileNotification::CollectionReminder => PRIORITY,
                  Tms::LastMileNotification::CollectedByCustomer => DEFAULT,
                  Tms::LastMileNotification::SendCollectionOtp => CRITICAL,
                  Tms::LastMileNotification::LostInTransit => PRIORITY
                })
    end
  end
end
