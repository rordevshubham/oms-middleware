# frozen_string_literal: true

module VonageSmsService
  class TeamsNotifier
    CHANNEL = ENV['TEAMS_CHANNEL_URL']
    STAGING_CHANNEL = ENV['STAGING_TEAMS_CHANNEL_URL']
    VONAGE_DOCS_URL = 'https://developer.vonage.com/en/messaging/sms/guides/delivery-receipts#dlr-error-codes'

    class << self
      def call(tel, msg_id, e_code)
        return if e_code.to_s == '0'

        Teams::Client.new.notify(payload(tel, msg_id, e_code))
      end

      private

      def payload(tel, msg_id, e_code)
        {
          url: teams_webhook_url(msg_id),
          body: body(tel, msg_id, e_code).to_json
        }
      end

      def body(tel, msg_id, e_code)
        [
          {
            type: 'RichTextBlock',
            inlines: [
              {
                type: 'TextRun',
                text: 'Vonage SMS Failure',
                color: 'warning'
              }
            ]
          },
          {
            type: 'RichTextBlock',
            inlines: [
              {
                type: 'TextRun',
                text: 'Customer Number: ',
                weight: 'bolder'
              },
              {
                type: 'TextRun',
                text: redact_number(tel),
                weight: 'default'
              }
            ]
          },
          {
            type: 'RichTextBlock',
            inlines: [
              {
                type: 'TextRun',
                text: 'Message UUID: ',
                weight: 'bolder'
              },
              {
                type: 'TextRun',
                text: msg_id,
                weight: 'default'
              }
            ]
          },
          {
            type: 'RichTextBlock',
            inlines: [
              {
                type: 'TextRun',
                text: 'Error Code: ',
                weight: 'bolder'
              },
              {
                type: 'TextRun',
                text: e_code,
                weight: 'default'
              }
            ]
          },
          {
            type: 'RichTextBlock',
            inlines: [
              {
                type: 'TextRun',
                text: 'Visit ',
                weight: 'default'
              },
              {
                type: 'TextRun',
                text: "#{VONAGE_DOCS_URL} ",
                underline: true
              },
              {
                type: 'TextRun',
                text: 'to check error codes.',
                weight: 'default'
              }
            ]
          }
        ]
      end

      def redact_number(tel)
        tel.gsub(/[0-9]{4}$/, 'xxxx')
      end

      def teams_webhook_url(msg_id)
        return STAGING_CHANNEL unless Rails.env.production?

        Message.find_by(uuid: msg_id) ? CHANNEL : STAGING_CHANNEL
      end
    end
  end
end
