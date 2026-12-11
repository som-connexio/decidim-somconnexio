# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe SyncCompaniesJob do
    let(:organization) { create(:organization) }

    it "is enqueued in the default queue" do
      expect { described_class.perform_later(organization) }.to have_enqueued_job(described_class).with(organization).on_queue("default")
    end

    it "synchronizes the companies of the organization" do
      allow(SyncCompanies).to receive(:call).with(organization).and_return(ok: [])

      expect(described_class.perform_now(organization)).to eq(ok: [])
      expect(SyncCompanies).to have_received(:call).with(organization)
    end
  end
end
