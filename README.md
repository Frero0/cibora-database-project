# Cibora Database Project

[![Database tests](https://github.com/Frero0/cibora-database-project/actions/workflows/tests.yml/badge.svg)](https://github.com/Frero0/cibora-database-project/actions/workflows/tests.yml)

University project developed for the **Database Systems** course at the University of Turin (academic year 2023/2024).

The project consists of the design and implementation of the database for **Cibora**, a food-delivery platform that manages customers, restaurants, dishes, orders, riders, deliveries, reviews and customer support. The work covers the complete database design process, from the initial requirements and E-R model to the relational schema, SQL implementation and automated tests.

## Project overview

Cibora allows registered users to add payment methods, manage a digital wallet, activate a premium subscription and collect discount codes. Restaurants publish dishes grouped into lists and food categories, while riders carry out deliveries using bicycles, electric bicycles or scooters.

The database also keeps track of:

- order items, totals, states and applied discount codes;
- rider assignments, delivery times and tips;
- restaurant and rider reviews;
- messages related to an order;
- support tickets;
- Top Partner periods and monthly leaderboards.

The final implementation contains 22 tables, 2 views and 3 triggers. Foreign-key enforcement is enabled in every SQL script.

## Database design

```mermaid
erDiagram
    USERS ||--|| WALLETS : owns
    USERS ||--o{ PAYMENT_METHODS : uses
    USERS ||--o{ ORDERS : places
    RESTAURANTS ||--o{ ORDERS : receives
    RESTAURANTS ||--o{ DISHES : offers
    RESTAURANTS ||--o{ DISH_LISTS : organizes
    DISH_LISTS }o--o{ DISHES : contains
    ORDERS ||--|{ ORDER_ITEMS : includes
    ORDERS ||--o| DELIVERIES : has
    RIDERS ||--o{ DELIVERIES : completes
    VEHICLES ||--o{ RIDERS : assigned_to
    ORDERS ||--o| RESTAURANT_REVIEWS : receives
    DELIVERIES ||--o| RIDER_REVIEWS : receives
```

Some values are calculated through views instead of being stored more than once:

- `restaurant_ratings` calculates the average rating and number of reviews for each restaurant;
- `rider_performance` calculates completed deliveries and average delivery time for each rider.

The schema also enforces the main business rules. For example, balances and prices cannot be negative, a scooter must have a declared autonomy, an assigned order cannot be cancelled and a review can only be added after delivery.

## Repository structure

```text
.
├── sql/
│   ├── 01_schema.sql       # Tables, views, triggers and constraints
│   ├── 02_seed.sql         # Reproducible sample data
│   ├── 03_queries.sql      # Six example queries
│   └── 04_operations.sql   # Update and deletion examples
├── tests/
│   └── test_database.py    # Automated database tests
├── docs/
│   ├── project-analysis.md # Design and implementation notes
│   └── presentation/
│       └── cibora-project-presentation.pdf
├── .github/workflows/
│   └── tests.yml           # GitHub Actions workflow
├── Makefile
└── README.md
```

Generated databases, Python cache files and operating-system metadata are excluded through `.gitignore`.

## Requirements

- SQLite 3
- Python 3.8 or newer
- `make`

The project has no external Python dependencies. The test suite uses only `sqlite3`, `pathlib` and `unittest` from the standard library.

## Build the database

Clone the repository and enter its directory:

```bash
git clone https://github.com/Frero0/cibora-database-project.git
cd cibora-database-project
```

Create `cibora.db` and load the sample data:

```bash
make build
```

The command always creates a fresh database by executing `01_schema.sql` followed by `02_seed.sql`.

## Run the complete demonstration

From the repository root:

```bash
make demo
```

The demonstration rebuilds the database, runs all six queries and then executes the update and deletion examples. It shows:

1. all orders placed by a selected customer;
2. the restaurant with the highest average rating;
3. the number of reviewed orders grouped by sentiment;
4. the number of dishes in each restaurant list;
5. the rider with the highest number of completed deliveries;
6. the vehicle type used by the largest number of riders.

The last section changes a rider state, cancels an order that has not been assigned and verifies a cascading deletion without modifying the main sample records.

## Use the database interactively

After running `make build`, open the database with the SQLite shell:

```bash
sqlite3 cibora.db
```

Some useful commands are:

```sql
.tables
.schema orders
SELECT * FROM restaurant_ratings;
SELECT * FROM rider_performance;
.read sql/03_queries.sql
.quit
```

The query and operation scripts can also be executed directly from the terminal:

```bash
sqlite3 -header -column cibora.db < sql/03_queries.sql
sqlite3 -header -column cibora.db < sql/04_operations.sql
```

To remove the generated database:

```bash
make clean
```

## Run the tests

Run the complete test suite with:

```bash
make test
```

The 12 tests create an isolated in-memory database for each case. They verify the sample data, foreign keys, views, cascading deletions and the constraints that reject invalid phone numbers, negative balances, scooters without autonomy, late cancellations and reviews submitted before delivery.

The same suite runs automatically on GitHub Actions after every push to `main` and for every pull request.

## SQL files

The SQL scripts are numbered in execution order:

- `01_schema.sql` creates the complete schema, including views and triggers;
- `02_seed.sql` inserts a small dataset covering the main relationships;
- `03_queries.sql` contains the six read operations used in the demonstration;
- `04_operations.sql` contains controlled update and deletion examples.

Each script enables foreign-key checking explicitly so that it also behaves correctly when executed in a separate SQLite session.

## Documentation

The [project presentation](docs/presentation/cibora-project-presentation.pdf) contains the original course work: requirements, glossary, E-R diagrams, business rules, volume and operation tables, redundancy analysis, schema restructuring and SQL implementation.

Additional design decisions and the mapping from the course exercises to the repository are described in [`docs/project-analysis.md`](docs/project-analysis.md).

## Current limitations

The repository focuses on the relational database. Automatic rider selection based on geographical distance, weekly Top Partner evaluation and scheduled leaderboard updates would require application logic, geographic coordinates and periodic background jobs.

Passwords in the sample dataset are placeholders and are not real credentials. A production application should generate them with a dedicated password-hashing algorithm.

## Author

Federico Santorsola
