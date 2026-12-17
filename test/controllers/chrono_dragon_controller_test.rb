require "test_helper"

class ChronoDragonControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)        
    sign_in @user                 
    @dragon = dragons(:dragon_one)       
    @cart = @user.cart || @user.create_cart  
    @cart_item = @cart.cart_items.create(dragon: @dragon, quantity: 1) 
    @wishlist_item = @user.wishlist_items.create(dragon: @dragon) 
    @order = orders(:order_one)
    @adventure_log = adventure_logs(:adventure_log_one)
    @valid_address_params = { street_address: '123 Dragon St', city: 'Dragon City', state: 'CA', zipcode: '12345' }
    @invalid_address_params = { street_address: '', city: 'Dragon City', state: 'CA', zipcode: '12345' }
    @address = addresses(:address_one) 
    @payment = payments(:payment_one) 
    @prev_order = orders(:order_one) 

    @order_1 = orders(:order_one)
    @order_2 = orders(:order_two) 


    @shared_log = adventure_logs(:adventure_log_one) 
    @unshared_log = adventure_logs(:adventure_log_two)

    
    @user.orders << @order_1
    @user.orders << @order_2
  end

 
  test "should get index" do
    get chrono_dragon_path
    assert_response :success
    assert_select 'h1', text: "Chrono Dragons"  
   
  end


  test "should show dragon" do
    get dragon_path(@dragon)
    assert_response :success
    assert_select 'h1', text: @dragon.name  
  end





  test "should create wishlist item" do
    dragon = dragons(:dragon_one)  
    post add_to_wishlist_path(dragon_id: dragon.id)  
    assert_redirected_to chrono_dragon_path 
    follow_redirect!
    assert_select 'p.alert', text: 'Dragon added to your wishlist!'  
  end

  test "should not add duplicate dragon to wishlist" do
    
    WishlistItem.any_instance.stubs(:persisted?).returns(false)
    post add_to_wishlist_path, params: { dragon_id: @dragon.id }
  
   
    assert_equal "This dragon is already in your wishlist.", flash[:alert]
  end
  

  test "should get wishlist" do
    get wishlist_path
    assert_response :success
    assert_select 'h1', text: "Your Wishlist"  
    assert_select 'div.cart-item', count: @user.wishlist_items.count  
    assert_select 'p', text: @dragon.name  
  end


  test "should remove from wishlist" do
    delete remove_from_wishlist_path(@wishlist_item)
    assert_redirected_to wishlist_path 
    assert_select 'p.alert', text: 'Dragon removed from your wishlist.'  
  end

  test "should add dragon to wishlist" do
    post add_to_wishlist_path, params: { dragon_id: @dragon.id }

    assert_equal 'Dragon added to your wishlist!', flash[:notice]
    assert_select 'div.alert', text: 'Dragon added to your wishlist!' 
  end

  test "should not add dragon to wishlist if save fails" do
    WishlistItem.any_instance.stubs(:save).returns(false) 
    post add_to_wishlist_path, params: { dragon_id: @dragon.id }

    assert_equal 'Unable to add dragon to wishlist.', flash[:alert]
    assert_select 'div.alert', text: 'Unable to add dragon to wishlist.' 
  end





  test "should add dragon to cart" do
    post add_to_cart_path(dragon_id: @dragon.id)  
    assert_select 'div.cart-item', count: @cart.cart_items.count + 1  
  end

  
  test "should remove from cart" do
    delete remove_from_cart_path(@cart, id: @cart_item.id)
    assert_select 'div.cart-item', count: @cart.cart_items.count 
  end


  test "should update cart item quantity" do
    patch update_cart_path(@cart_item, quantity: @cart_item.quantity + 1)
    assert_redirected_to cart_path 
    follow_redirect!
    assert_select 'input[type="text"][value=?]', @cart_item.quantity + 1  
  end





  test "should get checkout page" do
    get checkout_path
    assert_response :success
    assert_select 'h1', text: 'Checkout'  
  end






  test "should create review" do
    assert_difference '@dragon.reviews.count', 1 do
      post reviews_path(dragon_id: @dragon.id), params: { review: { rating: 5, content: 'Amazing dragon!' } }
    end
    assert_redirected_to dragon_path(@dragon)  
    follow_redirect!
    assert_select 'p.alert', text: 'Review posted successfully!'  
  end

  
  test "should not create empty review" do
    post reviews_path(dragon_id: @dragon.id), params: { review: { rating: nil, content: '' } }
    assert_select 'div.alert', text: "Error adding review." 
  end

  test "should get new review page" do
    get new_review_path(dragon_id: @dragon.id)  

    assert_response :success  
    assert assigns(:dragon) == @dragon  
    assert assigns(:review).new_record?  
  end

  test "should redirect to index if dragon not found" do
  
    get new_review_path(dragon_id: 'nonexistent_id')

    
    assert_redirected_to chrono_dragon_path
    assert_equal "Dragon not found.", flash[:alert]
  end



  
  test "should not add dragon to cart if not signed in" do
    sign_out @user
    post add_to_cart_path(dragon_id: @dragon.id)  
    assert_redirected_to new_user_session_path 
  end

  test "should not add dragon to wishlist if not signed in" do
    sign_out @user
    post add_to_wishlist_path(dragon_id: @dragon.id)  
    assert_redirected_to new_user_session_path  
  end




  test "should get sales" do
    get sales_url  

    assert_response :success  
    assert_not_nil assigns(:dragons)  
  end




 
  test "should get index_order" do
    get orders_path  
    assert_response :success
    assert_not_nil assigns(:orders)  
  end


  test "should show order" do
    get order_path(@order) 
    assert_response :success
    assert_not_nil assigns(:order)  
  end


  test "should redirect to orders index when order not found" do
    get order_path(id: 999)
   
    assert_equal 'Resource not found.', flash[:alert]  
  end

 
  test "should place an order successfully" do
    get order_confirmation_path(@order)  
    @order.reload  
    assert_equal 'Placed', @order.status  
    
  end


  test "should not place an already placed order" do
   
    @order.update(status: 'Delivered')
  
    get order_confirmation_path(@order)  
    assert_equal 'Order has already been placed.', flash[:alert]  
  end





  test "should get checkout" do
    get checkout_path  
    assert_response :success
    assert_not_nil assigns(:cart_items)  
    assert_not_nil assigns(:total_price)  
  end

 
  test "should display empty cart message on checkout" do

    @user.cart.cart_items.destroy_all 
    get checkout_path
    assert_response :success
    assert_select 'p', 'Your cart is empty.'  
  end






  test "should get index_logs" do
    get adventure_logs_path  
    assert_response :success
    assert_not_nil assigns(:adventure_logs)  
  end


  test "should get new_logs" do
    get new_adventure_log_path  
    assert_response :success
    assert_select 'form'  
  end


  test "should create adventure log as draft" do
    assert_difference 'AdventureLog.count', 1 do
      post create_logs_path, params: { adventure_log: { name: "New Log", description: "Log description", date: "2024-12-14", location: "Fantasy Land" }, save: "Save Draft" }
    end
    assert_redirected_to adventure_logs_path
    assert_equal 'Draft', AdventureLog.last.status  
  end


  test "should create and post adventure log" do
    assert_difference 'AdventureLog.count', 1 do
      post create_logs_path, params: { adventure_log: { name: "New Log", description: "Log description", date: "2024-12-14", location: "Fantasy Land" }, post: "Post Log" }
    end
    assert_redirected_to adventure_logs_path
    assert_equal 'Posted', AdventureLog.last.status 
  end

 
  test "should show adventure log" do
    get adventure_log_path(@adventure_log)  
    assert_response :success
    assert_not_nil assigns(:adventure_log)  
  end

  test "should post adventure log" do
    get post_log_adventure_log_path(@adventure_log)  
    @adventure_log.reload  
    assert_equal 'Posted', @adventure_log.status  
    assert_redirected_to adventure_logs_path  
  end

 
  test "should get share_with_logs" do
    get share_with_path(@adventure_log)  
    assert_response :success
    assert_select 'form'  
  end


  test "should share adventure log with selected users" do
    user = users(:admin)  
    assert_difference '@adventure_log.shared_users.count', 1 do
      post share_with_people_path(@adventure_log), params: { user_ids: [user.id] }
    end
    assert_redirected_to adventure_logs_path
    assert_equal 'Adventure log shared successfully with selected users!', flash[:notice]
  end






  test "should get community_feed" do
    get community_feed_path 
    assert_response :success
    assert_not_nil assigns(:shared_logs)  
  end


  test "should show no shared logs message when none are shared" do
    @user.shared_logs.destroy_all 
    get community_feed_path
    assert_response :success
    assert_select 'p', 'No shared logs found. Start exploring adventures!'  
  end


  test "should create a comment on an adventure log" do
    assert_difference '@adventure_log.comments.count', 1 do
      post log_comments_path(@adventure_log), params: { comment: { content: "Great adventure!" } }
    end
    assert_redirected_to community_feed_path
    assert_equal 'Comment added successfully!', flash[:notice]  
  end


  test "should show an error when comment creation fails" do
    post log_comments_path(@adventure_log), params: { comment: { content: "" } }  
    assert_redirected_to community_feed_path
  end

 
  test "should show comments for a specific adventure log" do
    get adventure_log_comments_path(@adventure_log)  
    assert_response :success
    assert_not_nil assigns(:comments)  
    assert_select 'div.comment', @adventure_log.comments.count  
  end






  test "should get recommendations" do
    get recommendations_path  
    assert_response :success
    assert_not_nil assigns(:dragons)  
  end

  test "should show no dragons available message when no dragons are present" do
  
    WishlistItem.delete_all  
    CartItem.delete_all  
    Review.delete_all  
    Dragon.delete_all  
  
    get recommendations_path
    assert_response :success
    assert_select 'p', 'No dragons available for recommendations.'  
  end
  
  





  test "should get new request page" do
    get new_requests_path
    assert_response :success
    assert_select 'h1', 'Create Request Assistance'  
  end

  test "should create request successfully" do
    assert_difference('Request.count', 1) do
      post post_requests_path, params: { request: { name: 'Help with dragon', purchaseitem: 'Dragon Wings', query: 'What is the price?', city: 'Dragon City', state: 'Fantasy', zipcode: '12345' } }
    end
    assert_redirected_to chrono_dragon_path  
    assert_equal 'Request created successfully!', flash[:success]
  end


  test "should not create request with invalid parameters" do
    post post_requests_path, params: { request: { name: '', purchaseitem: '', query: '', city: '', state: '', zipcode: '' } }
    assert_template :request_assistance 
  end


  test "should get track request page" do
    get track_request_path
    assert_response :success
    assert_select 'h3', 'Admin Feedback:'  
  end

 
  test "should show no requests message when none exist" do
 
    Request.delete_all

    get track_request_path
    assert_response :success
    assert_select 'p', 'You have no requests yet.'  
  end
  






  test "should create address with valid parameters" do
    post create_address_path, params: { address: @valid_address_params }
    assert_redirected_to payment_path(address_id: Address.last.id) 
    follow_redirect!
    assert_match 'Address details saved successfully.', flash[:notice]
  end

  test "should not create address with invalid parameters" do
    post create_address_path, params: { address: @invalid_address_params }
    assert_template :new  
    assert_select '.invalid-feedback', text: 'Please enter your street address.' 
  end

  test "should get address form page" do
    get address_path  
    assert_response :success
    assert_select 'h3', 'Add new address:' 
  end

  test "should show existing addresses when available" do
    @address = addresses(:address_one)  
    get checkout_path 
    assert_response :success
    assert_select '.card-text', text: @address.street_address
    assert_select '.card-text', text: @address.city
    assert_select '.card-text', text: @address.state
    assert_select '.card-text', text: @address.zipcode
  end

  test "should show no address message when no addresses are available" do
    
    address = addresses(:address_one)  
    
    address.orders.destroy_all
    
    
    address.destroy
    
    
    get checkout_path  
    
    
    assert_select "p", "No address available"
  end
  
  
  









  test "should get payment page" do
    get payment_path  
    assert_response :success
    assert_select 'h1', 'Chrono Dragons'
  end

  test "should create payment with valid parameters" do
    post create_payment_path, params: {
      payment: {
        card_type: "Visa",
        card_number: 4111,  
        expiry_month: 12,   
        expiry_year: 2025   
      }
    }
  
    
    assert_redirected_to review_order_path
    follow_redirect!
    assert_select 'p', text: 'Payment details saved successfully.'
    
    
    payment = Payment.last
    assert_equal "Visa", payment.card_type
    assert_equal 4111, payment.card_number
    assert_equal Date.new(2025, 12, 31), payment.expiry_date
  end
  

  test "should not create payment with invalid parameters" do
    user = users(:one)
    sign_in user
  
   
    invalid_payment_params = {
      payment: {
        card_type: 'Visa',
        card_number: '4111',
        expiry_month: '13', 
        expiry_year: '2025',
      }
    }
  
   
    post create_payment_path, params: invalid_payment_params
  
   
    assert_response :unprocessable_entity
    assert_includes flash[:alert], 'Invalid expiry date'
  end
  
  
  

  test "should create order after payment" do
 
    user = users(:one)  
  
    
    sign_in user
  
  
    payment_params = {
      payment: {
        card_type: 'Visa',
        card_number: '4111',
        expiry_month: '12',  
        expiry_year: '2025',  
      }
    }
  

    post create_payment_path, params: payment_params
  
    
    assert_redirected_to review_order_path
    follow_redirect!
  
    
    assert_equal 'Visa', Payment.last.card_type
    assert_equal '4111', Payment.last.card_number
    assert_equal '12', Payment.last.expiry_month
    assert_equal '2025', Payment.last.expiry_year
  end
  

  test "should fail to create order with invalid payment" do
   
    user = users(:one)
    sign_in user
  
   
    invalid_payment_params = {
      payment: {
        card_type: 'Visa',
        card_number: '4111111111111111',
        expiry_month: '13',  # Invalid month
        expiry_year: '2025',
      }
    }
  
    post create_payment_path, params: invalid_payment_params
  
   
    assert_response :unprocessable_entity  
  
 
    assert_includes flash[:alert], 'Invalid expiry date'
  end
  
  
  
  


  test "should get purchase history and show orders for logged-in user" do
   
    get orders_path

   
    assert_response :success

    
    assert_includes assigns(:orders), @order_1
    assert_includes assigns(:orders), @order_2

    
    assert_template :purchase_history
  end









  test "should create order using previous order items" do
    get review_order_path(address_id: @address.id, payment_id: @payment.id, order_id: @prev_order.id)

    assert_response :success
    assert_template :review_order

   
    new_order = Order.last
    assert_equal @user, new_order.user
    assert_equal @address, new_order.address
    assert_equal @payment, new_order.payment
    assert_equal "Pending", new_order.status
    assert_equal @prev_order.order_items.count, new_order.order_items.count
  end

  test "should create order using cart items when no previous order is provided" do
    get review_order_path(address_id: @address.id, payment_id: @payment.id)

    assert_response :success
    assert_template :review_order

    
    new_order = Order.last
    assert_equal @user, new_order.user
    assert_equal @address, new_order.address
    assert_equal @payment, new_order.payment
    assert_equal "Pending", new_order.status
    assert_equal @cart.cart_items.count, new_order.order_items.count

    
    @cart.cart_items.each do |cart_item|
      order_item = new_order.order_items.find_by(dragon: cart_item.dragon)
      assert_not_nil order_item
      assert_equal cart_item.quantity, order_item.quantity
    end
  end

  test "should render error when order creation fails" do
   
    Order.any_instance.stubs(:save).returns(false)
  
    get review_order_path(address_id: @address.id, payment_id: @payment.id)
  
    assert_response :success
    assert_template :error_occurred
    assert_equal "There was an issue processing your order.", flash[:alert]
  end







  test "should fetch shared logs for community feed" do
    get community_feed_path
  
    assert_response :success
    assert_template :community_feed
  
    
    shared_logs = assigns(:shared_logs)
    assert_includes shared_logs, @shared_log
    assert_not shared_logs.empty?
  end

  test "should show notice if no shared logs are available" do
    
    @user.shared_logs.destroy_all

    get community_feed_path

    assert_response :success
    assert_template :community_feed
    assert_equal 'No adventure logs have been shared with you yet.', flash[:notice]
  end

  test "should create a comment for a shared log" do
    assert_difference '@shared_log.comments.count', 1 do
      post log_comments_path(@shared_log), params: { comment: { content: "Great adventure!" } }
    end

    assert_redirected_to community_feed_path
    assert_equal 'Comment added successfully!', flash[:notice]
  end

  test "should not create a comment if adventure log is not found" do
    post log_comments_path(adventure_log_id: 'nonexistent_id'), params: { comment: { content: "Great adventure!" } }

    assert_redirected_to community_feed_path
    assert_equal 'Adventure log not found.', flash[:alert]
  end

  test "should not create a comment with invalid parameters" do
    assert_no_difference '@shared_log.comments.count' do
      post log_comments_path(@shared_log), params: { comment: { content: "" } }
    end

    assert_redirected_to community_feed_path
    assert_match /Content can't be blank/, flash[:alert]
  end
end



