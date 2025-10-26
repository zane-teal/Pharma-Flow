;; PharmaFlow - Pharmaceutical Invoice Token Trading
;; Distributors tokenize invoices and trade them to manage hospital payment terms

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invoice-not-found (err u102))
(define-constant err-invoice-already-exists (err u103))
(define-constant err-invoice-expired (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-already-paid (err u106))
(define-constant err-not-holder (err u107))
(define-constant err-invalid-amount (err u108))

;; Data Variables
(define-data-var invoice-nonce uint u0)

;; Data Maps
(define-map invoices
    uint
    {
        distributor: principal,
        hospital: principal,
        amount: uint,
        issue-date: uint,
        due-date: uint,
        current-holder: principal,
        is-paid: bool,
        description: (string-ascii 256)
    }
)

(define-map distributor-invoices principal (list 100 uint))
(define-map hospital-invoices principal (list 100 uint))
(define-map holder-invoices principal (list 100 uint))

;; Read-only functions

(define-read-only (get-invoice (invoice-id uint))
    (map-get? invoices invoice-id)
)

(define-read-only (get-distributor-invoices (distributor principal))
    (default-to (list) (map-get? distributor-invoices distributor))
)

(define-read-only (get-hospital-invoices (hospital principal))
    (default-to (list) (map-get? hospital-invoices hospital))
)

(define-read-only (get-holder-invoices (holder principal))
    (default-to (list) (map-get? holder-invoices holder))
)

(define-read-only (get-invoice-nonce)
    (var-get invoice-nonce)
)

(define-read-only (is-invoice-expired (invoice-id uint))
    (match (map-get? invoices invoice-id)
        invoice (> stacks-block-height (get due-date invoice))
        false
    )
)

;; Private functions

(define-private (add-to-list (item uint) (item-list (list 100 uint)))
    (unwrap-panic (as-max-len? (append item-list item) u100))
)

(define-private (remove-from-list (item uint) (item-list (list 100 uint)))
    (filter is-not-item item-list)
)

(define-private (is-not-item (list-item uint))
    (not (is-eq list-item (var-get invoice-nonce)))
)

;; Public functions

;; Create a new invoice token
(define-public (create-invoice 
    (hospital principal) 
    (amount uint) 
    (due-blocks uint)
    (description (string-ascii 256)))
    (let
        (
            (invoice-id (var-get invoice-nonce))
            (distributor tx-sender)
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (> due-blocks u0) err-invalid-amount)
        
        ;; Create invoice
        (map-set invoices invoice-id {
            distributor: distributor,
            hospital: hospital,
            amount: amount,
            issue-date: stacks-block-height,
            due-date: (+ stacks-block-height due-blocks),
            current-holder: distributor,
            is-paid: false,
            description: description
        })
        
        ;; Update tracking maps
        (map-set distributor-invoices 
            distributor 
            (add-to-list invoice-id (get-distributor-invoices distributor))
        )
        
        (map-set hospital-invoices 
            hospital 
            (add-to-list invoice-id (get-hospital-invoices hospital))
        )
        
        (map-set holder-invoices 
            distributor 
            (add-to-list invoice-id (get-holder-invoices distributor))
        )
        
        ;; Increment nonce
        (var-set invoice-nonce (+ invoice-id u1))
        
        (ok invoice-id)
    )
)

;; Transfer invoice token to another party
(define-public (transfer-invoice (invoice-id uint) (new-holder principal) (price uint))
    (let
        (
            (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
            (current-holder (get current-holder invoice))
        )
        (asserts! (is-eq tx-sender current-holder) err-not-holder)
        (asserts! (not (get is-paid invoice)) err-already-paid)
        (asserts! (not (is-invoice-expired invoice-id)) err-invoice-expired)
        
        ;; Transfer payment from new holder to current holder
        (try! (stx-transfer? price new-holder current-holder))
        
        ;; Update invoice holder
        (map-set invoices invoice-id (merge invoice {current-holder: new-holder}))
        
        ;; Update holder tracking
        (map-set holder-invoices 
            current-holder 
            (filter is-not-current-invoice (get-holder-invoices current-holder))
        )
        
        (map-set holder-invoices 
            new-holder 
            (add-to-list invoice-id (get-holder-invoices new-holder))
        )
        
        (ok true)
    )
)

(define-private (is-not-current-invoice (list-item uint))
    (not (is-eq list-item (var-get invoice-nonce)))
)

;; Hospital pays the invoice
(define-public (pay-invoice (invoice-id uint))
    (let
        (
            (invoice (unwrap! (map-get? invoices invoice-id) err-invoice-not-found))
            (hospital (get hospital invoice))
            (current-holder (get current-holder invoice))
            (amount (get amount invoice))
        )
        (asserts! (is-eq tx-sender hospital) err-not-authorized)
        (asserts! (not (get is-paid invoice)) err-already-paid)
        
        ;; Transfer payment from hospital to current holder
        (try! (stx-transfer? amount hospital current-holder))
        
        ;; Mark invoice as paid
        (map-set invoices invoice-id (merge invoice {is-paid: true}))
        
        (ok true)
    )
)

;; Get invoice status
(define-read-only (get-invoice-status (invoice-id uint))
    (match (map-get? invoices invoice-id)
        invoice (ok {
            is-paid: (get is-paid invoice),
            is-expired: (is-invoice-expired invoice-id),
            current-holder: (get current-holder invoice),
            amount: (get amount invoice)
        })
        err-invoice-not-found
    )
)

;; Calculate invoice value with time discount (simplified)
(define-read-only (calculate-discounted-value (invoice-id uint) (discount-rate uint))
    (match (map-get? invoices invoice-id)
        invoice 
            (let
                (
                    (blocks-remaining (- (get due-date invoice) stacks-block-height))
                    (amount (get amount invoice))
                    (discount (/ (* amount discount-rate blocks-remaining) u100000))
                )
                (ok (- amount discount))
            )
        err-invoice-not-found
    )
)