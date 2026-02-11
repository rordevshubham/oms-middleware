# frozen_string_literal: true

require 'rails_helper'

describe Publishers::OrderLineItems do
  let(:subject) { described_class.new(fulfilments, order_id: '8139876', routing_country_code: 'AU') }

  describe '#publish' do
    let(:exchange) { double('ecommerce_engine') }

    before do
      allow(subject).to receive(:with_exchange).and_yield(exchange)
      allow(subject).to receive(:routing_key).and_return(anything)
    end

    context 'success' do
      let(:fulfilments) do
        data = File.read(Rails.root.join('spec', 'fixtures', 'oms', 'order_line_item.json'))
        order = FluentOmsSdk::Graphql::Queries.standardize(JSON.parse(data).deep_symbolize_keys)
        order[:fulfilments]
      end

      it 'should publish only line items that are not virtual bundles' do
        item_1 = { ec_order_id: '8139876', ec_line_item_id: '211111113', fulfilled_quantity: 1,
                   country_code: 'AU' }.to_json
        item_2 = { ec_order_id: '8139876', ec_line_item_id: '211111114', fulfilled_quantity: 1,
                   country_code: 'AU' }.to_json
        item_3 = { ec_order_id: '8139876', ec_line_item_id: '211111114_11', fulfilled_quantity: 1,
                   country_code: 'AU' }.to_json
        item_4 = { ec_order_id: '8139876', ec_line_item_id: '211111114_21', fulfilled_quantity: 1,
                   country_code: 'AU' }.to_json

        expect(exchange).to receive(:publish).with(item_1, routing_key: anything).once.ordered
        expect(exchange).to receive(:publish).with(item_2, routing_key: anything).once.ordered
        expect(exchange).to receive(:publish).with(item_3, routing_key: anything).never
        expect(exchange).to receive(:publish).with(item_4, routing_key: anything).never

        subject.publish
      end
    end
  end
end
