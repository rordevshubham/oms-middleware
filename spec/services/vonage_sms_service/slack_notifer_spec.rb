# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VonageSmsService::SlackNotifier do
  before do
    stub_const('VonageSmsService::SlackNotifier::CHANNEL', 'channel')
    stub_const('VonageSmsService::SlackNotifier::STAGING_CHANNEL', 'staging_channel')
    stub_const('VonageSmsService::SlackNotifier::VONAGE_DOCS_URL', 'http://url.com')
  end

  let(:slack) { double('slack client') }

  describe '.call' do
    it 'notifies slack with the correct payload' do
      payload = [
        {
          type: 'section',
          text: {
            type: 'mrkdwn',
            text: ':warning: *Vonage SMS Failure* :warning:'
          }
        },
        {
          type: 'section',
          text: {
            type: 'mrkdwn',
            text: "*Customer Number:* 1234xxxx\n" \
              "*Message UUID:* 2defb37b-8174-4d3f-9293-a5068d1b0545\n" \
              '*Error Code:* 1'
          }
        },
        {
          type: 'section',
          text: {
            type: 'mrkdwn',
            text: 'Click <http://url.com|here> to check error codes'
          }
        }
      ]

      expect(Slack::Client).to receive(:new).with('staging_channel').and_return(slack)
      expect(slack).to receive(:notify).with(blocks: payload)

      described_class.call('12345678', '2defb37b-8174-4d3f-9293-a5068d1b0545', '1')
    end
  end
end
