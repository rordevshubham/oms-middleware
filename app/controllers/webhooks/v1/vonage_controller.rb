# frozen_string_literal: true

module Webhooks
  module V1
    class VonageController < ActionController::API
      before_action :authenticate

      def delivery_receipts
        Rails.logger.info "Delivery receipt: #{params}"
        VonageSmsService::TeamsNotifier.call(*delivery_receipt_params.values)
        head :ok
      end

      private

      def authenticate
        return unless token != ENV['VONAGE_WEBHOOK_KEY']

        Bugsnag.notify("Invalid token: #{token}")
        head :unauthorized
      end

      def token
        @token ||= params.delete(:token)
      end

      def delivery_receipt_params
        params.require('vonage').permit('msisdn', 'messageId', 'err-code')
      end
    end
  end
end
