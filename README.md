# PharmaFlow - Pharmaceutical Invoice Token Trading

## Overview

PharmaFlow is a Clarity smart contract built on the Stacks blockchain that enables pharmaceutical distributors to tokenize invoices and trade them to manage extended hospital payment terms. This solution provides liquidity to distributors who often face cash flow challenges due to lengthy payment cycles from hospitals.

## Problem Statement

Pharmaceutical distributors frequently face significant cash flow challenges:
- Hospitals typically require extended payment terms (60-90 days or more)
- Distributors need working capital to maintain inventory and operations
- Traditional invoice factoring is expensive and administratively burdensome

## Solution

PharmaFlow tokenizes pharmaceutical invoices as tradable digital assets on the blockchain, allowing:
- Distributors to create invoice tokens for hospital purchases
- Secondary market trading of invoice tokens to investors, banks, or other liquidity providers
- Transparent, automated payment settlement when hospitals pay
- Reduced counterparty risk through blockchain verification

## Key Features

### Invoice Creation
- Distributors create invoice tokens representing actual pharmaceutical deliveries to hospitals
- Each invoice includes amount, payment terms, hospital information, and description
- Automatic tracking and indexing by distributor, hospital, and current holder

### Invoice Trading
- Current invoice holders can transfer ownership to other parties
- Buyers pay the seller directly for invoice ownership rights
- Enables immediate liquidity for distributors without waiting for hospital payment
- Market-driven pricing based on time-to-maturity and discount rates

### Payment Settlement
- Hospitals pay invoices to the current token holder
- Automatic routing ensures payment reaches the rightful owner
- Prevents double payment through blockchain state management
- Transparent payment history and status

### Risk Management
- Built-in expiration checking based on due dates
- Invoice status tracking (paid/unpaid/expired)
- Discounted value calculation for fair market pricing
- Complete audit trail of all transfers and payments

## Contract Functions

### Public Functions

#### create-invoice
Creates a new invoice token.

**Parameters:**
- `hospital` (principal): The hospital owing payment
- `amount` (uint): Invoice amount in microSTX
- `due-blocks` (uint): Number of blocks until payment is due
- `description` (string-ascii 256): Invoice description

**Returns:** Invoice ID (uint)

**Example:**
```clarity
(contract-call? .pharmaflow create-invoice 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u1000000
    u1440
    "Medical supplies - Order #12345")
```

#### transfer-invoice
Transfers invoice ownership to a new holder.

**Parameters:**
- `invoice-id` (uint): The invoice to transfer
- `new-holder` (principal): The recipient of the invoice
- `price` (uint): Payment amount in microSTX

**Returns:** Boolean success

**Requirements:**
- Caller must be current holder
- Invoice must not be paid
- Invoice must not be expired

#### pay-invoice
Hospital pays the invoice to current holder.

**Parameters:**
- `invoice-id` (uint): The invoice to pay

**Returns:** Boolean success

**Requirements:**
- Caller must be the hospital listed on invoice
- Invoice must not already be paid

### Read-Only Functions

#### get-invoice
Retrieves complete invoice details.

**Parameters:**
- `invoice-id` (uint): Invoice ID to query

**Returns:** Invoice data or none

#### get-distributor-invoices
Gets all invoices created by a distributor.

**Parameters:**
- `distributor` (principal): Distributor address

**Returns:** List of invoice IDs

#### get-hospital-invoices
Gets all invoices for a specific hospital.

**Parameters:**
- `hospital` (principal): Hospital address

**Returns:** List of invoice IDs

#### get-holder-invoices
Gets all invoices currently held by an address.

**Parameters:**
- `holder` (principal): Holder address

**Returns:** List of invoice IDs

#### get-invoice-status
Gets current status of an invoice.

**Parameters:**
- `invoice-id` (uint): Invoice ID to query

**Returns:** Status object containing:
- `is-paid` (bool)
- `is-expired` (bool)
- `current-holder` (principal)
- `amount` (uint)

#### calculate-discounted-value
Calculates discounted value based on time remaining and discount rate.

**Parameters:**
- `invoice-id` (uint): Invoice ID
- `discount-rate` (uint): Discount rate (basis points)

**Returns:** Discounted value in microSTX

#### is-invoice-expired
Checks if an invoice has passed its due date.

**Parameters:**
- `invoice-id` (uint): Invoice ID

**Returns:** Boolean

## Use Cases

### For Distributors
1. Create invoice token after delivering pharmaceuticals to hospital
2. Sell invoice token at discount to investor for immediate cash
3. Use liquidity to purchase new inventory and continue operations
4. Avoid expensive traditional factoring fees

### For Investors/Banks
1. Purchase invoice tokens at discounted rates
2. Collect full invoice amount from hospital at maturity
3. Earn yield on short-term receivables
4. Diversify portfolio with healthcare receivables

### For Hospitals
1. Maintain extended payment terms without disrupting suppliers
2. Pay invoices on standard schedule to current token holder
3. Transparent tracking of all outstanding invoices
4. Reduced administrative burden through automation

## Technical Specifications

### Data Structures

**Invoice Structure:**
```clarity
{
    distributor: principal,
    hospital: principal,
    amount: uint,
    issue-date: uint,
    due-date: uint,
    current-holder: principal,
    is-paid: bool,
    description: (string-ascii 256)
}
```

### Error Codes
- `u100`: Owner only operation
- `u101`: Not authorized
- `u102`: Invoice not found
- `u103`: Invoice already exists
- `u104`: Invoice expired
- `u105`: Insufficient payment
- `u106`: Already paid
- `u107`: Not current holder
- `u108`: Invalid amount

## Deployment

### Prerequisites
- Clarinet installed
- Stacks wallet with STX for deployment
- Node.js for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd pharmaflow
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
npm install
npm test
```

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Security Considerations

### Implemented Protections
- Authorization checks on all state-changing functions
- Prevention of double payment
- Expiration validation before transfers
- Holder verification before transfers
- Amount validation on invoice creation

### Audit Recommendations
Before mainnet deployment:
- Comprehensive security audit by Clarity experts
- Extended testing on testnet with real-world scenarios
- Stress testing with maximum list sizes
- Integration testing with STX transfer edge cases

## Limitations

- Maximum 100 invoices per entity in tracking lists
- Simple time-based discounting (consider more sophisticated models)
- No partial payment support
- No invoice cancellation mechanism
- Fixed list sizes may require migration if exceeded

## Future Enhancements

- Multi-token support (different cryptocurrencies)
- Partial payment functionality
- Invoice pooling and tranching
- Oracle integration for off-chain data verification
- Reputation system for distributors and hospitals
- Automated market maker for price discovery
- Insurance integration for default protection

## Contributing

Contributions are welcome. Please submit pull requests with:
- Clear description of changes
- Updated tests
- Documentation updates

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

## Disclaimer

This smart contract is provided as-is for educational and development purposes. Conduct thorough testing and security audits before using in production environments. Users are responsible for compliance with all applicable regulations regarding invoice trading and financial instruments.