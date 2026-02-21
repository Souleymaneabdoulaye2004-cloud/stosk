require "application_system_test_case"

class StockMovementsTest < ApplicationSystemTestCase
  setup do
    @stock_movement = stock_movements(:one)
  end

  test "visiting the index" do
    visit stock_movements_url
    assert_selector "h1", text: "Mouvements de Stock"
  end

  test "should create stock movement" do
    visit stock_movements_url
    click_on "Nouveau mouvement"

    select @stock_movement.product.name, from: "Produit"
    select @stock_movement.user.username, from: "Responsable"
    select(@stock_movement.movement_type == "entry" ? "Entrée" : "Sortie"), from: "Type de flux"
    fill_in "Quantité", with: @stock_movement.quantity
    click_on "Enregistrer le mouvement"

    assert_text "Mouvement enregistré"
    click_on "Retour à l'historique"
  end

  test "should update Stock movement" do
    visit stock_movement_url(@stock_movement)
    click_on "Modifier", match: :first

    select @stock_movement.product.name, from: "Produit"
    select @stock_movement.user.username, from: "Responsable"
    select(@stock_movement.movement_type == "entry" ? "Entrée" : "Sortie"), from: "Type de flux"
    fill_in "Quantité", with: @stock_movement.quantity
    click_on "Enregistrer le mouvement"

    assert_text "Mouvement mis à jour"
    click_on "Retour à l'historique"
  end

  test "should destroy Stock movement" do
    visit stock_movement_url(@stock_movement)
    accept_confirm { click_on "Supprimer", match: :first }

    assert_text "Mouvement supprimé"
  end
end
