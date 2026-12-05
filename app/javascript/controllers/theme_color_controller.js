import { Controller } from "@hotwired/stimulus"

// Shows the theme color picker only while its "set theme color" checkbox is checked.
export default class extends Controller {
  static targets = [ "toggle", "picker" ]

  connect() {
    this.update()
  }

  update() {
    this.pickerTarget.classList.toggle("invisible", !this.toggleTarget.checked)
  }
}
