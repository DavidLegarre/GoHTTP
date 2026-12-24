package main

import (
	"encoding/json"
	"log/slog"
	"net/http"
	"strconv"
	"time"
)

func GetUser(w http.ResponseWriter, r *http.Request) {
	id, err := strconv.Atoi(r.PathValue("id"))
	if err != nil || id <= 0 {
		http.Error(w, "Invalid user id", http.StatusBadRequest)
		return
	}

	u := User{Id: id, Full_name: "Alice Smith", Email: "alice@test.com", Country: "Spain", Created_at: time.Now().UTC()}
	writeJSON(w, http.StatusOK, u)
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	if err := json.NewEncoder(w).Encode(v); err != nil {
		slog.Error("encode response", "err", err)
	}
}
