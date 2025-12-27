
import React, { createContext, useContext, useEffect, useMemo, useState } from 'react'
import { getProfile } from '@/api/profile'

type User = {
  id: string
  email: string
  phone: string
  roles: string[]
  permissions: string[]
  profile?: any
} | null

type Ctx = {
  user: User
  token: string | null
  login: (token: string) => void
  logout: () => void
  has: (permPrefix: string) => boolean
}

const AuthContext = createContext<Ctx>(null!)

export const AuthProvider: React.FC<{children: React.ReactNode}> = ({children}) => {
  const [token, setToken] = useState<string | null>(localStorage.getItem('tmu_token'))
  const [user, setUser] = useState<User>(null)

  useEffect(() => {
    if (!token) return
    getProfile(token).then(setUser).catch(() => {
      localStorage.removeItem('tmu_token')
      setToken(null); setUser(null)
    })
  }, [token])

  const login = (t: string) => { localStorage.setItem('tmu_token', t); setToken(t) }
  const logout = () => { localStorage.removeItem('tmu_token'); setToken(null); setUser(null) }

  const has = useMemo(() => (prefix: string) => {
    const perms = user?.permissions || []
    return perms.some(p => p.startsWith(prefix + ':'))
  }, [user])

  return <AuthContext.Provider value={{ user, token, login, logout, has }}>{children}</AuthContext.Provider>
}

export const useAuth = () => useContext(AuthContext)
