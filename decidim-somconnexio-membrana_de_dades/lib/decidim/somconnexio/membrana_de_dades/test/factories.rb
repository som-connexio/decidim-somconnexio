# frozen_string_literal: true

require "decidim/core/test/factories"
require "decidim/forms/test/factories"
require "decidim/participatory_processes/test/factories"
require "decidim/surveys/test/factories"

FactoryBot.define do
  factory :company, class: "Decidim::Somconnexio::MembranaDeDades::Company" do
    transient do
      skip_injection { false }
    end
    association :organization
    sequence(:name) { |n| "#{Faker::Company.name} #{n}" }
    dpo_email { "dpo@example.com" }

    trait :pending do
      status { :pending }
    end

    trait :published do
      status { :published }
    end
  end

  factory :company_category, class: "Decidim::Somconnexio::MembranaDeDades::CompanyCategory" do
    association :organization
    sequence(:name) { |n| "#{Faker::Commerce.department} #{n}" }
  end

  factory :company_alias, class: "Decidim::Somconnexio::MembranaDeDades::CompanyAlias" do
    transient do
      skip_injection { false }
    end
    association :company
    organization { company.organization }
    normalized_name { generate_localized_word(:string, skip_injection:) }
  end
end
