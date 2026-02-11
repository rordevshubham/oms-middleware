# frozen_string_literal: true

require 'rails_helper'

describe OrderWebhookHandlerWorker do
  let(:subject) { described_class.new }
  let(:service) { double('order status update service') }

  describe '#perform' do
    let(:input) do
      {
        'event_name' => 'OrderStatusChange',
        'entity_ref' => '456334334',
        'entity_id' => '34567',
        'retailer_id' => '3',
        'status' => 'SHIPPED',
        'attributes' => {}
      }
    end
    let(:expected_args) do
      {
        event_name: 'OrderStatusChange',
        entity_ref: '456334334',
        entity_id: '34567',
        retailer_id: '3',
        status: 'SHIPPED',
        attributes: {}
      }
    end

    context 'with deprecated args' do
      let(:input) do
        {
          'event_name' => 'OrderStatusChange',
          'entity_ref' => '456334334',
          'entity_id' => '34567',
          'retailer_id' => '3',
          'status' => 'SHIPPED',
          'attributes' => {}
        }
      end

      it 'executes service' do
        expect(Orders::WebhookHandler).to receive(:new).with(expected_args).and_return(service)
        expect(service).to receive(:execute)
        subject.perform(input)
      end
    end

    it 'executes service' do
      expect(Orders::WebhookHandler).to receive(:new).with(expected_args).and_return(service)
      expect(service).to receive(:execute)
      subject.perform(input)
    end
  end
end
