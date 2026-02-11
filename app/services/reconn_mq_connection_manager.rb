# frozen_string_literal: true

class ReconnMqConnectionManager < RabbitmqConnectionManager
  @mutex = Mutex.new

  class << self
    def rabbitmq_url
      "#{ENV['PUBLISHER_RABBITMQ_URL']}/#{ENV['RECONN_VHOST']}"
    end
  end
end
