# frozen_string_literal: true

# Per-instance branding for the ledoent/docuseal fork: one image serves several
# deployments, so the brand comes from env (BRAND_NAME, BRAND_LOGO_URL,
# BRAND_COLOR); an account's own logo URL setting wins over BRAND_LOGO_URL.
# DocuSeal's attribution (shared/_powered_by) is never replaced: the licence's
# §7(b) term requires it in every interactive UI.
module Branding
  COLOR_REGEXP = /\A#\h{6}\z/
  URL_REGEXP = %r{\Ahttps?://\S+\z}i

  module_function

  def enabled?(account = nil)
    logo_url(account).present? || name(account).present?
  end

  def name(_account = nil)
    ENV['BRAND_NAME'].to_s.strip.presence
  end

  def logo_url(account = nil)
    url = account_logo_url(account).presence || ENV['BRAND_LOGO_URL'].to_s.strip.presence

    url if url&.match?(URL_REGEXP)
  end

  def color
    value = ENV['BRAND_COLOR'].to_s.strip

    value if value.match?(COLOR_REGEXP)
  end

  def account_logo_url(account)
    return if account.nil?

    account.account_configs.find_by(key: AccountConfig::COMPANY_LOGO_URL_KEY)&.value.to_s.strip
  end
end
