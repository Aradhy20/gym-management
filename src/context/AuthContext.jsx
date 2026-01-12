import React, { createContext, useState, useContext, useEffect } from "react";
import authService from "../api/authService";

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Check if user is already logged in
    const initializeAuth = async () => {
      const token = localStorage.getItem("accessToken");
      if (token) {
        try {
          const response = await authService.getProfile();
          // The API response structure might vary, adjust based on authService.getProfile() return
          // Based on authService.js, getProfile returns response.data
          // And looking at MyProfile.jsx, response.data.data contains the user info or response.data itself
          // Let's inspect authService.js again to be sure, but typically it returns the data.
          // In login function: user = response.data || response;
          const userData = response.data || response;

          // Normalize the user data to ensure profile_photo_url is available
          // API might return profilePhotoUrl (camelCase), but components use profile_photo_url (snake_case)
          const normalizedUser = {
            ...userData,
            profile_photo_url:
              userData.profilePhotoUrl || userData.profile_photo_url,
          };

          // Update state and localStorage
          setUser(normalizedUser);
          localStorage.setItem("user", JSON.stringify(normalizedUser));
        } catch (error) {
          console.error("Failed to fetch fresh profile on init", error);
          // Fallback to stored user if API fails, or maybe logout if 401?
          // For now, let's fallback to stored user to be safe / keep session alive if offline
          const storedUser = authService.getCurrentUser();
          if (storedUser) {
            setUser(storedUser);
          }
        }
      } else {
        const storedUser = authService.getCurrentUser();
        if (storedUser) {
          setUser(storedUser);
        }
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
        const userData = response.data || response;

        const normalizedUser = {
          ...userData,
          profile_photo_url:
            userData.profilePhotoUrl || userData.profile_photo_url,
        };

        setUser(normalizedUser);
        localStorage.setItem("user", JSON.stringify(normalizedUser));
        return normalizedUser;
      } else {
        // Email/Password login
        const response = await authService.login(emailOrToken, password);

        // Normalize user data from login response if needed
        // Assuming response.data.user has similar issues
        const userData = response.data.user;
        const normalizedUser = {
          ...userData,
          profile_photo_url:
            userData.profilePhotoUrl || userData.profile_photo_url,
        };

        setUser(normalizedUser);
        // It's good practice to update localStorage here too if authService.login doesn't fully handle it normalized
        // authService.login sets 'user' in localStorage but raw. We should override it with normalized one.
        localStorage.setItem("user", JSON.stringify(normalizedUser));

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
    hasRole: (role) => user?.roles?.includes(role) || user?.role === role, // Backward compat
    hasAnyRole: (roles) =>
      roles.some((role) => user?.roles?.includes(role) || user?.role === role),
    hasPerm: (perm) =>
      user?.permissions?.includes(perm) ||
      user?.roles?.includes("super_admin") ||
      user?.role === "super_admin",
    can: (action) =>
      user?.permissions?.includes(action) ||
      user?.roles?.includes("super_admin") ||
      user?.role === "super_admin",
    isAdmin:
      user?.roles?.includes("super_admin") || user?.role === "super_admin",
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
