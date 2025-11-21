;; FundSprint - A Crowdfunding Smart Contract for Stacks
;; Allows users to create and fund time-limited campaigns

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-expired (err u103))
(define-constant err-not-expired (err u104))
(define-constant err-goal-not-met (err u105))
(define-constant err-goal-met (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-no-contribution (err u108))
(define-constant err-transfer-failed (err u109))
(define-constant err-invalid-params (err u110))

;; Data Variables
(define-data-var campaign-nonce uint u0)

;; Data Maps
(define-map campaigns
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    goal: uint,
    deadline: uint,
    total-funded: uint,
    withdrawn: bool,
    active: bool
  }
)

(define-map contributions
  {campaign-id: uint, contributor: principal}
  uint
)

(define-map user-campaigns
  principal
  (list 100 uint)
)

;; Read-Only Functions

(define-read-only (get-campaign (campaign-id uint))
  (map-get? campaigns campaign-id)
)

(define-read-only (get-contribution (campaign-id uint) (contributor principal))
  (default-to u0 (map-get? contributions {campaign-id: campaign-id, contributor: contributor}))
)

(define-read-only (get-user-campaigns (user principal))
  (default-to (list) (map-get? user-campaigns user))
)

(define-read-only (get-campaign-nonce)
  (var-get campaign-nonce)
)

(define-read-only (is-campaign-expired (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign (>= stacks-block-height (get deadline campaign))
    false
  )
)

(define-read-only (is-goal-met (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign (>= (get total-funded campaign) (get goal campaign))
    false
  )
)

;; Public Functions

(define-public (create-campaign (title (string-ascii 100)) (description (string-ascii 500)) (goal uint) (duration uint))
  (let
    (
      (campaign-id (var-get campaign-nonce))
      (deadline (+ stacks-block-height duration))
    )
    (asserts! (> goal u0) err-invalid-params)
    (asserts! (> duration u0) err-invalid-params)
    
    (map-set campaigns
      campaign-id
      {
        creator: tx-sender,
        title: title,
        description: description,
        goal: goal,
        deadline: deadline,
        total-funded: u0,
        withdrawn: false,
        active: true
      }
    )
    
    (map-set user-campaigns
      tx-sender
      (unwrap-panic (as-max-len? (append (get-user-campaigns tx-sender) campaign-id) u100))
    )
    
    (var-set campaign-nonce (+ campaign-id u1))
    (ok campaign-id)
  )
)

(define-public (fund-campaign (campaign-id uint) (amount uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (current-contribution (get-contribution campaign-id tx-sender))
    )
    (asserts! (get active campaign) err-not-found)
    (asserts! (< stacks-block-height (get deadline campaign)) err-expired)
    (asserts! (> amount u0) err-invalid-amount)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set contributions
      {campaign-id: campaign-id, contributor: tx-sender}
      (+ current-contribution amount)
    )
    
    (map-set campaigns
      campaign-id
      (merge campaign {total-funded: (+ (get total-funded campaign) amount)})
    )
    
    (ok true)
  )
)

(define-public (withdraw-funds (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator campaign)) err-owner-only)
    (asserts! (get active campaign) err-not-found)
    (asserts! (>= stacks-block-height (get deadline campaign)) err-not-expired)
    (asserts! (>= (get total-funded campaign) (get goal campaign)) err-goal-not-met)
    (asserts! (not (get withdrawn campaign)) err-goal-met)
    
    (try! (as-contract (stx-transfer? (get total-funded campaign) tx-sender (get creator campaign))))
    
    (map-set campaigns
      campaign-id
      (merge campaign {withdrawn: true, active: false})
    )
    
    (ok true)
  )
)

(define-public (refund (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (contribution (get-contribution campaign-id tx-sender))
    )
    (asserts! (get active campaign) err-not-found)
    (asserts! (>= stacks-block-height (get deadline campaign)) err-not-expired)
    (asserts! (< (get total-funded campaign) (get goal campaign)) err-goal-met)
    (asserts! (> contribution u0) err-no-contribution)
    
    (try! (as-contract (stx-transfer? contribution tx-sender tx-sender)))
    
    (map-set contributions
      {campaign-id: campaign-id, contributor: tx-sender}
      u0
    )
    
    (map-set campaigns
      campaign-id
      (merge campaign {total-funded: (- (get total-funded campaign) contribution)})
    )
    
    (ok true)
  )
)

(define-public (cancel-campaign (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator campaign)) err-owner-only)
    (asserts! (get active campaign) err-not-found)
    (asserts! (is-eq (get total-funded campaign) u0) err-invalid-params)
    
    (map-set campaigns
      campaign-id
      (merge campaign {active: false})
    )
    
    (ok true)
  )
)