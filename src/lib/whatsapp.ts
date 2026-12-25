import type { Order, WebsiteSettings } from '../types/database';

function getWhatsAppDigits(rawPhone?: string | null): string | null {
  const digits = (rawPhone || '').replace(/\D/g, '');
  if (!digits) return null;
  // Ignore placeholder toll-free / all-zero numbers so WhatsApp never gets stuck on an unreachable 1800 number
  if (digits.includes('1800000') || /^0+$/.test(digits)) return null;
  if (digits.length === 10) return `91${digits}`;
  if (digits.length >= 11 && digits.length <= 15) return digits;
  return null;
}

export function buildOrderWhatsAppMessage(order: Order): string {
  const addr = order.shipping_address;
  const itemLines = (order.items || []).map((item, idx) => {
    const partNo = item.oem_number || 'N/A';
    return `${idx + 1}. ${item.product_name}\n   Part Number: ${partNo} | Qty: ${item.quantity} | Rs.${Math.round(item.line_total)}`;
  });

  return [
    `*AutoParts Hub - New COD Order*`,
    `Order ID: ${order.order_number}`,
    `Customer: ${order.customer_name}`,
    `Mobile: ${order.customer_phone}`,
    `Address: ${addr.house_flat}, ${addr.street}, ${addr.city}, ${addr.state} - ${addr.pin_code}`,
    '',
    `*Ordered Spare Parts:*`,
    ...(itemLines.length > 0 ? itemLines : ['(No items listed)']),
    '',
    `*Total Payable (COD):* Rs.${Math.round(order.total_amount)}`,
  ].join('\n');
}

export function buildOrderWhatsAppUrl(order: Order, settings?: Partial<WebsiteSettings> | null): string {
  const message = encodeURIComponent(buildOrderWhatsAppMessage(order));
  const phoneDigits = getWhatsAppDigits(settings?.support_phone);
  return phoneDigits ? `https://wa.me/${phoneDigits}?text=${message}` : `https://wa.me/?text=${message}`;
}
