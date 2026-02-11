# frozen_string_literal: true

module Webhooks
  module V1
    class OrdersController < BaseController
      before_action :set_request_context

      def update_states
        OrderWebhookHandlerWorker.perform_in(5.seconds, @request_context.as_json)
        render json: {}, status: :ok
      end

      private

      def set_request_context
        @request_context = {
          'event_name' => params[:name],
          'entity_id' => params[:entityId],
          'entity_ref' => params[:entityRef],
          'retailer_id' => params[:retailerId],
          'status' => params[:entityStatus],
          'attributes' => params[:attributes] || {}
        }
      end
    end
  end
end
