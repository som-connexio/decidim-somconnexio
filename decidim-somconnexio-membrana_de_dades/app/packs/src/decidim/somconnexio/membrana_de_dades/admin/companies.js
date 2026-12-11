document.addEventListener("turbo:load", () => {
  const rowCheckboxes = document.querySelectorAll(".table-list .js-check-all-company");
  const bulkActionsButton = document.getElementById("js-bulk-actions-button");
  if (!bulkActionsButton) {
    return;
  }

  const checkAll = document.querySelector(".js-check-all");
  const counter = document.getElementById("js-selected-companies-count");
  const bulkActionsDropdown = document.getElementById("js-bulk-actions-dropdown");

  const selectedCount = () => document.querySelectorAll(".table-list .js-check-all-company:checked").length;

  const closeDropdown = () => {
    bulkActionsDropdown?.classList.remove("is-open");
    bulkActionsDropdown?.setAttribute("aria-hidden", "true");
  };

  const markRow = (checkbox) => {
    checkbox.closest("tr")?.classList.toggle("selected", checkbox.checked);
  };

  const update = () => {
    const count = selectedCount();

    if (counter) {
      counter.textContent = "";
      if (count > 0) {
        counter.textContent = count;
      }
    }

    if (checkAll) {
      checkAll.checked = rowCheckboxes.length > 0 && count === rowCheckboxes.length;
    }

    bulkActionsButton.classList.toggle("hide", count === 0);
    if (count === 0) {
      closeDropdown();
    }
  };

  checkAll?.addEventListener("change", () => {
    rowCheckboxes.forEach((checkbox) => {
      checkbox.checked = checkAll.checked;
      markRow(checkbox);
    });
    update();
  });

  rowCheckboxes.forEach((checkbox) => {
    checkbox.addEventListener("change", () => {
      markRow(checkbox);
      update();
    });
  });

  bulkActionsDropdown?.querySelectorAll("button[data-action]").forEach((button) => {
    button.addEventListener("click", closeDropdown);
  });

  update();
});
