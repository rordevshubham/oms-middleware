# frozen_string_literal: true

require 'rails_helper'

describe Orders::CreationService do
  let(:country_iso_alpha_2) { 'SG' }
  let(:order) { create(:order, ec_order_id: 44, address: { country_iso_alpha_2: }) }
  let(:subject) { described_class.new(order.ec_order_id, country_iso_alpha_2) }

  describe '#initialize' do
    it 'finds the latest order by ec_order_id' do
      ec_order_id = 3
      order_1 = create(:order, ec_order_id:, address: { country_iso_alpha_2: })
      travel_to 1.day.ago do
        create(:order, ec_order_id:, address: { country_iso_alpha_2: })
      end

      service = described_class.new(ec_order_id, country_iso_alpha_2)
      expect(service.order.id).to eq(order_1.id)
    end

    it 'raises error if order not in DB' do
      expect { described_class.new(999, 'KR') }.to raise_error(StandardError)
    end
  end

  describe '#execute' do
    before do
      allow(subject).to receive(:customer_id).and_return('1')
    end

    it 'should create order on OMS' do
      result = double('result')
      allow(Oms).to receive(:create_order).and_return(result)

      expect(subject.execute).to eq(result)
    end

    context 'duplicate order creation' do
      let(:err) { Graphlient::Errors::ExecutionError.new('') }

      before do
        allow(Oms).to receive(:create_order).and_raise(err)
      end

      it 'should raise error' do
        expect { subject.execute }.to raise_error(err)
      end
    end

    context 'create order on OMS fail' do
      it 'should raise error' do
        allow(Oms).to receive(:create_order).and_raise(StandardError.new('err'))
        expect { subject.execute }.to raise_error(StandardError)
      end
    end
  end

  describe '#customer_id' do
    let(:err) { Graphlient::Errors::ExecutionError.new('') }
    let(:customer_id) { '1' }
    before do
      allow(err).to receive(:to_s).and_return('Exception while fetching data (/createCustomer) : Customer entity already exists')
    end

    context 'customer does not exist' do
      it 'should return customer id' do
        expect(Oms).to receive(:get_or_create_customer).exactly(:once) { customer_id }
        expect(subject.customer_id).to eq(customer_id)
      end
    end

    context 'duplicate creation' do
      it 'should return customer id without raising error' do
        oms_responses = [proc { raise err },
                         proc { customer_id }]
        expect(Oms).to receive(:get_or_create_customer).exactly(:twice) { oms_responses.shift.call }
        expect(subject.customer_id).to eq(customer_id)
      end
    end

    context 'unhandled exceptions' do
      it 'should raise error' do
        allow(Oms).to receive(:get_or_create_customer).and_raise(StandardError.new('err'))
        expect { subject.customer_id }.to raise_error(StandardError)
      end
    end
  end
end
