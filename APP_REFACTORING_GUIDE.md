# Wholesale Hub - B2B Distribution Platform Refactoring

## Overview
The application has been completely refactored to support a true B2B wholesale marketplace with separate roles for **Admin** and **Shop Owners**.

## Architecture Changes

### 1. Role-Based System
The app now implements a fully role-based authentication and authorization system:

#### **Admin Role**
- **Single Account Only**: Only one admin account can exist in the system
- **Responsibilities**:
  - Manage the wholesale product catalog
  - Update product prices, stock, and availability
  - View and manage all shop owner orders
  - Update order statuses (Pending → Confirmed → Delivered)
  - Monitor platform activity

#### **Shop Owner Role**
- **Multiple Accounts**: Any number of shop owners can register
- **Responsibilities**:
  - Browse the wholesale marketplace
  - Purchase products from the admin's catalog with minimum order quantities
  - Track their orders and order history
  - Manage shop profile and information

### 2. New Models Created

#### **AppUser** (`lib/models/user_model.dart`)
Replaces generic Firebase user with app-specific user model:
```dart
- id: Firebase UID
- email: User email
- displayName: Display name
- role: UserRole (admin or shopOwner)
- createdAt: Account creation date
- isActive: Account status
- shopName, shopAddress, phoneNumber: Shop-specific fields (for shop owners)
```

#### **Order** (`lib/models/order_model.dart`)
Manages wholesale purchases:
```dart
- id: Unique order ID
- shopOwnerId: Shop owner who placed the order
- productId: Product being ordered
- quantity: Order quantity
- unitPrice, totalPrice: Pricing information
- status: Order lifecycle (Pending, Confirmed, Delivered, Cancelled)
- orderDate, deliveryDate: Timestamps
- notes: Optional order notes
```

### 3. New Services Created

#### **AuthService** (Updated)
Enhanced authentication with role management:
- `createAdminAccount()`: Creates first admin (prevents duplicates)
- `createShopOwnerAccount()`: Registers new shop owners
- `adminExists()`: Checks if admin is already created
- `isAdmin() / isShopOwner()`: Role verification
- `currentAppUserStream`: Stream of current user with role info

#### **UserService** (`lib/services/user_service.dart`)
Manages shop owner profiles:
- Get/update shop owner information
- Activate/deactivate accounts
- Query all active shop owners

#### **OrderService** (`lib/services/order_service.dart`)
Manages order lifecycle:
- Create new orders
- Get orders by shop owner or product
- Update order status
- Calculate sales analytics

### 4. New Screens Created

#### **RoleSelectionScreen** (`lib/screens/role_selection_screen.dart`)
Entry point for the application - allows users to choose between Admin and Shop Owner paths.

#### **Admin Path**
- **AdminLoginScreen** (`lib/screens/admin_login_screen.dart`)
  - First admin can create account
  - Existing admin can only login
  - Prevents multiple admin accounts
  
- **AdminScreen** (Updated)
  - Dashboard with platform analytics
  - Product Management
  - Order Management
  - Settings
  
- **AdminOrdersManagementScreen** (`lib/screens/admin_orders_management_screen.dart`)
  - View all shop owner orders
  - Filter by order status
  - Update order status with dropdown
  - Track revenue by order

#### **Shop Owner Path**
- **ShopOwnerLoginScreen** (`lib/screens/shop_owner_login_screen.dart`)
  - Self-registration with shop details
  - Login with credentials
  - Collects: shop name, address, phone number
  
- **ShopOwnerMarketplaceScreen** (`lib/screens/shop_owner_marketplace_screen.dart`)
  - Browse wholesale products
  - Filter by category
  - Place orders with quantity selection
  - Real-time availability checking
  
- **ShopOwnerOrdersScreen** (`lib/screens/shop_owner_orders_screen.dart`)
  - View order history
  - Track order status
  - See delivery dates
  
- **ShopOwnerProfileScreen** (`lib/screens/shop_owner_profile_screen.dart`)
  - View/manage shop information
  - Account details
  - Membership information

### 5. Authentication Wrappers

#### **AdminAuthWrapper** (`lib/widgets/admin_auth_wrapper.dart`)
- Verifies user is admin
- Routes to AdminScreen if authenticated
- Routes to AdminLoginScreen if not

#### **ShopOwnerAuthWrapper** (`lib/widgets/shop_owner_auth_wrapper.dart`)
- Verifies user is shop owner
- Routes to MarketplaceScreen if authenticated
- Routes to ShopOwnerLoginScreen if not

## Firestore Database Schema

### Collections

#### `users`
```
├── uid (document ID)
├── email: string
├── displayName: string
├── role: "admin" | "shopOwner"
├── createdAt: timestamp
├── isActive: boolean
├── shopName: string (shop owners only)
├── shopAddress: string (shop owners only)
└── phoneNumber: string (shop owners only)
```

#### `products`
```
├── id (document ID)
├── name: string
├── wholesalePrice: number
├── image: string
├── description: string
├── availableStock: number
├── category: string
├── minimumOrder: number
└── isAvailable: boolean
```

#### `orders`
```
├── id (document ID)
├── shopOwnerId: string (reference to user)
├── productId: string (reference to product)
├── productName: string
├── quantity: number
├── unitPrice: number
├── totalPrice: number
├── status: "pending" | "confirmed" | "delivered" | "cancelled"
├── orderDate: timestamp
├── deliveryDate: timestamp
└── notes: string
```

## User Flow

### First Time Setup

1. **Admin Setup** (Executed once)
   - User sees Role Selection Screen
   - Selects "Admin"
   - Creates admin account with:
     - Display Name
     - Email
     - Password
   - System prevents future admin registrations
   - Admin is redirected to Admin Dashboard

2. **Adding Products** (Admin only)
   - Goes to "Products" tab
   - Adds wholesale products
   - Sets prices, stock levels, minimum orders
   - Products immediately available to shop owners

### Shop Owner Flow

1. **Registration** (Each shop owner)
   - User sees Role Selection Screen
   - Selects "Shop Owner"
   - Registers with:
     - Shop Name
     - Shop Address
     - Phone Number
     - Email
     - Password
   - Account created in Firestore

2. **Marketplace Browsing**
   - Redirected to Marketplace
   - Sees all available products
   - Can filter by category
   - Sees real-time stock levels

3. **Placing Orders**
   - Clicks "Buy" on product
   - Enters quantity (must meet minimum)
   - Can add notes
   - Sees total price
   - Order placed and tracked

4. **Order Tracking**
   - Views in "Orders" tab
   - Sees order status
   - Tracks delivery date once confirmed by admin
   - Full order history preserved

### Admin Order Management

1. **View Orders**
   - Goes to "Orders" tab
   - Sees all shop owner orders
   - Filters by status
   
2. **Update Status**
   - Changes status via dropdown
   - System tracks delivery date automatically
   - Shop owners notified via order status updates

## Key Features

✅ **Single Admin Account** - Enforced at authentication level
✅ **Multiple Shop Owners** - Unlimited registrations
✅ **Real-time Product Catalog** - Admin updates instantly visible to shop owners
✅ **Order Lifecycle** - From pending to delivered
✅ **Order Tracking** - Both admin and shop owners can track orders
✅ **Minimum Order Quantities** - Enforced during purchase
✅ **Shop Profiles** - Each shop owner has complete profile
✅ **Dark Mode Support** - Full dark mode implementation
✅ **Responsive Design** - Works on mobile and tablet

## Security Features

- Role-based access control at authentication wrapper level
- Firestore rules can be configured to:
  - Only allow admins to read/write products
  - Only allow shop owners to place orders
  - Only allow users to read their own orders
- Admin account creation validation
- Email verification (configurable)

## Migration & Testing

### Testing Checklist

1. **Admin Setup**
   - [ ] First admin account creation
   - [ ] Verify second admin creation is blocked
   - [ ] Admin can login successfully
   - [ ] Admin can manage products

2. **Shop Owner Registration**
   - [ ] First shop owner registration
   - [ ] Second shop owner registration
   - [ ] Verify multiple shop owners exist
   - [ ] Shop owners can login

3. **Marketplace Features**
   - [ ] Shop owners see products
   - [ ] Category filtering works
   - [ ] Product availability updates in real-time
   - [ ] Minimum order validation works

4. **Order Management**
   - [ ] Shop owner places order
   - [ ] Admin sees order
   - [ ] Status change updates for shop owner
   - [ ] Order history is preserved

## Next Steps (Optional Enhancements)

1. Payment Integration (Stripe/PayPal)
2. Email Notifications for order updates
3. Analytics Dashboard for admin
4. Product search functionality
5. Wishlist for shop owners
6. Bulk order discounts
7. Invoice generation
8. Delivery tracking with map integration
9. Shop ratings/reviews
10. Customer support system

## Notes

- The `auth_wrapper.dart` file is the old implementation and can be removed/archived
- The `home_screen.dart` file is no longer used as the primary entry point
- All role-based logic is now handled at the widget level through StreamBuilders
- The system maintains backward compatibility with existing Firebase setup
