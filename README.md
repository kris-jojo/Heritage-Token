# Heritage Token - Historical Asset Valuation Smart Contract

A comprehensive smart contract built on the Stacks blockchain for tokenizing historical assets with expert appraisals. This contract implements the SIP-009 NFT standard and provides a complete ecosystem for managing heritage assets with professional valuations.

## 🏛️ Overview

Heritage Token enables the digital tokenization of historical artifacts, artworks, and collectibles with authenticated expert appraisals. Each token represents a unique historical asset with detailed metadata, provenance tracking, and professional valuations stored immutably on the blockchain.

## ✨ Features

### Core Functionality
- **NFT Tokenization**: Full SIP-009 compliant NFT implementation
- **Expert Appraisal System**: Authorized appraiser network with professional valuations
- **Historical Asset Metadata**: Comprehensive asset information storage
- **Provenance Tracking**: Complete ownership and historical documentation
- **Payment Integration**: Built-in payment system for appraisal services

### Advanced Features
- **Authenticity Scoring**: 1-100 scale authenticity verification
- **Condition Rating**: 1-10 scale physical condition assessment
- **International Support**: UTF-8 string support for global artifacts
- **Operator Approvals**: Marketplace integration capabilities
- **Fee Management**: Configurable appraisal fee structure

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd heritage-token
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
npm test
```

### Deployment

Deploy to Stacks testnet:
```bash
clarinet deploy --testnet
```

Deploy to Stacks mainnet:
```bash
clarinet deploy --mainnet
```

## 📚 Contract Functions

### Public Functions

#### Token Management

**`mint-heritage-token`**
```clarity
(mint-heritage-token 
  (recipient principal)
  (name (string-utf8 100))
  (description (string-utf8 500))
  (asset-type (string-ascii 50))
  (historical-period (string-ascii 100))
  (provenance (string-utf8 300))
  (image-uri (optional (string-utf8 200))))
```
Creates a new heritage token with detailed metadata.

**`transfer`**
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```
Standard NFT transfer function.

**`transfer-from`**
```clarity
(transfer-from (token-id uint) (sender principal) (recipient principal))
```
Transfer function for approved operators.

#### Appraisal System

**`submit-appraisal`**
```clarity
(submit-appraisal 
  (token-id uint)
  (valuation uint)
  (authenticity-score uint)
  (condition-rating uint)
  (notes (string-utf8 300)))
```
Submit professional appraisal (authorized appraisers only).

**`pay-for-appraisal`**
```clarity
(pay-for-appraisal (token-id uint))
```
Pay appraisal fee using STX tokens.

#### Administration

**`set-appraiser`**
```clarity
(set-appraiser (appraiser principal) (approved bool))
```
Add or remove authorized appraisers (owner only).

**`set-appraisal-fee`**
```clarity
(set-appraisal-fee (new-fee uint))
```
Update appraisal service fee (owner only).

### Read-Only Functions

**`get-token-metadata`** - Retrieve token information
**`get-appraisal`** - Get appraisal data for a token
**`get-full-token-info`** - Complete token and appraisal information
**`is-appraiser`** - Check appraiser authorization
**`get-token-value`** - Get appraised value
**`get-contract-info`** - Contract metadata and statistics

## 💼 Usage Examples

### Minting a Heritage Token

```javascript
// JavaScript/TypeScript example
const tokenData = {
  recipient: "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM",
  name: "Ancient Roman Coin",
  description: "A rare denarius from Emperor Augustus, circa 27 BC",
  assetType: "Numismatics",
  historicalPeriod: "Roman Empire",
  provenance: "Discovered in archaeological dig, Rome 1985",
  imageUri: "https://heritage-assets.com/images/augustus-denarius.jpg"
};

await mintHeritageToken(tokenData);
```

### Expert Appraisal

```javascript
const appraisal = {
  tokenId: 1,
  valuation: 50000, // $50,000 USD in micro-units
  authenticityScore: 95, // 95% authenticity confidence
  conditionRating: 8, // 8/10 condition
  notes: "Excellent preservation, clear imperial markings, verified provenance"
};

await submitAppraisal(appraisal);
```

## 🔧 Configuration

### Contract Constants

- **Contract Owner**: Deployer address (automatically set)
- **Contract Name**: "Heritage Token"
- **Contract Symbol**: "HTG"
- **Default Appraisal Fee**: 1 STX (1,000,000 microSTX)

### Error Codes

- `u100`: Owner only operation
- `u101`: Not authorized appraiser
- `u102`: Token not found
- `u103`: Already appraised
- `u104`: Not token owner
- `u105`: Transfer failed
- `u106`: Insufficient payment

## 🏗️ Architecture

### Data Structures

**Token Metadata**
```clarity
{
  owner: principal,
  name: (string-utf8 100),
  description: (string-utf8 500),
  asset-type: (string-ascii 50),
  creation-date: uint,
  historical-period: (string-ascii 100),
  provenance: (string-utf8 300),
  image-uri: (optional (string-utf8 200))
}
```

**Appraisal Data**
```clarity
{
  appraiser: principal,
  valuation: uint,
  appraisal-date: uint,
  authenticity-score: uint,
  condition-rating: uint,
  notes: (string-utf8 300)
}
```

## 🧪 Testing

Run the comprehensive test suite:

```bash
npm test
```

Test scenarios include:
- Token minting and metadata validation
- Appraisal system functionality
- Access control and authorization
- Transfer operations
- Payment processing
- Error handling

## 🛡️ Security Features

- **Access Control**: Role-based permissions for appraisers
- **Input Validation**: Comprehensive parameter checking
- **Ownership Verification**: Strict token ownership validation
- **Payment Security**: Secure STX transfer integration
- **Immutable Records**: Permanent appraisal history storage

## 🌍 Use Cases

### Museums and Cultural Institutions
- Digitize artifact collections
- Provide authenticated valuations
- Enable secure transfers between institutions
- Create transparent provenance records

### Art Galleries and Auction Houses
- Tokenize artwork and collectibles
- Integrate with marketplace platforms
- Provide professional appraisal services
- Facilitate authenticated sales

### Private Collectors
- Document personal collections
- Obtain expert valuations
- Enable fractional ownership
- Create inheritance records

### Insurance Companies
- Verify asset authenticity
- Access professional appraisals
- Track asset condition over time
- Process claims efficiently

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

We welcome contributions to the Heritage Token project:

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 🔮 Roadmap

### Phase 1 (Current)
- ✅ Core NFT functionality
- ✅ Expert appraisal system
- ✅ SIP-009 compliance

### Phase 2 (Planned)
- 🔄 Fractional ownership
- 🔄 Marketplace integration
- 🔄 Multi-signature appraisals
- 🔄 Insurance integration

### Phase 3 (Future)
- 📋 Cross-chain compatibility
- 📋 AI-assisted authenticity verification
- 📋 Virtual reality asset viewing
- 📋 Decentralized governance
