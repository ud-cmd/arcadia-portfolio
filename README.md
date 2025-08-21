# Arcadia Portfolio Engine

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Clarity Version](https://img.shields.io/badge/Clarity-3.0-blue.svg)](https://docs.stacks.co/clarity)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-purple.svg)](https://stacks.co)

> A fully decentralized portfolio orchestration framework for automated multi-asset management on the Stacks blockchain.

## 🎯 Overview

Arcadia Portfolio Engine is a sophisticated smart contract system that enables users to create, manage, and automatically rebalance cryptocurrency portfolios with precision allocation controls. Built with Clarity 3.0, it provides a trustless, permissionless environment for portfolio management with professional-grade features.

### Key Features

- **Multi-Asset Portfolios**: Support for up to 10 digital assets per portfolio
- **Precision Allocation**: Target allocations specified in basis points (0.01% granularity)
- **Automated Rebalancing**: Configurable triggers for portfolio rebalancing
- **Trustless Execution**: Fully on-chain with no intermediaries
- **Professional Controls**: Suitable for sophisticated traders, DAOs, and algorithmic strategies
- **Gas Efficient**: Optimized Clarity code for minimal transaction costs

## 🏗️ Architecture

The protocol consists of three main components:

1. **Portfolio Management**: Core portfolio creation and metadata storage
2. **Asset Allocation**: Individual asset tracking with target percentages
3. **Rebalancing Engine**: Automated portfolio rebalancing mechanisms

### Data Structures

```clarity
;; Core portfolio metadata
Portfolios: {
  owner: principal,
  created-at: uint,
  last-rebalanced: uint,
  total-value: uint,
  active: bool,
  token-count: uint
}

;; Individual asset allocations
PortfolioAssets: {
  target-percentage: uint,    ;; In basis points (10000 = 100%)
  current-amount: uint,
  token-address: principal
}

;; User portfolio tracking
UserPortfolios: (list 20 uint)  ;; Portfolio IDs per user
```

## 🚀 Getting Started

### Prerequisites

- [Clarinet CLI](https://github.com/hirosystems/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet interaction

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/ud-cmd/arcadia-portfolio.git
   cd arcadia-portfolio
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Run tests**
   ```bash
   npm test
   ```

4. **Check contract syntax**
   ```bash
   clarinet check
   ```

### Local Development

Start the local development environment:

```bash
clarinet console
```

Deploy to local testnet:

```bash
clarinet integrate
```

## 📋 Usage

### Creating a Portfolio

```clarity
;; Create a portfolio with 3 assets: 50% STX, 30% Token A, 20% Token B
(contract-call? .arcadia-portfolio create-portfolio
  (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.stx
        'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.token-a
        'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.token-b)
  (list u5000 u3000 u2000))  ;; 50%, 30%, 20% in basis points
```

### Querying Portfolio Data

```clarity
;; Get portfolio metadata
(contract-call? .arcadia-portfolio get-portfolio u1)

;; Get specific asset allocation
(contract-call? .arcadia-portfolio get-portfolio-asset u1 u0)

;; Get user's portfolios
(contract-call? .arcadia-portfolio get-user-portfolios tx-sender)
```

### Rebalancing

```clarity
;; Trigger portfolio rebalancing
(contract-call? .arcadia-portfolio rebalance-portfolio u1)

;; Update individual asset allocation
(contract-call? .arcadia-portfolio update-portfolio-allocation u1 u0 u4000)
```

## 🧪 Testing

The project uses Vitest with Clarinet SDK for comprehensive testing:

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Structure

```
tests/
├── arcadia-portfolio.test.ts    # Main contract tests
├── integration/                 # Integration tests
├── unit/                       # Unit tests for specific functions
└── helpers/                    # Test utilities
```

## 🔧 Configuration

### Protocol Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `MAX-TOKENS-PER-PORTFOLIO` | 10 | Maximum assets per portfolio |
| `BASIS-POINTS` | 10,000 | 100% representation (0.01% precision) |
| `protocol-fee` | 25 | 0.25% protocol fee in basis points |

### Error Codes

| Code | Description |
|------|-------------|
| `u100` | Unauthorized action |
| `u101` | Invalid/inactive portfolio |
| `u102` | Insufficient balance |
| `u103` | Invalid token address |
| `u104` | Rebalancing failed |
| `u105` | Portfolio already exists |
| `u106` | Invalid percentage |
| `u107` | Too many tokens |
| `u108` | Array length mismatch |
| `u109` | User storage failed |
| `u110` | Invalid token ID |

## 🔐 Security

### Authorization Controls

- **Portfolio Ownership**: Only portfolio owners can modify their portfolios
- **Protocol Admin**: Limited to essential protocol parameters
- **Input Validation**: Comprehensive validation of all user inputs
- **Safe Math**: Overflow protection and bounds checking

### Best Practices

1. Always verify portfolio ownership before operations
2. Validate allocation percentages sum to 100%
3. Check token limits before portfolio creation
4. Ensure proper error handling in client applications

## 🚢 Deployment

### Testnet Deployment

1. Configure your Clarinet.toml for testnet
2. Fund your deployer account
3. Deploy using Clarinet:

```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

### Mainnet Deployment

⚠️ **Pre-deployment Checklist:**

- [ ] Complete security audit
- [ ] Comprehensive test coverage (>95%)
- [ ] Gas optimization review
- [ ] Economic model validation
- [ ] Multi-signature setup for protocol admin

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Write tests for your changes
4. Ensure all tests pass: `npm test`
5. Check code formatting: `clarinet fmt`
6. Commit your changes: `git commit -m 'Add amazing feature'`
7. Push to the branch: `git push origin feature/amazing-feature`
8. Open a Pull Request

## 📊 Economics

### Fee Structure

- **Protocol Fee**: 0.25% on portfolio value during rebalancing
- **Gas Costs**: Optimized for minimal transaction fees
- **No Lock-up**: Users maintain full control of their assets

### Rebalancing Triggers

- **Time-based**: Configurable block height intervals
- **Threshold-based**: Deviation from target allocations
- **Manual**: User-initiated rebalancing

## 🛣️ Roadmap

- [ ] **v1.1**: Advanced rebalancing strategies
- [ ] **v1.2**: DeFi protocol integrations
- [ ] **v1.3**: Governance token and DAO features
- [ ] **v2.0**: Cross-chain portfolio support
- [ ] **v2.1**: AI-powered allocation optimization

## 📚 Documentation

- [Smart Contract API Reference](docs/api.md)
- [Integration Guide](docs/integration.md)
- [Economic Model](docs/economics.md)
- [Security Considerations](docs/security.md)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
