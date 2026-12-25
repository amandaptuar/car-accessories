import { IMG, type PartTemplate } from './partsCatalogGroupA.ts';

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

const CAT_TRN: [string, string, string] = ['cat-transmission', 'Transmission', 'transmission'];
const CAT_EXH: [string, string, string] = ['cat-exhaust', 'Exhaust System', 'exhaust-system'];
const CAT_FUEL: [string, string, string] = ['cat-fuel', 'Fuel Supply', 'fuel-supply'];
const CAT_INT: [string, string, string] = ['cat-interior', 'Interior', 'interior'];
const CAT_STR: [string, string, string] = ['cat-steering', 'Steering', 'steering'];
const CAT_TRM: [string, string, string] = ['cat-trims', 'Trims', 'trims'];
const CAT_WHD: [string, string, string] = ['cat-wheel-drive', 'Wheel Drive', 'wheel-drive'];

export const PARTS_GROUP_B: PartTemplate[] = [
  // ===================== 9. TRANSMISSION (6 UNIQUE PARTS) =====================
  mk('TR01', '22400M', 'CLUTCH COVER, DISC & BEARING KIT', CAT_TRN, [1, 'Clutch Cover & Disc Kit'], 'Maruti Suzuki Genuine Parts', 3490, 16, IMG.clutchKit, 'High-Carbon Steel & Friction', 4600, '28 x 28 x 11', 'Complete 3-piece clutch disc, cover assembly, and release bearing.', { Diameter: '190 mm' }, { featured: true }),
  mk('TR02', '28110M', 'LEVER & GEAR SHIFT SELECTOR', CAT_TRN, [3, 'Gear Shift Lever & Cable'], 'Maruti Suzuki Genuine Parts', 1390, 18, IMG.gearbox, 'Weighted Steel Selector', 680, '26 x 16 x 12', '5-speed gear shift selector and console turret.', { Pattern: '5-Speed + R' }),
  mk('TR03', '24115M', 'BEARING, INPUT SHAFT ROLLER', CAT_TRN, [4, 'Gearbox Bearings'], 'Maruti Suzuki Genuine Parts', 1290, 20, IMG.wheelBearing, '100Cr6 Bearing Steel', 420, '9 x 9 x 4', 'Precision manual transmission input shaft roller bearing.', { Grade: 'ABEC-5' }),
  mk('TR04', '44101M', 'DRIVE SHAFT ASSY, TRANSAXLE AXLE', CAT_TRN, [5, 'Half-Shaft CV Axle'], 'Maruti Suzuki Genuine Parts', 4250, 11, IMG.driveShaft, 'Forged 40Cr Alloy Steel', 4900, '78 x 12 x 12', 'Balanced CV drive shaft & boot assembly.', { Splines: '23 / 25 Teeth' }),
  mk('TR05', '99030M', 'ECSTAR 75W-90 TRANSMISSION OIL PACK', CAT_TRN, [6, 'Ecstar Gear Oil'], 'Ecstar Genuine', 1650, 26, IMG.oilCare, 'Full Synthetic Gear Lubricant', 4400, '28 x 22 x 12', 'Factory-fill synthetic transaxle gear oil combo.', { Viscosity: '75W-90 GL-4' }),
  mk('TR06', '27310M', 'CARRIER & DIFFERENTIAL CAP SET', CAT_TRN, [7, 'Differential Retainer'], 'Maruti Suzuki Genuine Parts', 1550, 14, IMG.camshaft, 'Machined Cast Iron', 980, '24 x 10 x 6', 'Precision differential bearing retainer & cap set.', { Pieces: '4-Piece Set' }),

  // ===================== 10. EXHAUST SYSTEM (6 UNIQUE PARTS) =====================
  mk('EX01', '14190M', 'CONVERTER ASSY, CATALYTIC', CAT_EXH, [1, 'Catalytic Converter'], 'Maruti Suzuki Genuine Parts', 15800, 6, IMG.catalyticConverter, '409 Stainless & Substrate', 5200, '42 x 28 x 22', 'BS4/BS6 emission-compliant three-way catalytic converter.', { Compliance: 'BS6 / BS4 Spec' }, { featured: true }),
  mk('EX02', '14300M', 'MUFFLER ASSY, REAR EXHAUST SILENCER', CAT_EXH, [2, 'Muffler & Silencer'], 'Maruti Suzuki Genuine Parts', 3190, 14, IMG.muffler, 'TIG Stainless Steel', 5200, '68 x 22 x 18', 'Rear stainless exhaust muffler silencer with chrome tip.', { Material: 'Stainless Steel' }),
  mk('EX03', '14140M', 'GASKET, EXHAUST MANIFOLD MLS', CAT_EXH, [3, 'Exhaust Gaskets'], 'Maruti Suzuki Genuine Parts', 520, 32, IMG.gasket, 'Copper-Coated Multi-Layer Steel', 190, '38 x 14 x 1', 'High-temperature MLS exhaust manifold gasket.', { Temp: 'Up to 850 °C' }),
  mk('EX04', '18111M', 'COOLER ASSY, EXHAUST EGR', CAT_EXH, [4, 'EGR Coolant Cooler'], 'Maruti Suzuki Genuine Parts', 4490, 9, IMG.radiator, 'Brazed Aluminum Core', 2400, '48 x 32 x 9', 'Exhaust gas recirculation thermal cooler unit.', { Mount: 'OE Flange' }),
  mk('EX05', '14150M', 'CLAMP & BEARING CAP, MANIFOLD', CAT_EXH, [5, 'Exhaust Manifold & Clamps'], 'Maruti Suzuki Genuine Parts', 740, 22, IMG.camshaft, 'Machined Cast Iron', 640, '24 x 10 x 6', 'Heavy-duty exhaust manifold retaining clamp hardware.', { Pieces: '4-Piece Set' }),
  mk('EX06', '13950M', 'HOUSING ASSY, TURBO EXHAUST OUTLET', CAT_EXH, [6, 'Exhaust Turbo Core'], 'Maruti Suzuki Genuine Parts', 14200, 7, IMG.turbocharger, 'Heat-Resistant Ductile Iron', 3800, '24 x 22 x 20', 'Factory exhaust outlet turbine housing assembly.', { Thermal: 'High-Nickel Alloy' }),

  // ===================== 11. FUEL SUPPLY (6 UNIQUE PARTS) =====================
  mk('FL01', '15410M', 'FUEL FILTER ASSEMBLY', CAT_FUEL, [1, 'Fuel Filter Assembly'], 'Maruti Suzuki Genuine Parts', 285, 34, IMG.oilFilter, 'Sealed In-Line Steel Canister', 260, '13 x 8 x 8', 'Factory inline fuel filter protecting injectors from sediment and water.', { Rating: '5 Micron' }, { featured: true }),
  mk('FL02', '15710M', 'INJECTOR ASSY, MULTIPORT / CRDi FUEL', CAT_FUEL, [2, 'Fuel Injectors'], 'Maruti Suzuki Genuine Parts', 3650, 16, IMG.fuelInjector, 'Solenoid Stainless Nozzle', 320, '18 x 6 x 5', 'Flow-matched genuine fuel injector assembly.', { Calibration: 'Flow Matched' }),
  mk('FL03', '13710M', 'AIR-FUEL INTAKE DUCT & CLEANER', CAT_FUEL, [3, 'Fuel Intake Cleaner'], 'Maruti Suzuki Genuine Parts', 1350, 18, IMG.airFilter, 'Molded Polymer Duct', 580, '26 x 22 x 5', 'Clean air metering intake housing matched to fuel injection.', { Flow: 'OE Mass Flow' }),
  mk('FL04', '12765M', 'PUMP DRIVE BELT & PULLEY KIT', CAT_FUEL, [4, 'Fuel Pump Drive Kit'], 'Maruti Suzuki Genuine Parts', 1790, 15, IMG.timingBelt, 'Oil-Resistant HNBR', 620, '22 x 16 x 6', 'Synchronized toothed drive belt for fuel pump cam drive.', { Material: 'HNBR Elastomer' }),
  mk('FL05', '13119M', 'GASKET KIT, FUEL RAIL & INTAKE', CAT_FUEL, [5, 'Fuel Rail & Manifold Gasket'], 'Maruti Suzuki Genuine Parts', 640, 26, IMG.gasket, 'MLS Viton Reinforced', 210, '36 x 14 x 1', '4-port fuel rail and intake manifold sealing gasket.', { Ports: '4-Cylinder Inline' }),
  mk('FL06', '15110M', 'PLUNGER & HIGH-PRESSURE FUEL UNIT', CAT_FUEL, [6, 'Fuel Plunger Assembly'], 'Maruti Suzuki Genuine Parts', 3450, 10, IMG.piston, 'Hardened Alloy Plunger', 980, '20 x 12 x 10', 'High-pressure fuel feed plunger assembly.', { Spec: 'Precision Fit' }),

  // ===================== 12. INTERIOR (6 UNIQUE PARTS) =====================
  mk('IN01', '28115M', 'KNOB ASSY, 5-SPEED GEAR & CONSOLE', CAT_INT, [1, 'Console & Shifter'], 'Maruti Suzuki Genuine Parts', 1190, 24, IMG.gearbox, 'Leatherette & Satin Bezel', 360, '22 x 16 x 12', '5-speed gear shift knob and HVAC console bezel.', { Speeds: '5-Speed + R' }, { featured: true }),
  mk('IN02', '48110M', 'WHEEL ASSY, MULTI-FUNCTION STEERING', CAT_INT, [2, 'Steering Wheel Trim'], 'Maruti Suzuki Genuine Parts', 5250, 9, IMG.steeringWheel, 'Sculpted PU Leatherette', 1650, '38 x 38 x 14', 'Flat-bottom multi-function interior steering wheel pad.', { Diameter: '370 mm' }),
  mk('IN03', '73820M', 'POD ASSY, AUDIO & DASHBOARD VENT', CAT_INT, [3, 'Dashboard Control Pod'], 'Maruti Suzuki Genuine Parts', 2980, 12, IMG.suzukiInterior, 'Matte ABS & Tactile Buttons', 1420, '38 x 32 x 16', 'Dashboard audio pod and cabin AC vent surround trim.', { Controls: 'Audio + Phone' }),
  mk('IN04', '84705M', 'GLASS & HOLDER, INTERIOR SIDE MIRROR', CAT_INT, [4, 'Interior Mirror & Visor'], 'Maruti Suzuki Genuine Parts', 1350, 20, IMG.sideMirror, 'Anti-Glare Convex Glass', 680, '26 x 18 x 14', 'Interior adjustment mirror glass and housing.', { Glass: 'Anti-Dazzle' }),
  mk('IN05', '36710M', 'HARNESS & CABIN 12V FUSE BOX', CAT_INT, [5, 'Cabin Fuse & Harness'], 'Maruti Suzuki Genuine Parts', 2290, 15, IMG.carBattery, 'XLPE Copper Loom', 1850, '24 x 18 x 14', 'Main 12V interior cabin power & fuse junction box.', { Rating: '12V DC Cabin' }),
  mk('IN06', '71720M', 'GARNISH KIT, INTERIOR SILL & SCUFF', CAT_INT, [6, 'Sill & Door Garnish'], 'Maruti Suzuki Genuine Parts', 1750, 16, IMG.frontBumper, 'Molded Polymer Garnish', 1200, '82 x 18 x 10', 'Lower door sill and cabin entry protection trim.', { Pieces: '4-Door Set' }),

  // ===================== 13. STEERING (6 UNIQUE PARTS) =====================
  mk('ST01', '48500M', 'GEAR ASSY, EPS STEERING RACK', CAT_STR, [1, 'EPS Steering Rack'], 'Maruti Suzuki Genuine Parts', 9250, 8, IMG.steeringRack, 'Forged Alloy Rack Bar', 6400, '118 x 18 x 16', 'Factory electric power steering rack & pinion assembly.', { Type: 'EPS Rack & Pinion' }, { featured: true }),
  mk('ST02', '48115M', 'STEERING WHEEL WITH AUDIO CONTROLS', CAT_STR, [2, 'Steering Wheel Assembly'], 'Maruti Suzuki Genuine Parts', 5450, 9, IMG.steeringWheel, 'Magnesium Core & Grip', 1650, '38 x 38 x 14', 'Direct-fit 3-spoke steering wheel with horn & audio switches.', { Diameter: '370 mm' }),
  mk('ST03', '48810M', 'TIE ROD & STEERING KNUCKLE LINK', CAT_STR, [3, 'Tie Rod & Knuckle'], 'Maruti Suzuki Genuine Parts', 2690, 14, IMG.strut, 'Forged Steel Linkage', 2450, '42 x 24 x 14', 'Zero-play tie rod end and MacPherson steering knuckle.', { Side: 'Front Linkage' }),
  mk('ST04', '48200M', 'MOTOR ASSY, EPS STEERING COLUMN', CAT_STR, [4, 'EPS Assist Motor'], 'Maruti Suzuki Genuine Parts', 4450, 10, IMG.starterMotor, '12V Brushless EPS Motor', 2150, '22 x 13 x 12', 'Electric power steering column assist motor assembly.', { Voltage: '12V EPS' }),
  mk('ST05', '48250M', 'BEARING, STEERING COLUMN THRUST', CAT_STR, [5, 'Steering Column Bearing'], 'Maruti Suzuki Genuine Parts', 640, 26, IMG.wheelBearing, '100Cr6 Bearing Steel', 260, '8 x 8 x 4', 'Upper thrust roller bearing eliminating steering shaft play.', { Spec: 'ISO Precision' }),
  mk('ST06', '48400M', 'SWITCH & HORN PAD, STEERING', CAT_STR, [6, 'Steering Horn & Switch'], 'Maruti Suzuki Genuine Parts', 1490, 16, IMG.suzukiInterior, 'Tactile Switch & Harness', 340, '22 x 16 x 8', 'Steering-mounted Bluetooth and horn contact pad.', { Compatibility: 'OE RHD Harness' }),

  // ===================== 14. TRIMS (6 UNIQUE PARTS) =====================
  mk('TM01', '43210M', 'WHEEL ALLOY & FENDER FLARE GARNISH', CAT_TRM, [1, 'Alloy & Fender Garnish'], 'Maruti Suzuki Genuine Parts', 5650, 12, IMG.alloyWheel, 'Diamond-Cut Aluminum Alloy', 7800, '42 x 42 x 20', 'Factory 16-inch machined alloy wheel & arch garnish trim.', { Finish: 'Machined Gloss Black' }, { featured: true }),
  mk('TM02', '71740M', 'GRILLE & CHIN FASCIA, FRONT BUMPER', CAT_TRM, [2, 'Bumper Lower Grille Trim'], 'Maruti Suzuki Genuine Parts', 2950, 14, IMG.frontBumper, 'Primed PP-EPDM Polymer', 4200, '162 x 52 x 44', 'Lower air dam grille and fog lamp trim bezel.', { Finish: 'Satin Dark Grey' }),
  mk('TM03', '84718M', 'COVER TRIM, DUAL-TONE ORVM MIRROR', CAT_TRM, [3, 'ORVM Cover Trim'], 'Maruti Suzuki Genuine Parts', 2250, 16, IMG.sideMirror, 'Gloss ABS & Silver Trim', 1150, '28 x 18 x 15', 'Aerodynamic side mirror housing with silver accent garnish.', { Finish: 'Dual-Tone' }),
  mk('TM04', '35670M', 'TAIL LAMP LENS TRIM (SMOKED LED)', CAT_TRM, [4, 'LED Tail Lamp Trim'], 'Maruti Suzuki Genuine Parts', 2590, 15, IMG.tailLight, 'Optical PMMA Lens', 1200, '38 x 24 x 18', 'LED light-guide rear tail lamp styling trim.', { Optics: 'LED Light-Guide' }),
  mk('TM05', '35130M', 'BEZEL TRIM, CHROME DRL HEADLAMP', CAT_TRM, [5, 'Chrome DRL Bezel'], 'Maruti Suzuki Genuine Parts', 6150, 10, IMG.headlight, 'Chrome Bezel & Polycarbonate', 2750, '56 x 32 x 28', 'Top-variant chrome DRL projector headlamp trim assembly.', { Trim: 'Top Variant DRL' }),
  mk('TM06', '75810M', 'BEZEL TRIM, CENTER CONSOLE SATIN', CAT_TRM, [6, 'Console Satin Bezel'], 'Maruti Suzuki Genuine Parts', 1290, 20, IMG.gearbox, 'Satin Chrome ABS', 340, '22 x 16 x 10', 'Factory satin finish gear shift and HVAC bezel trim.', { Finish: 'Satin Chrome' }),

  // ===================== 15. WHEEL DRIVE (6 UNIQUE PARTS) =====================
  mk('WD01', '44105M', 'AXLE & CV DRIVE SHAFT ASSEMBLY', CAT_WHD, [1, 'Drive Shafts'], 'Maruti Suzuki Genuine Parts', 4350, 11, IMG.driveShaft, 'Induction-Hardened Steel', 4900, '78 x 12 x 12', 'Factory-balanced front drive shaft with CV joint & TPE boot.', { Side: 'Front Axle' }, { featured: true }),
  mk('WD02', '43440M', 'BEARING, DOUBLE-ROW WHEEL HUB', CAT_WHD, [2, 'Wheel Hub Bearings'], 'Maruti Suzuki Genuine Parts', 1390, 24, IMG.wheelBearing, '100Cr6 Bearing Steel', 690, '9 x 9 x 5', 'Pre-greased precision wheel hub roller bearing.', { Grade: 'Heavy-Duty Hub' }),
  mk('WD03', '43250M', 'ALLOY WHEEL & HUB STUD KIT', CAT_WHD, [3, 'Alloy Wheel & Hub Kit'], 'Maruti Suzuki Genuine Parts', 6150, 10, IMG.alloyWheel, 'Cast Aluminum Alloy', 8200, '42 x 42 x 20', 'Factory balanced alloy wheel rim & hub stud assembly.', { PCD: 'OE Factory Fit' }),
  mk('WD04', '43421M', 'FLANGE PLATE, FRONT WHEEL HUB ROTOR', CAT_WHD, [4, 'Wheel Hub Rotor Flange'], 'Maruti Suzuki Genuine Parts', 1690, 18, IMG.brakeDisc, 'GG20 Machined Cast Iron', 3900, '27 x 27 x 5', 'Hub-centric mounting flange plate ensuring zero vibration.', { Balance: 'Mill Balanced' }),
  mk('WD05', '27410M', 'CAP & SEAL SET, DIFFERENTIAL AXLE', CAT_WHD, [5, 'Differential Carrier Cap'], 'Maruti Suzuki Genuine Parts', 1590, 14, IMG.camshaft, 'Machined Cast Iron', 980, '24 x 10 x 6', 'Differential bearing caps maintaining exact ring-pinion preload.', { Pieces: '4-Piece Cap Kit' }),
  mk('WD06', '55110M', 'BRACKET & HUB CALIPER UPRIGHT', CAT_WHD, [6, 'Hub Caliper Bracket'], 'Maruti Suzuki Genuine Parts', 3250, 10, IMG.brakeCaliper, 'SG Cast Iron Upright', 3400, '24 x 20 x 14', 'Hub carrier upright supporting front brake caliper assembly.', { Axle: 'Front Hub Upright' }),
];
