;; title: security-question-honesty-validator
;; version:
;; summary:
;; description:
;; Security Question Honesty Validator
;; This contract validates the authenticity of security question answers
;; by analyzing patterns that suggest fake or randomly generated responses

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-invalid-input (err u104))

;; Data Variables
(define-data-var question-nonce uint u0)
(define-data-var total-validations uint u0)
(define-data-var suspicious-count uint u0)

;; Data Maps
(define-map security-questions
  { question-id: uint }
  {
    user: principal,
    question-text: (string-ascii 256),
    answer-hash: (buff 32),
    authenticity-score: uint,
    has-special-chars: bool,
    has-numbers: bool,
    answer-length: uint,
    created-at: uint,
    validated-at: uint,
    is-suspicious: bool
  }
)

(define-map user-question-history
  { user: principal }
  {
    total-questions: uint,
    suspicious-questions: uint,
    average-score: uint,
    last-submission: uint
  }
)

(define-map validation-reports
  { report-id: uint }
  {
    question-id: uint,
    validator: principal,
    report-type: (string-ascii 50),
    severity: uint,
    timestamp: uint,
    notes: (string-ascii 500)
  }
)

(define-map honesty-statistics
  { user: principal }
  {
    honesty-rating: uint,
    total-flags: uint,
    consecutive-suspicious: uint,
    reputation-score: uint
  }
)

;; Private Functions

(define-private (calculate-authenticity-score 
  (has-special bool) 
  (has-nums bool) 
  (length uint))
  (let
    (
      (special-penalty (if has-special u20 u0))
      (number-penalty (if has-nums u15 u0))
      (length-bonus (if (and (>= length u3) (<= length u20)) u10 u0))
      (base-score u100)
    )
    (if (and has-special has-nums)
      (if (< (- (- base-score special-penalty) number-penalty) u30)
        u30
        (- (- base-score special-penalty) number-penalty))
      (if (>= (+ (- (- base-score special-penalty) number-penalty) length-bonus) u100)
        u100
        (+ (- (- base-score special-penalty) number-penalty) length-bonus))
    )
  )
)

(define-private (is-answer-suspicious (score uint))
  (< score u50)
)

(define-private (update-user-statistics (user principal) (is-suspicious bool) (current-block uint))
  (begin
    (map-set user-question-history
      { user: user }
      (let
        (
          (current-stats (default-to
            { total-questions: u0, suspicious-questions: u0, average-score: u0, last-submission: u0 }
            (map-get? user-question-history { user: user })))
        )
        {
          total-questions: (+ (get total-questions current-stats) u1),
          suspicious-questions: (if is-suspicious 
            (+ (get suspicious-questions current-stats) u1)
            (get suspicious-questions current-stats)),
          average-score: (get average-score current-stats),
          last-submission: current-block
        }
      )
    )
    (ok true)
  )
)

;; Public Functions

(define-public (register-security-question
  (question-text (string-ascii 256))
  (answer-hash (buff 32))
  (has-special-chars bool)
  (has-numbers bool)
  (answer-length uint))
  (let
    (
      (new-id (var-get question-nonce))
      (auth-score (calculate-authenticity-score has-special-chars has-numbers answer-length))
      (is-susp (is-answer-suspicious auth-score))
    )
    (asserts! (> (len question-text) u0) err-invalid-input)
    (asserts! (> answer-length u0) err-invalid-input)
    (map-set security-questions
      { question-id: new-id }
      {
        user: tx-sender,
        question-text: question-text,
        answer-hash: answer-hash,
        authenticity-score: auth-score,
        has-special-chars: has-special-chars,
        has-numbers: has-numbers,
        answer-length: answer-length,
        created-at: stacks-block-height,
        validated-at: stacks-block-height,
        is-suspicious: is-susp
      }
    )
    (var-set question-nonce (+ new-id u1))
    (var-set total-validations (+ (var-get total-validations) u1))
    (if is-susp
      (var-set suspicious-count (+ (var-get suspicious-count) u1))
      true
    )
    (unwrap! (update-user-statistics tx-sender is-susp stacks-block-height) err-invalid-input)
    (ok new-id)
  )
)

(define-public (submit-validation-report
  (question-id uint)
  (report-type (string-ascii 50))
  (severity uint)
  (notes (string-ascii 500)))
  (let
    (
      (question-data (unwrap! (map-get? security-questions { question-id: question-id }) err-not-found))
      (report-id (var-get total-validations))
    )
    (asserts! (<= severity u10) err-invalid-score)
    (map-set validation-reports
      { report-id: report-id }
      {
        question-id: question-id,
        validator: tx-sender,
        report-type: report-type,
        severity: severity,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    (ok report-id)
  )
)

(define-public (update-honesty-rating (user principal) (new-rating uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-rating u100) err-invalid-score)
    (let
      (
        (current-stats (default-to
          { honesty-rating: u100, total-flags: u0, consecutive-suspicious: u0, reputation-score: u100 }
          (map-get? honesty-statistics { user: user })))
      )
      (ok (map-set honesty-statistics
        { user: user }
        {
          honesty-rating: new-rating,
          total-flags: (get total-flags current-stats),
          consecutive-suspicious: (get consecutive-suspicious current-stats),
          reputation-score: new-rating
        }
      ))
    )
  )
)

(define-public (flag-suspicious-answer (question-id uint))
  (let
    (
      (question-data (unwrap! (map-get? security-questions { question-id: question-id }) err-not-found))
      (question-user (get user question-data))
      (current-honesty (default-to
        { honesty-rating: u100, total-flags: u0, consecutive-suspicious: u0, reputation-score: u100 }
        (map-get? honesty-statistics { user: question-user })))
    )
    (map-set security-questions
      { question-id: question-id }
      (merge question-data { is-suspicious: true })
    )
    (ok (map-set honesty-statistics
      { user: question-user }
      {
        honesty-rating: (if (> (get honesty-rating current-honesty) u10)
          (- (get honesty-rating current-honesty) u10)
          u0),
        total-flags: (+ (get total-flags current-honesty) u1),
        consecutive-suspicious: (+ (get consecutive-suspicious current-honesty) u1),
        reputation-score: (if (> (get reputation-score current-honesty) u5)
          (- (get reputation-score current-honesty) u5)
          u0)
      }
    ))
  )
)

;; Read-only Functions

(define-read-only (get-question-details (question-id uint))
  (ok (map-get? security-questions { question-id: question-id }))
)

(define-read-only (get-user-history (user principal))
  (ok (map-get? user-question-history { user: user }))
)

(define-read-only (get-validation-report (report-id uint))
  (ok (map-get? validation-reports { report-id: report-id }))
)

(define-read-only (get-honesty-statistics (user principal))
  (ok (map-get? honesty-statistics { user: user }))
)

(define-read-only (get-total-validations)
  (ok (var-get total-validations))
)

(define-read-only (get-suspicious-count)
  (ok (var-get suspicious-count))
)

(define-read-only (get-suspicious-percentage)
  (let
    (
      (total (var-get total-validations))
      (suspicious (var-get suspicious-count))
    )
    (if (is-eq total u0)
      (ok u0)
      (ok (/ (* suspicious u100) total))
    )
  )
)

(define-read-only (is-user-trustworthy (user principal))
  (let
    (
      (stats (map-get? honesty-statistics { user: user }))
    )
    (match stats
      user-stats (ok (>= (get honesty-rating user-stats) u70))
      (ok true)
    )
  )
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

