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