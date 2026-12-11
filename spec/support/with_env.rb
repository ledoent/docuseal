# frozen_string_literal: true

# Sets ENV for one example and restores it (ledoent/docuseal fork specs).
module WithEnv
  def with_env(vars)
    saved = vars.keys.index_with { |k| ENV.fetch(k, nil) }
    vars.each { |k, v| ENV[k] = v }
    yield
  ensure
    saved&.each { |k, v| ENV[k] = v }
  end
end

RSpec.configure { |config| config.include WithEnv }
