# Smart Contract Public Utility Billing and Energy Conservation System

A comprehensive blockchain-based utility management system built on Stacks using Clarity smart contracts.

## Overview

This system revolutionizes utility billing and energy conservation through five interconnected smart contracts that automate meter reading, billing, conservation incentives, demand response, and renewable energy integration.

## System Architecture

### Core Contracts

1. **Smart Meter Data Collection** (`smart-meter-data.clar`)
    - Automated collection of energy and water usage data
    - Secure meter registration and data validation
    - Timestamped consumption records

2. **Usage-Based Billing** (`usage-billing.clar`)
    - Real-time bill generation based on actual consumption
    - Tiered pricing structure support
    - Automated payment processing

3. **Energy Conservation Incentives** (`conservation-incentives.clar`)
    - Reward system for reduced consumption
    - Baseline comparison and savings calculation
    - Token-based incentive distribution

4. **Demand Response Program** (`demand-response.clar`)
    - Peak demand period management
    - Automatic usage adjustment during high-demand periods
    - Grid stability maintenance

5. **Renewable Energy Integration** (`renewable-integration.clar`)
    - Solar/wind energy production tracking
    - Grid feed-back credit system
    - Net metering calculations

## Key Features

- **Transparency**: All transactions and data recorded on blockchain
- **Automation**: Reduced manual intervention in billing and meter reading
- **Incentivization**: Rewards for conservation and renewable energy adoption
- **Grid Stability**: Demand response prevents blackouts during peak periods
- **Cost Efficiency**: Usage-based billing eliminates estimated bills

## Data Types

### Meter Data
- Meter ID (uint)
- Customer Address (principal)
- Energy Usage (uint - in kWh)
- Water Usage (uint - in gallons)
- Timestamp (uint)

### Billing Information
- Bill ID (uint)
- Customer Address (principal)
- Amount Due (uint - in micro-STX)
- Due Date (uint)
- Payment Status (bool)

### Conservation Metrics
- Baseline Usage (uint)
- Current Usage (uint)
- Savings Percentage (uint)
- Reward Amount (uint)

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Unauthorized access attempt
- `ERR-INVALID-METER (u101)`: Invalid meter ID or data
- `ERR-BILLING-ERROR (u102)`: Billing calculation error
- `ERR-INSUFFICIENT-FUNDS (u103)`: Insufficient balance for payment
- `ERR-INVALID-PERIOD (u104)`: Invalid time period specified
- `ERR-METER-EXISTS (u105)`: Meter already registered
- `ERR-NO-DATA (u106)`: No meter data available
- `ERR-INVALID-AMOUNT (u107)`: Invalid payment amount

## Installation

1. Install Clarinet CLI
2. Clone this repository
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

## Usage

### Register a Smart Meter
\`\`\`clarity
(contract-call? .smart-meter-data register-meter u12345 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECNWWALK)
\`\`\`

### Submit Meter Reading
\`\`\`clarity
(contract-call? .smart-meter-data submit-reading u12345 u500 u1000)
\`\`\`

### Generate Bill
\`\`\`clarity
(contract-call? .usage-billing generate-bill 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECNWWALK u202401)
\`\`\`

## Testing

Run the test suite:
\`\`\`bash
npm test
\`\`\`

Tests cover:
- Meter registration and data submission
- Billing calculations and payments
- Conservation incentive calculations
- Demand response activation
- Renewable energy credit calculations

## Security Considerations

- Only authorized utility operators can register meters
- Customers can only access their own data
- All financial transactions are validated
- Meter data integrity is cryptographically secured

## Future Enhancements

- Integration with IoT devices for real-time data
- Machine learning for consumption prediction
- Carbon credit trading functionality
- Multi-utility support (gas, electricity, water)
