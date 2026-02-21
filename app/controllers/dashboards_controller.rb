class DashboardsController < AuthentificateController
  layout "application"

  # affiche les compteurs et le graphique sur une période donnée
  # la période est transmise en paramètre "period" (7 ou 30), valeur par défaut 7
  def index
    period = (params[:period] || 7).to_i
    period = 7 unless [7, 30].include?(period)

    @period = period
    @dashboard_data = period_metrics(period)
  end

  private

  # construit toutes les données nécessaires pour l'affichage
  def period_metrics(days)
    period_start = days.days.ago.beginning_of_day

    total_products  = Product.count
    total_movements = StockMovement.count
    low_stock       = Product.where("current_stock <= minimum_stock").count

    movements = StockMovement.where(created_at: period_start..Time.current)
    daily_data = Hash.new { |h, k| h[k] = { entries: 0, exits: 0 } }

    movements.each do |m|
      day = m.created_at.to_date
      diff = (m.new_stock.to_i - m.previous_stock.to_i).abs
      if m.new_stock.to_i > m.previous_stock.to_i
        daily_data[day][:entries] += diff
      else
        daily_data[day][:exits] += diff
      end
    end

    evolution_map = (period_start.to_date..Date.today).map do |date|
      { date: date, entries: daily_data[date][:entries], exits: daily_data[date][:exits] }
    end

    total_entries = evolution_map.sum { |e| e[:entries] }
    total_exits   = evolution_map.sum { |e| e[:exits] }

    {
      products_count:  total_products,
      movements_count: total_movements,
      low_stock_count: low_stock,
      entries_total:   total_entries,
      exits_total:     total_exits,
      chart_data: [
        { name: "Entrées", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:entries]] }.to_h, color: "#10b981" },
        { name: "Sorties", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:exits]] }.to_h, color: "#f43f5e" }
      ],
      evolution: evolution_map.map do |e|
        {
          date:      e[:date].strftime("%d/%m"),
          entries:   e[:entries],
          exits:     e[:exits],
          movements: e[:entries] + e[:exits],
          balance:   e[:entries] - e[:exits]
        }
      end
    }
  end
end