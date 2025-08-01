# BitCredit Protocol

## Bitcoin-Native Trustless Lending on Stacks

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Stacks](https://img.shields.io/badge/Built%20on-Stacks-5546FF)](https://stacks.co)
[![Clarity](https://img.shields.io/badge/Language-Clarity-orange)](https://clarity-lang.org)

## Overview

BitCredit Protocol is a revolutionary peer-to-pool lending infrastructure that leverages Bitcoin's security through Stacks Layer 2. The protocol features algorithmic credit scoring and adaptive collateralization mechanisms designed for the decentralized economy.

### Key Features

- **🏦 Bitcoin-Native Lending**: Built on Stacks for Bitcoin security
- **📊 Dynamic Credit Scoring**: On-chain reputation system (50-100 score range)
- **⚖️ Adaptive Collateralization**: Lower collateral for higher credit scores
- **🔄 Interest Rate Optimization**: Credit-based preferential rates
- **🔒 Trustless Operations**: Smart contract automation
- **📈 Progressive Improvement**: Credit scores improve with successful repayments

## System Architecture

### Core Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   User Profiles │    │   Loan Engine   │    │  Risk Manager   │
│                 │    │                 │    │                 │
│ • Credit Score  │◄──►│ • Loan Creation │◄──►│ • Collateral    │
│ • History       │    │ • Repayments    │    │ • Interest Calc │
│ • Active Loans  │    │ • Defaults      │    │ • Score Updates │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │ Protocol State  │
                    │                 │
                    │ • Total Locked  │
                    │ • Loan Counter  │
                    │ • Admin Funcs   │
                    └─────────────────┘
```

### Contract Architecture

#### Data Structures

1. **UserScores Map**
   - Credit score (50-100 range)
   - Total borrowed/repaid amounts
   - Loan statistics
   - Last update timestamp

2. **Loans Map**
   - Borrower information
   - Loan terms and status
   - Collateral and repayment tracking
   - Interest rate and due date

3. **UserLoans Map**
   - Active loan tracking per user
   - Maximum 20 active loans per user

#### Smart Contract Functions

**Public Functions:**

- `initialize-score()` - Creates initial credit profile
- `request-loan(amount, collateral, duration)` - Creates new loan
- `repay-loan(loan-id, amount)` - Processes repayments
- `mark-loan-defaulted(loan-id)` - Admin function for defaults

**Read-Only Functions:**

- `get-user-score(user)` - Retrieves credit profile
- `get-loan(loan-id)` - Fetches loan details
- `get-user-active-loans(user)` - Lists active loans

## Data Flow

### Loan Creation Process

```mermaid
graph TD
    A[User Requests Loan] --> B{Credit Score ≥ 70?}
    B -->|No| C[Reject: Insufficient Score]
    B -->|Yes| D[Calculate Required Collateral]
    D --> E{Sufficient Collateral?}
    E -->|No| F[Reject: Insufficient Collateral]
    E -->|Yes| G[Transfer Collateral to Contract]
    G --> H[Create Loan Record]
    H --> I[Update User Loan Registry]
    I --> J[Disburse Loan Amount]
    J --> K[Update Protocol State]
    K --> L[Return Loan ID]
```

### Repayment Process

```mermaid
graph TD
    A[User Repays Loan] --> B{Valid Loan & Borrower?}
    B -->|No| C[Reject: Unauthorized/Invalid]
    B -->|Yes| D[Transfer Payment to Contract]
    D --> E[Update Loan Status]
    E --> F{Full Repayment?}
    F -->|No| G[Partial Repayment Recorded]
    F -->|Yes| H[Mark Loan Complete]
    H --> I[Improve Credit Score +2]
    I --> J[Return Collateral]
    J --> K[Update Protocol State]
```

## Credit Scoring System

### Score Calculation

- **Initial Score**: 50 (minimum)
- **Maximum Score**: 100
- **Minimum Loan Eligibility**: 70

### Score Adjustments

- **Successful Repayment**: +2 points
- **Loan Default**: -10 points
- **Score Bounds**: Maintained within 50-100 range

### Benefits by Score Range

| Score Range | Collateral Ratio | Interest Rate | Max Active Loans |
|-------------|------------------|---------------|------------------|
| 70-79       | ~65-70%         | ~6-7%         | 5                |
| 80-89       | ~55-65%         | ~5-6%         | 5                |
| 90-100      | ~45-55%         | ~4-5%         | 5                |

## Risk Management

### Collateral Requirements

The protocol calculates dynamic collateral requirements:

```clarity
collateral-ratio = 100 - (score * 50 / 100)
required-collateral = (amount * collateral-ratio) / 100
```

### Interest Rate Calculation

Interest rates are inversely correlated with credit scores:

```clarity
base-rate = 10%
interest-rate = base-rate - (score * 5 / 100)
```

### Default Handling

- Loans are marked as defaulted after due date
- Only contract owner can mark defaults
- Defaulted loans trigger credit score penalties
- Collateral is retained by the protocol

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) for deployment
- STX tokens for collateral and gas

### Installation

1. Clone the repository:

```bash
git clone https://github.com/alfred-olabisi/bit-credit.git
cd bit-credit
```

2. Install dependencies:

```bash
npm install
```

3. Run tests:

```bash
clarinet test
```

### Usage Example

1. **Initialize Credit Profile**:

```clarity
(contract-call? .bit-credit initialize-score)
```

2. **Request a Loan**:

```clarity
(contract-call? .bit-credit request-loan u1000000 u700000 u1440) ;; 1 STX loan, 0.7 STX collateral, 1440 blocks (~10 days)
```

3. **Repay Loan**:

```clarity
(contract-call? .bit-credit repay-loan u1 u1050000) ;; Repay loan #1 with interest
```

4. **Check Credit Score**:

```clarity
(contract-call? .bit-credit get-user-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u1   | ERR-UNAUTHORIZED | Invalid permissions or user not found |
| u2   | ERR-INSUFFICIENT-BALANCE | Insufficient collateral provided |
| u3   | ERR-INVALID-AMOUNT | Invalid loan or repayment amount |
| u4   | ERR-LOAN-NOT-FOUND | Loan does not exist |
| u5   | ERR-LOAN-DEFAULTED | Operation on defaulted loan |
| u6   | ERR-INSUFFICIENT-SCORE | Credit score below minimum (70) |
| u7   | ERR-ACTIVE-LOAN | Too many active loans (max 5) |
| u8   | ERR-NOT-DUE | Loan not yet due for default |
| u9   | ERR-INVALID-DURATION | Invalid loan duration |
| u10  | ERR-INVALID-LOAN-ID | Invalid loan identifier |

## Security Considerations

- **Reentrancy Protection**: Single transaction execution model
- **Authorization Checks**: Strict borrower verification
- **Input Validation**: Comprehensive parameter validation
- **State Consistency**: Atomic state updates
- **Admin Controls**: Limited to essential default management

## Testing

Run the test suite to verify protocol functionality:

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Roadmap

- [ ] Multi-asset collateral support
- [ ] Liquidation mechanisms
- [ ] Governance token integration
- [ ] Cross-chain bridge compatibility
- [ ] Advanced risk models
- [ ] Insurance pool implementation

## Support

For support and questions:

- Create an issue on GitHub
- Join our Discord community
- Follow us on Twitter
