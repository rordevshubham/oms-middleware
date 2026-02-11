# frozen_string_literal: true

require 'rails_helper'

describe Publishers::NonTenanted do
  class NonTenantedTestPublisher < Publishers::NonTenanted
    ROUTING_KEY = 'routing_key'

    def request
      { payload: 1 }
    end
  end
  let(:payload) { { payload: 1 } }
  let(:subject) { NonTenantedTestPublisher.new(payload, { routing_country_code: 'au' }) }

  describe '#publish' do
    let(:exchange) { double('exchange') }

    before do
      allow(subject).to receive(:with_exchange).and_yield(exchange)
    end

    it 'publishes request to exchange and ignores routing_country_code' do
      expect(exchange).to receive(:publish).with(payload.to_json, routing_key: 'routing_key').once
      subject.publish
    end
  end
end
