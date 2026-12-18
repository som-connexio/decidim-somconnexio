import initBulkSelection from "src/decidim/somconnexio/membrana_de_dades/admin/bulk_selection";

document.addEventListener("turbo:load", () => {
  initBulkSelection({
    rowCheckboxSelector: ".table-list .js-check-all-company",
    counterSelector: "#js-selected-companies-count"
  });
});
