# frozen_string_literal: true

require 'rails_helper'

describe Fulfilments::TimestampService do
  let(:service) { described_class.new(fulfilment) }
  let(:timestamp) { Time.zone.now }
  let(:fulfilment) do
    {
      attributes: {
        statusAudits: [
          { status: '', updatedOn: timestamp }
        ]
      }
    }
  end

  describe '#call' do
    context 'with an event not in FLUENT_FULFILEMNT_STATES_MAPPING' do
      it 'returns nil' do
        expect(service.call('RANDOM EVENT')).to eq(nil)
      end
    end

    context 'with OrderCollectedByCustomer event' do
      before do
        fulfilment[:attributes][:statusAudits].first[:status] = 'COLLECTED'
      end

      it 'returns the updatedOn timestamp' do
        expect(service.call(Events::OrderCollectedByCustomer)).to eq(timestamp)
      end
    end

    context 'with OrderCompleted event' do
      before do
        fulfilment[:attributes][:statusAudits].first[:status] = 'COMPLETED'
      end

      it 'returns the updatedOn timestamp' do
        expect(service.call(Events::OrderCompleted)).to eq(timestamp)
      end
    end

    context 'with OrderInTransit event' do
      it 'returns the updatedOn timestamp' do
        %w[SHIPPED PARTIALLY_SHIPPED IN_TRANSIT].each do |status|
          fulfilment[:attributes][:statusAudits].first[:status] = status
          expect(service.call(Events::OrderInTransit)).to eq(timestamp)
        end
      end

      context 'without a status audit' do
        it 'returns nil' do
          fulfilment[:attributes][:statusAudits] = []
          expect(service.call(Events::OrderInTransit)).to eq(nil)
        end
      end

      context 'missing updatedOn' do
        it 'returns nil' do
          fulfilment[:attributes][:statusAudits].first.delete(:updatedOn)
          expect(service.call(Events::OrderInTransit)).to eq(nil)
        end
      end
    end
  end
end
