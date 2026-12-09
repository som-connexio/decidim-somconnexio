# frozen_string_literal: true

class DecidimMembranaDeDadesCreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :decidim_somconnexio_membrana_de_dades_companies do |t|
      t.references :decidim_organization,
                   null: false,
                   foreign_key: { to_table: :decidim_organizations },
                   index: { name: "index_membrana_de_dades_companies_on_organization_id" }
      t.references :decidim_forms_response_option,
                   foreign_key: { to_table: :decidim_forms_response_options },
                   index: { name: "index_membrana_de_dades_companies_on_response_option_id", unique: true }
      t.string :name
      t.string :dpo_email
      t.string :legal_name
      t.string :category
      t.string :status

      t.timestamps
    end
  end
end
