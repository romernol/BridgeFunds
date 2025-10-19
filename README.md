# BridgeFunds

A multi-signature wallet smart contract for bridge financing on the Stacks blockchain, requiring multiple lender approvals for fund disbursement.

## Overview

BridgeFunds is a Clarity smart contract that implements a secure multi-signature wallet system designed specifically for bridge financing operations. The contract enables multiple lenders to collectively manage funds and approve disbursements through a proposal-based voting mechanism, ensuring transparent and secure distribution of bridge financing.

## Features

- **Multi-Signature Authorization**: Requires configurable number of lender approvals before executing fund transfers
- **Lender Management**: Owner can add or remove authorized lenders from the system
- **Proposal-Based Funding**: Structured proposal system with descriptions and expiry mechanisms
- **Time-Limited Proposals**: Proposals automatically expire after specified block height
- **Flexible Approval Thresholds**: Configurable required approval count adaptable to lender changes
- **Fund Deposits**: Accept STX deposits from any party into the bridge fund
- **Transparent Tracking**: Complete visibility of proposal status, approvals, and fund balances
- **Security Controls**: Owner-only administrative functions with built-in safety checks
- **Emergency Withdrawal**: Owner emergency withdrawal capability for fund recovery

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Token Standard**: STX (native Stacks token)
- **Default Required Approvals**: 2 lenders
- **Description Length**: Maximum 256 ASCII characters per proposal

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- Node.js (v14 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BridgeFunds
```

2. Navigate to the contract directory:
```bash
cd BridgeFunds_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation by running tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Initialize the Contract

```clarity
;; Initialize the contract (owner becomes first lender)
(contract-call? .BridgeFunds initialize)
```

### Add Lenders

```clarity
;; Add a new lender (owner only)
(contract-call? .BridgeFunds add-lender 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Deposit Funds

```clarity
;; Deposit 1000 STX into the bridge fund
(contract-call? .BridgeFunds deposit u1000000000)
```

### Create a Funding Proposal

```clarity
;; Create proposal to fund recipient with 500 STX, expiring in 144 blocks (~1 day)
(contract-call? .BridgeFunds create-proposal
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  u500000000
  "Bridge financing for Project Alpha"
  u144)
```

### Approve a Proposal

```clarity
;; Approve proposal with ID 0
(contract-call? .BridgeFunds approve-proposal u0)
```

### Execute an Approved Proposal

```clarity
;; Execute proposal after reaching required approvals
(contract-call? .BridgeFunds execute-proposal u0)
```

### Query Contract State

```clarity
;; Check if address is a lender
(contract-call? .BridgeFunds get-lender-status 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get proposal details
(contract-call? .BridgeFunds get-proposal u0)

;; Check approval status for specific lender
(contract-call? .BridgeFunds get-approval-status u0 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get contract balance
(contract-call? .BridgeFunds get-contract-balance)

;; Get required approvals threshold
(contract-call? .BridgeFunds get-required-approvals)

;; Get total number of lenders
(contract-call? .BridgeFunds get-total-lenders)
```

## Contract Functions Documentation

### Public Functions

#### initialize
Initializes the contract and adds the contract owner as the first lender.

- **Access**: Owner only
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-already-lender`

#### add-lender
Adds a new authorized lender to the system.

- **Access**: Owner only
- **Parameters**:
  - `new-lender` (principal): Address of the new lender
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-already-lender`

#### remove-lender
Removes a lender from the system.

- **Access**: Owner only
- **Parameters**:
  - `lender-to-remove` (principal): Address of the lender to remove
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-not-lender`, `err-min-lenders-required`
- **Note**: Automatically adjusts required approvals if necessary

#### set-required-approvals
Configures the number of approvals needed to execute proposals.

- **Access**: Owner only
- **Parameters**:
  - `new-requirement` (uint): Number of required approvals
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-invalid-amount`
- **Constraint**: Must be greater than 0 and not exceed total lenders

#### deposit
Deposits STX into the bridge fund.

- **Access**: Public
- **Parameters**:
  - `amount` (uint): Amount of STX to deposit (in microSTX)
- **Returns**: `(response bool uint)`
- **Errors**: `err-invalid-amount`

#### create-proposal
Creates a new funding proposal for lender approval.

- **Access**: Lenders only
- **Parameters**:
  - `recipient` (principal): Address to receive funds
  - `amount` (uint): Amount to disburse (in microSTX)
  - `description` (string-ascii 256): Proposal description
  - `expiry-blocks` (uint): Number of blocks until expiry
- **Returns**: `(response uint uint)` - Returns proposal ID
- **Errors**: `err-not-lender`, `err-invalid-amount`

#### approve-proposal
Approves an existing proposal.

- **Access**: Lenders only
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal to approve
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-lender`, `err-invalid-proposal`, `err-already-approved`, `err-already-executed`, `err-proposal-expired`

#### execute-proposal
Executes a proposal that has reached the required approval threshold.

- **Access**: Lenders only
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal to execute
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-lender`, `err-invalid-proposal`, `err-already-executed`, `err-proposal-expired`, `err-insufficient-approvals`, `err-insufficient-balance`

#### withdraw-all
Emergency function to withdraw all contract funds to the owner.

- **Access**: Owner only
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only`, `err-insufficient-balance`
- **Warning**: Use with extreme caution

### Read-Only Functions

#### get-lender-status
Returns whether an address is an authorized lender.

- **Parameters**: `address` (principal)
- **Returns**: `(response bool uint)`

#### get-proposal
Retrieves complete proposal information.

- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response (optional proposal-data) uint)`

#### get-approval-status
Checks if a specific lender has approved a proposal.

- **Parameters**:
  - `proposal-id` (uint)
  - `lender` (principal)
- **Returns**: `(response bool uint)`

#### get-required-approvals
Returns the current approval threshold.

- **Parameters**: None
- **Returns**: `(response uint uint)`

#### get-total-lenders
Returns the total number of authorized lenders.

- **Parameters**: None
- **Returns**: `(response uint uint)`

#### get-contract-balance
Returns the contract's current STX balance.

- **Parameters**: None
- **Returns**: `(response uint uint)`

#### get-proposal-nonce
Returns the next proposal ID (total proposals created).

- **Parameters**: None
- **Returns**: `(response uint uint)`

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize the contract:
```clarity
(contract-call? .BridgeFunds initialize)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Initialize the contract using Clarinet or Stacks Explorer

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test on devnet and testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Initialize and configure lenders immediately after deployment

## Security Notes

### Best Practices

- **Initialization**: Always call `initialize` immediately after deployment
- **Lender Management**: Carefully vet all lenders before adding them to the system
- **Approval Threshold**: Set required approvals appropriate to your risk tolerance (higher = more secure)
- **Proposal Expiry**: Use reasonable expiry periods (144 blocks ≈ 24 hours on Stacks)
- **Amount Verification**: Always verify proposal amounts before approval
- **Double-Check Recipients**: Confirm recipient addresses are correct before approving proposals
- **Monitor Activity**: Regularly check contract balance and proposal status

### Security Considerations

1. **Owner Privileges**: The contract owner has significant control:
   - Can add/remove lenders
   - Can adjust approval requirements
   - Has emergency withdrawal capability
   - Choose a secure owner address (preferably a multi-sig wallet)

2. **Minimum Lenders**: Contract enforces at least one lender must remain in the system

3. **Proposal Expiry**: Expired proposals cannot be approved or executed, preventing stale transactions

4. **Duplicate Approvals**: Lenders cannot approve the same proposal multiple times

5. **Balance Checks**: Execution fails if contract has insufficient funds

6. **Immutable Proposals**: Once created, proposals cannot be modified, only approved or rejected

### Known Limitations

- Proposals cannot be cancelled or modified after creation
- Expired proposals remain in storage but cannot be executed
- Owner's emergency withdrawal function bypasses proposal system (use with extreme caution)
- No built-in mechanism to return funds from executed proposals

### Audit Status

This contract has not undergone a formal security audit. Use at your own risk and consider a professional audit before deploying to mainnet with significant funds.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner |
| u101 | err-not-lender | Action requires authorized lender |
| u102 | err-already-lender | Address is already a lender |
| u103 | err-invalid-proposal | Proposal ID does not exist |
| u104 | err-already-approved | Lender has already approved this proposal |
| u105 | err-insufficient-approvals | Proposal lacks required approvals |
| u106 | err-already-executed | Proposal has already been executed |
| u107 | err-insufficient-balance | Contract has insufficient STX balance |
| u108 | err-invalid-amount | Invalid or zero amount specified |
| u109 | err-proposal-expired | Proposal has passed its expiry block |
| u110 | err-min-lenders-required | Cannot remove last lender |

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

This project is provided as-is for educational and development purposes. Please ensure proper licensing before commercial use.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract handles financial transactions. Use at your own risk. Always test thoroughly on devnet and testnet before mainnet deployment. Consider a professional security audit before deploying with real funds.
