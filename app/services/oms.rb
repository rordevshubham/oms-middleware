# frozen_string_literal: true

module Oms
  CANCELLED_STATES = %w[ESCALATED EXPIRED CANCELLED].freeze
  class << self
    def create_order(order, customer_id)
      Oms::OrderCreator.new(order, customer_id).call
    end

    def get_or_create_customer(order)
      response = get_existing_customer(order)
      oms_customer = response.data.customer
      oms_customer&.id ? update_customer(order, oms_customer) : create_customer(order)
    end

    def get_order(ref, options)
      Oms::OrderFetcher.new(ref, options).call
    end

    def get_orders(params, country_code: nil, retailer_id: nil, fields: '')
      Oms::OrderCollectionFetcher.new(params, country_code:, retailer_id:, fields:).call
    end

    def get_virtual_position(retailer, options, &block)
      Oms::VirtualPositionFetcher.new(retailer, options).call(&block)
    end

    def get_fulfilment(fulfilment_id, options)
      Oms::FulfilmentFetcher.new(fulfilment_id, options).call
    end

    # With GraphQL, we can get all entities in one call
    # Here we extract the entities from the response
    def get_entities(order:)
      order = FluentOmsSdk::Graphql::Queries.standardize(order)
      fulfilments = order[:fulfilments]
      fulfilment = fulfilments&.find { |f| CANCELLED_STATES.exclude?(f[:status]) }
      { order:, fulfilments:, customer: order[:customer], fulfilment: }
    end

    private

    def get_existing_customer(order)
      country_code, email = order.country_code, order.email

      client = FluentOmsSdk::Graphql::Client.new(country_code)
      client.get_customer(customer_ref(country_code, email))
    end

    def create_customer(order)
      customer = Customer.new(order.customer_info)
      res = Oms::CustomerCreator.new(customer).call
      res.data.create_customer.id
    end

    def update_customer(order, oms_customer)
      Oms::CustomerUpdater.new(order, oms_customer).call
    end

    def customer_ref(country_code, email)
      retailer = FluentOmsSdk::Retailer.by_country_code(country_code)
      "#{email}:#{retailer.id}"
    end
  end
end
