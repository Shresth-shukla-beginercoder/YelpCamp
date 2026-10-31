<p align="center">
  <img src="public/favicon.svg" alt="YelpCamp Logo" width="120" height="120">
</p>

<h1 align="center">YelpCamp</h1>

<p align="center">
  A full-stack web app for discovering, sharing, and reviewing campgrounds — with cluster maps, cloud image hosting, an AI chat assistant, and a Docker setup for local development.
</p>

<p align="center">
  <a href="https://yelp-camp-tau-mocha.vercel.app/">
    <img src="https://img.shields.io/badge/Live%20Demo-Visit%20Website-00b894?style=for-the-badge&logo=vercel&logoColor=white" alt="Live Demo">
  </a>
  <a href="https://yelp-camp-tau-mocha.vercel.app/">
    <img src="https://img.shields.io/badge/Deployment-Vercel-black?style=for-the-badge&logo=vercel&logoColor=white" alt="Vercel">
  </a>
</p>

<p align="center">
  <a href="https://nodejs.org/">
    <img src="https://img.shields.io/badge/Node.js-339933?style=flat&logo=node.js&logoColor=white" alt="Node.js">
  </a>
  <a href="https://expressjs.com/">
    <img src="https://img.shields.io/badge/Express.js-000000?style=flat&logo=express&logoColor=white" alt="Express.js">
  </a>
  <a href="https://www.postgresql.org/">
    <img src="https://img.shields.io/badge/PostgreSQL-316192?style=flat&logo=postgresql&logoColor=white" alt="PostgreSQL">
  </a>
  <a href="https://www.docker.com/">
    <img src="https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white" alt="Docker">
  </a>
  <a href="https://ejs.co/">
    <img src="https://img.shields.io/badge/EJS-B4CA65?style=flat&logo=ejs&logoColor=white" alt="EJS">
  </a>
  <a href="https://cloudinary.com/">
    <img src="https://img.shields.io/badge/Cloudinary-3448C5?style=flat&logo=cloudinary&logoColor=white" alt="Cloudinary">
  </a>
  <a href="https://www.maptiler.com/">
    <img src="https://img.shields.io/badge/MapTiler-000000?style=flat&logo=maptiler&logoColor=white" alt="MapTiler">
  </a>
</p>

---

## Live Demo

The app is deployed in production on Vercel:

**[https://yelp-camp-tau-mocha.vercel.app/](https://yelp-camp-tau-mocha.vercel.app/)**

The AI chat assistant is a separate service, deployed on Render at
`https://yelpcamp-mcp-ai.onrender.com`.

---

## Project Status

Actively developed and maintained.

---

## Key Features

- **Campground discovery & CRUD**: Browse campgrounds with search, price filters, and sorting. Authenticated users can create, edit, and delete their own campgrounds.
- **Cluster & detail maps**: MapTiler cluster map on the index page and a pinned location map on each campground page. Locations are geocoded server-side when a campground is created or edited.
- **Image uploads**: Images go straight to Cloudinary (resized and served from its CDN), so uploads work on serverless hosting where the filesystem is read-only.
- **AI chat assistant** <img src="public/image/chatAssistantLogo.svg" width="18" height="18" align="center">: A floating chat widget that answers questions and recommends campgrounds. It talks to a separate Gemini-powered service, which reads campground data through a read-only, token-authenticated API.
- **Authentication & authorization**: Session-based auth with bcrypt-hashed passwords. Ownership checks mean only the creator (or an admin) can edit or delete a campground or review.
- **Reviews & ratings**: Five-star ratings and written reviews on every campground.
- **Docker for local development**: The app runs in a container and connects to an existing local PostgreSQL container. Docker is for local use only — production stays on Vercel (see below).

---

## Screenshots

| Campground Gallery & Reviews | Explore Destinations |
| :---: | :---: |
| <img src="public/image/1791288749496-mundesh.jpg" width="450" alt="Campground view"> | <img src="public/image/1791643576926-fab1547ab4ae19c7fa4521df011cd7b3.jpg" width="450" alt="Campground gallery"> |

---

## Technology Stack

| Technology | Role | Description |
| :--- | :--- | :--- |
| <img src="https://simpleicons.org/icons/nodedotjs.svg" width="18" height="18"> **Node.js** | Backend runtime | JavaScript runtime (v20 LTS) |
| <img src="https://simpleicons.org/icons/express.svg" width="18" height="18"> **Express.js** | Web framework | Routing, middleware, and MVC structure |
| <img src="https://simpleicons.org/icons/postgresql.svg" width="18" height="18"> **PostgreSQL** | Database | Relational storage via the `pg` connection pool |
| <img src="https://simpleicons.org/icons/docker.svg" width="18" height="18"> **Docker & Compose** | Local runtime | Containerized local development only |
| <img src="https://simpleicons.org/icons/ejs.svg" width="18" height="18"> **EJS & EJS-Mate** | Templating | Server-rendered views with shared layouts |
| <img src="https://simpleicons.org/icons/cloudinary.svg" width="18" height="18"> **Cloudinary** | Images | Uploads, transforms, and CDN delivery |
| <img src="https://simpleicons.org/icons/maptiler.svg" width="18" height="18"> **MapTiler** | Maps & geocoding | Server-side geocoding and MapTiler GL maps |
| <img src="https://simpleicons.org/icons/googlegemini.svg" width="18" height="18"> **Gemini** | Chat assistant | Powers the assistant via the separate Render service |
| <img src="https://simpleicons.org/icons/vercel.svg" width="18" height="18"> **Vercel** | Production hosting | Live deployment of this app |

---

## Architecture Overview

A Model-View-Controller app with three external services. The chat assistant is deliberately split out: the browser never sees the Gemini key or the service token.

```mermaid
graph TD
    User([Browser]) <--> Frontend[EJS Views & Client JS]
    Frontend <--> Backend[Express App - this repo]
    Backend <--> DB[(PostgreSQL)]
    Backend <--> Cloudinary[Cloudinary]
    Backend <--> MapTiler[MapTiler Geocoding & Maps]
    Frontend -->|POST /chat| AIChat[AI Assistant - separate service on Render]
    AIChat -->|GET /api/chat, service token| Backend
```

---

## How the AI Chat Assistant Works

The assistant spans two repositories:

1. **This app** serves the chat widget and a read-only JSON API under `/api/chat` (`src/routes/chatApiRoute.js`). Every request to it passes a token-bucket rate limiter and then a service-token check (`src/middlewares/chatAuth.js`). Responses contain only public campground fields.
2. **The AI service** ([Yelpcamp_MCP_AI](https://github.com/Shresth-shukla-beginercoder/Yelpcamp_MCP_AI), deployed at `https://yelpcamp-mcp-ai.onrender.com`) receives the widget's `POST /chat`, calls Gemini, and reads campground data back from this app's `/api/chat` endpoints using the shared service token.

The Gemini API key and the service token live only on the servers. The browser receives just the assistant's public base URL (`CHAT_API_URL`).

---

## Database Design

PostgreSQL enforces the relationships with foreign keys and cascade rules:

```mermaid
erDiagram
    USERS ||--o{ CAMP : "creates"
    USERS ||--o{ REVIEWS : "writes"
    CAMP ||--o{ REVIEWS : "has"

    USERS {
        int id PK
        string username
        string email
        string password_hash
    }

    CAMP {
        int id PK
        string title
        string location
        string description
        int price
        string image
        float latitude
        float longitude
        int user_id FK
    }

    REVIEWS {
        int id PK
        int rating
        string comment
        int user_id FK
        int campground_id FK
    }
```

---

## Project Structure

```text
YelpCamp_Project/
├── Dockerfile              # Local dev image (Node 20, production deps)
├── docker-compose.yml      # Runs the app against an existing Postgres container
├── .dockerignore           # Keeps node_modules, .env, and tests out of the image
├── .vercelignore           # Keeps Docker files out of the Vercel build
├── .env.example            # Environment variable template (safe to commit)
├── package.json            # Dependencies and npm scripts
├── public/                 # Static assets
│   ├── css/                # Stylesheets (style.css, chatWidget.css)
│   ├── image/              # Images and SVG icons
│   └── js/                 # Client scripts (clusterMap, showPageMap, chatWidget, validate)
├── src/
│   ├── app.js              # Express setup, middleware, and server start
│   ├── controllers/        # Route handlers
│   ├── db/                 # PostgreSQL pool and schema init
│   ├── middlewares/        # Auth, sessions, rate limiting, uploads
│   ├── models/             # SQL queries
│   ├── routes/             # Route definitions (camps, users, reviews, admin, chat API)
│   ├── seed/               # Database seed script
│   └── utils/              # Geocoding helper
├── tests/                  # API and database tests (node:test)
├── views/                  # EJS templates
│   ├── layouts/            # Shared page layout
│   ├── pages/              # Pages (home, index, show, new, edit, login, register)
│   └── partials/           # Reusable fragments (navbar, footer)
└── README.md
```

---

## Deployment

**Production runs on Vercel, not in Docker.** Vercel deploys this repository as a
Node serverless function, and the Docker files in this repo have no effect on that
deployment. Pushing them to GitHub will not change how the live site is built or
run. A `.vercelignore` file excludes the Docker files from the upload anyway, so
they never even reach the build.

| | Production (Vercel) | Local with Docker |
| :--- | :--- | :--- |
| Runtime | Vercel serverless function | `yelpcamp-app` container |
| Database | Hosted Postgres via `DATABASE_URL` (SSL) | Existing local `postgres-db` container on port 5433 |
| Images | Cloudinary | Cloudinary |
| Config | Environment variables set in the Vercel dashboard | `.env` file (never committed) |

### Environment variables

| Variable | Required | Purpose |
| :--- | :--- | :--- |
| `DATABASE_URL` | Production | Full Postgres connection string. When set, it takes priority and connects with SSL. |
| `DB_USER`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_PASSWORD` | Local | Discrete connection settings, used when `DATABASE_URL` is absent. |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Yes | Image uploads. |
| `MAPTILER_API_KEY` | Yes | Maps and geocoding. |
| `MAPTILER_REQUEST_ORIGIN` | No | Origin sent with server-side geocoding requests. Defaults to `http://localhost:3000`. |
| `YELPCAMP_CHAT_SERVICE_TOKEN` | For chat | Shared secret for the `/api/chat` endpoints. Must match the AI service. |
| `CHAT_API_URL` | No | Base URL of the AI assistant. Defaults to the Render deployment. |
| `PORT` | No | Listen port. Defaults to `3000`. |
| `NODE_ENV` | No | `production` in the container; set to `test` to import the app without listening. |

### MapTiler origin restriction

The MapTiler key is restricted to specific allowed origins. Browsers send an origin
automatically, so the on-page maps work anywhere the origin is allow-listed. Server-side
geocoding (on campground create, update, and seed) sends none, so the app attaches
`MAPTILER_REQUEST_ORIGIN` — or `http://localhost:3000` when unset — as the `Origin` and
`Referer`. For geocoding to succeed in production, set `MAPTILER_REQUEST_ORIGIN` to an
origin that is on the key's allow list (for example the live Vercel URL).

### Deploying

No build step or CLI is required. With the repository connected to Vercel, every push
to `main` deploys automatically. Set the variables above in the Vercel project's
environment settings; never commit a `.env` file.

---

## Running with Docker

Docker here is for **local development only** and is set up to reuse a PostgreSQL
container you already have, rather than starting a second database.

- **`yelpcamp-app`** runs the Express server on port 3000.
- It reaches your existing Postgres container through `host.docker.internal`, using the
  database `Yelpcamp_project` on port `5433` (the defaults in `docker-compose.yml`).

### Quick start

1. **Start your existing PostgreSQL container** (the one publishing port 5433):

   ```bash
   docker start postgres-db
   ```

2. **Create your environment file** and fill in your Cloudinary, MapTiler, and chat token values:

   ```bash
   cp .env.example .env
   ```

3. **Build and start**:

   ```bash
   docker compose up --build
   ```

4. **Open the app** at [http://localhost:3000](http://localhost:3000).

5. **Stop it** when you are done:

   ```bash
   docker compose down
   ```

`docker compose down` removes only the `yelpcamp-app` container. It does not touch your
Postgres container or its data, because that container is not managed by this compose file.

### If your database differs from the defaults

Override any of these in `.env` instead of editing `docker-compose.yml`:

| Variable | Default | Meaning |
| :--- | :--- | :--- |
| `DOCKER_DB_HOST` | `host.docker.internal` | Where the container finds Postgres. |
| `DB_PORT` | `5433` | Host port your Postgres container publishes. |
| `DB_USER` | `postgres` | Database user. |
| `DB_PASSWORD` | `postgres` | Database password. |
| `DB_NAME` | `Yelpcamp_project` | Database name. |
| `PORT` | `3000` | Host port the app is published on. |

### Seeding from inside the container

```bash
docker compose run --rm web npm run seed
```

---

## Local Development (Without Docker)

### Prerequisites

- Node.js 20 or newer
- PostgreSQL, running locally or in Docker
- A Cloudinary account and a MapTiler API key

### Steps

1. **Clone the repository**:

   ```bash
   git clone https://github.com/shresth-shukla/YelpCamp_Project.git
   cd YelpCamp_Project
   ```

2. **Install dependencies**:

   ```bash
   npm install
   ```

3. **Create a `.env` file** in the project root:

   ```env
   PORT=3000
   NODE_ENV=development

   # Database
   DB_USER=postgres
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=Yelpcamp_project
   DB_PASSWORD=postgres

   # Cloudinary
   CLOUDINARY_CLOUD_NAME=your_cloud_name
   CLOUDINARY_API_KEY=your_api_key
   CLOUDINARY_API_SECRET=your_api_secret

   # MapTiler
   MAPTILER_API_KEY=your_maptiler_api_key

   # AI assistant
   YELPCAMP_CHAT_SERVICE_TOKEN=your_token_here
   CHAT_API_URL=https://yelpcamp-mcp-ai.onrender.com
   ```

4. **Seed the database** (optional):

   ```bash
   npm run seed
   ```

5. **Start the app**:

   ```bash
   npm run dev      # auto-restarts on file changes
   npm start        # plain start
   ```

---

## Testing

The tests use Node's built-in test runner, so there is nothing extra to install.

```bash
npm test                      # chat API tests
node --test tests/db.test.js  # database connectivity (needs a running Postgres)
```

The chat API tests boot the app in-process against a stubbed database, so they do not
need Postgres, Cloudinary, or MapTiler credentials.

---

## Security & Best Practices

- **Password hashing**: Passwords are hashed with bcrypt before storage.
- **Parameterized SQL**: Every query uses bound parameters (`$1`, `$2`, ...) through `pg`, which prevents SQL injection.
- **Output escaping**: User-supplied text is escaped before it is rendered, including inside map popups.
- **Rate limiting**: The chat API uses a token-bucket limiter, and the assistant itself backs off with a clear message when Gemini's quota is exhausted.
- **Secrets stay server-side**: API keys, database credentials, and the chat service token are read from environment variables and are never sent to the browser.
- **Least privilege for the assistant**: The `/api/chat` endpoints are read-only, require the shared service token, and return only public fields.

---

## Author

**Shresth Shukla**

- GitHub: [@shresth-shukla](https://github.com/shresth-shukla)
- Live site: [https://yelp-camp-tau-mocha.vercel.app/](https://yelp-camp-tau-mocha.vercel.app/)

---

## License

Released under the [ISC License](https://opensource.org/license/isc-license-txt).
