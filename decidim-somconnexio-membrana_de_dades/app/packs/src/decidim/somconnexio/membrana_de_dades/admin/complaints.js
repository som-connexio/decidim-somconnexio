import initBulkSelection from "src/decidim/somconnexio/membrana_de_dades/admin/bulk_selection";

const ROW_CHECKBOX_SELECTOR = ".table-list .js-check-all-call";

document.addEventListener("turbo:load", () => {
  initBulkSelection({
    rowCheckboxSelector: ROW_CHECKBOX_SELECTOR,
    counterSelector: "#js-selected-calls-count"
  });
});

document.addEventListener("decidim:loaded", () => {
  document.querySelectorAll('button[data-action="generate-complaints"]').forEach((button) => {
    const url = button.dataset.generateUrl;
    const drawer = window.Decidim.currentDialogs[button.dataset.generateDialog];
    if (!url || !drawer) {
      return;
    }

    const container = drawer.dialog.querySelector("#generate-complaints-actions");

    const activateDrawerForm = () => {
      const form = container.querySelector("#form-generate-complaints");
      if (!form) {
        return;
      }

      form.addEventListener("ajax:success", (event) => {
        const response = event.detail[0];
        window.location.href = response.redirect_url;
      });

      form.addEventListener("ajax:error", (event) => {
        const response = event.detail[2];
        container.innerHTML = response.responseText;
        activateDrawerForm();
      });
    };

    const fetchForm = (urlToFetch) => {
      container.innerHTML = "";
      container.classList.add("spinner-container");
      fetch(urlToFetch).then((response) => response.text()).then((html) => {
        container.innerHTML = html;
        container.classList.remove("spinner-container");
        activateDrawerForm();
      });
    };

    button.addEventListener("click", () => {
      const selected = Array.from(document.querySelectorAll(`${ROW_CHECKBOX_SELECTOR}:checked`)).map((checkbox) => checkbox.value);
      const queryParams = [...new Set(selected)].map((id) => `response_ids[]=${encodeURIComponent(id)}`).join("&");

      fetchForm(`${url}?${queryParams}`);
      drawer.open();
    });
  });
});
