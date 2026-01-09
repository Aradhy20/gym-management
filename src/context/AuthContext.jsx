import React, { createContext, useState, useContext, useEffect } from "react";
import authService from "../api/authService";

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Check if user is already logged in
    const initializeAuth = () => {
      const storedUser = authService.getCurrentUser();
      if (storedUser) {
        setUser(storedUser);
      }
      setLoading(false);
    };

    initializeAuth();
  }, []);

  const login = async (emailOrToken, password) => {
    try {
      if (password === undefined && typeof emailOrToken === "string") {
        // Token-based login
        const token = emailOrToken;
        localStorage.setItem("accessToken", token);

        // Fetch user profile
        const response = await authService.getProfile();
        // Handle different response structures gracefully
        const user = response.data || response;

        setUser(user);
        localStorage.setItem("user", JSON.stringify(user));
        return user;
      } else {
        // Email/Password login
        const response = await authService.login(emailOrToken, password);
        setUser(response.data.user);
        return response;
      }
    } catch (error) {
      throw error;
    }
  };

  const logout = () => {
    authService.logout();
    setUser(null);
  };

  const updateUser = (userData) => {
    setUser(userData);
    localStorage.setItem("user", JSON.stringify(userData));
  };

  const value = {
    user,
    login,
    logout,
    updateUser,
    isAuthenticated: !!user,
    loading,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return context;
};

export default AuthContext;
