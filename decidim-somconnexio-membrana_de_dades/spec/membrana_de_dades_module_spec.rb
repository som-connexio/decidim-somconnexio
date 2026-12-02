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
end
