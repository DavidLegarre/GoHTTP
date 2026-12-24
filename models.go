package main

import "time"

type User struct {
	Id         int       `json:"id"`
	Full_name  string    `json:"full_name"`
	Email      string    `json:"email"`
	Country    string    `json:"country"`
	Created_at time.Time `json:"created_at"`
}

type Product struct {
	id         int
	name       string
	category   string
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
