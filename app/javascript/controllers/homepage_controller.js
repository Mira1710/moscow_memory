import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "menuButton", "name", "email", "privacy", "menuImage", "menuLink"]

  openMenu() {
    this.menuTarget.showModal()
    this.menuButtonTarget.setAttribute("aria-expanded", "true")
    document.documentElement.classList.add("home-menu-open")
  }

  closeMenu() {
    this.menuTarget.close()
  }

  menuClosed() {
    this.menuButtonTarget.setAttribute("aria-expanded", "false")
    document.documentElement.classList.remove("home-menu-open")
  }

  changePreview(event) {
    const link = event.currentTarget
    this.menuImageTargets.forEach(image => {
      image.classList.toggle("is-active", image.dataset.preview === link.dataset.preview)
    })
    this.menuLinkTargets.forEach(item => item.classList.remove("is-active"))
    link.classList.add("is-active")
  }

  register(event) {
    if (!this.emailTarget.reportValidity()) return
    const url = new URL(event.currentTarget.dataset.registrationUrl, window.location.origin)
    url.searchParams.set("name", this.nameTarget.value.trim())
    url.searchParams.set("email", this.emailTarget.value.trim())
    window.Turbo.visit(url.href)
  }

  showPrivacy() {
    this.privacyTarget.showModal()
  }

  closePrivacy() {
    this.privacyTarget.close()
  }

  beforeCache() {
    if (this.hasMenuTarget && this.menuTarget.open) this.menuTarget.close()
    if (this.hasPrivacyTarget && this.privacyTarget.open) this.privacyTarget.close()
    document.documentElement.classList.remove("home-menu-open")
  }

  disconnect() {
    document.documentElement.classList.remove("home-menu-open")
  }
}
