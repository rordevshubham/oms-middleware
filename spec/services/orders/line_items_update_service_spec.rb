# frozen_string_literal: true

require 'rails_helper'

describe Orders::LineItemsUpdateService do
  let(:entities) do
    {
      fulfilments: :dummy_fulfilments,
      order: {
        ref: '12345678',
        countryCode: 'AU'
      }
    }
  end
  let(:event) { double(data: { entities: }) }

  subject { described_class.new }

  describe '#call' do
    let(:publisher) { double('publisher') }

    it 'publishes line item updates' do
      expect(Publishers::OrderLineItems).to receive(:new)
        .with(:dummy_fulfilments, { order_id: '12345678', routing_country_code: 'AU' })
        .and_return(publisher)
      expect(publisher).to receive(:publish)
      subject.call(event)
    end

    context 'order data is nil' do
      before do
        entities[:fulfilments] = nil
      end

      it 'does not publish line item updates' do
        expect(Publishers::OrderLineItems).not_to receive(:new)
        subject.call(event)
      end
    end
  end
end
