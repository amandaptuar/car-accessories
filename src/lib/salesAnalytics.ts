import type { Order, Product } from '../types/database';

export interface SoldPartSummary {
  key: string;
  productId: string | null;
  productName: string;
  partNumber: string;
  sku: string;
  categoryName: string;
  imageUrl: string | null;
  unitsSold: number;
  revenue: number;
  ordersCount: number;
  lastSoldAt: string;
}

export interface SalesSummary {
  validOrders: Order[];
  totalRevenue: number;
  todayRevenue: number;
  weekRevenue: number;
  monthRevenue: number;
  todayOrdersCount: number;
  totalUnitsSold: number;
  avgOrderValue: number;
  soldParts: SoldPartSummary[];
}

export function computeSalesSummary(
  orders: Order[],
  products: Product[],
  nowMs: number = Date.now()
): SalesSummary {
  const validOrders = orders.filter(
    (o) => !['Cancelled', 'Refunded'].includes(o.order_status)
  );

  const productById = new Map(products.map((p) => [p.id, p]));
  const productBySku = new Map(products.map((p) => [p.internal_sku, p]));

  const dayMs = 86_400_000;
  const startOfToday = new Date(nowMs);
  startOfToday.setHours(0, 0, 0, 0);
  const todayStartMs = startOfToday.getTime();

  let totalRevenue = 0;
  let todayRevenue = 0;
  let weekRevenue = 0;
  let monthRevenue = 0;
  let todayOrdersCount = 0;
  let totalUnitsSold = 0;

  const partMap = new Map<string, SoldPartSummary & { orderIds: Set<string> }>();

  for (const order of validOrders) {
    const amt = Number(order.total_amount) || 0;
    const createdMs = new Date(order.created_at).getTime();
    totalRevenue += amt;

    if (createdMs >= todayStartMs) {
      todayRevenue += amt;
      todayOrdersCount += 1;
    }
    if (nowMs - createdMs <= 7 * dayMs) weekRevenue += amt;
    if (nowMs - createdMs <= 30 * dayMs) monthRevenue += amt;

    for (const item of order.items || []) {
      const qty = Number(item.quantity) || 0;
      const lineRev = Number(item.line_total) || Number(item.unit_price) * qty || 0;
      totalUnitsSold += qty;

      const prod =
        (item.product_id && productById.get(item.product_id)) ||
        productBySku.get(item.internal_sku) ||
        undefined;

      const key = item.product_id || item.oem_number || item.internal_sku || item.product_name;
      const existing = partMap.get(key);
      if (existing) {
        existing.unitsSold += qty;
        existing.revenue += lineRev;
        existing.orderIds.add(order.id);
        existing.ordersCount = existing.orderIds.size;
        if (order.created_at > existing.lastSoldAt) {
          existing.lastSoldAt = order.created_at;
        }
      } else {
        partMap.set(key, {
          key,
          productId: item.product_id,
          productName: item.product_name,
          partNumber: item.oem_number || prod?.oem_number || item.internal_sku,
          sku: item.internal_sku,
          categoryName: prod?.category_name || prod?.product_type || 'Spare Part',
          imageUrl: item.image_url || prod?.images[0]?.image_url || null,
          unitsSold: qty,
          revenue: lineRev,
          ordersCount: 1,
          lastSoldAt: order.created_at,
          orderIds: new Set([order.id]),
        });
      }
    }
  }

  const soldParts = Array.from(partMap.values())
    .map(({ orderIds: _omit, ...summary }) => summary)
    .sort((a, b) => b.revenue - a.revenue || b.unitsSold - a.unitsSold);

  return {
    validOrders,
    totalRevenue,
    todayRevenue,
    weekRevenue,
    monthRevenue,
    todayOrdersCount,
    totalUnitsSold,
    avgOrderValue: validOrders.length > 0 ? totalRevenue / validOrders.length : 0,
    soldParts,
  };
}
