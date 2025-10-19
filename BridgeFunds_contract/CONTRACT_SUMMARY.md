# BridgeFunds Smart Contract

## Overview
BridgeFunds is a multi-signature wallet smart contract for bridge financing that requires multiple lender approvals before funds can be disbursed.

## Key Features

### 1. **Multi-Signature Functionality**
- Configurable number of required approvals (default: 2)
- Only authorized lenders can create and approve proposals
- Prevents single-point-of-failure in fund management

### 2. **Lender Management**
- Contract owner can add/remove lenders
- System tracks total number of lenders
- Automatic adjustment of approval requirements when lenders are removed

### 3. **Proposal System**
- Lenders create funding proposals with:
  - Recipient address
  - Amount to disburse
  - Description (up to 256 characters)
  - Expiry deadline (in blocks)
- Proposals track approval count
- Prevents double-approval from same lender
- Proposals expire after specified block height

### 4. **Fund Management**
- Anyone can deposit STX into the bridge fund
- Funds are held securely in contract
- Withdrawals only through approved proposals
- Emergency withdrawal function (owner-only)

## Core Functions

### Administrative Functions
- `initialize()` - Initialize contract with owner as first lender
- `add-lender(principal)` - Add a new lender (owner only)
- `remove-lender(principal)` - Remove a lender (owner only)
- `set-required-approvals(uint)` - Set approval threshold (owner only)

### Funding Functions
- `deposit(amount)` - Deposit STX into bridge fund
- `create-proposal(recipient, amount, description, expiry-blocks)` - Create funding proposal
- `approve-proposal(proposal-id)` - Approve a proposal (lenders only)
- `execute-proposal(proposal-id)` - Execute approved proposal
- `withdraw-all()` - Emergency withdrawal (owner only)

### Read-Only Functions
- `get-lender-status(address)` - Check if address is a lender
- `get-proposal(proposal-id)` - Get proposal details
- `get-approval-status(proposal-id, lender)` - Check if lender approved
- `get-required-approvals()` - Get current approval threshold
- `get-total-lenders()` - Get total number of lenders
- `get-contract-balance()` - Get contract STX balance
- `get-proposal-nonce()` - Get next proposal ID

## Security Features

1. **Access Control**: Only lenders can create/approve proposals
2. **Double-Approval Prevention**: Each lender can only approve once per proposal
3. **Expiry System**: Proposals have deadlines to prevent stale approvals
4. **Balance Checks**: Ensures sufficient funds before execution
5. **Execution Lock**: Proposals can only be executed once
6. **Minimum Lenders**: Prevents removal of all lenders

## Error Codes
- `u100` - Owner only operation
- `u101` - Not a lender
- `u102` - Already a lender
- `u103` - Invalid proposal
- `u104` - Already approved
- `u105` - Insufficient approvals
- `u106` - Already executed
- `u107` - Insufficient balance
- `u108` - Invalid amount
- `u109` - Proposal expired
- `u110` - Minimum lenders required

## Usage Example

1. Deploy contract and initialize
2. Owner adds lenders
3. Anyone deposits STX into fund
4. Lender creates proposal for bridge financing
5. Other lenders approve the proposal
6. Once threshold met, any lender executes proposal
7. Funds automatically transferred to recipient

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Minor warnings about unchecked data (expected for user inputs)
