# Hinge App UI Flow Diagram

This document presents the user interface flow for the Hinge dating application based on analysis of 136 screenshots across different functional areas.

## Overview

The Hinge app follows a structured user journey designed to create meaningful connections through conversation-driven matching. The app emphasizes profile quality, authentic connections, and premium features that enhance the dating experience.

## Main User Flow Diagram

```mermaid
graph TD
    A[App Launch] --> B[Onboarding]
    
    B --> B1[Brand Introduction<br/>'Designed to be deleted']
    B1 --> B2[Sign Up Options<br/>Apple/Facebook/Phone]
    B2 --> B3[Account Creation]
    
    B3 --> C[Profile Creation]
    C --> C1[Basic Info Setup<br/>6 photos/videos required]
    C1 --> C2[Voice Prompts<br/>Record answers]
    C2 --> C3[Written Prompts<br/>Conversation starters]
    C3 --> C4[Personal Details<br/>Gender/Preferences]
    
    C --> D[Photo Upload]
    D --> D1[Source Selection<br/>Facebook/Instagram/Camera]
    D1 --> D2[Photo Editing<br/>Crop/Adjust]
    D2 --> D3[Quality Review]
    
    C4 --> E[Personalization]
    E --> E1[Prompt Selection<br/>Conversation starters]
    E1 --> E2[Identity Preferences<br/>Gender/Visibility]
    E2 --> E3[Lifestyle Preferences<br/>Drinking/etc.]
    
    E3 --> F[Profile Completion]
    F --> F1[Completion Check]
    F1 --> F2[Photo Guide<br/>Quality tips]
    F2 --> F3[Profile Optimization]
    
    F3 --> G[Main Feed]
    G --> G1[Profile Discovery<br/>Prompt-based profiles]
    G1 --> G2[User Interaction<br/>Like/Comment system]
    G2 --> G3[Activity Status<br/>Active indicators]
    
    G --> H[Profile Details]
    H --> H1[Full Profile View]
    H1 --> H2[Send Like/Comment]
    H2 --> H3[Match/Message Flow]
    
    G --> I[Premium Upgrade]
    I --> I1[Benefit Presentation<br/>'Twice as many dates']
    I1 --> I2[Subscription Options<br/>1/3/6 months]
    I2 --> I3[Payment Processing]
    
    G --> J[Settings/Management]
    J --> J1[Profile Editing]
    J1 --> C
    J --> J2[Photo Management]
    J2 --> D
    J --> J3[Preference Updates]
    J3 --> E
    
    I3 --> G
    H3 --> K[Messaging]
    K --> L[Relationship Success<br/>App Deletion Goal]
    
    style A fill:#ff6b6b
    style B fill:#4ecdc4
    style C fill:#45b7d1
    style D fill:#96ceb4
    style E fill:#feca57
    style F fill:#ff9ff3
    style G fill:#54a0ff
    style H fill:#5f27cd
    style I fill:#00d2d3
    style J fill:#ff6348
    style K fill:#2ed573
    style L fill:#ff4757
```

## Detailed Flow Breakdown

### 1. Onboarding Flow (22 screens)
- **Entry Point**: App launch with brand positioning
- **Authentication**: Multiple sign-up options (Apple, Facebook, Phone)
- **Brand Establishment**: "Designed to be deleted" messaging
- **Goal**: Establish relationship-focused expectations

### 2. Profile Creation Flow (28 screens)
- **Photo Requirements**: 6 photos/videos minimum
- **Voice Prompts**: Audio responses to personality questions
- **Written Prompts**: Text-based conversation starters
- **Personal Details**: Gender, age, location preferences
- **Goal**: Create comprehensive, authentic profile

### 3. Photo Upload Flow (14 screens)
- **Source Selection**: Facebook, Instagram, Camera Roll integration
- **Editing Tools**: Crop, adjust, filter options
- **Quality Guidelines**: Clear, well-lit, face-visible requirements
- **Goal**: Ensure high-quality visual representation

### 4. Personalization Flow (33 screens)
- **Prompt Library**: Extensive conversation starter options
- **Identity Settings**: Gender preferences and visibility controls
- **Lifestyle Preferences**: Drinking, lifestyle choices
- **Matching Criteria**: Age, distance, other preferences
- **Goal**: Fine-tune matching algorithm inputs

### 5. Profile Completion Flow (9 screens)
- **Progress Tracking**: Profile completion percentage
- **Optimization Tips**: Photo and content guidance
- **Quality Assurance**: Profile review and suggestions
- **Goal**: Maximize profile effectiveness

### 6. Main Discovery Flow (18 screens)
- **Profile Cards**: Prompt-based profile presentation
- **Interaction System**: Like/comment mechanisms with rose currency
- **Activity Status**: "Active today" indicators
- **Content Variety**: Mix of photos, prompts, and personal info
- **Goal**: Facilitate meaningful connections

### 7. Premium Upgrade Flow (10 screens)
- **Value Proposition**: "Twice as many dates" messaging
- **Feature Benefits**: Unlimited likes, advanced preferences
- **Subscription Tiers**: 1, 3, 6-month options
- **Pricing**: Localized currency (INR shown)
- **Goal**: Convert free users to premium subscribers

### 8. Additional Flows
- **Delete Flow (1 screen)**: Account deletion process
- **Notification Flow (1 screen)**: Push notification management
- **Report Issue Flow (1 screen)**: Support and safety reporting

## Key Design Principles

1. **Relationship Focus**: All flows reinforce the "designed to be deleted" brand promise
2. **Quality Over Quantity**: Emphasis on complete, authentic profiles
3. **Conversation Driven**: Prompts and questions facilitate meaningful interactions
4. **Inclusive Design**: Gender-neutral options and diverse representation
5. **Premium Positioning**: Upgrade prompts positioned as success enablers
6. **Safety First**: Reporting and privacy controls integrated throughout

## User Journey Summary

The typical user journey follows this path:
1. **Discovery** → Onboarding with brand introduction
2. **Investment** → Comprehensive profile creation
3. **Engagement** → Active discovery and matching
4. **Conversion** → Premium upgrade for enhanced features
5. **Success** → Meaningful connections leading to app deletion

The flow design prioritizes user investment in profile quality, which correlates with higher match quality and premium conversion rates. Each screen is designed to move users toward either deeper engagement or premium subscription, with the ultimate goal of relationship success.

## Technical Implementation Notes

- **Screen Progression**: Sequential numbering suggests linear onboarding with optional branches
- **Asset Organization**: Folder structure mirrors user flow organization
- **Localization**: Multiple currency support indicates global deployment
- **Platform Optimization**: iOS-specific design patterns and native integrations

This flow analysis is based on 136 screenshots representing the complete user journey through the Hinge dating application.