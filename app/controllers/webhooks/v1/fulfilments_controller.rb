# frozen_string_literal: true

module Webhooks
  module V1
    class FulfilmentsController < BaseController
      before_action :set_request_context

      def update_states
        if not_to_delay?
          FulfilmentWebhookHandlerWorker.perform_async(@request_context)
        else
          FulfilmentWebhookHandlerWorker.perform_in(5.seconds, @request_context)
        end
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
          'order_ref' => params[:rootEntityRef]
        }
      end

      def not_to_delay?
        @request_context['event_name'] == 'CollectionOTP'
      end
    end
  end
end
