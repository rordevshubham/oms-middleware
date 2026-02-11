# frozen_string_literal: true

module Publishers
  class Base
    attr_accessor :model,
                  :options,
                  :connection_manager,
                  :topic

    def initialize(model, options = {})
      @model = model
      @options = options.with_indifferent_access
      @connection_manager = options[:connection_manager] || RabbitmqConnectionManager
      @topic = options[:topic] || 'ecommerce_engine'
    end

    def publish
      with_exchange do |exchange|
        messages.each do |msg|
          exchange.publish(msg.to_json, routing_key: routing_key(self.class::ROUTING_KEY))
        end
      end
    end

    def messages
      request.is_a?(Array) ? request : [request]
    end

    def request
      raise NotImplementedError
    end

    protected

    def with_exchange
      connection_manager.with_channel do |channel|
        yield channel.topic(topic, durable: true)
      end
    end

    def routing_key(key_stem)
      raise NotImplementedError
    end

    def request_tenant(country_code)
      case country_code&.upcase
      when 'AU', 'NZ', 'SG', 'MY', 'PH', 'CB', 'BD', 'BN', 'JP', 'LA', 'LK', 'MM', 'PK', 'TW', 'VN'
        'lx_default'
      when 'ID'
        'lx_indonesia'
      when 'TH'
        'lx_thailand'
      when 'HK'
        'lx_hongkong'
      when 'KR'
        'lx_korea'
      end
    end
  end
end
