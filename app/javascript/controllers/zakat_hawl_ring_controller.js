import { Controller } from "@hotwired/stimulus";

// Fills the zakat year ring (DS::ProgressRing) once when the dashboard
// loads, from empty to the day the year has reached. The server renders the
// ring already filled, so without JavaScript or with reduced motion it simply
// shows the final state.
export default class extends Controller {
  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

    const arc = this.element.querySelector("svg circle:last-of-type");
    if (!arc?.animate) return;

    const full = arc.getAttribute("stroke-dasharray");
    const target = arc.getAttribute("stroke-dashoffset");
    this.animation = arc.animate(
      [{ strokeDashoffset: full }, { strokeDashoffset: target }],
      { duration: 900, easing: "cubic-bezier(0.22, 1, 0.36, 1)" },
    );
  }

  disconnect() {
    this.animation?.cancel();
  }
}
