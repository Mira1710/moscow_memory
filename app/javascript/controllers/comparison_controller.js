import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  move(event) {
    this.element.style.setProperty("--comparison-position", `${event.currentTarget.value}%`)
  }
}
