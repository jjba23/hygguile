/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/
function hygguileToggleCodeSample(button) {
  const id = button.getAttribute("aria-controls");
  const panel = id ? document.getElementById(id) : null;
  if (!panel) return;
  panel.hidden = !panel.hidden;
  button.setAttribute("aria-expanded", panel.hidden ? "false" : "true");
}
