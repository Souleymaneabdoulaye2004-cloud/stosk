json.extract! stock_movement, :id, :product_id, :user_id, :movement_type, :quantity, :previous_stock, :new_stock, :created_at, :updated_at
json.url stock_movement_url(stock_movement, format: :json)
