# Sample API structure (REST)

You can implement this with:

- **Node.js + Express/NestJS**
- **Supabase Edge Functions**
- **Firebase Cloud Functions**

## Modules

```
api/
  auth/
    POST /auth/signup
    POST /auth/login
    POST /auth/google
  users/
    GET  /users            (admin)
    PATCH /users/:id/block (admin)
  catalog/
    GET  /categories
    GET  /products
    GET  /products/:id
    POST /products         (seller/admin)
    PATCH /products/:id    (seller/admin)
    DELETE /products/:id   (seller/admin)
    POST /products/:id/images (seller/admin)
  cart/
    GET  /cart
    POST /cart/items
    PATCH /cart/items/:id
    DELETE /cart/items/:id
  wishlist/
    GET  /wishlist
    POST /wishlist/items
    DELETE /wishlist/items/:productId
  orders/
    POST /orders
    GET  /orders           (customer)
    GET  /orders/inbox     (seller)
    PATCH /orders/:id/status (seller/admin)
  payments/
    POST /payments/intents (create intent / order payment)
    POST /payments/webhook (verify + store transaction)
  analytics/
    GET /analytics/summary (admin)
```

## Key production notes

- **Auth**: issue short-lived access tokens; use refresh tokens; store roles server-side.
- **RBAC**: enforce on server + database (never only in UI).
- **Payments**:
  - Razorpay: create order on server, verify signature, store transaction.
  - Stripe: create payment intent on server, confirm on client, handle webhooks.
- **Images**: store in object storage (Supabase Storage/S3), store URLs in DB.
- **Offline**: cache product lists + cart locally; reconcile on reconnect.

