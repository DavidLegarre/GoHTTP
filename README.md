# GoHTTP

## Mock PostgreSQL

A disposable PostgreSQL container with a randomly generated `mockdb`
database, for developing the Go API against.

### Start

Requires `podman`.

```bash
make up       # podman kube play --replace pod.yaml, then follow logs
```

The pod pulls `docker.io/library/postgres:16-alpine` on first run and mounts
`db/` into PostgreSQL's init directory, so `db/schema.sql` and `db/seed.sql`
run automatically on a fresh container.

`make up` follows the container logs; `Ctrl-C` stops following while the pod
keeps running.

### Connection

| Field    | Value              |
|----------|--------------------|
| host     | `localhost`        |
| port     | `5432`             |
| database | `mockdb`           |
| user     | `sa`               |
| password | `MockSql!2026Pass` |

Example DSN: `postgres://sa:MockSql!2026Pass@localhost:5432/mockdb?sslmode=disable`

Override the Go server's connection with `DATABASE_DSN`.

### Reset / stop

```bash
make down     # podman kube down pod.yaml
make logs     # follow container logs
```

Each launch recreates the pod and regenerates all rows. Data is not
persisted between runs.

### Schema

- `users` — 50 random users (`id`, `full_name`, `email`, `country`, `created_at`)
- `products` — 40 random products (`id`, `name`, `category`, `price`, `stock`, `created_at`)
- `orders` — 200 random orders (`id`, `user_id`, `status`, `total`, `created_at`)
- `order_items` — 1-4 lines per order (`id`, `order_id`, `product_id`, `quantity`, `unit_price`)

`orders.total` is derived from its line items.
