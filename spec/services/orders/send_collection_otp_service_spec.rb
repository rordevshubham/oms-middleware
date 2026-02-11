# frozen_string_literal: true

require 'rails_helper'

describe Orders::SendCollectionOtpService do
  subject { described_class.new }

  let(:fulfilment) do
    {
      status: 'AWAITING_COLLECTION',
      attributes: {
        collectionOTP: '4560'
      }
    }
  end

  let(:order) do
    {
      ref: '1234567',
      countryCode: 'AU',
      fulfilmentChoice: {
        deliveryContact: '770101111'
      },
      attributes: {
        orderNumber: 'LX-021220221109020'
      }
    }
  end

  let(:event) do
    double(data: { entities: { fulfilment:, order: } })
  end

  let(:worker_args) do
    {
      'order_ref' => '1234567',
      'order_number' => "LX-021220221109020",
      'fulfilment_status' => 'AWAITING_COLLECTION',
      'phone_number' => '+61770101111',
      'valid_number' => true,
      'otp' => '4560',
      'country_code' => 'au'
    }
  end

  describe '#call' do
    it 'calls CollectionOtpWorker' do
      expect(CollectionOtpWorker).to receive(:perform_async).with(worker_args)
      subject.call(event)
    end
  end
end
