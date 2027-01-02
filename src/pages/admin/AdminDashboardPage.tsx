import React, { useEffect, useMemo, useState } from 'react';
import { Link, Navigate } from 'react-router-dom';
import {
  BarChart3,
  Boxes,
  Car as CarIcon,
  ExternalLink,
  FolderTree,
  LayoutDashboard,
  LogOut,
  Menu,
  Package,
  Settings,
  ShoppingBag,
  Tag,
  X,
} from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { computeSalesSummary } from '../../lib/salesAnalytics';
import { useAuth } from '../../context/AuthContext';
import { SeoHead } from '../../components/SeoHead';
import { StatusBadge } from '../../components/StatusBadge';
import { AdminCarsTab } from './AdminCarsTab';
import { AdminCategoriesTab } from './AdminCategoriesTab';
import { AdminInventoryTab } from './AdminInventoryTab';
import { AdminOrdersTab } from './AdminOrdersTab';
import { AdminProductsTab } from './AdminProductsTab';
import { AdminMarketingShippingTab } from './AdminMarketingShippingTab';
import { AdminReportsSettingsTab } from './AdminReportsSettingsTab';
import type { Category, Order, Product } from '../../types/database';

type AdminTab =
  | 'overview'
  | 'reports'
  | 'orders'
  | 'inventory'
  | 'products'
  | 'cars'
  | 'categories'
  | 'marketing'
  | 'settings';

export function AdminDashboardPage() {
  const { user, loading, isAdmin, signOut } = useAuth();
  const [tab, setTab] = useState<AdminTab>('overview');
  const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);
  const [showAllCats, setShowAllCats] = useState(false);
  const [orders, setOrders] = useState<Order[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);

  useEffect(() => {
    if (!isAdmin) return;
    Promise.all([
      dataService.getAllOrdersAdmin(),
      dataService.getProducts({ includeAllStatuses: true }),
      dataService.getCategories(true),
    ]).then(([o, p, cRes]) => {
      setOrders(o);
      setProducts(p);
      setCategories(cRes.categories);
    });
  }, [isAdmin, tab]);

  const sales = useMemo(() => computeSalesSummary(orders, products), [orders, products]);

  if (loading) {
    return <div className="p-10 text-center text-sm text-slate-500">Verifying administrator permissions...</div>;
  }

  if (!user || !isAdmin) {
    return <Navigate to="/admin/login" replace />;
  }

  const pendingOrders = orders.filter((o) =>
    ['Order Placed', 'Payment Confirmed', 'Processing', 'Packed', 'Shipped', 'Out for Delivery'].includes(o.order_status)
  ).length;
  const completedOrders = orders.filter((o) => o.order_status === 'Delivered').length;
  const activeProducts = products.filter((p) => p.status === 'active').length;
  const lowStockProducts = products.filter(
    (p) => p.inventory.stock_quantity > 0 && p.inventory.stock_quantity <= p.inventory.min_stock_level
  ).length;
  const outOfStockProducts = products.filter((p) => p.inventory.stock_quantity <= 0).length;
  const stockAlertsCount = lowStockProducts + outOfStockProducts;

  const navGroups: {
    group: string;
    items: { id: AdminTab; label: string; icon: React.ReactNode; badge?: number; badgeTone?: 'blue' | 'amber' }[];
  }[] = [
    {
      group: 'Operations & Sales',
      items: [
        { id: 'overview', label: 'Dashboard Overview', icon: <LayoutDashboard className="h-4 w-4" /> },
        { id: 'reports', label: 'Sales & What Sold', icon: <BarChart3 className="h-4 w-4" /> },
        {
          id: 'orders',
          label: 'Orders & Returns',
          icon: <ShoppingBag className="h-4 w-4" />,
          badge: pendingOrders || undefined,
          badgeTone: 'blue',
        },
        {
          id: 'inventory',
          label: 'Inventory Control',
          icon: <Boxes className="h-4 w-4" />,
          badge: stockAlertsCount || undefined,
          badgeTone: 'amber',
        },
      ],
    },
    {
      group: 'Catalog & Products',
      items: [
        { id: 'products', label: 'Products (Edit & Add)', icon: <Package className="h-4 w-4" /> },
        { id: 'cars', label: 'Maruti Cars & Variants', icon: <CarIcon className="h-4 w-4" /> },
        { id: 'categories', label: 'Categories', icon: <FolderTree className="h-4 w-4" /> },
      ],
    },
    {
      group: 'Store Setup',
      items: [
        { id: 'marketing', label: 'Coupons & Shipping', icon: <Tag className="h-4 w-4" /> },
        { id: 'settings', label: 'Store Settings', icon: <Settings className="h-4 w-4" /> },
      ],
    },
  ];

  const activeTitle =
    navGroups.flatMap((g) => g.items).find((i) => i.id === tab)?.label || 'Admin Dashboard';

  const selectTab = (next: AdminTab) => {
    setTab(next);
    setMobileSidebarOpen(false);
  };

  const SidebarContent = (
    <div className="flex h-full flex-col bg-slate-900 text-slate-300">
      <div className="flex h-16 items-center justify-between border-b border-slate-800 px-5">
        <Link to="/admin" className="flex items-center gap-2.5 text-white">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-600 text-xs font-black text-white">
            AP
          </div>
          <div>
            <div className="text-sm font-bold leading-tight">AutoParts Hub</div>
            <div className="text-[10px] font-semibold uppercase tracking-wider text-blue-400">Admin Console</div>
          </div>
        </Link>
        <button
          type="button"
          onClick={() => setMobileSidebarOpen(false)}
          className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-white lg:hidden"
          aria-label="Close sidebar"
        >
          <X className="h-5 w-5" />
        </button>
      </div>

      <nav className="flex-1 space-y-5 overflow-y-auto px-3 py-5">
        {navGroups.map((group) => (
          <div key={group.group}>
            <div className="px-3 text-[10px] font-bold uppercase tracking-wider text-slate-500">
              {group.group}
            </div>
            <div className="mt-2 space-y-1">
              {group.items.map((item) => {
                const active = tab === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => selectTab(item.id)}
                    className={`flex w-full items-center justify-between rounded-lg px-3 py-2.5 text-xs font-semibold transition ${
                      active
                        ? 'bg-blue-600 text-white shadow-sm'
                        : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                    }`}
                  >
                    <span className="flex items-center gap-2.5">
                      {item.icon}
                      <span>{item.label}</span>
                    </span>
                    {item.badge !== undefined && (
                      <span
                        className={`rounded-full px-2 py-0.5 text-[10px] font-bold ${
                          active
                            ? 'bg-white/20 text-white'
                            : item.badgeTone === 'amber'
                            ? 'bg-amber-500/20 text-amber-300'
                            : 'bg-blue-500/20 text-blue-300'
                        }`}
                      >
                        {item.badge}
                      </span>
                    )}
                  </button>
                );
              })}
            </div>
          </div>
        ))}
      </nav>

      <div className="border-t border-slate-800 p-4">
        <div className="rounded-lg bg-slate-800/70 p-3">
          <div className="truncate text-xs font-bold text-white">{user.full_name}</div>
          <div className="mt-0.5 flex items-center justify-between text-[11px] text-slate-400">
            <span className="uppercase">{user.role_name}</span>
            <span className="text-emerald-400">Online</span>
          </div>
        </div>
        <div className="mt-3 flex items-center justify-between gap-2">
          <Link
            to="/"
            className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-slate-700 bg-slate-800 px-3 py-2 text-xs font-semibold text-slate-200 hover:bg-slate-700 hover:text-white"
          >
            <ExternalLink className="h-3.5 w-3.5" /> Storefront
          </Link>
          <button
            type="button"
            onClick={signOut}
            className="inline-flex items-center justify-center gap-1.5 rounded-lg border border-rose-500/30 bg-rose-500/10 px-3 py-2 text-xs font-semibold text-rose-300 hover:bg-rose-500/20"
          >
            <LogOut className="h-3.5 w-3.5" /> Logout
          </button>
        </div>
      </div>
    </div>
  );

  const visibleCats = showAllCats ? categories : categories.slice(0, 14);

  return (
    <div className="min-h-screen bg-[#f1f5f9] text-slate-900 lg:flex">
      <SeoHead title={`${activeTitle} — AutoParts Hub Admin`} description="Store administration console" canonicalPath="/admin" noIndex />

      <aside className="no-print hidden lg:fixed lg:inset-y-0 lg:left-0 lg:z-30 lg:block lg:w-64">
        {SidebarContent}
      </aside>

      {mobileSidebarOpen && (
        <div className="no-print fixed inset-0 z-50 flex lg:hidden">
          <div className="fixed inset-0 bg-slate-900/60" onClick={() => setMobileSidebarOpen(false)} />
          <div className="relative z-10 w-64 max-w-[85vw]">{SidebarContent}</div>
        </div>
      )}

      <div className="flex min-w-0 flex-1 flex-col lg:pl-64">
        <header className="no-print sticky top-0 z-20 flex h-16 items-center justify-between border-b border-slate-200 bg-white px-4 shadow-sm sm:px-6">
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={() => setMobileSidebarOpen(true)}
              className="inline-flex h-9 w-9 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 lg:hidden"
              aria-label="Open admin menu"
            >
              <Menu className="h-5 w-5" />
            </button>
            <div>
              <h1 className="text-base font-bold text-slate-900 sm:text-lg">{activeTitle}</h1>
              <p className="hidden text-[11px] text-slate-500 sm:block">
                Maruti Suzuki Parts Store • Live Sales, Orders &amp; Product Management
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => selectTab('products')}
              className="hidden rounded-lg border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:border-blue-600 hover:text-blue-700 sm:inline-flex sm:items-center sm:gap-1.5"
            >
              <Package className="h-3.5 w-3.5 text-blue-700" /> Edit Products
            </button>
            <button
              type="button"
              onClick={() => selectTab('reports')}
              className="hidden rounded-lg border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:border-blue-600 hover:text-blue-700 sm:inline-flex sm:items-center sm:gap-1.5"
            >
              <BarChart3 className="h-3.5 w-3.5 text-blue-700" /> Sales
            </button>
            <button
              type="button"
              onClick={() => selectTab('orders')}
              className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-600"
            >
              <ShoppingBag className="h-3.5 w-3.5" />
              <span>Orders ({pendingOrders})</span>
            </button>
          </div>
        </header>

        <main className="flex-1 p-4 sm:p-6">
          {tab === 'overview' && (
            <div className="space-y-6">
              {/* Primary Sales & Operations KPIs */}
              <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">
                {[
                  { label: 'Total Sales', val: formatINR(sales.totalRevenue), tone: 'text-emerald-700' },
                  { label: "Today's Sales", val: formatINR(sales.todayRevenue), tone: 'text-slate-900' },
                  { label: '30-Day Sales', val: formatINR(sales.monthRevenue), tone: 'text-slate-900' },
                  { label: 'Units Sold', val: sales.totalUnitsSold, tone: 'text-blue-700' },
                  { label: 'Pending / Delivered', val: `${pendingOrders} / ${completedOrders}`, tone: 'text-slate-900' },
                  { label: 'Low / Out of Stock', val: `${lowStockProducts} / ${outOfStockProducts}`, tone: 'text-amber-700' },
                ].map((kpi) => (
                  <div key={kpi.label} className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
                    <div className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{kpi.label}</div>
                    <div className={`mt-1.5 text-xl font-bold ${kpi.tone}`}>{kpi.val}</div>
                  </div>
                ))}
              </div>

              {/* What Sold (Sold Spare Parts Summary) + Recent Orders */}
              <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
                <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm lg:col-span-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h2 className="text-sm font-bold text-slate-900">What Sold (Top Parts Sold)</h2>
                      <p className="text-[11px] text-slate-500">Itemized breakdown from live customer orders.</p>
                    </div>
                    <button
                      type="button"
                      onClick={() => selectTab('reports')}
                      className="text-xs font-semibold text-blue-700 hover:underline"
                    >
                      Full Sales Report →
                    </button>
                  </div>

                  {sales.soldParts.length === 0 ? (
                    <p className="mt-4 rounded-lg bg-slate-50 p-4 text-xs text-slate-500">
                      No parts sold yet. As soon as customers complete checkout, every sold part and quantity appears here.
                    </p>
                  ) : (
                    <div className="mt-3 overflow-x-auto">
                      <table className="w-full text-left text-xs">
                        <thead className="border-b border-slate-200 text-slate-500">
                          <tr>
                            <th className="py-2 pr-3">Part</th>
                            <th className="py-2 pr-3">Part No.</th>
                            <th className="py-2 pr-3">Qty</th>
                            <th className="py-2 text-right">Sales</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {sales.soldParts.slice(0, 8).map((s) => (
                            <tr key={s.key} className="hover:bg-slate-50">
                              <td className="py-2.5 pr-3 font-semibold text-slate-900">{s.productName}</td>
                              <td className="py-2.5 pr-3 font-mono text-slate-600">{s.partNumber}</td>
                              <td className="py-2.5 pr-3 font-bold text-slate-900">{s.unitsSold}</td>
                              <td className="py-2.5 text-right font-bold text-emerald-700">{formatINR(s.revenue)}</td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>

                {/* Recent Orders */}
                <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm lg:col-span-6">
                  <div className="flex items-center justify-between">
                    <div>
                      <h2 className="text-sm font-bold text-slate-900">Recent Orders</h2>
                      <p className="text-[11px] text-slate-500">Track status and update dispatch details.</p>
                    </div>
                    <button
                      type="button"
                      onClick={() => selectTab('orders')}
                      className="text-xs font-semibold text-blue-700 hover:underline"
                    >
                      Manage Orders →
                    </button>
                  </div>
                  {orders.length === 0 ? (
                    <p className="mt-4 rounded-lg bg-slate-50 p-4 text-xs text-slate-500">
                      No orders placed yet. Orders placed via Checkout will appear here instantly.
                    </p>
                  ) : (
                    <div className="mt-3 overflow-x-auto">
                      <table className="w-full text-left text-xs">
                        <thead className="border-b border-slate-200 text-slate-500">
                          <tr>
                            <th className="py-2 pr-3">Order ID</th>
                            <th className="py-2 pr-3">Customer</th>
                            <th className="py-2 pr-3">Amount</th>
                            <th className="py-2">Status</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {orders.slice(0, 8).map((o) => (
                            <tr key={o.id} className="hover:bg-slate-50">
                              <td className="py-2.5 pr-3 font-mono font-semibold text-slate-900">{o.order_number}</td>
                              <td className="py-2.5 pr-3">{o.customer_name}</td>
                              <td className="py-2.5 pr-3 font-semibold">{formatINR(o.total_amount)}</td>
                              <td className="py-2.5"><StatusBadge status={o.order_status} /></td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              </div>

              {/* Store Summary & Category Snapshot */}
              <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <h2 className="text-sm font-bold text-slate-900">
                      Category Inventory ({categories.length} Categories • {activeProducts} Active Parts)
                    </h2>
                    <p className="text-xs text-slate-500">Click any category to edit products or adjust stock levels.</p>
                  </div>
                  <div className="flex items-center gap-3">
                    {categories.length > 14 && (
                      <button
                        type="button"
                        onClick={() => setShowAllCats((v) => !v)}
                        className="text-xs font-semibold text-slate-700 hover:text-blue-700"
                      >
                        {showAllCats ? 'Show Less' : `Show All ${categories.length}`}
                      </button>
                    )}
                    <button
                      type="button"
                      onClick={() => selectTab('products')}
                      className="text-xs font-semibold text-blue-700 hover:underline"
                    >
                      Edit Products →
                    </button>
                  </div>
                </div>

                <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-4 lg:grid-cols-7">
                  {visibleCats.map((cat) => {
                    const catProds = products.filter((p) => p.category_id === cat.id);
                    const inStock = catProds.filter((p) => p.inventory.stock_quantity > 0).length;
                    return (
                      <button
                        key={cat.id}
                        type="button"
                        onClick={() => selectTab('products')}
                        className="rounded-lg border border-slate-200 bg-slate-50 p-3 text-left transition hover:border-blue-600 hover:bg-blue-50/40"
                      >
                        <div className="truncate text-xs font-bold text-slate-900">{cat.name}</div>
                        <div className="mt-1 text-[11px] text-slate-600">
                          <span className="font-semibold text-emerald-700">{inStock}</span> / {catProds.length} ready
                        </div>
                      </button>
                    );
                  })}
                </div>
              </div>
            </div>
          )}

          <div className={tab === 'overview' ? 'hidden' : 'rounded-xl border border-slate-200 bg-white p-4 shadow-sm sm:p-6'}>
            {tab === 'reports' && <AdminReportsSettingsTab mode="reports" />}
            {tab === 'orders' && <AdminOrdersTab />}
            {tab === 'inventory' && <AdminInventoryTab />}
            {tab === 'products' && <AdminProductsTab />}
            {tab === 'cars' && <AdminCarsTab />}
            {tab === 'categories' && <AdminCategoriesTab />}
            {tab === 'marketing' && <AdminMarketingShippingTab />}
            {tab === 'settings' && <AdminReportsSettingsTab mode="settings" />}
          </div>
        </main>
      </div>
    </div>
  );
}
