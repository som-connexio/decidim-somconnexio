import initBulkSelection from "src/decidim/somconnexio/membrana_de_dades/admin/bulk_selection";

document.addEventListener("turbo:load", () => {
  const formWrapper = document.getElementById("js-generate-complaints-actions");
  if (!formWrapper) {
    return;
  }

  const otherActions = document.getElementById("js-other-actions-wrapper");
  const numberOfCalls = document.getElementById("js-form-generate-complaints-number");
  const formCheckboxes = formWrapper.querySelectorAll(".js-check-all-call-form");

  const toggleForm = (visible) => {
    formWrapper.classList.toggle("hide", !visible);
    otherActions?.classList.toggle("hide", visible);
  };

  const syncForm = (selected) => {
    const ids = new Set(selected.map((checkbox) => checkbox.value));
    formCheckboxes.forEach((checkbox) => {
      checkbox.checked = ids.has(checkbox.value);
    });

    if (numberOfCalls) {
      numberOfCalls.textContent = selected.length;
    }

    if (selected.length === 0) {
      toggleForm(false);
    }
  };

  initBulkSelection({
    rowCheckboxSelector: ".table-list .js-check-all-call",
    counterSelector: "#js-selected-calls-count",
    onUpdate: syncForm
  });

  document.querySelector('#js-bulk-actions-dropdown button[data-action="generate-complaints"]')?.addEventListener("click", () => toggleForm(true));
  document.getElementById("js-cancel-generate-complaints")?.addEventListener("click", () => toggleForm(false));
});
