import TomSelect from "tom-select/dist/cjs/tom-select.popular";

const CUSTOM_PREFIX = "custom:";

const normalize = (text) => text.trim().replace(/\s+/g, " ").toLowerCase();

const escape = (text) => {
  const element = document.createElement("span");
  element.textContent = text;
  return element.innerHTML;
};

const initCompanySelect = (select) => {
  if (select.tomselect) {
    return;
  }

  const collection = select.closest(".js-radio-button-collection");
  if (!collection) {
    return;
  }

  const entries = Array.from(collection.querySelectorAll(".js-collection-input")).map((wrapper) => ({
    wrapper,
    radio: wrapper.querySelector("input[type=radio]"),
    optionId: wrapper.querySelector("input[type=hidden]")?.value,
    customBody: wrapper.querySelector("input[type=text]")
  }));
  const freeTextEntry = entries.find((entry) => entry.customBody);
  const optionNames = Array.from(select.options).filter((option) => option.value).map((option) => normalize(option.text));
  const maxLength = parseInt(select.dataset.maxlength, 10);
  const createText = select.dataset.createText;

  const check = (selectedEntry) => {
    entries.forEach((entry) => {
      entry.radio.checked = entry === selectedEntry;
    });
    if (freeTextEntry && freeTextEntry !== selectedEntry) {
      freeTextEntry.customBody.value = "";
    }
    (selectedEntry || entries[0]).radio.dispatchEvent(new Event("change", { bubbles: true }));
  };

  const sync = (value) => {
    if (!value) {
      check(null);
    } else if (value.startsWith(CUSTOM_PREFIX)) {
      freeTextEntry.customBody.value = value.slice(CUSTOM_PREFIX.length);
      check(freeTextEntry);
    } else {
      check(entries.find((entry) => entry.optionId === value));
    }
  };

  const canCreate = (input) => {
    const name = normalize(input);

    return Boolean(freeTextEntry) &&
      name.length > 0 &&
      !(maxLength > 0 && input.trim().length > maxLength) &&
      !optionNames.includes(name);
  };

  const tomSelect = new TomSelect(select, {
    create: (input) => ({ value: `${CUSTOM_PREFIX}${input.trim()}`, text: input.trim() }),
    createFilter: canCreate,
    createOnBlur: true,
    persist: false,
    maxItems: 1,
    placeholder: select.dataset.placeholder,
    render: {
      "option_create": (data) => `<div class="create">${createText.replace("%{company}", escape(data.input))}</div>`,
      "no_results": null
    },
    onChange: sync
  });

  if (freeTextEntry?.radio.checked && freeTextEntry.customBody.value) {
    const text = freeTextEntry.customBody.value;
    tomSelect.addOption({ value: `${CUSTOM_PREFIX}${text}`, text });
    tomSelect.setValue(`${CUSTOM_PREFIX}${text}`, true);
  }

  entries.forEach((entry) => {
    entry.wrapper.hidden = true;
  });
};

document.addEventListener("turbo:load", () => {
  document.querySelectorAll("select.js-company-select").forEach(initCompanySelect);
});
