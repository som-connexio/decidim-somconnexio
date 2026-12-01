# frozen_string_literal: true

require "rails_helper"
require "decidim/somconnexio_membrana_de_dades"

describe "SomconnexioMembranaDeDadesModule" do
  it "defines the SomconnexioMembranaDeDades module" do
    expect(Decidim::SomconnexioMembranaDeDades).to be_a(Module)
  end

  it "defines the SomconnexioMembranaDeDades::Engine class as a subclass of Rails::Engine" do
    expect(Decidim::SomconnexioMembranaDeDades::Engine < Rails::Engine).to be true
  end
end
