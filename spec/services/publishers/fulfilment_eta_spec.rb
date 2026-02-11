# frozen_string_literal: true

require 'rails_helper'

describe Publishers::FulfilmentEta do
  let(:subject) { described_class.new(entities) }
  let(:entities) do
    { fulfilment: { expiryTime: '2023-08-10T08:49:48.000Z' }, order: { ref: '123', countryCode: 'au' } }
  end
  let(:expected_payload) do
    { fulfilment_eta: '2023-08-10T09:00:00.000Z', ec_order_id: '123', country: 'AU', tenant: 'lx_default' }
  end

  describe '#request' do
    it 'returns payload' do
      expect(subject.request).to eq(expected_payload)
    end
  end

  describe '#publish' do
    let(:exchange) { double('exchange') }
    let(:expected_routing_key) { 'fulfilment_eta.ec.update' }
    before do
      allow(subject).to receive(:with_exchange).and_yield(exchange)
    end

    it 'returns fulfilment_eta.ec.update' do
      expect(exchange).to receive(:publish) do |payload, options|
        expect(JSON.parse(payload).symbolize_keys).to eq(expected_payload)
        expect(options[:routing_key]).to eq(expected_routing_key)
      end.once
      subject.publish
    end
  end
end
