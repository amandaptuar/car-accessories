// ============================================================================
// AutoParts Hub — Core TypeScript Domain Types
// ============================================================================

export type UserRole = 'customer' | 'admin' | 'super_admin' | 'inventory_manager' | 'order_manager';

export interface UserProfile {
  id: string;
  role_id: number;
  role_name: UserRole;
  full_name: string;
  email: string;
  phone: string | null;
  is_active: boolean;
  created_at: string;
}

export interface Car {
  id: string;
  name: string;
  slug: string;
  body_type: string;
  image_url: string;
  summary: string | null;
  year_start: number;
  year_end: number | null;
  is_discontinued: boolean;
  is_active: boolean;
  display_order: number;
}

export interface CarGeneration {
  id: string;
  car_id: string;
  name: string;
  code: string | null;
  year_from: number;
  year_to: number | null;
  is_active: boolean;
}

export interface CarVariant {
  id: string;
  car_id: string;
  generation_id: string | null;
  name: string;
  fuel_type: string;
  engine_spec: string;
  transmission: string;
  is_active: boolean;
}

export interface VehicleConfiguration {
  id: string;
  car_id: string;
  generation_id: string;
  variant_id: string;
  model_year: number;
  fuel_type: string;
  engine_code: string | null;
  transmission: string;
  is_active: boolean;
}

export interface Category {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  image_url: string | null;
  icon_name: string;
  display_order: number;
  is_active: boolean;
}

export interface Subcategory {
  id: string;
  category_id: string;
  name: string;
  slug: string;
  display_order: number;
  is_active: boolean;
}

export interface ProductImage {
  id: string;
  product_id: string;
  image_url: string;
  alt_text: string | null;
  is_primary: boolean;
  sort_order: number;
}

export interface ProductCompatibility {
  id: string;
  product_id: string;
  car_id: string;
  car_name?: string;
  car_slug?: string;
  generation_id: string | null;
  generation_name?: string | null;
  variant_id: string | null;
  variant_name?: string | null;
  year_from: number | null;
  year_to: number | null;
  fuel_type: string | null;
  engine_spec: string | null;
  notes: string | null;
  is_verified: boolean;
}

export interface InventoryRecord {
  id: string;
  product_id: string;
  stock_quantity: number;
  reserved_quantity: number;
  min_stock_level: number;
  warehouse_location: string | null;
  updated_at: string;
}

export interface Product {
  id: string;
  name: string;
  slug: string;
  description: string;
  internal_sku: string;
  oem_number: string | null;
  manufacturer_part_number: string | null;
  category_id: string;
  category_name?: string;
  category_slug?: string;
  subcategory_id: string | null;
  subcategory_name?: string | null;
  brand: string;
  purchase_price: number;
  selling_price: number;
  discount_percent: number;
  gst_rate: number;
  weight_grams: number | null;
  dimensions_cm: string | null;
  material: string | null;
  warranty_info: string | null;
  return_eligible: boolean;
  return_window_days: number;
  product_type: string;
  specifications: Record<string, string>;
  status: 'active' | 'draft' | 'archived';
  is_featured: boolean;
  is_demo: boolean;
  popularity_score: number;
  created_at: string;
  images: ProductImage[];
  inventory: InventoryRecord;
  compatibility: ProductCompatibility[];
  rating_avg?: number | null;
  rating_count?: number;
}

export interface CartItemView {
  product_id: string;
  quantity: number;
  product: Product;
}

export interface Address {
  id: string;
  user_id: string;
  full_name: string;
  phone: string;
  house_flat: string;
  street: string;
  area: string;
  city: string;
  state: string;
  pin_code: string;
  country: string;
  is_default: boolean;
}

export type OrderStatus =
  | 'Order Placed'
  | 'Payment Confirmed'
  | 'Processing'
  | 'Packed'
  | 'Shipped'
  | 'Out for Delivery'
  | 'Delivered'
  | 'Cancelled'
  | 'Return Requested'
  | 'Refunded';

export interface OrderItem {
  id: string;
  order_id: string;
  product_id: string | null;
  product_name: string;
  internal_sku: string;
  oem_number: string | null;
  image_url: string | null;
  quantity: number;
  unit_price: number;
  gst_rate: number;
  tax_amount: number;
  line_total: number;
}

export interface OrderStatusHistoryItem {
  id: string;
  order_id: string;
  status: string;
  note: string | null;
  created_at: string;
}

export interface Shipment {
  id: string;
  order_id: string;
  courier_name: string | null;
  tracking_number: string | null;
  tracking_url: string | null;
  estimated_delivery_date: string | null;
  shipped_at: string | null;
  delivered_at: string | null;
}

export interface PaymentRecord {
  id: string;
  order_id: string;
  provider: 'razorpay' | 'cod';
  razorpay_order_id: string | null;
  razorpay_payment_id: string | null;
  amount: number;
  currency: string;
  status: 'pending' | 'verified' | 'failed' | 'refunded';
  method_detail: string | null;
  verified_at: string | null;
  created_at: string;
}

export interface Order {
  id: string;
  order_number: string;
  user_id: string | null;
  customer_name: string;
  customer_email: string;
  customer_phone: string;
  shipping_address: {
    house_flat: string;
    street: string;
    area: string;
    city: string;
    state: string;
    pin_code: string;
    country: string;
  };
  subtotal: number;
  discount_amount: number;
  shipping_charge: number;
  tax_amount: number;
  total_amount: number;
  coupon_code: string | null;
  payment_method: 'razorpay' | 'cod';
  payment_status: 'pending' | 'confirmed' | 'failed' | 'refunded';
  order_status: OrderStatus;
  internal_notes: string | null;
  created_at: string;
  updated_at: string;
  items?: OrderItem[];
  history?: OrderStatusHistoryItem[];
  shipment?: Shipment | null;
  payment?: PaymentRecord | null;
}

export interface Coupon {
  id: string;
  code: string;
  description: string | null;
  discount_type: 'percentage' | 'fixed';
  discount_value: number;
  min_order_value: number;
  max_discount: number | null;
  usage_limit: number | null;
  used_count: number;
  per_customer_limit: number;
  starts_at: string;
  expires_at: string | null;
  is_active: boolean;
}

export interface ShippingRule {
  id: string;
  pin_prefix: string;
  region_name: string;
  base_charge: number;
  free_shipping_threshold: number;
  estimated_days_min: number;
  estimated_days_max: number;
  cod_available: boolean;
  is_serviceable: boolean;
  courier_partner: string | null;
}

export interface InventoryTransaction {
  id: string;
  product_id: string;
  product_name?: string;
  internal_sku?: string;
  transaction_type: 'stock_in' | 'stock_out' | 'adjustment' | 'order_deduct' | 'order_restore';
  quantity_change: number;
  stock_before: number;
  stock_after: number;
  notes: string | null;
  created_at: string;
}

export interface Review {
  id: string;
  product_id: string;
  user_id: string;
  user_name?: string;
  rating: number;
  title: string | null;
  comment: string | null;
  is_verified_purchase: boolean;
  is_approved: boolean;
  created_at: string;
}

export interface ReturnRequest {
  id: string;
  order_id: string;
  order_number?: string;
  user_id: string | null;
  reason: string;
  status: 'requested' | 'approved' | 'rejected' | 'received' | 'completed';
  admin_notes: string | null;
  created_at: string;
}

export interface SupportRequest {
  id: string;
  user_id: string | null;
  name: string;
  email: string;
  phone: string | null;
  subject: string;
  message: string;
  status: 'open' | 'in_progress' | 'resolved';
  admin_reply: string | null;
  created_at: string;
}

export interface WebsiteSettings {
  id: number;
  site_name: string;
  tagline: string;
  logo_url: string;
  favicon_url: string;
  support_phone: string;
  support_email: string;
  business_address: string;
  gstin: string;
  social_links: {
    instagram?: string;
    facebook?: string;
    youtube?: string;
    linkedin?: string;
  };
  default_shipping_charge: number;
  free_shipping_threshold: number;
  default_gst_rate: number;
  cod_enabled: boolean;
  razorpay_enabled: boolean;
  return_policy_days: number;
  homepage_hero_title: string;
  homepage_hero_subtitle: string;
  footer_note: string;
}
