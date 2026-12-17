# frozen_string_literal: true

require "rails_helper"

describe "UserRespondsCompanyQuestion", :js do
  let(:organization) { create(:organization) }
  let(:user) { create(:user, :confirmed, organization:) }
  let(:participatory_process) { create(:participatory_process, :with_steps, organization:) }
  let(:component) { create(:surveys_component, :published, participatory_space: participatory_process) }
  let(:questionnaire) { create(:questionnaire) }
  let!(:survey) { create(:survey, :published, :allow_responses, allow_unregistered: false, component:, questionnaire:) }
  let!(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option, position: 0) }
  let!(:vodafone_option) { create(:response_option, question:, body: { en: "Vodafone" }) }
  let!(:other_option) { create(:response_option, :free_text_enabled, question:, body: { en: "Other" }) }

  before do
    allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(question.id)
    switch_to_host(organization.host)
    login_as user, scope: :user
    visit Decidim::EngineRouter.main_proxy(component).survey_path(survey)
    find_by_id("questionnaire_responses_0_company_select-ts-control").click
  end

  def submit_and_find_choice
    check "questionnaire_tos_agreement"
    accept_confirm { click_on "Submit" }
    expect(page).to have_content("Survey successfully responded.")
    questionnaire.responses.find_by(question:).choices.first
  end

  it "saves an existing company" do
    find(".ts-dropdown .option", text: "Vodafone").click

    expect(submit_and_find_choice.response_option).to eq(vodafone_option)
  end

  it "saves a typed company as other" do
    find_by_id("questionnaire_responses_0_company_select-ts-control").send_keys("Verisure")
    find(".ts-dropdown .create").click

    choice = submit_and_find_choice
    expect(choice.response_option).to eq(other_option)
    expect(choice.custom_body).to eq("Verisure")
  end
end
