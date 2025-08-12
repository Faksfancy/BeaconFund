# Beacon Fund

A decentralized humanitarian aid distribution system built on blockchain technology for transparent, efficient, and secure resource allocation during emergency response operations.

## Overview

Beacon revolutionizes humanitarian aid distribution by providing a trustless platform where contributors can provide resources, verified stakeholders can claim allocated funds, and protocol guardians maintain system integrity. The system enforces time-based lockup periods and contribution bounds to ensure responsible resource management.

## Core Features

- **Transparent Resource Pool Management**: All contributions and allocations are recorded on-chain
- **Verified Stakeholder System**: Only pre-approved entities can claim resources
- **Time-locked Claims**: 24-hour lockup period prevents resource manipulation
- **Contribution Bounds**: Configurable minimum and maximum contribution limits
- **Emergency Controls**: Protocol guardians can halt operations during critical situations
- **Audit Trail**: Complete transaction history and event logging

## Architecture

### Key Components

- **Protocol Guardian**: Administrative role with system oversight capabilities
- **Contributors**: Entities that provide resources to the relief pool
- **Verified Stakeholders**: Pre-approved recipients eligible for resource claims
- **Resource Pool**: Collective fund managed by the smart contract

### Security Features

- Role-based access control with guardian verification
- Time-locked withdrawals to prevent rapid resource depletion
- Confirmation requirements for critical operations
- Emergency halt mechanism for crisis situations

## Usage

### For Contributors

```clarity
;; Contribute resources to the relief pool
(contribute-resources u1000)

;; Request return of contributed resources (after lockup period)
(request-contribution-return u500)
```

### For Protocol Guardians

```clarity
;; Register new verified stakeholder
(register-stakeholder 'SP1ABC...XYZ u5000)

;; Update contribution bounds
(update-contribution-bounds u1 u2000000)

;; Toggle protocol state
(toggle-protocol-state true)
```

### For Verified Stakeholders

```clarity
;; Claim allocated resources
(claim-resources u1000)
```

## Smart Contract Functions

### Public Functions

- `contribute-resources(amount)`: Add resources to the relief pool
- `register-stakeholder(stakeholder, allocation)`: Verify new aid recipient
- `claim-resources(amount)`: Withdraw allocated resources (stakeholders only)
- `transfer-guardian-role(new-guardian)`: Change protocol guardian
- `update-contribution-bounds(min, max)`: Modify contribution limits
- `toggle-protocol-state(state)`: Enable/disable protocol operations
- `emergency-protocol-halt()`: Immediately suspend all operations

### Read-Only Functions

- `get-contribution-amount(contributor)`: View contributor's total contributions
- `get-total-resource-pool()`: Check total available resources
- `get-stakeholder-allocation(stakeholder)`: View stakeholder's allocation
- `is-protocol-active()`: Check if protocol is operational

## Security Considerations

The protocol implements multiple security layers:

- **Access Control**: Guardian-only administrative functions
- **Time Locks**: 24-hour cooldown between resource claims
- **State Validation**: Prevents duplicate operations and invalid state changes
- **Confirmation Systems**: Critical operations require explicit confirmation
- **Emergency Stops**: Guardian can halt protocol during security incidents

## Deployment

Deploy the contract to Stacks blockchain and initialize with appropriate guardian address. Configure contribution bounds and verify initial stakeholders before activating the protocol.

## Contributing

This project maintains high standards for code quality and security. All contributions must undergo thorough review and testing before integration.