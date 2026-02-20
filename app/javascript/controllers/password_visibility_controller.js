import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "icon"]

  connect() {
    this.render()
  }

  toggle() {
    this.inputTarget.type = this.visible ? "password" : "text"
    this.render()
  }

  get visible() {
    return this.inputTarget.type === "text"
  }

  render() {
    this.iconTarget.classList.remove("fa-eye", "fa-eye-slash")
    this.iconTarget.classList.add(this.visible ? "fa-eye-slash" : "fa-eye")
  }
}