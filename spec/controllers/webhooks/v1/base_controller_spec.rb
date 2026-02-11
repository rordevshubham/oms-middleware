# frozen_string_literal: true

require 'rails_helper'

describe Webhooks::V1::BaseController do
  controller do
    def webhook
      head :ok
    end
  end

  before :each do
    routes.draw do
      namespace :webhooks do
        namespace :v1 do
          post 'webhook' => 'base#webhook'
        end
      end
    end
  end

  describe 'verify incoming request' do
    context 'verify successful' do
      before do
        allow(WebhookAuthenticator).to receive(:verify).and_return(true)
      end

      it 'executes request' do
        post :webhook
        expect(response.status).to eq 200
      end
    end

    context 'verify failure' do
      context 'auth failure' do
        before do
          allow(WebhookAuthenticator).to receive(:verify).and_return(false)
        end

        it 'reports to Bugsnag and returns 401' do
          expect(Bugsnag).to receive(:notify)

          post :webhook
          expect(response.status).to eq 401
        end
      end

      context 'server error' do
        it 'reports to Bugsnag and returns 500' do
          allow(WebhookAuthenticator).to receive(:verify).and_raise('whoops')
          expect(Bugsnag).to receive(:notify)

          post :webhook
          expect(response.status).to eq 500
        end
      end
    end
  end
end
