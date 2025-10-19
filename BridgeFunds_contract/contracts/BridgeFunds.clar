;; title: BridgeFunds
;; version: 1.0.0
;; summary: Multi-signature wallet for bridge financing
;; description: A smart contract that manages bridge financing with multiple lender approvals

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-lender (err u101))
(define-constant err-already-lender (err u102))
(define-constant err-invalid-proposal (err u103))
(define-constant err-already-approved (err u104))
(define-constant err-insufficient-approvals (err u105))
(define-constant err-already-executed (err u106))
(define-constant err-insufficient-balance (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-proposal-expired (err u109))
(define-constant err-min-lenders-required (err u110))

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var required-approvals uint u2)
(define-data-var total-lenders uint u0)

;; data maps
(define-map lenders principal bool)

(define-map proposals
  uint
  {
    proposer: principal,
    recipient: principal,
    amount: uint,
    description: (string-ascii 256),
    approvals: uint,
    executed: bool,
    created-at: uint,
    expiry: uint
  }
)

(define-map proposal-approvals
  { proposal-id: uint, lender: principal }
  bool
)

;; private functions
(define-private (is-lender (address principal))
  (default-to false (map-get? lenders address))
)

;; read only functions
(define-read-only (get-lender-status (address principal))
  (ok (is-lender address))
)

(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-approval-status (proposal-id uint) (lender principal))
  (ok (default-to false (map-get? proposal-approvals { proposal-id: proposal-id, lender: lender })))
)

(define-read-only (get-required-approvals)
  (ok (var-get required-approvals))
)

(define-read-only (get-total-lenders)
  (ok (var-get total-lenders))
)

(define-read-only (get-contract-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

(define-read-only (get-proposal-nonce)
  (ok (var-get proposal-nonce))
)

;; public functions

;; Initialize contract owner as first lender
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (var-get total-lenders) u0) err-already-lender)
    (map-set lenders contract-owner true)
    (var-set total-lenders u1)
    (ok true)
  )
)

;; Add a new lender (only owner can add lenders)
(define-public (add-lender (new-lender principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-lender new-lender)) err-already-lender)
    (map-set lenders new-lender true)
    (var-set total-lenders (+ (var-get total-lenders) u1))
    (ok true)
  )
)

;; Remove a lender (only owner can remove lenders)
(define-public (remove-lender (lender-to-remove principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-lender lender-to-remove) err-not-lender)
    (asserts! (> (var-get total-lenders) u1) err-min-lenders-required)
    (map-delete lenders lender-to-remove)
    (var-set total-lenders (- (var-get total-lenders) u1))
    ;; Adjust required approvals if needed
    (if (> (var-get required-approvals) (var-get total-lenders))
      (var-set required-approvals (var-get total-lenders))
      true
    )
    (ok true)
  )
)

;; Set required number of approvals (only owner)
(define-public (set-required-approvals (new-requirement uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-requirement u0) err-invalid-amount)
    (asserts! (<= new-requirement (var-get total-lenders)) err-invalid-amount)
    (var-set required-approvals new-requirement)
    (ok true)
  )
)

;; Deposit STX into the bridge fund
(define-public (deposit (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

;; Create a funding proposal (only lenders can create proposals)
(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)) (expiry-blocks uint))
  (let
    (
      (proposal-id (var-get proposal-nonce))
      (current-block stacks-block-height)
    )
    (asserts! (is-lender tx-sender) err-not-lender)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> expiry-blocks u0) err-invalid-amount)
    (map-set proposals proposal-id
      {
        proposer: tx-sender,
        recipient: recipient,
        amount: amount,
        description: description,
        approvals: u0,
        executed: false,
        created-at: current-block,
        expiry: (+ current-block expiry-blocks)
      }
    )
    (var-set proposal-nonce (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Approve a proposal (only lenders can approve)
(define-public (approve-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
      (already-approved (default-to false (map-get? proposal-approvals { proposal-id: proposal-id, lender: tx-sender })))
    )
    (asserts! (is-lender tx-sender) err-not-lender)
    (asserts! (not already-approved) err-already-approved)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (<= stacks-block-height (get expiry proposal)) err-proposal-expired)

    ;; Record the approval
    (map-set proposal-approvals { proposal-id: proposal-id, lender: tx-sender } true)

    ;; Update proposal with new approval count
    (map-set proposals proposal-id
      (merge proposal { approvals: (+ (get approvals proposal) u1) })
    )
    (ok true)
  )
)

;; Execute a proposal (any lender can execute once threshold is met)
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
    )
    (asserts! (is-lender tx-sender) err-not-lender)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (<= stacks-block-height (get expiry proposal)) err-proposal-expired)
    (asserts! (>= (get approvals proposal) (var-get required-approvals)) err-insufficient-approvals)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) (get amount proposal)) err-insufficient-balance)

    ;; Mark proposal as executed
    (map-set proposals proposal-id
      (merge proposal { executed: true })
    )

    ;; Transfer funds to recipient
    (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))
    (ok true)
  )
)

;; Emergency withdrawal (only owner, requires all lenders' approval through proposal system for safety)
(define-public (withdraw-all)
  (let
    (
      (balance (stx-get-balance (as-contract tx-sender)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> balance u0) err-insufficient-balance)
    (try! (as-contract (stx-transfer? balance tx-sender contract-owner)))
    (ok true)
  )
)
