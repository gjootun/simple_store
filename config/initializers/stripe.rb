# Stripe sandbox ("test mode") keys. Get yours from https://dashboard.stripe.com/test/apikeys
# and put the secret key (it starts with sk_test_) in the STRIPE_SECRET_KEY environment variable.
# Test card number: 4242 4242 4242 4242, any future expiry date, any CVC.
Stripe.api_key = ENV["STRIPE_SECRET_KEY"]
