import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "sidebar",
    "main",
    "brandText",
    "navLabel",
    "alertText",
    "toggleIcon",
    "period",
    "statProducts",
    "statMovements",
    "statEntries",
    "statExits",
    "statLowStock",
    "evolutionList"
  ]

  static values = {
    metrics: Object
  }

  connect() {
    this.isCollapsed = false
    this.applyPeriod(this.periodTarget.value)
  }

  toggleSidebar() {
    this.isCollapsed = !this.isCollapsed

    this.sidebarTarget.classList.toggle("w-72", !this.isCollapsed)
    this.sidebarTarget.classList.toggle("w-20", this.isCollapsed)

    this.brandTextTarget.classList.toggle("hidden", this.isCollapsed)
    this.alertTextTarget.classList.toggle("hidden", this.isCollapsed)

    this.navLabelTargets.forEach((label) => {
      label.classList.toggle("hidden", this.isCollapsed)
    })

    this.toggleIconTarget.classList.toggle("fa-angles-left", !this.isCollapsed)
    this.toggleIconTarget.classList.toggle("fa-angles-right", this.isCollapsed)
  }

  changePeriod() {
    this.applyPeriod(this.periodTarget.value)
  }

  applyPeriod(period) {
    const periodData = this.metricsValue.periods?.[period]
    if (!periodData) return

    this.statProductsTarget.textContent = periodData.products_count
    this.statMovementsTarget.textContent = periodData.movements_count
    this.statEntriesTarget.textContent = periodData.entries_total
    this.statExitsTarget.textContent = periodData.exits_total
    this.statLowStockTarget.textContent = periodData.low_stock_count

    this.renderEvolution(periodData.evolution || [])
  }

  renderEvolution(rows) {
    if (rows.length === 0) {
      this.evolutionListTarget.innerHTML = '<p class="text-sm text-slate-500">Aucune donnée disponible.</p>'
      return
    }

    const maxValue = rows.reduce((max, row) => {
      return Math.max(max, row.entries, row.exits)
    }, 1)

    this.evolutionListTarget.innerHTML = rows
      .map((row) => {
        const entriesWidth = Math.max((row.entries / maxValue) * 100, 2)
        const exitsWidth = Math.max((row.exits / maxValue) * 100, 2)

        return `
          <div class="rounded-lg border border-slate-100 p-3">
            <div class="flex items-center justify-between text-sm mb-2">
              <span class="font-medium text-slate-700">${row.date}</span>
              <span class="text-slate-500">${row.movements} mvts • Solde ${row.balance >= 0 ? "+" : ""}${row.balance}</span>
            </div>
            <div class="space-y-2">
              <div class="flex items-center gap-3">
                <span class="text-xs w-16 text-slate-500">Entrées</span>
                <div class="h-2.5 bg-slate-100 rounded-full flex-1 overflow-hidden">
                  <div class="h-full bg-emerald-500 rounded-full" style="width: ${entriesWidth}%"></div>
                </div>
                <span class="text-xs text-emerald-700 w-10 text-right">${row.entries}</span>
              </div>
              <div class="flex items-center gap-3">
                <span class="text-xs w-16 text-slate-500">Sorties</span>
                <div class="h-2.5 bg-slate-100 rounded-full flex-1 overflow-hidden">
                  <div class="h-full bg-rose-500 rounded-full" style="width: ${exitsWidth}%"></div>
                </div>
                <span class="text-xs text-rose-700 w-10 text-right">${row.exits}</span>
              </div>
            </div>
          </div>
        `
      })
      .join("")
  }
}
