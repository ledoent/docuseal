# frozen_string_literal: true

# AGPL §13 source offer next to the attribution (ledoent/docuseal fork, lib/fork_source.rb).
RSpec.describe 'Fork source link' do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:, only_field_types: %w[text]) }
  let(:submission) { create(:submission, template:) }
  let(:submitter) { create(:submitter, submission:, uuid: template.submitters.first['uuid'], account:) }

  it 'links the signing page to the tag the image was built from, beside the DocuSeal attribution' do
    allow(Docuseal).to receive(:version).and_return('3.4.2-meas.1')

    get submit_form_path(slug: submitter.slug)

    expect(response.body).to include('href="https://github.com/ledoent/docuseal/tree/3.4.2-meas.1"')
    expect(response.body).to include('href="https://www.docuseal.com/start"')
  end

  it 'links to the fork itself for an untagged build' do
    allow(Docuseal).to receive(:version).and_return('3.4.2')

    expect(ForkSource.url).to eq('https://github.com/ledoent/docuseal')
  end
end
