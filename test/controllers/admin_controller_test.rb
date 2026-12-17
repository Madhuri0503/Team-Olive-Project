require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin) 
    @dragon = dragons(:dragon_one) 
    @request = requests(:request_one) 
    @feedback = feedbacks(:feedback_one)
    sign_in @admin 
  end

 
  test "should get admin home and list all dragons" do
    get admin_home_path
    assert_response :success
    assert_template :admin_home
    assert_not_nil assigns(:dragons)
    assert_select 'h1', text: 'Admin Dashboard'
  end

 
  test "should show dragon details" do
    get show_dragon_path(@dragon)
    assert_response :success
    assert_template :show
    assert_select 'h1', @dragon.name
    assert_select 'p', @dragon.description
  end


  test "should get new dragon form" do
    get new_dragon_path
    assert_response :success
    assert_template :new
    assert_select 'form[action=?][method=?]', create_dragon_path, 'post'
  end


  test "should create a new dragon" do
    assert_difference 'Dragon.count', 1 do
      post create_dragon_path, params: {
        dragon: {
          name: 'Ice Drake',
          size: 'Large',
          speed: 40,
          ability: 'Ice Breath',
          price: 1500,
          on_sale: true
        }
      }
    end
    assert_redirected_to admin_home_path
    assert_equal 'Dragon created successfully!', flash[:success]
  end

 
  test "should get edit dragon form" do
    get edit_dragon_path(@dragon)
    assert_response :success
    assert_template :edit
    assert_select 'form[action=?][method=?]', update_dragon_path(@dragon), 'patch'
  end


  test "should update dragon details" do
    patch update_dragon_path(@dragon), params: {
      dragon: { name: 'Updated Dragon Name' }
    }
    assert_redirected_to admin_home_path
    assert_equal 'Dragon Updation Successful!', flash[:success]
    @dragon.reload
    assert_equal 'Updated Dragon Name', @dragon.name
  end

 
  test "should handle failed dragon update" do
    patch update_dragon_path(@dragon), params: {
      dragon: { name: '' } # Invalid update
    }
    assert_response :unprocessable_entity
    assert_template :edit
    assert_match /Dragon updation failed/, flash[:error]
  end

 
  test "should destroy dragon" do
    assert_difference 'Dragon.count', -1 do
      delete admin_home_path(@dragon)
    end
    assert_redirected_to admin_home_path
    assert_equal 'The dragon was successfully destroyed.', flash[:success]
  end

 
  test "should list all requests" do
    get all_requests_path
    assert_response :success
    assert_template :all_requests
    assert_not_nil assigns(:requests)
    assert_select 'h1', 'All Requests'
  end

 
  test "should update request status to completed" do
    patch update_status_request_path(@request)
    assert_redirected_to all_requests_path
    assert_equal 'Request marked as completed.', flash[:notice]
    @request.reload
    assert_equal 'completed', @request.status
  end


  test "should handle request status update failure" do
    @request.stubs(:update).returns(false) 
    patch update_status_request_path(@request)
    assert_redirected_to all_requests_path
    assert_equal 'Failed to update the status.', flash[:alert]
  end


  test "should get feedback form" do
    get request_feedback_path(@request)
    assert_response :success
    assert_template :feedback
    assert_not_nil assigns(:feedback)
  end

 
  test "should create feedback for request" do
    assert_difference '@request.feedbacks.count', 1 do
      post create_feedback_path(@request), params: {
        feedback: { content: 'Great service!' }
      }
    end
    assert_redirected_to request_feedback_path(@request)
    assert_equal 'Feedback submitted successfully!', flash[:notice]
  end

 
  test "should handle feedback creation failure" do
    Feedback.any_instance.stubs(:save).returns(false)
    post create_feedback_path(@request), params: {
      feedback: { content: '' } 
    }
    assert_redirected_to request_feedback_path(@request)
    assert_match /can't be blank/, flash[:alert]
  end
end
