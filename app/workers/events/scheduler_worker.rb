# frozen_string_literal: true

module Events
  class SchedulerWorker
    include Sidekiq::Worker

    sidekiq_options retry: 3

    def perform(service_klass, serialized_event)
      event = deserialized_event(serialized_event)
      service_klass.constantize.new.call(event)
    end

    private

    def deserialized_event(serialized_event)
      event_store.deserialize(
        serializer: RubyEventStore::Serializers::YAML,
        **serialized_event.transform_keys(&:to_sym)
      )
    end

    def event_store
      Rails.configuration.event_store
    end
  end
end
