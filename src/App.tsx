import React, { Suspense, lazy, useEffect } from 'react';
import { BrowserRouter, Navigate, Outlet, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import { StoreProvider } from './context/StoreContext';
import { Header } from './components/Header';
import { Footer } from './components/Footer';
import { CarGridSkeleton } from './components/Skeletons';
import { HomePage } from './pages/HomePage';

// Route-level code splitting for fast initial bundle load
const AllCarsPage = lazy(() => import('./pages/AllCarsPage').then((m) => ({ default: m.AllCarsPage })));
const CarDetailsPage = lazy(() => import('./pages/CarDetailsPage').then((m) => ({ default: m.CarDetailsPage })));
const CategoriesPage = lazy(() => import('./pages/CategoriesPage').then((m) => ({ default: m.CategoriesPage })));
const CategoryProductsPage = lazy(() => import('./pages/CategoryProductsPage').then((m) => ({ default: m.CategoryProductsPage })));
const ProductDetailsPage = lazy(() => import('./pages/ProductDetailsPage').then((m) => ({ default: m.ProductDetailsPage })));
const SearchResultsPage = lazy(() => import('./pages/SearchResultsPage').then((m) => ({ default: m.SearchResultsPage })));
const CartPage = lazy(() => import('./pages/CartPage').then((m) => ({ default: m.CartPage })));
const CheckoutPage = lazy(() => import('./pages/CheckoutPage').then((m) => ({ default: m.CheckoutPage })));
const OrderConfirmationPage = lazy(() => import('./pages/OrderConfirmationPage').then((m) => ({ default: m.OrderConfirmationPage })));
const WishlistPage = lazy(() => import('./pages/WishlistPage').then((m) => ({ default: m.WishlistPage })));
const LoginPage = lazy(() => import('./pages/auth/LoginPage').then((m) => ({ default: m.LoginPage })));
const RegisterPage = lazy(() => import('./pages/auth/RegisterPage').then((m) => ({ default: m.RegisterPage })));
const ForgotPasswordPage = lazy(() => import('./pages/auth/ForgotPasswordPage').then((m) => ({ default: m.ForgotPasswordPage })));
const CustomerDashboardPage = lazy(() => import('./pages/account/CustomerDashboardPage').then((m) => ({ default: m.CustomerDashboardPage })));
const MyOrdersPage = lazy(() => import('./pages/account/MyOrdersPage').then((m) => ({ default: m.MyOrdersPage })));
const OrderDetailsPage = lazy(() => import('./pages/account/OrderDetailsPage').then((m) => ({ default: m.OrderDetailsPage })));
const ContactPage = lazy(() => import('./pages/StaticPages').then((m) => ({ default: m.ContactPage })));
const AboutPage = lazy(() => import('./pages/StaticPages').then((m) => ({ default: m.AboutPage })));
const PolicyPage = lazy(() => import('./pages/StaticPages').then((m) => ({ default: m.PolicyPage })));
const AdminLoginPage = lazy(() => import('./pages/admin/AdminLoginPage').then((m) => ({ default: m.AdminLoginPage })));
const AdminDashboardPage = lazy(() => import('./pages/admin/AdminDashboardPage').then((m) => ({ default: m.AdminDashboardPage })));

function PageLoader() {
  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6">
      <div className="mb-5 space-y-2">
        <div className="h-7 w-56 animate-pulse rounded-lg bg-slate-200" />
        <div className="h-4 w-80 max-w-full animate-pulse rounded bg-slate-100" />
      </div>
      <CarGridSkeleton count={10} />
    </div>
  );
}

function StorefrontLayout() {
  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <Suspense fallback={<PageLoader />}>
          <Outlet />
        </Suspense>
      </main>
      <Footer />
    </div>
  );
}

function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior });
  }, [pathname]);
  return null;
}

export function App() {
  return (
    <AuthProvider>
      <StoreProvider>
        <BrowserRouter>
          <ScrollToTop />
          <Suspense fallback={<PageLoader />}>
            <Routes>
              {/* Storefront Routes */}
              <Route element={<StorefrontLayout />}>
                <Route path="/" element={<HomePage />} />
                <Route path="/cars" element={<AllCarsPage />} />
                <Route path="/cars/:carSlug" element={<CarDetailsPage />} />
                <Route path="/cars/:carSlug/:categorySlug" element={<CategoryProductsPage />} />
                <Route path="/categories" element={<CategoriesPage />} />
                <Route path="/categories/:categorySlug" element={<CategoryProductsPage />} />
                <Route path="/products/:productSlug" element={<ProductDetailsPage />} />
                <Route path="/search" element={<SearchResultsPage />} />
                <Route path="/cart" element={<CartPage />} />
                <Route path="/checkout" element={<CheckoutPage />} />
                <Route path="/order-confirmation/:orderNumber" element={<OrderConfirmationPage />} />
                <Route path="/login" element={<LoginPage />} />
                <Route path="/register" element={<RegisterPage />} />
                <Route path="/forgot-password" element={<ForgotPasswordPage />} />
                <Route path="/account" element={<CustomerDashboardPage />} />
                <Route path="/account/orders" element={<MyOrdersPage />} />
                <Route path="/account/orders/:orderNumber" element={<OrderDetailsPage />} />
                <Route path="/wishlist" element={<WishlistPage />} />
                <Route path="/contact" element={<ContactPage />} />
                <Route path="/about" element={<AboutPage />} />
                <Route path="/shipping-policy" element={<PolicyPage kind="shipping" />} />
                <Route path="/return-policy" element={<PolicyPage kind="return" />} />
                <Route path="/privacy-policy" element={<PolicyPage kind="privacy" />} />
                <Route path="/terms" element={<PolicyPage kind="terms" />} />
                <Route path="/admin/login" element={<AdminLoginPage />} />
              </Route>

              {/* Dedicated Admin Console */}
              <Route path="/admin" element={<AdminDashboardPage />} />
              <Route path="*" element={<Navigate to="/" replace />} />
            </Routes>
          </Suspense>
        </BrowserRouter>
      </StoreProvider>
    </AuthProvider>
  );
}

export default App;
