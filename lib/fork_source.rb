# frozen_string_literal: true

# AGPL-3.0 §13: people using this modified DocuSeal over a network are offered
# its source. Links to the exact tag the image was built from (ledoent-build.yml
# writes it to .version), or to the fork itself for an untagged build.
module ForkSource
  REPO_URL = 'https://github.com/ledoent/docuseal'
  TAG_REGEXP = /\A\d+\.\d+\.\d+-meas\.\d+\z/

  module_function

  def url
    version = Docuseal.version.to_s

    version.match?(TAG_REGEXP) ? "#{REPO_URL}/tree/#{version}" : REPO_URL
  end
end
