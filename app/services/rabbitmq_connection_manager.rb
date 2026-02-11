# frozen_string_literal: true

require 'bunny'

class RabbitmqConnectionManager
  @mutex = Mutex.new

  class << self
    def connection
      @mutex.synchronize do
        @connection ||= Bunny.new(rabbitmq_url)
      end
    end

    def channel
      verify_connection

      create_channel if channel_unavailable?
      yield Thread.current[:rabbitmq_channel] if block_given?
      Thread.current[:rabbitmq_channel]
    end

    def with_channel
      verify_connection
      connection.with_channel do |channel|
        yield channel if block_given?
      end
    end

    def create_channel
      retries ||= 0
      Thread.current[:rabbitmq_channel] = connection.create_channel
    rescue RuntimeError => e
      reset_connection!
      retry if (retries += 1) <= 3
      raise e
    end

    def close_channel
      Thread.current[:rabbitmq_channel].close unless channel_unavailable?
    end

    def channel_unavailable?
      Thread.current[:rabbitmq_channel].nil? || Thread.current[:rabbitmq_channel].closed?
    end

    def reset_connection!
      @mutex.synchronize do
        @connection.close if @connection&.open?
        @connection = nil
      end
    end

    def verify_connection
      return if connection.connected?

      reset_connection!
      connection.start
    end

    def rabbitmq_url
      ENV['PUBLISHER_RABBITMQ_URL']
    end
  end
end
