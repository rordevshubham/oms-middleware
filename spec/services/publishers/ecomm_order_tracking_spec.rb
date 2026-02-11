# frozen_string_literal: true

require 'rails_helper'

describe Publishers::EcommOrderTracking do
  subject { described_class.new(tms_data) }

  let(:tms_data) do
    {
      id: '186656723215',
      country: 'th',
      state: 'completed',
      trackingNumber: 'SEPH001066523',
      url: 'https://th.kerryexpress.com/th/track/?track=SEPH001066523',
      shippitTrackingNumber: 'SEPH001066523',
      timestamp: '2022-08-21T02:25:29Z'
    }
  end

  describe '#publish' do
    let(:exchange) { double('ecommerce_engine') }

    before do
      allow(subject).to receive(:with_exchange).and_yield(exchange)
    end

    let(:payload) do
      {
        id: '186656723215',
        country: 'th',
        state: 'completed',
        trackingNumber: 'SEPH001066523',
        url: 'https://th.kerryexpress.com/th/track/?track=SEPH001066523',
        shippitTrackingNumber: 'SEPH001066523',
        timestamp: '2022-08-21T02:25:29Z'
      }
    end

    it 're-publishes to ecomm and bind to ecommerce engine exchange' do
      expect(exchange).to receive(:publish).with(payload.to_json, routing_key: 'ec.orders.tracking_states.update')
      subject.publish
    end
  end
end
