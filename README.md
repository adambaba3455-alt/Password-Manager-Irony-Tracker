# Password Manager Irony Tracker

A blockchain-based system that monitors the ironic behavior patterns of password manager users, specifically tracking password reset frequencies and security question authenticity.

## Overview

The Password Manager Irony Tracker is a smart contract system built on the Stacks blockchain using Clarity. It provides a humorous yet insightful look into the reality of password management by tracking:

- Master password reset frequencies
- Security question authenticity validation
- Physical backup method correlations (sticky notes)

## Project Purpose

This project demonstrates the paradox of password management: users adopt password managers to enhance security, yet often struggle to remember their master passwords, defeating the original purpose. By tracking these patterns on-chain, we create an immutable and transparent record of password management behaviors.

## Core Features

### 1. Security Question Honesty Validator
Analyzes and flags security question answers that appear impossibly fake or randomly generated, such as:
- Pet names like "d8f$Hj2x"
- Mother's maiden names containing special characters and numbers
- Birth cities that are clearly keyboard mashing

### 2. Sticky Note Fallback Detection
Cross-references password change timestamps with physical backup indicators to detect when users resort to traditional paper-based password storage methods, effectively negating the benefits of digital password management.

## Smart Contracts

### security-question-honesty-validator
This contract manages the validation and scoring of security question answers to determine their authenticity level.

**Key Functions:**
- Register and validate security questions
- Score answer authenticity
- Track validation history
- Generate honesty reports

### sticky-note-fallback-detection
This contract tracks password reset patterns and correlates them with potential physical backup creation events.

**Key Functions:**
- Record password reset events
- Track temporal patterns
- Detect fallback behavior
- Generate irony metrics

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js (v14 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Password-Manager-Irony-Tracker
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Project Structure

```
Password-Manager-Irony-Tracker/
├── contracts/
│   ├── security-question-honesty-validator.clar
│   └── sticky-note-fallback-detection.clar
├── tests/
│   ├── security-question-honesty-validator.test.ts
│   └── sticky-note-fallback-detection.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

### Registering a Security Question
```clarity
(contract-call? .security-question-honesty-validator 
  register-security-question 
  "What is your pet's name?" 
  "d8f$Hj2x")
```

### Recording a Password Reset
```clarity
(contract-call? .sticky-note-fallback-detection 
  record-password-reset 
  tx-sender 
  block-height)
```

## Data Structures

### Security Question Entry
- Question ID
- User principal
- Question text
- Answer hash
- Authenticity score
- Validation timestamp

### Password Reset Event
- Reset ID
- User principal
- Timestamp
- Reset count
- Fallback probability score

## Security Considerations

- All password-related data is hashed before storage
- User privacy is maintained through anonymized tracking
- No actual passwords are stored on-chain
- Read-only functions for public transparency

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - feel free to use this project for educational and commercial purposes.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

Co-Authored-By: Warp <agent@warp.dev>

## Contact

For questions or suggestions, please open an issue in the GitHub repository.
