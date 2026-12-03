# frozen_string_literal: true

require "decidim/core/test/factories"

FactoryBot.define do
  factory :company, class: "Decidim::Somconnexio::MembranaDeDades::Company" do
    transient do
      skip_injection { false }
    end
    association :organization
    name { generate_localized_word(:string, skip_injection:) }
    dpo_email { "dpo@example.com" }
  end

  factory :company_alias, class: "Decidim::Somconnexio::MembranaDeDades::CompanyAlias" do
    transient do
      skip_injection { false }
    end
    association :company
    normalized_name { generate_localized_word(:string, skip_injection:) }
  end
end
