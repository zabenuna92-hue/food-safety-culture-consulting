;; Food Safety Culture Consulting Platform
;; Manages culture assessments, leadership training, employee engagement, and continuous improvement

(define-map culture-assessments
  { assessment-id: uint }
  {
    organization: principal,
    consultant: principal,
    maturity-score: uint,
    risk-level: uint,
    timestamp: uint,
    status: (string-ascii 20)
  }
)

(define-map leadership-training
  { assessment-id: uint, training-id: uint }
  {
    program-name: (string-utf8 200),
    leaders-trained: uint,
    completion-rate: uint,
    effectiveness-score: uint,
    completed: bool
  }
)

(define-map employee-engagement
  { assessment-id: uint, period: uint }
  {
    participants: uint,
    engagement-score: uint,
    feedback-count: uint,
    action-items: uint,
    timestamp: uint
  }
)

(define-map improvement-initiatives
  { assessment-id: uint, initiative-id: uint }
  {
    description: (string-utf8 500),
    priority: (string-ascii 10),
    target-date: uint,
    progress: uint,
    validated: bool
  }
)

(define-data-var assessment-counter uint u0)

(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-score (err u102))

(define-public (create-culture-assessment (maturity-score uint) (risk-level uint))
  (let
    (
      (new-assessment-id (+ (var-get assessment-counter) u1))
    )
    (asserts! (and (<= maturity-score u100) (<= risk-level u100)) err-invalid-score)
    (map-set culture-assessments
      { assessment-id: new-assessment-id }
      {
        organization: tx-sender,
        consultant: tx-sender,
        maturity-score: maturity-score,
        risk-level: risk-level,
        timestamp: stacks-block-height,
        status: "active"
      }
    )
    (var-set assessment-counter new-assessment-id)
    (ok new-assessment-id)
  )
)

(define-public (add-leadership-training (assessment-id uint) (training-id uint) (program-name (string-utf8 200)) (leaders-trained uint))
  (let
    (
      (assessment (unwrap! (map-get? culture-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (map-set leadership-training
      { assessment-id: assessment-id, training-id: training-id }
      {
        program-name: program-name,
        leaders-trained: leaders-trained,
        completion-rate: u0,
        effectiveness-score: u0,
        completed: false
      }
    )
    (ok true)
  )
)

(define-public (update-training-progress (assessment-id uint) (training-id uint) (completion-rate uint) (effectiveness-score uint))
  (let
    (
      (assessment (unwrap! (map-get? culture-assessments { assessment-id: assessment-id }) err-not-found))
      (training (unwrap! (map-get? leadership-training { assessment-id: assessment-id, training-id: training-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (asserts! (and (<= completion-rate u100) (<= effectiveness-score u100)) err-invalid-score)
    (map-set leadership-training
      { assessment-id: assessment-id, training-id: training-id }
      (merge training { completion-rate: completion-rate, effectiveness-score: effectiveness-score, completed: (>= completion-rate u100) })
    )
    (ok true)
  )
)

(define-public (record-employee-engagement (assessment-id uint) (period uint) (participants uint) (engagement-score uint) (feedback-count uint) (action-items uint))
  (let
    (
      (assessment (unwrap! (map-get? culture-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get organization assessment) tx-sender) err-unauthorized)
    (asserts! (<= engagement-score u100) err-invalid-score)
    (map-set employee-engagement
      { assessment-id: assessment-id, period: period }
      {
        participants: participants,
        engagement-score: engagement-score,
        feedback-count: feedback-count,
        action-items: action-items,
        timestamp: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (create-improvement-initiative (assessment-id uint) (initiative-id uint) (description (string-utf8 500)) (priority (string-ascii 10)) (target-date uint))
  (let
    (
      (assessment (unwrap! (map-get? culture-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (map-set improvement-initiatives
      { assessment-id: assessment-id, initiative-id: initiative-id }
      {
        description: description,
        priority: priority,
        target-date: target-date,
        progress: u0,
        validated: false
      }
    )
    (ok true)
  )
)

(define-public (update-initiative-progress (assessment-id uint) (initiative-id uint) (progress uint))
  (let
    (
      (assessment (unwrap! (map-get? culture-assessments { assessment-id: assessment-id }) err-not-found))
      (initiative (unwrap! (map-get? improvement-initiatives { assessment-id: assessment-id, initiative-id: initiative-id }) err-not-found))
    )
    (asserts! (is-eq (get organization assessment) tx-sender) err-unauthorized)
    (asserts! (<= progress u100) err-invalid-score)
    (map-set improvement-initiatives
      { assessment-id: assessment-id, initiative-id: initiative-id }
      (merge initiative { progress: progress, validated: (>= progress u100) })
    )
    (ok true)
  )
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? culture-assessments { assessment-id: assessment-id })
)

(define-read-only (get-training (assessment-id uint) (training-id uint))
  (map-get? leadership-training { assessment-id: assessment-id, training-id: training-id })
)

(define-read-only (get-engagement (assessment-id uint) (period uint))
  (map-get? employee-engagement { assessment-id: assessment-id, period: period })
)

(define-read-only (get-initiative (assessment-id uint) (initiative-id uint))
  (map-get? improvement-initiatives { assessment-id: assessment-id, initiative-id: initiative-id })
)

(define-read-only (get-assessment-count)
  (ok (var-get assessment-counter))
)


;; title: safety-culture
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

