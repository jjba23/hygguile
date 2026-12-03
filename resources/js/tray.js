/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/
(function() {
  const written = /* @__PURE__ */ new Map();
  const writtenOrder = (container) => written.get(container) ?? Array.from(container.children);
  const asNumber = (text) => {
    const trimmed = text.trim();
    return trimmed !== "" && !Number.isNaN(Number(trimmed)) ? Number(trimmed) : null;
  };
  const compare = (mode) => (a, b) => {
    const left = a.getAttribute("data-" + mode) || "";
    const right = b.getAttribute("data-" + mode) || "";
    const leftNumber = asNumber(left);
    const rightNumber = asNumber(right);
    if (leftNumber !== null && rightNumber !== null) {
      return leftNumber - rightNumber;
    }
    return left.localeCompare(right);
  };
  const groupOf = (button) => button.closest("[data-hg-sort-target]");
  const mark = (button, group) => {
    group.querySelectorAll("button").forEach((other) => {
      other.setAttribute("aria-pressed", other === button ? "true" : "false");
    });
  };
  window.hygguileSortTray = (button, mode) => {
    const group = groupOf(button);
    if (!group) return;
    const container = document.getElementById(group.getAttribute("data-hg-sort-target") || "");
    if (!container) {
      return;
    }
    const items = Array.from(container.children);
    const carries = items.some((item) => item.hasAttribute("data-" + mode));
    const ordered = carries ? items.sort(compare(mode)) : writtenOrder(container).slice();
    ordered.forEach((item) => container.appendChild(item));
    mark(button, group);
  };
  window.hygguileToggleTray = (open, selector) => {
    document.querySelectorAll(selector).forEach((details) => {
      details.open = open;
    });
  };
  document.addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll("[data-hg-sort-target]").forEach((group) => {
      const container = document.getElementById(group.getAttribute("data-hg-sort-target") || "");
      if (container) {
        written.set(container, Array.from(container.children));
      }
      const first = group.querySelector("button");
      if (first) {
        mark(first, group);
      }
    });
  });
})();
