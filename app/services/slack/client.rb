# frozen_string_literal: true

module Slack
  class Client
    URL = 'https://slack.com'
    PATH = 'api/chat.postMessage'
    TOKEN = ENV['SLACK_TOKEN']

    attr_accessor :conn, :channel

    def initialize(channel)
      @conn = Faraday.new(url: URL, headers:) do |f|
        f.request  :json
        f.request  :retry
        f.response :json
      end

      @channel = channel
    end

    def notify(text: nil, blocks: nil)
      raise "Slack.notify requires either 'text' or 'blocks' argument" unless text || blocks

      conn.post PATH, payload(text, blocks)
    end

    private

    def payload(text, blocks)
      return { channel:, blocks: } if blocks

      { channel:, text: }
    end

    def headers
      {
        'Authorization': "Bearer #{TOKEN}"
      }
    end
  end
end
