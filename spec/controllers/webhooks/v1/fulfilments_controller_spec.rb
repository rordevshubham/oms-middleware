# frozen_string_literal: true

require 'rails_helper'

describe Webhooks::V1::FulfilmentsController do
  let(:payload) do
    data = File.read(Rails.root.join('spec', 'fixtures', 'webhooks', 'v1', 'fulfilments', file_name))
    JSON.parse(data).deep_symbolize_keys
  end

  include_context 'fluent oms webhook authentication'

  before do
    stub_config
    bypass_auth
  end

  describe '#update_states' do
    context 'when FulfilmentStatusUpdateWorker raises an error' do
      let(:file_name) { 'update_states.json' }

      it 'returns 500' do
        allow(FulfilmentWebhookHandlerWorker).to receive(:perform_in).and_raise('oops')

        post :update_states, params: payload
        expect(response).to have_http_status(:internal_server_error)
      end
    end

    context 'when event is not CollectionOTP' do
      let(:file_name) { 'update_states.json' }

      it 'calls worker and returns 200' do
        expected_context = {
          'event_name' => 'SendFulfilmentExpiryWebhook',
          'entity_id' => '1',
          'entity_ref' => '456334334',
          'retailer_id' => '3',
          'status' => 'KIV',
          'order_ref' => 'O_123'
        }
        expect(FulfilmentWebhookHandlerWorker).to receive(:perform_in).with(5.seconds, expected_context)
        post :update_states, params: payload
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when event name is CollectionOTP' do
      let(:file_name) { 'collection_otp.json' }

      it 'does not delay' do
        expected_context = {
          'event_name' => 'CollectionOTP',
          'entity_id' => '1',
          'entity_ref' => '456334334',
          'retailer_id' => '3',
          'status' => 'AWAITING_COLLECTION',
          'order_ref' => 'O_123'
        }
        expect(FulfilmentWebhookHandlerWorker).to receive(:perform_async).with(expected_context)
        post :update_states, params: payload
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
