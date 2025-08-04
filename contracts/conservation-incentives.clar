;; Energy Conservation Incentive Contract
;; Rewards customers for reducing energy and water consumption

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NO-DATA (err u106))
(define-constant ERR-INVALID-AMOUNT (err u107))

;; Reward rates (in micro-STX per percentage point saved)
(define-constant ENERGY-REWARD-RATE u1000)
(define-constant WATER-REWARD-RATE u500)
(define-constant BONUS-THRESHOLD u20) ;; 20% savings threshold for bonus

;; Data Variables
(define-data-var total-rewards-distributed uint u0)
(define-data-var reward-pool uint u0)

;; Data Maps
(define-map customer-baselines
  { customer: principal, year: uint }
  {
    energy-baseline: uint,
    water-baseline: uint,
    gas-baseline: uint,
    baseline-period: uint
  }
)

(define-map conservation-records
  { customer: principal, period: uint }
  {
    energy-used: uint,
    water-used: uint,
    gas-used: uint,
    energy-saved: uint,
    water-saved: uint,
    energy-savings-pct: uint,
    water-savings-pct: uint,
    reward-earned: uint,
    reward-claimed: bool
  }
)

(define-map customer-rewards
  { customer: principal }
  {
    total-earned: uint,
    total-claimed: uint,
    conservation-streak: uint,
    last-reward-period: uint
  }
)

;; Public Functions

;; Set baseline consumption for a customer
(define-public (set-baseline (customer principal) (year uint) (energy-baseline uint) (water-baseline uint) (gas-baseline uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (> energy-baseline u0) (> water-baseline u0)) ERR-INVALID-AMOUNT)

    (map-set customer-baselines
      { customer: customer, year: year }
      {
        energy-baseline: energy-baseline,
        water-baseline: water-baseline,
        gas-baseline: gas-baseline,
        baseline-period: block-height
      }
    )

    (ok true)
  )
)

;; Calculate and record conservation for a period
(define-public (record-conservation (customer principal) (period uint) (energy-used uint) (water-used uint) (gas-used uint))
  (let
    (
      (current-year (/ period u12)) ;; Assuming period is month-based
      (baseline (unwrap! (map-get? customer-baselines { customer: customer, year: current-year }) ERR-NO-DATA))
      (energy-baseline (get energy-baseline baseline))
      (water-baseline (get water-baseline baseline))
      (energy-saved (if (> energy-baseline energy-used) (- energy-baseline energy-used) u0))
      (water-saved (if (> water-baseline water-used) (- water-baseline water-used) u0))
      (energy-savings-pct (if (> energy-baseline u0) (/ (* energy-saved u100) energy-baseline) u0))
      (water-savings-pct (if (> water-baseline u0) (/ (* water-saved u100) water-baseline) u0))
      (reward-amount (calculate-reward energy-savings-pct water-savings-pct))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Record conservation data
    (map-set conservation-records
      { customer: customer, period: period }
      {
        energy-used: energy-used,
        water-used: water-used,
        gas-used: gas-used,
        energy-saved: energy-saved,
        water-saved: water-saved,
        energy-savings-pct: energy-savings-pct,
        water-savings-pct: water-savings-pct,
        reward-earned: reward-amount,
        reward-claimed: false
      }
    )

    ;; Update customer rewards summary
    (let
      (
        (current-rewards (default-to
          { total-earned: u0, total-claimed: u0, conservation-streak: u0, last-reward-period: u0 }
          (map-get? customer-rewards { customer: customer })))
        (new-streak (if (> reward-amount u0)
                      (+ (get conservation-streak current-rewards) u1)
                      u0))
      )
      (map-set customer-rewards
        { customer: customer }
        {
          total-earned: (+ (get total-earned current-rewards) reward-amount),
          total-claimed: (get total-claimed current-rewards),
          conservation-streak: new-streak,
          last-reward-period: period
        }
      )
    )

    (ok reward-amount)
  )
)

;; Claim conservation rewards
(define-public (claim-rewards (period uint))
  (let
    (
      (conservation-data (unwrap! (map-get? conservation-records { customer: tx-sender, period: period }) ERR-NO-DATA))
      (reward-amount (get reward-earned conservation-data))
    )
    (asserts! (not (get reward-claimed conservation-data)) ERR-INVALID-AMOUNT)
    (asserts! (> reward-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (var-get reward-pool) reward-amount) ERR-INVALID-AMOUNT)

    ;; Transfer reward to customer
    (try! (stx-transfer? reward-amount CONTRACT-OWNER tx-sender))

    ;; Mark reward as claimed
    (map-set conservation-records
      { customer: tx-sender, period: period }
      (merge conservation-data { reward-claimed: true })
    )

    ;; Update totals
    (var-set reward-pool (- (var-get reward-pool) reward-amount))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))

    ;; Update customer rewards
    (let
      (
        (current-rewards (unwrap-panic (map-get? customer-rewards { customer: tx-sender })))
      )
      (map-set customer-rewards
        { customer: tx-sender }
        (merge current-rewards {
          total-claimed: (+ (get total-claimed current-rewards) reward-amount)
        })
      )
    )

    (ok reward-amount)
  )
)

;; Add funds to reward pool
(define-public (fund-reward-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set reward-pool (+ (var-get reward-pool) amount))
    (ok true)
  )
)

;; Read-only Functions

;; Calculate reward amount based on savings percentages
(define-read-only (calculate-reward (energy-savings-pct uint) (water-savings-pct uint))
  (let
    (
      (energy-reward (* energy-savings-pct ENERGY-REWARD-RATE))
      (water-reward (* water-savings-pct WATER-REWARD-RATE))
      (base-reward (+ energy-reward water-reward))
      (bonus-multiplier (if (or (>= energy-savings-pct BONUS-THRESHOLD)
                               (>= water-savings-pct BONUS-THRESHOLD)) u2 u1))
    )
    (* base-reward bonus-multiplier)
  )
)

;; Get customer baseline
(define-read-only (get-baseline (customer principal) (year uint))
  (map-get? customer-baselines { customer: customer, year: year })
)

;; Get conservation record
(define-read-only (get-conservation-record (customer principal) (period uint))
  (map-get? conservation-records { customer: customer, period: period })
)

;; Get customer rewards summary
(define-read-only (get-customer-rewards (customer principal))
  (map-get? customer-rewards { customer: customer })
)

;; Get reward pool balance
(define-read-only (get-reward-pool-balance)
  (var-get reward-pool)
)

;; Get total rewards distributed
(define-read-only (get-total-rewards-distributed)
  (var-get total-rewards-distributed)
)

;; Check if customer qualifies for streak bonus
(define-read-only (qualifies-for-streak-bonus (customer principal))
  (match (map-get? customer-rewards { customer: customer })
    rewards (>= (get conservation-streak rewards) u3)
    false
  )
)
