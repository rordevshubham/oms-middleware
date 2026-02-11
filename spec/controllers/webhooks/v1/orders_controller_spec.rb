# frozen_string_literal: true

require 'rails_helper'

describe Webhooks::V1::OrdersController do
  let(:payload) do
    data = File.read(Rails.root.join('spec', 'fixtures', 'webhooks', 'v1', 'orders', file_name))
    JSON.parse(data).deep_symbolize_keys
  end

  include_context 'fluent oms webhook authentication'

  before do
    stub_config
    bypass_auth
  end

  describe '#update_states' do
    let(:file_name) { 'update_states.json' }

    it 'returns 500 when error' do
      allow(OrderWebhookHandlerWorker).to receive(:perform_in).and_raise('oops')

      post :update_states, params: {}
      expect(response).to have_http_status(:internal_server_error)
    end

    it 'calls worker and returns 200' do
      expected_context = {
        'event_name' => 'OrderStatusChange',
        'entity_id' => '1',
        'entity_ref' => '456334334',
        'retailer_id' => '3',
        'status' => 'SHIPPED',
        'attributes' => {}
      }
      expect(OrderWebhookHandlerWorker).to receive(:perform_in).with(5.seconds, expected_context)
      post :update_states, params: payload
      expect(response).to have_http_status(:ok)
    end

    context 'when attributes are present' do
      let(:file_name) { 'update_states_with_attributes.json' }

      it 'calls worker with attributes and returns 200' do
        expected_context = {
          'event_name' => 'OrderStatusChange',
          'entity_id' => '1',
          'entity_ref' => '456334334',
          'retailer_id' => '34',
          'status' => 'REMORSE_HOLD',
          'attributes' => {
            'remorseHoldEndTime' => '10-07-2025.22:36'
          }
        }
        expect(OrderWebhookHandlerWorker).to receive(:perform_in).with(5.seconds, expected_context)
        post :update_states, params: payload
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
