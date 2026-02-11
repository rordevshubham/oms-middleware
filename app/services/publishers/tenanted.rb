# frozen_string_literal: true

module Publishers
  class Tenanted < Base
    def routing_key(key_stem)
      @routing_key ||= "#{request_tenant(routing_country_code)}.#{key_stem}"
    end

    private

    def routing_country_code
      options[:routing_country_code]
    end
  end
end
