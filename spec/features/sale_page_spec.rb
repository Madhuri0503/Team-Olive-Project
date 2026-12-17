# spec/features/sale_page_spec.rb
require 'rails_helper'

RSpec.describe "Sale Page", type: :feature do
  let!(:on_sale_dragons) { create_list(:dragon, 4, on_sale: true, price: 100) }
  let!(:regular_dragons) { create_list(:dragon, 2, on_sale: false, price: 200) }

  it "displays only dragons on sale" do
    visit sale_dragons_path
    on_sale_dragons.each do |dragon|
      expect(page).to have_content(dragon.name)
    end

    regular_dragons.each do |dragon|
      expect(page).not_to have_content(dragon.name)
    end
  end

  it "shows discounted prices" do
    visit sale_dragons_path
    on_sale_dragons.each do |dragon|
      expect(page).to have_content("$80.00") # Assuming a 20% discount
    end
  end
end
