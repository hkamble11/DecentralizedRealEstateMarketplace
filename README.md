# DecentralizedRealEstateMarketplace
# Decentralized Real Estate Marketplace

A Solidity-based smart contract project that demonstrates decentralized property registration, public property listings, broker management, and ownership transfers.

## Overview

The Decentralized Real Estate Marketplace allows property owners to list properties independently or through authorized brokers. Anyone can browse available properties, while broker-listed properties must go through their assigned broker for purchase.

The system also includes a broker commission mechanism that rewards brokers after successful ownership transfers.

## Key Features

- Property registration and approval.
- Two authorized brokers with different property price categories.
- Independent property listings.
- Public access to property listings.
- Broker-based property purchases.
- Negotiable broker commission.
- Buyer or seller pays commission depending on who hired the broker.
- Ownership transfer management.
- Property listing removal.

## Smart Contract Architecture

The project will use multiple Solidity contracts to explore contract organization and interaction.

- **PropertyRegistry:** Handles property registration and listing management.
- **OwnershipTransfer:** Manages property ownership transfers.
- **RealEstateManager:** Coordinates interactions between contracts.
- **RealEstateInterface:** Defines communication between contracts.
- **RealEstateUtils:** Contains reusable utility functions.

*The architecture may evolve during development.*

## Solidity Concepts Practised

- Structs, Enums and Mappings
- Modifiers and Access Control
- Inheritance and Interfaces
- Contract-to-Contract Interaction
- Solidity Libraries
- Payable Functions and ETH Transfers
- Events and State Management
- Low-Level Calls
- Checks-Effects-Interactions Pattern
- Reentrancy Protection

## Technology Stack

- Solidity
- Remix IDE / VS Code
- Hardhat
- Git and GitHub

## Project Status

<text>Currently under development. This is a learning project focused on understanding Solidity and smart contract architecture.</text>

## Disclaimer

This project is for educational purposes only and is not intended for real-world property transactions.
