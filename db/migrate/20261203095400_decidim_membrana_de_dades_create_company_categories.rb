# frozen_string_literal: true

class DecidimMembranaDeDadesCreateCompanyCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :decidim_somconnexio_membrana_de_dades_company_categories do |t|
      t.references :decidim_organization,
                   null: false,
                   foreign_key: { to_table: :decidim_organizations },
                   index: false
      t.string :name, null: false

      t.timestamps
    end

    add_index :decidim_somconnexio_membrana_de_dades_company_categories,
              [:decidim_organization_id, :name],
              unique: true,
              name: "index_membrana_de_dades_company_categories_on_org_and_name"
  end
end
