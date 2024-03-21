# Echidna-Pro: Advanced Smart Contract Fuzzer

[![Haskell](https://img.shields.io/badge/Haskell-5e5086?logo=haskell&logoColor=white)](https://www.haskell.org/)
[![Solidity](https://img.shields.io/badge/Solidity-363636?logo=solidity&logoColor=white)](https://soliditylang.org/)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

Enterprise-grade smart contract fuzzing framework with multi-chain support and MEV-aware testing strategies. Originally developed for internal security audits at Malaysian blockchain security operations.

## Features

### 🔗 Multi-Chain Security Testing
- Native support for Ethereum, Arbitrum, Optimism, Base, and Polygon
- Chain-specific precompile detection
- L2 gas optimization analysis
- Cross-chain vulnerability detection

### 🤖 AI-Guided Mutation Strategies
- MEV pattern recognition (Sandwich, Flash Loan, Oracle Manipulation)
- Coverage-guided fuzzing with genetic algorithms
- Gas-optimized test case generation
- Flash loan attack vector simulation

### 📊 Enterprise Reporting
- Professional markdown audit reports
- CVSS scoring integration
- GitHub/GitLab compatible output
- Real-time dashboard metrics

## Installation

```bash
git clone https://github.com/YOURUSERNAME/echidna-pro.git
cd echidna-pro
stack build
```

## Usage

```bash
# Basic fuzzing
echidna-pro test/Contract.sol --contract TestContract

# Multi-chain testing (Arbitrum)
echidna-pro test/Contract.sol --chain arbitrum --config config.yaml

# MEV-aware testing
echidna-pro test/Contract.sol --mev-mode --output report.md
```

## Architecture

- **MultiChain.hs**: Chain configuration and L2-specific vulnerability detection
- **Mutator/MEV.hs**: MEV attack pattern generation and scoring
- **Dashboard/Report.hs**: Enterprise reporting and audit documentation

## Research Background

Developed based on research into:
- L1/L2 execution differences and security implications
- MEV extraction patterns in DEX protocols
- Formal verification gaps in smart contract auditing

## Author

**Ahmad Rizal** - Blockchain Security Engineer  
Kuala Lumpur, Malaysia  
Previous: Smart Contract Auditor at CertiK APAC

## License

AGPL-3.0 License - See LICENSE for details
