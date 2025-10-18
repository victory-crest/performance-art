
;; title: performance-art
;; version: 1.0.0
;; summary: IP registry smart contract for live performance art and theatrical work ownership
;; description: This contract allows artists and creators to register, manage, and transfer ownership
;; of live performance art and theatrical works on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var work-id-nonce uint u0)

;; data maps
;;

;; Map to store performance art work details
(define-map performance-works
    uint ;; work-id
    {
        title: (string-ascii 256),
        creator: principal,
        owner: principal,
        description: (string-utf8 1024),
        creation-date: uint,
        registration-date: uint,
        work-type: (string-ascii 64), ;; e.g., "theater", "dance", "performance-art", "musical"
        uri: (optional (string-ascii 256)) ;; Link to additional metadata or media
    }
)

;; Map to track ownership
(define-map work-ownership
    uint ;; work-id
    principal ;; current owner
)

;; Map to track works by owner
(define-map owner-works
    { owner: principal, work-id: uint }
    bool
)

;; Map to track total works count per owner
(define-map owner-work-count
    principal
    uint
)

;; Map for licensing information
(define-map work-licenses
    uint ;; work-id
    {
        is-licensable: bool,
        license-terms: (string-utf8 512),
        license-fee: uint
    }
)

;; Map to track licensees
(define-map work-licensees
    { work-id: uint, licensee: principal }
    {
        granted-date: uint,
        expiry-date: (optional uint),
        active: bool
    }
)

;; public functions
;;

;; Register a new performance art work
(define-public (register-work
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (creation-date uint)
    (work-type (string-ascii 64))
    (uri (optional (string-ascii 256))))
    (let
        (
            (new-work-id (+ (var-get work-id-nonce) u1))
            (caller tx-sender)
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len work-type) u0) err-invalid-input)

        ;; Create the work entry
        (map-set performance-works new-work-id
            {
                title: title,
                creator: caller,
                owner: caller,
                description: description,
                creation-date: creation-date,
                registration-date: block-height,
                work-type: work-type,
                uri: uri
            }
        )

        ;; Set ownership
        (map-set work-ownership new-work-id caller)

        ;; Track owner's works
        (map-set owner-works { owner: caller, work-id: new-work-id } true)

        ;; Update owner's work count
        (map-set owner-work-count caller
            (+ (default-to u0 (map-get? owner-work-count caller)) u1))

        ;; Increment nonce
        (var-set work-id-nonce new-work-id)

        (ok new-work-id)
    )
)

;; Transfer ownership of a work
(define-public (transfer-work (work-id uint) (new-owner principal))
    (let
        (
            (work (unwrap! (map-get? performance-works work-id) err-not-found))
            (current-owner (get owner work))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update work ownership
        (map-set performance-works work-id
            (merge work { owner: new-owner })
        )

        ;; Update ownership map
        (map-set work-ownership work-id new-owner)

        ;; Update old owner's records
        (map-delete owner-works { owner: current-owner, work-id: work-id })
        (map-set owner-work-count current-owner
            (- (default-to u1 (map-get? owner-work-count current-owner)) u1))

        ;; Update new owner's records
        (map-set owner-works { owner: new-owner, work-id: work-id } true)
        (map-set owner-work-count new-owner
            (+ (default-to u0 (map-get? owner-work-count new-owner)) u1))

        (ok true)
    )
)

;; Update work metadata (only by owner)
(define-public (update-work-metadata
    (work-id uint)
    (description (string-utf8 1024))
    (uri (optional (string-ascii 256))))
    (let
        (
            (work (unwrap! (map-get? performance-works work-id) err-not-found))
            (current-owner (get owner work))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update metadata
        (map-set performance-works work-id
            (merge work {
                description: description,
                uri: uri
            })
        )

        (ok true)
    )
)

;; Set licensing terms for a work
(define-public (set-license-terms
    (work-id uint)
    (is-licensable bool)
    (license-terms (string-utf8 512))
    (license-fee uint))
    (let
        (
            (work (unwrap! (map-get? performance-works work-id) err-not-found))
            (current-owner (get owner work))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Set license terms
        (map-set work-licenses work-id
            {
                is-licensable: is-licensable,
                license-terms: license-terms,
                license-fee: license-fee
            }
        )

        (ok true)
    )
)

;; Grant a license to perform/use the work
(define-public (grant-license
    (work-id uint)
    (licensee principal)
    (expiry-date (optional uint)))
    (let
        (
            (work (unwrap! (map-get? performance-works work-id) err-not-found))
            (current-owner (get owner work))
            (license-info (unwrap! (map-get? work-licenses work-id) err-not-found))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Verify work is licensable
        (asserts! (get is-licensable license-info) err-unauthorized)

        ;; Grant license
        (map-set work-licensees { work-id: work-id, licensee: licensee }
            {
                granted-date: block-height,
                expiry-date: expiry-date,
                active: true
            }
        )

        (ok true)
    )
)

;; Revoke a license
(define-public (revoke-license (work-id uint) (licensee principal))
    (let
        (
            (work (unwrap! (map-get? performance-works work-id) err-not-found))
            (current-owner (get owner work))
            (license (unwrap! (map-get? work-licensees { work-id: work-id, licensee: licensee }) err-not-found))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Revoke license
        (map-set work-licensees { work-id: work-id, licensee: licensee }
            (merge license { active: false })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get work details
(define-read-only (get-work (work-id uint))
    (ok (map-get? performance-works work-id))
)

;; Get work owner
(define-read-only (get-work-owner (work-id uint))
    (ok (map-get? work-ownership work-id))
)

;; Check if an address owns a specific work
(define-read-only (is-work-owner (work-id uint) (account principal))
    (match (map-get? work-ownership work-id)
        owner (ok (is-eq owner account))
        (ok false)
    )
)

;; Get total works registered by an owner
(define-read-only (get-owner-work-count (owner principal))
    (ok (default-to u0 (map-get? owner-work-count owner)))
)

;; Check if owner has a specific work
(define-read-only (owns-work (owner principal) (work-id uint))
    (ok (default-to false (map-get? owner-works { owner: owner, work-id: work-id })))
)

;; Get license information for a work
(define-read-only (get-license-info (work-id uint))
    (ok (map-get? work-licenses work-id))
)

;; Get licensee information
(define-read-only (get-licensee-info (work-id uint) (licensee principal))
    (ok (map-get? work-licensees { work-id: work-id, licensee: licensee }))
)

;; Check if a licensee has an active license
(define-read-only (has-active-license (work-id uint) (licensee principal))
    (match (map-get? work-licensees { work-id: work-id, licensee: licensee })
        license-data
            (ok (and
                (get active license-data)
                (match (get expiry-date license-data)
                    expiry (< block-height expiry)
                    true
                )
            ))
        (ok false)
    )
)

;; Get current work ID nonce
(define-read-only (get-current-work-id)
    (ok (var-get work-id-nonce))
)

;; private functions
;;

