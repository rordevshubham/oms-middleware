# frozen_string_literal: true

require 'rails_helper'

describe Webhooks::V1::VonageController do
  describe '#delivery_receipts' do
    let(:params) do
      {
        'msisdn' => '6588888888',
        'to' => 'Test',
        'network-code' => '50502',
        'messageId' => '52cbbed9-cd51-47bf-aad1-4c9cbc667ba8',
        'price' => '0.01239000',
        'status' => 'delivered',
        'scts' => '2311031245',
        'err-code' => '4',
        'api-key' => '3d2e431f',
        'message-timestamp' => '2023-11-03 01:45:38',
      }
    end

    before { ENV['VONAGE_WEBHOOK_KEY'] = 'abcd1234' }

    it 'calls slack notifier' do
      allow_any_instance_of(described_class).to receive(:authenticate)
      expect(VonageSmsService::TeamsNotifier).to receive(:call).
        with('6588888888', '52cbbed9-cd51-47bf-aad1-4c9cbc667ba8', '4')

      post :delivery_receipts, params:, as: :json
    end

    context 'correct token' do
      it 'returns 200' do
        allow_any_instance_of(described_class).to receive(:delivery_receipt_params).
          and_return(double(values: [anything, anything, anything]))
        expect(VonageSmsService::TeamsNotifier).to receive(:call).with(anything, anything, anything)

        post :delivery_receipts, params: { token: 'abcd1234' }, as: :json
        expect(response).to have_http_status(:ok)
      end
    end

    context 'incorrect token' do
      it 'returns 401' do
        post :delivery_receipts, params: { token: '1234abcd' }, as: :json
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
