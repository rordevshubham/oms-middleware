# frozen_string_literal: true

require 'rails_helper'

describe Publishers::StateTransitions do
  let(:oms_order) { { ref: '123', countryCode: 'au' } }
  describe '#request' do
    context 'when event is not remorse_hold' do
      let(:subject) do
        described_class.new(oms_order, { event: :ship, timestamp: '2024-02-15T11:27:30.866Z', remorseHoldEndTime: nil })
      end

      it 'returns correct payload' do
        expect(subject.request).to eq({
                                        id: '123',
                                        event: :ship,
                                        country: 'AU',
                                        tenant: 'lx_default',
                                        timestamp: '2024-02-15T11:27:30.866Z',
                                        remorse_hold_end_time: nil
                                      })
      end
    end

    context 'when event is remorse_hold but remorseHoldEndTime is missing' do
      let(:subject) do
        described_class.new(oms_order,
                            { event: :remorse_hold, timestamp: '2024-02-15T11:27:30.866Z', remorseHoldEndTime: nil })
      end

      it 'raises ArgumentError' do
        expect { subject.request }.to raise_error(ArgumentError, /remorseHoldEndTime must be present/)
      end
    end

    context 'when event is remorse_hold and remorseHoldEndTime is present' do
      let(:subject) do
        described_class.new(oms_order,
                            { event: :remorse_hold, timestamp: '2024-02-15T11:27:30.866Z',
                              remorseHoldEndTime: '2025-05-29T12:00:00Z' })
      end

      it 'returns payload with remorseHoldEndTime' do
        expect(subject.request).to eq({
                                        id: '123',
                                        tenant: 'lx_default',
                                        country: 'AU',
                                        event: :remorse_hold,
                                        timestamp: '2024-02-15T11:27:30.866Z',
                                        remorse_hold_end_time: '2025-05-29T12:00:00Z'
                                      })
      end
    end
  end
end
