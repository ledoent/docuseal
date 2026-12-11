# frozen_string_literal: true

# Formulas and conditions in the builder (ledoent/docuseal fork, application.js).
RSpec.describe 'Template Builder formulas and conditions' do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:, only_field_types: %w[text number]) }

  before do
    sign_in(author)
    visit edit_template_path(template)
  end

  def open_field_menu(type, item)
    dropdown = find(".list-field-#{type} .field-settings-dropdown", match: :first)
    dropdown.hover
    dropdown.find('label').click
    dropdown.find(".field-settings-#{item} label").click
  end

  def field_named(name)
    template.reload.fields.find { |f| f['name'] == name }
  end

  it 'saves a formula without the Pro gate' do
    open_field_menu('number', 'formula')

    expect(page).not_to have_content('Available in Pro')

    within('.modal-box') do
      find('textarea.base-textarea').set('{{First Name}}')
      find('.modal-save-button').click
    end

    expect(page).not_to have_content('Available only in Pro')
    page.driver.wait_for_network_idle

    expect(field_named('House number').dig('preferences', 'formula')).to be_present
  end

  it 'saves a condition without the Pro gate' do
    open_field_menu('number', 'condition')

    expect(page).not_to have_content('Available in Pro')

    form = find('select', match: :first).find(:xpath, './ancestor::form')
    form.find('select', match: :first).find('option', text: 'First Name').select_option
    within(form) { click_button 'Save' }

    expect(page).not_to have_content('Available only in Pro')
    page.driver.wait_for_network_idle

    expect(field_named('House number')['conditions']).to be_present
  end
end
