# frozen_string_literal: true

module Orders
  class FulfilmentEtaUpdateService
    # event.data is a hash with the following keys:
    #   :entities
    def call(event)
      @entities = event.data.fetch(:entities)

      Publishers::FulfilmentEta.new(@entities).publish
    end
  end
end
