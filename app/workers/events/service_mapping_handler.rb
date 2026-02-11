# frozen_string_literal: true

module Events
  class ServiceMappingHandler
    include Sidekiq::Worker
    include Events::EventServiceMapping
    include Events::ServiceQueueMapping

    sidekiq_options queue: :default,
                    retry: false

    def perform(serialized_event)
      event_klass = serialized_event['event_type'].constantize
      service_klasses = EVENT_TO_SERVICES_MAPPING[event_klass]

      service_klasses.each do |klass|
        SchedulerWorker.set(queue: SERVICE_TO_QUEUE_MAPPING[klass])
                       .perform_async(klass.to_s, serialized_event)
      end
    end
  end
end
