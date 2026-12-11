# frozen_string_literal: true

RSpec.describe Branding do
  let(:account) { create(:account) }

  it 'is off with no env and no account setting' do
    with_env('BRAND_NAME' => nil, 'BRAND_LOGO_URL' => nil, 'BRAND_COLOR' => nil) do
      expect(described_class.enabled?(account)).to be(false)
      expect(described_class.color).to be_nil
    end
  end

  it 'reads the instance brand from env' do
    with_env('BRAND_NAME' => 'DuroPC', 'BRAND_LOGO_URL' => 'https://cdn.example.com/l.png',
             'BRAND_COLOR' => '#cc0d10') do
      expect(described_class.name).to eq('DuroPC')
      expect(described_class.logo_url(account)).to eq('https://cdn.example.com/l.png')
      expect(described_class.color).to eq('#cc0d10')
    end
  end

  it 'prefers the account logo setting over env' do
    create(:account_config, account:, key: AccountConfig::COMPANY_LOGO_URL_KEY, value: 'https://a.example.com/x.svg')

    with_env('BRAND_LOGO_URL' => 'https://cdn.example.com/l.png') do
      expect(described_class.logo_url(account)).to eq('https://a.example.com/x.svg')
    end
  end

  it 'refuses a logo that is not an http(s) URL and a colour that is not #rrggbb' do
    with_env('BRAND_LOGO_URL' => 'javascript:alert(1)', 'BRAND_COLOR' => 'red;}body{') do
      expect(described_class.logo_url(account)).to be_nil
      expect(described_class.color).to be_nil
    end
  end
end
