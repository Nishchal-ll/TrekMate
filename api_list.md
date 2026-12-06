# Celtic Trekking – Mobile App REST API Index (`v1`)

Base URL: `/api/v1` (e.g. `http://127.0.0.1:8000/api/v1` local, `https://celtictrekking.com/api/v1` production)

> Canonical protected portal routes use `/api/v1/trekker/*`. Backward-compatible `/api/v1/customer/*` aliases remain active and resolve identically.

| Category | Endpoint | HTTP Method | Auth Required | Description |
| :--- | :--- | :--- | :--- | :--- |
| **App Bootstrap** | `/api/v1/home` | `GET` | Public | Initial mobile home payload: active hero slides, destinations, featured reviews, popular treks, and core contact settings. |
| **Trekker Auth** | `/api/v1/auth/register` | `POST` | Public | Register a new trekker account and receive a Sanctum Bearer token (`201`). |
| **Trekker Auth** | `/api/v1/auth/login` | `POST` | Public | Authenticate a trekker with email & password and issue a Sanctum Bearer token (`200`). |
| **Trekker Auth** | `/api/v1/auth/me` | `GET` | Yes (`Bearer`) | Retrieve the currently authenticated trekker profile. |
| **Trekker Auth** | `/api/v1/auth/logout` | `POST` | Yes (`Bearer`) | Revoke the active Sanctum access token (`200`). |
| **Trekker Profile** | `/api/v1/trekker/profile` | `PUT` | Yes (`Bearer`) | Update trekker name, email, and phone *(alias: `/api/v1/customer/profile`)*. |
| **Trekker Profile** | `/api/v1/trekker/avatar` | `POST` | Yes (`Bearer`) | Upload/replace trekker profile photo (`multipart/form-data`, `avatar`, max 5 MB) *(alias: `/api/v1/customer/avatar`)*. |
| **Trekker Profile** | `/api/v1/trekker/password` | `PUT` | Yes (`Bearer`) | Change trekker password after verifying `current_password` *(alias: `/api/v1/customer/password`)*. |
| **Trekker Bookings** | `/api/v1/trekker/bookings` | `GET` | Yes (`Bearer`) | List the authenticated trekker's bookings with pagination *(alias: `/api/v1/customer/bookings`)*. |
| **Trekker Bookings** | `/api/v1/trekker/bookings` | `POST` | Yes (`Bearer`) | Create a fixed-departure or custom-date booking *(alias: `/api/v1/customer/bookings`)*. |
| **Trekker Bookings** | `/api/v1/trekker/bookings/{id}` | `GET` | Yes (`Bearer`) | View details of a single booking owned by the trekker *(alias: `/api/v1/customer/bookings/{id}`)*. |
| **Trekker Bookings** | `/api/v1/trekker/bookings/{id}/cancel` | `POST` | Yes (`Bearer`) | Cancel an active (`pending`/`confirmed`) booking and restore departure spots *(alias: `/api/v1/customer/bookings/{id}/cancel`)*. |
| **Trekker Inquiries** | `/api/v1/trekker/messages` | `GET` | Yes (`Bearer`) | List inquiries submitted by the authenticated trekker *(alias: `/api/v1/customer/messages`)*. |
| **Trekker Inquiries** | `/api/v1/trekker/messages/{id}` | `GET` | Yes (`Bearer`) | View a specific inquiry submitted by the trekker *(alias: `/api/v1/customer/messages/{id}`)*. |
| **Trekker Reviews** | `/api/v1/trekker/reviews` | `GET` | Yes (`Bearer`) | List reviews submitted by the trekker along with moderation status *(alias: `/api/v1/customer/reviews`)*. |
| **Destinations** | `/api/v1/destinations` | `GET` | Public | List destinations with search, counts, pagination (`?all=1` supported), and full image URLs. |
| **Destinations** | `/api/v1/destinations/{slug}` | `GET` | Public | Destination details, circuits, associated treks, and departures. |
| **Destinations** | `/api/v1/destinations/{slug}/treks` | `GET` | Public | List trek packages belonging to a destination. |
| **Treks & Itineraries** | `/api/v1/treks` | `GET` | Public | List treks with `?search`, `?destination_id`, `?destination_slug`, `?has_departures=1`, pagination / `?all=1`. |
| **Treks & Itineraries** | `/api/v1/treks/{slug}` | `GET` | Public | Full trek details including structured `parsed_circuits` (metrics, day-by-day `timeline`, `map_waypoints`, `elevation_profile`), `faqs`, and `departures`. |
| **Fixed Departures** | `/api/v1/departures` | `GET` | Public | Global fixed-departure feed across countries with `?destination`, `?month`, `?filter=this_month\|next_month`, `?search`, calendar list & regional footnotes. |
| **Fixed Departures** | `/api/v1/treks/{slug}/departures` | `GET` | Public | Upcoming available backend departure slots (`spots_available > 0`) for a specific trek. |
| **Agency & Info** | `/api/v1/agency` | `GET` | Public | About Celtic Agency: story copy, quick facts, milestones, ethics highlights, pull quote, slider photos, and active `team_members`. |
| **Agency & Info** | `/api/v1/faqs` | `GET` | Public | Active FAQs (filterable with `?trek_id=` or `?general_only=1`). |
| **Agency & Info** | `/api/v1/legal` | `GET` | Public | Terms & Conditions (`rates`, `bookings`, `insurance`) and Legal Notice (`custom_html` & structured blocks). |
| **Contact & Newsletter** | `/api/v1/contact/info` | `GET` | Public | Kathmandu office address, hours, Uddhav & Krishna Raj phone/WhatsApp links, social URLs, and map embed. |
| **Contact & Newsletter** | `/api/v1/contact/send` | `POST` | Optional | Submit a trek inquiry or contact message (auto-links trekker if Bearer token sent). |
| **Contact & Newsletter** | `/api/v1/newsletter/subscribe` | `POST` | Public | Subscribe email address for monthly fixed-departure alerts. |
| **Reviews & Ratings** | `/api/v1/reviews` | `GET` | Public | List approved reviews (`?trek_id`, `?destination_id`, `?rating`, `?search`, `?per_page`, `?all=1`) *(alias: `/api/v1/testimonials`)*. |
| **Reviews & Ratings** | `/api/v1/reviews/{id}` | `GET` | Public | Retrieve single approved review details. |
| **Reviews & Ratings** | `/api/v1/reviews` | `POST` | Optional | Submit a review (`multipart/form-data` avatar or JSON) stored with moderation status (`is_approved = false`). |

---

## HTTP Status Codes Reference

| Status Code | Meaning | Usage |
| :--- | :--- | :--- |
| `200 OK` | Success | Standard success for `GET`, profile/password updates, logout, cancellation, and idempotent newsletter re-subscription. |
| `201 Created` | Created | Resource created (`POST /auth/register`, `POST /trekker/bookings`, `POST /contact/send`, `POST /reviews`, `POST /newsletter/subscribe`). |
| `401 Unauthorized` | Unauthenticated | Missing/expired Bearer token or invalid login credentials. |
| `403 Forbidden` | Forbidden | Inactive/blocked trekker account or non-customer token accessing trekker routes. |
| `404 Not Found` | Not Found | Unknown destination/trek slug or record not owned by authenticated trekker. |
| `422 Unprocessable` | Validation / Business Error | Field validation errors, sold-out/past departures, missing preferred start date, or non-cancellable booking status. |
| `500 Server Error` | Server Error | Unexpected internal exception. |
