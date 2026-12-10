# CoffeeApp 

Hi, I'm Saumya Shah. This is my first iOS app: a coffee ordering app I designed screen by screen and then built with SwiftUI and Supabase. I'd love to hear what you think. https://www.linkedin.com/in/saumya-shah-9b957a306/)

You log in with your phone number, customise your drink, play a short game to win a discount, slide to pay, and follow your order until it's delivered. Regular customers get a free coffee on every seventh order.


##  App Screenshots

<p align="center">
  <img src="Screenshots/onboarding.PNG" width="250" />
  <img src="Screenshots/home.PNG" width="250" />
  <img src="Screenshots/menu.PNG" width="250" />
</p>

<p align="center">
  <img src="Screenshots/game_result.PNG" width="250" />
  <img src="Screenshots/order_placed.PNG" width="250" />
</p>


## Why I built it

Ordering apps tend to look alike: stock photos, a long list of items, and a box where you type a coupon code. I wanted to see what a coffee app would feel like if it were designed for people my age, and if small moments like choosing a drink or paying were enjoyable rather than just functional.

A few decisions came out of that:

- **Illustrated stickers instead of photos.** Every drink and snack has its own sticker on a coloured tile. They are easy to recognise, and they keep the whole app consistent.
- **A slide to pay.** Checkout uses the same slide gesture as the onboarding screen, so the first and last moments of the app feel connected.
- **Discounts you earn.** Instead of typing a code, you play Bean Toss, a five-throw game. Your score decides your discount. I haven't come across many ordering apps that do this, and it was the idea I most wanted to try.

## Features

- Phone number login with a one-time code
- A menu of drinks and snacks, with size, milk and add-on options
- A cart that updates the price as you build your order
- **Bean Toss:** five throws, ten points per catch. A score of 20 wins 10% off, 30 wins 15%, 40 wins 20%, and a perfect 50 wins 30%. You can play once per order.
- **Cup streak:** each order adds a cup. After six orders, your seventh order includes one free coffee of your choice: pick any drink in your cart and it's on the house (one cup, drinks only). It works alongside a Bean Toss discount, and then the streak starts again.
- A slide-to-pay checkout and an order confirmation screen
- Automatic delivery: between 5 and 10 minutes after you order, the order is marked as delivered
- A profile screen with your details and order history

## How it's built

The app is written in SwiftUI and organised by feature, with a simple structure of models, views and view models. Supabase provides the backend: phone login, a Postgres database and a scheduled job for delivery. The database setup is in the `supabase/` folder.

| Table | What it stores |
|---|---|
| `users` | Each person's name and phone number |
| `products` | The menu, with prices, categories and sizes |
| `orders` | One row per order, with totals, coupon and delivery status |
| `cart_items` | The product lines in a cart or an order |
| `coupons` | Coupon codes and their rules |
| `add_ons` | Extras such as vanilla syrup, with prices |
| `game_rewards` | Each Bean Toss play and the coupon it earned |

I made a few choices on purpose to keep the app trustworthy. The database owns the money: prices, discounts, tax and totals are calculated on the server, and the cart in the app is only a preview. Row level security keeps each user's cart, orders and rewards private. Delivery doesn't depend on the phone either. When an order is placed, the database picks a random delivery time between 5 and 10 minutes, and a scheduled job marks it delivered even if the app is closed. Game coupons and the free coffee are checked on the server too, so they can't be faked from the app.

## How I got here

I started with design. I redesigned an existing coffee app from scratch: onboarding, login, menu, product details, cart, checkout, order confirmation and profile. Real photos made the app feel generic, so I replaced them with illustrated stickers and added a mascot to the first screen.

The coupon screen took several attempts. Nothing I designed looked right next to the rest of the app, which led me to replace the typed code with the game. I kept the original design saved for later.

Once the screens were settled, I built them in SwiftUI, then connected Supabase for login and data. Moving delivery into the backend, and then protecting the game and the free coffee on the server, were the parts that taught me the most about how real apps are structured.

## What I learned

- Designing first made the coding much clearer, because I always knew what each screen needed to do.
- The backend deserves as much care as the interface. Deciding who is allowed to change what prevented many problems.
- Small details, like the stickers, the animation and the slide gesture, are what make an app feel finished.

## What's next

- A typed coupon option alongside the game
- Live order tracking on the lock screen
- Favourites and one-tap reorder
- Push notifications when an order is delivered

## Tech

Swift and SwiftUI (iOS 16 and later), Supabase (phone authentication, Postgres, row level security, scheduled jobs with `pg_cron`, Realtime) and supabase-swift.

The app needs a Supabase project to run. The project URL and key live in a `Secrets.swift` file that isn't uploaded; `Secrets.example.swift.txt` shows the format.

## Credits

Fonts: Bricolage Grotesque and DM Sans from Google Fonts, used under the SIL Open Font License. Illustrations and mascot: created for this project.
