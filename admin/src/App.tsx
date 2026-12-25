import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';

import { EnvGuard } from './components/EnvGuard';
import { Layout } from './components/Layout';
import { ProtectedAdmin } from './components/ProtectedAdmin';
import { AuthProvider } from './context/AuthContext';
import { ChatsPage } from './pages/ChatsPage';
import { ConfirmEmailPage } from './pages/ConfirmEmailPage';
import { DashboardPage } from './pages/DashboardPage';
import { ListingDetailPage } from './pages/ListingDetailPage';
import { ListingsPage } from './pages/ListingsPage';
import { LoginPage } from './pages/LoginPage';
import { ResetPasswordPage } from './pages/ResetPasswordPage';
import { SellersPage } from './pages/SellersPage';
import { SettingsPage } from './pages/SettingsPage';
import { BuyersPage } from './pages/BuyersPage';

export function App() {
  return (
    <EnvGuard>
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/auth/confirm-email" element={<ConfirmEmailPage />} />
          <Route path="/auth/reset-password" element={<ResetPasswordPage />} />
          <Route element={<ProtectedAdmin />}>
            <Route element={<Layout />}>
              <Route path="/" element={<DashboardPage />} />
              <Route path="/buyers" element={<BuyersPage />} />
              <Route path="/users" element={<Navigate to="/buyers" replace />} />
              <Route path="/sellers" element={<SellersPage />} />
              <Route path="/chats" element={<ChatsPage />} />
              <Route path="/listings/for-sale" element={<ListingsPage mode="sale" />} />
              <Route path="/rentals" element={<ListingsPage mode="rent" />} />
              <Route path="/listings" element={<ListingsPage mode="all" />} />
              <Route path="/listings/:id" element={<ListingDetailPage />} />
              <Route path="/settings" element={<SettingsPage />} />
            </Route>
          </Route>
          <Route path="*" element={<Navigate to="/login" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
    </EnvGuard>
  );
}
