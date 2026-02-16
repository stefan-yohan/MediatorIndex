# MediatorIndex

A decentralized mediator reputation oracle for blockchain dispute resolution. MediatorIndex tracks dispute resolution impartiality, precedent consistency, and party satisfaction across blockchain mediation cases, providing transparent reputation metrics for mediators on the Stacks blockchain.

## Overview

MediatorIndex creates a trustless reputation system for dispute mediators by recording mediation cases on-chain and allowing parties to rate mediators across three key metrics:

- **Impartiality**: Fairness and objectivity in dispute resolution
- **Consistency**: Adherence to precedents and established principles
- **Satisfaction**: Overall party satisfaction with the mediation process

All reputation data is transparent, immutable, and verifiable on the blockchain, enabling parties to make informed decisions when selecting mediators for dispute resolution.

## Features

- **Mediator Registration**: Mediators can self-register and manage their active status
- **Case Management**: Create and track mediation cases with party information
- **Precedent Tracking**: Link cases to previous precedents for consistency analysis
- **Multi-dimensional Ratings**: Three-metric rating system (impartiality, consistency, satisfaction)
- **Reputation Calculation**: Automated calculation of average scores and overall reputation
- **Dual-party Rating**: Both parties in a dispute can submit independent ratings
- **Transparent Metrics**: All reputation data is publicly queryable on-chain
- **Anti-gaming Protection**: Prevents duplicate ratings and unauthorized submissions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Contract**: MediatorIndex.clar

### Data Structures

**Mediator Profile**
- Registration block height
- Total cases handled
- Resolved cases count
- Cumulative reputation scores (impartiality, consistency, satisfaction)
- Active status flag

**Mediation Case**
- Mediator principal
- Party A and Party B principals
- Creation and resolution timestamps
- Case type (up to 50 characters)
- Status (open/resolved)
- Optional precedent reference

**Case Rating**
- Impartiality score (1-100)
- Consistency score (1-100)
- Satisfaction score (1-100)
- Rating timestamp
- Optional comments (up to 500 UTF-8 characters)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v18 or higher) - For running tests
- [npm](https://www.npmjs.com/) - Package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MediatorIndex
```

2. Navigate to the contract directory:
```bash
cd MediatorIndex_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage:
```bash
npm run test:report
```

6. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Register as a Mediator

```clarity
(contract-call? .MediatorIndex register-mediator)
```

### Create a Mediation Case

```clarity
(contract-call? .MediatorIndex create-case
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; party-a
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; party-b
  "contract-dispute"                             ;; case-type
  none                                           ;; precedent-reference
)
```

### Create a Case with Precedent Reference

```clarity
(contract-call? .MediatorIndex create-case
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  "contract-dispute"
  (some u42)  ;; Reference to previous case ID
)
```

### Resolve a Case

```clarity
(contract-call? .MediatorIndex resolve-case u1)
```

### Submit a Rating (as a case party)

```clarity
(contract-call? .MediatorIndex submit-rating
  u1                              ;; case-id
  u85                             ;; impartiality (1-100)
  u90                             ;; consistency (1-100)
  u88                             ;; satisfaction (1-100)
  (some u"Excellent mediation, fair and thorough process")  ;; optional comments
)
```

### Query Mediator Reputation

```clarity
;; Get mediator profile
(contract-call? .MediatorIndex get-mediator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get average impartiality score
(contract-call? .MediatorIndex get-average-impartiality 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get average consistency score
(contract-call? .MediatorIndex get-average-consistency 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get average satisfaction score
(contract-call? .MediatorIndex get-average-satisfaction 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get overall reputation score
(contract-call? .MediatorIndex get-overall-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Case Information

```clarity
;; Get case details
(contract-call? .MediatorIndex get-case u1)

;; Get case rating from a specific party
(contract-call? .MediatorIndex get-case-rating u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check if party has rated
(contract-call? .MediatorIndex has-party-rated u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Toggle Mediator Status

```clarity
(contract-call? .MediatorIndex toggle-mediator-status)
```

## Contract Functions Documentation

### Public Functions

#### `register-mediator`
Registers the caller as a mediator in the system.

**Parameters**: None

**Returns**: `(response bool uint)`

**Errors**:
- `ERR-ALREADY-REGISTERED (u103)`: Caller is already registered as a mediator

---

#### `toggle-mediator-status`
Toggles the active status of the calling mediator.

**Parameters**: None

**Returns**: `(response bool uint)`

**Errors**:
- `ERR-MEDIATOR-NOT-FOUND (u101)`: Caller is not registered as a mediator

---

#### `create-case`
Creates a new mediation case. Only active mediators can create cases.

**Parameters**:
- `party-a` (principal): First party in the dispute
- `party-b` (principal): Second party in the dispute
- `case-type` (string-ascii 50): Type/category of the case
- `precedent-ref` (optional uint): Reference to a previous case ID for precedent tracking

**Returns**: `(response uint uint)` - Returns the new case ID on success

**Errors**:
- `ERR-MEDIATOR-NOT-FOUND (u101)`: Caller is not a registered mediator
- `ERR-NOT-AUTHORIZED (u100)`: Mediator is not active
- `ERR-INVALID-PARAMETERS (u108)`: party-a and party-b are the same

---

#### `resolve-case`
Marks a case as resolved. Only the assigned mediator can resolve their cases.

**Parameters**:
- `case-id` (uint): ID of the case to resolve

**Returns**: `(response bool uint)`

**Errors**:
- `ERR-CASE-NOT-FOUND (u102)`: Case does not exist
- `ERR-MEDIATOR-NOT-FOUND (u101)`: Mediator not found
- `ERR-NOT-AUTHORIZED (u100)`: Caller is not the assigned mediator
- `ERR-INVALID-PARAMETERS (u108)`: Case is not in "open" status

---

#### `submit-rating`
Submits a rating for a resolved case. Only parties involved in the case can rate, and each party can only rate once.

**Parameters**:
- `case-id` (uint): ID of the case to rate
- `impartiality` (uint): Impartiality score (1-100)
- `consistency` (uint): Consistency score (1-100)
- `satisfaction` (uint): Satisfaction score (1-100)
- `comments` (optional string-utf8 500): Optional comments about the mediation

**Returns**: `(response bool uint)`

**Errors**:
- `ERR-CASE-NOT-FOUND (u102)`: Case does not exist
- `ERR-MEDIATOR-NOT-FOUND (u101)`: Mediator not found
- `ERR-NOT-CASE-PARTY (u106)`: Caller is not a party in the case
- `ERR-CASE-NOT-RESOLVED (u107)`: Case has not been resolved yet
- `ERR-INVALID-RATING (u104)`: Rating values are not in range (1-100)
- `ERR-ALREADY-RATED (u105)`: Caller has already rated this case

### Read-Only Functions

#### `get-mediator`
Retrieves the profile and reputation data for a mediator.

**Parameters**:
- `mediator` (principal): Mediator's principal address

**Returns**: `(response (optional mediator-data) uint)`

---

#### `get-case`
Retrieves detailed information about a specific case.

**Parameters**:
- `case-id` (uint): Case ID to query

**Returns**: `(response (optional case-data) uint)`

---

#### `get-case-rating`
Retrieves the rating submitted by a specific party for a case.

**Parameters**:
- `case-id` (uint): Case ID
- `party` (principal): Party's principal address

**Returns**: `(response (optional rating-data) uint)`

---

#### `has-party-rated`
Checks if a specific party has rated a case.

**Parameters**:
- `case-id` (uint): Case ID
- `party` (principal): Party's principal address

**Returns**: `(response bool uint)`

---

#### `get-average-impartiality`
Calculates the average impartiality score for a mediator across all rated cases.

**Parameters**:
- `mediator` (principal): Mediator's principal address

**Returns**: `(response (optional uint) uint)` - Returns none if mediator has no ratings

---

#### `get-average-consistency`
Calculates the average consistency score for a mediator across all rated cases.

**Parameters**:
- `mediator` (principal): Mediator's principal address

**Returns**: `(response (optional uint) uint)` - Returns none if mediator has no ratings

---

#### `get-average-satisfaction`
Calculates the average satisfaction score for a mediator across all rated cases.

**Parameters**:
- `mediator` (principal): Mediator's principal address

**Returns**: `(response (optional uint) uint)` - Returns none if mediator has no ratings

---

#### `get-overall-reputation`
Calculates the overall reputation score (average of all three metrics) for a mediator.

**Parameters**:
- `mediator` (principal): Mediator's principal address

**Returns**: `(response (optional uint) uint)` - Returns none if mediator has no ratings

---

#### `get-total-mediators`
Returns the total number of registered mediators in the system.

**Parameters**: None

**Returns**: `(response uint uint)`

---

#### `get-next-case-id`
Returns the next available case ID.

**Parameters**: None

**Returns**: `(response uint uint)`

## Deployment Guide

### Testnet Deployment

1. Configure Clarinet for testnet deployment:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Update deployment plan for mainnet:
```bash
clarinet deployments generate --mainnet
```

2. Review and verify the deployment plan

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Verification

After deployment, verify the contract is functioning correctly:

1. Register a test mediator
2. Create a sample case
3. Resolve the case
4. Submit test ratings
5. Query reputation scores

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller is not authorized for this action |
| u101 | ERR-MEDIATOR-NOT-FOUND | Mediator does not exist in the registry |
| u102 | ERR-CASE-NOT-FOUND | Case ID does not exist |
| u103 | ERR-ALREADY-REGISTERED | Mediator is already registered |
| u104 | ERR-INVALID-RATING | Rating value is outside valid range (1-100) |
| u105 | ERR-ALREADY-RATED | Party has already submitted a rating for this case |
| u106 | ERR-NOT-CASE-PARTY | Caller is not a party in the specified case |
| u107 | ERR-CASE-NOT-RESOLVED | Case must be resolved before rating |
| u108 | ERR-INVALID-PARAMETERS | Invalid parameters provided |

## Security Considerations

### Access Controls

- **Mediator Registration**: Open to any principal, but each can only register once
- **Case Creation**: Restricted to active, registered mediators
- **Case Resolution**: Only the assigned mediator can resolve their cases
- **Rating Submission**: Only parties involved in a case can rate, and only after resolution

### Anti-Gaming Measures

- **One Rating Per Party**: Each party can only submit one rating per case
- **Rating Range Validation**: All ratings must be between 1-100
- **Status Validation**: Cases must be resolved before accepting ratings
- **Party Validation**: Only verified parties in a case can submit ratings

### Data Integrity

- **Immutable Ratings**: Once submitted, ratings cannot be modified
- **Transparent Calculations**: All reputation scores are calculated on-chain using deterministic formulas
- **Block Height Tracking**: All events are timestamped with block height for auditability

### Known Limitations

- **No Rating Removal**: Ratings are permanent once submitted
- **No Mediator Removal**: Mediators can deactivate but cannot be removed from the registry
- **Integer Division**: Reputation scores use integer division, which may truncate decimals
- **No Weighted Ratings**: All ratings are treated equally regardless of case complexity or value

### Best Practices

1. **Mediators**: Maintain active status only when available to take cases
2. **Parties**: Provide honest ratings and detailed comments for transparency
3. **Case Types**: Use consistent case-type naming for better categorization
4. **Precedent References**: Link similar cases to build a precedent database
5. **Query Before Acting**: Always verify mediator reputation before selecting for a case

## Development

### Project Structure

```
MediatorIndex/
├── MediatorIndex_contract/
│   ├── contracts/
│   │   └── MediatorIndex.clar
│   ├── tests/
│   ├── package.json
│   └── tsconfig.json
└── README.md
```

### Testing

The project uses Vitest with Clarinet SDK for testing:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for continuous testing during development
npm run test:watch
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

ISC

## Version History

- **1.0.0** - Initial release
  - Mediator registration and status management
  - Case creation and resolution
  - Three-metric rating system
  - Reputation calculation functions
  - Precedent tracking support

---

For questions, issues, or contributions, please open an issue on the project repository.
