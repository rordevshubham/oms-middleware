# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Fulfilments::EventSelector do
  subject { described_class.new(webhook_name, payload_status: fulfilment_status, order:) }

  let(:webhook_name) { 'dummy webhook' }
  let(:fulfilment_status) { 'dummy status' }

  let(:order) do
    {
      entityRef: 123,
      fulfilments: {
        edges: [{
          node: {
            id: '34752',
            status: 'ESCALATED'
          }
        }]
      }
    }
  end

  describe '#call' do
    context 'fulfilment eta webhook' do
      let(:webhook_name) { 'SendFulfilmentExpiryDate' }

      it 'returns fulfilment eta event' do
        expect(subject.call).to eq(Events::FulfilmentEta)
      end
    end

    context 'collection otp webhook' do
      let(:webhook_name) { 'CollectionOTP' }

      it 'returns collection otp event' do
        expect(subject.call).to eq(Events::CollectionOtp)
      end
    end

    context 'collection reminder webhook' do
      let(:webhook_name) { 'SendCollectionReminder' }

      it 'returns collection reminder event' do
        expect(subject.call).to eq(Events::CollectionReminder)
      end
    end

    context 'fulfilment status webhook' do
      let(:webhook_name) { 'FulfilmentStatusChanged' }

      context 'awaiting collection status' do
        let(:fulfilment_status) { 'AWAITING_COLLECTION' }

        it 'returns awaiting collection event' do
          expect(subject.call).to eq(Events::AwaitingCollection)
        end
      end

      context 'processing status' do
        let(:fulfilment_status) { 'PROCESSING' }

        it 'returns processing event' do
          expect(subject.call).to eq(Events::Processing)
        end
      end

      context 'collected status' do
        let(:fulfilment_status) { 'COLLECTED' }

        it 'returns collected by customer event' do
          expect(subject.call).to eq(Events::OrderCollectedByCustomer)
        end
      end

      context 'expired status' do
        let(:fulfilment_status) { 'EXPIRED' }

        it 'returns fulfilment expired event' do
          expect(subject.call).to eq(Events::FulfilmentExpired)
        end
      end

      context 'return to sender status' do
        let(:fulfilment_status) { 'RETURNED_TO_SENDER' }

        it 'returns fulfilment return to sender event' do
          expect(subject.call).to eq(Events::ReturnedToSender)
        end
      end

      context 'escalated status' do
        let(:fulfilment_status) { 'ESCALATED' }

        context 'escalated order' do
          let(:order_status) { 'ESCALATED' }

          it 'returns order cancelled event if order fulfilments status are cancelled or escalated' do
            expect(subject.call).to eq(Events::OrderCancelled)
          end
        end
      end

      context 'completed status' do
        let(:fulfilment_status) { 'COMPLETED' }

        it 'returns order completed event' do
          expect(subject.call).to eq(Events::OrderCompleted)
        end
      end

      context 'unknown status' do
        let(:fulfilment_status) { 'UNKNOWN' }

        it 'returns nil' do
          expect(subject.call).to be_nil
        end
      end
    end

    context 'unknown webhook' do
      let(:webhook_name) { 'UnknownWebhook' }

      it 'returns nil' do
          expect(subject.call).to be_nil
      end
    end
  end
end
