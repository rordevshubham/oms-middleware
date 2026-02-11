# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Oms do
  let(:order)    { build_stubbed :order }
  let(:cust_id)  { '1' }
  let(:response) { double('dummy response').as_null_object }

  before { stub_config }

  describe '.create_order' do
    it 'calls Oms::OrderCreator' do
      creator = double('dummy creator', call: nil)
      expect(Oms::OrderCreator).to receive(:new).with(order, cust_id).and_return(creator)
      expect(creator).to receive(:call)

      described_class.create_order(order, cust_id)
    end
  end

  describe '.get_or_create_customer' do
    it 'queries fluent oms for customer id' do
      allow(described_class).to receive(:update_customer).and_return(cust_id)
      allow(response).to receive_message_chain(:data, :customer, :id) { cust_id }

      expect(described_class).to receive(:get_existing_customer)
        .with(order).and_return(response)

      described_class.get_or_create_customer(order)
    end

    context 'customer is not created' do
      it 'creates customer on fluent oms' do
        allow(response).to receive_message_chain(:data, :customer, :id) { nil }
        expect(described_class).to receive(:get_existing_customer)
          .with(anything).and_return(response)
        expect(described_class).to receive(:create_customer).with(order)

        described_class.get_or_create_customer(order)
      end
    end
  end

  describe '.get_order' do
    let(:order_fetcher) { double('order fetcher') }
    let(:response) { double('response') }

    it 'should call OrderFetcher' do
      ref = '123'
      options = {}

      expect(Oms::OrderFetcher).to receive(:new).with(ref, options).and_return(order_fetcher)
      expect(order_fetcher).to receive(:call).and_return(response)
      expect(described_class.get_order(ref, options)).to eq(response)
    end
  end

  describe '.get_existing_customer' do
    let(:email) { order.email }
    let(:updater) { double('dummy customer updater', call: cust_id) }

    it 'returns the response of get_customer query' do
      expect_any_instance_of(FluentOmsSdk::Graphql::Client)
        .to receive(:get_customer).with("#{email}:3").and_return response

      res = described_class.send(:get_existing_customer, order)
      expect(res).to eq(response)
    end
  end

  describe '.create_customer' do
    let(:customer) { double('dummy customer') }
    let(:creator)  { double('dummy customer creator', call: response) }

    it 'calls CustomerCreator and returns customer id' do
      expect(response).to receive_message_chain(:data, :create_customer, :id).and_return(cust_id)
      expect(Customer).to receive(:new).with(order.customer_info).and_return(customer)
      expect(Oms::CustomerCreator).to receive(:new).with(customer).and_return(creator)

      res = described_class.send(:create_customer, order)
      expect(res).to eq(cust_id)
    end
  end

  describe '.update_customer' do
    let(:updater) { double('dummy customer updater', call: cust_id) }

    it 'calls CustomerUpdater and returns customer id' do
      expect(Oms::CustomerUpdater).to receive(:new).with(order, response).and_return(updater)

      id = described_class.send(:update_customer, order, response)
      expect(id).to eq(cust_id)
    end
  end

  describe '.get_virtual_position' do
    let(:fetcher) { double('fetcher') }

    before do
      allow(Oms::VirtualPositionFetcher).to receive(:new) { fetcher }
    end

    it 'should call virtual position fetcher' do
      block = proc {}
      expect(fetcher).to receive(:call) { |&b| expect(b).to be(block) }
      described_class.get_virtual_position(anything, anything, &block)
    end

    it 'should call virtual position fetcher without block' do
      expect(fetcher).to receive(:call) { |&b| expect(b).to be nil }
      described_class.get_virtual_position(anything, anything)
    end
  end

  describe '.get_fulfilment' do
    let(:fetcher) { double('fetcher') }
    let(:result) { described_class.get_fulfilment(anything, anything) }

    before do
      allow(Oms::FulfilmentFetcher).to receive(:new).and_return(fetcher)
    end

    it 'should call fulfilment fetcher' do
      expect(fetcher).to receive(:call).and_return('result')
      expect(result).to eq('result')
    end
  end
end
