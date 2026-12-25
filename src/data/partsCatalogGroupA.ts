export interface PartTemplate {
  code: string;
  part_prefix: string;
  name: string;
  category_id: string;
  category_name: string;
  category_slug: string;
  subcategory_idx: number;
  subcategory_name: string;
  brand: string;
  price: number;
  discount: number;
  stock: number;
  image: string;
  material: string;
  weight_grams: number;
  dimensions_cm: string;
  product_type: string;
  warranty: string;
  description: string;
  specs: Record<string, string>;
  featured?: boolean;
  fuel_type?: 'Petrol' | 'Diesel' | 'CNG' | null;
  only_diesel_cars?: boolean;
  only_petrol_only_cars?: boolean;
  exclude_car_slugs?: string[];
  baleno_gen1_only?: boolean;
}

export const IMG = {
  acCompressor: '/images/parts/ac-compressor.jpg',
  airFilter: '/images/parts/air-filter.jpg',
  alloyWheel: '/images/parts/alloy-wheel.jpg',
  alternator: '/images/parts/alternator.jpg',
  brakeBooster: '/images/parts/brake-booster.jpg',
  brakeCaliper: '/images/parts/brake-caliper.jpg',
  brakeDisc: '/images/parts/brake-disc.jpg',
  brakeDrum: '/images/parts/brake-drum.jpg',
  brakePads: '/images/parts/brake-pads.jpg',
  camshaft: '/images/parts/camshaft.jpg',
  carBattery: '/images/parts/car-battery.jpg',
  catalyticConverter: '/images/parts/catalytic-converter.jpg',
  clutchKit: '/images/parts/clutch-kit.jpg',
  driveShaft: '/images/parts/drive-shaft.jpg',
  frontBumper: '/images/parts/front-bumper.jpg',
  fuelInjector: '/images/parts/fuel-injector.jpg',
  gasket: '/images/parts/gasket.jpg',
  gearbox: '/images/parts/gearbox.jpg',
  headlight: '/images/parts/headlight-assembly.jpg',
  muffler: '/images/parts/muffler.jpg',
  oilCare: '/images/parts/engine-oil-care.jpg',
  oilFilter: '/images/parts/oil-filter.jpg',
  piston: '/images/parts/piston.jpg',
  radiator: '/images/parts/radiator.jpg',
  shockAbsorber: '/images/parts/shock-absorber.jpg',
  sideMirror: '/images/parts/side-mirror.jpg',
  sparkPlug: '/images/parts/spark-plug.jpg',
  starterMotor: '/images/parts/starter-motor.jpg',
  steeringRack: '/images/parts/steering-rack.jpg',
  steeringWheel: '/images/parts/steering-wheel.jpg',
  strut: '/images/parts/strut-absorber.jpg',
  suzukiInterior: '/images/parts/suzuki-interior.jpg',
  tailLight: '/images/parts/tail-light.jpg',
  timingBelt: '/images/parts/timing-belt.jpg',
  turbocharger: '/images/parts/turbocharger.jpg',
  waterPump: '/images/parts/water-pump.jpg',
  wheelBearing: '/images/parts/wheel-bearing.jpg',
};

const mk = (
  code: string,
  part_prefix: string,
  name: string,
  cat: [string, string, string],
  sub: [number, string],
  brand: string,
  price: number,
  stock: number,
  image: string,
  material: string,
  weight_grams: number,
  dimensions_cm: string,
  description: string,
  specs: Record<string, string>,
  opts: {
    featured?: boolean;
    fuel_type?: 'Petrol' | 'Diesel' | 'CNG' | null;
    only_diesel_cars?: boolean;
    only_petrol_only_cars?: boolean;
    exclude_car_slugs?: string[];
    baleno_gen1_only?: boolean;
  } = {}
): PartTemplate => ({
  code,
  part_prefix,
  name,
  category_id: cat[0],
  category_name: cat[1],
  category_slug: cat[2],
  subcategory_idx: sub[0],
  subcategory_name: sub[1],
  brand,
  price,
  discount: 0,
  stock,
  image,
  material,
  weight_grams,
  dimensions_cm,
  product_type: 'Genuine OEM',
  warranty: 'OEM Specification',
  description,
  specs,
  ...opts,
});

const CAT_AC: [string, string, string] = ['cat-ac-heater', 'Air Conditioning', 'air-conditioning'];
const CAT_BODY: [string, string, string] = ['cat-body', 'Body', 'body'];
const CAT_CARE: [string, string, string] = ['cat-car-care', 'Car Care', 'car-care'];
const CAT_DIY: [string, string, string] = ['cat-diy', 'Do It Yourself', 'do-it-yourself'];
const CAT_ELEC: [string, string, string] = ['cat-electric', 'Electrical', 'electrical'];
const CAT_ENG: [string, string, string] = ['cat-engine', 'Engine', 'engine'];
const CAT_COMBO: [string, string, string] = ['cat-service-combo', 'Service Combo Packs', 'service-combo-packs'];
const CAT_SUSP_BRK: [string, string, string] = ['cat-suspension-braking', 'Suspension & Braking', 'suspension-braking'];

export const PARTS_GROUP_A: PartTemplate[] = [
  // ===================== 1. AIR CONDITIONING (6 UNIQUE PARTS) =====================
  mk('AC01', '95200M', 'COMPRESSOR ASSY, AC', CAT_AC, [3, 'AC Compressor'], 'Maruti Suzuki Genuine Parts', 10540, 12, IMG.acCompressor, 'Die-Cast Aluminum', 4850, '24 x 18 x 18', 'Factory-spec rotary AC compressor assembly with magnetic clutch.', { Refrigerant: 'R134a / R1234yf' }, { featured: true }),
  mk('AC02', '95310M', 'CONDENSER ASSY, AC & COOLING SHROUD', CAT_AC, [4, 'AC Condenser Assembly'], 'Maruti Suzuki Genuine Parts', 4420, 14, IMG.radiator, 'Brazed Aluminum Core', 3450, '60 x 38 x 9', 'Parallel-flow aluminum AC condenser with dual electric shroud.', { Core: 'Parallel Flow' }),
  mk('AC03', '95860M', 'FILTER, CABIN AIR AC CLEANER', CAT_AC, [7, 'Cabin Air Filter'], 'Maruti Suzuki Genuine Parts', 390, 34, IMG.airFilter, 'Electrostatic Pleated Media', 310, '24 x 20 x 5', 'Activated cabin HVAC pollen and PM2.5 air cleaner element.', { Interval: '10,000 km' }),
  mk('AC04', '74400M', 'PANEL ASSY, HVAC CONTROL UNIT', CAT_AC, [6, 'AC Heater Unit'], 'Maruti Suzuki Genuine Parts', 1520, 18, IMG.gearbox, 'ABS Rotary Control Assembly', 390, '24 x 14 x 8', 'Factory dashboard heater & AC blower control dial assembly.', { Control: 'Manual / Auto HVAC' }),
  mk('AC05', '99000M', 'ECSTAR COOLANT & AC SYSTEM CARE PACK', CAT_AC, [2, 'AC Components'], 'Ecstar / Maruti Genuine', 725, 28, IMG.oilCare, 'OAT Premix Coolant', 4400, '28 x 22 x 12', 'Genuine long-life coolant protecting HVAC heater matrix and condenser circuit.', { Type: 'OAT Pre-Mix' }),
  mk('AC06', '95410M', 'BLOWER MOTOR & DRIVE PULLEY ASSY', CAT_AC, [1, 'AC Blower & Components'], 'Maruti Suzuki Genuine Parts', 2890, 16, IMG.alternator, 'Die-Cast Alloy & Copper Core', 1850, '20 x 18 x 16', 'Cabin HVAC blower motor & AC belt drive pulley module.', { Voltage: '12V DC' }),

  // ===================== 2. BODY (6 UNIQUE PARTS) =====================
  mk('BD01', '35120M', 'HEADLAMP ASSEMBLY (RH)', CAT_BODY, [3, 'Headlamp Assembly'], 'Maruti Suzuki Genuine Parts', 5980, 11, IMG.headlight, 'Polycarbonate Lens & ABS', 2800, '56 x 32 x 28', 'Right-hand headlamp unit with dust-sealed rear housing.', { Side: 'Right Hand' }, { baleno_gen1_only: true }),
  mk('BD02', '35650M', 'TAIL LAMP ASSEMBLY (RH)', CAT_BODY, [4, 'Tail Lamp Assembly'], 'Maruti Suzuki Genuine Parts', 2490, 16, IMG.tailLight, 'PMMA Lens & ABS Housing', 1250, '38 x 24 x 18', 'Weather-sealed rear tail light assembly.', { Side: 'Right Hand' }),
  mk('BD03', '84701M', 'MIRROR ASSY, OUTER REAR VIEW (ORVM)', CAT_BODY, [5, 'ORVM Side Mirrors'], 'Maruti Suzuki Genuine Parts', 2650, 15, IMG.sideMirror, 'ABS & Convex Anti-Glare Glass', 1350, '30 x 20 x 16', 'Exterior wing mirror assembly with LED turn indicator.', { Type: 'Power Folding ORVM' }),
  mk('BD04', '71711M', 'BUMPER, FRONT PRIMED', CAT_BODY, [1, 'Front Bumper'], 'Maruti Suzuki Genuine Parts', 3120, 14, IMG.frontBumper, 'PP-EPDM Polymer', 4800, '165 x 55 x 48', 'Primed front bumper fascia with grille & fog lamp mounts.', { Finish: 'Primer Grey' }),
  mk('BD05', '77510M', 'GARNISH & FENDER CLADDING KIT', CAT_BODY, [6, 'Fenders & Cladding'], 'Maruti Suzuki Genuine Parts', 2190, 12, IMG.alloyWheel, 'UV-Stabilized Polymer', 1950, '85 x 38 x 14', 'Contoured wheel-arch cladding and lower body garnish trim.', { Fitment: 'Wheel Arch & Fender' }),
  mk('BD06', '73810M', 'VISOR & INTERIOR TRIM PANEL ASSY', CAT_BODY, [10, 'Grille & Garnish'], 'Maruti Suzuki Genuine Parts', 1890, 14, IMG.suzukiInterior, 'Matte ABS Polymer', 1100, '36 x 24 x 10', 'Factory dashboard trim panel and door finisher assembly.', { Finish: 'OE Matte Black' }),

  // ===================== 3. CAR CARE (6 UNIQUE PARTS) =====================
  mk('CC01', '99010M', 'ECSTAR 5W-30 SYNTHETIC ENGINE OIL & COOLANT', CAT_CARE, [1, 'Ecstar Engine Oil'], 'Ecstar Genuine', 1825, 38, IMG.oilCare, 'API SP Full Synthetic', 4800, '30 x 24 x 14', 'Ecstar 5W-30 synthetic engine oil and coolant maintenance pack.', { Grade: '5W-30 Synthetic' }, { featured: true }),
  mk('CC02', '16515M', 'OIL FILTER SERVICE CARE CARTRIDGE', CAT_CARE, [7, 'Battery & Maintenance'], 'Maruti Suzuki Genuine Parts', 198, 42, IMG.oilFilter, 'Pleated Cellulose Media', 240, '8 x 8 x 8.5', 'Periodic oil-change replacement cartridge for clean lubrication.', { Interval: '10,000 km' }),
  mk('CC03', '13785M', 'AIR CLEANER ELEMENT MAINTENANCE CARE', CAT_CARE, [7, 'Battery & Maintenance'], 'Maruti Suzuki Genuine Parts', 445, 34, IMG.airFilter, 'Non-Woven Dust Trap Media', 380, '25 x 20 x 5', 'Routine service air cleaner filter restoring optimal mileage.', { Filtration: 'Dual Stage' }),
  mk('CC04', '55815M', 'BRAKE PAD CARE SERVICE SET (FRONT)', CAT_CARE, [3, 'Brake Cleaner & Spray'], 'Maruti Suzuki Genuine Parts', 1320, 26, IMG.brakePads, 'Low-Dust Ceramic Compound', 1150, '14 x 10 x 6', 'Low-dust front disc brake pad care set reducing wheel soot.', { Dust: 'Low-Dust OE Spec' }),
  mk('CC05', '09485M', 'SPARK PLUG TUNE-UP CARE UNIT', CAT_CARE, [7, 'Battery & Maintenance'], 'Maruti Suzuki Genuine Parts', 360, 44, IMG.sparkPlug, 'Ceramic Insulator & Electrode', 65, '10 x 4 x 3', 'Routine ignition spark plug maintenance replacement.', { Grade: 'OE Heat Range' }),
  mk('CC06', '33615M', 'BATTERY TERMINAL & 12V CARE UNIT', CAT_CARE, [7, 'Battery & Maintenance'], 'Maruti Suzuki Genuine Parts', 3890, 18, IMG.carBattery, 'Calcium-Silver Maintenance Free', 10800, '20 x 13 x 22', 'Zero-maintenance 12V car battery replacement pack.', { Voltage: '12V MF' }),

  // ===================== 4. DO IT YOURSELF (6 UNIQUE PARTS) =====================
  mk('DY01', '13781M', 'DIY AIR FILTER ELEMENT', CAT_DIY, [1, 'DIY Air Filter Element'], 'Maruti Suzuki Genuine Parts', 410, 32, IMG.airFilter, 'Dry Pleated Filter Paper', 360, '25 x 20 x 5', 'Tool-free snap-fit engine air cleaner element for easy DIY replacement.', { Install: '5 Min Tool-Free' }),
  mk('DY02', '16511M', 'DIY OIL FILTER KIT', CAT_DIY, [2, 'DIY Oil Filter Kit'], 'Maruti Suzuki Genuine Parts', 180, 40, IMG.oilFilter, 'Steel Spin-On Canister', 240, '8 x 8 x 8.5', 'Genuine spin-on oil filter unit for periodic home oil service.', { Install: 'Direct Spin-On' }),
  mk('DY03', '15411M', 'DIY FUEL FILTER CARTRIDGE', CAT_DIY, [3, 'DIY Fuel Filter Cartridge'], 'Maruti Suzuki Genuine Parts', 285, 30, IMG.fuelInjector, 'Micro-Mesh Inline Body', 220, '14 x 7 x 7', 'Quick-connect inline fuel filter replacement cartridge.', { Install: 'Quick-Lock Clips' }),
  mk('DY04', '09481M', 'DIY SPARK PLUG TUNE-UP SET', CAT_DIY, [4, 'DIY Spark Plug Tune-Up'], 'Maruti Suzuki Genuine Parts', 1350, 22, IMG.sparkPlug, 'Iridium Center Electrode', 190, '11 x 9 x 3', 'Pre-gapped genuine spark plug set ready for socket installation.', { Gap: 'Pre-Gapped 0.9mm' }),
  mk('DY05', '35651M', 'DIY TAIL LAMP HOUSING ASSY', CAT_DIY, [5, 'DIY Tail Lamp Replacement'], 'Maruti Suzuki Genuine Parts', 2290, 14, IMG.tailLight, 'Acrylic & ABS Plug-Play', 1200, '38 x 24 x 18', 'Plug-and-play rear tail lamp unit with factory wiring coupler.', { Install: 'Direct Coupler' }),
  mk('DY06', '84702M', 'DIY ORVM MIRROR GLASS & CAP', CAT_DIY, [6, 'DIY ORVM Glass & Cap'], 'Maruti Suzuki Genuine Parts', 980, 20, IMG.sideMirror, 'Clip-On Convex Glass', 450, '24 x 16 x 8', 'Snap-in exterior side mirror glass & housing replacement.', { Fitment: 'Snap-Fit Plate' }),

  // ===================== 5. ELECTRICAL (6 UNIQUE PARTS PER FUEL) =====================
  mk('EL01', '31400M', 'ALTERNATOR ASSEMBLY (12V)', CAT_ELEC, [1, 'Alternator Assembly'], 'Maruti Suzuki Genuine Parts', 6850, 11, IMG.alternator, 'Aluminum Housing & Copper Coil', 4900, '22 x 19 x 19', '12V 90A alternator assembly with built-in IC regulator.', { Output: '12V 90A' }, { featured: true }),
  mk('EL02', '31100M', 'STARTER MOTOR ASSEMBLY', CAT_ELEC, [2, 'Starter Motor'], 'Maruti Suzuki Genuine Parts', 4750, 10, IMG.starterMotor, 'Steel Solenoid & Gear Reduction', 3400, '23 x 14 x 12', 'High-torque reduction gear starter motor.', { Power: '1.0 kW' }),
  mk('EL03', '33610M', 'BATTERY ASSY, 12V MF', CAT_ELEC, [3, 'Battery & Harness'], 'Maruti Suzuki Genuine Parts', 4150, 18, IMG.carBattery, 'Calcium-Silver MF Battery', 10800, '20 x 13 x 22', 'Maintenance-free 12V battery with OE terminal fitment.', { Voltage: '12V' }),
  mk('EL04', '37400M', 'SWITCH ASSY, COMBINATION STALK', CAT_ELEC, [4, 'Combination Switches'], 'Maruti Suzuki Genuine Parts', 1490, 18, IMG.suzukiInterior, 'ABS Stalk & Microswitches', 320, '24 x 14 x 9', 'Steering column wiper, headlamp, and audio control switch console.', { Coupler: 'OE RHD Plug' }),
  mk('EL05', '35600M', 'TAIL LAMP HARNESS & BULB UNIT', CAT_ELEC, [7, 'Tail Lamp Wiring & Bulbs'], 'Maruti Suzuki Genuine Parts', 2390, 15, IMG.tailLight, 'Sealed Wiring & Socket', 1100, '34 x 22 x 16', 'Complete rear tail lamp electrical harness & bulb holder unit.', { Rating: '12V Sealed' }),
  mk('EL06', '35100M', 'HEADLAMP LED & DRL MODULE', CAT_ELEC, [5, 'Headlamp LED Module'], 'Maruti Suzuki Genuine Parts', 4650, 12, IMG.headlight, 'LED Driver & Reflector', 2100, '48 x 28 x 24', '12V headlamp electrical projector & DRL driver assembly.', { Fuel: 'Petrol' }, { fuel_type: 'Petrol' }),
  mk('EL07D', '18550M', 'GLOW PLUG SET (DDiS DIESEL)', CAT_ELEC, [6, 'Glow Plug Set (DDiS)'], 'Maruti Suzuki Genuine Parts', 2090, 18, IMG.sparkPlug, 'Ceramic Fast-Heat Tip', 220, '14 x 10 x 4', 'Rapid pre-heating diesel glow plugs for 1.3L & 1.5L DDiS.', { Fuel: 'Diesel' }, { only_diesel_cars: true, fuel_type: 'Diesel' }),

  // ===================== 6. ENGINE (6 UNIQUE PARTS PER CAR & FUEL) =====================
  mk('EN01', '17100M', 'FAN ASSEMBLY- ENGINE COOLING', CAT_ENG, [2, 'Fan Assembly- Engine Cooling'], 'Maruti Suzuki Genuine Parts', 5167, 14, IMG.radiator, 'Molded Shroud & Dual Cooling Fans', 3450, '60 x 38 x 9', 'High-airflow dual electric engine cooling fan & radiator shroud assembly.', { Cooling: 'Dual Electric Shroud' }, { featured: true }),
  mk('EN02', '16510M', 'OIL FILTER', CAT_ENG, [1, 'Oil Filter'], 'Maruti Suzuki Genuine Parts', 180, 38, IMG.oilFilter, 'Pleated Cellulose Spin-On', 240, '8 x 8 x 8.5', 'Genuine spin-on oil filter equipped with silicone anti-drainback valve.', { Thread: '3/4-16 UNF' }),
  mk('EN03', '13780M', 'AIR CLEANER FILTER ELEMENT', CAT_ENG, [3, 'Engine Air Filter'], 'Maruti Suzuki Genuine Parts', 460, 28, IMG.airFilter, 'Resin-Impregnated Media', 540, '26 x 22 x 6', 'Engine intake air cleaner element trapping fine dust particles.', { Interval: '10,000 km' }),
  mk('EN04', '12761M', 'TIMING BELT & TENSIONER KIT', CAT_ENG, [4, 'Timing Belt & Tensioner'], 'Maruti Suzuki Genuine Parts', 1840, 16, IMG.timingBelt, 'HNBR Belt & Steel Tensioner', 680, '24 x 18 x 6', 'Synchronized timing belt paired with OE tensioner & idler pulley.', { Contents: 'Belt + Tensioner + Idler' }),
  mk('EN05', '17400M', 'WATER PUMP ASSEMBLY', CAT_ENG, [5, 'Water Pump Assembly'], 'Maruti Suzuki Genuine Parts', 1690, 15, IMG.waterPump, 'Cast Aluminum Impeller', 920, '18 x 15 x 14', 'High-efficiency coolant circulation water pump with gasket.', { Drive: 'Serpentine Belt' }),
  mk('EN06', '09482M', 'SPARK PLUG, IRIDIUM IGNITION', CAT_ENG, [6, 'Spark Plugs'], 'Maruti Suzuki Genuine Parts', 1390, 22, IMG.sparkPlug, 'Laser Iridium Tip', 190, '11 x 9 x 3', 'Factory heat-range spark plugs calibrated for Maruti petrol engines.', { Fuel: 'Petrol' }, { featured: true, fuel_type: 'Petrol' }),
  mk('EN07D', '13900M', 'TURBOCHARGER ASSEMBLY (DDiS)', CAT_ENG, [7, 'Turbocharger (DDiS)'], 'Maruti Suzuki Genuine Parts', 20850, 6, IMG.turbocharger, 'Inconel Turbine Housing', 4900, '26 x 24 x 22', 'Balanced VGT turbocharger core for DDiS diesel engines.', { Fuel: 'Diesel' }, { only_diesel_cars: true, fuel_type: 'Diesel' }),

  // ===================== 7. SERVICE COMBO PACKS (6 UNIQUE PARTS) =====================
  mk('SC01', '99020M', 'PERIODIC OIL & FILTER SERVICE COMBO', CAT_COMBO, [1, 'Periodic Oil & Filter Combo'], 'Maruti Suzuki Genuine Parts', 2190, 24, IMG.oilCare, 'Ecstar Synthetic Oil + Filter Kit', 4950, '30 x 24 x 14', 'Complete periodic oil-change service combo pack.', { Interval: '10,000 km Service' }, { featured: true }),
  mk('SC02', '99021M', 'ENGINE & CABIN AIR FILTER COMBO', CAT_COMBO, [2, 'Air & Oil Maintenance Pack'], 'Maruti Suzuki Genuine Parts', 840, 28, IMG.airFilter, 'Dual Filtration Combo Pack', 620, '28 x 22 x 8', 'Matched engine intake air filter and cabin AC filter combo.', { Pieces: '2 Filters Pack' }),
  mk('SC03', '99022M', 'OIL FILTER & DRAIN WASHER KIT', CAT_COMBO, [3, 'Filter & Washer Service Kit'], 'Maruti Suzuki Genuine Parts', 240, 36, IMG.oilFilter, 'Spin-On Filter + Copper Washer', 260, '10 x 10 x 10', 'Spin-on oil filter bundled with drain plug sealing gasket.', { Pieces: 'Filter + Drain Washer' }),
  mk('SC04', '99023M', 'FRONT BRAKE PAD & CLIP SERVICE PACK', CAT_COMBO, [4, 'Front Brake Service Pack'], 'Maruti Suzuki Genuine Parts', 1450, 22, IMG.brakePads, 'Ceramic Pad Set + Shims', 1200, '15 x 11 x 7', 'Complete front axle brake pad replacement service kit.', { Axle: 'Front Complete Set' }),
  mk('SC05', '99024M', 'TIMING & COOLING OVERHAUL COMBO', CAT_COMBO, [5, 'Timing & Cooling Overhaul Kit'], 'Maruti Suzuki Genuine Parts', 3390, 12, IMG.timingBelt, 'Belt + Tensioner + Hardware', 890, '26 x 20 x 8', 'Major 60,000 km belt drive & tensioner overhaul service pack.', { Interval: '60,000 km' }),
  mk('SC06', '99025M', 'IGNITION SPARK & GASKET TUNE-UP KIT', CAT_COMBO, [6, 'Ignition Tune-Up Combo'], 'Maruti Suzuki Genuine Parts', 1690, 18, IMG.sparkPlug, 'Plugs & Valve Cover Seal', 320, '16 x 12 x 6', 'Periodic ignition spark plug & sealing tune-up combo.', { TuneUp: 'Combustion Pack' }),

  // ===================== 8. SUSPENSION & BRAKING (6 UNIQUE PARTS) =====================
  mk('SB01', '55810M', 'PAD SET, FRONT DISC BRAKE', CAT_SUSP_BRK, [1, 'Brake Pads'], 'Maruti Suzuki Genuine Parts', 1390, 26, IMG.brakePads, 'Copper-Free Ceramic Friction', 1150, '14 x 10 x 6', 'Front disc brake pad set with anti-squeal shims.', { Axle: 'Front (4 Pads)' }, { featured: true }),
  mk('SB02', '55311M', 'DISC, FRONT VENTILATED BRAKE', CAT_SUSP_BRK, [2, 'Brake Discs'], 'Maruti Suzuki Genuine Parts', 1790, 20, IMG.brakeDisc, 'GG20 High-Carbon Iron', 4200, '27 x 27 x 5', 'Mill-balanced ventilated front brake rotor disc.', { Type: 'Ventilated Rotor' }),
  mk('SB03', '41601M', 'STRUT & SHOCK ABSORBER PAIR (FRONT)', CAT_SUSP_BRK, [3, 'Front Shock Absorber Strut'], 'Maruti Suzuki Genuine Parts', 4650, 14, IMG.shockAbsorber, 'Gas-Charged Twin-Tube', 6800, '56 x 28 x 16', 'Matched left & right front MacPherson struts with coil springs.', { Axle: 'Front Pair' }),
  mk('SB04', '45200M', 'LOWER CONTROL ARM & STRUT LINK ASSY', CAT_SUSP_BRK, [4, 'Lower Control Arm'], 'Maruti Suzuki Genuine Parts', 2980, 14, IMG.strut, 'Forged Wishbone & Ball Joint', 3850, '48 x 32 x 18', 'Complete front lower suspension arm with integrated ball joint.', { Fitment: 'Front Corner' }),
  mk('SB05', '53200M', 'SHOE SET & REAR BRAKE DRUM ASSY', CAT_SUSP_BRK, [5, 'Rear Brake Shoes & Drum'], 'Maruti Suzuki Genuine Parts', 1490, 24, IMG.brakeDrum, 'Cast Iron & Lining', 1750, '24 x 24 x 8', 'Complete rear drum brake shoe and cylinder mechanism.', { Axle: 'Rear' }),
  mk('SB06', '55101M', 'CALIPER ASSY, FRONT DISC BRAKE', CAT_SUSP_BRK, [6, 'Brake Caliper & Booster'], 'Maruti Suzuki Genuine Parts', 3450, 10, IMG.brakeCaliper, 'SG Cast Iron Floating Caliper', 3100, '20 x 16 x 12', 'Floating front brake caliper assembly with slider pins.', { Side: 'Front Assembly' }),
];
