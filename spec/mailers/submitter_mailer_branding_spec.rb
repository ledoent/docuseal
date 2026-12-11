# frozen_string_literal: true

# Branded email header (ledoent/docuseal fork, shared/_mailer_brand_header).
RSpec.describe SubmitterMailer do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:) }
  let(:submission) { create(:submission, template:, created_by_user: author) }
  let(:submitter) do
    create(:submitter, submission:, uuid: template.submitters.first['uuid'], account:, email: 'robin@example.com')
  end

  def html_of(mail)
    (mail.html_part || mail).body.decoded
  end

  it 'puts the instance brand above the message and keeps the DocuSeal footer' do
    with_env('BRAND_NAME' => 'DuroPC', 'BRAND_LOGO_URL' => 'https://cdn.example.com/l.png',
             'BRAND_COLOR' => '#cc0d10') do
      html = html_of(described_class.invitation_email(submitter))

      expect(html).to include('border-top: 4px solid #cc0d10')
      expect(html).to include('<img src="https://cdn.example.com/l.png" alt="DuroPC"')
      expect(html).to include('DocuSeal')
    end
  end

  it 'adds nothing when no brand is configured' do
    with_env('BRAND_NAME' => nil, 'BRAND_LOGO_URL' => nil, 'BRAND_COLOR' => nil) do
      html = html_of(described_class.invitation_email(submitter))

      expect(html).not_to include('border-top: 4px solid')
    end
  end
end
