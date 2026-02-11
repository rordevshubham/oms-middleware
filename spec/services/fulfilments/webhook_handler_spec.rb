# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Fulfilments::WebhookHandler do
  let(:context) do
    { event_name: 'dummy event', status: 'dummy status' }
  end
  let(:event_store) { Rails.configuration.event_store }

  subject { described_class.new(context) }

  describe '#execute' do
    it 'publishes an event provided by event selector' do
      allow(subject).to receive(:order).and_return({ status: 'dummy status', attributes: { orderChannel: 'ECOMM' } })
      allow(subject).to receive(:entities).and_return(:dummy_entities)

      allow(Fulfilments::EventSelector).to receive(:new)
        .with(context[:event_name], payload_status: context[:status], order: subject.order)
        .and_return(double(call: DummyEvent))

      subject.execute
      expect(event_store).to have_published(an_event(DummyEvent))
    end

    context 'no event returned by event selector' do
      it 'does not publish anything' do
        allow(subject).to receive(:order).and_return({ status: 'dummy status', attributes: { orderChannel: 'ECOMM' } })
        allow(Fulfilments::EventSelector).to receive(:new)
          .with(context[:event_name], payload_status: context[:status], order: subject.order)
          .and_return(double(call: nil))

        subject.execute
        expect(event_store).not_to have_published(anything)
      end
    end

    context 'for lazada orders' do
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
