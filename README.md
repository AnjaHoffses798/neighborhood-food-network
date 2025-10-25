# Neighborhood Food Network

A comprehensive blockchain-based food network system that connects community gardens, local producers, and food assistance programs. This project leverages Clarity smart contracts on the Stacks blockchain to facilitate transparent, equitable food distribution and strengthen local food economies.

## Overview

The Neighborhood Food Network consists of two core smart contracts that work together to create a sustainable and equitable community food system:

1. **Food Distribution Contract** - Manages the coordination of food distribution from local sources to community members with a focus on food access equity
2. **Producer Network Contract** - Connects local food producers with community consumers through various sales channels and cooperative programs

## System Architecture

### Food Distribution Contract

The food distribution contract handles:

- **Harvest Coordination** - Scheduling and tracking harvest events from community gardens and local farms
- **Food Storage Logistics** - Managing inventory levels and storage locations for perishable and non-perishable goods
- **Equity-Based Distribution** - Implementing fair distribution algorithms that consider both need and contribution to the network
- **Access Tracking** - Monitoring food access patterns to identify and address gaps in service

### Producer Network Contract

The producer network contract facilitates:

- **Direct Sales Management** - Enabling peer-to-peer transactions between producers and consumers
- **CSA Program Coordination** - Managing Community Supported Agriculture subscriptions and deliveries
- **Bulk Purchasing** - Coordinating group buying to achieve better pricing and reduce waste
- **Cooperative Planning** - Supporting producers with seasonal planning and crop coordination
- **Marketing Tools** - Providing mechanisms for producers to promote their offerings

## Key Features

- **Transparency** - All distribution and transaction records are stored on-chain for complete accountability
- **Equity Focus** - Distribution algorithms prioritize food access for those with the greatest need
- **Community Driven** - Rewards participation and contribution to strengthen the network
- **Local Economy** - Keeps food dollars within the community and supports local producers
- **Sustainability** - Reduces food miles and promotes seasonal, locally-appropriate food choices

## Technical Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/AnjaHoffses798/neighborhood-food-network.git
cd neighborhood-food-network

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start a local development environment
clarinet integrate
```

## Smart Contracts

### food-distribution.clar

Manages the entire food distribution pipeline from harvest to delivery, implementing:
- Harvest event registration and scheduling
- Storage facility management
- Distribution request processing
- Equity scoring algorithms
- Access tracking and reporting

### producer-network.clar

Facilitates connections between producers and consumers through:
- Producer registration and profile management
- Product listing and inventory tracking
- CSA subscription management
- Bulk order coordination
- Sales transaction processing

## Use Cases

### Community Gardens

Community gardens can register harvest events, track produce availability, and coordinate distribution to members and food assistance programs.

### Local Farmers

Small-scale farmers can list their products, manage CSA subscriptions, participate in bulk purchasing arrangements, and access new customer markets.

### Food Assistance Programs

Food banks and assistance programs can request distributions based on need, track inventory, and ensure equitable access across the community.

### Community Members

Residents can participate as contributors, consumers, or both - earning equity credits through contributions and accessing fresh local food.

## Contributing

This project is built to serve community food security. Contributions that enhance equity, accessibility, or sustainability are especially welcome.

## License

MIT License - See LICENSE file for details

## Contact

For questions or collaboration opportunities, please open an issue on GitHub.

---

Built with ❤️ for sustainable and equitable community food systems
