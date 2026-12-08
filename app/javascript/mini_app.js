const app = document.querySelector("[data-mini-app-api]")
const status = document.querySelector("[data-api-status]")
const retry = document.querySelector("[data-api-retry]")

function setText(container, selector, text) {
  container.querySelector(selector).textContent = text || ""
}

function showImage(container, wrapperSelector, imageSelector, url, title) {
  if (!url) return

  const image = container.querySelector(imageSelector)
  image.src = url
  image.alt = title
  container.querySelector(wrapperSelector).hidden = false
}

function renderWalk(data) {
  const container = document.querySelector("[data-stops]")
  const template = document.querySelector("[data-stop-template]")
  const stops = data.route.stops
  const completed = stops.filter(stop => data.completed_stops.includes(stop.key))

  document.querySelector("[data-stop-count]").textContent = `Остановок: ${stops.length}`
  document.querySelector("[data-progress-label]").textContent = `Пройдено ${completed.length} из ${stops.length}`

  const progress = document.querySelector("[data-progress]")
  progress.max = stops.length || 1
  progress.value = completed.length
  container.replaceChildren()

  if (stops.length === 0) {
    container.textContent = "Остановки пока не добавлены."
  }

  stops.forEach((stop, index) => {
    const card = template.content.cloneNode(true)
    const done = data.completed_stops.includes(stop.key)

    card.querySelector("article").id = stop.key
    setText(card, "[data-stop-number]", `Остановка ${String(index + 1).padStart(2, "0")}${done ? " / Пройдена" : ""}`)
    setText(card, "[data-stop-name]", stop.name)
    setText(card, "[data-stop-address]", stop.address)
    setText(card, "[data-stop-history]", stop.history)
    setText(card, "[data-stop-task]", stop.task)
    setText(card, "[data-stop-sources]", stop.sources)
    card.querySelector("[data-stop-sources]").hidden = !stop.sources
    card.querySelector("[data-stop-key]").value = stop.key
    card.querySelector("[data-complete-form]").hidden = done
    card.querySelector("[data-stop-done]").hidden = !done
    card.querySelector("[data-observation-link]").href = stop.observation_url
    card.querySelector("[data-petition-link]").hidden = stop.key !== "tower"

    showImage(card, "[data-archive]", "[data-archive-image]", stop.archive_url, `${stop.name}: архивное фото`)
    showImage(card, "[data-current]", "[data-current-image]", stop.image_url, `${stop.name}: современный вид`)

    if (data.mode === "city" && stop.map_url) {
      const link = card.querySelector("[data-map-link]")
      link.href = stop.map_url
      link.hidden = false
    }

    container.append(card)
  })

  const summary = document.querySelector("[data-summary]")
  summary.hidden = !data.completed
  setText(summary, "[data-summary-text]", `Наблюдений в дневнике: ${data.observations.length}.`)

  if (window.location.hash) {
    document.getElementById(window.location.hash.slice(1))?.scrollIntoView()
  }
}

async function sharePetition(petition, card) {
  const message = document.querySelector("[data-share-status]")
  message.hidden = false

  if (navigator.share) {
    try {
      await navigator.share({ title: petition.title, url: petition.share_url })
      message.textContent = "Ссылка отправлена."
      return
    } catch (error) {
      if (error.name === "AbortError") {
        message.hidden = true
        return
      }
    }
  }

  try {
    await navigator.clipboard.writeText(petition.share_url)
    message.textContent = "Ссылка скопирована. Отправьте её друзьям."
  } catch (error) {
    const field = card.querySelector("[data-share-url]")
    field.value = petition.share_url
    field.hidden = false
    field.focus()
    field.select()
    message.textContent = "Скопируйте ссылку и отправьте её друзьям."
  }
}

function renderPetitions(data) {
  const container = document.querySelector("[data-petitions]")
  const template = document.querySelector("[data-petition-template]")
  container.replaceChildren()

  if (data.petitions.length === 0) {
    container.textContent = "Пока нет инициатив. Добавьте место, которое важно сохранить."
  }

  data.petitions.forEach(petition => {
    const fragment = template.content.cloneNode(true)
    const card = fragment.querySelector("article")
    card.id = `petition-${petition.id}`

    setText(card, "[data-petition-place]", petition.place_name)
    setText(card, "[data-petition-title]", petition.title)
    setText(card, "[data-petition-address]", petition.address)
    setText(card, "[data-petition-description]", petition.description)
    setText(card, "[data-petition-count]", String(petition.supporters_count + petition.demo_supporters_count))
    card.querySelector("[data-petition-id]").value = petition.id
    card.querySelector("[data-petition-sign-form]").hidden = petition.signed
    card.querySelector("[data-petition-signed]").hidden = !petition.signed

    if (petition.image_url) {
      const image = card.querySelector("[data-petition-image]")
      image.src = petition.image_url
      image.alt = petition.place_name
      image.hidden = false
    }

    if (petition.petition_url) {
      const link = card.querySelector("[data-petition-external]")
      link.href = petition.petition_url
      link.hidden = false
    }

    card.querySelector("[data-petition-share]").addEventListener("click", () => sharePetition(petition, card))
    container.append(fragment)
  })

  if (window.location.hash) {
    document.getElementById(window.location.hash.slice(1))?.scrollIntoView()
  }
}

function renderObservations(data) {
  const container = document.querySelector("[data-observations]")
  const template = document.querySelector("[data-observation-template]")
  container.replaceChildren()

  if (data.observations.length === 0) {
    container.textContent = "В дневнике пока нет наблюдений. Добавьте первую заметку через форму выше."
    container.classList.add("empty")
    return
  }

  data.observations.forEach(observation => {
    const card = template.content.cloneNode(true)
    const date = new Date(observation.created_at)

    setText(card, "[data-observation-date]", date.toLocaleString("ru-RU"))
    setText(card, "[data-observation-place]", observation.place_name)
    setText(card, "[data-observation-body]", observation.body)

    if (observation.photo_url) {
      const image = card.querySelector("[data-observation-photo]")
      image.src = observation.photo_url
      image.alt = `Наблюдение: ${observation.place_name}`
      image.hidden = false
    }

    container.append(card)
  })
}

async function loadData() {
  status.hidden = false
  status.textContent = "Загрузка данных…"
  retry.hidden = true

  try {
    const response = await fetch(app.dataset.miniAppApi, {
      headers: { Accept: "application/json" },
      credentials: "same-origin",
      cache: "no-store"
    })

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`)
    }

    const data = await response.json()

    if (app.dataset.section === "walks") renderWalk(data)
    if (app.dataset.section === "petitions") renderPetitions(data)
    if (app.dataset.section === "observations") renderObservations(data)

    status.hidden = true
  } catch (error) {
    status.textContent = "Не удалось загрузить данные. Попробуйте ещё раз."
    retry.hidden = false
  }
}

if (app) {
  retry.addEventListener("click", loadData)
  loadData()
}
