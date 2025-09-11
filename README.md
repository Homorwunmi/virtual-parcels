# Virtual Parcels Smart Contract

A comprehensive land development and trading system built on the Stacks blockchain using Clarity smart contracts. This contract enables users to buy, sell, and develop virtual land parcels with infrastructure building and urban planning features.

## 🌟 Features

### Land Management
- **Create Virtual Parcels**: Establish land parcels with unique coordinates (x, y)
- **Coordinate System**: Prevents duplicate parcels at the same location
- **Size & Pricing**: Flexible parcel sizing and custom pricing
- **Ownership Tracking**: Complete ownership history and user portfolios

### Trading System
- **Marketplace**: List parcels for sale with custom pricing
- **Secure Transactions**: Automated STX transfers with platform fees
- **Anti-Self-Trading**: Prevents users from buying their own parcels
- **Fee Structure**: 2.5% platform fee (configurable by admin)

### Development System
- **Progressive Development**: 4 development levels with increasing costs
- **Infrastructure Building**: 5 types of infrastructure upgrades
- **Cost Management**: Transparent pricing for all improvements
- **Development History**: Track all improvements with timestamps

## 📊 Contract Architecture

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `DEVELOPMENT-EMPTY` | 0 | Undeveloped land |
| `DEVELOPMENT-BASIC` | 1 | Basic development (5,000 STX) |
| `DEVELOPMENT-INTERMEDIATE` | 2 | Intermediate development (15,000 STX) |
| `DEVELOPMENT-ADVANCED` | 3 | Advanced development (35,000 STX) |

### Infrastructure Types

| Type | ID | Default Cost | Description |
|------|----|----|-------------|
| Road | 1 | 1,000 STX | Transportation infrastructure |
| Water | 2 | 1,500 STX | Water supply system |
| Electricity | 3 | 2,000 STX | Electrical grid connection |
| Internet | 4 | 800 STX | High-speed internet infrastructure |
| Park | 5 | 3,000 STX | Recreational green space |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR-OWNER-ONLY` | Function restricted to contract owner |
| u101 | `ERR-NOT-FOUND` | Parcel not found |
| u102 | `ERR-INSUFFICIENT-FUNDS` | Insufficient STX balance |
| u103 | `ERR-UNAUTHORIZED` | User not authorized for this action |
| u104 | `ERR-ALREADY-EXISTS` | Parcel already exists at coordinates |
| u105 | `ERR-INVALID-PRICE` | Price must be greater than 0 |
| u106 | `ERR-NOT-FOR-SALE` | Parcel is not listed for sale |
| u107 | `ERR-CANNOT-BUY-OWN-PARCEL` | Cannot purchase your own parcel |
| u108 | `ERR-INVALID-INFRASTRUCTURE` | Invalid infrastructure type |
| u109 | `ERR-INFRASTRUCTURE-LIMIT` | Maximum infrastructure limit reached |
| u110 | `ERR-INVALID-DEVELOPMENT` | Invalid development level |
| u111 | `ERR-INVALID-FEE` | Invalid fee percentage |

## 🚀 Public Functions

### Land Creation & Management

#### `create-parcel`
```clarity
(create-parcel (x int) (y int) (size uint) (initial-price uint))
```
Creates a new virtual parcel at specified coordinates.

**Parameters:**
- `x`: X-coordinate position
- `y`: Y-coordinate position  
- `size`: Parcel size in virtual units
- `initial-price`: Initial price in STX (microSTX)

**Returns:** Parcel ID on success

#### `list-parcel-for-sale`
```clarity
(list-parcel-for-sale (parcel-id uint) (price uint))
```
Lists a parcel for sale at specified price.

#### `remove-from-sale`
```clarity
(remove-from-sale (parcel-id uint))
```
Removes parcel from marketplace.

### Trading Functions

#### `buy-parcel`
```clarity
(buy-parcel (parcel-id uint))
```
Purchases a parcel listed for sale. Automatically handles:
- STX transfer to seller (price minus platform fee)
- Platform fee transfer to contract owner
- Ownership transfer
- User portfolio updates

### Development Functions

#### `develop-parcel`
```clarity
(develop-parcel (parcel-id uint) (new-development-level uint))
```
Upgrades parcel development level. Development must be progressive (cannot skip levels).

#### `add-infrastructure`
```clarity
(add-infrastructure (parcel-id uint) (infrastructure-type uint))
```
Adds infrastructure to a parcel. Up to 10 infrastructure items per parcel.

### Administrative Functions

#### `set-platform-fee`
```clarity
(set-platform-fee (new-fee uint))
```
Updates platform fee percentage (max 10%). Only contract owner.

#### `set-infrastructure-cost`
```clarity
(set-infrastructure-cost (infrastructure-type uint) (new-cost uint))
```
Updates infrastructure costs. Only contract owner.

## 📖 Read-Only Functions

### Data Retrieval

#### `get-parcel`
```clarity
(get-parcel (parcel-id uint))
```
Returns complete parcel information.

#### `get-parcel-by-coordinates`
```clarity
(get-parcel-by-coordinates (x int) (y int))
```
Finds parcel by coordinates.

#### `get-user-parcels`
```clarity
(get-user-parcels (user principal))
```
Returns list of parcel IDs owned by user (max 100).

#### `get-parcel-count`
```clarity
(get-parcel-count)
```
Returns total number of parcels created.

### Cost Calculations

#### `calculate-development-cost`
```clarity
(calculate-development-cost (development-level uint))
```
Returns development cost for specified level.

#### `get-infrastructure-cost`
```clarity
(get-infrastructure-cost (infrastructure-type uint))
```
Returns cost for specific infrastructure type.

#### `is-parcel-owner`
```clarity
(is-parcel-owner (parcel-id uint) (user principal))
```
Checks if user owns specified parcel.

## 💾 Data Structure

### Parcel Object
```clarity
{
    owner: principal,              ;; Parcel owner
    x-coordinate: int,             ;; X position
    y-coordinate: int,             ;; Y position
    size: uint,                    ;; Parcel size
    price: uint,                   ;; Current price in microSTX
    for-sale: bool,                ;; Sale status
    development-level: uint,       ;; Development level (0-3)
    infrastructure: (list 10 uint), ;; Infrastructure list
    created-at: uint,              ;; Creation block height
    last-updated: uint             ;; Last update block height
}
```

## 🔧 Usage Examples

### Creating Your First Parcel
```clarity
;; Create a 100-unit parcel at coordinates (10, 20) for 50,000 STX
(contract-call? .virtual-parcels create-parcel 10 20 u100 u50000000000)
```

### Developing Land
```clarity
;; Upgrade to basic development
(contract-call? .virtual-parcels develop-parcel u1 u1)

;; Add road infrastructure
(contract-call? .virtual-parcels add-infrastructure u1 u1)

;; Add water infrastructure  
(contract-call? .virtual-parcels add-infrastructure u1 u2)
```

### Trading Parcels
```clarity
;; List parcel for sale
(contract-call? .virtual-parcels list-parcel-for-sale u1 u75000000000)

;; Buy a parcel
(contract-call? .virtual-parcels buy-parcel u1)
```

## 🛡️ Security Features

- **Ownership Verification**: All modification functions verify parcel ownership
- **Price Validation**: Prevents zero or negative pricing
- **Coordinate Uniqueness**: Ensures no duplicate parcels at same location
- **Development Progression**: Enforces sequential development levels
- **Infrastructure Limits**: Prevents excessive infrastructure additions
- **Admin Controls**: Secure administrative functions with owner-only access

## 🌐 Platform Economics

### Revenue Model
- **Platform Fee**: 2.5% of each sale (configurable)
- **Development Costs**: Fixed fees for upgrades paid to contract
- **Infrastructure Costs**: Variable fees based on type

### User Benefits
- **Asset Ownership**: True ownership of virtual land parcels
- **Development Rewards**: Increased property value through improvements
- **Trading Freedom**: Open marketplace for buying and selling
- **Portfolio Management**: Track up to 100 parcels per user

## 🚀 Deployment

Deploy the contract to Stacks blockchain:

```bash
clarinet deploy --network testnet
```

## 📝 License

This smart contract is provided as-is for educational and development purposes. Ensure thorough testing before mainnet deployment.

## 🤝 Contributing

Contributions welcome! Please ensure all changes maintain backward compatibility and include appropriate tests.

## 📞 Support

For questions or issues, please refer to the Stacks documentation or community forums.

---

**Built with ❤️ on Stacks Blockchain**