# frozen_string_literal: true

namespace :decidim_somconnexio_membrana_de_dades do
  desc "Register pending companies from the existing free text responses to the company question"
  task register_pending_companies: :environment do
    question_id = Decidim::Somconnexio::MembranaDeDades.company_question_id
    question = Decidim::Forms::Question.find_by(id: question_id) if question_id.present?

    if question.blank?
      puts "Company question not found. Set MEMBRANA_DE_DADES_COMPANY_QUESTION_ID."
      next
    end

    session_tokens = question.responses
                             .joins(choices: :response_option)
                             .where(decidim_forms_response_options: { free_text: true })
                             .where.not(session_token: [nil, ""])
                             .distinct
                             .pluck(:session_token)

    puts "Processing #{session_tokens.size} responses to question #{question.id}..."

    created = 0

    session_tokens.each do |session_token|
      Decidim::Somconnexio::MembranaDeDades::RegisterPendingCompany.call(question.questionnaire, session_token) do
        on(:ok) { |companies| created += companies.size }
      end
    end

    puts "Done. Created #{created} pending companies."
  end

  desc "Register published companies from the response options of the company question"
  task register_published_companies: :environment do
    question_id = Decidim::Somconnexio::MembranaDeDades.company_question_id
    question = Decidim::Forms::Question.find_by(id: question_id) if question_id.present?

    if question.blank?
      puts "Company question not found. Set MEMBRANA_DE_DADES_COMPANY_QUESTION_ID."
      next
    end

    puts "Processing the response options of question #{question.id}..."

    Decidim::Somconnexio::MembranaDeDades::RegisterPublishedCompanies.call(question) do
      on(:ok) { |companies| puts "Done. Created #{companies.size} published companies." }
      on(:invalid) { puts "The organization of question #{question.id} was not found." }
    end
  end
end
