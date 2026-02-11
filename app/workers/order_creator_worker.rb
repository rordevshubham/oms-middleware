# frozen_string_literal: true

class OrderCreatorWorker
  include Sidekiq::Worker
  include Oms::Common

  sidekiq_options queue: :critical,
                  lock: :until_executed,
                  on_conflict: :reject,
                  retry: 5

  def perform(args)
    id = args['ec_order_id']
    country_code = args['country_code']

    res = Orders::CreationService.new(id, country_code).execute
    Rails.logger.info "response: #{res&.original_hash} errors: #{res&.errors&.inspect}"
  rescue StandardError => e
    Rails.logger.error "failed to create #{id} #{country_code}: #{e}"
    # Skip retry if order exists.
    raise(e) unless order_exists_error?(e)
  end

  def order_exists_error?(e)
    entity_exists_error?('Order', e)
  end
end
