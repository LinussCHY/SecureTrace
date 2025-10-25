# SecureTrace

A decentralized document authentication and tracking smart contract built on Stacks, secured by Bitcoin.

## Overview

SecureTrace provides an immutable, transparent platform for authenticating and tracking documents throughout their lifecycle. By leveraging blockchain technology, it creates a trustless document management ecosystem where authors, reviewers, and owners can verify document authenticity, track ownership changes, and maintain comprehensive verification records.

## Features

- **Document Creation**: Register new documents with complete origin and destination metadata
- **Level Management**: Track documents through creation, authentication, forwarding, and finalization levels
- **Ownership Transfer**: Securely forward documents between authorized reviewers
- **Event Tracking**: Comprehensive, immutable audit trail of all document activities and verifications
- **Reviewer Authorization**: Authors can authorize trusted reviewers to manage their documents
- **Bitcoin-Backed Security**: All transactions are secured by Bitcoin's proof-of-work

## Document Levels

| Level | Code | Description |
|-------|------|-------------|
| Created | `u0` | Document registered and recorded at origin location |
| Authenticated | `u1` | Document authenticity verified and confirmed |
| Forwarded | `u2` | Document ownership transferred to new owner |
| Finalized | `u3` | Document fully finalized by authorized reviewer |

## Core Functions

### Public Functions

#### `create-document`
Registers a new document on the blockchain and returns its unique identifier.
```clarity
(create-document 
    (document-summary (string-ascii 100))
    (origin-location (string-ascii 100))
    (target-location (string-ascii 100)))
```

#### `update-document-level`
Updates the document to a new level in its verification lifecycle.
```clarity
(update-document-level 
    (document-id uint)
    (new-level uint)
    (location (string-ascii 100))
    (description (string-ascii 256)))
```

#### `forward-document`
Transfers document ownership to a different owner.
```clarity
(forward-document 
    (document-id uint)
    (new-owner principal)
    (location (string-ascii 100))
    (description (string-ascii 256)))
```

#### `authorize-reviewer`
Authorizes a reviewer to manage your documents.
```clarity
(authorize-reviewer (reviewer principal))
```

#### `revoke-reviewer`
Revokes a reviewer's management privileges.
```clarity
(revoke-reviewer (reviewer principal))
```

### Read-Only Functions

- `get-document`: Retrieve complete document information by ID
- `get-event`: Access specific entry in document's event history
- `get-event-count`: Get total number of events for a document
- `check-reviewer-authorization`: Verify if a reviewer is authorized by an author

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-owner-only` | Operation restricted to contract owner |
| `u101` | `err-document-not-found` | Document ID does not exist in registry |
| `u102` | `err-unauthorized-action` | Caller lacks necessary authorization |
| `u103` | `err-document-exists` | Document already exists in system |
| `u104` | `err-invalid-level` | Invalid level code provided |

## Use Cases

- **Legal Documents**: Track contracts, agreements, and legal filings
- **Medical Records**: Manage patient records with verifiable chain of custody
- **Financial Records**: Authenticate invoices, receipts, and financial statements
- **Academic Papers**: Track research papers and thesis submissions
- **Government Forms**: Manage official documents and permits
- **Corporate Records**: Track board resolutions, minutes, and policies
- **Intellectual Property**: Manage patents, trademarks, and copyright filings
- **Compliance Documents**: Track regulatory filings and compliance certificates
- **Insurance Claims**: Manage claim documents with full audit trail
- **Real Estate**: Track deeds, titles, and property documents

## Security Features

- Only current owners or authorized reviewers can update documents
- All event history entries are permanently immutable
- Complete ownership chain documented on-chain
- Author-controlled reviewer authorization system
- Bitcoin-level security through Stacks blockchain

## Getting Started

### For Document Authors
1. Deploy contract or connect to existing deployment
2. Create documents using `create-document`
3. Authorize trusted reviewers with `authorize-reviewer`
4. Monitor documents throughout their lifecycle

### For Document Owners
1. Receive document ownership via `forward-document`
2. Update document level as needed
3. Forward to next owner when required

### For Verifiers
1. Obtain document ID (via reference number, QR code, or link)
2. Use `get-document` to view current status
3. Use `get-event` to examine complete history
4. Verify authenticity by checking author address

## Integration Methods

Documents can be authenticated using:
- **QR Codes**: Scannable codes on physical or digital documents
- **Document IDs**: Unique identifiers for database lookup
- **API Integration**: RESTful API for system-to-system verification
- **Web Portal**: Online verification dashboard
- **Mobile Apps**: Dedicated verification applications
- **Email Notifications**: Automatic notifications for level changes
- **Webhooks**: Real-time updates for integrated systems

## Benefits

✅ **Immutable Records**: Cannot be altered, forged, or deleted  
✅ **Instant Verification**: Real-time authenticity checking worldwide  
✅ **Trustless System**: No central authority or intermediary needed  
✅ **Bitcoin Security**: Protected by world's most secure blockchain  
✅ **Cost Effective**: Lower costs than traditional document management  
✅ **Global Accessibility**: Verify documents from anywhere  
✅ **Perpetual Storage**: Records survive organizational changes  
✅ **Complete Audit Trail**: Full history of all document activities  

## Implementation Example

```clarity
;; Create a legal contract
(create-document 
    "Service Agreement - Contract #2024-001"
    "Legal Department - Main Office"
    "Client Services - Regional Office")

;; Authenticate the document
(update-document-level 
    u1 
    LEVEL-AUTHENTICATED 
    "Legal Review - Compliance Office"
    "Contract reviewed and authenticated by legal counsel")

;; Forward to client
(forward-document 
    u1 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Client Portal - Document Management"
    "Contract forwarded to client for execution")
```

## Best Practices

1. **Comprehensive Summaries**: Include all relevant details in document summary field
2. **Detailed Descriptions**: Use descriptive notes for all level changes
3. **Reviewer Vetting**: Only authorize trusted and verified reviewers
4. **Location Accuracy**: Record precise locations for audit purposes
5. **Immediate Registration**: Register documents promptly upon creation
6. **Regular Monitoring**: Track document status and events regularly

## Real-World Applications

### Legal Firms
- Track client contracts and agreements
- Maintain chain of custody for evidence
- Authenticate court filings
- Manage document versions

### Healthcare Organizations
- Secure patient records
- Track medical consent forms
- Authenticate prescriptions
- Manage insurance documents

### Financial Institutions
- Verify transaction records
- Authenticate loan documents
- Track compliance filings
- Manage audit trails

### Government Agencies
- Issue permits and licenses
- Track official documents
- Authenticate certificates
- Manage regulatory filings

## Contributing

We welcome community contributions!