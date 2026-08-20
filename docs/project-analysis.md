# Project analysis

This document follows the structure of the Database Systems course assignment and explains how each design phase is represented in the repository.

## 1. Conceptual design

### 1.1 Initial requirements

Cibora is a food-delivery service built around customers, restaurants and riders. Customers register on the platform, manage payments and a digital wallet, place orders and communicate with restaurants or riders. Restaurants publish dishes and menus, while riders use different vehicle types to complete deliveries.

The requirements also include operational rules. An order may be cancelled only before it is assigned to a rider, long routes should use an electric bicycle, reviews are available after delivery and monthly leaderboards summarize platform activity.

### 1.2 Glossary

The glossary identifies the main entities, their attributes and their identifiers. In the implemented schema, a user is identified by email because it is unique and more stable than a full name. Integer identifiers are used for objects such as restaurants, orders, dishes and lists, while natural identifiers are kept where they are meaningful, such as vehicle frame numbers and discount codes.

### 1.3 Revised requirements

The revised requirements group the domain into customer management, restaurant management, order processing, delivery, communication, support and reporting.

Rules that can be checked using only stored data are implemented in the database. Rider selection based on geographical distance remains an application-level operation because it requires coordinates and a distance function that are outside the scope of this repository.

### 1.4 E-R schema and business rules

The conceptual schema represents the complete domain and defines the cardinalities between its entities. The main business rules are implemented through primary keys, foreign keys, `CHECK` constraints and triggers:

- phone numbers contain exactly ten digits;
- wallet balances, prices, tips and percentages remain in valid ranges;
- a premium subscription ends after its start date;
- scooters have a declared autonomy;
- an assigned order cannot be cancelled;
- only delivered orders can receive reviews.

## 2. Logical design

### 2.1 Volume table

The course report estimates the expected number of records for entities and relationships. These estimates are useful for discussing storage costs and access frequency. SQLite is used here to make the project easy to reproduce locally; a database operating at the estimated scale would require a production server, appropriate indexes and a separate capacity analysis.

### 2.2 Operation table

The main operations include customer registration, wallet top-ups, premium activation, order creation and cancellation, rider assignment, delivery, messaging, reviews and monthly leaderboard updates.

The repository demonstrates the central read and write operations through `03_queries.sql` and `04_operations.sql`. Automated tests cover both successful operations and rejected invalid operations.

### 2.3 Schema restructuring

The redundancy analysis focuses on the order total stored in rider performance data. The implemented schema keeps the total only in `orders`; delivery statistics are calculated from `deliveries` through the `rider_performance` view.

Generalizations are mapped according to their data requirements. Payment methods and support ticket types use constrained type columns, while restaurant and rider reviews remain separate tables so that each one can have a precise foreign key.

The digital wallet is represented by a one-to-one table linked to the user. This keeps wallet-specific attributes together while enforcing that each user has at most one wallet.

### 2.4 Restructured E-R schema

The restructured schema removes unnecessary inheritance and makes the relationships easier to translate into tables. Each implemented foreign key points to an existing primary or unique key, and relationship tables are used for many-to-many associations such as restaurant categories and dishes contained in lists.

### 2.5 Relational schema

The final relational schema is organized by dependency order:

1. customers and account-related data;
2. restaurants, categories, lists and dishes;
3. vehicles and riders;
4. orders, order items and deliveries;
5. reviews, messages, support and leaderboards.

Referential actions are explicit. Account-owned data such as wallets and payment methods is removed with its user, while historical orders prevent deletion of the customer who placed them.

## 3. Implementation

### 3.1 DDL

`sql/01_schema.sql` creates 22 tables, 2 views and 3 triggers. It defines all primary keys, foreign keys, uniqueness rules, domain checks and deletion behavior inside a transaction.

The views provide restaurant ratings and rider performance without storing derived values. The triggers enforce rules that depend on the state of another table, such as delivery status at review or cancellation time.

### 3.2 DML

`sql/02_seed.sql` inserts a small but connected dataset with customers, restaurants, dishes, riders, orders, deliveries and reviews. The sample is designed to exercise the main relationships while remaining short enough to inspect manually.

Running `PRAGMA foreign_key_check` after loading the seed returns no rows, meaning that all references are valid.

### 3.3 Updates, deletions and queries

`sql/04_operations.sql` demonstrates a rider status update, a valid order cancellation and a cascading deletion using a temporary customer. The temporary record keeps the script repeatable and leaves the main sample data intact.

`sql/03_queries.sql` contains the six reporting queries used by `make demo`. They combine grouping, sorting, views, joins and conditional expressions.

The Python suite runs each test in a new in-memory database. It verifies normal results as well as constraints that are expected to reject invalid data.

## Scope

The repository implements the relational core of Cibora. Geographical distance calculation, automatic rider assignment, weekly Top Partner evaluation and periodic leaderboard generation belong to the application or scheduled-processing layer and are documented as future extensions.
