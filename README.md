# codeSeal

A Clarity smart contract for the Stacks blockchain that mints signature hashes for software repositories to establish verifiable on-chain authorship, managing open-source licenses and contribution proofs.

## Overview

codeSeal provides a decentralized solution for software developers to establish immutable proof of authorship for their code repositories. By creating cryptographic seals on the blockchain, developers can prove ownership, track contributions, and associate open-source licenses with their projects in a transparent and verifiable manner.

## Features

- **Repository Sealing**: Create immutable on-chain seals for software repositories using cryptographic signature hashes
- **License Management**: Associate and validate open-source licenses with sealed repositories
- **Contribution Tracking**: Record and verify contributor proofs for collaborative projects
- **Ownership Transfer**: Transfer repository ownership to new maintainers with full transparency
- **Metadata Storage**: Attach optional metadata URIs for additional repository information
- **License Validation**: Support for multiple standard open-source licenses with extensibility
- **Proof of Timestamp**: Leverage Stacks block height for tamper-proof timestamping

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity v3
- **Epoch**: Latest

### Contract Details
- **Contract Name**: codeSeal
- **Version**: 1.0.0
- **Clarity Version**: 3

### Data Structures

#### Repository Seals
Stores the primary seal information for each repository:
- `repo-hash`: 32-byte buffer (unique repository identifier)
- `owner`: Principal (repository owner address)
- `signature-hash`: 64-byte buffer (cryptographic signature)
- `license-type`: ASCII string (max 50 characters)
- `timestamp`: Block height when sealed
- `seal-id`: Unique sequential identifier
- `metadata-uri`: Optional UTF-8 string (max 256 characters)

#### Repository Contributors
Tracks contributions to sealed repositories:
- `repo-hash`: 32-byte buffer (repository identifier)
- `contributor`: Principal (contributor address)
- `contribution-hash`: 64-byte buffer (contribution proof)
- `timestamp`: Block height of contribution
- `proof-uri`: Optional UTF-8 string (max 256 characters)

#### Supported Licenses
Pre-configured open-source licenses:
- MIT
- Apache-2.0
- GPL-3.0
- BSD-3-Clause
- ISC
- AGPL-3.0
- LGPL-3.0
- MPL-2.0

## Installation

### Prerequisites

1. **Clarinet CLI**: Install Clarinet for Clarity smart contract development
```bash
# macOS
brew install clarinet

# Other platforms
# Visit: https://github.com/hirosystems/clarinet
```

2. **Node.js**: Required for development tools (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd codeSeal
```

2. Navigate to the contract directory:
```bash
cd codeSeal_contract
```

3. Install dependencies (if using npm tools):
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

## Usage Examples

### Sealing a Repository

Create an immutable seal for your software repository:

```clarity
;; Example: Seal a repository with MIT license
(contract-call? .codeSeal seal-repository
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; repo-hash
  0x9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba  ;; signature-hash
  "MIT"  ;; license-type
  (some u"ipfs://QmXYZ..."))  ;; optional metadata-uri
```

### Adding a Contribution

Record a contribution to an existing sealed repository:

```clarity
;; Example: Add a contribution proof
(contract-call? .codeSeal add-contribution
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; repo-hash
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef123456  ;; contribution-hash
  (some u"https://proof-uri.com/contribution"))  ;; optional proof-uri
```

### Transferring Repository Ownership

Transfer ownership of a sealed repository to a new maintainer:

```clarity
;; Example: Transfer ownership (must be current owner)
(contract-call? .codeSeal transfer-repository-ownership
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; repo-hash
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)  ;; new-owner principal
```

### Querying Repository Information

Retrieve seal information for a repository:

```clarity
;; Get basic seal information
(contract-call? .codeSeal get-repository-seal
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Get full seal info including verification status
(contract-call? .codeSeal get-full-seal-info
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Check if repository is sealed
(contract-call? .codeSeal is-repository-sealed
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Verify repository ownership
(contract-call? .codeSeal is-repository-owner
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Querying Contribution Information

Retrieve contributor data:

```clarity
;; Get contribution details for a specific contributor
(contract-call? .codeSeal get-contribution
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; repo-hash
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)  ;; contributor principal
```

## Contract Functions Documentation

### Public Functions

#### seal-repository
Creates a new repository seal on-chain.

**Parameters:**
- `repo-hash` (buff 32): Unique hash identifying the repository
- `signature-hash` (buff 64): Cryptographic signature hash
- `license-type` (string-ascii 50): Open-source license identifier
- `metadata-uri` (optional string-utf8 256): URI to additional metadata

**Returns:** `(response uint uint)` - Seal ID on success

**Errors:**
- `u101`: Repository already sealed
- `u104`: Invalid license type

**Requirements:**
- Repository must not already be sealed
- License type must be valid and active

---

#### add-contribution
Records a contribution to an existing repository.

**Parameters:**
- `repo-hash` (buff 32): Repository hash
- `contribution-hash` (buff 64): Hash proving the contribution
- `proof-uri` (optional string-utf8 256): URI to contribution proof

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `u102`: Repository not found

**Requirements:**
- Repository must be sealed first

---

#### transfer-repository-ownership
Transfers repository ownership to a new principal.

**Parameters:**
- `repo-hash` (buff 32): Repository hash
- `new-owner` (principal): Address of new owner

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `u102`: Repository not found
- `u103`: Unauthorized (caller is not current owner)

**Requirements:**
- Caller must be current repository owner

---

#### add-valid-license
Adds a new valid license type (contract owner only).

**Parameters:**
- `license-type` (string-ascii 50): License identifier

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `u100`: Owner only operation

**Requirements:**
- Caller must be contract owner

---

#### deactivate-license
Deactivates a license type (contract owner only).

**Parameters:**
- `license-type` (string-ascii 50): License identifier

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `u100`: Owner only operation

**Requirements:**
- Caller must be contract owner

---

### Read-Only Functions

#### get-repository-seal
Retrieves seal information for a repository.

**Parameters:**
- `repo-hash` (buff 32): Repository hash

**Returns:** `(response (optional seal-data) none)` - Seal data if exists

---

#### get-contribution
Retrieves contribution information for a specific contributor.

**Parameters:**
- `repo-hash` (buff 32): Repository hash
- `contributor` (principal): Contributor address

**Returns:** `(response (optional contribution-data) none)` - Contribution data if exists

---

#### is-repository-owner
Checks if an address owns a repository.

**Parameters:**
- `repo-hash` (buff 32): Repository hash
- `address` (principal): Address to check

**Returns:** `(response bool none)` - True if address is owner

---

#### get-owner-repository
Retrieves repository hash by owner and seal ID.

**Parameters:**
- `owner` (principal): Owner address
- `seal-id` (uint): Seal identifier

**Returns:** `(response (optional repo-hash-data) none)` - Repository hash if exists

---

#### is-license-valid
Checks if a license type is valid and active.

**Parameters:**
- `license-type` (string-ascii 50): License identifier

**Returns:** `bool` - True if license is valid

---

#### get-seal-nonce
Returns the current seal nonce (total number of seals created).

**Returns:** `(response uint none)` - Current nonce value

---

#### is-repository-sealed
Checks if a repository has been sealed.

**Parameters:**
- `repo-hash` (buff 32): Repository hash

**Returns:** `(response bool none)` - True if repository is sealed

---

#### get-full-seal-info
Retrieves complete seal information including verification status.

**Parameters:**
- `repo-hash` (buff 32): Repository hash

**Returns:** `(response (optional full-seal-data) none)` - Complete seal data if exists

## Deployment Guide

### Development Environment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and test in the REPL:
```clarity
::get_contracts
::get_assets_maps
```

### Testnet Deployment

1. Configure your deployment settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Update configuration in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the deployment on a Stacks explorer

### Configuration Files

Environment-specific settings are stored in:
- `settings/Devnet.toml` - Local development
- `settings/Testnet.toml` - Testnet deployment
- `settings/Mainnet.toml` - Production deployment

## Security Notes

### Best Practices

1. **Repository Hash Generation**: Ensure repository hashes are generated using cryptographically secure methods (e.g., SHA-256) to prevent collisions

2. **Signature Verification**: Verify signature hashes off-chain before sealing to ensure authenticity

3. **Ownership Validation**: Always verify ownership before transferring repositories or making administrative changes

4. **License Compliance**: Ensure selected license types match the actual license of your repository

5. **Metadata Integrity**: Use decentralized storage (IPFS, Arweave) for metadata URIs to ensure permanence

### Known Limitations

1. **Immutability**: Once a repository is sealed, the seal cannot be deleted, only ownership can be transferred

2. **License Changes**: Changing the license of a sealed repository requires transferring to a new seal

3. **Storage Constraints**: Metadata URIs are limited to 256 UTF-8 characters; store detailed metadata externally

4. **Gas Costs**: Each seal and contribution consumes Stacks transaction fees

### Error Codes

- `u100`: Operation restricted to contract owner
- `u101`: Repository already sealed (duplicate seal attempt)
- `u102`: Repository not found (seal does not exist)
- `u103`: Unauthorized operation (caller lacks permission)
- `u104`: Invalid license type (license not recognized or inactive)

### Audit Considerations

1. **Access Control**: Contract owner has privilege to manage valid licenses
2. **Data Integrity**: All seals are immutable once created
3. **Timestamp Accuracy**: Block height provides ordering but not exact time
4. **Contribution Verification**: Contribution proofs should be verified off-chain

## Development

### Testing

Run contract tests:
```bash
clarinet test
```

### Code Analysis

Enable strict checking in `Clarinet.toml`:
```toml
[repl.analysis.check_checker]
strict = true
```

Run analysis:
```bash
clarinet check --enable-analysis
```

## License

This smart contract implementation follows open-source principles. Ensure you comply with the license terms of your specific deployment.

## Contributing

Contributions to improve the contract are welcome. Please ensure:
- All tests pass
- Code follows Clarity best practices
- Security implications are considered
- Documentation is updated

## Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Explorer](https://explorer.stacks.co/)

## Support

For issues, questions, or contributions, please refer to the project repository's issue tracker.
