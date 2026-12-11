document.addEventListener("decidim:loaded", () => {
  document.querySelectorAll('button[data-action="consolidate-companies"]').forEach((button) => {
    const url = button.dataset.consolidateUrl;
    const drawer = window.Decidim.currentDialogs[button.dataset.consolidateDialog];
    if (!url || !drawer) {
      return;
    }

    const container = drawer.dialog.querySelector("#consolidate-companies-actions");

    const toggleNewCompanyFields = (select) => {
      const fields = container.querySelector(".js-new-company-fields");
      fields?.classList.toggle("hidden", select.value !== "");
    };

    const activateDrawerForm = () => {
      const form = container.querySelector("#form-consolidate-companies");
      if (!form) {
        return;
      }

      const target = form.querySelector(".js-consolidation-target");
      if (target) {
        toggleNewCompanyFields(target);
        target.addEventListener("change", () => toggleNewCompanyFields(target));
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
      const selected = Array.from(document.querySelectorAll(".table-list .js-check-all-company:checked")).map((checkbox) => checkbox.value);
      const queryParams = [...new Set(selected)].map((id) => `company_ids[]=${encodeURIComponent(id)}`).join("&");

      fetchForm(`${url}?${queryParams}`);
      drawer.open();
    });
  });
});
