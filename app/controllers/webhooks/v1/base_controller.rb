# frozen_string_literal: true

module Webhooks
  module V1
    class BaseController < ActionController::API
      before_action :authenticate

      rescue_from StandardError do |e|
        Bugsnag.notify(e)
        render json: { error: e.message }, status: :internal_server_error
      end

      protected

      def authenticate
        body = request.body.read
        Rails.logger.info body

        authenticated = WebhookAuthenticator.verify(request.headers, body)
        request.body.rewind
        return if authenticated

        Bugsnag.notify('Unauthorized API')
        head 401
      end
    end
  end
end
