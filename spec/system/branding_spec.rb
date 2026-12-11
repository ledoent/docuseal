# frozen_string_literal: true

# Per-instance branding (ledoent/docuseal fork, lib/branding.rb).
RSpec.describe 'Branding' do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:, except_field_types: %w[phone payment stamp]) }
  let(:submission) { create(:submission, template:) }
  let(:submitter) do
    create(:submitter, submission:, uuid: template.submitters.first['uuid'], account:, email: 'robin@example.com')
  end

  around do |example|
    with_env('BRAND_NAME' => 'DuroPC', 'BRAND_LOGO_URL' => nil, 'BRAND_COLOR' => '#cc0d10') { example.run }
  end

  it 'shows the instance brand on the signing form and keeps the DocuSeal attribution' do
    visit submit_form_path(slug: submitter.slug)

    expect(page).to have_css('span[style="color: #cc0d10"]', text: 'DuroPC')
    expect(page).to have_link('DocuSeal', href: %r{\Ahttps://www\.docuseal\.com})
  end

  it 'shows the logo from the account setting' do
    create(:account_config, account:, key: AccountConfig::COMPANY_LOGO_URL_KEY, value: 'https://a.example.com/x.svg')

    visit submit_form_path(slug: submitter.slug)

    expect(page).to have_css('img[src="https://a.example.com/x.svg"][alt="DuroPC"]')
    expect(page).to have_link('DocuSeal')
  end

  it 'falls back to the DocuSeal logo when nothing is configured' do
    with_env('BRAND_NAME' => nil) do
      visit submit_form_path(slug: submitter.slug)

      expect(page).not_to have_content('DuroPC')
      expect(page).to have_link('DocuSeal')
    end
  end

  it 'saves the logo URL from personalization settings', :js do
    sign_in(author)
    visit settings_personalization_path

    field = find_field('Your company logo')
    field.fill_in(with: 'https://a.example.com/logo.png')
    within(field.find(:xpath, './ancestor::form')) { click_button 'Save' }

    expect(page).to have_css('img[src="https://a.example.com/logo.png"]')
    expect(AccountConfig.find_by(account:, key: AccountConfig::COMPANY_LOGO_URL_KEY).value)
      .to eq('https://a.example.com/logo.png')
  end
end
