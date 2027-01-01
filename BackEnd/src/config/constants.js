export const SERVICE_CODES = Object.freeze([
  'OJEK',
  'MOBIL',
  'FOOD',
  'DELIVERY',
]);

export const SERVICE_CATALOG = Object.freeze([
  { serviceId: '1', code: 'OJEK', name: 'Ojek', isOfficial: true },
  { serviceId: '2', code: 'MOBIL', name: 'Mobil', isOfficial: true },
  { serviceId: '3', code: 'FOOD', name: 'Makanan', isOfficial: true },
  { serviceId: '4', code: 'DELIVERY', name: 'Kirim', isOfficial: true },
]);

export const ROLES = Object.freeze({
  CUSTOMER: 'customer',
  DRIVER: 'driver',
  ADMIN: 'admin',
  MANAGER: 'manager',
});

export const CLIENT_TYPES = Object.freeze({
  CUSTOMER_APP: 'CUSTOMER_APP',
  DRIVER_APP: 'DRIVER_APP',
  ADMIN_WEB: 'ADMIN_WEB',
  MANAGER_WEB: 'MANAGER_WEB',
});

export const ROLE_CLIENT_TYPE_MAP = Object.freeze({
  [ROLES.CUSTOMER]: CLIENT_TYPES.CUSTOMER_APP,
  [ROLES.DRIVER]: CLIENT_TYPES.DRIVER_APP,
  [ROLES.ADMIN]: CLIENT_TYPES.ADMIN_WEB,
  [ROLES.MANAGER]: CLIENT_TYPES.MANAGER_WEB,
});

export const ACCOUNT_STATUSES = Object.freeze([
  'PENDING_OTP',
  'ACTIVE',
  'SUSPENDED',
  'BLOCKED',
  'DELETED',
]);

export const DRIVER_VERIFICATION_STATUSES = Object.freeze([
  'PENDING',
  'UNDER_REVIEW',
  'APPROVED',
  'REJECTED',
]);

export const DRIVER_AVAILABILITY_STATUSES = Object.freeze([
  'ONLINE',
  'OFFLINE',
]);

export const DOCUMENT_TYPES = Object.freeze(['KTP', 'SIM', 'STNK']);

export const ALLOWED_DOCUMENT_MIME_TYPES = Object.freeze([
  'image/jpeg',
  'image/png',
  'application/pdf',
]);

export const MAX_DOCUMENT_FILE_SIZE_BYTES = 5 * 1024 * 1024;

export const ORDER_STATUSES = Object.freeze([
  'CREATED',
  'SEARCHING',
  'ACCEPTED',
  'MERCHANT_ACCEPTED',
  'PREPARING',
  'READY_FOR_PICKUP',
  'DRIVER_ASSIGNED',
  'DRIVER_EN_ROUTE',
  'DRIVER_ARRIVED',
  'PICKED_UP',
  'IN_TRANSIT',
  'DELIVERED',
  'IN_TRIP',
  'COMPLETED',
  'CANCELLED',
  'NO_DRIVER',
]);

export const TRIP_EVENTS = Object.freeze([
  'START_PICKUP',
  'DRIVER_ARRIVED',
  'START_TRIP',
  'COMPLETE_TRIP',
  'PICKUP_PACKAGE',
  'START_DELIVERY',
  'COMPLETE_DELIVERY',
]);

export const GATED_TRIP_EVENTS = Object.freeze([]);

export const PAYMENT_METHODS = Object.freeze({
  CASH: 'CASH',
  MIDTRANS: 'MIDTRANS',
  QRIS: 'QRIS',
  EWALLET: 'EWALLET',
});

export const LOCAL_MOCK_PAYMENT_METHODS = Object.freeze([
  PAYMENT_METHODS.QRIS,
  PAYMENT_METHODS.EWALLET,
]);

export const LOCAL_MOCK_PAYMENT_RESULTS = Object.freeze([
  'PAID',
  'PENDING',
  'FAILED',
  'EXPIRED',
  'CANCELLED',
  'REFUNDED',
]);

export const PAYMENT_STATUSES = Object.freeze([
  'PENDING',
  'PROCESSING',
  'UNPAID',
  'FAILED',
  'PAID',
  'CANCELLED',
  'EXPIRED',
  'REFUNDED',
  'VOID',
]);

export const EARNINGS_STATUSES = Object.freeze({
  PENDING_RULE: 'PENDING_RULE',
});

export const PHASE0_GATES = Object.freeze({
  DATABASE_DDL: ['TD-16', 'TD-17'],
  MAP_PROVIDER: ['TD-07'],
  OTP_PROVIDER: ['TD-08'],
  SESSION_STRATEGY: ['TD-09'],
  PUSH_PROVIDER: ['TD-18'],
  DOCUMENT_STORAGE: [],
  ROLE_MODEL: ['TD-26'],
  ADMIN_PERMISSIONS: ['TD-29'],
  MANAGER_ACCESS: ['TD-10', 'TD-23', 'TD-29'],
  PRICING_RULES: ['TD-11'],
  MATCHING_RULES: ['TD-12'],
  CANCELLATION_AND_STATE_RULES: ['TD-13'],
  CASH_CONFIRM: ['TD-14'],
  COMMISSION_RULES: ['TD-15'],
  COMPLAINTS_SCOPE: ['TD-21'],
  SUPPORT_CONFIG: ['TD-22'],
  FRAUD_FLAGS: ['TD-32'],
  NON_CASH_PHASE2: ['TD-34'],
  VEHICLE_SELECTION: ['TD-36'],
  LOCATION_LIFECYCLE: ['TD-37'],
  CR001_FEATURES: ['CR001-TBD-01..11'],
});
