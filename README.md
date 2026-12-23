# 🛒 Voice-Driven E-Commerce Platform

A full-stack e-commerce web application with a **hands-free voice control layer**, so shoppers can browse, manage their cart and wishlist, place orders, and even write product reviews just by speaking.

Built as a graduation project.

<p align="center">
  <a href="Docs/videos/voishop-desktop.mp4?raw=true"><img src="Docs/videos/voishop-desktop.webp" width="74%" alt="VoiShop on a desktop in dark mode: a category picked, a product opened by saying item one, added to the cart, then check out and orders by voice"></a>
  <a href="Docs/videos/voishop-phone.mp4?raw=true"><img src="Docs/videos/voishop-phone.webp" width="23.4%" alt="VoiShop on a phone in dark mode: the same path from the home page to checkout and order history, by tap and by voice"></a>
</p>

The previews are silent. Select one to download the full video with sound: [desktop](Docs/videos/voishop-desktop.mp4?raw=true), [phone](Docs/videos/voishop-phone.mp4?raw=true). The shopper, address and orders in them are placeholders.

---

## ✨ Features

- **Product catalog** with categories (Electronics, Groceries, Wearings)
- **Shopping cart**, **wishlist**, and **order history**
- **User accounts**: registration, login (JWT authentication), profile, saved addresses
- **Admin dashboard** for managing products, categories, orders, users, and reviews, plus analytics
- **Checkout and order management** (place order, view orders, cancel pending orders)
- **Product reviews** with ratings, titles, comments, and recommendations
- **Voice control**: navigate and operate the whole store by speaking (see [Voice Commands](#-voice-commands))

---

## 🧰 Tech Stack

| Layer     | Technology                                        |
|-----------|---------------------------------------------------|
| Frontend  | Next.js, React, react-hot-toast, React Context    |
| Backend   | Java, Spring Boot, Spring Security (JWT), Maven, Swagger |
| Database  | MySQL                                             |
| Voice     | Speech recognition via the Web Speech API (Google speech service in Chrome) |

---

## 📁 Project Structure

```
.
├── BACKEND/
│   ├── demo/                          # Spring Boot application (Maven)
│   │   ├── assets/                    # Product images (Clothes, Electronics, Groceries)
│   │   ├── src/main/java/com/example/ecodb/
│   │   │   ├── config/                # Security, Swagger, web and async config, startup database check
│   │   │   ├── Controller/            # REST controllers (auth, products, cart, orders, ...)
│   │   │   ├── dto/                   # Request / response objects
│   │   │   ├── exception/             # Global exception handling
│   │   │   ├── Model/                 # JPA entities
│   │   │   ├── Repository/            # Spring Data repositories
│   │   │   ├── security/              # JWT authentication
│   │   │   ├── Service/               # Business logic (+ impl/)
│   │   │   └── util/
│   │   ├── src/main/resources/
│   │   │   ├── application.properties       # MySQL, JWT, mail, upload and logging settings
│   │   │   ├── application-test.properties  # In-memory H2 database used by the tests
│   │   │   └── db/migration/          # Flyway scripts: V1 schema, V2 seed data (run automatically)
│   │   ├── src/test/java/             # Spring Boot context test
│   │   ├── pom.xml                    # Maven build
│   │   └── mvnw / mvnw.cmd            # Maven wrapper (no Maven install needed)
│   └── uploads/products/              # Product images served at /uploads/products/...
├── DATABASE/
│   ├── DataBase.sql                   # Standalone copy of the schema + seed (optional, for manual resets)
│   ├── FinalGPSchema.mwb              # MySQL Workbench model
│   └── MysqlSchema.png, class digram.png, Schemas/   # Database and class diagrams
└── ecommerce/                         # Next.js frontend
    ├── components/                    # UI components (Navbar, Cart, Reviews, SpeechController, ...)
    ├── context/                       # Global state (StateContext)
    ├── lib/                           # API client and utilities
    ├── pages/
    │   ├── admin/                     # Admin dashboard (analytics, products, orders, users, ...)
    │   ├── order/, order-confirmation/, product/
    │   └── index, login, register, profile, orders, wishlist, checkout, search, ...
    ├── public/                        # Static assets
    ├── styles/                        # CSS modules and global styles
    ├── utils/speechUtils.js
    ├── .env.local                     # NEXT_PUBLIC_API_URL (backend address)
    ├── next.config.mjs
    └── package.json
```

---

## 🚀 Getting Started

### Prerequisites

- Java 17+ (JDK)
- No Maven install needed: the project ships with the Maven wrapper (`mvnw`)
- Node.js 18+ and npm
- MySQL 8+
- A Chromium-based browser (Chrome recommended) with a working microphone

### 1. Database

Only MySQL needs to be running; **the backend creates and seeds the database itself** on first start, using [Flyway](https://flywaydb.org/):

1. The connection URL has `createDatabaseIfNotExist=true`, so an empty `ecodb` database is created if missing.
2. Flyway runs the scripts in `BACKEND/demo/src/main/resources/db/migration/`:
   - `V1__create_schema.sql`: creates the tables
   - `V2__seed_data.sql`: loads the categories, the 40 products (their images are already in `BACKEND/uploads/products/`) and three admin accounts
3. Flyway records each script in a `flyway_schema_history` table, so it runs **only once**. Restarting the backend never duplicates or overwrites data.

On startup the log shows `Database ready: 3 categories, 3 admins, 40 products`.

Seeded admin accounts:

| Email                | Password   |
|----------------------|------------|
| `admin1@ecodb.com`   | `admin123` |
| `admin2@ecodb.com`   | `admin123` |
| `newadmin@ecodb.com` | `admin123` |

Customer accounts are created through the **Register** page.

#### How Flyway decides what to run

**Order comes from the file name.** `V1__create_schema.sql` is version `1`, `V2__seed_data.sql` is version `2` (the text after the two underscores is just a description). Versions are compared as numbers, so `V10` runs after `V9`, and `V1.1` would run between `V1` and `V2`.

**What already ran comes from the `flyway_schema_history` table.** On every startup, before Hibernate or any app code, Flyway checks the database:

| What Flyway finds | What it does |
|---|---|
| A `flyway_schema_history` table | Reads the current version from it and runs only newer scripts (normally none: `No migration necessary`) |
| No history table and **no tables at all** | New database: runs `V1` then `V2` and records both in the history table |
| No history table but **existing tables** (e.g. an `ecodb` loaded from `DATABASE/DataBase.sql`) | Records the database as version `2` without running anything, so your data is left untouched |

The last row is set by two settings in `application.properties`:

```properties
spring.flyway.baseline-on-migrate=true   # accept a database that already has tables
spring.flyway.baseline-version=2         # and record it as version 2 (V1 + V2 already applied)
```

Flyway only checks whether **tables** exist; it never looks at the data. A database that has the tables but no rows (for example, one created earlier by Hibernate) is still recorded as version 2 and does not get the seed. In that case the startup log shows `Seed data missing...`; reset the database as below.

Flyway also stores a checksum of every script it ran and compares it on each startup, which is why an already-applied script must never be edited.

**Reset to the original data:** drop the database (`DROP DATABASE ecodb;`) and restart the backend.

**Changing the schema or seed data later:** add a new script such as `V3__add_discount_column.sql` to `db/migration/`. Never edit a script that has already run: Flyway checks them and refuses to start if one changed. Hibernate is set to `ddl-auto=validate`, so it checks that the entities match the tables but never changes them itself.

### 2. Backend (Spring Boot + Maven)

The backend's `BACKEND/demo/src/main/resources/application.properties` is already configured for a local MySQL on `localhost:3306`. If your MySQL username or password differ from the ones in that file, update `spring.datasource.username` / `spring.datasource.password` there.

```bash
cd BACKEND/demo
./mvnw spring-boot:run          # Windows (PowerShell / CMD): .\mvnw.cmd spring-boot:run
```

The first run downloads Maven and the project dependencies, so it takes a few minutes. After that:

- API: `http://localhost:8080`
- Swagger UI (interactive API docs): `http://localhost:8080/swagger-ui.html`
- Product images: served from `BACKEND/uploads/` at `http://localhost:8080/uploads/...`

> `spring-boot:run` runs the app from the `BACKEND/` folder so it finds the `uploads/` images. If you start the app another way (e.g. from your IDE), set the working directory to `BACKEND/`, or product images will not load.

Other useful commands (from `BACKEND/demo`):

```bash
./mvnw test       # run the tests (uses an in-memory H2 database, no MySQL needed)
./mvnw package    # build a runnable jar into target/
cd .. && java -jar demo/target/demo-0.0.1-SNAPSHOT.jar   # run the jar from BACKEND/ (see note above)
```

### 3. Frontend (Next.js)

The frontend's `.env.local` is already included and points `NEXT_PUBLIC_API_URL` at the local backend, so you can start right away. Start the backend first.

```bash
cd ecommerce
npm install     # needed on first run and after pulling changes to package.json
npm run dev
```

Open `http://localhost:3000`.

> `node_modules/` and `.next/` (Next.js's build cache) are generated locally and are excluded from git by `ecommerce/.gitignore`, so running the app does not create changes to commit. The backend's build output (`BACKEND/demo/target/`) is excluded the same way.

### Troubleshooting

- **Product images don't show:** the backend is not running from `BACKEND/` (see the note in step 2).
- **Backend fails with `Communications link failure` / `Access denied`:** MySQL is not running, or the username/password in `application.properties` are wrong.
- **Backend fails with `Validate failed: Migrations have failed validation` / `checksum mismatch`:** a script in `db/migration/` that already ran was edited. Undo the edit and put the change in a new `V3__...sql` script, or reset the database (see step 1).
- **Log shows `Seed data missing...` (no products in the store):** the database had tables but no data when Flyway first saw it. Drop it (`DROP DATABASE ecodb;`) and restart the backend.
- **Backend fails with `Schema-validation: missing column/table`:** an entity was changed without a matching migration. Add a `V3__...sql` script that makes the same change to the tables.
- **Port already in use:** another app is using `8080` (backend) or `3000` (frontend). Stop it, or pick another port: for the backend change `server.port` in `application.properties` (and update `NEXT_PUBLIC_API_URL` in `ecommerce/.env.local` to match); for the frontend run `npm run dev -- -p 3001`.
- **Voice control does nothing:** use Chrome, allow microphone access, and open the site on `localhost` (speech recognition needs a secure context).

---

## 🎤 Voice Commands

The voice controller (`SpeechController`) listens continuously once the page loads and shows a pulsing 🎤 indicator with the live transcript. **Allow microphone access** when your browser asks.

### Scrolling & navigation

| Say                      | What it does                                     |
|--------------------------|--------------------------------------------------|
| `scroll down`            | Starts continuous smooth scrolling down          |
| `scroll up`              | Starts continuous smooth scrolling up            |
| `stop`                   | Stops scrolling                                  |
| `top`                    | Jumps to the top of the page                     |
| `bottom`                 | Jumps to the bottom of the page                  |
| `back`                   | Goes to the previous page                        |
| `home` / `all products`  | Goes to the home page and shows all products     |

### Browsing products

| Say                                    | What it does                                  |
|----------------------------------------|-----------------------------------------------|
| `electronics`                          | Filters to the Electronics category           |
| `groceries` / `grocery`                | Filters to the Groceries category            |
| `wearings`                             | Filters to the Wearings category             |
| `item <number>` (e.g. `item three`)    | Opens the product with that number (1–20)     |

### Product page & cart

| Say                              | What it does                                         |
|----------------------------------|------------------------------------------------------|
| `plus` / `minus`                 | Increases / decreases the product quantity           |
| `add`                            | Adds the current product to the cart                 |
| `shopping`                       | Opens the shopping cart                              |
| `remove <number>`                | Removes the cart item at that position (1–10)        |
| `close`                          | Closes the cart and the user dropdown menu           |
| `check out`                      | Clicks the checkout button in the cart               |
| `make order` / `place order`     | Places the order on the checkout page                |

### Wishlist

| Say                     | What it does                                                                  |
|-------------------------|-------------------------------------------------------------------------------|
| `list`                  | Opens the wishlist page                                                       |
| `like <number>`         | Adds the numbered product to the wishlist (listing and product pages)         |
| `unlike <number>`       | Removes the numbered product from the wishlist                                |
| `add all`               | Adds every wishlist item to the cart (navigates to the wishlist if needed)    |

### Orders

| Say                      | What it does                                                    |
|--------------------------|-----------------------------------------------------------------|
| `orders`                 | Opens the orders page                                           |
| `view all orders`        | Opens the full order list                                       |
| `view <number>`          | Opens the details of the numbered order (on the orders page)    |
| `cancel order`           | Cancels the order on the order-details page (pending orders)    |
| `cancel <number>`        | Cancels the numbered order from the orders page                 |

### Account & forms

| Say                                   | What it does                                                         |
|---------------------------------------|----------------------------------------------------------------------|
| `menu`                                | Opens the user menu (goes to login if signed out)                    |
| `profile`                             | Opens the profile page                                               |
| `register` / `sign up`                | Opens the registration page                                          |
| `sign in` / `login`                   | Opens the login page                                                 |
| `first name`, `last name`             | Focuses that form field                                              |
| `email`                               | Focuses the email field                                              |
| `email <name>`                        | Focuses the email field and fills a sample address (`<name>.doe@example.com`) |
| `password`, `confirm password`        | Focuses the password / confirm-password field                        |
| `refresh`                             | Clears the field currently focused                                   |
| `exit` / `unfocus`                    | Leaves the focused input field                                       |

**Dictation:** when a text field is focused, anything you say is typed into it (password and email fields are intentionally excluded). Say `exit` to leave the field and return to command mode.

### Writing a review by voice

1. Say **`review`** to open the review form.
2. **Rating:** say a number from one to five.
3. **Title:** just speak, and your words are added to the title. Say **`next section`** when done.
4. **Comment:** just speak, and your words are added to the comment. Say **`next section`** when done.
5. **Recommendation:** say **`yes`** or **`no`**.
6. Say **`submit`** to post the review.

While reviewing, **`clear`** wipes the current text and **`cancel`** exits the review. An on-screen panel shows the current step and available commands.

### How the voice layer works

- Uses the browser's `SpeechRecognition` API in continuous mode with interim results, and automatically restarts if the recognizer stops.
- **Transcript cleanup:** removes repeated words and stuttered phrases (regex plus Levenshtein-based similarity) so dictated text stays clean.
- **Duplicate protection:** repeated recognitions of the same command are ignored, with extra guards for sensitive actions (`add all`, `remove`, `check out`, `make order`, `item`).
- **Partial-phrase handling:** very short or incomplete transcripts (for example "ex" before "exit") are held briefly instead of triggering the wrong command.
- Voice actions work by finding and clicking the matching UI elements (via `data-product-number` attributes and CSS class selectors), so the voice layer stays decoupled from the page components.

---

## 🗺️ Roadmap

- Complete the remaining pages and polish the UI
- Make the login and form voice flow more reliable
- Broader browser support for voice control
- Add more automated tests

---

## 📝 Notes

- This project was built as a graduation project and serves as a proof of concept, so it focuses on demonstrating the core ideas rather than being production-ready.
- Voice control relies on the browser's built-in speech recognition and is best experienced in **Google Chrome**. It also runs in **Microsoft Edge**, with slightly reduced accuracy. It is not currently available in **Firefox** or **Brave**.
- Voice commands for login and form filling are basic for now, so typing is recommended for signing in.
