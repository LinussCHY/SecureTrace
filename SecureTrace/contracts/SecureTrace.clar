;; SecureTrace - Document Authentication and Tracking Smart Contract
;; A decentralized document verification system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-document-not-found (err u101))
(define-constant err-unauthorized-action (err u102))
(define-constant err-document-exists (err u103))
(define-constant err-invalid-level (err u104))

;; Data Variables
(define-data-var document-counter uint u0)

;; Document Level Options
(define-constant LEVEL-CREATED u0)
(define-constant LEVEL-AUTHENTICATED u1)
(define-constant LEVEL-FORWARDED u2)
(define-constant LEVEL-FINALIZED u3)

;; Data Maps
(define-map document-registry
    { document-id: uint }
    {
        document-summary: (string-ascii 100),
        author: principal,
        current-owner: principal,
        level: uint,
        created-at: uint,
        modified-at: uint,
        origin-location: (string-ascii 100),
        target-location: (string-ascii 100)
    }
)

(define-map event-history
    { document-id: uint, event-id: uint }
    {
        reviewer: principal,
        level: uint,
        location: (string-ascii 100),
        recorded-at: uint,
        description: (string-ascii 256)
    }
)

(define-map event-counter
    { document-id: uint }
    { total-events: uint }
)

(define-map authorized-reviewers
    { reviewer: principal, author: principal }
    { authorized: bool }
)

;; Read-only functions
(define-read-only (get-document (document-id uint))
    (map-get? document-registry { document-id: document-id })
)

(define-read-only (get-event (document-id uint) (event-id uint))
    (map-get? event-history { document-id: document-id, event-id: event-id })
)

(define-read-only (get-event-count (document-id uint))
    (default-to { total-events: u0 } (map-get? event-counter { document-id: document-id }))
)

(define-read-only (check-reviewer-authorization (reviewer principal) (author principal))
    (default-to false (get authorized (map-get? authorized-reviewers { reviewer: reviewer, author: author })))
)

;; Private functions
(define-private (log-event (document-id uint))
    (let
        (
            (existing-events (get total-events (get-event-count document-id)))
            (incremented-events (+ existing-events u1))
        )
        (map-set event-counter
            { document-id: document-id }
            { total-events: incremented-events }
        )
        incremented-events
    )
)

;; Public functions
(define-public (create-document (document-summary (string-ascii 100)) (origin-location (string-ascii 100)) (target-location (string-ascii 100)))
    (let
        (
            (document-id (var-get document-counter))
            (current-height stacks-block-height)
        )
        ;; Create document record
        (map-set document-registry
            { document-id: document-id }
            {
                document-summary: document-summary,
                author: tx-sender,
                current-owner: tx-sender,
                level: LEVEL-CREATED,
                created-at: current-height,
                modified-at: current-height,
                origin-location: origin-location,
                target-location: target-location
            }
        )
        ;; Initialize event counter
        (map-set event-counter
            { document-id: document-id }
            { total-events: u0 }
        )
        ;; Record initial event
        (map-set event-history
            { document-id: document-id, event-id: u0 }
            {
                reviewer: tx-sender,
                level: LEVEL-CREATED,
                location: origin-location,
                recorded-at: current-height,
                description: "Document created and registered"
            }
        )
        ;; Log event
        (log-event document-id)
        ;; Increment document counter
        (var-set document-counter (+ document-id u1))
        (ok document-id)
    )
)

(define-public (update-document-level (document-id uint) (new-level uint) (location (string-ascii 100)) (description (string-ascii 256)))
    (let
        (
            (doc-info (unwrap! (get-document document-id) err-document-not-found))
            (next-event (get total-events (get-event-count document-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current owner or authorized reviewer
        (asserts! (or 
            (is-eq tx-sender (get current-owner doc-info))
            (check-reviewer-authorization tx-sender (get author doc-info))
        ) err-unauthorized-action)
        
        ;; Validate level
        (asserts! (<= new-level LEVEL-FINALIZED) err-invalid-level)
        
        ;; Update document
        (map-set document-registry
            { document-id: document-id }
            (merge doc-info {
                level: new-level,
                modified-at: current-height
            })
        )
        
        ;; Add event history entry
        (map-set event-history
            { document-id: document-id, event-id: next-event }
            {
                reviewer: tx-sender,
                level: new-level,
                location: location,
                recorded-at: current-height,
                description: description
            }
        )
        
        ;; Log event
        (log-event document-id)
        (ok true)
    )
)

(define-public (forward-document (document-id uint) (new-owner principal) (location (string-ascii 100)) (description (string-ascii 256)))
    (let
        (
            (doc-info (unwrap! (get-document document-id) err-document-not-found))
            (next-event (get total-events (get-event-count document-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current owner or authorized reviewer
        (asserts! (or 
            (is-eq tx-sender (get current-owner doc-info))
            (check-reviewer-authorization tx-sender (get author doc-info))
        ) err-unauthorized-action)
        
        ;; Update document owner
        (map-set document-registry
            { document-id: document-id }
            (merge doc-info {
                current-owner: new-owner,
                modified-at: current-height,
                level: LEVEL-FORWARDED
            })
        )
        
        ;; Add event history entry
        (map-set event-history
            { document-id: document-id, event-id: next-event }
            {
                reviewer: new-owner,
                level: LEVEL-FORWARDED,
                location: location,
                recorded-at: current-height,
                description: description
            }
        )
        
        ;; Log event
        (log-event document-id)
        (ok true)
    )
)

(define-public (authorize-reviewer (reviewer principal))
    (begin
        (map-set authorized-reviewers
            { reviewer: reviewer, author: tx-sender }
            { authorized: true }
        )
        (ok true)
    )
)

(define-public (revoke-reviewer (reviewer principal))
    (begin
        (map-set authorized-reviewers
            { reviewer: reviewer, author: tx-sender }
            { authorized: false }
        )
        (ok true)
    )
)