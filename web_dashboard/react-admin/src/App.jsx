import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { SidebarProvider } from './contexts/SidebarContext';
import { AuthProvider } from './contexts/AuthContext';
import { ThemeProvider } from './contexts/ThemeContext';
import { ToastProvider } from './contexts/ToastContext';
import AppLayout from './components/AppLayout';
import ProtectedRoute from './components/ProtectedRoute';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import TranslationManagement from './pages/TranslationManagement';
import UserManagement from './pages/UserManagement';
import Settings from './pages/Settings';
import './App.css';

function App() {
  return (
    <ToastProvider>
      <ThemeProvider>
        <AuthProvider>
          <Router>
            <Routes>
            {/* Public Routes */}
            <Route path="/login" element={<Login />} />
            
            {/* Protected Routes */}
            <Route path="/" element={
              <ProtectedRoute>
                <SidebarProvider>
                  <AppLayout>
                    <Navigate to="/dashboard" replace />
                  </AppLayout>
                </SidebarProvider>
              </ProtectedRoute>
            } />
            
            <Route path="/dashboard" element={
              <ProtectedRoute>
                <SidebarProvider>
                  <AppLayout>
                    <Dashboard />
                  </AppLayout>
                </SidebarProvider>
              </ProtectedRoute>
            } />
            
            <Route path="/translations" element={
              <ProtectedRoute>
                <SidebarProvider>
                  <AppLayout>
                    <TranslationManagement />
                  </AppLayout>
                </SidebarProvider>
              </ProtectedRoute>
            } />
            
            <Route path="/users" element={
              <ProtectedRoute>
                <SidebarProvider>
                  <AppLayout>
                    <UserManagement />
                  </AppLayout>
                </SidebarProvider>
              </ProtectedRoute>
            } />
            
            <Route path="/settings" element={
              <ProtectedRoute>
                <SidebarProvider>
                  <AppLayout>
                    <Settings />
                  </AppLayout>
                </SidebarProvider>
              </ProtectedRoute>
            } />
          </Routes>
          </Router>
        </AuthProvider>
      </ThemeProvider>
    </ToastProvider>
  );
}

export default App;
