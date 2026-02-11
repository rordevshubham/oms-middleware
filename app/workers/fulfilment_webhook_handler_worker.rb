# frozen_string_literal: true

class FulfilmentWebhookHandlerWorker
  include Sidekiq::Worker

  sidekiq_options queue: :priority, retry: 5

  def perform(args)
    Fulfilments::WebhookHandler.new(args.symbolize_keys).execute
  end
end
