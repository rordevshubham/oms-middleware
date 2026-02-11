# frozen_string_literal: true

require 'rails_helper'

describe Orders::WebhookHandler do
  let(:event_store) { Rails.configuration.event_store }
  let(:context) do
    { event_name: 'dummy event', status: 'dummy status' }
  end
  let(:subject) { described_class.new(context) }

  describe '#execute' do
    it 'publishes an event provided by event selector' do
      allow(subject).to receive(:order).and_return({ status: 'dummy status', attributes: { orderChannel: 'ECOMM' } })
      allow(subject).to receive(:entities).and_return(:dummy_entities)

      allow(Orders::EventSelector).to receive(:new)
        .with(context[:event_name], payload_status: context[:status])
        .and_return(double(call: DummyEvent))

      subject.execute
      expect(event_store).to have_published(an_event(DummyEvent))
    end

    context 'no event returned by event selector' do
      it 'does not publish anything and notifies error monitoring' do
        allow(subject).to receive(:order).and_return({ status: 'dummy status', attributes: { orderChannel: 'ECOMM' } })
        allow(Orders::EventSelector).to receive(:new)
          .with(context[:event_name], payload_status: context[:status])
          .and_return(double(call: nil))

        expect(Bugsnag).to receive(:notify).once
        subject.execute
        expect(event_store).not_to have_published(anything)
      end
    end

    context 'lazada orders' do
      it 'does not publish anything' do
        allow(subject).to receive(:order).and_return({ attributes: { orderChannel: 'LAZADA' } })

        subject.execute
        expect(event_store).not_to have_published(anything)
      end
    end

    context 'failed to retrieve OMS order' do
      it 'should raise error' do
        allow(subject).to receive(:order).and_raise('err')
        expect { subject.execute }.to raise_error('err')
      end
    end
  end
end
