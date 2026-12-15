# frozen_string_literal: true

namespace :decidim_somconnexio_membrana_de_dades do
  desc "Register the published and pending companies from the company question"
  task sync_companies: :environment do
    if Decidim::Somconnexio::MembranaDeDades.company_question_id.blank?
      puts "Company question not configured. Set MEMBRANA_DE_DADES_COMPANY_QUESTION_ID."
      next
    end

    Decidim::Organization.find_each do |organization|
      result = Decidim::Somconnexio::MembranaDeDades::SyncCompaniesJob.perform_now(organization)
      next unless result.has_key?(:ok)

      puts "Organization #{organization.id}: created #{result[:ok].size} companies."
    end
  end

  desc "Register the default company categories in every organization"
  task register_default_company_categories: :environment do
    Decidim::Organization.find_each do |organization|
      Decidim::Somconnexio::MembranaDeDades::RegisterDefaultCompanyCategories.call(organization) do
        on(:ok) { |categories| puts "Organization #{organization.id}: created #{categories.size} company categories." }
      end
    end
  end
end
