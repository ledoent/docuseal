# frozen_string_literal: true

# Replaces X-Frame-Options with a frame-ancestors allowlist (lib/embedding.rb).
# The header is only dropped together with a CSP that names the ancestors, so a
# response never becomes frameable by anyone.
module EmbeddableForm
  extend ActiveSupport::Concern

  included do
    after_action :allow_embedding, if: -> { Embedding.enabled? }
  end

  private

  def allow_embedding
    policy = request.content_security_policy&.clone || ActionDispatch::ContentSecurityPolicy.new
    policy.frame_ancestors(:self, *Embedding.frame_ancestors)
    request.content_security_policy = policy

    response.headers.delete('X-Frame-Options')
  end
end
