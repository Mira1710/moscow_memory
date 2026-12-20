import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "dialog"]

  async submit(event) {
    event.preventDefault()
    if (this.pending) return
    const form = event.currentTarget
    if (!form.reportValidity()) return

    this.pending = true
    this.statusTarget.textContent = "Сохраняем подпись…"
    this.element.querySelectorAll('[type="submit"]').forEach(button => button.disabled = true)
    try {
      const response = await fetch(form.action, {
        method: "POST",
        headers: {
          "Accept": "application/json",
          "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content
        },
        body: new FormData(form)
      })
      const result = await response.json()
      if (!response.ok) throw new Error(result.error || "Не удалось сохранить подпись. Попробуйте ещё раз.")

      this.updateCounters(this.element, result)
      document.querySelectorAll('template[data-memory-map-target="place"]').forEach(template => {
        const source = template.content.querySelector(`form[action="${form.getAttribute("action")}"]`)
        if (source) this.updateCounters(template.content, result)
      })
      this.statusTarget.textContent = "Ваша подпись сохранена."
      this.dialogTarget.showModal()
    } catch (error) {
      this.statusTarget.textContent = error.message
    } finally {
      this.pending = false
      this.element.querySelectorAll('[type="submit"]').forEach(button => button.disabled = false)
    }
  }

  updateCounters(root, result) {
    root.querySelectorAll('[data-petition-target="count"]').forEach(counter => counter.textContent = result.formatted_count)
    root.querySelectorAll('[data-petition-target="progress"]').forEach(progress => progress.value = result.count)
  }

  close(event) {
    event.stopPropagation()
    this.dialogTarget.close()
  }
}
