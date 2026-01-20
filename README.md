# 🗳️ Gasless Voting System

> A Clarity smart contract that enables gasless voting through off-chain signatures and on-chain verification 🚀

## 📖 Overview

This smart contract implements a gasless voting system where users can:
- 📝 Sign votes off-chain using their private keys
- ⛽ Submit votes without paying gas fees (meta-transactions)
- 🔐 Verify vote authenticity through cryptographic signatures
- 📊 Track and count votes transparently on-chain

Perfect for learning meta-transactions and building user-friendly voting dApps! ✨

## 🌟 Features

- **🆓 Gasless Voting**: Users sign votes off-chain, relayers submit on-chain
- **🔒 Signature Verification**: Cryptographic proof prevents vote manipulation  
- **📊 Real-time Results**: Track vote counts and determine winners
- **⚡ Batch Processing**: Submit multiple votes in a single transaction
- **🎯 Poll Management**: Create, manage, and end polls with ease
- **🛡️ Anti-fraud Protection**: One vote per user per poll

## 🚀 Quick Start

### Creating a Poll

```clarity
(contract-call? .gasless-voting-system create-poll 
    "Best Programming Language"
    "Vote for your favorite programming language"
    u1000  ;; Duration in blocks
    (list "JavaScript" "Rust" "Clarity" "Python"))
```

### Direct Voting (Traditional)

```clarity
(contract-call? .gasless-voting-system vote-direct u1 u0)  ;; Poll 1, Option 0
```

### Gasless Voting (Meta-transaction)

```clarity
(contract-call? .gasless-voting-system vote-gasless 
    u1                    ;; poll-id
    u0                    ;; option
    'SP1234...            ;; voter principal
    0x1234...             ;; signature (65 bytes)
    0xabcd...)            ;; public key (33 bytes)
```

## 📋 Contract Functions

### 🔍 Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-poll` | 📖 Get poll information by ID |
| `get-poll-results` | 📊 Get voting results for a poll |
| `has-voted` | ✅ Check if user has voted in a poll |
| `is-poll-active` | 🟢 Check if poll is currently active |
| `get-current-poll-id` | 🆔 Get the latest poll ID |

### ✍️ Public Functions

| Function | Description |
|----------|-------------|
| `create-poll` | 🆕 Create a new voting poll |
| `vote-direct` | 🗳️ Vote directly (pays gas) |
| `vote-gasless` | ⚡ Submit gasless vote with signature |
| `batch-vote-gasless` | 📦 Submit multiple gasless votes |
| `end-poll` | 🛑 End a poll (creator only) |
| `get-poll-winner` | 🏆 Get winning option (after poll ends) |

## 🔧 Usage Examples

### 1. Creating a Community Poll

```clarity
(contract-call? .gasless-voting-system create-poll 
    "Upgrade Protocol"
    "Should we upgrade to version 2.0?"
    u5000
    (list "Yes" "No" "Abstain"))
```

### 2. Checking Poll Status

```clarity
(contract-call? .gasless-voting-system get-poll u1)
(contract-call? .gasless-voting-system is-poll-active u1)
```

### 3. Getting Results

```clarity
(contract-call? .gasless-voting-system get-poll-results u1)
(contract-call? .gasless-voting-system get-poll-winner u1)
```

## 🛠️ Development Setup

### Prerequisites
- 📦 Node.js (v14+)
- 🔧 Clarinet CLI
- 💻 Stacks Wallet

### Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd gasless-voting-system

# Install dependencies
npm install

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 🧪 Testing

```bash
# Run all tests
clarinet test

# Run specific test
clarinet test tests/voting_test.ts

# Check contract syntax
clarinet check
```

## 🏗️ Architecture

```
📦 Gasless Voting System
├── 🗳️ Poll Creation & Management
├── 🔐 Signature Verification
├── ⚡ Gasless Vote Submission  
├── 📊 Vote Counting & Results
└── 🛡️ Anti-fraud Protection
```

## 🔒 Security Features

- **✅ Signature Verification**: Prevents unauthorized votes
- **🛡️ Double Vote Protection**: One vote per user per poll
- **⏰ Time-based Validation**: Polls have defined duration
- **🎯 Option Validation**: Only valid options accepted
- **👨‍💼 Creator Controls**: Poll creators can end polls

## 🌐 Meta-transaction Flow

1. **📝 Off-chain**: User signs vote message with private key
2. **📤 Relay**: Relayer submits signed vote to contract
3. **🔍 Verify**: Contract validates signature authenticity
4. **📊 Count**: Valid votes are recorded and counted
5. **✨ Result**: Transparent on-chain voting results

## 📈 Gas Optimization

- **🔄 Batch Voting**: Process multiple votes efficiently
- **📊 Minimal Storage**: Optimized data structures
- **⚡ Lazy Evaluation**: Compute results on demand

## 🤝 Contributing

1. 🍴 Fork the repository
2. 🌿 Create feature branch (`git checkout -b feature/amazing-feature`)
3. 💾 Commit changes (`git commit -m 'Add amazing feature'`)
4. 📤 Push to branch (`git push origin feature/amazing-feature`)
5. 🔄 Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- 🏗️ Stacks Foundation for the Clarity language
- 🔧 Clarinet team for development tools
- 🌟 Community contributors and testers

---

**Built with ❤️ for the Stacks ecosystem** 🚀
