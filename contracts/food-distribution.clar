;; Food Distribution Contract
;; Coordinates food distribution from local sources to community members with focus on food access equity
;; Manages harvest scheduling, food storage logistics, and fair distribution algorithms based on need and contribution

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-HARVEST-NOT-FOUND (err u101))
(define-constant ERR-STORAGE-NOT-FOUND (err u102))
(define-constant ERR-DISTRIBUTION-NOT-FOUND (err u103))
(define-constant ERR-INSUFFICIENT-INVENTORY (err u104))
(define-constant ERR-INVALID-AMOUNT (err u105))
(define-constant ERR-ALREADY-EXISTS (err u106))
(define-constant ERR-INVALID-STATUS (err u107))

;; Data variables
(define-data-var harvest-id-nonce uint u0)
(define-data-var storage-id-nonce uint u0)
(define-data-var distribution-id-nonce uint u0)
(define-data-var contract-owner principal tx-sender)

;; Data maps
(define-map harvests
  uint
  {
    source: principal,
    food-type: (string-ascii 64),
    quantity: uint,
    harvest-date: uint,
    location: (string-ascii 128),
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map storage-facilities
  uint
  {
    manager: principal,
    name: (string-ascii 64),
    location: (string-ascii 128),
    capacity: uint,
    current-inventory: uint,
    facility-type: (string-ascii 32),
    active: bool
  }
)

(define-map storage-inventory
  { facility-id: uint, food-type: (string-ascii 64) }
  { quantity: uint, last-updated: uint }
)

(define-map distribution-requests
  uint
  {
    requester: principal,
    food-type: (string-ascii 64),
    quantity-requested: uint,
    quantity-fulfilled: uint,
    need-score: uint,
    contribution-score: uint,
    equity-score: uint,
    status: (string-ascii 20),
    requested-at: uint,
    fulfilled-at: (optional uint)
  }
)

(define-map member-contributions
  principal
  { total-contributed: uint, contribution-count: uint }
)

(define-map member-access
  principal
  { total-received: uint, access-count: uint, last-access: uint }
)

;; Read-only functions
(define-read-only (get-harvest (harvest-id uint))
  (map-get? harvests harvest-id)
)

(define-read-only (get-storage-facility (facility-id uint))
  (map-get? storage-facilities facility-id)
)

(define-read-only (get-storage-inventory (facility-id uint) (food-type (string-ascii 64)))
  (map-get? storage-inventory { facility-id: facility-id, food-type: food-type })
)

(define-read-only (get-distribution-request (request-id uint))
  (map-get? distribution-requests request-id)
)

(define-read-only (get-member-contributions (member principal))
  (default-to { total-contributed: u0, contribution-count: u0 }
    (map-get? member-contributions member))
)

(define-read-only (get-member-access (member principal))
  (default-to { total-received: u0, access-count: u0, last-access: u0 }
    (map-get? member-access member))
)

(define-read-only (calculate-equity-score (need-score uint) (contribution-score uint))
  (let
    (
      (weighted-need (* need-score u70))
      (weighted-contribution (* contribution-score u30))
    )
    (/ (+ weighted-need weighted-contribution) u100)
  )
)

;; Public functions
(define-public (register-harvest (food-type (string-ascii 64)) (quantity uint) (location (string-ascii 128)))
  (let
    (
      (new-harvest-id (+ (var-get harvest-id-nonce) u1))
    )
    (asserts! (> quantity u0) ERR-INVALID-AMOUNT)
    (map-set harvests new-harvest-id
      {
        source: tx-sender,
        food-type: food-type,
        quantity: quantity,
        harvest-date: stacks-block-height,
        location: location,
        status: "pending",
        created-at: stacks-block-height
      }
    )
    (var-set harvest-id-nonce new-harvest-id)
    (update-member-contribution tx-sender quantity)
    (ok new-harvest-id)
  )
)

(define-public (register-storage-facility 
  (name (string-ascii 64)) 
  (location (string-ascii 128)) 
  (capacity uint)
  (facility-type (string-ascii 32)))
  (let
    (
      (new-facility-id (+ (var-get storage-id-nonce) u1))
    )
    (asserts! (> capacity u0) ERR-INVALID-AMOUNT)
    (map-set storage-facilities new-facility-id
      {
        manager: tx-sender,
        name: name,
        location: location,
        capacity: capacity,
        current-inventory: u0,
        facility-type: facility-type,
        active: true
      }
    )
    (var-set storage-id-nonce new-facility-id)
    (ok new-facility-id)
  )
)

(define-public (add-to-storage (facility-id uint) (food-type (string-ascii 64)) (quantity uint))
  (let
    (
      (facility (unwrap! (map-get? storage-facilities facility-id) ERR-STORAGE-NOT-FOUND))
      (current-inv (default-to { quantity: u0, last-updated: u0 }
        (map-get? storage-inventory { facility-id: facility-id, food-type: food-type })))
      (new-quantity (+ (get quantity current-inv) quantity))
      (new-total-inventory (+ (get current-inventory facility) quantity))
    )
    (asserts! (is-eq (get manager facility) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get active facility) ERR-INVALID-STATUS)
    (asserts! (<= new-total-inventory (get capacity facility)) ERR-INVALID-AMOUNT)
    (map-set storage-inventory
      { facility-id: facility-id, food-type: food-type }
      { quantity: new-quantity, last-updated: stacks-block-height }
    )
    (map-set storage-facilities facility-id
      (merge facility { current-inventory: new-total-inventory })
    )
    (ok new-quantity)
  )
)

(define-public (submit-distribution-request 
  (food-type (string-ascii 64)) 
  (quantity-requested uint)
  (need-score uint))
  (let
    (
      (new-request-id (+ (var-get distribution-id-nonce) u1))
      (contributions (get-member-contributions tx-sender))
      (contribution-score (get contribution-count contributions))
      (equity-score (calculate-equity-score need-score contribution-score))
    )
    (asserts! (> quantity-requested u0) ERR-INVALID-AMOUNT)
    (asserts! (<= need-score u100) ERR-INVALID-AMOUNT)
    (map-set distribution-requests new-request-id
      {
        requester: tx-sender,
        food-type: food-type,
        quantity-requested: quantity-requested,
        quantity-fulfilled: u0,
        need-score: need-score,
        contribution-score: contribution-score,
        equity-score: equity-score,
        status: "pending",
        requested-at: stacks-block-height,
        fulfilled-at: none
      }
    )
    (var-set distribution-id-nonce new-request-id)
    (ok new-request-id)
  )
)

(define-public (fulfill-distribution 
  (request-id uint) 
  (facility-id uint) 
  (quantity uint))
  (let
    (
      (request (unwrap! (map-get? distribution-requests request-id) ERR-DISTRIBUTION-NOT-FOUND))
      (facility (unwrap! (map-get? storage-facilities facility-id) ERR-STORAGE-NOT-FOUND))
      (inventory (unwrap! (map-get? storage-inventory 
        { facility-id: facility-id, food-type: (get food-type request) })
        ERR-INSUFFICIENT-INVENTORY))
      (new-quantity (- (get quantity inventory) quantity))
      (new-fulfilled (+ (get quantity-fulfilled request) quantity))
    )
    (asserts! (is-eq (get manager facility) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status request) "pending") ERR-INVALID-STATUS)
    (asserts! (>= (get quantity inventory) quantity) ERR-INSUFFICIENT-INVENTORY)
    (map-set storage-inventory
      { facility-id: facility-id, food-type: (get food-type request) }
      { quantity: new-quantity, last-updated: stacks-block-height }
    )
    (map-set storage-facilities facility-id
      (merge facility { current-inventory: (- (get current-inventory facility) quantity) })
    )
    (map-set distribution-requests request-id
      (merge request 
        { 
          quantity-fulfilled: new-fulfilled,
          status: (if (>= new-fulfilled (get quantity-requested request)) "fulfilled" "partial"),
          fulfilled-at: (some stacks-block-height)
        }
      )
    )
    (update-member-access (get requester request) quantity)
    (ok true)
  )
)

;; Private functions
(define-private (update-member-contribution (member principal) (amount uint))
  (let
    (
      (current (get-member-contributions member))
    )
    (map-set member-contributions member
      {
        total-contributed: (+ (get total-contributed current) amount),
        contribution-count: (+ (get contribution-count current) u1)
      }
    )
  )
)

(define-private (update-member-access (member principal) (amount uint))
  (let
    (
      (current (get-member-access member))
    )
    (map-set member-access member
      {
        total-received: (+ (get total-received current) amount),
        access-count: (+ (get access-count current) u1),
        last-access: stacks-block-height
      }
    )
  )
)

;; title: food-distribution
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

