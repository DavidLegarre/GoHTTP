package main

import "time"

type User struct {
	id         int
	full_name  string
	email      string
	country    string
	created_at time.Time
}

type Product struct {
	id         int
	name       string
	category   int
	price      float64
	stock      int
	created_at time.Time
}

type Order struct {
	id         int
	user_id    int
	status     string
	total      float64
	created_at time.Time
}

type OrderItems struct {
	id         int
	order_id   int
	product_id int
	quantity   int
	unit_price float32
}
