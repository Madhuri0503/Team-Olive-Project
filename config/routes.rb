Rails.application.routes.draw do

  # Devise routes for user sign-in, sign-up, sign-out, etc.
  devise_for :users

  # Root route
  root "chrono_dragon#index"

  # Route for the home page
  get 'home', to: 'chrono_dragon#index', as: 'chrono_dragon'

  # Route for showing dragon details
  get 'dragons/:id', to: 'chrono_dragon#show', as: 'dragon'

  # Route for Filters
  get 'filters', to: 'chrono_dragon#filters', as: 'filters'

  # Route for Sort By
  get 'sort', to: 'chrono_dragon#sort', as: 'sort'

  post '/wishlist_items', to: 'chrono_dragon#create_wishlist', as: 'add_to_wishlist'

  # Route for viewing the wishlist
  get '/Wishlist', to: 'chrono_dragon#index_wishlist', as: 'wishlist'

  # Route for removing a dragon from the wishlist
  delete '/wishlist_items/:id', to: 'chrono_dragon#destroy_wishlist', as: 'remove_from_wishlist'

  post '/cart_items', to: 'chrono_dragon#create_cart', as: 'add_to_cart'
  # Route for viewing the cart
  get '/cart', to: 'chrono_dragon#index_cart', as: 'cart'

  # Route for removing a dragon from the cart
  delete '/cart_items/:id', to: 'chrono_dragon#destroy_cart', as: 'remove_from_cart'
  patch '/cart_items/:id/update', to: 'chrono_dragon#update', as: 'update_cart'

  get '/checkout', to: 'chrono_dragon#checkout', as: 'checkout'

  
  get '/dragons/:dragon_id/reviews/new', to: 'chrono_dragon#new_review', as: 'new_review'
  post '/dragons/:dragon_id/reviews ', to: 'chrono_dragon#create_review', as: 'reviews'


  
 get 'dragons/:id/request_assistance', to: 'chrono_dragon#request_assistance', as: 'request_assistance'
#orders
get 'orders', to: 'chrono_dragon#index_order', as: 'orders'
get 'orders/:id', to: 'chrono_dragon#show_order', as: 'order'

get 'order/address', to: 'chrono_dragon#address', as: 'address'
post 'create_address', to: 'chrono_dragon#create_address', as:'create_address'
get 'order/payment', to: 'chrono_dragon#payment', as: 'payment'
post 'create_payment', to: 'chrono_dragon#create_payment', as:'create_payment'
get 'order/review_order', to: 'chrono_dragon#dragon_review', as: 'review_order'
get 'order/:id/order_confirmation', to: 'chrono_dragon#place_order', as: 'order_confirmation'

 #adventure logs:

 # Route to display all adventure logs
  get '/adventure_logs', to: 'chrono_dragon#index_logs', as: 'adventure_logs'

  # Route to show the form for creating a new adventure log
  get '/adventure_logs/new', to: 'chrono_dragon#new_logs', as: 'new_adventure_log'

  # Route to create a new adventure log
  post '/adventure_logs', to: 'chrono_dragon#create_logs', as: 'create_logs'

  # Route to show a specific adventure log
  get '/adventure_logs/:id', to: 'chrono_dragon#show_logs', as: 'adventure_log'
  get '/adventure_logs/:id/post_log', to: 'chrono_dragon#post_log_logs', as: 'post_log'
  get '/adventure_logs/:id/post_log', to: 'adventure_logs#post_log_logs', as: 'post_log_adventure_log'

  get '/adventure_logs/:id/share_with', to: 'chrono_dragon#share_with_logs', as: 'share_with'
  post '/adventure_logs/:id/share_with_people', to: 'chrono_dragon#share_with_people_logs', as: 'share_with_people'


 
    get 'community_feed', to: 'chrono_dragon#community_feed', as: 'community_feed'
    # Create comment route
    post '/community_feed/:adventure_log_id/comments', to: 'chrono_dragon#create_comment', as: 'log_comments'
    get '/adventure_logs/:adventure_log_id/comments', to: 'chrono_dragon#comments', as: 'adventure_log_comments'
    
get 'recommendations', to: 'chrono_dragon#recommendations', as: 'recommendations'
get '/sales', to: 'chrono_dragon#sales', as: 'sales'

#admin routes
get '/admin_home', to: 'admin#index', as: 'admin_home'
namespace :admin do
    resources :dragons, only: [:index, :new, :create, :edit, :update, :destroy, :admin_orders]
  end

get 'admin_home/new', to: 'admin#new', as: 'new_dragon'
post 'admin_home/new', to: 'admin#create', as: 'create_dragon'

#request assistance routes 
 get '/requests/new', to: 'chrono_dragon#new_requests', as: 'new_requests'
  post '/requests ', to: 'chrono_dragon#post_requests', as: 'post_requests'

get 'admin_home/:id/edit', to: 'admin#edit_dragon', as: 'edit_dragon'
patch 'admin_home/:id', to: 'admin#update_dragon', as: 'update_dragon'

get 'admin_home/:id', to: 'admin#show_dragon', as: 'show_dragon'
delete 'admin_home/:id', to: 'admin#destroy'
 #patch 'admin_home/:id', to: 'admin#update_dragon', as: 'update_dragon'
get 'admin_orders', to: 'admin#admin_orders', as: 'admin_orders'

get '/track_request', to: 'chrono_dragon#track_request', as: 'track_request'

get 'all_requests', to: 'admin#all_requests', as: 'all_requests'  # Admin view for all requests

patch '/all_requests/:id/update_status', to: 'admin#update_status', as: 'update_status_request'
get 'all_requests/:id/feedback', to: 'admin#request_feedback', as: 'request_feedback'
post 'all_requests/:id/feedback', to: 'admin#create_feedback', as: 'create_feedback'
end
