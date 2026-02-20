class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user

  enum :movement_type, entry: 0, exit: 1 
end
