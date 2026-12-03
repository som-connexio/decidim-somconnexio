# frozen_string_literal: true

require "rails_helper"
require "decidim/somconnexio/membrana_de_dades"

describe "MembranaDeDadesModule" do
  it "defines the Somconnexio::MembranaDeDades module" do
    expect(Decidim::Somconnexio::MembranaDeDades).to be_a(Module)
  end

  it "defines the Somconnexio::MembranaDeDades::Engine class as a subclass of Rails::Engine" do
    expect(Decidim::Somconnexio::MembranaDeDades::Engine < Rails::Engine).to be true
  end

  it "defines the Somconnexio::MembranaDeDades::AdminEngine class as a subclass of Rails::Engine" do
    expect(Decidim::Somconnexio::MembranaDeDades::AdminEngine < Rails::Engine).to be true
  end

  describe ".company_question_id" do
    around do |example|
      original = Decidim::Somconnexio::MembranaDeDades.company_question_id
      example.run
      Decidim::Somconnexio::MembranaDeDades.company_question_id = original
    end

    it "can be configured" do
      Decidim::Somconnexio::MembranaDeDades.configure { |config| config.company_question_id = 42 }

      expect(Decidim::Somconnexio::MembranaDeDades.company_question_id).to eq(42)
      expect(Decidim::Somconnexio::MembranaDeDades.config[:company_question_id]).to eq(42)
    end
  end
end
