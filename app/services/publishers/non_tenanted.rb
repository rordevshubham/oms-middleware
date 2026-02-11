# frozen_string_literal: true

module Publishers
  class NonTenanted < Base
    def routing_key(key_stem)
      @routing_key ||= key_stem
    end
  end
end
