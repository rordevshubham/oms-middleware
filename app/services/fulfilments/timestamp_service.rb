# frozen_string_literal: true

module Fulfilments
  class TimestampService
    attr_reader :fulfilment

    SHIPPED = 'SHIPPED'
    PARTIALLY_SHIPPED = 'PARTIALLY_SHIPPED'
    IN_TRANSIT = 'IN_TRANSIT'
    COLLECTED = 'COLLECTED'
    COMPLETED = 'COMPLETED'

    # only these states are implemented
    FLUENT_FULFILMENT_STATES_MAPPING = {
      Events::OrderInTransit => [SHIPPED, PARTIALLY_SHIPPED, IN_TRANSIT],
      Events::OrderCollectedByCustomer => [COLLECTED],
      Events::OrderCompleted => [COMPLETED]
    }.freeze

    # @param fulfilment [Hash]
    #  example:
    #    {
    #      attributes: {
    #        statusAudits: [
    #          { status: '', updatedOn: timestamp }
    #        ]
    #      }
    #    }
    # @return timestamp if found, nil otherwise
    def initialize(fulfilment)
      @fulfilment = fulfilment
    end

    def call(event_klass)
      states = fluent_fulfilment_states(event_klass)
      status_audit = get_status_audit(states)

      get_timestamp(status_audit)
    end

    private

    def fluent_fulfilment_states(event_klass)
      FLUENT_FULFILMENT_STATES_MAPPING[event_klass]
    end

    def get_status_audit(states)
      return if states.blank?

      fulfilment[:attributes][:statusAudits].find { |status| states.include?(status[:status]) }
    end

    def get_timestamp(status_audit)
      status_audit&.fetch(:updatedOn, nil)
    end
  end
end
