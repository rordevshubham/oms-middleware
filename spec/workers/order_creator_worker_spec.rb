# frozen_string_literal: true

require 'rails_helper'

describe OrderCreatorWorker do
  let(:subject) { described_class.new }
  let(:order) { create(:order, address: { country_iso_alpha_2: 'AU' }) }

  context 'success' do
    let(:service) { double('order creation service') }

    before do
      allow(Orders::CreationService).to receive(:new).and_return(service)
      expect(service).to receive(:execute)
    end

    describe '#perform' do
      it 'should call order creation service with correct args' do
        expect(Orders::CreationService).to receive(:new).with(order.ec_order_id, 'AU')
        subject.perform({ 'ec_order_id' => order.ec_order_id, 'country_code' => 'AU' })
      end
    end

    context 'error' do
      let(:service) { double('order creation service') }
      let(:err) { Graphlient::Errors::ExecutionError.new('') }

      before do
        allow(Orders::CreationService).to receive(:new).and_return(service)
        allow(service).to receive(:execute).and_raise(err)
      end

      context 'customer already exist' do
        before do
          allow(err).to receive(:to_s).and_return('Exception while fetching data (/createCustomer) : Customer entity already exists')
        end

        it 'should raise error' do
          expect do
            subject.perform({ 'ec_order_id' => order.ec_order_id, 'country_code' => 'AU' })
          end.to raise_error(err)
        end
      end

      context 'order already exist' do
        before do
          allow(err).to receive(:to_s).and_return('createOrder: Exception while fetching data (/createOrder) : Order entity already exists')
        end

        it 'should not raise error' do
          expect(subject.perform({ 'ec_order_id' => order.ec_order_id, 'country_code' => 'AU' })).to eq(nil)
        end
      end

      context 'other unhandled exceptions' do
        let(:err) { StandardError.new('retryable error') }

        it 'should raise error' do
          expect do
            subject.perform({ 'ec_order_id' => order.ec_order_id, 'country_code' => 'AU' })
          end.to raise_error(err)
        end
      end
    end
  end
end
