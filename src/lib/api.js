// src/lib/api.js
import axios from "axios";

const api = axios.create({
  baseURL: "https://app.tmu.ac.in",
  withCredentials: false,
  timeout: 15000,
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem("tmu_token");
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

export async function login(user_id, password) {
  return api.post("/api/auth/login", { user_id, password });
}

export async function getProfile() {
  return api.get("/api/auth/profile");
}

export default api;
