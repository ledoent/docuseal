# frozen_string_literal: true

# Iframe embedding of the signing form (ledoent/docuseal fork, lib/embedding.rb).
RSpec.describe 'Embedding' do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:, only_field_types: %w[text]) }
  let(:submission) { create(:submission, template:) }
  let(:submitter) { create(:submitter, submission:, uuid: template.submitters.first['uuid'], account:) }

  it 'keeps X-Frame-Options and adds no frame-ancestors when unset' do
    with_env('EMBED_FRAME_ANCESTORS' => nil) do
      get submit_form_path(slug: submitter.slug)

      expect(response.headers['X-Frame-Options']).to eq('SAMEORIGIN')
      expect(response.headers['Content-Security-Policy']).not_to include('frame-ancestors')
      expect(response.body).not_to include('docuseal-embed-origins')
    end
  end

  it 'swaps X-Frame-Options for a frame-ancestors allowlist, dropping malformed origins' do
    with_env('EMBED_FRAME_ANCESTORS' => 'https://store.example.com javascript:x https://staging.example.com:8443') do
      get submit_form_path(slug: submitter.slug)

      expect(response.headers['X-Frame-Options']).to be_nil
      expect(response.headers['Content-Security-Policy'])
        .to include("frame-ancestors 'self' https://store.example.com https://staging.example.com:8443")
      expect(response.headers['Content-Security-Policy']).to include("script-src 'self'")
      expect(response.body).to include(
        '<meta name="docuseal-embed-origins" content="https://store.example.com https://staging.example.com:8443">'
      )
    end
  end

  it 'never drops X-Frame-Options without a frame-ancestors policy, even where the page CSP is skipped' do
    with_env('EMBED_FRAME_ANCESTORS' => 'https://store.example.com') do
      get submit_form_path(slug: submitter.slug), headers: { 'X-Turbo-Request-Id' => '1' }

      expect(response.headers['X-Frame-Options']).to be_nil
      expect(response.headers['Content-Security-Policy']).to include("frame-ancestors 'self' https://store.example.com")
    end
  end

  it 'leaves other pages unframeable' do
    with_env('EMBED_FRAME_ANCESTORS' => 'https://store.example.com') do
      get new_user_session_path

      expect(response.headers['X-Frame-Options']).to eq('SAMEORIGIN')
    end
  end
end
