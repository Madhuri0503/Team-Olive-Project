class AdminController < ApplicationController
  before_action :authenticate_admin!  # Ensure the user is logged in as an admin (use your own authentication method)
  before_action :set_dragon, only: [:edit, :update, :destroy]
  
  # Action to show all dragons
  def index
    @dragons = Dragon.all
    render :admin_home
  end
  def show_dragon
    @dragon = Dragon.find(params[:id])
  end
  # Action to show the form for creating a new dragon
  def new
    @dragon = Dragon.new
    render :new
  end

  # Action to create a new dragon
  def create
    @dragon = Dragon.new(dragon_params)
    if @dragon.save
      flash[:success] = "Dragon created successfully!"
      redirect_to admin_home_path
    else
      flash.now[:error] = @dragon.errors.full_messages.join(", ")
      render :new
end
end

  # Action to show the form for editing an existing dragon
  def edit_dragon
    @dragon = Dragon.find(params[:id])
    render :edit
    end
    def update_status
      @request = Request.find(params[:id]) # Find the request by its ID
      if @request.update(status: 'completed') # Update the status to "completed"
        redirect_to all_requests_path, notice: 'Request marked as completed.'
      else
        redirect_to all_requests_path, alert: 'Failed to update the status.'
      end
    end
  def update_dragon
    @dragon = Dragon.find(params[:id])
    if @dragon.update(dragon_params)
      flash[:success] = 'Dragon Updation Successful!'
      redirect_to admin_home_path
    else
      flash.now[:error] = "Dragon updation failed: #{@dragon.errors.full_messages.join(', ')}"
      render :edit, status: :unprocessable_entity
    end
  end

  # Action to delete an existing dragon
  def destroy
    @dragon = Dragon.find(params[:id])
    @dragon.destroy
    flash[:success] = 'The dragon was successfully destroyed.'
    redirect_to admin_home_path, status: :see_other
  end

  def admin_orders
    @orders = Order.includes(:user, :order_items).order(created_at: :desc)
  end

  def all_requests
    @requests = Request.includes(:user)  # Fetch all requests or filter based on status, etc.
  end

  def feedback
    @request = Request.find_by(id: params[:id]) # Find the request by its ID
  
    unless @request
      redirect_to all_requests_path, alert: 'Request not found.'
      return
    end
  
    @feedback = Feedback.new # Instantiate a new Feedback object for the form
  end
  
  def create_feedback
    Rails.logger.debug "PARAMS: #{params.inspect}"
  
    # Find the request by ID
    @request = Request.find_by(id: params[:id])
  
    # If request not found, redirect with an alert
    unless @request
      redirect_to all_requests_path, alert: 'Post Submitted.'
      return
    end
  
    # Build a new feedback for the request, associating it with the current user
    @feedback = @request.feedbacks.build(feedback_params.merge(user: current_user))
  
    # Attempt to save the feedback
    if @feedback.save
      redirect_to request_feedback_path(@request), notice: 'Feedback submitted successfully!'
    else
      redirect_to request_feedback_path(@request), alert: @feedback.errors.full_messages.to_sentence
    end
  end
  
  def request_feedback
    @request = Request.find_by(id: params[:id]) # Use find_by to prevent raising an error
  
    unless @request
      redirect_to all_requests_path, alert: 'Request not found.'
      return
    end
  
    @feedbacks = @request.feedbacks.includes(:user)
  end
  
  
  def feedback_params
    params.require(:feedback).permit(:content) # Make sure :content is allowed
  end
    
  
    # Set dragon by ID for edit, update, and destroy actions
    def set_dragon
      @dragon = Dragon.find(params[:id])
    end
  
    # Strong parameters for dragon
    def dragon_params
      params.require(:dragon).permit(:name, :size, :speed, :ability, :price, :on_sale)
    end
   
end
