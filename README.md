# DigitalRx

A blockchain-based smart contract for managing digital therapeutics, prescription apps, software-as-medicine, and FDA-cleared treatment platforms on the Stacks blockchain.

## Overview

DigitalRx provides a decentralized system for tracking and managing digital therapeutic applications, including their FDA clearance status, prescriptions issued by healthcare providers, and patient treatment records. The contract ensures compliance, authorization, and patient consent throughout the treatment lifecycle.

## Features

- **Digital Therapeutic Registry**: Register and manage FDA-cleared digital therapeutic applications
- **Healthcare Provider Authorization**: Authorize and manage healthcare providers who can prescribe treatments
- **Prescription Management**: Issue, track, and cancel prescriptions for digital therapeutics
- **Treatment Tracking**: Monitor patient treatment progress and compliance scores
- **Patient Consent Management**: Enable patients to control their data sharing and treatment tracking
- **FDA Compliance**: Enforce FDA clearance requirements for therapeutic prescriptions
- **Status Management**: Track therapeutic status (active, suspended, withdrawn)
- **Audit Trail**: Blockchain-based immutable record of all transactions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Contract File**: `DigitalRx_contract/contracts/DigitalRx.clar`

### Data Structures

#### Digital Therapeutics
Stores information about registered therapeutic applications:
- Name and developer
- Category and FDA clearance status
- FDA clearance number
- Approved medical conditions (up to 10)
- Status and timestamps

#### Prescriptions
Tracks prescriptions issued by authorized providers:
- Therapeutic ID reference
- Patient and prescriber principals
- Duration in days
- Clinical notes (up to 200 characters)
- Active status flag

#### Treatment Records
Monitors patient treatment progress:
- Prescription ID reference
- Treatment start and completion times
- Compliance score (0-100)
- Treatment status

#### Authorized Providers
Manages healthcare provider credentials:
- Authorization status
- Medical specialty (up to 50 characters)
- License timestamp

#### Patient Consent
Tracks patient data sharing permissions:
- Consent status (given/revoked)
- Consent timestamp

### Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized access
- `u104`: Invalid status
- `u105`: Therapeutic not FDA approved

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js v18 or higher
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DigitalRx
```

2. Install dependencies:
```bash
cd DigitalRx_contract
npm install
```

3. Verify the contract:
```bash
clarinet check
```

## Usage Examples

### Registering a Digital Therapeutic (Contract Owner Only)

```clarity
(contract-call? .DigitalRx register-therapeutic
    "MindfulApp"
    "Mental Health"
    true
    (some "K183456")
    (list "Depression" "Anxiety" "PTSD")
)
```

### Authorizing a Healthcare Provider (Contract Owner Only)

```clarity
(contract-call? .DigitalRx authorize-provider
    'ST1PROVIDER123...
    "Psychiatry"
)
```

### Prescribing a Therapeutic (Authorized Provider)

```clarity
(contract-call? .DigitalRx prescribe-therapeutic
    u1
    'ST1PATIENT456...
    u90
    "12-week program for anxiety management"
)
```

### Patient Consent Management

```clarity
;; Give consent
(contract-call? .DigitalRx give-consent)

;; Revoke consent
(contract-call? .DigitalRx revoke-consent)
```

### Starting Treatment (Patient)

```clarity
(contract-call? .DigitalRx start-treatment u1)
```

### Updating Compliance Score (Patient)

```clarity
(contract-call? .DigitalRx update-compliance u1 u85)
```

### Completing Treatment (Patient)

```clarity
(contract-call? .DigitalRx complete-treatment u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`register-therapeutic`**
- **Access**: Contract owner only
- **Parameters**: name, category, fda-cleared, fda-clearance-number, approved-conditions
- **Returns**: Therapeutic ID (uint)
- **Description**: Registers a new digital therapeutic application in the system

**`update-therapeutic-status`**
- **Access**: Contract owner only
- **Parameters**: therapeutic-id, new-status
- **Returns**: Boolean success indicator
- **Description**: Updates the status of a registered therapeutic (active, suspended, withdrawn)

**`authorize-provider`**
- **Access**: Contract owner only
- **Parameters**: provider (principal), specialty
- **Returns**: Boolean success indicator
- **Description**: Authorizes a healthcare provider to prescribe therapeutics

**`revoke-provider`**
- **Access**: Contract owner only
- **Parameters**: provider (principal)
- **Returns**: Boolean success indicator
- **Description**: Revokes a provider's authorization

#### Provider Functions

**`prescribe-therapeutic`**
- **Access**: Authorized providers only
- **Parameters**: therapeutic-id, patient, duration-days, notes
- **Returns**: Prescription ID (uint)
- **Description**: Issues a prescription for an FDA-cleared therapeutic
- **Requirements**: Provider must be authorized, therapeutic must be FDA-cleared and active

**`cancel-prescription`**
- **Access**: Prescribing provider only
- **Parameters**: prescription-id
- **Returns**: Boolean success indicator
- **Description**: Cancels an active prescription

#### Patient Functions

**`give-consent`**
- **Access**: Any patient
- **Returns**: Boolean success indicator
- **Description**: Patient provides consent for treatment tracking

**`revoke-consent`**
- **Access**: Any patient
- **Returns**: Boolean success indicator
- **Description**: Patient revokes consent for treatment tracking

**`start-treatment`**
- **Access**: Patient named in prescription
- **Parameters**: prescription-id
- **Returns**: Treatment ID (uint)
- **Description**: Initiates treatment based on a valid prescription
- **Requirements**: Patient must have given consent, prescription must be active

**`update-compliance`**
- **Access**: Patient in treatment
- **Parameters**: treatment-id, compliance-score (0-100)
- **Returns**: Boolean success indicator
- **Description**: Updates treatment compliance score

**`complete-treatment`**
- **Access**: Patient in treatment
- **Parameters**: treatment-id
- **Returns**: Boolean success indicator
- **Description**: Marks a treatment as completed

### Read-Only Functions

**`get-therapeutic`**
- **Parameters**: therapeutic-id
- **Returns**: Therapeutic details or none

**`get-prescription`**
- **Parameters**: prescription-id
- **Returns**: Prescription details or none

**`get-treatment`**
- **Parameters**: treatment-id
- **Returns**: Treatment record or none

**`is-provider-authorized`**
- **Parameters**: provider (principal)
- **Returns**: Boolean authorization status

**`has-patient-consent`**
- **Parameters**: patient (principal)
- **Returns**: Boolean consent status

**`get-therapeutic-count`**
- **Returns**: Total number of registered therapeutics

**`get-prescription-count`**
- **Returns**: Total number of issued prescriptions

**`get-treatment-count`**
- **Returns**: Total number of tracked treatments

**`get-contract-owner`**
- **Returns**: Contract owner principal

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Run tests in watch mode:

```bash
npm run test:watch
```

## Deployment Guide

### Local Development (Clarinet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
(contract-call? .DigitalRx register-therapeutic ...)
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet deployment check --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update network configuration for mainnet in `Clarinet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Initialize contract by registering initial therapeutics and authorizing providers

## Security Notes

### Access Control

- **Contract Owner Privileges**: Only the contract owner can register therapeutics, update their status, and authorize/revoke healthcare providers
- **Provider Authorization**: Only authorized providers can prescribe therapeutics
- **Patient Privacy**: Patients control their data through explicit consent management
- **Prescription Validation**: Prescriptions can only be issued for FDA-cleared, active therapeutics

### Best Practices

1. **Provider Verification**: Verify healthcare provider credentials off-chain before authorization
2. **FDA Compliance**: Ensure all therapeutics are properly FDA-cleared before registration
3. **Data Minimization**: Store only essential information on-chain; maintain detailed records off-chain
4. **Consent Management**: Always check patient consent before accessing treatment data
5. **Audit Trail**: Leverage blockchain immutability for regulatory compliance and auditing

### Known Limitations

- Maximum of 10 approved conditions per therapeutic
- Notes limited to 200 ASCII characters
- No built-in mechanism for data migration if therapeutic IDs change
- Compliance scores are self-reported by patients

### Security Considerations

- The contract owner has significant privileges; use a secure multi-sig wallet
- Provider authorization should be coupled with off-chain credential verification
- Patient consent can be revoked at any time, affecting treatment tracking
- No mechanism to update prescription details after issuance (must cancel and reissue)

## Compliance and Regulatory Notes

This smart contract is designed to support digital therapeutic applications in compliance with healthcare regulations:

- **FDA Requirements**: Enforces FDA clearance for prescriptions
- **HIPAA Considerations**: Patient consent mechanism for data tracking
- **Audit Trail**: Immutable blockchain records for regulatory compliance
- **Provider Licensing**: Authorization system for healthcare providers

**Disclaimer**: This contract provides technical infrastructure only. Implementers must ensure compliance with all applicable healthcare regulations, including HIPAA, FDA guidelines, and state medical board requirements.

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass before submitting pull requests
2. New features include appropriate test coverage
3. Code follows Clarity best practices
4. Documentation is updated for any changes

## License

ISC

## Support and Contact

For issues, questions, or contributions, please open an issue in the repository.

---

**Note**: This smart contract is provided as-is for demonstration and development purposes. Ensure thorough security audits and legal compliance review before production deployment in healthcare environments.
