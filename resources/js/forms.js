/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/
const isFieldElement = (element) => element instanceof HTMLInputElement || element instanceof HTMLSelectElement || element instanceof HTMLTextAreaElement;
function hygguileStep(button, delta) {
  const group = button.closest(".hg-stepper");
  const input = group?.querySelector("input");
  if (!input) return;
  const step = Number(input.getAttribute("step")) || 1;
  const min = input.min === "" ? -Infinity : Number(input.min);
  const max = input.max === "" ? Infinity : Number(input.max);
  const current = input.value === "" ? 0 : Number(input.value);
  const next = Math.min(max, Math.max(min, current + delta * step));
  input.value = String(next);
  input.dispatchEvent(new Event("input", { bubbles: true }));
  input.dispatchEvent(new Event("change", { bubbles: true }));
}
function hygguileTogglePassword(button) {
  const field = button.parentElement?.querySelector("input");
  if (!field) return;
  const revealed = field.type === "text";
  field.type = revealed ? "password" : "text";
  button.setAttribute("aria-pressed", revealed ? "false" : "true");
  button.setAttribute("aria-label", revealed ? "Show password" : "Hide password");
  button.textContent = revealed ? "Show" : "Hide";
  field.focus();
}
function hygguileSliderValue(input) {
  const group = input.closest(".hg-slider");
  const output = group?.querySelector("output");
  if (!output) return;
  const suffix = (output.textContent || "").replace(/^-?[0-9.]+/, "");
  output.textContent = String(input.value) + suffix;
}
function hygguileCountField(field) {
  const id = field.id;
  if (!id) return;
  const counter = document.querySelector(`[data-hg-counter-for="${id}"]`);
  if (!counter) return;
  const used = counter.querySelector("[data-hg-counter-used]");
  const limit = Number(field.getAttribute("maxlength")) || 0;
  const length = field.value.length;
  if (used) used.textContent = String(length);
  counter.setAttribute("data-hg-counter-over", limit > 0 && length > limit ? "true" : "false");
}
const hygguileErrorBase = (field) => field instanceof HTMLInputElement && field.type === "radio" ? field.name : field.id;
function hygguileErrorSlot(field, create) {
  const base = hygguileErrorBase(field);
  if (!base) return null;
  const id = `${base}-error`;
  let slot = document.getElementById(id);
  if (slot || !create) return slot;
  const shell = field.closest(".hg-field") || field.parentElement;
  if (!shell) return null;
  slot = document.createElement("p");
  slot.id = id;
  slot.className = "hg-error-message";
  slot.setAttribute("role", "alert");
  shell.appendChild(slot);
  const described = (field.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean);
  if (!described.includes(id)) {
    field.setAttribute("aria-describedby", described.concat(id).join(" "));
  }
  return slot;
}
function hygguileShowError(field, message) {
  const shell = field.closest(".hg-field");
  field.setAttribute("aria-invalid", "true");
  const slot = hygguileErrorSlot(field, true);
  if (!slot) return;
  slot.textContent = message;
  slot.hidden = false;
  field.setAttribute("aria-errormessage", slot.id);
  if (shell) {
    shell.classList.add("hg-field-invalid");
    shell.classList.remove("hg-field-valid");
  }
}
function hygguileClearError(field) {
  const slot = hygguileErrorSlot(field, false);
  field.removeAttribute("aria-invalid");
  field.removeAttribute("aria-errormessage");
  if (slot) {
    slot.textContent = "";
    slot.hidden = true;
  }
  const shell = field.closest(".hg-field");
  if (shell) shell.classList.remove("hg-field-invalid");
}
function hygguileValidateField(field) {
  if (!field.willValidate || field.disabled) return true;
  if (field.checkValidity()) {
    hygguileClearError(field);
    return true;
  }
  hygguileShowError(field, field.validationMessage);
  return false;
}
function hygguileValidateForm(form) {
  const fields = Array.from(form.elements).filter(isFieldElement).filter((field) => field.willValidate && !field.disabled);
  return fields.filter((field) => !hygguileValidateField(field));
}
document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("[data-hg-dropzone]").forEach((zone) => {
    const input = zone.parentElement?.querySelector("[data-hg-file-input]");
    if (!input) return;
    const list = zone.querySelector("[data-hg-file-list]");
    const show = () => {
      if (!list) return;
      const names = Array.from(input.files || []).map((file) => file.name);
      list.textContent = names.length ? names.join(", ") : "";
    };
    input.addEventListener("change", show);
    ["dragenter", "dragover"].forEach((name) => {
      zone.addEventListener(name, (event) => {
        event.preventDefault();
        zone.classList.add("hg-dropzone-active");
      });
    });
    ["dragleave", "drop"].forEach((name) => {
      zone.addEventListener(name, (event) => {
        event.preventDefault();
        zone.classList.remove("hg-dropzone-active");
      });
    });
    zone.addEventListener("drop", (event) => {
      if (!event.dataTransfer || !event.dataTransfer.files.length) return;
      const transfer = new DataTransfer();
      Array.from(event.dataTransfer.files).forEach((file) => transfer.items.add(file));
      input.files = transfer.files;
      input.dispatchEvent(new Event("change", { bubbles: true }));
      show();
    });
  });
  document.querySelectorAll(".hg-counter").forEach((counter) => {
    const id = counter.getAttribute("data-hg-counter-for");
    const field = id ? document.getElementById(id) : null;
    if (field && isFieldElement(field)) hygguileCountField(field);
  });
  document.querySelectorAll("textarea[maxlength], input[maxlength]").forEach((field) => {
    field.addEventListener("input", () => hygguileCountField(field));
  });
  document.querySelectorAll("form[data-hg-validate]").forEach((form) => {
    form.setAttribute("novalidate", "");
    form.addEventListener("submit", (event) => {
      const invalid = hygguileValidateForm(form);
      if (!invalid.length) return;
      event.preventDefault();
      invalid[0].focus();
    });
    form.addEventListener("input", (event) => {
      const field = event.target;
      if (!(field instanceof Element) || !isFieldElement(field)) return;
      const slot = field.willValidate && hygguileErrorSlot(field, false);
      if (!slot || !slot.textContent) return;
      hygguileValidateField(field);
    });
    form.addEventListener("focusout", (event) => {
      const field = event.target;
      if (!(field instanceof Element) || !isFieldElement(field)) return;
      if (!field.willValidate || !field.value) return;
      hygguileValidateField(field);
    });
  });
  document.querySelectorAll("[data-hg-focus-summary]").forEach((summary) => {
    if (document.activeElement === document.body) summary.focus();
  });
});
