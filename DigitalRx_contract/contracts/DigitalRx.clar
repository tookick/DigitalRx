;; title: DigitalRx
;; version: 1.0.0
;; summary: Digital therapeutics tracker for prescription apps, software-as-medicine, and FDA-cleared treatment platforms
;; description: A smart contract to manage and track digital therapeutic applications, their FDA clearance status, prescriptions, and patient treatments

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-approved (err u105))

;; data vars
(define-data-var therapeutic-counter uint u0)
(define-data-var prescription-counter uint u0)
(define-data-var treatment-counter uint u0)

;; data maps

;; Digital Therapeutic Applications Registry
(define-map digital-therapeutics
    { therapeutic-id: uint }
    {
        name: (string-ascii 100),
        developer: principal,
        category: (string-ascii 50),
        fda-cleared: bool,
        fda-clearance-number: (optional (string-ascii 50)),
        approved-conditions: (list 10 (string-ascii 100)),
        status: (string-ascii 20),
        registered-at: uint,
        updated-at: uint
    }
)

;; Prescriptions issued by healthcare providers
(define-map prescriptions
    { prescription-id: uint }
    {
        therapeutic-id: uint,
        patient: principal,
        prescriber: principal,
        prescribed-at: uint,
        duration-days: uint,
        notes: (string-ascii 200),
        active: bool
    }
)

;; Patient treatment records
(define-map treatment-records
    { treatment-id: uint }
    {
        prescription-id: uint,
        patient: principal,
        started-at: uint,
        completed-at: (optional uint),
        compliance-score: uint,
        status: (string-ascii 20)
    }
)

;; Healthcare provider authorization
(define-map authorized-providers
    { provider: principal }
    { authorized: bool, specialty: (string-ascii 50), licensed-at: uint }
)

;; Patient consent for data tracking
(define-map patient-consent
    { patient: principal }
    { consent-given: bool, consent-date: uint }
)

;; public functions

;; Register a new digital therapeutic application
(define-public (register-therapeutic
    (name (string-ascii 100))
    (category (string-ascii 50))
    (fda-cleared bool)
    (fda-clearance-number (optional (string-ascii 50)))
    (approved-conditions (list 10 (string-ascii 100))))
    (let
        (
            (therapeutic-id (+ (var-get therapeutic-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set digital-therapeutics
            { therapeutic-id: therapeutic-id }
            {
                name: name,
                developer: tx-sender,
                category: category,
                fda-cleared: fda-cleared,
                fda-clearance-number: fda-clearance-number,
                approved-conditions: approved-conditions,
                status: "active",
                registered-at: stacks-block-height,
                updated-at: stacks-block-height
            }
        )

        (var-set therapeutic-counter therapeutic-id)
        (ok therapeutic-id)
    )
)

;; Update therapeutic status (active, suspended, withdrawn)
(define-public (update-therapeutic-status (therapeutic-id uint) (new-status (string-ascii 20)))
    (let
        (
            (therapeutic (unwrap! (map-get? digital-therapeutics { therapeutic-id: therapeutic-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set digital-therapeutics
            { therapeutic-id: therapeutic-id }
            (merge therapeutic { status: new-status, updated-at: stacks-block-height })
        )
        (ok true)
    )
)

;; Authorize a healthcare provider
(define-public (authorize-provider (provider principal) (specialty (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set authorized-providers
            { provider: provider }
            { authorized: true, specialty: specialty, licensed-at: stacks-block-height }
        )
        (ok true)
    )
)

;; Revoke provider authorization
(define-public (revoke-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set authorized-providers
            { provider: provider }
            { authorized: false, specialty: "", licensed-at: u0 }
        )
        (ok true)
    )
)

;; Issue a prescription for a digital therapeutic
(define-public (prescribe-therapeutic
    (therapeutic-id uint)
    (patient principal)
    (duration-days uint)
    (notes (string-ascii 200)))
    (let
        (
            (prescription-id (+ (var-get prescription-counter) u1))
            (therapeutic (unwrap! (map-get? digital-therapeutics { therapeutic-id: therapeutic-id }) err-not-found))
            (provider-auth (unwrap! (map-get? authorized-providers { provider: tx-sender }) err-unauthorized))
        )
        (asserts! (get authorized provider-auth) err-unauthorized)
        (asserts! (get fda-cleared therapeutic) err-not-approved)
        (asserts! (is-eq (get status therapeutic) "active") err-invalid-status)

        (map-set prescriptions
            { prescription-id: prescription-id }
            {
                therapeutic-id: therapeutic-id,
                patient: patient,
                prescriber: tx-sender,
                prescribed-at: stacks-block-height,
                duration-days: duration-days,
                notes: notes,
                active: true
            }
        )

        (var-set prescription-counter prescription-id)
        (ok prescription-id)
    )
)

;; Patient gives consent for treatment tracking
(define-public (give-consent)
    (begin
        (map-set patient-consent
            { patient: tx-sender }
            { consent-given: true, consent-date: stacks-block-height }
        )
        (ok true)
    )
)

;; Patient revokes consent
(define-public (revoke-consent)
    (begin
        (map-set patient-consent
            { patient: tx-sender }
            { consent-given: false, consent-date: stacks-block-height }
        )
        (ok true)
    )
)

;; Start a treatment based on prescription
(define-public (start-treatment (prescription-id uint))
    (let
        (
            (treatment-id (+ (var-get treatment-counter) u1))
            (prescription (unwrap! (map-get? prescriptions { prescription-id: prescription-id }) err-not-found))
            (consent (unwrap! (map-get? patient-consent { patient: tx-sender }) err-unauthorized))
        )
        (asserts! (is-eq tx-sender (get patient prescription)) err-unauthorized)
        (asserts! (get consent-given consent) err-unauthorized)
        (asserts! (get active prescription) err-invalid-status)

        (map-set treatment-records
            { treatment-id: treatment-id }
            {
                prescription-id: prescription-id,
                patient: tx-sender,
                started-at: stacks-block-height,
                completed-at: none,
                compliance-score: u0,
                status: "active"
            }
        )

        (var-set treatment-counter treatment-id)
        (ok treatment-id)
    )
)

;; Update treatment compliance score
(define-public (update-compliance (treatment-id uint) (compliance-score uint))
    (let
        (
            (treatment (unwrap! (map-get? treatment-records { treatment-id: treatment-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patient treatment)) err-unauthorized)
        (asserts! (<= compliance-score u100) err-invalid-status)

        (map-set treatment-records
            { treatment-id: treatment-id }
            (merge treatment { compliance-score: compliance-score })
        )
        (ok true)
    )
)

;; Complete a treatment
(define-public (complete-treatment (treatment-id uint))
    (let
        (
            (treatment (unwrap! (map-get? treatment-records { treatment-id: treatment-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get patient treatment)) err-unauthorized)

        (map-set treatment-records
            { treatment-id: treatment-id }
            (merge treatment {
                completed-at: (some stacks-block-height),
                status: "completed"
            })
        )
        (ok true)
    )
)

;; Cancel a prescription (by prescriber only)
(define-public (cancel-prescription (prescription-id uint))
    (let
        (
            (prescription (unwrap! (map-get? prescriptions { prescription-id: prescription-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get prescriber prescription)) err-unauthorized)

        (map-set prescriptions
            { prescription-id: prescription-id }
            (merge prescription { active: false })
        )
        (ok true)
    )
)

;; read only functions

;; Get therapeutic details
(define-read-only (get-therapeutic (therapeutic-id uint))
    (map-get? digital-therapeutics { therapeutic-id: therapeutic-id })
)

;; Get prescription details
(define-read-only (get-prescription (prescription-id uint))
    (map-get? prescriptions { prescription-id: prescription-id })
)

;; Get treatment record
(define-read-only (get-treatment (treatment-id uint))
    (map-get? treatment-records { treatment-id: treatment-id })
)

;; Check if provider is authorized
(define-read-only (is-provider-authorized (provider principal))
    (match (map-get? authorized-providers { provider: provider })
        provider-data (get authorized provider-data)
        false
    )
)

;; Check patient consent status
(define-read-only (has-patient-consent (patient principal))
    (match (map-get? patient-consent { patient: patient })
        consent-data (get consent-given consent-data)
        false
    )
)

;; Get total therapeutics registered
(define-read-only (get-therapeutic-count)
    (ok (var-get therapeutic-counter))
)

;; Get total prescriptions issued
(define-read-only (get-prescription-count)
    (ok (var-get prescription-counter))
)

;; Get total treatments tracked
(define-read-only (get-treatment-count)
    (ok (var-get treatment-counter))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)
