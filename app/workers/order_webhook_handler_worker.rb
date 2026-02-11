# frozen_string_literal: true

class OrderWebhookHandlerWorker
  include Sidekiq::Worker

  sidekiq_options queue: :priority, retry: 5

  def perform(args)
    Orders::WebhookHandler.new(args.symbolize_keys).execute
  end
end
