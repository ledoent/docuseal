# frozen_string_literal: true

# Lets named origins frame the signing form (ledoent/docuseal fork). CE serves an
# "Upgrade to Pro" stub at /js/form.js, so an embedding site iframes /s/<slug>
# instead. EMBED_FRAME_ANCESTORS is a space-separated list of origins; it must be
# same-site with this host, or the browser withholds the session cookie and the
# form's CSRF check fails.
module Embedding
  ORIGIN_REGEXP = %r{\Ahttps?://[a-z0-9.-]+(?::\d+)?\z}i

  module_function

  def frame_ancestors
    ENV['EMBED_FRAME_ANCESTORS'].to_s.split.grep(ORIGIN_REGEXP)
  end

  def enabled?
    frame_ancestors.any?
  end
end
