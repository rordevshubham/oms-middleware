# frozen_string_literal: true

require 'rails_helper'

describe Publishers::MulesoftTracking do
  subject { described_class.new(tms_data, options) }

  let(:tms_data) do
    {
      id: '186656723215',
      url: 'https://th.kerryexpress.com/th/track/?track=SEPH001066523',
      state: 'completed',
      timestamp: '2022-08-21T02:25:29Z',
      trackingNumber: 'SEPH001066523',
      country: 'th',
      shippitTrackingNumber: 'SEPH001066523',
      carrierName: 'Kerry Express Next Day'
    }
  end

  let(:connection_manager) { double('dummy mq connection manager') }
  let(:options) do
    {
      connection_manager: connection_manager,
      topic: 'mulesoft'
    }
  end

  describe '#publish' do
    let(:channel) { double('dummy channel') }
    let(:exchange) { double('dummy exchange') }

    let(:payload) do
      {
        info: {
          id: '186656723215',
          country: 'th',
          state: 'completed',
          trackingNumber: 'SEPH001066523',
          url: 'https://th.kerryexpress.com/th/track/?track=SEPH001066523',
          carrierName: 'Kerry Express Next Day'
        }
      }
    end

    it 'publishes to reconn vhost on mulesoft exchange' do
      expect(connection_manager).to receive(:with_channel).and_yield(channel)
      expect(channel).to receive(:topic).with('mulesoft', durable: true).and_return(exchange)
      expect(exchange).to receive(:publish)
        .with(payload.to_json, routing_key: 'reconn.last_mile.update')

      subject.publish
    end
  end
end
