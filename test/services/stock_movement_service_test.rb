require "test_helper"

class StockMovementServiceTest < ActiveSupport::TestCase
  setup do
    @product = products(:one)
    @user = users(:one)
  end

  test "entry increases product stock and creates movement" do
    previous = @product.current_stock
    service = StockMovementService.new(product: @product, quantity: 5, movement_type: "entry", user: @user)

    movement = service.call

    assert_equal previous + 5, @product.reload.current_stock
    assert_equal "entry", movement.movement_type
    assert_equal 5, movement.quantity
    assert_equal previous, movement.previous_stock
    assert_equal previous + 5, movement.new_stock
  end

  test "exit decreases stock when sufficient" do
    @product.update!(current_stock: 10)
    service = StockMovementService.new(product: @product, quantity: 3, movement_type: "exit", user: @user)

    movement = service.call

    assert_equal 7, @product.reload.current_stock
    assert_equal "exit", movement.movement_type
    assert_equal 3, movement.quantity
    assert_equal 10, movement.previous_stock
    assert_equal 7, movement.new_stock
  end

  test "exit raises if not enough stock" do
    @product.update!(current_stock: 1)
    service = StockMovementService.new(product: @product, quantity: 5, movement_type: "exit", user: @user)

    assert_raises(StockMovementService::InsufficientStock) do
      service.call
    end
    assert_equal 1, @product.reload.current_stock
  end

  test "invalid quantity (<=0) raises" do
    service = StockMovementService.new(product: @product, quantity: 0, movement_type: "entry", user: @user)
    assert_raises(StockMovementService::InvalidQuantity) { service.call }
  end

  test "unknown movement type raises" do
    service = StockMovementService.new(product: @product, quantity: 1, movement_type: "foo", user: @user)
    assert_raises(StockMovementService::UnknownMovementType) { service.call }
  end
end
