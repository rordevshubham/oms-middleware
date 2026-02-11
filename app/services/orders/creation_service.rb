# frozen_string_literal: true

module Orders
  class CreationService
    attr_accessor :order

    include Oms::Common

    def initialize(ec_order_id, country_code)
      @order = Order.where(ec_order_id:)
                    .where("address->>'country_iso_alpha_2' = ?", country_code)
                    .order(created_at: :desc).first
      raise "Missing order #{ec_order_id}, #{country_code}" unless order
    end

    def execute
      Oms.create_order(order, customer_id)
    end

    # New Orders from Ecom are published multiple times delibrately.
    # Consequently, there will be a race condition for customer creation
    # as the operations on OMS are async.
    # Retrying get_or_create_customer should work since the second call
    # will fetch the existing customer instead of attempting to create again.
    def customer_id
      Oms.get_or_create_customer(order)
    rescue Graphlient::Errors::ExecutionError => e
      raise e unless customer_exists_error?(e)

      Oms.get_or_create_customer(order)
    end

    def customer_exists_error?(e)
      entity_exists_error?('Customer', e)
    end
  end
end
