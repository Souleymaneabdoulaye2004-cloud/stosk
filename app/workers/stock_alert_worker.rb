class StockAlertWorker
  include Sidekiq::Worker

  def perform(product_id)
    product = Product.find(product_id)
    AdminMailer.low_stock_alert(product).deliver_now
  end
end