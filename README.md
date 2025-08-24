# Truetime-Registry

**Luxury Asset Verification and Exchange Protocol**

## Overview

Truetime-Registry is a sophisticated blockchain-based smart contract system designed for the authentication, tracking, and secure exchange of luxury assets. Built on the Stacks blockchain using Clarity, it provides an immutable record of asset ownership, condition verification, and marketplace functionality specifically tailored for high-value collectibles and luxury items.

## Key Features

### Asset Authentication & Registry
- **Immutable Provenance Records**: Each luxury asset receives a unique sequence identifier with comprehensive metadata storage
- **Custody Location Tracking**: Real-time monitoring of asset storage and location updates
- **Integrity Rating System**: Professional condition assessments from certified validators (0-100 scale)

### Certified Validator Network
- **Professional Certification**: Only protocol-authorized validators can update integrity ratings
- **Curator Governance**: Protocol curator manages validator authorization and system oversight
- **Quality Assurance**: Ensures authenticity and condition assessments meet professional standards

### Secure Exchange Marketplace
- **Protected Listings**: Assets can only be listed by verified owners
- **Atomic Transactions**: Safe ownership transfers with built-in market state management  
- **Price Discovery**: Transparent ask-price system for luxury asset valuation

## Core Functions

### Asset Management
- `register-luxury-asset`: Register new assets with metadata and custody information
- `update-custody-location`: Update asset storage location (owner only)
- `transfer-asset-ownership`: Direct peer-to-peer ownership transfers
- `certify-integrity-rating`: Professional condition assessment (validators only)

### Marketplace Operations
- `create-market-listing`: List assets for sale with ask prices
- `remove-market-listing`: Delist assets from marketplace
- `execute-asset-purchase`: Complete asset purchases

### Protocol Governance
- `designate-new-curator`: Transfer protocol administration
- `authorize-validator`: Manage certified validator network

## Technical Architecture

### Data Structures

**AssetProvenance Map**
```clarity
{
  asset-sequence: uint,
  current-holder: principal,
  asset-metadata: string-utf8,
  custody-location: string-utf8,
  integrity-rating: uint,
  market-active: bool
}
```

**ExchangeListings Map**
```clarity
{
  asset-sequence: uint,
  ask-price: uint,
  listing-holder: principal
}
```

### Security Features
- **Access Control**: Function-level permissions with role-based authentication
- **Input Validation**: Comprehensive parameter validation for all operations
- **State Consistency**: Atomic operations ensure data integrity
- **Error Handling**: Detailed error codes for debugging and user feedback

## Installation & Deployment

### Prerequisites
- Stacks blockchain node access
- Clarity development environment
- Valid Stacks wallet for deployment

### Deployment Steps
1. Clone the repository
2. Install Clarinet CLI tools
3. Configure network settings in `Clarinet.toml`
4. Deploy using: `clarinet deploy`

### Testing
```bash
clarinet test
clarinet check
```

## Usage Examples

### Register a Luxury Watch
```clarity
(contract-call? .provenance-chain register-luxury-asset 
  u"Rolex Submariner 116610LN - Serial: M123456"
  u"Secure Vault - Geneva, Switzerland")
```

### List Asset for Sale
```clarity
(contract-call? .provenance-chain create-market-listing u1 u50000)
```

### Query Asset Details
```clarity
(contract-call? .provenance-chain get-asset-provenance u1)
```

## Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-UNAUTHORIZED-ACCESS | Caller lacks required permissions |
| u101 | ERR-ASSET-NOT-REGISTERED | Asset sequence not found in registry |
| u102 | ERR-LISTING-ALREADY-ACTIVE | Asset already listed in marketplace |
| u103 | ERR-NO-ACTIVE-LISTING | No marketplace listing exists |
| u104 | ERR-INVALID-VALUATION | Invalid price or valuation parameters |
| u105 | ERR-INVALID-ASSET-IDENTIFIER | Asset sequence out of valid range |
| u106 | ERR-INVALID-PARAMETER | General input validation failure |
| u107 | ERR-INVALID-INTEGRITY-SCORE | Integrity rating outside 0-100 range |