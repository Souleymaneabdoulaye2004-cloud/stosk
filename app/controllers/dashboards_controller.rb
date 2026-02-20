class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def index
    @dashboard_data = build_dashboard_data
  end

  private

  def build_dashboard_data
    {
      periods: {
        "7" => period_metrics(7),
        "30" => period_metrics(30)
      }
    }
  end

  def period_metrics(days)
    period_start = days.days.ago.beginning_of_day
    
    # Données globales pour les compteurs
    total_products = Product.count
    total_movements = StockMovement.count
    low_stock = Product.where("current_stock <= minimum_stock").count

    # Calcul de l'évolution pour le graphique
    movements = StockMovement.where(created_at: period_start..Time.current)
    daily_data = Hash.new { |h, k| h[k] = { entries: 0, exits: 0 } }

    movements.each do |m|
      day = m.created_at.to_date
      if m.new_stock > m.previous_stock
        daily_data[day][:entries] += (m.new_stock - m.previous_stock)
      else
        daily_data[day][:exits] += (m.previous_stock - m.new_stock)
      end
    end

    # Préparation des séries pour Chartkick
    # CORRECTION : On définit 'evolution' avant de l'utiliser
    evolution_map = (period_start.to_date..Date.today).map do |date|
      { date: date, entries: daily_data[date][:entries], exits: daily_data[date][:exits] }
    end

    {
      products_count: total_products,
      movements_count: total_movements,
      low_stock_count: low_stock,
      chart_data: [
        { name: "Entrées", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:entries]] }.to_h, color: "#10b981" },
        { name: "Sorties", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:exits]] }.to_h, color: "#f43f5e" }
      ]
    }
  end
  def period_metrics(days)
  period_start = days.days.ago.beginning_of_day
  
  # Compteurs globaux
  total_products = Product.count
  total_movements = StockMovement.count
  low_stock = Product.where("current_stock <= minimum_stock").count

  # Extraction des mouvements sur la période
  movements = StockMovement.where(created_at: period_start..Time.current)
  daily_data = Hash.new { |h, k| h[k] = { entries: 0, exits: 0 } }

  movements.each do |m|
    day = m.created_at.to_date
    # On calcule la différence de stock
    diff = (m.new_stock.to_i - m.previous_stock.to_i).abs
    if m.new_stock.to_i > m.previous_stock.to_i
      daily_data[day][:entries] += diff
    else
      daily_data[day][:exits] += diff
    end
  end

  # Construction de la plage de dates pour ne pas avoir de "trous" dans le graphique
  evolution_map = (period_start.to_date..Date.today).map do |date|
    { date: date, entries: daily_data[date][:entries], exits: daily_data[date][:exits] }
  end

  {
    products_count: total_products,
    movements_count: total_movements,
    low_stock_count: low_stock,
    chart_data: [
      { name: "Entrées", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:entries]] }.to_h, color: "#10b981" },
      { name: "Sorties", data: evolution_map.map { |e| [e[:date].strftime("%d/%m"), e[:exits]] }.to_h, color: "#f43f5e" }
    ]
  }
end
end