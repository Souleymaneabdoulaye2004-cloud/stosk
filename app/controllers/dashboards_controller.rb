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
        "30" => period_metrics(30),
        "90" => period_metrics(90)
      }
    }
  end

  def period_metrics(days)
    period_start = days.days.ago.beginning_of_day
    period_end = Time.current.end_of_day

    products_scope = Product.where(created_at: period_start..period_end)
    movements = StockMovement.where(created_at: period_start..period_end)
                           .select(:created_at, :previous_stock, :new_stock)

    daily = Hash.new { |hash, key| hash[key] = { entries: 0, exits: 0, movements: 0 } }
    entries_total = 0
    exits_total = 0

    movements.each do |movement|
      day = movement.created_at.to_date
      delta = movement.new_stock.to_i - movement.previous_stock.to_i

      daily[day][:movements] += 1

      if delta.positive?
        daily[day][:entries] += delta
        entries_total += delta
      elsif delta.negative?
        exit_quantity = delta.abs
        daily[day][:exits] += exit_quantity
        exits_total += exit_quantity
      end
    end

    date_range = (period_start.to_date..period_end.to_date)
    evolution = date_range.map do |day|
      values = daily[day]
      {
        date: day.strftime("%d/%m"),
        entries: values[:entries],
        exits: values[:exits],
        movements: values[:movements],
        balance: values[:entries] - values[:exits]
      }
    end

    {
      products_count: products_scope.count,
      movements_count: movements.size,
      entries_total: entries_total,
      exits_total: exits_total,
      low_stock_count: Product.where("current_stock <= minimum_stock").count,
      evolution: evolution
    }
  end
end
