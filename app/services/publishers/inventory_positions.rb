# frozen_string_literal: true

module Publishers
  class InventoryPositions
    attr_accessor :inventory_positions

    TOPIC = ENV['KAFKA_INVENTORY_POSITION_TOPIC']

    def initialize(inventory_positions)
      @inventory_positions = inventory_positions
    end

    def publish
      service = RubyKafkaPublisher::Service.new(
        records: inventory_positions,
        topic: TOPIC,
        record_mapper: KafkaMessage::InventoryPosition.new
      )

      service.publish_all
    end
  end
end
