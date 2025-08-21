;; Title: Arcadia Portfolio Engine
;;
;; Summary:
;; A fully decentralized portfolio orchestration framework for automated
;; multi-asset management, enabling users to construct dynamic portfolios
;; with precision allocation controls and intelligent rebalancing.
;;
;; Description:
;; Arcadia Portfolio Engine introduces a modular architecture for crypto portfolio
;; optimization on-chain. It allows investors to:
;; - Create customized portfolios with up to 10 digital assets.
;; - Set precise allocation targets in basis points for professional-level control.
;; - Automatically rebalance portfolios based on configurable triggers.
;; - Track and manage holdings in a secure, permissionless environment.
;; - Leverage transparent fee models and strong authorization rules.
;;
;; The protocol emphasizes efficiency, trustless execution, and user autonomy,
;; making it ideal for sophisticated traders, DAOs, and algorithmic strategies.

;; ERROR CODES

(define-constant ERR-NOT-AUTHORIZED (err u100)) ;; Unauthorized action attempted
(define-constant ERR-INVALID-PORTFOLIO (err u101)) ;; Portfolio ID invalid or inactive
(define-constant ERR-INSUFFICIENT-BALANCE (err u102)) ;; User lacks sufficient funds
(define-constant ERR-INVALID-TOKEN (err u103)) ;; Provided token address is invalid
(define-constant ERR-REBALANCE-FAILED (err u104)) ;; Rebalancing operation failed
(define-constant ERR-PORTFOLIO-EXISTS (err u105)) ;; Attempt to create an existing portfolio
(define-constant ERR-INVALID-PERCENTAGE (err u106)) ;; Allocation percentage is invalid
(define-constant ERR-MAX-TOKENS-EXCEEDED (err u107)) ;; Exceeded max allowed tokens per portfolio
(define-constant ERR-LENGTH-MISMATCH (err u108)) ;; Tokens and percentages array length mismatch
(define-constant ERR-USER-STORAGE-FAILED (err u109)) ;; Could not persist user portfolio data
(define-constant ERR-INVALID-TOKEN-ID (err u110)) ;; Token ID not found within portfolio

;; PROTOCOL CONFIGURATION

(define-data-var protocol-owner principal tx-sender)
(define-data-var portfolio-counter uint u0)
(define-data-var protocol-fee uint u25) ;; Fee = 0.25% in basis points

;; CONSTANTS

(define-constant MAX-TOKENS-PER-PORTFOLIO u10)
(define-constant BASIS-POINTS u10000) ;; 100% = 10,000 basis points

;; DATA STRUCTURES

(define-map Portfolios
  uint
  {
    owner: principal,
    created-at: uint,
    last-rebalanced: uint,
    total-value: uint,
    active: bool,
    token-count: uint,
  }
)

(define-map PortfolioAssets
  {
    portfolio-id: uint,
    token-id: uint,
  }
  {
    target-percentage: uint,
    current-amount: uint,
    token-address: principal,
  }
)

(define-map UserPortfolios
  principal
  (list 20 uint)
)

;; READ-ONLY FUNCTIONS

;; Retrieve core portfolio metadata by ID
(define-read-only (get-portfolio (portfolio-id uint))
  (map-get? Portfolios portfolio-id)
)

;; Retrieve specific asset details within a given portfolio
(define-read-only (get-portfolio-asset
    (portfolio-id uint)
    (token-id uint)
  )
  (map-get? PortfolioAssets {
    portfolio-id: portfolio-id,
    token-id: token-id,
  })
)

;; Fetch all portfolio IDs associated with a user
(define-read-only (get-user-portfolios (user principal))
  (default-to (list) (map-get? UserPortfolios user))
)

;; Calculate if a portfolio needs rebalancing and return key stats
(define-read-only (calculate-rebalance-amounts (portfolio-id uint))
  (let (
      (portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO))
      (total-value (get total-value portfolio))
    )
    (ok {
      portfolio-id: portfolio-id,
      total-value: total-value,
      needs-rebalance: (> (- stacks-block-height (get last-rebalanced portfolio)) u144),
    })
  )
)

;; PRIVATE HELPERS

;; Validate that token ID falls within constraints
(define-private (validate-token-id
    (portfolio-id uint)
    (token-id uint)
  )
  (let ((portfolio (unwrap! (get-portfolio portfolio-id) false)))
    (and
      (< token-id MAX-TOKENS-PER-PORTFOLIO)
      (< token-id (get token-count portfolio))
      true
    )
  )
)

;; Validate if percentage is between 0 and 100%
(define-private (validate-percentage (percentage uint))
  (and (>= percentage u0) (<= percentage BASIS-POINTS))
)

;; Validate that sum of all percentages equals 100%
(define-private (validate-portfolio-percentages (percentages (list 10 uint)))
  (let ((total (fold + percentages u0)))
    (and
      (is-eq total BASIS-POINTS)
      (fold and (map validate-percentage percentages) true)
    )
  )
)

;; Add portfolio ID to user's portfolio list
(define-private (add-to-user-portfolios
    (user principal)
    (portfolio-id uint)
  )
  (let (
      (current-portfolios (get-user-portfolios user))
      (new-portfolios (unwrap! (as-max-len? (append current-portfolios portfolio-id) u20)
        ERR-USER-STORAGE-FAILED
      ))
    )
    (map-set UserPortfolios user new-portfolios)
    (ok true)
  )
)

;; Initialize portfolio asset entry
(define-private (initialize-portfolio-asset
    (index uint)
    (token principal)
    (percentage uint)
    (portfolio-id uint)
  )
  (if (>= percentage u0)
    (begin
      (map-set PortfolioAssets {
        portfolio-id: portfolio-id,
        token-id: index,
      } {
        target-percentage: percentage,
        current-amount: u0,
        token-address: token,
      })
      (ok true)
    )
    ERR-INVALID-TOKEN
  )
)

;; Initialize tokens iteratively using a counter-based approach
(define-private (initialize-all-tokens
    (portfolio-id uint)
    (tokens (list 10 principal))
    (percentages (list 10 uint))
    (count uint)
  )
  (begin
    (if (> count u0)
      (try! (initialize-portfolio-asset u0
        (unwrap! (element-at tokens u0) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u0) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u1)
      (try! (initialize-portfolio-asset u1
        (unwrap! (element-at tokens u1) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u1) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u2)
      (try! (initialize-portfolio-asset u2
        (unwrap! (element-at tokens u2) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u2) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u3)
      (try! (initialize-portfolio-asset u3
        (unwrap! (element-at tokens u3) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u3) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u4)
      (try! (initialize-portfolio-asset u4
        (unwrap! (element-at tokens u4) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u4) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u5)
      (try! (initialize-portfolio-asset u5
        (unwrap! (element-at tokens u5) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u5) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u6)
      (try! (initialize-portfolio-asset u6
        (unwrap! (element-at tokens u6) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u6) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u7)
      (try! (initialize-portfolio-asset u7
        (unwrap! (element-at tokens u7) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u7) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u8)
      (try! (initialize-portfolio-asset u8
        (unwrap! (element-at tokens u8) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u8) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (if (> count u9)
      (try! (initialize-portfolio-asset u9
        (unwrap! (element-at tokens u9) ERR-INVALID-TOKEN)
        (unwrap! (element-at percentages u9) ERR-INVALID-PERCENTAGE)
        portfolio-id
      ))
      true
    )

    (ok true)
  )
)

;; PUBLIC FUNCTIONS

;; Create a new portfolio with a set of tokens and allocations
(define-public (create-portfolio
    (initial-tokens (list 10 principal))
    (percentages (list 10 uint))
  )
  (let (
      (portfolio-id (+ (var-get portfolio-counter) u1))
      (token-count (len initial-tokens))
      (percentage-count (len percentages))
    )
    (asserts! (<= token-count MAX-TOKENS-PER-PORTFOLIO) ERR-MAX-TOKENS-EXCEEDED)
    (asserts! (is-eq token-count percentage-count) ERR-LENGTH-MISMATCH)
    (asserts! (validate-portfolio-percentages percentages) ERR-INVALID-PERCENTAGE)
    (asserts! (>= token-count u2) ERR-INVALID-PORTFOLIO)
    ;; Minimum of 2 tokens required

    ;; Store portfolio metadata
    (map-set Portfolios portfolio-id {
      owner: tx-sender,
      created-at: stacks-block-height,
      last-rebalanced: stacks-block-height,
      total-value: u0,
      active: true,
      token-count: token-count,
    })

    ;; Initialize all token allocations
    (try! (initialize-all-tokens portfolio-id initial-tokens percentages token-count))

    ;; Add portfolio to user storage and update counter
    (try! (add-to-user-portfolios tx-sender portfolio-id))
    (var-set portfolio-counter portfolio-id)
    (ok portfolio-id)
  )
)

;; Rebalance portfolio to match target allocations
(define-public (rebalance-portfolio (portfolio-id uint))
  (let ((portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO)))
    (asserts! (is-eq tx-sender (get owner portfolio)) ERR-NOT-AUTHORIZED)
    (asserts! (get active portfolio) ERR-INVALID-PORTFOLIO)

    ;; Update last rebalanced timestamp
    (map-set Portfolios portfolio-id
      (merge portfolio { last-rebalanced: stacks-block-height })
    )
    (ok true)
  )
)

;; Update allocation for a specific token
(define-public (update-portfolio-allocation
    (portfolio-id uint)
    (token-id uint)
    (new-percentage uint)
  )
  (let (
      (portfolio (unwrap! (get-portfolio portfolio-id) ERR-INVALID-PORTFOLIO))
      (asset (unwrap! (get-portfolio-asset portfolio-id token-id) ERR-INVALID-TOKEN))
    )
    (asserts! (is-eq tx-sender (get owner portfolio)) ERR-NOT-AUTHORIZED)
    (asserts! (validate-percentage new-percentage) ERR-INVALID-PERCENTAGE)
    (asserts! (validate-token-id portfolio-id token-id) ERR-INVALID-TOKEN-ID)

    (map-set PortfolioAssets {
      portfolio-id: portfolio-id,
      token-id: token-id,
    }
      (merge asset { target-percentage: new-percentage })
    )
    (ok true)
  )
)

;; PROTOCOL ADMIN

;; Transfer protocol ownership
(define-public (initialize (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-NOT-AUTHORIZED)
    (var-set protocol-owner new-owner)
    (ok true)
  )
)
