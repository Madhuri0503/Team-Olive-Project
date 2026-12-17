require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers 
  

  test "should get show" do
    sign_in users(:one)
    get root_url  
    assert_response :success  
    assert_template 'chrono_dragon/index'     
    assert_template 'layouts/application'
  end
  test "should get home" do
    get root_url
    assert_response :success
    assert_template 'chrono_dragon/index'
  end

  
  test "should get home with search query" do
    get root_url, params: { query: "Red Dragon" }
    assert_response :success
  
    
    assert_select "h5", text: "Profile"
  end
  

  
  test "should apply size filter" do
 
    get root_url, params: { sizes: ["Large"] }
    assert_response :success
  
   
    assert_select "div.card", count: 1 
  end
  

  test "should apply price filter" do
    get root_url, params: { min_price: 3000, max_price: 5000 }
    assert_response :success
    assert_select "div.card", count: 2  
  end
  

 
  test "should show no dragons message when no results" do
    get root_url, params: { query: "NonExistent Dragon" }
    assert_response :success
    assert_select "p.text-center", "No dragons found matching your query."
  end

  
  test "should go back to home when clicking 'Back to Home'" do
    get root_url, params: { query: "Red Dragon" }
    assert_response :success
  
   
    assert_select "a[href=?]", root_path, text: "Back to Home" do |links|
      link = links.first
      get link['href'] 
  
      
      assert_response :success
      assert_template "chrono_dragon/index"  
    end
  end
  
  
  

  test "should show request assistance button" do
    get root_url
    assert_response :success
    assert_select "a.btn.btn-secondary", "Request Assistance"
  end

  test "should redirect unauthenticated users to login" do
    sign_out users(:one) 
    get chrono_dragon_url
    assert_redirected_to new_user_session_path  
  end
  
end


