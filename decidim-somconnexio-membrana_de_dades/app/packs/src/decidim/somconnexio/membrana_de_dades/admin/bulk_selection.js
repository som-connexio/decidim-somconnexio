export default function initBulkSelection({
  rowCheckboxSelector,
  counterSelector,
  checkAllSelector = ".js-check-all",
  bulkActionsButtonSelector = "#js-bulk-actions-button",
  bulkActionsDropdownSelector = "#js-bulk-actions-dropdown",
  onUpdate = () => {}
}) {
  const bulkActionsButton = document.querySelector(bulkActionsButtonSelector);
  const counter = document.querySelector(counterSelector);
  if (!bulkActionsButton || !counter) {
    return null;
  }

  const rowCheckboxes = document.querySelectorAll(rowCheckboxSelector);
  const checkAll = document.querySelector(checkAllSelector);
  const bulkActionsDropdown = document.querySelector(bulkActionsDropdownSelector);

  const selected = () => Array.from(rowCheckboxes).filter((checkbox) => checkbox.checked);

  const closeDropdown = () => {
    bulkActionsDropdown?.classList.remove("is-open");
    bulkActionsDropdown?.setAttribute("aria-hidden", "true");
  };

  const markRow = (checkbox) => {
    checkbox.closest("tr")?.classList.toggle("selected", checkbox.checked);
  };

  const update = () => {
    const selectedCheckboxes = selected();
    const count = selectedCheckboxes.length;

    counter.textContent = "";
    if (count > 0) {
      counter.textContent = count;
    }

    if (checkAll) {
      checkAll.checked = rowCheckboxes.length > 0 && count === rowCheckboxes.length;
    }

    bulkActionsButton.classList.toggle("hide", count === 0);
    if (count === 0) {
      closeDropdown();
    }

    onUpdate(selectedCheckboxes);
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

  return { selected, closeDropdown };
}
