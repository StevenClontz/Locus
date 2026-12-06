import { Controller } from "@hotwired/stimulus"

// Sample controller confirming Stimulus is wired up.
export default class extends Controller {
  static targets = [ "output" ]

  connect() {
    this.outputTarget.textContent = "Stimulus is connected."
  }
}
