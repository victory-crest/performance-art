# Performance Art IP Registry

A smart contract for registering, managing, and transferring ownership of live performance art and theatrical works on the Stacks blockchain.

## Overview

The Performance Art IP Registry provides a decentralized solution for artists and creators to establish verifiable ownership of their live performance art, theatrical productions, dance performances, and musical works. Built on the Stacks blockchain using Clarity smart contract language, this registry enables creators to protect their intellectual property rights while facilitating licensing and ownership transfers.

## Features

### Work Registration
- Register performance art works with comprehensive metadata
- Support for multiple work types: theater, dance, performance art, musical
- Store title, description, creation date, and optional URI links
- Immutable creator attribution
- Automatic ownership tracking

### Ownership Management
- Transfer ownership of registered works
- Track ownership history through blockchain records
- Query works by owner
- Count total works per owner
- Verify ownership status

### Licensing System
- Set customizable licensing terms for each work
- Define license fees and conditions
- Grant time-limited or perpetual licenses
- Track active licensees
- Revoke licenses when necessary

### Metadata Management
- Update work descriptions and URIs
- Maintain original creator information
- Link to external metadata and media resources

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Performance Works
Each registered work contains:
- `title` (string-ascii 256): Work title
- `creator` (principal): Original creator address
- `owner` (principal): Current owner address
- `description` (string-utf8 1024): Work description
- `creation-date` (uint): Original creation date
- `registration-date` (uint): Blockchain registration block height
- `work-type` (string-ascii 64): Type of performance work
- `uri` (optional string-ascii 256): Link to additional metadata

#### License Information
- `is-licensable` (bool): Whether work can be licensed
- `license-terms` (string-utf8 512): Terms and conditions
- `license-fee` (uint): Fee in microSTX

#### Licensee Records
- `granted-date` (uint): Block height when license granted
- `expiry-date` (optional uint): License expiration block
- `active` (bool): Current license status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for development tools)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd performance-art
```

2. Navigate to the contract directory:
```bash
cd performance-art_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract setup:
```bash
clarinet check
```

## Usage Examples

### Registering a Work

```clarity
(contract-call? .performance-art register-work
    "Hamlet: A Modern Retelling"
    u"A contemporary adaptation of Shakespeare's Hamlet set in modern-day corporate America"
    u1704067200  ;; Unix timestamp for creation date
    "theater"
    (some "ipfs://QmX...metadata"))
```

**Response**: `(ok u1)` - Returns the new work ID

### Transferring Ownership

```clarity
(contract-call? .performance-art transfer-work
    u1  ;; work-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)  ;; new owner address
```

**Response**: `(ok true)`

### Setting License Terms

```clarity
(contract-call? .performance-art set-license-terms
    u1  ;; work-id
    true  ;; is-licensable
    u"Non-exclusive performance rights for up to 10 shows. Attribution required."
    u5000000)  ;; license fee in microSTX (5 STX)
```

**Response**: `(ok true)`

### Granting a License

```clarity
(contract-call? .performance-art grant-license
    u1  ;; work-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; licensee
    (some u1050000))  ;; expiry block height (optional)
```

**Response**: `(ok true)`

### Updating Work Metadata

```clarity
(contract-call? .performance-art update-work-metadata
    u1  ;; work-id
    u"Updated description with additional performance notes"
    (some "ipfs://QmY...updated-metadata"))
```

**Response**: `(ok true)`

### Querying Work Information

```clarity
;; Get complete work details
(contract-call? .performance-art get-work u1)

;; Get current owner
(contract-call? .performance-art get-work-owner u1)

;; Check if address owns work
(contract-call? .performance-art is-work-owner u1 tx-sender)

;; Get owner's total work count
(contract-call? .performance-art get-owner-work-count tx-sender)

;; Get license information
(contract-call? .performance-art get-license-info u1)

;; Check active license status
(contract-call? .performance-art has-active-license u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### `register-work`
Registers a new performance art work to the blockchain.

**Parameters**:
- `title` (string-ascii 256): Work title (required, non-empty)
- `description` (string-utf8 1024): Detailed description
- `creation-date` (uint): Original creation date (Unix timestamp or custom)
- `work-type` (string-ascii 64): Type of work (required, non-empty)
- `uri` (optional string-ascii 256): Link to metadata/media

**Returns**: `(ok uint)` - The new work ID

**Errors**:
- `err-invalid-input` (u104): Empty title or work-type

#### `transfer-work`
Transfers ownership of a registered work to a new owner.

**Parameters**:
- `work-id` (uint): ID of the work to transfer
- `new-owner` (principal): Address of the new owner

**Returns**: `(ok true)`

**Errors**:
- `err-not-found` (u101): Work ID does not exist
- `err-unauthorized` (u102): Caller is not the current owner

#### `update-work-metadata`
Updates the description and URI of a work. Only callable by current owner.

**Parameters**:
- `work-id` (uint): ID of the work
- `description` (string-utf8 1024): New description
- `uri` (optional string-ascii 256): New URI

**Returns**: `(ok true)`

**Errors**:
- `err-not-found` (u101): Work ID does not exist
- `err-unauthorized` (u102): Caller is not the current owner

#### `set-license-terms`
Sets licensing terms for a work. Only callable by current owner.

**Parameters**:
- `work-id` (uint): ID of the work
- `is-licensable` (bool): Whether work can be licensed
- `license-terms` (string-utf8 512): Terms and conditions
- `license-fee` (uint): Fee in microSTX

**Returns**: `(ok true)`

**Errors**:
- `err-not-found` (u101): Work ID does not exist
- `err-unauthorized` (u102): Caller is not the current owner

#### `grant-license`
Grants a license to perform/use the work. Only callable by current owner.

**Parameters**:
- `work-id` (uint): ID of the work
- `licensee` (principal): Address receiving the license
- `expiry-date` (optional uint): Block height when license expires (none = perpetual)

**Returns**: `(ok true)`

**Errors**:
- `err-not-found` (u101): Work ID or license terms do not exist
- `err-unauthorized` (u102): Caller is not owner or work is not licensable

#### `revoke-license`
Revokes an active license. Only callable by current owner.

**Parameters**:
- `work-id` (uint): ID of the work
- `licensee` (principal): Address of the licensee

**Returns**: `(ok true)`

**Errors**:
- `err-not-found` (u101): Work ID or license does not exist
- `err-unauthorized` (u102): Caller is not the current owner

### Read-Only Functions

#### `get-work`
Returns complete work details for a given work ID.

**Parameters**: `work-id` (uint)

**Returns**: `(ok (optional {...}))` - Work details or none

#### `get-work-owner`
Returns the current owner of a work.

**Parameters**: `work-id` (uint)

**Returns**: `(ok (optional principal))` - Owner address or none

#### `is-work-owner`
Checks if an account is the owner of a specific work.

**Parameters**: `work-id` (uint), `account` (principal)

**Returns**: `(ok bool)`

#### `get-owner-work-count`
Returns the total number of works owned by an address.

**Parameters**: `owner` (principal)

**Returns**: `(ok uint)` - Count of works owned

#### `owns-work`
Checks if an owner has a specific work in their collection.

**Parameters**: `owner` (principal), `work-id` (uint)

**Returns**: `(ok bool)`

#### `get-license-info`
Returns licensing information for a work.

**Parameters**: `work-id` (uint)

**Returns**: `(ok (optional {...}))` - License details or none

#### `get-licensee-info`
Returns license details for a specific licensee.

**Parameters**: `work-id` (uint), `licensee` (principal)

**Returns**: `(ok (optional {...}))` - Licensee record or none

#### `has-active-license`
Checks if a licensee has an active, non-expired license.

**Parameters**: `work-id` (uint), `licensee` (principal)

**Returns**: `(ok bool)`

#### `get-current-work-id`
Returns the current work ID nonce (total works registered).

**Returns**: `(ok uint)` - Current work ID counter

## Deployment Guide

### Local Testing with Clarinet

1. Run contract tests:
```bash
clarinet test
```

2. Open Clarinet console for interactive testing:
```bash
clarinet console
```

3. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Ensure you have testnet STX in your wallet

3. Deploy using Clarinet:
```bash
clarinet deployment generate --testnet
clarinet deployment apply --testnet
```

4. Verify deployment on [Stacks Explorer Testnet](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Review and audit the contract code thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Ensure sufficient STX for deployment fees

4. Generate deployment plan:
```bash
clarinet deployment generate --mainnet
```

5. Review the deployment plan carefully

6. Deploy to mainnet:
```bash
clarinet deployment apply --mainnet
```

7. Verify on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control
- Only work owners can transfer ownership
- Only work owners can update metadata
- Only work owners can set license terms and grant/revoke licenses
- Creator attribution is immutable and cannot be changed

### Input Validation
- Title and work-type must be non-empty strings
- All string inputs have maximum length restrictions to prevent storage abuse
- Work IDs are automatically generated to prevent collisions

### Ownership Tracking
- Multiple data structures ensure ownership consistency
- Ownership transfers atomically update all relevant maps
- Work counts are maintained accurately during transfers

### Licensing Safeguards
- Licenses can only be granted if work is marked as licensable
- License terms must be set before granting licenses
- Active licenses can be revoked by owner at any time
- Expiry dates are checked against current block height

### Considerations
- Contract does not handle payment processing for license fees
- License fee enforcement must be implemented separately or off-chain
- No built-in dispute resolution mechanism
- Work metadata is stored on-chain with size limitations
- Consider using IPFS or similar for large metadata/media files

### Recommended Practices
- Store large files off-chain (IPFS, Arweave) and reference via URI
- Verify work ownership before any off-chain transactions
- Implement additional payment contracts for automated licensing fees
- Maintain off-chain records as backup documentation
- Conduct thorough audits before mainnet deployment

## Error Codes

- `u100` - `err-owner-only`: Operation restricted to contract owner
- `u101` - `err-not-found`: Requested resource does not exist
- `u102` - `err-unauthorized`: Caller lacks permission for operation
- `u103` - `err-already-exists`: Resource already exists
- `u104` - `err-invalid-input`: Invalid input parameters
- `u105` - `err-transfer-failed`: Ownership transfer failed

## License

This smart contract is provided as-is for use in managing intellectual property rights for performance art on the Stacks blockchain.

## Contributing

Contributions are welcome. Please ensure all changes include:
- Comprehensive tests
- Updated documentation
- Security considerations
- Clarity best practices compliance

## Support

For issues, questions, or contributions, please refer to the project repository.
