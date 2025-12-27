
import axios from 'axios'
const BASE_URL = import.meta.env.VITE_API_BASE_URL

export async function getProfile(token: string){
  const res = await axios.get(`${BASE_URL}/api/auth/profile`, {
    headers: { Authorization: `Bearer ${token}` }
  })
  return res.data
}
