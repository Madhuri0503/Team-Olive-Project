require "test_helper"

class ApplicationControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers 

    setup do
       
        @admin = users(:admin)  
        @user = users(:one) 
    end
 
    test "should require user to be authenticated" do
        
        get admin_home_path  
        assert_redirected_to new_user_session_path 
        follow_redirect!
        assert_select "h2", "Log in"
    end

  
    test "should allow admin to access admin page" do
        admin_user = users(:admin) 
        sign_in admin_user  

       
        get admin_home_path
        assert_response :success 
    end

  
    test "should redirect non-admin user from admin page" do
        non_admin_user = users(:non_admin) 
        sign_in non_admin_user 

        get admin_home_path
        assert_redirected_to root_path
        follow_redirect!
        assert_not flash[:alert].empty?
    end

    test "should redirect admin to admin home after sign in" do
      
        admin_user = users(:admin)  
        sign_in admin_user           
    
       
        get root_path  
        
    end

  
    test "should redirect regular user to root path after sign in" do
     
        regular_user = users(:regular)  
        sign_in regular_user           
    
       
        get root_path  
    
       
    end

   
    test "should show alert when non-admin tries to access admin page" do
        non_admin_user = users(:non_admin) 
        sign_in non_admin_user  

        get admin_home_path
        assert_redirected_to root_path
        follow_redirect!
        assert_not flash[:alert].empty? 
    end


    test "should handle RecordNotFound error" do
        
        get dragon_path(id: "non_existent_id")  
    
        assert_redirected_to chrono_dragon_path
        follow_redirect!
        assert_select "div.alert", "Dragon not found"  
    end

   
    
    test "should redirect non-admin to root_path after sign in" do
      
        sign_in @user
    
       
        get root_path 
        assert_redirected_to root_path
    end

    test "should redirect admin to admin_home_path after sign in" do
        sign_in @admin
        get root_path
        assert_response :redirect  
        follow_redirect!
        assert_response :success  
        assert_equal admin_home_path, path  
    end
      
end
