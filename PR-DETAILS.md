## Overview

This pull request introduces two smart contracts that explore the psychological and professional challenges of being a full-stack developer in the modern JavaScript ecosystem. The contracts provide on-chain mechanisms for tracking developer skills, measuring fatigue levels, and evaluating career paths.

## What's New

### Specialist vs Generalist Existential Crisis Contract

A comprehensive smart contract (300+ lines) that helps developers track and evaluate their skills while questioning the fundamental choice between specialization and generalization.

**Core Features:**
- **Developer Registration** - Register developers with unique profiles tracking skills and career metrics
- **Skill Management** - Add, update, and track individual skills with proficiency levels (1-100 scale)
- **Breadth vs Depth Scoring** - Automated calculation of breadth score (based on skill quantity) and depth score (based on proficiency)
- **Crisis Level Monitoring** - Tracks existential crisis levels based on skill imbalance
- **Career Path Evaluation** - AI-driven recommendation system suggesting optimal career direction (specialist or generalist)
- **Confidence Metrics** - Provides confidence levels for career recommendations

**Key Metrics:**
- Tracks total developers and skills registered across the network
- Monitors individual crisis levels with configurable thresholds
- Calculates imbalance factors between breadth and depth

### JavaScript Fatigue Full-Stack Edition Contract

An innovative smart contract (410+ lines) addressing developer burnout and framework fatigue through blockchain-based tracking and intervention systems.

**Core Features:**
- **Fatigue Tracking System** - Real-time monitoring of developer fatigue levels (0-100 scale)
- **Technology Stack Management** - Track up to 50 frameworks per developer with complexity and learning curve metrics
- **Burnout Detection** - Automatic detection when fatigue exceeds threshold (95+)
- **Mental Health Checkpoints** - Track stress levels, consecutive learning days, and impostor syndrome scores
- **Framework Deprecation** - Mark technologies as deprecated with calculated deprecation risk
- **Recovery Mechanisms** - Mental health break system that reduces fatigue levels
- **Context Switching Metrics** - Tracks cognitive overhead from switching between technologies

**Fatigue Categories:**
- Low (0-30) - Healthy engagement
- Medium (30-60) - Manageable load
- High (60-85) - Warning zone
- Burnout (85-100) - Intervention needed

## Technical Implementation

### Data Structures

**Developer Profiles:**
- Principal-based identity management
- Skill metadata with proficiency tracking
- Time-based metrics using burn-block-height
- Boolean flags for status tracking

**Technology Stacks:**
- Composite keys (developer + tech-id)
- String-ascii fields for framework names and categories
- Uint-based complexity and proficiency scores
- Deprecation risk calculations

### Smart Contract Architecture

- **Error Handling** - Comprehensive error codes (100-series for specialist contract, 200-series for fatigue contract)
- **Access Control** - Transaction sender validation throughout
- **Data Validation** - Range checks for all numeric inputs
- **State Management** - Global counters for network-wide metrics
- **Private Functions** - Encapsulated calculation logic

### Security Considerations

- Input validation on all public functions
- Prevents duplicate registrations
- Bounds checking on all numeric values
- Safe arithmetic with overflow protection

## Testing

Contracts have been validated using `clarinet check` and pass all syntax requirements. The implementation includes:
- 11 warnings for unchecked data (expected in Clarity for string inputs)
- Zero errors
- Full compilation success

## Contract Specifications

### Specialist vs Generalist Contract
- **Lines of Code:** 298
- **Public Functions:** 6
- **Read-only Functions:** 6
- **Private Functions:** 3
- **Data Maps:** 4
- **Constants:** 8

### JavaScript Fatigue Contract
- **Lines of Code:** 412
- **Public Functions:** 7
- **Read-only Functions:** 6
- **Private Functions:** 4
- **Data Maps:** 5
- **Constants:** 9

## Usage Examples

### Registering as a Developer

```clarity
(contract-call? .specialist-vs-generalist-existential-crisis 
  register-developer 
  "jack-of-all-trades")
```

### Adding a Skill

```clarity
(contract-call? .specialist-vs-generalist-existential-crisis 
  add-skill 
  u1 
  "React" 
  u75 
  u3 
  true)
```

### Tracking Framework Fatigue

```clarity
(contract-call? .javascript-fatigue-full-stack-edition 
  add-framework 
  u1 
  "Next.js" 
  "Framework" 
  u8 
  u7)
```

### Taking a Mental Break

```clarity
(contract-call? .javascript-fatigue-full-stack-edition 
  take-break 
  u7)
```

## Why This Matters

This project brings awareness to real developer challenges through blockchain technology:
- **Transparency** - All skill tracking and fatigue metrics are on-chain and verifiable
- **Community Health** - Network-wide burnout statistics help identify ecosystem problems
- **Self-Reflection** - Developers can objectively evaluate their career paths
- **Mental Health** - Promotes awareness of burnout and encourages recovery

## Future Enhancements

Potential improvements for future iterations:
- Cross-contract interactions between the two systems
- Token rewards for maintaining healthy skill balance
- Community-driven skill category definitions
- Integration with developer portfolios
- Time-series analysis of fatigue trends

## Deployment Notes

Both contracts are designed for deployment on the Stacks blockchain. They use:
- Clarity 2.0 syntax
- Standard Stacks data types
- Burn-block-height for temporal tracking
- No external dependencies or trait implementations

## Breaking Changes

None - this is the initial implementation.

## Co-Authored-By

Co-Authored-By: Warp <agent@warp.dev>
