# Transit Bus Wheelchair Lift Maintenance Tracking

A blockchain-based accessibility equipment platform for scheduling lift inspections, coordinating repairs, and ensuring ADA compliance for public transit systems.

## Overview

This smart contract system manages the complete lifecycle of wheelchair lift maintenance for transit buses, ensuring reliable accessibility equipment operation, regulatory compliance, and comprehensive maintenance tracking. The platform helps transit agencies maintain ADA compliance while minimizing equipment downtime.

## Features

### Lift Inspection Management
- **Scheduled Inspections**: Automate inspection scheduling based on regulatory requirements and usage patterns
- **Inspection Documentation**: Record detailed inspection findings and equipment conditions
- **Compliance Tracking**: Monitor adherence to ADA and DOT inspection requirements
- **Digital Checklists**: Implement standardized inspection procedures

### Repair Coordination
- **Work Order Management**: Create and track repair work orders
- **Repair History**: Maintain complete repair history for each lift
- **Parts Tracking**: Monitor replacement parts and inventory usage
- **Vendor Coordination**: Manage relationships with maintenance contractors

### Equipment Monitoring
- **Lift Status Tracking**: Real-time monitoring of operational status
- **Usage Statistics**: Track lift deployment frequency and patterns
- **Failure Analysis**: Identify recurring issues and failure patterns
- **Preventive Maintenance**: Schedule proactive maintenance based on usage data

### Compliance Assurance
- **ADA Compliance**: Ensure adherence to Americans with Disabilities Act requirements
- **Documentation**: Maintain inspection and maintenance records for audits
- **Certification Tracking**: Monitor technician certifications and qualifications
- **Regulatory Reporting**: Generate compliance reports for federal oversight

### Fleet Management
- **Bus Assignment**: Track which buses are equipped with lifts
- **Out-of-Service Management**: Monitor buses with non-functional lifts
- **Deployment Planning**: Optimize bus assignments based on lift status
- **Performance Metrics**: Analyze fleet-wide lift reliability

## Smart Contract Architecture

### Core Components

1. **Equipment Registry**: Central database of all wheelchair lifts in the fleet
2. **Inspection Scheduler**: Automated scheduling system for required inspections
3. **Repair Tracker**: Work order management and repair history system
4. **Compliance Monitor**: ADA and regulatory compliance verification

### Data Structures

- **Lift Record**: Bus ID, installation date, model, serial number, current status
- **Inspection Record**: Date, technician, findings, compliance status, next due date
- **Repair Record**: Issue description, repair actions, parts used, completion date
- **Compliance Status**: Inspection currency, certification status, audit trails

## Use Cases

### 1. Daily Operations
Transit dispatchers verify lift operational status before bus assignments, ensuring accessible service availability.

### 2. Preventive Maintenance
Maintenance managers schedule regular inspections based on calendar days and usage cycles to prevent failures.

### 3. Emergency Repairs
When lifts fail in service, technicians document issues and coordinate immediate repairs to restore accessibility.

### 4. Compliance Audits
Federal reviewers access complete maintenance records to verify ADA compliance during oversight reviews.

### 5. Performance Analysis
Transit managers analyze lift reliability data to identify problematic equipment and optimize replacement schedules.

## Benefits

### For Transit Agencies
- **ADA Compliance**: Maintain required accessibility services
- **Reduced Downtime**: Proactive maintenance prevents service disruptions
- **Cost Management**: Optimize maintenance spending and parts inventory
- **Risk Mitigation**: Documented compliance reduces legal liability

### For Maintenance Teams
- **Organized Workflows**: Structured work order and scheduling system
- **Complete Records**: Easy access to equipment history and specifications
- **Accountability**: Clear documentation of work performed
- **Resource Planning**: Better parts and labor allocation

### For Passengers with Disabilities
- **Reliable Service**: Increased confidence in accessibility equipment
- **Service Availability**: More buses with functional lifts
- **Safety**: Well-maintained equipment reduces injury risk
- **Independence**: Consistent access to public transportation

### For Regulatory Compliance
- **Audit Readiness**: Always-available documentation
- **Transparent Operations**: Blockchain-verified maintenance records
- **Standards Adherence**: Systematic compliance with federal requirements
- **Accountability**: Immutable record of maintenance activities

## Technical Specifications

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Token Standard**: None (maintenance records)
- **Access Control**: Role-based (administrator, technician, auditor, viewer)

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/<username>/Transit-bus-wheelchair-lift-maintenance-tracking.git

# Navigate to project directory
cd Transit-bus-wheelchair-lift-maintenance-tracking

# Install dependencies
npm install

# Run tests
clarinet test

# Check contracts
clarinet check
```

## Development

### Project Structure
```
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configurations
└── Clarinet.toml      # Project configuration
```

### Testing
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Open Clarinet console
clarinet console
```

## Regulatory Requirements

This system supports compliance with:
- Americans with Disabilities Act (ADA) accessibility requirements
- Department of Transportation (DOT) equipment standards
- Federal Transit Administration (FTA) maintenance requirements
- State and local accessibility regulations
- OSHA safety standards for maintenance operations

## Integration

The platform can integrate with:
- Transit management systems (TMS)
- Computer-aided dispatch (CAD) systems
- Fleet maintenance management systems (CMMS)
- Parts inventory management systems
- Regulatory reporting platforms

## Security

- Immutable maintenance records prevent tampering
- Role-based access ensures appropriate data access
- Cryptographic verification of technician credentials
- Audit trails for all system modifications
- Encrypted storage of sensitive information

## Compliance Features

- Automated inspection due date calculations
- Real-time compliance status monitoring
- Regulatory reporting templates
- Audit trail generation
- Documentation retention management

## Performance Metrics

Track and analyze:
- Mean time between failures (MTBF)
- Mean time to repair (MTTR)
- Inspection compliance rates
- Equipment availability percentages
- Cost per maintenance event

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or issues, please open an issue on GitHub or contact the development team.

## Acknowledgments

Developed to support accessible public transportation and ensure that transit agencies can reliably serve passengers with mobility disabilities through well-maintained accessibility equipment.
