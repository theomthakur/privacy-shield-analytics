require "openssl"

module PrivacyAnalytics
  class Tokenization
    class << self
      def subject_token(identity_type:, identity_value:)
        material = "#{identity_type}:#{identity_value}".downcase.strip
        hmac_sha256(material)
      end

      def value_hash(value)
        hmac_sha256(value.to_s.downcase.strip)
      end

      private

      def hmac_sha256(data)
        secret = analytics_secret
        raise "Missing analytics_hmac_key" if secret.blank?

        OpenSSL::HMAC.hexdigest("SHA256", secret, data)
      end

      def analytics_secret
        credentials_key = Rails.application.credentials.analytics_hmac_key
        env_key = ENV["ANALYTICS_HMAC_KEY"]

        return credentials_key if credentials_key.present?
        return env_key if env_key.present?

        return "development-only-insecure-analytics-key" unless Rails.env.production?

        nil
      end
    end
  end
end
