import { Controller } from "@hotwired/stimulus"

let apiPromise
function loadMaps(key) {
  if (window.ymaps3) return window.ymaps3.ready.then(() => window.ymaps3)
  if (apiPromise) return apiPromise

  apiPromise = new Promise((resolve, reject) => {
    const script = document.createElement("script")
    const timer = setTimeout(fail, 20000)

    function fail() {
      clearTimeout(timer)
      script.remove()
      apiPromise = null
      reject(new Error("Maps API unavailable"))
    }

    script.src = `https://api-maps.yandex.ru/v3/?apikey=${encodeURIComponent(key)}&lang=ru_RU`
    script.onload = () => {
      if (!window.ymaps3) return fail()
      window.ymaps3.ready.then(() => {
        clearTimeout(timer)
        resolve(window.ymaps3)
      }, fail)
    }
    script.onerror = fail
    document.head.append(script)
  })
  return apiPromise
}

function loadLegacyMaps(key) {
  return new Promise((resolve, reject) => {
    if (window.ymaps) return window.ymaps.ready(() => resolve(window.ymaps), reject)

    const script = document.createElement("script")
    const timer = setTimeout(fail, 20000)

    function fail() {
      clearTimeout(timer)
      script.remove()
      reject(new Error("Maps API unavailable"))
    }

    script.src = `https://api-maps.yandex.ru/2.1/?apikey=${encodeURIComponent(key)}&lang=ru_RU`
    script.onload = () => {
      clearTimeout(timer)
      if (!window.ymaps) return fail()
      window.ymaps.ready(() => resolve(window.ymaps), fail)
    }
    script.onerror = fail
    document.head.append(script)
  })
}

export default class extends Controller {
  static targets = ["map", "status", "article", "body", "scroll", "close", "place", "year", "yearLabel", "allYears", "years", "sources", "placePeriods", "card", "search", "area", "district", "preservation", "empty", "results", "workspace", "list", "yearTemplate"]
  static values = { key: String }

  connect() {
    this.disposed = false
    this.descending = false
    this.markers = new Map()
    this.historyMode = false
    this.step = 10
    this.renderYears()
    this.filter()
    if (this.element.dataset.initialItem) this.show(this.element.dataset.initialItem)
    if (window.matchMedia("(max-width: 767px)").matches) {
      this.element.querySelectorAll(".panel-toggle").forEach(button => {
        const panel = this.element.querySelector(`#${button.getAttribute("aria-controls")}`)
        panel.hidden = false
        button.setAttribute("aria-expanded", "true")
        button.querySelector("span").textContent = "−"
      })
    }
    this.start()
    this.onViewportChange = () => {
      this.closeMenu()
      this.renderYears()
    }
    window.addEventListener("resize", this.onViewportChange)
  }

  async start() {
    if (!this.keyValue.trim()) {
      this.statusTarget.textContent = "Карта временно недоступна. Выберите место из списка справа."
      return
    }
    try {
      const { YMap, YMapDefaultSchemeLayer, YMapDefaultFeaturesLayer, YMapMarker } = await loadMaps(this.keyValue)
      if (this.disposed) return
      this.map = new YMap(this.mapTarget, {
        location: { center: [37.6176, 55.7558], zoom: 12 },
        mode: "vector",
        behaviors: ["drag", "pinchZoom", "dblClick"]
      })
      this.map.addChild(new YMapDefaultSchemeLayer({
        customization: [
          { stylers: [{ saturation: -1 }] },
          { tags: { all: ["water"] }, elements: "geometry", stylers: [{ color: "#80c2e9" }] }
        ]
      }))
      this.map.addChild(new YMapDefaultFeaturesLayer({}))
      this.visibleMarkers = new Set()
      this.placeTargets.forEach(template => {
        const { placeId, name, icon, markerLabel, parentId } = template.dataset
        const coordinates = this.coordinates(template)
        if (!coordinates) return
        const [lat, lon] = coordinates
        const button = document.createElement("button")
        button.type = "button"
        button.className = "M_MarkDescription memory-map-marker"
        button.setAttribute("aria-label", `Открыть статью: ${name || "Место"}`)
        if (icon) {
          const image = document.createElement("img")
          image.src = icon
          image.alt = ""
          image.width = image.height = 44
          button.append(image)
        } else {
          button.classList.add(markerLabel ? "memory-map-route-number" : "memory-map-marker-fallback")
          if (markerLabel) button.textContent = markerLabel
        }
        button.addEventListener("click", event => {
          event.stopPropagation()
          this.show(parentId || placeId, button)
        })
        this.markers.set(placeId, new YMapMarker({ coordinates: [lon, lat] }, button))
      })
      this.zoomControls = document.createElement("div")
      this.zoomControls.className = "memory-map-zoom"
      for (const [label, delta] of [["Увеличить карту", 1], ["Уменьшить карту", -1]]) {
        const button = document.createElement("button")
        button.type = "button"
        button.textContent = delta > 0 ? "+" : "−"
        button.setAttribute("aria-label", label)
        button.addEventListener("click", () => this.map.update({ location: { zoom: Math.max(2, Math.min(20, this.map.zoom + delta)), duration: 250 } }))
        this.zoomControls.append(button)
      }
      this.mapTarget.append(this.zoomControls)
      this.zoomLayoutObserver = new ResizeObserver(() => this.positionZoomControls())
      for (const element of [this.mapTarget, this.element.querySelector(".map-places"), this.element.querySelector(".interval")]) {
        if (element) this.zoomLayoutObserver.observe(element)
      }
      this.positionZoomControls()
      this.statusTarget.hidden = true
      this.filter()
    } catch (_) {
      if (this.disposed) return
      this.map?.destroy()
      this.map = null
      try {
        await this.startLegacy()
      } catch (_) {
        if (!this.disposed) {
          this.statusTarget.hidden = false
          this.statusTarget.textContent = "Не удалось загрузить карту. Места можно открыть из списка справа."
        }
      }
    }
  }

  async startLegacy() {
    const ymaps = await loadLegacyMaps(this.keyValue)
    if (this.disposed) return
    this.legacyMap = true
    this.mapTarget.classList.add("legacy-map")
    this.map = new ymaps.Map(this.mapTarget, { center: [55.7558, 37.6176], zoom: 12, controls: ["zoomControl"] })
    this.map.behaviors.disable("scrollZoom")
    this.mapResizeObserver = new ResizeObserver(() => this.map?.container?.fitToViewport())
    this.mapResizeObserver.observe(this.mapTarget)
    this.markers.clear()
    this.placeTargets.forEach(template => {
      const { placeId, icon, markerLabel, parentId } = template.dataset
      const coords = this.coordinates(template)
      if (!coords) return
      const options = { openBalloonOnClick: false }
      if (icon) {
        options.iconLayout = "default#image"
        options.iconImageHref = icon
        options.iconImageSize = [44, 44]
        options.iconImageOffset = [-22, -22]
      } else {
        options.preset = markerLabel ? "islands#blueCircleIcon" : "islands#redDotIcon"
      }
      const marker = new ymaps.Placemark(coords, { iconContent: markerLabel || "" }, options)
      marker.events.add("click", () => this.show(parentId || placeId))
      this.markers.set(placeId, marker)
    })
    this.statusTarget.hidden = true
    this.filter()
  }

  coordinates(template) {
    const { latitude, longitude } = template.dataset
    if (!latitude?.trim() || !longitude?.trim()) return null

    const lat = Number(latitude)
    const lon = Number(longitude)
    if (!Number.isFinite(lat) || !Number.isFinite(lon)) return null
    if (Math.abs(lat) > 90 || Math.abs(lon) > 180) return null

    return [lat, lon]
  }

  updateMarker(id, visible) {
    const marker = this.markers.get(id)
    if (!marker || !this.map) return

    if (this.legacyMap) {
      const added = this.map.geoObjects.indexOf(marker) !== -1
      if (visible && !added) this.map.geoObjects.add(marker)
      if (!visible && added) this.map.geoObjects.remove(marker)
      return
    }

    const added = this.visibleMarkers.has(id)
    if (visible && !added) {
      this.map.addChild(marker)
      this.visibleMarkers.add(id)
    }
    if (!visible && added) {
      this.map.removeChild(marker)
      this.visibleMarkers.delete(id)
    }
  }

  positionZoomControls() {
    if (!this.zoomControls) return
    const map = this.mapTarget.getBoundingClientRect()
    const legend = this.element.querySelector(".map-places")
    const interval = this.element.querySelector(".interval")
    if (!legend || !interval || !map.height) return
    const bottom = interval.getBoundingClientRect().top
    legend.style.maxHeight = `${Math.max(40, bottom - map.top - 80)}px`
    const top = legend.getBoundingClientRect().bottom
    this.zoomControls.style.top = `${(top + bottom) / 2 - map.top}px`
  }

  matches(data) {
    const year = Number(this.yearTarget.value)
    return (!data.from || Number(data.from) <= year) && (!data.to || Number(data.to) >= year)
  }

  renderYears() {
    const current = new Date().getFullYear()
    const selected = Number(this.yearTarget.value)
    let start = this.workspaceTarget.classList.contains("list-expanded") ? 1940 : 1990
    if (this.step === 1) start = Math.min(selected - 4, current - 9)
    if (this.step === 50) start = 1900
    const end = this.step === 1 ? Math.min(start + 9, current) : current
    let years = []
    for (let year = start; year <= end; year += this.step) {
      years.push(year)
    }
    if (this.step !== 1 && years.at(-1) !== current) years.push(current)
    const template = this.placeTargets.find(item => item.dataset.placeId === this.selected)
    const states = template ? [...template.content.querySelectorAll(".historical-state")] : []
    if (this.historyMode && states.length) {
      const dates = []
      states.forEach(state => {
        for (const value of [state.dataset.from, state.dataset.to]) {
          if (value && Number.isFinite(Number(value))) dates.push(Number(value))
        }
      })
      years = [...new Set(dates)].sort((a, b) => a - b)
    }
    if (!years.length) years = [selected]
    this.element.querySelector(".period-track").hidden = Boolean(this.selected)
    this.element.querySelector(".style-track").hidden = Boolean(this.selected)
    this.placePeriodsTarget.hidden = !this.selected || !states.length
    this.placePeriodsTarget.replaceChildren(...states.map(state => {
      const button = document.createElement("button")
      button.type = "button"
      button.textContent = state.querySelector("h3").textContent
      button.title = `${button.textContent}: ${state.dataset.from || "?"} — ${state.dataset.to || "настоящее время"}`
      button.dataset.year = state.dataset.from || state.dataset.to || selected
      button.dataset.action = "memory-map#selectYear"
      return button
    }))
    const timeline = this.element.querySelector(".timeline")
    const axisColumns = years.length
    timeline.style.setProperty("--axis-columns", axisColumns)
    this.yearsTarget.replaceChildren(...years.map((year, index) => {
      const button = this.yearTemplateTarget.content.firstElementChild.cloneNode(true)
      button.querySelector("span").textContent = year
      button.style.gridColumn = index + 1
      button.dataset.year = year
      button.classList.toggle("is-current-year", year === current)
      if (year === current) {
        button.querySelector("path").setAttribute("d", "M2 19L17 5Q20 2 26 2H84Q98 2 98 16V22Q98 36 84 36H26Q20 36 17 33Z")
      }
      button.dataset.action = "memory-map#selectYear"
      return button
    }))
    const trackEnds = new Map()
    this.element.querySelectorAll("[data-axis-from]").forEach(item => {
      const overlap = Math.min(Number(item.dataset.axisTo), end) - Math.max(Number(item.dataset.axisFrom), start)
      item.hidden = overlap <= 0
      if (item.hidden) return
      const count = axisColumns
      const length = Math.max(1, end - start)
      const left = Math.max(trackEnds.get(item.parentElement) || 0, Math.min(count - 1, Math.round((Number(item.dataset.axisFrom) - start) / length * count)))
      const right = Math.max(left + 1, Math.min(count, Math.round((Number(item.dataset.axisTo) - start) / length * count)))
      item.style.gridColumn = `${left + 1} / ${right + 1}`
      trackEnds.set(item.parentElement, right)
    })
    this.updateYearButtons()
    const selectedButton = this.yearsTarget.querySelector('[aria-pressed="true"]')
    timeline.scrollLeft = selectedButton ? selectedButton.offsetLeft - timeline.clientWidth / 2 : timeline.scrollWidth
  }

  updateYearButtons() {
    this.yearsTarget.querySelectorAll("button").forEach(button => {
      const active = !this.allYearsTarget.checked && Number(button.dataset.year) === Number(this.yearTarget.value)
      button.setAttribute("aria-pressed", String(active))
    })
    this.element.querySelectorAll("[data-step]").forEach(button => button.setAttribute("aria-pressed", String(Number(button.dataset.step) === this.step)))
  }

  selectYear(event) {
    this.yearTarget.value = event.currentTarget.dataset.year
    this.changeYear()
  }

  setStep(event) {
    this.historyMode = false
    this.step = Number(event.currentTarget.dataset.step)
    this.renderYears()
  }

  toggleMenu() {
    const open = !this.element.classList.contains("mobile-menu-open")
    this.element.classList.toggle("mobile-menu-open", open)
    const button = this.element.querySelector(".mobile-menu-toggle")
    button.setAttribute("aria-expanded", String(open))
    button.setAttribute("aria-label", open ? "Закрыть меню" : "Открыть меню")
  }

  closeMenu() {
    this.element.classList.remove("mobile-menu-open")
    const button = this.element.querySelector(".mobile-menu-toggle")
    button?.setAttribute("aria-expanded", "false")
    button?.setAttribute("aria-label", "Открыть меню")
  }

  togglePanel(event) {
    const button = event.currentTarget
    const panel = this.element.querySelector(`#${button.getAttribute("aria-controls")}`)
    panel.hidden = !panel.hidden
    button.setAttribute("aria-expanded", String(!panel.hidden))
    button.querySelector("span").textContent = panel.hidden ? "+" : "×"
  }

  showSources(event) {
    event.preventDefault()
    this.sourcesTarget.showModal()
  }

  closeSources() {
    this.sourcesTarget.close()
  }

  changeYear() {
    this.allYearsTarget.checked = false
    this.filter()
  }

  async share(event) {
    const url = event.currentTarget.dataset.url
    const status = event.currentTarget.parentElement.querySelector(".design-share-status")
    try {
      await navigator.clipboard.writeText(url)
      status.textContent = "Ссылка скопирована"
    } catch (_) {
      status.textContent = url
    }
  }

  search(event) {
    event.preventDefault()
    this.filter()
  }

  matchesControls(template) {
    const query = this.searchTarget.value.trim().toLocaleLowerCase("ru")
    const text = `${template.dataset.name} ${template.dataset.address}`.toLocaleLowerCase("ru")
    if (query && !text.includes(query)) return false
    if (this.areaTarget.value && template.dataset.area !== this.areaTarget.value) return false
    if (this.districtTarget.value && template.dataset.district !== this.districtTarget.value) return false
    if (this.preservationTarget.checked !== (template.dataset.lost === "true")) return false
    if (this.element.dataset.mode === "threatened" && template.dataset.threatened !== "true") return false
    return true
  }

  selectFilter(event) {
    const button = event.currentTarget
    const menu = button.closest("details")
    menu.querySelector("input").value = button.value
    menu.open = false
    if (menu.dataset.filter === "area") this.districtTarget.value = ""
    this.filter()
  }

  toggleFilter(event) {
    const current = event.currentTarget
    if (!current.open) return
    this.element.querySelectorAll(".atlas-filter").forEach(menu => {
      if (menu !== current) menu.open = false
    })
  }

  closeFilters(event) {
    this.element.querySelectorAll(".atlas-filter").forEach(menu => {
      if (event.type === "keydown" || !menu.contains(event.target)) menu.open = false
    })
  }

  updateFilters() {
    this.element.querySelectorAll(".atlas-filter").forEach(menu => {
      const value = menu.querySelector("input").value
      menu.querySelector(".atlas-filter-label").textContent = value || menu.dataset.label
      menu.classList.toggle("is-selected", Boolean(value))
      menu.querySelectorAll("button").forEach(button => {
        button.setAttribute("aria-pressed", String(button.value === value))
        button.hidden = menu.dataset.filter === "district" && Boolean(this.areaTarget.value) && Boolean(button.value) && button.dataset.area !== this.areaTarget.value
      })
    })
  }

  resetFilters() {
    this.searchTarget.value = ""
    this.areaTarget.value = ""
    this.districtTarget.value = ""
    this.preservationTarget.checked = false
    this.allYearsTarget.checked = true
    this.element.querySelectorAll(".category-filter input").forEach(input => {
      input.checked = true
    })
    this.filter()
  }

  sortPlaces(event) {
    this.descending = !this.descending
    const cards = this.cardTargets.sort((first, second) => first.dataset.name.localeCompare(second.dataset.name, "ru"))
    if (this.descending) cards.reverse()
    cards.forEach(card => this.listTarget.append(card))
    event.currentTarget.setAttribute("aria-label", this.descending ? "Сортировать от А до Я" : "Сортировать от Я до А")
  }

  toggleResults(event) {
    const expanded = this.workspaceTarget.classList.toggle("list-expanded")
    event.currentTarget.setAttribute("aria-pressed", String(expanded))
    event.currentTarget.setAttribute("aria-label", expanded ? "Вернуть две панели" : "Развернуть карту")
    this.renderYears()
    if (this.legacyMap) this.map?.container.fitToViewport()
  }

  filter() {
    this.updateFilters()
    this.yearLabelTarget.textContent = this.allYearsTarget.checked ? "Выберите год на временной шкале" : `Год: ${this.yearTarget.value}`
    this.updateYearButtons()
    const checkboxes = [...this.element.querySelectorAll(".category-filter input")]
    const cards = this.cardTargets
    this.placeTargets.forEach(template => {
      const id = template.dataset.placeId
      const categoryVisible = ["uncategorized", "lost"].includes(template.dataset.category) || !checkboxes.length || checkboxes.some(input => input.checked && input.value === template.dataset.category)
      const visible = categoryVisible && (this.allYearsTarget.checked || this.matches(template.dataset)) && this.matchesControls(template)
      cards.forEach(card => {
        if (card.dataset.placeId === id) card.hidden = !visible
      })
      this.updateMarker(id, visible)
      if (this.selected === id && !visible) this.close()
    })
    this.emptyTarget.hidden = this.cardTargets.some(card => !card.hidden)
    this.highlightStates()
  }

  open(event) {
    this.show(event.currentTarget.dataset.placeId, event.currentTarget)
  }

  show(id, trigger = null) {
    const template = this.placeTargets.find(item => item.dataset.placeId === id)
    if (!template || (!this.allYearsTarget.checked && !this.matches(template.dataset))) return
    const category = this.element.querySelector(`.category-filter input[value="${template.dataset.category}"]`)
    if (category && !category.checked) return
    if (!this.selected) this.previousTimeline = { year: this.yearTarget.value, all: this.allYearsTarget.checked, step: this.step }
    this.selected = id
    this.historyMode = true
    this.renderYears()
    this.trigger = trigger
    this.bodyTarget.replaceChildren(template.content.cloneNode(true))
    this.articleTarget.hidden = false
    this.resultsTarget.hidden = true
    this.element.classList.add("article-open")
    this.scrollTarget.scrollTop = 0
    this.cardTargets.forEach(button => button.setAttribute("aria-expanded", String(button.dataset.placeId === id)))
    this.highlightStates()
    this.closeTarget.focus({ preventScroll: true })
    const latitude = Number(template.dataset.latitude)
    const longitude = Number(template.dataset.longitude)
    if (this.map && template.dataset.latitude && template.dataset.longitude) {
      if (this.legacyMap) {
        this.map.setCenter([latitude, longitude], 14, { duration: 250 })
      } else {
        this.map.update({ location: { center: [longitude, latitude], zoom: 14, duration: 250 } })
      }
    }
  }

  highlightStates() {
    this.bodyTarget.querySelectorAll(".historical-state").forEach(section => {
      const active = !this.allYearsTarget.checked && this.matches(section.dataset)
      section.classList.toggle("current", active)
      if (active) section.open = true
    })
  }

  close() {
    this.closeMenu()
    if (this.articleTarget.hidden) return
    this.articleTarget.hidden = true
    this.resultsTarget.hidden = false
    this.element.classList.remove("article-open")
    this.selected = null
    this.historyMode = false
    if (this.previousTimeline) {
      this.yearTarget.value = this.previousTimeline.year
      this.allYearsTarget.checked = this.previousTimeline.all
      this.step = this.previousTimeline.step
      this.previousTimeline = null
    }
    this.renderYears()
    this.cardTargets.forEach(button => button.setAttribute("aria-expanded", "false"))
    const fallback = this.cardTargets.find(card => !card.hidden)
    const target = this.trigger && !this.trigger.hidden ? this.trigger : fallback
    target?.focus({ preventScroll: true })
    this.filter()
  }

  teardown() {
    this.disposed = true
    window.removeEventListener("resize", this.onViewportChange)
    this.mapResizeObserver?.disconnect()
    this.zoomLayoutObserver?.disconnect()
    this.zoomControls?.remove()
    this.visibleMarkers?.clear()
    this.close()
    if (this.sourcesTarget.open) this.sourcesTarget.close()
    this.map?.destroy()
    this.map = null
    this.markers?.clear()
  }

  disconnect() {
    this.teardown()
  }
}
