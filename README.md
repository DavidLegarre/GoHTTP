# GoHTTP

## Mock SQL Server

A disposable SQL Server 2022 container with a randomly generated `mockdb`
database, for developing the Go API against.

### Start

Requires `podman`.

```bash
make up       # or ./scripts/podman-up.sh
```

The script pulls `mcr.microsoft.com/mssql/server:2022-latest` on first run,
waits for SQL Server, applies `db/schema.sql`, and seeds random data from
`db/seed.sql`.

### Connection

| Field    | Value              |
|----------|--------------------|
| host     | `localhost`        |
| port     | `1433`             |
| database | `mockdb`           |
| user     | `sa`               |
| password | `MockSql!2026Pass` |

Example DSN: `sqlserver://sa:MockSql!2026Pass@localhost:1433?database=mockdb&encrypt=disable`

Override with env vars: `CONTAINER`, `IMAGE`, `SA_PASSWORD`, `PORT`.

### Reset / stop

```bash
make down     # podman rm -f mocksql
make logs     # follow container logs
```

Each launch recreates the container and regenerates all rows. Data is not
persisted between runs.

### Schema

- `users` — 50 random users (`id`, `full_name`, `email`, `country`, `created_at`)
- `products` — 40 random products (`id`, `name`, `category`, `price`, `stock`, `created_at`)
- `orders` — 200 random orders (`id`, `user_id`, `status`, `total`, `created_at`)
- `order_items` — 1-4 lines per order (`id`, `order_id`, `product_id`, `quantity`, `unit_price`)

`orders.total` is derived from its line items.
