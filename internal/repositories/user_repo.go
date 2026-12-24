package repositories

import "time"

type UserRepository struct {
	url string
}

func (repo *UserRepository) GetUser(Id int) User {
	return User{
		Id:         1,
		Full_name:  "Alice Betty",
		Email:      "alice@test.com",
		Country:    "Spain",
		Created_at: time.Now().UTC()
	}
}
