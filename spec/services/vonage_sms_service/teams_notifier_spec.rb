# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VonageSmsService::TeamsNotifier do
  let(:tel_no) { '12345678' }
  let(:uuid) { '2defb37b-8174-4d3f-9293-a5068d1b0545' }
  let(:error_code) { '1' }

  before do
    stub_const('VonageSmsService::TeamsNotifier::CHANNEL', 'channel-path/id')
    stub_const('VonageSmsService::TeamsNotifier::STAGING_CHANNEL', 'staging_channel-path/id')
    stub_const('VonageSmsService::TeamsNotifier::VONAGE_DOCS_URL', 'http://url.com')
  end

  let(:client) { double('teams client') }

  describe '.call' do
    it 'notifies slack with the correct payload' do
      payload = {
        body: '[{"type":"RichTextBlock","inlines":[{"type":"TextRun","text":"Vonage SMS Failure","color":"warning"}]},{"type":"RichTextBlock","inlines":[{"type":"TextRun","text":"Customer Number: ","weight":"bolder"},{"type":"TextRun","text":"1234xxxx","weight":"default"}]},{"type":"RichTextBlock","inlines":[{"type":"TextRun","text":"Message UUID: ","weight":"bolder"},{"type":"TextRun","text":"2defb37b-8174-4d3f-9293-a5068d1b0545","weight":"default"}]},{"type":"RichTextBlock","inlines":[{"type":"TextRun","text":"Error Code: ","weight":"bolder"},{"type":"TextRun","text":"1","weight":"default"}]},{"type":"RichTextBlock","inlines":[{"type":"TextRun","text":"Visit ","weight":"default"},{"type":"TextRun","text":"http://url.com ","underline":true},{"type":"TextRun","text":"to check error codes.","weight":"default"}]}]',
        url: 'staging_channel-path/id'
      }

      expect(Teams::Client).to receive(:new).and_return(client)
      expect(client).to receive(:notify).with(payload)

      described_class.call(tel_no, uuid, error_code)
    end
  end
end
