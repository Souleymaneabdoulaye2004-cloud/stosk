require "application_system_test_case"

class DashboardTest < ApplicationSystemTestCase
  test "dashboard displays metrics and allows period change" do
    visit dashboard_url

    assert_selector "h2", text: "Console d'administration"

    # ensure the key counters are present
    assert_selector "p", text: "Total Entrées"
    assert_selector "p", text: "Total Sorties"

    # counters should at least show a number (0 par défaut)
    entry_card = page.find('article', text: /Flux \+/)
    exit_card  = page.find('article', text: /Flux -/)
    assert_match /\d+/, entry_card.text
    assert_match /\d+/, exit_card.text

    # chartkick loads the chart container (ne laisse pas le texte Loading...)
    refute_text "Loading..."

    # should show evolution table when data present or placeholder
    assert_selector "table", text: /Jour/
    # period selector exists and can be changed via label
    select "30 jours", from: "Période"
    assert_equal "30", find("select[name=period]").value
  end
end
