;; title: sticky-note-fallback-detection
;; version:
;; summary:
;; description:
;; Sticky Note Fallback Detection
;; Tracks password reset patterns and correlates them with
;; physical backup creation indicators to detect ironic fallback behavior

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-data (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-recorded (err u204))

;; Thresholds for detection
(define-constant high-frequency-threshold u5)
(define-constant suspicious-interval u144) ;; blocks (~24 hours)
(define-constant max-fallback-score u100)

;; Data Variables
(define-data-var reset-event-nonce uint u0)
(define-data-var total-resets uint u0)
(define-data-var detected-fallbacks uint u0)
(define-data-var irony-index uint u0)

;; Data Maps
(define-map password-reset-events
  { reset-id: uint }
  {
    user: principal,
    timestamp: uint,
    reset-reason: (string-ascii 100),
    time-since-last-reset: uint,
    reset-count-lifetime: uint,
    suspicious-pattern: bool,
    fallback-probability: uint
  }
)

(define-map user-reset-history
  { user: principal }
  {
    total-resets: uint,
    last-reset-block: uint,
    first-reset-block: uint,
    consecutive-quick-resets: uint,
    longest-streak-without-reset: uint,
    average-reset-interval: uint,
    fallback-detected: bool,
    irony-score: uint
  }
)

(define-map temporal-patterns
  { user: principal, period: uint }
  {
    resets-in-period: uint,
    pattern-type: (string-ascii 50),
    intensity: uint
  }
)

(define-map fallback-indicators
  { indicator-id: uint }
  {
    user: principal,
    indicator-type: (string-ascii 100),
    detected-at: uint,
    confidence-level: uint,
    related-reset-id: uint
  }
)

(define-map irony-metrics
  { user: principal }
  {
    total-irony-points: uint,
    password-manager-adoption-block: uint,
    time-to-first-reset: uint,
    master-password-changes: uint,
    sticky-note-likelihood: uint,
    overall-irony-rating: uint
  }
)

;; Private Functions

(define-private (calculate-fallback-probability
  (reset-count uint)
  (time-since-last uint)
  (consecutive-quick uint))
  (let
    (
      (frequency-score (if (>= reset-count high-frequency-threshold) u40 u10))
      (timing-score (if (<= time-since-last suspicious-interval) u30 u5))
      (pattern-score (* consecutive-quick u10))
      (total-score (+ (+ frequency-score timing-score) pattern-score))
    )
    (if (> total-score max-fallback-score)
      max-fallback-score
      total-score
    )
  )
)

(define-private (is-suspicious-pattern
  (time-since-last uint)
  (reset-count uint))
  (or
    (<= time-since-last suspicious-interval)
    (>= reset-count high-frequency-threshold)
  )
)

(define-private (update-irony-metrics
  (user principal)
  (new-reset-count uint)
  (current-block uint))
  (let
    (
      (current-metrics (default-to
        {
          total-irony-points: u0,
          password-manager-adoption-block: current-block,
          time-to-first-reset: u0,
          master-password-changes: u0,
          sticky-note-likelihood: u0,
          overall-irony-rating: u0
        }
        (map-get? irony-metrics { user: user })))
      (irony-increment (if (>= new-reset-count high-frequency-threshold) u15 u5))
    )
    (map-set irony-metrics
      { user: user }
      {
        total-irony-points: (+ (get total-irony-points current-metrics) irony-increment),
        password-manager-adoption-block: (get password-manager-adoption-block current-metrics),
        time-to-first-reset: (get time-to-first-reset current-metrics),
        master-password-changes: new-reset-count,
        sticky-note-likelihood: (calculate-fallback-probability new-reset-count u0 u0),
        overall-irony-rating: (if (> (+ (get overall-irony-rating current-metrics) u5) u100)
          u100
          (+ (get overall-irony-rating current-metrics) u5))
      }
    )
  )
)

;; Public Functions

(define-public (record-password-reset
  (reset-reason (string-ascii 100)))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (new-reset-id (var-get reset-event-nonce))
      (user-history (default-to
        {
          total-resets: u0,
          last-reset-block: u0,
          first-reset-block: current-block,
          consecutive-quick-resets: u0,
          longest-streak-without-reset: u0,
          average-reset-interval: u0,
          fallback-detected: false,
          irony-score: u0
        }
        (map-get? user-reset-history { user: user })))
      (time-since-last (if (> (get last-reset-block user-history) u0)
        (- current-block (get last-reset-block user-history))
        u1000000))
      (new-reset-count (+ (get total-resets user-history) u1))
      (is-quick-reset (<= time-since-last suspicious-interval))
      (new-consecutive (if is-quick-reset
        (+ (get consecutive-quick-resets user-history) u1)
        u0))
      (fallback-prob (calculate-fallback-probability
        new-reset-count
        time-since-last
        new-consecutive))
      (is-suspicious (is-suspicious-pattern time-since-last new-reset-count))
    )
    (map-set password-reset-events
      { reset-id: new-reset-id }
      {
        user: user,
        timestamp: current-block,
        reset-reason: reset-reason,
        time-since-last-reset: time-since-last,
        reset-count-lifetime: new-reset-count,
        suspicious-pattern: is-suspicious,
        fallback-probability: fallback-prob
      }
    )
    (map-set user-reset-history
      { user: user }
      {
        total-resets: new-reset-count,
        last-reset-block: current-block,
        first-reset-block: (get first-reset-block user-history),
        consecutive-quick-resets: new-consecutive,
        longest-streak-without-reset: (get longest-streak-without-reset user-history),
        average-reset-interval: (if (> new-reset-count u1)
          (/ (- current-block (get first-reset-block user-history)) new-reset-count)
          u0),
        fallback-detected: (>= fallback-prob u70),
        irony-score: (if (> (+ (get irony-score user-history) u10) u100)
          u100
          (+ (get irony-score user-history) u10))
      }
    )
    (var-set reset-event-nonce (+ new-reset-id u1))
    (var-set total-resets (+ (var-get total-resets) u1))
    (if (>= fallback-prob u70)
      (var-set detected-fallbacks (+ (var-get detected-fallbacks) u1))
      true
    )
    (update-irony-metrics user new-reset-count current-block)
    (ok new-reset-id)
  )
)

(define-public (record-fallback-indicator
  (indicator-type (string-ascii 100))
  (confidence-level uint)
  (related-reset-id uint))
  (let
    (
      (indicator-id (var-get reset-event-nonce))
    )
    (asserts! (<= confidence-level u100) err-invalid-data)
    (map-set fallback-indicators
      { indicator-id: indicator-id }
      {
        user: tx-sender,
        indicator-type: indicator-type,
        detected-at: stacks-block-height,
        confidence-level: confidence-level,
        related-reset-id: related-reset-id
      }
    )
    (ok indicator-id)
  )
)

(define-public (update-temporal-pattern
  (period uint)
  (pattern-type (string-ascii 50))
  (intensity uint))
  (let
    (
      (current-pattern (default-to
        { resets-in-period: u0, pattern-type: "", intensity: u0 }
        (map-get? temporal-patterns { user: tx-sender, period: period })))
    )
    (ok (map-set temporal-patterns
      { user: tx-sender, period: period }
      {
        resets-in-period: (+ (get resets-in-period current-pattern) u1),
        pattern-type: pattern-type,
        intensity: intensity
      }
    ))
  )
)

(define-public (calculate-user-irony-index (user principal))
  (let
    (
      (history (unwrap! (map-get? user-reset-history { user: user }) err-not-found))
      (metrics (default-to
        {
          total-irony-points: u0,
          password-manager-adoption-block: u0,
          time-to-first-reset: u0,
          master-password-changes: u0,
          sticky-note-likelihood: u0,
          overall-irony-rating: u0
        }
        (map-get? irony-metrics { user: user })))
      (reset-frequency-score (if (> (* (get total-resets history) u5) u40)
        u40
        (* (get total-resets history) u5)))
      (fallback-score (if (get fallback-detected history) u30 u0))
      (streak-penalty (if (> (* (get consecutive-quick-resets history) u10) u30)
        u30
        (* (get consecutive-quick-resets history) u10)))
      (total-irony (if (> (+ (+ reset-frequency-score fallback-score) streak-penalty) u100)
        u100
        (+ (+ reset-frequency-score fallback-score) streak-penalty)))
    )
    (ok total-irony)
  )
)

;; Read-only Functions

(define-read-only (get-reset-event (reset-id uint))
  (ok (map-get? password-reset-events { reset-id: reset-id }))
)

(define-read-only (get-user-reset-history (user principal))
  (ok (map-get? user-reset-history { user: user }))
)

(define-read-only (get-temporal-pattern (user principal) (period uint))
  (ok (map-get? temporal-patterns { user: user, period: period }))
)

(define-read-only (get-fallback-indicator (indicator-id uint))
  (ok (map-get? fallback-indicators { indicator-id: indicator-id }))
)

(define-read-only (get-irony-metrics (user principal))
  (ok (map-get? irony-metrics { user: user }))
)

(define-read-only (get-total-resets)
  (ok (var-get total-resets))
)

(define-read-only (get-detected-fallbacks)
  (ok (var-get detected-fallbacks))
)

(define-read-only (get-fallback-percentage)
  (let
    (
      (total (var-get total-resets))
      (fallbacks (var-get detected-fallbacks))
    )
    (if (is-eq total u0)
      (ok u0)
      (ok (/ (* fallbacks u100) total))
    )
  )
)

(define-read-only (is-user-likely-using-sticky-notes (user principal))
  (let
    (
      (history (map-get? user-reset-history { user: user }))
    )
    (match history
      user-history (ok (get fallback-detected user-history))
      (ok false)
    )
  )
)

(define-read-only (get-global-irony-index)
  (ok (var-get irony-index))
)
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

