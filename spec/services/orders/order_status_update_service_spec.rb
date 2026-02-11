# frozen_string_literal: true

require 'rails_helper'

describe Orders::OrderStatusUpdateService do
  subject { described_class.new }

  let(:order) { { countryCode: 'AU', ref: '56216' } }
  let(:fulfilment) do
    {
      attributes: {
        statusAudits: [
          { status: 'PACKED', updatedOn: DateTime.now }
        ]
      }
    }
  end
  let(:entities) { { fulfilment:, order: } }
  let(:state_transition_publisher) { double('state transition publisher') }

  describe '#call' do
    context 'FulfilmentExpired event' do
      let(:event) { Events::FulfilmentExpired.new(data: { entities:, attributes: {} }) }

      it 'publishes cancel state' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'cancel', timestamp: nil }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'OrderCollectedByCustomer event' do
      let(:event) { Events::OrderCollectedByCustomer.new(data: { entities:, attributes: {} }) }
      let(:fulfilment) do
        {
          attributes: {
            statusAudits: [
              { status: 'COLLECTED', updatedOn: DateTime.now }
            ]
          }
        }
      end

      it 'publishes deliver state' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'deliver', timestamp: fulfilment[:attributes][:statusAudits].last[:updatedOn] }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'OrderCompleted event' do
      let(:event) { Events::OrderCompleted.new(data: { entities:, attributes: {} }) }
      let(:fulfilment) do
        {
          attributes: {
            statusAudits: [
              { status: 'COMPLETED', updatedOn: DateTime.now }
            ]
          }
        }
      end

      it 'publishes deliver state' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'deliver', timestamp: fulfilment[:attributes][:statusAudits].last[:updatedOn] }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'AWAITING_COLLECTION event' do
      let(:event) { Events::AwaitingCollection.new(data: { entities:, attributes: {} }) }

      it 'publishes packed state' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'pack', timestamp: nil }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'OrderInTransit event' do
      context 'when only in-transit event is in audit' do
        let(:event) { Events::OrderInTransit.new(data: { entities: }) }
        let(:fulfilment) do
          {
            attributes: {
              statusAudits: [
                { status: 'IN_TRANSIT', updatedOn: DateTime.now }
              ]
            }
          }
        end

        it 'publishes shipped state with shipped status updated on' do
          expect(Publishers::StateTransitions).to receive(:new)
            .with(order, { event: 'ship', timestamp: fulfilment[:attributes][:statusAudits].last[:updatedOn] }).and_return(state_transition_publisher)
          expect(state_transition_publisher).to receive(:publish)
          subject.call(event)
        end
      end

      context 'when order is fully shipped' do
        let(:event) { Events::OrderInTransit.new(data: { entities: }) }
        let(:fulfilment) do
          {
            attributes: {
              statusAudits: [
                { status: 'SHIPPED', updatedOn: DateTime.now }
              ]
            }
          }
        end

        it 'publishes shipped state with shipped status updated on' do
          expect(Publishers::StateTransitions).to receive(:new)
            .with(order, { event: 'ship', timestamp: fulfilment[:attributes][:statusAudits].last[:updatedOn] }).and_return(state_transition_publisher)
          expect(state_transition_publisher).to receive(:publish)
          subject.call(event)
        end

        context 'when fulfilment is missing status audits' do
          it 'calls bugsnag' do
            fulfilment[:attributes][:statusAudits] = []
            expect(Bugsnag).to receive(:notify).with('Order 56216 does not have status audit for Events::OrderInTransit state')
            subject.call(event)
          end
        end
      end

      context 'when order is partially shipped' do
        let(:event) { Events::OrderInTransit.new(data: { entities: }) }
        let(:order) { { countryCode: 'AU', ref: '56216', status: 'PARTIALLY_SHIPPED' } }
        let(:fulfilment) do
          {
            attributes: {
              statusAudits: [
                { status: 'PARTIALLY_SHIPPED', updatedOn: DateTime.now }
              ]
            }
          }
        end

        it 'publishes shipped state with partially shipped status updated on' do
          expect(Publishers::StateTransitions).to receive(:new)
            .with(order, { event: 'ship', timestamp: fulfilment[:attributes][:statusAudits].last[:updatedOn] }).and_return(state_transition_publisher)
          expect(state_transition_publisher).to receive(:publish)
          subject.call(event)
        end
      end
    end

    context 'publishes processing state' do
      let(:event) { Events::Processing.new(data: { entities:, attributes: {} }) }

      it 'successfully publish processsing state when event is processing' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'process', timestamp: nil }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'publishes receive state' do
      let(:event) { Events::Received.new(data: { entities:, attributes: {} }) }

      it 'successfully publish receive state when event is receive' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'receive', timestamp: nil }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end

    context 'publishes remorse_hold state' do
      remorse_hold_end_time = DateTime.now + 1.hour
      let(:event) { Events::RemorseHold.new(data: { entities:, attributes: { remorseHoldEndTime: remorse_hold_end_time } }) }

      it 'successfully publish remorse_hold state when event is remorse_hold' do
        expect(Publishers::StateTransitions).to receive(:new)
          .with(order, { event: 'remorse_hold', timestamp: nil, remorseHoldEndTime: remorse_hold_end_time }).and_return(state_transition_publisher)
        expect(state_transition_publisher).to receive(:publish)
        subject.call(event)
      end
    end
  end
end
