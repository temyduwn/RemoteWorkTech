
;; title: RemoteWorkTech
;; version: 1.0.0
;; summary: A synthetic assets smart contract for tracking remote work technology and virtual collaboration tools
;; description: This contract manages synthetic assets representing various remote work technologies,
;;              allowing users to mint, trade, and track the performance of virtual collaboration tools.

;; traits
;;

;; token definitions
(define-fungible-token rwt-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-ASSET-NOT-FOUND (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u105))

;; data vars
(define-data-var contract-owner principal CONTRACT-OWNER)
(define-data-var total-assets uint u0)
(define-data-var total-supply uint u0)

;; data maps
(define-map synthetic-assets
  { asset-id: uint }
  {
    name: (string-ascii 50),
    symbol: (string-ascii 10),
    price: uint,
    category: (string-ascii 30),
    total-minted: uint,
    is-active: bool
  }
)

(define-map user-balances
  { user: principal, asset-id: uint }
  { balance: uint }
)

(define-map asset-performance
  { asset-id: uint, timestamp: uint }
  { price: uint, volume: uint }
)

;; public functions

;; Create a new synthetic asset
(define-public (create-asset (name (string-ascii 50)) (symbol (string-ascii 10)) (initial-price uint) (category (string-ascii 30)))
  (let
    (
      (asset-id (+ (var-get total-assets) u1))
    )
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-OWNER-ONLY)
    (asserts! (> initial-price u0) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? synthetic-assets { asset-id: asset-id })) ERR-ASSET-ALREADY-EXISTS)

    (map-set synthetic-assets
      { asset-id: asset-id }
      {
        name: name,
        symbol: symbol,
        price: initial-price,
        category: category,
        total-minted: u0,
        is-active: true
      }
    )
    (var-set total-assets asset-id)
    (ok asset-id)
  )
)

;; Mint synthetic asset tokens
(define-public (mint-asset (asset-id uint) (amount uint) (recipient principal))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (current-balance (default-to u0 (get balance (map-get? user-balances { user: recipient, asset-id: asset-id }))))
    )
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-OWNER-ONLY)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (get is-active asset-data) ERR-ASSET-NOT-FOUND)

    ;; Update user balance
    (map-set user-balances
      { user: recipient, asset-id: asset-id }
      { balance: (+ current-balance amount) }
    )

    ;; Update asset total minted
    (map-set synthetic-assets
      { asset-id: asset-id }
      (merge asset-data { total-minted: (+ (get total-minted asset-data) amount) })
    )

    ;; Mint RWT tokens as reward
    (try! (ft-mint? rwt-token amount recipient))
    (var-set total-supply (+ (var-get total-supply) amount))

    (ok true)
  )
)

;; Transfer synthetic asset tokens between users
(define-public (transfer-asset (asset-id uint) (amount uint) (sender principal) (recipient principal))
  (let
    (
      (sender-balance (default-to u0 (get balance (map-get? user-balances { user: sender, asset-id: asset-id }))))
      (recipient-balance (default-to u0 (get balance (map-get? user-balances { user: recipient, asset-id: asset-id }))))
    )
    (asserts! (is-eq tx-sender sender) ERR-NOT-TOKEN-OWNER)
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    ;; Update sender balance
    (map-set user-balances
      { user: sender, asset-id: asset-id }
      { balance: (- sender-balance amount) }
    )

    ;; Update recipient balance
    (map-set user-balances
      { user: recipient, asset-id: asset-id }
      { balance: (+ recipient-balance amount) }
    )

    (ok true)
  )
)

;; Update asset price (only owner)
(define-public (update-asset-price (asset-id uint) (new-price uint))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-OWNER-ONLY)
    (asserts! (> new-price u0) ERR-INVALID-AMOUNT)

    ;; Record performance data
    (map-set asset-performance
      { asset-id: asset-id, timestamp: block-height }
      { price: new-price, volume: (get total-minted asset-data) }
    )

    ;; Update asset price
    (map-set synthetic-assets
      { asset-id: asset-id }
      (merge asset-data { price: new-price })
    )

    (ok true)
  )
)

;; Toggle asset active status
(define-public (toggle-asset-status (asset-id uint))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-OWNER-ONLY)

    (map-set synthetic-assets
      { asset-id: asset-id }
      (merge asset-data { is-active: (not (get is-active asset-data)) })
    )

    (ok true)
  )
)

;; read only functions

;; Get asset information
(define-read-only (get-asset (asset-id uint))
  (map-get? synthetic-assets { asset-id: asset-id })
)

;; Get user balance for specific asset
(define-read-only (get-user-balance (user principal) (asset-id uint))
  (default-to u0 (get balance (map-get? user-balances { user: user, asset-id: asset-id })))
)

;; Get total assets count
(define-read-only (get-total-assets)
  (var-get total-assets)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Get asset performance data
(define-read-only (get-asset-performance (asset-id uint) (timestamp uint))
  (map-get? asset-performance { asset-id: asset-id, timestamp: timestamp })
)

;; Get RWT token balance
(define-read-only (get-rwt-balance (user principal))
  (ft-get-balance rwt-token user)
)

;; Get total RWT token supply
(define-read-only (get-total-rwt-supply)
  (ft-get-supply rwt-token)
)

;; private functions

;; Initialize default remote work tech assets
(define-private (initialize-default-assets)
  (begin
    (try! (create-asset "Zoom Video Conferencing" "ZOOM" u1000000 "Video Conferencing"))
    (try! (create-asset "Slack Communication" "SLACK" u800000 "Team Communication"))
    (try! (create-asset "Microsoft Teams" "TEAMS" u950000 "Collaboration Suite"))
    (try! (create-asset "Asana Project Management" "ASANA" u600000 "Project Management"))
    (try! (create-asset "Notion Workspace" "NOTION" u700000 "Knowledge Management"))
    (ok true)
  )
)

;; Initialize the contract (called once at deployment)
(begin
  (try! (initialize-default-assets))
)
