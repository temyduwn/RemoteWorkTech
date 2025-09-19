# RemoteWorkTech

A comprehensive synthetic assets smart contract for tracking remote work technology and virtual collaboration tools on the Stacks blockchain.

## Overview

RemoteWorkTech is a Clarity smart contract that manages synthetic assets representing various remote work technologies. It allows users to mint, trade, and track the performance of virtual collaboration tools as tokenized assets, providing exposure to the remote work technology sector through blockchain-based synthetic instruments.

## Features

- **Synthetic Asset Creation**: Create and manage synthetic assets representing remote work technologies
- **Asset Minting**: Mint synthetic asset tokens with built-in reward mechanism
- **Asset Trading**: Transfer assets between users with balance verification
- **Price Management**: Dynamic price updates with historical performance tracking
- **Asset Lifecycle**: Toggle asset active/inactive status for lifecycle management
- **Reward System**: Built-in RWT (RemoteWorkTech) fungible token rewards for participation
- **Performance Tracking**: Historical price and volume data storage
- **Pre-loaded Assets**: Comes with popular remote work tools (Zoom, Slack, Teams, Asana, Notion)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Token Standard**: SIP-010 fungible tokens (RWT)
- **Contract Owner**: Deployment address with administrative privileges

### Contract Components

#### Data Structures
- `synthetic-assets`: Core asset information (name, symbol, price, category, supply, status)
- `user-balances`: User asset holdings tracking
- `asset-performance`: Historical price and volume data
- `rwt-token`: Native fungible token for rewards

#### Error Codes
- `ERR-OWNER-ONLY (100)`: Unauthorized access to owner-only functions
- `ERR-NOT-TOKEN-OWNER (101)`: Transfer from unauthorized account
- `ERR-INSUFFICIENT-BALANCE (102)`: Insufficient balance for operation
- `ERR-ASSET-NOT-FOUND (103)`: Asset does not exist
- `ERR-INVALID-AMOUNT (104)`: Invalid amount specified
- `ERR-ASSET-ALREADY-EXISTS (105)`: Asset ID collision

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd RemoteWorkTech
   ```

2. **Navigate to the contract directory**
   ```bash
   cd RemoteWorkTech_contract
   ```

3. **Install dependencies**
   ```bash
   npm install
   ```

4. **Run tests**
   ```bash
   clarinet test
   # or
   npm test
   ```

## Usage Examples

### Creating a New Asset

```clarity
;; Only contract owner can create assets
(contract-call? .RemoteWorkTech create-asset
  "Discord Voice Chat"
  "DISCORD"
  u500000
  "Voice Communication")
```

### Minting Asset Tokens

```clarity
;; Mint 100 tokens of asset ID 1 to a user
(contract-call? .RemoteWorkTech mint-asset
  u1
  u100
  'SP1234567890ABCDEF...)
```

### Transferring Assets

```clarity
;; Transfer 50 tokens from sender to recipient
(contract-call? .RemoteWorkTech transfer-asset
  u1
  u50
  tx-sender
  'SP1234567890ABCDEF...)
```

### Querying Asset Information

```clarity
;; Get asset details
(contract-call? .RemoteWorkTech get-asset u1)

;; Get user balance
(contract-call? .RemoteWorkTech get-user-balance
  'SP1234567890ABCDEF...
  u1)

;; Get RWT token balance
(contract-call? .RemoteWorkTech get-rwt-balance
  'SP1234567890ABCDEF...)
```

## Contract Functions Documentation

### Public Functions

#### `create-asset`
- **Description**: Creates a new synthetic asset
- **Parameters**:
  - `name`: Asset name (max 50 chars)
  - `symbol`: Asset symbol (max 10 chars)
  - `initial-price`: Starting price in micro-STX
  - `category`: Asset category (max 30 chars)
- **Access**: Owner only
- **Returns**: Asset ID

#### `mint-asset`
- **Description**: Mints synthetic asset tokens and rewards RWT tokens
- **Parameters**:
  - `asset-id`: Target asset ID
  - `amount`: Number of tokens to mint
  - `recipient`: Receiving principal
- **Access**: Owner only
- **Returns**: Success boolean

#### `transfer-asset`
- **Description**: Transfers assets between users
- **Parameters**:
  - `asset-id`: Asset to transfer
  - `amount`: Transfer amount
  - `sender`: Sending principal (must be tx-sender)
  - `recipient`: Receiving principal
- **Access**: Token owner only
- **Returns**: Success boolean

#### `update-asset-price`
- **Description**: Updates asset price and records performance data
- **Parameters**:
  - `asset-id`: Target asset
  - `new-price`: New price in micro-STX
- **Access**: Owner only
- **Returns**: Success boolean

#### `toggle-asset-status`
- **Description**: Toggles asset active/inactive status
- **Parameters**: `asset-id`: Target asset
- **Access**: Owner only
- **Returns**: Success boolean

### Read-Only Functions

#### `get-asset`
- **Description**: Retrieves asset information
- **Parameters**: `asset-id`: Asset to query
- **Returns**: Asset data or none

#### `get-user-balance`
- **Description**: Gets user's balance for specific asset
- **Parameters**: `user`: User principal, `asset-id`: Asset ID
- **Returns**: Balance amount

#### `get-total-assets`
- **Description**: Returns total number of assets created
- **Returns**: Asset count

#### `get-asset-performance`
- **Description**: Gets historical performance data
- **Parameters**: `asset-id`: Asset ID, `timestamp`: Block height
- **Returns**: Performance data or none

#### `get-rwt-balance` / `get-total-rwt-supply`
- **Description**: RWT token balance and supply queries
- **Returns**: Token amounts

## Deployment Guide

### Devnet Deployment

1. **Start local devnet**
   ```bash
   clarinet integrate
   ```

2. **Deploy contract**
   ```bash
   clarinet deploy --devnet
   ```

### Testnet Deployment

1. **Configure testnet settings**
   ```bash
   # Edit settings/Testnet.toml with your wallet details
   ```

2. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   ```bash
   # Edit settings/Mainnet.toml with production wallet
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Pre-loaded Assets

The contract initializes with the following remote work technology assets:

| Asset ID | Name | Symbol | Category | Initial Price |
|----------|------|--------|----------|---------------|
| 1 | Zoom Video Conferencing | ZOOM | Video Conferencing | 1,000,000 |
| 2 | Slack Communication | SLACK | Team Communication | 800,000 |
| 3 | Microsoft Teams | TEAMS | Collaboration Suite | 950,000 |
| 4 | Asana Project Management | ASANA | Project Management | 600,000 |
| 5 | Notion Workspace | NOTION | Knowledge Management | 700,000 |

*Prices are denominated in micro-STX*

## Security Notes

### Access Control
- **Owner Privileges**: Only the contract owner (deployer) can create assets, mint tokens, update prices, and toggle asset status
- **Transfer Security**: Users can only transfer assets they own
- **Balance Verification**: All transfers verify sufficient balance before execution

### Input Validation
- **Amount Validation**: All amounts must be greater than zero
- **Asset Existence**: Operations verify asset existence before execution
- **Duplicate Prevention**: Asset creation prevents ID collisions

### Best Practices
- **Owner Key Security**: Keep the contract owner private key secure as it controls asset management
- **Price Updates**: Regularly update asset prices to reflect market conditions
- **Asset Lifecycle**: Use toggle functionality to manage deprecated or inactive assets
- **Balance Monitoring**: Monitor user balances and total supply for consistency

### Audit Considerations
- Review all public functions for potential reentrancy (not applicable in Clarity)
- Validate mathematical operations for overflow/underflow (Clarity has built-in protections)
- Test edge cases with zero amounts and non-existent assets
- Verify access control enforcement across all privileged operations

## Testing

Run the test suite to verify contract functionality:

```bash
npm test
# or
clarinet test --coverage
```

The test suite covers:
- Asset creation and validation
- Minting and balance updates
- Transfer functionality
- Price update mechanisms
- Access control enforcement
- Error condition handling

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the GitHub repository
- Check the [Clarity documentation](https://docs.stacks.co/clarity)
- Join the [Stacks Discord](https://discord.gg/stacks) community

---

**Disclaimer**: This smart contract is for educational and development purposes. Conduct thorough testing and security audits before mainnet deployment.