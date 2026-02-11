# frozen_string_literal: true

require 'rails_helper'

describe Slack::Client do
  let(:client) { described_class.new('channel') }

  let(:conn) { double('faraday') }
  let(:headers) do
    { 'Authorization': "Bearer token" }
  end
  let(:url) { 'https://slack.com'}
  let(:path) { 'api/chat.postMessage' }

  let(:text) { 'sample text' }
  let(:blocks) do
    [{
      type: 'section',
      text: {
        type: 'mrkdwn',
        text: 'sample text'
      }
    }]
  end

  before do
    stub_const("Slack::Client::TOKEN", 'token')

    allow(Faraday).to receive(:new).with(anything).and_return(conn)
  end

  describe '#new' do
    it 'initializes faraday connection with correct url and headers' do
      expect(Faraday).to receive(:new).with(url:, headers:)
      client
    end
  end

  describe '#notify' do
    context 'no arguments' do
      it 'raises error' do
        e_msg = "Slack.notify requires either 'text' or 'blocks' argument"
        expect { client.notify }.to raise_error(e_msg)
      end
    end

    context 'with text' do
      it 'sends payload with text to correct channel' do
        payload = { channel: 'channel', text: 'sample text' }
        expect(conn).to receive(:post).with(path, payload)
        client.notify(text:)
      end
    end

    context 'with blocks' do
      it 'sends payload with blocks to correct channel' do
        payload = {
          channel: 'channel',
          blocks: [{
            type: 'section',
            text: {
              type: 'mrkdwn',
              text: 'sample text'
            }
          }]
        }

        expect(conn).to receive(:post).with(path, payload)
        client.notify(blocks:)
      end
    end
  end
end
