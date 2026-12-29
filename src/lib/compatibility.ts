import type { Product, ProductCompatibility } from '../types/database';

export interface VehicleSelectionFilter {
  carId: string;
  generationId?: string;
  variantId?: string;
  variantName?: string;
  modelYear?: number;
  fuelType?: string;
}

export type CompatibilityStatus = 'verified' | 'unverified' | 'incompatible';

export function matchCompatibilityRule(
  rule: ProductCompatibility,
  filter: VehicleSelectionFilter
): boolean {
  if (rule.car_id !== filter.carId) return false;
  if (filter.generationId && rule.generation_id && rule.generation_id !== filter.generationId) {
    return false;
  }
  if (filter.variantId && rule.variant_id && rule.variant_id !== filter.variantId) {
    return false;
  }
  if (
    filter.variantName &&
    rule.variant_name &&
    rule.variant_name.toLowerCase() !== filter.variantName.toLowerCase()
  ) {
    return false;
  }
  if (filter.modelYear) {
    if (rule.year_from && filter.modelYear < rule.year_from) return false;
    if (rule.year_to && filter.modelYear > rule.year_to) return false;
  }
  if (filter.fuelType && rule.fuel_type && rule.fuel_type.toLowerCase() !== filter.fuelType.toLowerCase()) {
    return false;
  }
  return true;
}

export function getProductCompatibilityStatus(
  product: Product,
  filter: VehicleSelectionFilter
): CompatibilityStatus {
  if (!product.compatibility || product.compatibility.length === 0) {
    return 'unverified';
  }
  const matched = product.compatibility.filter((rule) => matchCompatibilityRule(rule, filter));
  if (matched.length === 0) {
    return 'incompatible';
  }
  return matched.some((r) => r.is_verified) ? 'verified' : 'unverified';
}

export function filterProductsByVehicle(
  products: Product[],
  filter: VehicleSelectionFilter
): Product[] {
  return products.filter((p) => {
    const status = getProductCompatibilityStatus(p, filter);
    return status === 'verified';
  });
}
