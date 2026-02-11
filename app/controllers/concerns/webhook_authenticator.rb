# frozen_string_literal: true

module WebhookAuthenticator
  class << self
    def verify(headers, payload)
      auth_method, signature = get_method_and_signature(headers)
      return false unless auth_method

      authenticator.send auth_method, Base64.decode64(signature), payload
    end

    private

    def get_method_and_signature(headers)
      if (signature = headers['fluent-signature'])
        auth_method = :verify_sha512
      elsif (signature = headers['flex.signature'])
        auth_method = :verify_md5
      end

      [auth_method, signature]
    end

    def authenticator
      @authenticator ||= FluentOmsSdk::Webhook::Authenticator.new(public_key)
    end

    def public_key
      OpenSSL::PKey::RSA.new(Base64.decode64(ENV['FLUENT_OMS_WEBHOOK_KEY']))
    end
  end
end
