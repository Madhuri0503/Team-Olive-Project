class ChronoDragonController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  # Action to display the list of dragons with optional filters, search, and sorting
  before_action :set_dragon_review, only: [:new_review, :create_review]
  before_action :set_adventure_log, only: [:show_logs, :post_log_logs, :share_with_logs, :share_with_people_logs]
  
  def index
    # Get distinct values for sizes and abilities for the filters
    @sizes = Dragon.distinct.pluck(:size)
    @abilities = Dragon.distinct.pluck(:ability)

    # Start with all dragons
    @dragons = Dragon.all

    # Apply search if query is provided
    if params[:query].present?
      @dragons = @dragons.where("name ILIKE ?", "%#{params[:query]}%")
    end

    # Apply size filters if provided
    if params[:sizes].present?
      @dragons = @dragons.where(size: params[:sizes])
    end

    # Apply ability filters if provided
    if params[:abilities].present?
      @dragons = @dragons.where(ability: params[:abilities])
    end

    # Apply price range filters if provided
    if params[:min_price].present? || params[:max_price].present?
      min_price = params[:min_price].to_f if params[:min_price].present?
      max_price = params[:max_price].to_f if params[:max_price].present?
      @dragons = @dragons.where(price: (min_price || 0)..(max_price || Float::INFINITY))
    end

  end
  def sales
    @dragons = Dragon.all
  end
  # Action to display a single dragon's details
  def show
    @dragon = Dragon.find(params[:id])
    render "View_Dragon" # Explicitly render the custom view file
  rescue ActiveRecord::RecordNotFound
    redirect_to chrono_dragon_path, alert: "Dragon not found"
  end
    #sreeya

def create_wishlist
  @dragon = Dragon.find(params[:dragon_id])  # Find the selected dragon by its ID

  # Check if the dragon is already in the wishlist
  if current_user.wishlist_items.exists?(dragon: @dragon)
    flash[:alert] = 'This dragon is already in your wishlist.'  # Set an alert if the dragon is already in the wishlist
  else
    # Create a new wishlist item if the dragon is not already in the wishlist
    @wishlist_item = current_user.wishlist_items.new(dragon: @dragon)

    if @wishlist_item.save
      flash[:notice] = 'Dragon added to your wishlist!'  # Set flash notice
    else
      flash[:alert] = 'Unable to add dragon to wishlist.'  # Set error flash
    end
    
  end

  # Stay on the same page, redirect to the referring page
  redirect_back(fallback_location: chrono_dragon_path(@dragon))  # Redirect back to the previous page
end
# Display the wishlist

def index_wishlist
  @wishlist_items = current_user.wishlist_items.includes(:dragon)  # Include dragon data to avoid N+1 queries
  render 'Wishlist'
end

# Remove a dragon from the wishlist
def destroy_wishlist
  @wishlist_item = current_user.wishlist_items.find(params[:id])  # Find the wishlist item by ID
  @wishlist_item.destroy  # Delete the wishlist item

  redirect_to wishlist_path, notice: 'Dragon removed from your wishlist.'
end



  # Display the cart items
  def index_cart
    @cart_items = []
    cart = current_user.cart  # Retrieve the cart associated with the current user
    if cart
      @cart_items = cart.cart_items.includes(:dragon)  # Fetch the cart items with dragons
    end
    render :cart  # Render the cart page
  end

  # Add a dragon to the cart
  def create_cart
    @dragon = Dragon.find(params[:dragon_id])  # Find the selected dragon by its ID
    cart = current_user.cart || current_user.create_cart  # Find or create the user's cart

    # Find the cart item associated with the dragon
    cart_item = cart.cart_items.find_by(dragon: @dragon)

    if cart_item
      cart_item.quantity += 1  # Increment the quantity if the dragon is already in the cart
    else
      # Create a new cart item if the dragon is not already in the cart
      cart_item = cart.cart_items.build(dragon: @dragon, quantity: 1)
    end

    if cart_item.save
      flash[:success] = "#{@dragon.name} has been added to the cart."  # Flash message on successful add
    else
      flash.now[:error] = "Failed adding dragon to the cart."  # Error message if saving fails
    end
    
    # Redirect back to the previous page
    redirect_back(fallback_location: chrono_dragon_path)
  end

  # Remove a dragon from the cart
  def destroy_cart
    cart_item = CartItem.find(params[:id])  # Find the cart item by ID

    if cart_item.cart == current_user.cart  # Ensure the cart item belongs to the current user's cart
      cart_item.destroy  # Destroy the cart item
      flash[:success] = "#{cart_item.dragon.name} has been removed from the cart."  # Flash message on success
    else
      flash[:error] = "Failed removing the dragon from the cart."  # Error message if removal fails
    end

    redirect_to cart_path  # Redirect to the cart page
  end

  # Update the quantity of a dragon in the cart
  def update
    cart_item = CartItem.find(params[:id])  # Find the cart item by ID

    if cart_item.update(quantity: params[:quantity].to_i)  # Update the quantity
      flash[:success] = "Cart updated successfully!"  # Success message
    else
      flash[:error] = "Failed to update cart."  # Error message if the update fails
    end

    redirect_to cart_path  # Redirect to the cart page
  end

def checkout
  @cart_items = CartItem.includes(:dragon) # Fetch all cart items
  @total_price = @cart_items.sum { |item| item.quantity * item.dragon.price }
end
def order_confirmation
  render 'order_confirmation'
end

def new_review
  @dragon = Dragon.find(params[:dragon_id]) # Fetch the dragon by its ID
  @review = @dragon.reviews.new             # Create a new review associated with the dragon
  render 'Review'                           # Use the correct view file name
end

  #Action to handle review creation
  def create_review
    @dragon = Dragon.find(params[:dragon_id]) # Fetch the dragon by its ID
    @review = @dragon.reviews.new(review_params)
 
    if @review.save
      flash[:success] = 'Review posted successfully!'
      redirect_to dragon_path(@dragon) # Redirect to the dragon's details page
    else
      flash[:alert] = 'Error adding review. Please check your input.'
      redirect_to new_review_path(dragon_id: @dragon.id)
    end
  end
 

 
  def review_params
    params.require(:review).permit(:rating, :content)
  end
 
 
 

  # Find the dragon based on the dragon_id parameter
  def set_dragon_review
    @dragon = Dragon.find_by(id: params[:dragon_id])
    unless @dragon
      redirect_to chrono_dragon_path, alert: "Dragon not found."
    end
  end

  # Strong parameters for review
  def review_params
    params.require(:review).permit(:rating, :content)
  end
  #LOGSSSSSSSSSSSSSSSSSS


  # Action to list all adventure logs
  
  def index_logs
    @adventure_logs = current_user.adventure_logs.all # This ensures the variable is set properly
  end
  # Action to show the form for creating a new adventure log
  def new_logs
    @adventure_log = AdventureLog.new
  end

  # Action to create a new adventure log
  def create_logs
    @adventure_log = current_user.adventure_logs.new(adventure_log_params)
    
    # Check which button was clicked
    if params[:save]
      @adventure_log.status = 'Draft'  # Save as draft
    elsif params[:post]
      @adventure_log.status = 'Posted'  # Post the log
    end

    if @adventure_log.save
      redirect_to adventure_logs_path, notice: 'Adventure log created successfully.'
    else
      flash[:alert] = 'There was an error creating your adventure log.'
      render :new_logs 
    end
  end

  # Action to show a specific adventure log
  def show_logs
    @adventure_log = current_user.adventure_logs.find_by(id: params[:id])
  
  unless @adventure_log
    redirect_to adventure_logs_path, alert: 'You are not authorized to view this log.'
  end
  end

  def share_with_logs
    # @adventure_log is already set by set_adventure_log
    @users = User.where.not(id: current_user.id) # Fetch all users except the current user
  end
  
  def share_with_people_logs
    @adventure_log = current_user.adventure_logs.find_by(id: params[:id])
    if @adventure_log
      selected_user_ids = params[:user_ids] || []
      selected_users = User.where(id: selected_user_ids)
  
      # Assign selected users to the shared_users association
      @adventure_log.shared_users = selected_users
  
      flash[:notice] = 'Adventure log shared successfully with selected users!'
      redirect_to adventure_logs_path
    else
      redirect_to adventure_logs_path, alert: 'You are not authorized to share this log.'
    end
  end

def set_adventure_log
  @adventure_log = current_user.adventure_logs.find_by(id: params[:id])
  unless @adventure_log
    redirect_to adventure_logs_path, alert: 'Adventure log not found or unauthorized access.'
  end
end

def post_log_logs
  # Change the log status to "Posted"
  @adventure_log = current_user.adventure_logs.find_by(id: params[:id])

if @adventure_log && @adventure_log.update(status: 'Posted')
  redirect_to adventure_logs_path, notice: 'Adventure log posted successfully.'
else
  redirect_to adventure_logs_path, alert: 'You are not authorized to post this log.'
end
end

# Strong parameters for adventure log creation
def adventure_log_params
  params.require(:adventure_log).permit(:name, :description, :date, :location)
end

#community feed
def community_feed
  # Fetch all logs shared with the current user
  @shared_logs = current_user.shared_logs.includes(:user, comments: :user)
  # Optional: Handle case when no logs are shared
  if @shared_logs.empty?
    flash.now[:notice] = 'No adventure logs have been shared with you yet.'
  end

  @comment = Comment.new # Instantiate a new comment for the form
end

def create_comment
  Rails.logger.debug "PARAMS: #{params.inspect}"

  @adventure_log = AdventureLog.find_by(id: params[:adventure_log_id])

  unless @adventure_log
    redirect_to community_feed_path, alert: 'Adventure log not found.'
    return
  end

  @comment = @adventure_log.comments.build(comment_params.merge(user: current_user))
  if @comment.save
    redirect_to community_feed_path, notice: 'Comment added successfully!'
  else
    redirect_to community_feed_path, alert: @comment.errors.full_messages.to_sentence
  end
end



def comment_params
  params.require(:comment).permit(:content)
end

def comments
  @adventure_log = AdventureLog.find_by(id: params[:adventure_log_id])
  if @adventure_log.nil?
    redirect_to adventure_logs_path, alert: 'Adventure log not found.'
    return
  end

  @comments = @adventure_log.comments.includes(:user)
end
  
#Orders
def index_order
  @orders = current_user.orders.order(created_at: :desc)
  render :purchase_history
end

def show_order
  @order = Order.find(params[:id])
  render :view_order
end

def address
  @address = Address.new
  @addresses = current_user.addresses
  @dragons = current_user.dragons
  render :checkout
end

def create_address
  @address = current_user.addresses.new(params.require(:address).permit(:street_address, :city, :state, :zipcode))

  if @address.save
    #Handle reorder action
    if params[:address][:order_id].present?
      redirect_path = payment_path(address_id: @address.id, order_id: params[:address][:order_id])
    else
      redirect_path = payment_path(address_id: @address.id)
    end
    redirect_to redirect_path, notice: 'Address details saved successfully.'
  else
    render :new #Render the new template if there are validation errors
  end
end

def payment
  @payment = Payment.new
  @payments = current_user.payments 
  @dragons = current_user.dragons
  render :payment
end

def create_payment
  expiry_month = params[:payment][:expiry_month]
  expiry_year = params[:payment][:expiry_year]

  # Create a new expiry date from the month and year, and set to the end of the selected month
  expiry_date = Date.new(expiry_year.to_i, expiry_month.to_i).end_of_month

  # Create the payment for the current user with the calculated expiry_date
  @payment = current_user.payments.new(payment_params.merge(expiry_date: expiry_date))

  if @payment.save
    # Handle reorder action based on the presence of dragon_id and order_id
    if params[:payment][:dragon_id].present?
      # Redirect to the review page for the dragon payment if dragon_id is provided
      redirect_path = review_order_path(address_id: params[:payment][:address_id], payment_id: @payment.id, dragon_id: params[:payment][:dragon_id])
    else
      # Otherwise, redirect to the review page without dragon_id
      redirect_path = review_order_path(address_id: params[:payment][:address_id], payment_id: @payment.id)
    end
    redirect_to redirect_path, notice: 'Payment details saved successfully.'
  else
    # If validation fails, re-render the form to allow user to fix errors
    render :new
  end
end

# Strong parameters method to whitelist allowed attributes
def payment_params
  params.require(:payment).permit(:card_type, :card_number)
end

def dragon_review
  @address = Address.find(params[:address_id])
  @payment = Payment.find(params[:payment_id])

  # Handle reorder action
  if params[:order_id].present?
    @prev_order = Order.find(params[:order_id])
  end

  # Assuming current_user is available and represents the user
  @order = Order.new(user: current_user, address: @address, payment: @payment, status: "Pending")

  # Create order items based on the previous order or cart items
  if @prev_order.present?
    # If there's a previous order, use its items
    @prev_order.order_items.each do |item|
      @order_item = @order.order_items.build(
        dragon: item.dragon,
        quantity: item.quantity
      )
      @order_item.save
    end
  else
    # Iterate over each item in the user's cart
    current_user.cart.cart_items.each do |cart_item|
      # Create an order item for each cart item
      @order_item = @order.order_items.build(
          dragon: cart_item.dragon,
          quantity: cart_item.quantity
        )
        # Associate the order item with the order
        @order_item.save
      end
    end
  

  # Save the order
  if @order.save
    render :review_order
  else
    flash[:alert] = "There was an issue processing your order."
    render :error_occurred
  end
end

def place_order
  @order = Order.find(params[:id])
  @order.status = 'Placed'

  if @order.save
    # Empty the user's cart once the order is placed, or handle reorder logic.
    if params[:reorder] == "false"
      current_user.cart.cart_items.destroy_all
    end
    render :order_confirmation
  else
    redirect_to review_order_path(@order), notice: 'Error occurred while placing the order. Please try again later.'
  end
end
def recommendations
    # Example: Fetch the first dragon on sale (you can modify this logic)
    @dragons = Dragon.all  end

    def community_feed
      # Fetch all logs shared with the current user
      @shared_logs = current_user.shared_logs.includes(:user, comments: :user)
      # Optional: Handle case when no logs are shared
      if @shared_logs.empty?
        flash.now[:notice] = 'No adventure logs have been shared with you yet.'
      end
    
      @comment = Comment.new # Instantiate a new comment for the form
    end
    
    def create_comment
      Rails.logger.debug "PARAMS: #{params.inspect}"
    
      @adventure_log = AdventureLog.find_by(id: params[:adventure_log_id])
    
      unless @adventure_log
        redirect_to community_feed_path, alert: 'Adventure log not found.'
        return
      end
    
      @comment = @adventure_log.comments.build(comment_params.merge(user: current_user))
    
      if @comment.save
        redirect_to community_feed_path, notice: 'Comment added successfully!'
      else
        redirect_to community_feed_path, alert: @comment.errors.full_messages.to_sentence
      end
    end
    
    
    
    def comment_params
      params.require(:comment).permit(:content)
    end  

    def new_requests
      @request = Request.new
      render 'request_assistance'
    end

    def post_requests
      @request = Request.new(request_params)
      @request.user = current_user
      if @request.save
        flash[:success] = "Request created successfully!"
        redirect_to chrono_dragon_path
      else
        flash.now[:error] = @request.errors.full_messages.join(", ")
        render :request_assistance
    end
end

def track_request
  @requests = Request.where(user: current_user)
  render 'track_request'
end
def request_params
  params.require(:request).permit(:name, :purchaseitem, :query, :city, :state, :zipcode)
end  

end
