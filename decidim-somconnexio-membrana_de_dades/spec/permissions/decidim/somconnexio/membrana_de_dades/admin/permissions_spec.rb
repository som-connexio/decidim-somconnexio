# frozen_string_literal: true

require "rails_helper"
require "decidim/somconnexio/membrana_de_dades"

describe Decidim::Somconnexio::MembranaDeDades::Admin::Permissions do
  subject { described_class.new(user, permission_action, context).permissions.allowed? }

  let(:organization) { create(:organization) }
  let(:user) { create(:user, :admin, :confirmed, organization:) }
  let(:scope) { :admin }
  let(:action_name) { :read }
  let(:action_subject) { :company }
  let(:permission_action) { Decidim::PermissionAction.new(scope:, action: action_name, subject: action_subject) }
  let(:context) { {} }

  [:read, :consolidate, :sync].each do |action|
    context "when an admin wants to #{action} companies" do
      let(:action_name) { action }

      it { is_expected.to be true }
    end
  end

  context "when an admin wants to update a company" do
    let(:action_name) { :update }
    let(:context) { { company: } }

    context "and the company is published" do
      let(:company) { create(:company, :published, organization:) }

      it { is_expected.to be true }
    end

    context "and the company is pending" do
      let(:company) { create(:company, :pending, organization:) }

      it_behaves_like "permission is not set"
    end

    context "and there is no company" do
      let(:company) { nil }

      it_behaves_like "permission is not set"
    end
  end

  context "when the action is not allowed" do
    let(:action_name) { :destroy }

    it_behaves_like "permission is not set"
  end

  context "when the user is not an admin" do
    let(:user) { create(:user, :confirmed, organization:) }

    it_behaves_like "permission is not set"
  end

  context "when there is no user" do
    let(:user) { nil }

    it_behaves_like "permission is not set"
  end

  context "when the scope is not admin" do
    let(:scope) { :public }

    it_behaves_like "permission is not set"
  end

  context "when the subject is not a company" do
    let(:action_subject) { :organization }

    it_behaves_like "permission is not set"
  end
end
