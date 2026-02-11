# frozen_string_literal: true

module Teams
  class Client
    TEAMS_NOTIFICATION_MIDDLEWARE_URL = ENV['TEAMS_NOTIFICATION_MIDDLEWARE_URL']
    attr_accessor :conn

    def initialize
      @conn = Faraday.new(url: host, headers:) do |f|
        f.request  :json
        f.request  :retry
        f.response :json
      end
    end

    def notify(payload)
      raise 'Teams.notify requires either body' unless payload.present?

      conn.post path, payload
    end

    private
    def headers
      {}
    end

    def uri
      URI.parse(TEAMS_NOTIFICATION_MIDDLEWARE_URL)
    end

    def host
      "#{uri.scheme}://#{uri.host}"
    end

    def path
      uri.path
    end
  end
end
