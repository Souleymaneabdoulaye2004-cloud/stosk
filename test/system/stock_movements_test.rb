require "application_system_test_case"

class StockMovementsTest < ApplicationSystemTestCase
  setup do
    @stock_movement = stock_movements(:one)
  end

  test "visiting the index" do
    visit stock_movements_url
    assert_selector "h1", text: "Stock movements"
  end

  test "should create stock movement" do
    visit stock_movements_url
    click_on "New stock movement"

    fill_in "Movement type", with: @stock_movement.movement_type
    fill_in "New stock", with: @stock_movement.new_stock
    fill_in "Previous stock", with: @stock_movement.previous_stock
    fill_in "Product", with: @stock_movement.product_id
    fill_in "Quantity", with: @stock_movement.quantity
    fill_in "User", with: @stock_movement.user_id
    click_on "Create Stock movement"

    assert_text "Stock movement was successfully created"
    click_on "Back"
  end

  test "should update Stock movement" do
    visit stock_movement_url(@stock_movement)
    click_on "Edit this stock movement", match: :first

    fill_in "Movement type", with: @stock_movement.movement_type
    fill_in "New stock", with: @stock_movement.new_stock
    fill_in "Previous stock", with: @stock_movement.previous_stock
    fill_in "Product", with: @stock_movement.product_id
    fill_in "Quantity", with: @stock_movement.quantity
    fill_in "User", with: @stock_movement.user_id
    click_on "Update Stock movement"

    assert_text "Stock movement was successfully updated"
    click_on "Back"
  end

  test "should destroy Stock movement" do
    visit stock_movement_url(@stock_movement)
    accept_confirm { click_on "Destroy this stock movement", match: :first }

    assert_text "Stock movement was successfully destroyed"
  end
end
