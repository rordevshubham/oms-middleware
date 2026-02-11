# frozen_string_literal: true

module Publishers
  class StateTransitions < NonTenanted
    ROUTING_KEY = 'orders_state_transitions.ec.update'
    alias order model

    # To initialize, pass in (order, options)
    # @param [Hash] order
    #   @option order [String] :ref
    #   @option order [String] :countryCode
    # @param [Hash] options
    #   @option options [String] :event
    #   @option options [DateTime] :timestamp
    #   @option options [DateTime] :remorseHoldEndTime

    def request
      validate_remorse_hold_end_time!

      {
        id: order[:ref],
        tenant: request_tenant(order[:countryCode]),
        country: order[:countryCode].upcase,
        event: options[:event],
        timestamp: options[:timestamp],
        remorse_hold_end_time: options[:remorseHoldEndTime]
      }
    end

    private

    def validate_remorse_hold_end_time!
      return unless options[:event].to_s == 'remorse_hold' && options[:remorseHoldEndTime].nil?

      raise ArgumentError, 'remorseHoldEndTime must be present for remorse_hold event'
    end
  end
end
