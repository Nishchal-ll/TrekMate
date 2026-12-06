# Celtic Trekking Mobile App REST API (`v1`) Specification

Complete mobile integration reference for the **Celtic Trekking REST API (`v1`)** powering Flutter, React Native, iOS, and Android trek discovery and booking apps.

---

## 1. Conventions & Standards

### Base URLs & Headers
- **Local Development:** `http://127.0.0.1:8000/api/v1`
- **Production:** `https://celtictrekking.com/api/v1`
- **Required Headers:**
  - `Accept: application/json`
  - `Content-Type: application/json` (or `multipart/form-data` for `/trekker/avatar` and `/reviews` file uploads)
  - `Authorization: Bearer <token>` on all protected routes

### Multi-Language Support (`en` / `fr`)
`SetLocale` middleware automatically applies localization on every `/api/v1/*` request using:
1. Query parameter: `?locale=fr` or `?locale=en`
2. HTTP header: `Accept-Language: fr` or `Accept-Language: en`

Translatable fields (`name`, `description`, `itinerary`, `question`, `answer`, `role`, `content`, `location`) resolve dynamically to the requested language while explicit `_en` and `_fr` attributes are preserved where applicable.

### Image & Media URLs
- Resolved image URLs (`image_url`, `logo_url`, `avatar_url`, `slider_images`, `gallery`) are returned as full HTTP/HTTPS URLs (e.g. `https://celtictrekking.com/storage/nepal.jpg`) pointing to `/storage/...` (matching the server's `public/storage` symlink). Render directly in mobile components (`Image.network`, `FastImage`).

### Standard Response Envelopes
All endpoints share a consistent JSON envelope:

**Success (`200` / `201`):**
```json
{
  "success": true,
  "message": "Optional human-readable summary",
  "data": {},
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 15,
    "total": 1
  }
}
```

**Validation / Business Error (`422`):**
```json
{
  "message": "The given data was invalid.",
  "errors": {
    "persons": ["Only 2 spot(s) remaining on this departure."]
  }
}
```

**Auth / Not Found (`401`, `403`, `404`):**
```json
{
  "success": false,
  "message": "Booking not found."
}
```

---

## 2. Authentication APIs (`/api/v1/auth/*`)

### 2.1 Register Trekker (`POST /api/v1/auth/register`) — Public
Creates a record in `customers`, issues a Sanctum Bearer token, and returns both `trekker` and `customer` keys for forward/backward compatibility.

**Request:**
```json
{
  "name": "Marie Curie",
  "email": "marie@example.com",
  "phone": "+33 6 12 34 56 78",
  "password": "SecurePassword123!",
  "password_confirmation": "SecurePassword123!",
  "device_name": "iPhone 15 Pro"
}
```

**Response (`201 Created`):**
```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "trekker": {
      "id": 12,
      "name": "Marie Curie",
      "email": "marie@example.com",
      "phone": "+33 6 12 34 56 78",
      "avatar": null,
      "avatar_url": null,
      "is_active": true,
      "created_at": "2026-12-01T16:40:00.000000Z",
      "updated_at": "2026-12-01T16:40:00.000000Z"
    },
    "customer": { "...same as trekker..." },
    "token": "1|xK9pQ2...",
    "token_type": "Bearer"
  }
}
```

### 2.2 Login (`POST /api/v1/auth/login`) — Public
**Request:** `{ "email": "customer@celtictrekking.com", "password": "password", "device_name": "Flutter App" }`
- `200 OK`: Returns `data.trekker`, `data.customer`, `data.token`, `data.token_type`.
- `401 Unauthorized`: Bad credentials.
- `403 Forbidden`: Deactivated account (`is_active = false`).

### 2.3 Current Trekker (`GET /api/v1/auth/me`) — Bearer Required
Returns `200 OK` with `data.trekker` and `data.customer`.

### 2.4 Logout (`POST /api/v1/auth/logout`) — Bearer Required
Revokes the active Bearer token (`200 OK`).

---

## 3. Trekker Profile & Account (`/api/v1/trekker/*`)

> Canonical endpoints use `/api/v1/trekker/*`. Identical aliases under `/api/v1/customer/*` remain active.

- **`PUT /api/v1/trekker/profile`** (`Bearer`): `{ "name": "...", "email": "...", "phone": "..." }` -> Returns updated `trekker` profile (`200 OK`).
- **`POST /api/v1/trekker/avatar`** (`Bearer`, `multipart/form-data`): Field `avatar` (`image`, max 5 MB). Saves under `customers/avatars` on `public` storage disk and returns updated `avatar_url` (`200 OK`).
- **`PUT /api/v1/trekker/password`** (`Bearer`): `{ "current_password": "...", "password": "...", "password_confirmation": "..." }` (`200 OK`, `422` if `current_password` mismatches).
- **`GET /api/v1/trekker/messages`** & **`GET /api/v1/trekker/messages/{id}`** (`Bearer`): Paginated inquiry history scoped to authenticated trekker (`404` for other trekkers' messages).
- **`GET /api/v1/trekker/reviews`** (`Bearer`): Paginated reviews submitted by the trekker, including `status` (`approved` / `pending_moderation`).

---

## 4. Home Bootstrap & Catalog (`/home`, `/destinations`, `/treks`)

### 4.1 App Bootstrap Feed (`GET /api/v1/home`) — Public
Single launch request returning hero slides, ordered countries (`Nepal`, `Tibet`, then alphabetical), featured reviews, popular trek keywords, and basic office info.

**Response (`200 OK`):**
```json
{
  "success": true,
  "data": {
    "slides": [
      {
        "id": 1,
        "title": "Chitwan",
        "subtitle": "Discover the oldest national park in Nepal",
        "link": "/trekking/nepal",
        "button_text": "OUR TREKKING IN NEPAL",
        "image": "http://127.0.0.1:8000/storage/Chitwan1.jpg",
        "image_url": "http://127.0.0.1:8000/storage/Chitwan1.jpg",
        "order": 1
      }
    ],
    "destinations": [
      {
        "id": 1,
        "name": "Nepal",
        "slug": "nepal",
        "image_url": "http://127.0.0.1:8000/storage/nepal.jpg",
        "treks_count": 1,
        "circuits_count": 0
      }
    ],
    "featured_testimonials": [],
    "popular_treks": ["Annapurna Tower", "Langtang/Gosaikund/Helambu"],
    "site": {
      "name": "Celtic Trekking",
      "tagline": "Adventure",
      "logo_url": "http://127.0.0.1:8000/storage/logo.png",
      "phone": "+977-1-4701205",
      "email": "office@celtictrekking.com"
    }
  }
}
```

### 4.2 Destinations (`GET /api/v1/destinations`, `/{slug}`, `/{slug}/treks`) — Public
- `GET /api/v1/destinations?search=nepal&all=1` (or paginated `per_page=15`).
- `GET /api/v1/destinations/{slug}`: Accepts `slug` or numeric `id`. Returns destination metadata, `circuits`, and nested `treks` with `departures`.
- `GET /api/v1/destinations/{slug}/treks`: Lists treks belonging to `{slug}`.

### 4.3 Treks & Structured Itineraries (`GET /api/v1/treks`, `/{slug}`) — Public
- `GET /api/v1/treks`: Filters: `?search=`, `?destination_id=`, `?destination_slug=nepal`, `?has_departures=1`, `?per_page=15`, `?all=1`.
- `GET /api/v1/treks/{slug}`: Accepts `slug` or numeric `id`. Returns complete trek details including:
  - **`parsed_circuits`:** Structured array of trek circuits extracted from itinerary content—each containing `name`, `slug`, `overview`, `metrics` (`duration`, `max_altitude`, `difficulty`, `accommodation`, `meals`, `season`), `timeline` (`day`, `label`, `title`, `altitude`, `duration`, `description`), `map_waypoints` (`name`, `lat`, `lng`, `day`), and `elevation_profile` (`day`, `meters`).
  - **`faqs`:** Active trek-specific FAQs (`id`, `question`, `answer`, `order`).
  - **`departures`:** Departure slots (`price` is `null` unless configured in Admin; `spots_available`, `formatted_date_range`, `is_available`).
  - **`gallery`:** Array of absolute image URLs.

---

## 5. Fixed Departures & Booking Engine

### 5.1 Global Fixed Departures Schedule (`GET /api/v1/departures`) — Public
Returns upcoming scheduled departures across all countries (combining Admin `Departure` records and legacy schedule entries), ready for both **list tabs** and **mobile calendar UI**.

- **Query Parameters:**
  - `destination` *(string, optional)*: `nepal`, `tibet`, `morocco`, `romania`, or `all`.
  - `month` *(string, optional)*: `YYYY-MM` (e.g. `2026-12`).
  - `filter` *(string, optional)*: Shortcut `'this_month'` or `'next_month'`.
  - `search` *(string, optional)*: Case-insensitive trek/circuit name filter.

**Response (`200 OK`):**
```json
{
  "success": true,
  "data": {
    "groups": [
      {
        "id": 1,
        "name": "Nepal",
        "slug": "nepal",
        "footnote": "All dates shown above correspond to a departure date from Kathmandu...",
        "circuits": [
          {
            "name": "Langtang",
            "subtitle": "8 days",
            "trek_id": 4,
            "dates": [
              {
                "departure_id": 7,
                "trek_id": 4,
                "raw_date": "07 Dec – 21 Dec 2026",
                "iso_date": "2026-12-07",
                "default_start_date": "2026-12-07",
                "month_key": "2026-12",
                "month_abbr": "DEC",
                "day_num": "7",
                "price": null,
                "status_code": "confirmed",
                "status": "Confirmed departure",
                "is_bookable": true
              }
            ]
          }
        ]
      }
    ],
    "departures": [ "...flattened calendar event objects..." ],
    "months": [ { "key": "2026-12", "label": "December 2026", "count": 5 } ],
    "current_month": { "key": "2026-12", "label": "December 2026" },
    "next_month": { "key": "2027-01", "label": "January 2027" },
    "footnotes": { "nepal": "All dates shown above..." }
  }
}
```

### 5.2 Trek-Specific Departures (`GET /api/v1/treks/{slug}/departures`) — Public
Returns upcoming available backend `Departure` records (`departure_date > today` and `spots_available > 0`) for `{slug}` (`404` if trek missing).

### 5.3 List My Bookings (`GET /api/v1/trekker/bookings`) — Bearer Required
Paginated (`?per_page=15`) list of bookings owned by the authenticated trekker, ordered newest first, with eager-loaded `trek` and `departure`.

### 5.4 Create Booking (`POST /api/v1/trekker/bookings`) — Bearer Required
Books either a **scheduled fixed departure** (`departure_id`) or a **custom private date** (`preferred_start_date`). When `departure_id` is supplied, `BookingService` locks the departure row inside a DB transaction, decrements `spots_available` atomically, sets `price_per_person = departure.price`, and sets `total_price = departure.price * persons` (`null` if price is on request).

**Request Payload:**
```json
{
  "trek_id": 4,
  "departure_id": 7,
  "preferred_start_date": null,
  "circuit_name": "Annapurna Circuit",
  "persons": 2,
  "currency": "EUR",
  "emergency_contact": "Alex +33 6 00 11 22 33",
  "special_requests": "Vegetarian meals"
}
```

- **Rules:**
  - `trek_id`: required, exists in `treks`.
  - `departure_id`: nullable, exists in `departures` (must belong to `trek_id`, be in the future, and have `spots_available >= persons`).
  - `preferred_start_date`: nullable (`date`, `after_or_equal:today`); required if `departure_id` is omitted.
  - `circuit_name`: optional string; when supplied, `[Circuit: <name>]` is prepended to `special_requests`.
  - `persons`: integer `1..50`.

**Response (`201 Created`):**
```json
{
  "success": true,
  "message": "Booking created successfully.",
  "data": {
    "id": 15,
    "booking_reference": "CT-2026-A7K9M2",
    "customer_id": 1,
    "trek_id": 4,
    "departure_id": 7,
    "preferred_start_date": "2026-12-07",
    "persons": 2,
    "price_per_person": null,
    "total_price": null,
    "currency": "EUR",
    "status": "pending",
    "payment_status": "unpaid",
    "special_requests": "[Circuit: Annapurna Circuit]\nVegetarian meals",
    "emergency_contact": "Alex +33 6 00 11 22 33",
    "is_cancellable": true,
    "cancelled_at": null,
    "cancellation_reason": null,
    "created_at": "2026-12-01T16:45:00.000000Z",
    "updated_at": "2026-12-01T16:45:00.000000Z"
  }
}
```

### 5.5 Booking Details (`GET /api/v1/trekker/bookings/{id}`) — Bearer Required
Returns single booking details if owned by authenticated trekker; otherwise `404`.

### 5.6 Cancel Booking (`POST /api/v1/trekker/bookings/{id}/cancel`) — Bearer Required
Cancels a `pending` or `confirmed` booking inside a DB transaction, sets `status = "cancelled"`, records `cancelled_at` & optional `reason`, and increments `departure.spots_available` back by `persons`. Returns `422` if already `cancelled` or `completed`.

**Request:** `{ "reason": "Flight rescheduled" }`

---

## 6. Agency, FAQs, Legal, Contact & Reviews

### 6.1 About Celtic Agency (`GET /api/v1/agency`) — Public
Returns `title`, `intro_content`, `ethics_content`, `pull_quote`, `slider_caption`, `top_stats[]`, `milestones[]`, `quick_facts[]`, `ethics_highlights[]`, `slider_images[]` (absolute URLs), and active `team_members[]` (`id`, `name`, `role`, `languages`, `initials`, `badge_color`, `avatar_url`, `email`, `phone`).

### 6.2 FAQs (`GET /api/v1/faqs`) — Public
- Query params: `?trek_id=4` (for a specific trek) or `?general_only=1` (general agency FAQs). Returns sorted active FAQ items (`id`, `trek_id`, `question`, `answer`, `order`).

### 6.3 Contact Information (`GET /api/v1/contact/info`) — Public
Returns `site_name`, `address`, `address_line_2`, `phone`, `email`, `opening_time`, `closing_time`, `working_days`, `contacts[]` (Uddhav Pokharel & Krishna Raj Giri with direct phone + localized prefilled `whatsapp_url`), `social_links[]` (`instagram`, `twitter`, `youtube`), and `map_embed`.

### 6.4 Legal Notice & Terms (`GET /api/v1/legal`) — Public
Returns localized `terms` (`rates`, `bookings`, `insurance`) and `legal_notice` (`custom_html` when customized in Admin + structured `blocks[]` array with icon, title, and paragraphs).

### 6.5 Submit Contact Inquiry (`POST /api/v1/contact/send`) — Optional Auth
If Bearer token is present (`auth('sanctum')->user()`), automatically attaches `customer_id` and falls back to trekker's `name`, `email`, `phone`. Infers `destination_id` from `trek_id` if omitted and emails Admin (`201 Created`).

### 6.6 Subscribe Newsletter (`POST /api/v1/newsletter/subscribe`) — Public
Request: `{ "email": "trekker@example.com" }`. Returns `201` on new subscription or `200` if already subscribed (`{ email, locale, already_subscribed }`).

### 6.7 Reviews & Testimonials (`GET /api/v1/reviews`, `/{id}`, `POST`) — Public / Optional Auth
- `GET /api/v1/reviews` (alias `/api/v1/testimonials`): Filters `trek_id`, `destination_id`, `rating`, `search`, `per_page`, `all=1`.
- `GET /api/v1/reviews/{id}`: Single approved review (`404` if unapproved/missing).
- `POST /api/v1/reviews`: Submit review (`content` required; optional `name`, `email`, `location`, `trek_id`, `rating` 1-5, `trek_date`, `avatar` image file or URL). Saved with `is_approved = false`.

---

## 7. End-to-End Mobile App Flow (cURL)

```bash
# 1. Authenticate & store token
curl -X POST "http://127.0.0.1:8000/api/v1/auth/login" \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"email":"customer@celtictrekking.com","password":"password","device_name":"Mobile App"}'

# 2. Fetch launch home data (in French)
curl -X GET "http://127.0.0.1:8000/api/v1/home?locale=fr" -H "Accept: application/json"

# 3. Inspect Nepal trek details + structured day-by-day itineraries & waypoints
curl -X GET "http://127.0.0.1:8000/api/v1/treks/nepal" -H "Accept: application/json"

# 4. Browse upcoming departures for Nepal
curl -X GET "http://127.0.0.1:8000/api/v1/departures?destination=nepal&filter=this_month" \
  -H "Accept: application/json"

# 5. Create a booking
curl -X POST "http://127.0.0.1:8000/api/v1/trekker/bookings" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"trek_id":4,"departure_id":7,"circuit_name":"Annapurna Circuit","persons":2,"emergency_contact":"Sam +33612345678"}'

# 6. Fetch agency team, FAQs, legal terms & contact info
curl -X GET "http://127.0.0.1:8000/api/v1/agency" -H "Accept: application/json"
curl -X GET "http://127.0.0.1:8000/api/v1/contact/info" -H "Accept: application/json"
curl -X GET "http://127.0.0.1:8000/api/v1/legal" -H "Accept: application/json"
```
