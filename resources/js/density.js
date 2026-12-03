/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/
(function() {
  const apply = (density) => {
    const root = document.documentElement;
    root.setAttribute("data-density", density);
    root.classList.toggle("hg-density-compact", density === "compact");
    document.querySelectorAll("[data-hg-density-toggle]").forEach((control) => {
      control.setAttribute("aria-pressed", density === "compact" ? "true" : "false");
    });
  };
  const stored = localStorage.getItem("hg-density");
  if (stored === "compact" || stored === "comfortable") apply(stored);
  window.hygguileToggleDensity = () => {
    const current = document.documentElement.getAttribute("data-density") === "compact" ? "compact" : "comfortable";
    const next = current === "compact" ? "comfortable" : "compact";
    localStorage.setItem("hg-density", next);
    apply(next);
  };
})();
