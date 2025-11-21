# FundSprint - Decentralized Crowdfunding on Stacks

A secure and transparent crowdfunding platform built with Clarity smart contracts on the Stacks blockchain. FundSprint enables creators to launch time-limited campaigns and receive STX token funding from supporters.

## Overview

FundSprint is a decentralized crowdfunding platform that leverages the security and transparency of the Stacks blockchain. Unlike traditional crowdfunding platforms, FundSprint:

- **Eliminates intermediaries** - Direct peer-to-peer transactions
- **Ensures transparency** - All transactions are on-chain and verifiable
- **Guarantees fund security** - Smart contract holds funds until conditions are met
- **Provides automatic refunds** - Failed campaigns automatically enable refunds

## Features

### Core Functionality

✅ **Campaign Creation**
- Set custom funding goals in STX
- Define campaign duration in blocks
- Add detailed descriptions (up to 500 characters)

✅ **Flexible Funding**
- Multiple contributions per user
- Real-time tracking of total funds
- Transparent contribution history

✅ **Smart Fund Management**
- Automatic goal verification
- Deadline enforcement
- Withdrawal only after successful campaigns

✅ **Investor Protection**
- Full refunds for failed campaigns
- No platform fees or middlemen
- Immutable campaign terms

✅ **Campaign Management**
- Track all your campaigns
- Cancel campaigns with no contributions
- View contribution history

## Contract Architecture

### Data Structures

#### Campaigns Map
Stores all campaign information:
```clarity
{
  creator: principal,
  title: (string-ascii 100),
  description: (string-ascii 500),
  goal: uint,
  deadline: uint,
  total-funded: uint,
  withdrawn: bool,
  active: bool
}
```

#### Contributions Map
Tracks individual contributions:
```clarity
Key: {campaign-id: uint, contributor: principal}
Value: uint (contribution amount)
```

#### User Campaigns Map
Links users to their created campaigns:
```clarity
Key: principal
Value: (list 100 uint)
```

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `err-owner-only` | u100 | Only campaign creator can perform action |
| `err-not-found` | u101 | Campaign does not exist |
| `err-already-exists` | u102 | Resource already exists |
| `err-expired` | u103 | Campaign deadline has passed |
| `err-not-expired` | u104 | Campaign deadline not yet reached |
| `err-goal-not-met` | u105 | Funding goal not achieved |
| `err-goal-met` | u106 | Cannot refund, goal was met |
| `err-invalid-amount` | u107 | Invalid funding amount |
| `err-no-contribution` | u108 | No contribution found |
| `err-transfer-failed` | u109 | STX transfer failed |
| `err-invalid-params` | u110 | Invalid function parameters |

## Installation & Deployment

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v14+ (optional, for testing)
- Stacks wallet (Hiro Wallet or Leather)

### Setup

1. **Clone or create a new Clarinet project:**
```bash
clarinet new fundsprint
cd fundsprint
```

2. **Add the contract:**
```bash
# Create contract file
touch contracts/fundsprint.clar

# Copy the contract code into fundsprint.clar
```

3. **Configure Clarinet.toml:**
```toml
[project]
name = "fundsprint"
description = "Decentralized crowdfunding platform"
authors = ["Your Name"]

[contracts.fundsprint]
path = "contracts/fundsprint.clar"
```

4. **Check syntax:**
```bash
clarinet check
```

5. **Deploy to testnet:**
```bash
clarinet deploy --testnet
```

6. **Deploy to mainnet:**
```bash
clarinet deploy --mainnet
```

## Usage Guide

### For Campaign Creators

#### 1. Create a Campaign

```clarity
(contract-call? .fundsprint create-campaign 
  "Launch My Product" 
  "Help me launch an innovative blockchain product that will revolutionize DeFi"
  u1000000000 ;; Goal: 1000 STX (in microSTX)
  u1440       ;; Duration: ~10 days (1440 blocks)
)
```

**Parameters:**
- `title`: Campaign name (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `goal`: Funding target in microSTX (1 STX = 1,000,000 microSTX)
- `duration`: Campaign length in blocks (~144 blocks per day)

**Returns:** Campaign ID (uint)

#### 2. Withdraw Funds (After Success)

```clarity
(contract-call? .fundsprint withdraw-funds u0)
```

**Requirements:**
- Must be campaign creator
- Deadline must have passed
- Goal must be met
- Funds not already withdrawn

#### 3. Cancel Campaign (Before Funding)

```clarity
(contract-call? .fundsprint cancel-campaign u0)
```

**Requirements:**
- Must be campaign creator
- No contributions received yet

### For Contributors

#### 1. Fund a Campaign

```clarity
(contract-call? .fundsprint fund-campaign 
  u0          ;; Campaign ID
  u50000000   ;; Amount: 50 STX (in microSTX)
)
```

**Requirements:**
- Campaign must be active
- Deadline not passed
- Amount must be greater than 0

#### 2. Request Refund (After Failure)

```clarity
(contract-call? .fundsprint refund u0)
```

**Requirements:**
- Deadline must have passed
- Goal was not met
- You must have contributed to the campaign

### Read-Only Functions

#### Get Campaign Details

```clarity
(contract-call? .fundsprint get-campaign u0)
```

#### Check Your Contribution

```clarity
(contract-call? .fundsprint get-contribution u0 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### List Your Campaigns

```clarity
(contract-call? .fundsprint get-user-campaigns 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Check if Campaign Expired

```clarity
(contract-call? .fundsprint is-campaign-expired u0)
```

#### Check if Goal Met

```clarity
(contract-call? .fundsprint is-goal-met u0)
```

## Function Reference

### Public Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `create-campaign` | title, description, goal, duration | `(response uint uint)` | Creates a new campaign |
| `fund-campaign` | campaign-id, amount | `(response bool uint)` | Contribute to a campaign |
| `withdraw-funds` | campaign-id | `(response bool uint)` | Creator withdraws successful campaign funds |
| `refund` | campaign-id | `(response bool uint)` | Contributor gets refund from failed campaign |
| `cancel-campaign` | campaign-id | `(response bool uint)` | Creator cancels unfunded campaign |

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-campaign` | campaign-id | `(optional campaign)` | Retrieves campaign details |
| `get-contribution` | campaign-id, contributor | `uint` | Gets user's contribution amount |
| `get-user-campaigns` | user | `(list 100 uint)` | Lists campaigns created by user |
| `get-campaign-nonce` | none | `uint` | Gets next campaign ID |
| `is-campaign-expired` | campaign-id | `bool` | Checks if deadline passed |
| `is-goal-met` | campaign-id | `bool` | Checks if funding goal reached |

## Security Considerations

### Smart Contract Security

✅ **Access Control**
- Only campaign creators can withdraw or cancel
- Contributors can only refund their own contributions

✅ **State Validation**
- All state changes are validated before execution
- Double-withdrawal prevention
- Expired campaign checks

✅ **Fund Safety**
- Funds held in contract until conditions met
- Automatic refund mechanism
- No emergency withdrawal by contract owner

✅ **Input Validation**
- All parameters validated before processing
- Prevention of zero-amount transfers
- Deadline enforcement

### Best Practices for Users

**For Creators:**
- Set realistic funding goals
- Provide detailed, honest descriptions
- Choose appropriate campaign duration
- Communicate with contributors

**For Contributors:**
- Research campaigns before contributing
- Verify campaign details on-chain
- Monitor campaign progress
- Request refund promptly if goal not met

## Testing

### Unit Tests

Create a test file `tests/fundsprint_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Can create a campaign",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get("deployer")!;
        
        let block = chain.mineBlock([
            Tx.contractCall(
                "fundsprint",
                "create-campaign",
                [
                    types.ascii("Test Campaign"),
                    types.ascii("Testing the contract"),
                    types.uint(1000000000),
                    types.uint(1440)
                ],
                deployer.address
            )
        ]);
        
        assertEquals(block.receipts.length, 1);
        assertEquals(block.receipts[0].result, '(ok u0)');
    }
});

Clarinet.test({
    name: "Can fund a campaign",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get("deployer")!;
        const wallet1 = accounts.get("wallet_1")!;
        
        let block = chain.mineBlock([
            Tx.contractCall(
                "fundsprint",
                "create-campaign",
                [
                    types.ascii("Test Campaign"),
                    types.ascii("Testing"),
                    types.uint(1000000000),
                    types.uint(1440)
                ],
                deployer.address
            ),
            Tx.contractCall(
                "fundsprint",
                "fund-campaign",
                [types.uint(0), types.uint(50000000)],
                wallet1.address
            )
        ]);
        
        assertEquals(block.receipts.length, 2);
        assertEquals(block.receipts[1].result, '(ok true)');
    }
});
```

Run tests:
```bash
clarinet test
```

### Manual Testing on Testnet

1. Deploy to testnet
2. Use Stacks Explorer to interact with contract
3. Monitor transactions and events
4. Verify state changes

## FAQ

**Q: What happens if a campaign doesn't meet its goal?**  
A: Contributors can request full refunds after the deadline passes. The smart contract ensures all contributions are returned.

**Q: Can I contribute multiple times to the same campaign?**  
A: Yes! Each contribution is added to your total for that campaign.

**Q: What if the creator never withdraws successful campaign funds?**  
A: The funds remain locked in the contract. Only the creator can withdraw, ensuring funds can't be misappropriated.

**Q: Can I edit my campaign after creation?**  
A: No, campaign terms are immutable once created. This ensures transparency and trust.

**Q: How long is a block on Stacks?**  
A: Approximately 10 minutes. Plan your campaign duration accordingly (~144 blocks per day).

**Q: Are there any fees?**  
A: Only standard Stacks network transaction fees. The FundSprint contract itself charges no fees.

**Q: What's the maximum campaign duration?**  
A: While there's no hard limit, practical campaigns should be under 30 days (4320 blocks).

**Q: Can I see all campaigns on the platform?**  
A: You can query individual campaigns by ID or list campaigns by creator. A frontend would typically index all campaigns.

## Example Scenarios

### Scenario 1: Successful Campaign

1. Alice creates a campaign: Goal 500 STX, Duration 1440 blocks
2. Bob contributes 200 STX
3. Charlie contributes 300 STX
4. Deadline passes with 500 STX raised
5. Alice withdraws 500 STX
6. Campaign marked as completed

### Scenario 2: Failed Campaign

1. Alice creates a campaign: Goal 1000 STX, Duration 1440 blocks
2. Bob contributes 300 STX
3. Charlie contributes 200 STX
4. Deadline passes with only 500 STX raised
5. Bob requests refund and receives 300 STX
6. Charlie requests refund and receives 200 STX

### Scenario 3: Campaign Cancellation

1. Alice creates a campaign
2. No one has contributed yet
3. Alice decides to cancel
4. Campaign marked as inactive
5. Future contributions blocked

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

### Development Workflow

```bash
# Make changes to contract
vim contracts/fundsprint.clar

# Check syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet for testing
clarinet deploy --testnet
```

## Roadmap

- [ ] Add campaign categories
- [ ] Implement milestone-based funding
- [ ] Add campaign updates functionality
- [ ] Create governance token for platform decisions
- [ ] Build web frontend
- [ ] Add multi-signature support for large campaigns
- [ ] Implement recurring contributions