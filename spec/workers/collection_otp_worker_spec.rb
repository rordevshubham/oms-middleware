# frozen_string_literal: true

require 'rails_helper'

describe CollectionOtpWorker do
  subject { described_class.new }

  let(:order_ref)    { '1234567' }
  let(:status)       { 'AWAITING_COLLECTION' }
  let(:phone_number) { '+6587654321' }
  let(:valid_number) { true }
  let(:otp)          { '1234' }
  let(:order_number) { 'LX-1234567898765' }
  let(:country_code) { 'sg' }

  let(:args) do
    {
      order_ref:,
      fulfilment_status: status,
      phone_number:,
      valid_number:,
      otp:,
      order_number:,
      country_code: 
    }
  end

  let(:otp_svc)           { double }
  let(:ok_msg)            { double(attributes: { status: '0' }) }
  let(:throttle_msg)      { double(attributes: { status: '1' }) }
  let(:other_msg)         { double(attributes: { status: '2' }) }
  let(:msg_with_uuid)     { double(attributes: { status: '2', message_id: 'xxxx' }) }
  let(:response)          { double }

  describe '#perform' do
    context 'conditions ok to send otp' do
      before do
        expect(VonageSmsService::OtpService).to receive(:new).
          with('+6587654321', '1234', 'LX-1234567898765', 'sg').and_return(otp_svc)
        expect(otp_svc).to receive(:call).and_return(response)
      end

      it 'calls otp service' do
        allow(response).to receive_message_chain(:entity, :attributes).
          and_return(messages: [ok_msg])
        subject.perform(args)
      end

      it 'creates message record' do
        allow(response).to receive_message_chain(:entity, :attributes).
          and_return(messages: [msg_with_uuid])

        expect { subject.perform(args) }.to change { Message.count }.by(1)

        message = Message.last
        expect(message.uuid).to eq(msg_with_uuid.attributes[:message_id])
        expect(message.status).to eq(msg_with_uuid.attributes[:status])
        expect(message.order_number).to eq(order_number)
      end

      context 'request throttled' do
        it 'raises OtpRequestThrottledError' do
          allow(response).to receive_message_chain(:entity, :attributes).
            and_return(messages: [throttle_msg])
          expect { subject.perform(args) }.to raise_error(Errors::OtpRequestThrottledError)
        end
      end

      context 'other response status' do
        it 'notifies bugsnag' do
          allow(response).to receive_message_chain(:entity, :attributes).
            and_return(messages: [other_msg])

          e_msg = "Order 1234567 Collection OTP not sent: received non-zero status 2"
          expect(Bugsnag).to receive(:notify).with(e_msg)

          subject.perform(args)
        end
      end
    end

    context 'invalid fulfilment status' do
      let(:status) { 'ASSIGNED' }

      it 'does not send otp' do
        expect(VonageSmsService::OtpService).not_to receive(:new)
        subject.perform(args)
      end

      it 'notifies bugsnag' do
        e_msg = 'Order 1234567 Collection OTP not sent: fulfilment is in ASSIGNED status'
        expect(Bugsnag).to receive(:notify).with(e_msg)
        subject.perform(args)
      end
    end

    context 'invalid phone number' do
      let(:phone_number) { 'abcd' }
      let(:valid_number) { false }

      it 'does not send otp' do
        expect(VonageSmsService::OtpService).not_to receive(:new)
        subject.perform(args)
      end

      it 'notifies bugsnag' do
        e_msg = 'Order 1234567 Collection OTP not sent: invalid phone number abcd'
        expect(Bugsnag).to receive(:notify).with(e_msg)
        subject.perform(args)
      end
    end
  end
end
