const keyFor = role => `moscow-memory:${role}:signed-in`

function showSessionError(account, text) {
  const message = document.createElement("p")
  message.textContent = text
  account.replaceChildren(message)
  account.style.visibility = "visible"
}

function checkTabSession() {
  const login = document.querySelector('meta[name="tab-login-role"]')
  try {
    if (login) {
      sessionStorage.setItem(keyFor(login.content), "yes")
      login.remove()
    }
    const account = document.querySelector("[data-account-role]")
    if (!account) return
    const role = account.dataset.accountRole
    if (sessionStorage.getItem(keyFor(role)) === "yes") {
      account.style.visibility = "visible"
      return
    }
    const csrf = document.querySelector('meta[name="csrf-token"]')?.content
    fetch("/tab_session", {
      method: "DELETE",
      credentials: "same-origin",
      headers: { "Content-Type": "application/json", "X-CSRF-Token": csrf || "" },
      body: JSON.stringify({ role })
    }).then(response => {
      if (!response.ok) throw new Error("Session cleanup failed")
      location.replace(role === "admin" ? "/admin/login" : "/login")
    }).catch(() => {
      showSessionError(account, "Не удалось проверить вход. Обновите страницу.")
    })
  } catch (_) {
    const account = document.querySelector("[data-account-role]")
    if (account) {
      showSessionError(account, "Разрешите хранение данных сайта в браузере и войдите снова.")
    }
  }
}

document.addEventListener("turbo:load", checkTabSession)
document.addEventListener("turbo:submit-start", event => {
  const path = new URL(event.target.action, location.origin).pathname
  if (path === "/admin/logout") sessionStorage.removeItem(keyFor("admin"))
  if (path === "/logout") sessionStorage.removeItem(keyFor("user"))
})
