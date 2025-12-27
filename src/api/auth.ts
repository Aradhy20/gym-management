import axios from "axios";
const BASE_URL = import.meta.env.VITE_API_BASE_URL;

export async function login(user_id: string, password: string) {
  const res = await axios.post(`${BASE_URL}/api/auth/login`, { user_id, password });
  return res.data; // { token, user, ... }
}

// ✅ Use object bodies (mirrors Postman)
export async function requestOtp(payload: { contact: string }) {
  const res = await axios.post(`${BASE_URL}/api/auth/request-otp`, payload);
  return res.data; // { message, contact }
}

export async function verifyOtp(payload: { contact: string; otp: string }) {
  const res = await axios.post(`${BASE_URL}/api/auth/verify-otp`, payload);
  return res.data; // { token, ... }
}
