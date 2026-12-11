import TomSelect from "tom-select/dist/cjs/tom-select.popular";

document.addEventListener("turbo:load", () => {
  document.querySelectorAll(".js-company-category-select").forEach((select) => {
    if (select.tomselect) {
      return;
    }

    const createText = select.dataset.createText;
    const escape = (text) => {
      const element = document.createElement("span");
      element.textContent = text;
      return element.innerHTML;
    };

    new TomSelect(select, {
      plugins: ["dropdown_input"],
      create: true,
      maxItems: 1,
      allowEmptyOption: true,
      render: {
        "option_create": (data) => `<div class="create">${createText.replace("%{category}", escape(data.input))}</div>`,
        "no_results": null
      }
    });
  });
});
