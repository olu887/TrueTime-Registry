;; TruetimeRegistry - Luxury Asset Verification and Exchange Protocol

;; Error Constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-ASSET-NOT-REGISTERED (err u101))
(define-constant ERR-LISTING-ALREADY-ACTIVE (err u102))
(define-constant ERR-NO-ACTIVE-LISTING (err u103))
(define-constant ERR-INVALID-VALUATION (err u104))
(define-constant ERR-INVALID-ASSET-IDENTIFIER (err u105))
(define-constant ERR-INVALID-PARAMETER (err u106))
(define-constant ERR-INVALID-INTEGRITY-SCORE (err u107))

;; Core State Variables
(define-data-var protocol-curator principal tx-sender)
(define-data-var asset-sequence uint u0)

;; Validator Registry
(define-map CertifiedValidators
    principal 
    bool
)

;; Validation Helper Functions
(define-private (is-valid-asset-sequence (sequence uint))
    (and 
        (> sequence u0)
        (<= sequence (var-get asset-sequence))
    )
)

(define-private (is-valid-metadata (metadata (string-utf8 256)))
    (and 
        (> (len metadata) u0)
        (< (len metadata) u256)
    )
)

(define-private (is-valid-custody-location (location (string-utf8 100)))
    (and 
        (> (len location) u0)
        (< (len location) u100)
    )
)

(define-private (is-valid-integrity-rating (rating uint))
    (and 
        (>= rating u0)
        (<= rating u100)
    )
)

(define-private (is-valid-counterparty (address principal))
    (and
        (not (is-eq address (var-get protocol-curator)))
        (not (is-eq address 'SP000000000000000000002Q6VF78)))
)

;; Primary Asset Registry
(define-map AssetProvenance
    { asset-sequence: uint }
    {
        current-holder: principal,
        asset-metadata: (string-utf8 256),
        custody-location: (string-utf8 100),
        integrity-rating: uint,
        market-active: bool
    }
)

;; Exchange Marketplace
(define-map ExchangeListings
    { asset-sequence: uint }
    {
        ask-price: uint,
        listing-holder: principal
    }
)

;; Protocol Management Functions
(define-public (designate-new-curator (new-curator principal))
    (begin
        (asserts! (is-eq tx-sender (var-get protocol-curator)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (is-eq new-curator tx-sender)) ERR-INVALID-PARAMETER)
        (ok (var-set protocol-curator new-curator))
    )
)

(define-public (authorize-validator (validator principal) (authorization bool))
    (begin
        (asserts! (is-eq tx-sender (var-get protocol-curator)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-counterparty validator) ERR-INVALID-PARAMETER)
        (ok (map-set CertifiedValidators validator authorization))
    )
)

;; Asset Registration and Management
(define-public (register-luxury-asset
    (asset-metadata (string-utf8 256))
    (custody-location (string-utf8 100))
    )
    (begin
        (asserts! (is-valid-metadata asset-metadata) ERR-INVALID-PARAMETER)
        (asserts! (is-valid-custody-location custody-location) ERR-INVALID-PARAMETER)
        (let
            (
                (next-sequence (+ (var-get asset-sequence) u1))
            )
            (map-set AssetProvenance
                { asset-sequence: next-sequence }
                {
                    current-holder: tx-sender,
                    asset-metadata: asset-metadata,
                    custody-location: custody-location,
                    integrity-rating: u100,
                    market-active: false
                }
            )
            (var-set asset-sequence next-sequence)
            (ok next-sequence)
        )
    )
)

(define-public (update-custody-location
    (asset-id uint)
    (new-custody-location (string-utf8 100))
    )
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (asserts! (is-valid-custody-location new-custody-location) ERR-INVALID-PARAMETER)
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
            )
            (asserts! (is-eq tx-sender (get current-holder asset-record)) ERR-UNAUTHORIZED-ACCESS)
            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record { custody-location: new-custody-location })
            )
            (ok true)
        )
    )
)

(define-public (certify-integrity-rating
    (asset-id uint)
    (new-rating uint)
    )
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (asserts! (is-valid-integrity-rating new-rating) ERR-INVALID-INTEGRITY-SCORE)
        (asserts! (default-to false (map-get? CertifiedValidators tx-sender)) ERR-UNAUTHORIZED-ACCESS)
        
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
            )
            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record { integrity-rating: new-rating })
            )
            (ok true)
        )
    )
)

(define-public (transfer-asset-ownership
    (asset-id uint)
    (new-holder principal)
    )
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (asserts! (not (is-eq new-holder tx-sender)) ERR-INVALID-PARAMETER)
        (asserts! (is-valid-counterparty new-holder) ERR-INVALID-PARAMETER)
        
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
            )
            ;; Verify ownership and ensure not actively listed
            (asserts! (is-eq (get current-holder asset-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
            (asserts! (not (get market-active asset-record)) ERR-LISTING-ALREADY-ACTIVE)
            
            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record { current-holder: new-holder })
            )
            (ok true)
        )
    )
)

;; Exchange Market Functions
(define-public (create-market-listing
    (asset-id uint)
    (ask-price uint)
    )
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (asserts! (> ask-price u0) ERR-INVALID-VALUATION)
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
            )
            (asserts! (is-eq (get current-holder asset-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
            (asserts! (not (get market-active asset-record)) ERR-LISTING-ALREADY-ACTIVE)

            (map-set ExchangeListings
                { asset-sequence: asset-id }
                {
                    ask-price: ask-price,
                    listing-holder: tx-sender
                }
            )

            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record { market-active: true })
            )
            (ok true)
        )
    )
)

(define-public (remove-market-listing (asset-id uint))
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
                (market-listing (unwrap! (map-get? ExchangeListings { asset-sequence: asset-id }) ERR-NO-ACTIVE-LISTING))
            )
            (asserts! (is-eq tx-sender (get listing-holder market-listing)) ERR-UNAUTHORIZED-ACCESS)

            (map-delete ExchangeListings { asset-sequence: asset-id })
            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record { market-active: false })
            )
            (ok true)
        )
    )
)

(define-public (execute-asset-purchase (asset-id uint))
    (begin
        (asserts! (is-valid-asset-sequence asset-id) ERR-INVALID-ASSET-IDENTIFIER)
        (let
            (
                (asset-record (unwrap! (map-get? AssetProvenance { asset-sequence: asset-id }) ERR-ASSET-NOT-REGISTERED))
                (market-listing (unwrap! (map-get? ExchangeListings { asset-sequence: asset-id }) ERR-NO-ACTIVE-LISTING))
            )
            (asserts! (not (is-eq tx-sender (get listing-holder market-listing))) ERR-UNAUTHORIZED-ACCESS)

            (map-delete ExchangeListings { asset-sequence: asset-id })
            (map-set AssetProvenance
                { asset-sequence: asset-id }
                (merge asset-record {
                    current-holder: tx-sender,
                    market-active: false
                })
            )
            (ok true)
        )
    )
)

;; Query Functions
(define-read-only (get-asset-provenance (asset-id uint))
    (if (is-valid-asset-sequence asset-id)
        (map-get? AssetProvenance { asset-sequence: asset-id })
        none
    )
)

(define-read-only (get-exchange-listing (asset-id uint))
    (if (is-valid-asset-sequence asset-id)
        (map-get? ExchangeListings { asset-sequence: asset-id })
        none
    )
)

(define-read-only (get-protocol-curator)
    (var-get protocol-curator)
)

(define-read-only (is-certified-validator (address principal))
    (default-to false (map-get? CertifiedValidators address))
)