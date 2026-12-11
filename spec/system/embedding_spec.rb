# frozen_string_literal: true

# The completion message an embedding page listens for (submission_form/embed.js).
RSpec.describe 'Embedded signing form' do
  let(:account) { create(:account) }
  let(:author) { create(:user, account:) }
  let(:template) { create(:template, account:, author:, only_field_types: %w[text]) }
  let(:submission) { create(:submission, template:) }
  let(:submitter) { create(:submitter, submission:, uuid: template.submitters.first['uuid'], account:) }

  around do |example|
    with_env('EMBED_FRAME_ANCESTORS' => 'https://store.example.com') { example.run }
  end

  it 'posts docuseal:completed to the allowed origin instead of redirecting inside the frame' do
    submitter.update!(preferences: { 'completed_redirect_url' => 'https://store.example.com/done' })

    visit submit_form_path(slug: submitter.slug)

    # window.parent is [Replaceable]: stand in for the embedding page.
    page.execute_script(<<~JS)
      window.__messages = []
      window.parent = { postMessage: (data, origin) => window.__messages.push({ data, origin }) }
    JS

    fill_in 'First Name', with: 'Mary'
    find('#submit_form_button').click

    expect(page).to have_content('Form has been completed!')
    expect(page.evaluate_script('window.__messages')).to eq(
      [{ 'data' => { 'type' => 'docuseal:completed', 'slug' => submitter.slug },
         'origin' => 'https://store.example.com' }]
    )
    expect(page).to have_current_path(submit_form_path(slug: submitter.slug))
    expect(submitter.reload.completed_at).to be_present
  end
end
