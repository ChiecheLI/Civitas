# Civitas - Community Consensus Platform

A Bitcoin-secured decentralized platform for community decision-making and social coordination, built on the Stacks blockchain using Clarity smart contracts.

## Overview

Civitas empowers communities to make collective decisions through a transparent, reputation-based governance system. Members can propose decisions, cast weighted votes, and engage in community discussions while building their standing within the platform.

## Key Features

### 🏛️ Democratic Decision-Making
- **Community Decisions**: Members can propose and vote on governance, community, or treasury matters
- **Weighted Voting**: Vote influence is based on member standing (reputation)
- **Time-bound Voting**: Decisions have configurable voting periods for fair participation

### 👥 Member Profiles & Standing
- **Profile System**: Members create profiles with display names and descriptions
- **Standing-based Reputation**: Earn standing through participation and contributions
- **Merit-based Participation**: Higher standing members can propose decisions

### 💬 Community Engagement
- **Community Posts**: Share thoughts, discussions, and updates
- **Endorsement System**: Members can endorse valuable contributions
- **Decision Linking**: Connect posts to specific decision proposals

## Smart Contract Architecture

### Core Data Structures

- **Community Decisions**: Proposals with voting mechanisms
- **Member Profiles**: User information and participation history
- **Member Votes**: Individual vote records with influence weights
- **Community Posts**: Social content and discussion threads
- **Standing System**: Reputation tracking for all members

### Key Functions

#### Decision Management
- `initiate-decision`: Create new community decisions
- `cast-vote`: Vote on active decisions with standing weight
- `get-decision`: Retrieve decision details and vote tallies

#### Member Operations
- `register-profile`: Create member profile and receive initial standing
- `publish-contribution`: Share posts and link to decisions
- `endorse-contribution`: Support valuable community content

#### Administrative Controls
- `update-min-standing`: Adjust minimum standing required to propose
- `update-decision-duration`: Modify voting period length

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees
- Basic understanding of Clarity smart contracts

### Deployment

1. Deploy the contract to Stacks blockchain
2. Initialize admin standing using `initialize-standing`
3. Configure platform parameters as needed

### Member Onboarding

1. **Create Profile**: Call `register-profile` with display name and bio
2. **Build Standing**: Participate through voting and contributing content
3. **Engage Community**: Publish posts and endorse valuable contributions
4. **Propose Decisions**: Once sufficient standing is earned, initiate community decisions

## Contract Constants

- `PLATFORM_ADMIN`: Contract deployer with administrative privileges
- `min-standing-to-propose`: Minimum standing required to create decisions (default: 100)
- `decision-duration`: Voting period in blocks (default: 1008 ≈ 1 week)

## Error Codes

- `ERR_UNAUTHORIZED_ACCESS (200)`: Admin-only function called by non-admin
- `ERR_DECISION_NOT_FOUND (201)`: Invalid decision ID referenced
- `ERR_VOTE_ALREADY_CAST (202)`: Member attempting to vote twice
- `ERR_DECISION_PERIOD_ENDED (203)`: Vote attempted after deadline
- `ERR_INSUFFICIENT_STANDING (204)`: Not enough standing to propose
- `ERR_INVALID_DECISION_DURATION (205)`: Invalid duration parameter

## Standing System

Members earn standing through:
- **Profile Creation**: +10 initial standing
- **Voting Participation**: +1 standing per vote
- **Content Publishing**: +2 standing per post
- **Content Endorsements**: +1 standing when others endorse your content

## Decision Categories

- **governance**: Platform rules and protocol changes
- **community**: Social guidelines and community standards  
- **treasury**: Fund allocation and resource management

## Security Features

- Bitcoin-secured through Stacks blockchain
- Immutable vote records
- Time-locked decision periods
- Standing-based access controls
- Admin function restrictions

## Contributing

We welcome contributions to improve Civitas! 
