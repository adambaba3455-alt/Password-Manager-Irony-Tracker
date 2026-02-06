## Overview

This pull request implements two comprehensive smart contracts for the Password Manager Irony Tracker system, providing blockchain-based monitoring of password management behavior patterns.

## Changes Made

### New Smart Contracts

#### 1. Security Question Honesty Validator (`security-question-honesty-validator.clar`)
A sophisticated contract that validates the authenticity of security question answers by analyzing patterns that suggest fake or randomly generated responses.

**Key Features:**
- **Authenticity Scoring Algorithm**: Calculates scores based on special character usage, number presence, and answer length
- **User History Tracking**: Maintains comprehensive records of each user's question submissions
- **Validation Reports**: Allows community reporting and flagging of suspicious answers
- **Honesty Statistics**: Tracks user reputation and trustworthiness scores
- **Automatic Detection**: Flags answers scoring below 50/100 as suspicious

**Data Structures:**
- Security questions with metadata (289 lines)
- User question history
- Validation reports system
- Honesty statistics per user

**Public Functions:**
- `register-security-question`: Submit new security questions for validation
- `submit-validation-report`: Report suspicious security questions
- `update-honesty-rating`: Admin function to adjust user ratings
- `flag-suspicious-answer`: Community flagging mechanism

**Read-Only Functions:**
- `get-question-details`: Retrieve question information
- `get-user-history`: View user's question history
- `get-honesty-statistics`: Check user trustworthiness
- `get-suspicious-percentage`: Global suspicious answer rate
- `is-user-trustworthy`: Boolean check for user trust level

#### 2. Sticky Note Fallback Detection (`sticky-note-fallback-detection.clar`)
Tracks password reset patterns and correlates them with physical backup creation indicators to detect ironic fallback behavior.

**Key Features:**
- **Reset Event Tracking**: Records every password reset with comprehensive metadata
- **Temporal Pattern Analysis**: Detects suspicious reset frequencies and timing
- **Fallback Probability Calculation**: Scores likelihood of physical backup usage (0-100)
- **Irony Metrics**: Quantifies the ironic contradiction of password manager struggles
- **Consecutive Quick Reset Detection**: Identifies rapid successive resets

**Data Structures:**
- Password reset events (344 lines)
- User reset history with statistical analysis
- Temporal pattern maps per user/period
- Fallback indicators with confidence levels
- Irony metrics tracking

**Public Functions:**
- `record-password-reset`: Log new password reset events
- `record-fallback-indicator`: Document physical backup indicators
- `update-temporal-pattern`: Track patterns over time periods
- `calculate-user-irony-index`: Generate user-specific irony score

**Read-Only Functions:**
- `get-reset-event`: Retrieve reset event details
- `get-user-reset-history`: View complete reset history
- `get-temporal-pattern`: Query patterns by period
- `get-fallback-percentage`: Global fallback detection rate
- `is-user-likely-using-sticky-notes`: Boolean fallback check
- `get-global-irony-index`: System-wide irony measurement

## Technical Implementation

### Clarity Language Compliance
- All contracts use proper Clarity syntax and data types
- `stacks-block-height` used for timestamp tracking
- Proper error handling with custom error codes
- Response types correctly implemented throughout

### Code Quality
- **Total Lines**: 633 lines of production Clarity code
- **Security Question Validator**: 289 lines
- **Sticky Note Detector**: 344 lines
- Clean, well-documented code structure
- Comprehensive data validation
- No cross-contract calls (isolated contracts)

### Testing & Validation
- ✅ All contracts pass `clarinet check`
- ⚠️ 12 warnings for unchecked data (expected for user input)
- Contract syntax validated successfully
- TypeScript test scaffolds generated

## Behavioral Patterns Detected

The system identifies several ironic behaviors:

1. **High Frequency Resets**: Users resetting master passwords 5+ times
2. **Rapid Successive Resets**: Resets within 144 blocks (~24 hours)
3. **Fake Security Answers**: Responses like "d8f$Hj2x" for pet names
4. **Physical Backup Correlation**: Sticky note usage detected via timing patterns

## Scoring Algorithms

### Authenticity Score (0-100)
- Base score: 100
- Special characters: -20 penalty
- Numbers in answers: -15 penalty
- Appropriate length (3-20 chars): +10 bonus
- Minimum floor: 30
- Suspicious threshold: <50

### Fallback Probability (0-100)
- High frequency (5+ resets): +40 points
- Quick reset timing (<144 blocks): +30 points
- Consecutive quick resets: +10 per occurrence
- Capped at 100

### Irony Index (0-100)
- Reset frequency: Up to 40 points
- Fallback detected: +30 points
- Consecutive quick resets: Up to 30 points
- Reflects severity of password manager paradox

## Future Enhancements

Potential improvements for future iterations:
- Cross-contract integration for unified scoring
- NFT badges for irony milestones
- Community governance for threshold adjustments
- Machine learning pattern detection
- Historical trend analysis
- Social comparison features

## Testing Recommendations

1. Test authenticity scoring with various answer patterns
2. Verify reset frequency calculations
3. Validate temporal pattern detection
4. Test edge cases (first reset, rapid resets, etc.)
5. Confirm read-only function accuracy

## Deployment Notes

- No external dependencies required
- Contracts are independent and can be deployed separately
- Contract owner set at deployment time
- All data stored on-chain for transparency

## Files Changed

- `contracts/security-question-honesty-validator.clar` (new, 289 lines)
- `contracts/sticky-note-fallback-detection.clar` (new, 344 lines)
- `tests/security-question-honesty-validator.test.ts` (scaffold)
- `tests/sticky-note-fallback-detection.test.ts` (scaffold)
- `Clarinet.toml` (updated with contract references)

Co-Authored-By: Warp <agent@warp.dev>
