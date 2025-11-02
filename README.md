# Fishery Quota Management

A blockchain-based sustainable fishing platform tracking catch quotas, vessel activity, species compliance, and marine conservation efforts to ensure responsible fishing practices.

## Overview

This smart contract system provides comprehensive management of fishing quotas, enabling regulatory authorities and fishing operators to track catches, enforce limits, monitor vessel locations, verify species compliance, and support marine conservation initiatives through transparent and immutable records.

## Features

### Quota Management
- **Quota Allocation**: Assign fishing quotas to vessels and operators
- **Real-Time Tracking**: Monitor catch quantities against allocated quotas
- **Species-Specific Limits**: Manage quotas for different fish species
- **Seasonal Controls**: Time-based quota restrictions
- **Quota Trading**: Transfer unused quotas between authorized vessels

### Vessel Monitoring
- **Vessel Registration**: Register fishing vessels with unique identifiers
- **Location Tracking**: Record vessel positions and fishing zones
- **Activity Logging**: Track fishing trips and catch events
- **Compliance History**: Maintain complete vessel compliance records
- **Status Management**: Active, suspended, or revoked vessel status

### Catch Reporting
- **Catch Declaration**: Record catches with species and quantities
- **Weight Verification**: Validate reported catch weights
- **Landing Documentation**: Track from catch to port landing
- **Real-Time Updates**: Immediate quota deduction upon reporting
- **Audit Trail**: Complete history of all catch reports

### Species Compliance
- **Protected Species**: Enforce restrictions on endangered species
- **Size Limits**: Verify minimum/maximum size requirements
- **Seasonal Restrictions**: Enforce closed seasons for specific species
- **Bycatch Monitoring**: Track unintended catch
- **Reporting Requirements**: Mandatory species identification

### Conservation Support
- **Marine Protected Areas**: Restrict fishing in conservation zones
- **Stock Assessment**: Provide data for fishery management
- **Sustainability Metrics**: Track ecosystem health indicators
- **Violation Tracking**: Monitor and penalize non-compliance
- **Recovery Programs**: Support for depleted fish stocks

## Smart Contract: fishing-quota-tracker

The core contract manages quota allocation, catch reporting, vessel monitoring, species compliance verification, and conservation enforcement.

### Key Functions

#### Quota Operations
- `allocate-quota`: Assign quotas to vessels
- `report-catch`: Record catches and deduct from quotas
- `check-quota-balance`: View remaining quota
- `transfer-quota`: Trade quotas between vessels
- `get-quota-status`: Check quota utilization

#### Vessel Management
- `register-vessel`: Add new fishing vessels
- `update-vessel-location`: Record vessel positions
- `log-fishing-trip`: Track fishing activities
- `suspend-vessel`: Temporarily revoke fishing rights
- `get-vessel-info`: Retrieve vessel details

#### Compliance Monitoring
- `verify-species-compliance`: Check species restrictions
- `report-violation`: Record non-compliance incidents
- `check-zone-restrictions`: Validate fishing location
- `enforce-seasonal-closure`: Implement seasonal bans
- `get-compliance-history`: View vessel compliance record

#### Conservation Functions
- `designate-protected-area`: Create marine reserves
- `monitor-stock-levels`: Track fish population health
- `calculate-sustainability-score`: Assess fishing practices
- `issue-conservation-alert`: Notify of ecosystem concerns
- `track-bycatch`: Monitor unintended catch

## Technical Specifications

- **Language**: Clarity Smart Contract Language
- **Blockchain**: Stacks Blockchain
- **Token Standard**: STX for transactions and penalties
- **Storage**: On-chain data for quotas, catches, and vessels
- **Geolocation**: Coordinate-based zone tracking

## Use Cases

1. **Commercial Fisheries**: Large-scale fishing fleet management
2. **Artisanal Fishing**: Small-scale fishery oversight
3. **Regulatory Bodies**: Government fishery enforcement
4. **Conservation Organizations**: Marine protection monitoring
5. **International Waters**: Cross-border fishery coordination
6. **Aquaculture**: Fish farming quota management

## Benefits

- **Sustainability**: Prevent overfishing through quota enforcement
- **Transparency**: Public visibility of fishing activities
- **Accountability**: Immutable catch records
- **Conservation**: Protect endangered marine species
- **Efficiency**: Streamlined reporting and monitoring
- **Traceability**: Track fish from catch to consumer
- **Compliance**: Automated rule enforcement

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone https://github.com/adewalerukayat866/Fishery-quota-management.git
cd Fishery-quota-management
clarinet check
clarinet test
```

### Deployment

```bash
clarinet deploy --testnet
clarinet deploy --mainnet
```

## Usage Example

```clarity
;; Register a fishing vessel
(contract-call? .fishing-quota-tracker register-vessel "VES-001" "Pacific Harvester" u1000000)

;; Allocate quota
(contract-call? .fishing-quota-tracker allocate-quota "VES-001" "Tuna" u50000)

;; Report a catch
(contract-call? .fishing-quota-tracker report-catch "VES-001" "Tuna" u5000 {latitude: 3500, longitude: -12000})

;; Check remaining quota
(contract-call? .fishing-quota-tracker check-quota-balance "VES-001" "Tuna")

;; Report violation
(contract-call? .fishing-quota-tracker report-violation "VES-001" "Exceeded quota")
```

## Security Considerations

- Vessel authentication for catch reporting
- Regulatory authority permissions
- Quota manipulation prevention
- Location verification
- Tamper-proof catch records
- Multi-signature for quota transfers
- Penalty enforcement mechanisms

## Regulatory Compliance

The system supports compliance with:
- International fishing regulations
- Regional fishery management organizations
- National fishing laws
- Marine conservation treaties
- Sustainable fishing certifications

## Data Tracking

- Catch quantities by species
- Vessel movements and locations
- Quota utilization rates
- Violation frequency
- Stock assessment data
- Seasonal catch patterns
- Protected area incursions

## Future Enhancements

- IoT sensor integration for automatic reporting
- Satellite tracking integration
- AI-powered anomaly detection
- Predictive stock modeling
- Supply chain traceability
- Carbon footprint tracking
- Weather and ocean condition integration
- Mobile app for fishermen

## Contributing

We welcome contributions from the community to improve sustainable fishing practices.

## License

MIT License - See LICENSE file for details

## Support

For questions or support, please open an issue on GitHub.

## Acknowledgments

Built with Clarity on the Stacks blockchain to support sustainable fishing and marine conservation worldwide.
