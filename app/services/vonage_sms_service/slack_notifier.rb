# frozen_string_literal: true

module VonageSmsService
  class SlackNotifier
    CHANNEL = ENV['SLACK_CHANNEL_ID']
    STAGING_CHANNEL = ENV['STAGING_SLACK_CHANNEL_ID']
    VONAGE_DOCS_URL = 'https://developer.vonage.com/en/messaging/sms/guides/delivery-receipts#dlr-error-codes'

    class << self
      def call(tel, msg_id, e_code)
        return if e_code.to_s == '0'

        Slack::Client.new(channel(msg_id)).notify(blocks: payload(tel, msg_id, e_code))
      end

      private

      def payload(tel, msg_id, e_code)
        [
          section(':warning: *Vonage SMS Failure* :warning:'),
          section(
            "*Customer Number:* #{redact_number(tel)}\n" \
            "*Message UUID:* #{msg_id}\n" \
            "*Error Code:* #{e_code}"
          ),
          section("Click <#{VONAGE_DOCS_URL}|here> to check error codes")
        ]
      end

      def section(content)
        {
          type: 'section',
          text: {
            type: 'mrkdwn',
            text: content
          }
        }
      end

      def redact_number(tel)
        tel.gsub(/[0-9]{4}$/, 'xxxx')
      end

      def channel(msg_id)
        Message.find_by(uuid: msg_id) ? CHANNEL : STAGING_CHANNEL
      end
    end
  end
end
