;; Virtual Parcels - Land Development Smart Contract
;; A comprehensive system for buying, selling, and developing virtual land parcels

;; Define constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-FUNDS (err u102))
(define-constant ERR-UNAUTHORIZED (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-PRICE (err u105))
(define-constant ERR-NOT-FOR-SALE (err u106))
(define-constant ERR-CANNOT-BUY-OWN-PARCEL (err u107))
(define-constant ERR-INVALID-INFRASTRUCTURE (err u108))
(define-constant ERR-INFRASTRUCTURE-LIMIT (err u109))
(define-constant ERR-INVALID-DEVELOPMENT (err u110))
(define-constant ERR-INVALID-FEE (err u111))

;; Data variables
(define-data-var next-parcel-id uint u1)
(define-data-var target-parcel-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5%

;; Infrastructure types
(define-constant INFRASTRUCTURE-ROAD u1)
(define-constant INFRASTRUCTURE-WATER u2)
(define-constant INFRASTRUCTURE-ELECTRICITY u3)
(define-constant INFRASTRUCTURE-INTERNET u4)
(define-constant INFRASTRUCTURE-PARK u5)

;; Development levels
(define-constant DEVELOPMENT-EMPTY u0)
(define-constant DEVELOPMENT-BASIC u1)
(define-constant DEVELOPMENT-INTERMEDIATE u2)
(define-constant DEVELOPMENT-ADVANCED u3)

;; Define maps
(define-map parcels
    uint
    {
        owner: principal,
        x-coordinate: int,
        y-coordinate: int,
        size: uint,
        price: uint,
        for-sale: bool,
        development-level: uint,
        infrastructure: (list 10 uint),
        created-at: uint,
        last-updated: uint
    }
)

(define-map parcel-coordinates
    {x: int, y: int}
    uint
)

(define-map user-parcels
    principal
    (list 100 uint)
)

(define-map infrastructure-costs
    uint
    uint
)

;; Initialize infrastructure costs
(map-set infrastructure-costs INFRASTRUCTURE-ROAD u1000)
(map-set infrastructure-costs INFRASTRUCTURE-WATER u1500)
(map-set infrastructure-costs INFRASTRUCTURE-ELECTRICITY u2000)
(map-set infrastructure-costs INFRASTRUCTURE-INTERNET u800)
(map-set infrastructure-costs INFRASTRUCTURE-PARK u3000)

;; Read-only functions

(define-read-only (get-parcel (parcel-id uint))
    (map-get? parcels parcel-id)
)

(define-read-only (get-parcel-by-coordinates (x int) (y int))
    (match (map-get? parcel-coordinates {x: x, y: y})
        parcel-id (get-parcel parcel-id)
        none
    )
)

(define-read-only (get-user-parcels (user principal))
    (default-to (list) (map-get? user-parcels user))
)

(define-read-only (get-parcel-count)
    (- (var-get next-parcel-id) u1)
)

(define-read-only (get-infrastructure-cost (infrastructure-type uint))
    (default-to u0 (map-get? infrastructure-costs infrastructure-type))
)

(define-read-only (calculate-development-cost (development-level uint))
    (if (is-eq development-level DEVELOPMENT-BASIC)
        u5000
        (if (is-eq development-level DEVELOPMENT-INTERMEDIATE)
            u15000
            (if (is-eq development-level DEVELOPMENT-ADVANCED)
                u35000
                u0
            )
        )
    )
)

(define-read-only (is-parcel-owner (parcel-id uint) (user principal))
    (match (get-parcel parcel-id)
        parcel-data (is-eq (get owner parcel-data) user)
        false
    )
)

;; Private functions

(define-private (add-parcel-to-user (user principal) (parcel-id uint))
    (let ((current-parcels (get-user-parcels user)))
        (begin
            (map-set user-parcels user (unwrap! (as-max-len? (append current-parcels parcel-id) u100) (err u999)))
            (ok true)
        )
    )
)

(define-private (remove-parcel-from-user (user principal) (parcel-id uint))
    (let ((current-parcels (get-user-parcels user)))
        (begin
            (var-set target-parcel-id parcel-id)
            (map-set user-parcels user (filter not-target-parcel current-parcels))
            (ok true)
        )
    )
)

(define-private (not-target-parcel (id uint))
    (not (is-eq id (var-get target-parcel-id)))
)

;; Public functions

;; Create a new parcel
(define-public (create-parcel (x int) (y int) (size uint) (initial-price uint))
    (let (
        (parcel-id (var-get next-parcel-id))
    )
        ;; Check if coordinates are already taken
        (asserts! (is-none (map-get? parcel-coordinates {x: x, y: y})) ERR-ALREADY-EXISTS)
        
        ;; Check valid price
        (asserts! (> initial-price u0) ERR-INVALID-PRICE)
        
        ;; Create the parcel
        (map-set parcels parcel-id {
            owner: tx-sender,
            x-coordinate: x,
            y-coordinate: y,
            size: size,
            price: initial-price,
            for-sale: false,
            development-level: DEVELOPMENT-EMPTY,
            infrastructure: (list),
            created-at: stacks-block-height,
            last-updated: stacks-block-height
        })
        
        ;; Map coordinates to parcel ID
        (map-set parcel-coordinates {x: x, y: y} parcel-id)
        
        ;; Add to user's parcels
        (try! (add-parcel-to-user tx-sender parcel-id))
        
        ;; Increment next parcel ID
        (var-set next-parcel-id (+ parcel-id u1))
        
        (ok parcel-id)
    )
)

;; Set parcel for sale
(define-public (list-parcel-for-sale (parcel-id uint) (price uint))
    (let ((parcel-data (unwrap! (get-parcel parcel-id) ERR-NOT-FOUND)))
        ;; Check ownership
        (asserts! (is-eq (get owner parcel-data) tx-sender) ERR-UNAUTHORIZED)
        
        ;; Check valid price
        (asserts! (> price u0) ERR-INVALID-PRICE)
        
        ;; Update parcel
        (map-set parcels parcel-id (merge parcel-data {
            price: price,
            for-sale: true,
            last-updated: stacks-block-height
        }))
        
        (ok true)
    )
)

;; Remove parcel from sale
(define-public (remove-from-sale (parcel-id uint))
    (let ((parcel-data (unwrap! (get-parcel parcel-id) ERR-NOT-FOUND)))
        ;; Check ownership
        (asserts! (is-eq (get owner parcel-data) tx-sender) ERR-UNAUTHORIZED)
        
        ;; Update parcel
        (map-set parcels parcel-id (merge parcel-data {
            for-sale: false,
            last-updated: stacks-block-height
        }))
        
        (ok true)
    )
)

;; Buy a parcel
(define-public (buy-parcel (parcel-id uint))
    (let (
        (parcel-data (unwrap! (get-parcel parcel-id) ERR-NOT-FOUND))
        (parcel-price (get price parcel-data))
        (current-owner (get owner parcel-data))
        (platform-fee (/ (* parcel-price (var-get platform-fee-percentage)) u10000))
        (seller-amount (- parcel-price platform-fee))
    )
        ;; Check if parcel is for sale
        (asserts! (get for-sale parcel-data) ERR-NOT-FOR-SALE)
        
        ;; Check buyer is not the owner
        (asserts! (not (is-eq tx-sender current-owner)) ERR-CANNOT-BUY-OWN-PARCEL)
        
        ;; Transfer STX to seller
        (try! (stx-transfer? seller-amount tx-sender current-owner))
        
        ;; Transfer platform fee to contract owner
        (try! (stx-transfer? platform-fee tx-sender CONTRACT-OWNER))
        
        ;; Update parcel ownership
        (map-set parcels parcel-id (merge parcel-data {
            owner: tx-sender,
            for-sale: false,
            last-updated: stacks-block-height
        }))
        
        ;; Update user parcel lists
        (unwrap! (remove-parcel-from-user current-owner parcel-id) (err u999))
        (try! (add-parcel-to-user tx-sender parcel-id))
        
        (ok true)
    )
)

;; Add infrastructure to parcel
(define-public (add-infrastructure (parcel-id uint) (infrastructure-type uint))
    (let (
        (parcel-data (unwrap! (get-parcel parcel-id) ERR-NOT-FOUND))
        (infrastructure-cost (get-infrastructure-cost infrastructure-type))
        (current-infrastructure (get infrastructure parcel-data))
    )
        ;; Check ownership
        (asserts! (is-eq (get owner parcel-data) tx-sender) ERR-UNAUTHORIZED)
        
        ;; Check if infrastructure type is valid
        (asserts! (and (>= infrastructure-type u1) (<= infrastructure-type u5)) ERR-INVALID-INFRASTRUCTURE)
        
        ;; Pay for infrastructure
        (try! (stx-transfer? infrastructure-cost tx-sender CONTRACT-OWNER))
        
        ;; Add infrastructure to list
        (let ((updated-infrastructure (unwrap! (as-max-len? (append current-infrastructure infrastructure-type) u10) ERR-INFRASTRUCTURE-LIMIT)))
            (map-set parcels parcel-id (merge parcel-data {
                infrastructure: updated-infrastructure,
                last-updated: stacks-block-height
            }))
        )
        
        (ok true)
    )
)

;; Develop parcel
(define-public (develop-parcel (parcel-id uint) (new-development-level uint))
    (let (
        (parcel-data (unwrap! (get-parcel parcel-id) ERR-NOT-FOUND))
        (current-level (get development-level parcel-data))
        (development-cost (calculate-development-cost new-development-level))
    )
        ;; Check ownership
        (asserts! (is-eq (get owner parcel-data) tx-sender) ERR-UNAUTHORIZED)
        
        ;; Check valid development level
        (asserts! (and (<= new-development-level DEVELOPMENT-ADVANCED) (> new-development-level current-level)) ERR-INVALID-DEVELOPMENT)
        
        ;; Pay development cost
        (try! (stx-transfer? development-cost tx-sender CONTRACT-OWNER))
        
        ;; Update development level
        (map-set parcels parcel-id (merge parcel-data {
            development-level: new-development-level,
            last-updated: stacks-block-height
        }))
        
        (ok true)
    )
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (<= new-fee u1000) ERR-INVALID-FEE) ;; Max 10%
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; Admin function to update infrastructure costs
(define-public (set-infrastructure-cost (infrastructure-type uint) (new-cost uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (and (>= infrastructure-type u1) (<= infrastructure-type u5)) ERR-INVALID-INFRASTRUCTURE)
        (map-set infrastructure-costs infrastructure-type new-cost)
        (ok true)
    )
)