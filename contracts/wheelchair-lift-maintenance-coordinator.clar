;; Wheelchair Lift Maintenance Coordinator
;; Schedule lift inspections, track repair history, coordinate maintenance, document compliance, and ensure accessibility

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var lift-nonce uint u0)
(define-data-var inspection-nonce uint u0)
(define-data-var repair-nonce uint u0)
(define-data-var work-order-nonce uint u0)

;; Status constants
(define-constant status-operational u1)
(define-constant status-out-of-service u2)
(define-constant status-under-repair u3)
(define-constant status-pending-inspection u4)
(define-constant status-decommissioned u5)

;; Inspection status
(define-constant inspection-passed u1)
(define-constant inspection-failed u2)
(define-constant inspection-conditional u3)

;; Data Maps
(define-map lifts
  { lift-id: uint }
  {
    bus-number: (string-ascii 32),
    manufacturer: (string-ascii 64),
    model: (string-ascii 64),
    serial-number: (string-ascii 64),
    installation-date: uint,
    status: uint,
    last-inspection-date: uint,
    next-inspection-due: uint,
    total-cycles: uint,
    created-at: uint
  }
)

(define-map inspections
  { inspection-id: uint }
  {
    lift-id: uint,
    technician: principal,
    inspection-date: uint,
    inspection-type: (string-ascii 32),
    findings: (string-ascii 256),
    result: uint,
    next-due-date: uint,
    compliance-status: bool,
    recorded-at: uint
  }
)

(define-map repairs
  { repair-id: uint }
  {
    lift-id: uint,
    work-order-id: uint,
    issue-description: (string-ascii 256),
    repair-actions: (string-ascii 256),
    parts-used: (string-ascii 256),
    technician: principal,
    start-date: uint,
    completion-date: uint,
    cost: uint,
    recorded-at: uint
  }
)

(define-map work-orders
  { work-order-id: uint }
  {
    lift-id: uint,
    priority: uint,
    description: (string-ascii 256),
    status: uint,
    assigned-technician: (optional principal),
    created-date: uint,
    scheduled-date: uint,
    completion-date: (optional uint)
  }
)

(define-map technician-certifications
  { technician: principal }
  {
    certification-number: (string-ascii 64),
    certification-type: (string-ascii 64),
    expiration-date: uint,
    verified: bool,
    issued-date: uint
  }
)

(define-map lift-metrics
  { lift-id: uint }
  {
    total-inspections: uint,
    total-repairs: uint,
    failed-inspections: uint,
    mean-time-between-failures: uint,
    total-downtime-days: uint,
    total-maintenance-cost: uint,
    last-failure-date: uint
  }
)

(define-map compliance-records
  { lift-id: uint, record-id: uint }
  {
    compliance-type: (string-ascii 64),
    status: bool,
    verification-date: uint,
    verifier: principal,
    notes: (string-ascii 256)
  }
)

;; Compliance counters
(define-map compliance-counters
  { lift-id: uint }
  { count: uint }
)

;; Read-only functions
(define-read-only (get-lift (lift-id uint))
  (map-get? lifts { lift-id: lift-id })
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections { inspection-id: inspection-id })
)

(define-read-only (get-repair (repair-id uint))
  (map-get? repairs { repair-id: repair-id })
)

(define-read-only (get-work-order (work-order-id uint))
  (map-get? work-orders { work-order-id: work-order-id })
)

(define-read-only (get-technician-certification (technician principal))
  (map-get? technician-certifications { technician: technician })
)

(define-read-only (get-lift-metrics (lift-id uint))
  (map-get? lift-metrics { lift-id: lift-id })
)

(define-read-only (get-compliance-record (lift-id uint) (record-id uint))
  (map-get? compliance-records { lift-id: lift-id, record-id: record-id })
)

(define-read-only (is-lift-operational (lift-id uint))
  (match (map-get? lifts { lift-id: lift-id })
    lift (is-eq (get status lift) status-operational)
    false
  )
)

(define-read-only (is-inspection-due (lift-id uint))
  (match (map-get? lifts { lift-id: lift-id })
    lift (<= (get next-inspection-due lift) block-height)
    false
  )
)

(define-read-only (is-technician-certified (technician principal))
  (match (map-get? technician-certifications { technician: technician })
    cert (and 
           (get verified cert)
           (> (get expiration-date cert) block-height))
    false
  )
)

;; Public functions
(define-public (register-lift
    (bus-number (string-ascii 32))
    (manufacturer (string-ascii 64))
    (model (string-ascii 64))
    (serial-number (string-ascii 64))
    (installation-date uint)
    (next-inspection-due uint))
  (let
    (
      (new-lift-id (+ (var-get lift-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set lifts
      { lift-id: new-lift-id }
      {
        bus-number: bus-number,
        manufacturer: manufacturer,
        model: model,
        serial-number: serial-number,
        installation-date: installation-date,
        status: status-operational,
        last-inspection-date: u0,
        next-inspection-due: next-inspection-due,
        total-cycles: u0,
        created-at: block-height
      }
    )
    
    (map-set lift-metrics
      { lift-id: new-lift-id }
      {
        total-inspections: u0,
        total-repairs: u0,
        failed-inspections: u0,
        mean-time-between-failures: u0,
        total-downtime-days: u0,
        total-maintenance-cost: u0,
        last-failure-date: u0
      }
    )
    
    (map-set compliance-counters
      { lift-id: new-lift-id }
      { count: u0 }
    )
    
    (var-set lift-nonce new-lift-id)
    (ok new-lift-id)
  )
)

(define-public (record-inspection
    (lift-id uint)
    (inspection-type (string-ascii 32))
    (findings (string-ascii 256))
    (result uint)
    (next-due-date uint)
    (compliance-status bool))
  (let
    (
      (new-inspection-id (+ (var-get inspection-nonce) u1))
      (lift (unwrap! (map-get? lifts { lift-id: lift-id }) err-not-found))
      (metrics (unwrap! (map-get? lift-metrics { lift-id: lift-id }) err-not-found))
    )
    (asserts! (is-technician-certified tx-sender) err-unauthorized)
    
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        lift-id: lift-id,
        technician: tx-sender,
        inspection-date: block-height,
        inspection-type: inspection-type,
        findings: findings,
        result: result,
        next-due-date: next-due-date,
        compliance-status: compliance-status,
        recorded-at: block-height
      }
    )
    
    (map-set lifts
      { lift-id: lift-id }
      (merge lift {
        last-inspection-date: block-height,
        next-inspection-due: next-due-date,
        status: (if (is-eq result inspection-passed) status-operational status-out-of-service)
      })
    )
    
    (map-set lift-metrics
      { lift-id: lift-id }
      (merge metrics {
        total-inspections: (+ (get total-inspections metrics) u1),
        failed-inspections: (if (is-eq result inspection-failed) 
                              (+ (get failed-inspections metrics) u1)
                              (get failed-inspections metrics))
      })
    )
    
    (var-set inspection-nonce new-inspection-id)
    (ok new-inspection-id)
  )
)

(define-public (create-work-order
    (lift-id uint)
    (priority uint)
    (description (string-ascii 256))
    (scheduled-date uint))
  (let
    (
      (new-work-order-id (+ (var-get work-order-nonce) u1))
    )
    (asserts! (is-some (map-get? lifts { lift-id: lift-id })) err-not-found)
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (is-technician-certified tx-sender)) err-unauthorized)
    
    (map-set work-orders
      { work-order-id: new-work-order-id }
      {
        lift-id: lift-id,
        priority: priority,
        description: description,
        status: status-pending-inspection,
        assigned-technician: none,
        created-date: block-height,
        scheduled-date: scheduled-date,
        completion-date: none
      }
    )
    
    (var-set work-order-nonce new-work-order-id)
    (ok new-work-order-id)
  )
)

(define-public (record-repair
    (lift-id uint)
    (work-order-id uint)
    (issue-description (string-ascii 256))
    (repair-actions (string-ascii 256))
    (parts-used (string-ascii 256))
    (start-date uint)
    (completion-date uint)
    (cost uint))
  (let
    (
      (new-repair-id (+ (var-get repair-nonce) u1))
      (lift (unwrap! (map-get? lifts { lift-id: lift-id }) err-not-found))
      (metrics (unwrap! (map-get? lift-metrics { lift-id: lift-id }) err-not-found))
    )
    (asserts! (is-technician-certified tx-sender) err-unauthorized)
    
    (map-set repairs
      { repair-id: new-repair-id }
      {
        lift-id: lift-id,
        work-order-id: work-order-id,
        issue-description: issue-description,
        repair-actions: repair-actions,
        parts-used: parts-used,
        technician: tx-sender,
        start-date: start-date,
        completion-date: completion-date,
        cost: cost,
        recorded-at: block-height
      }
    )
    
    (map-set lift-metrics
      { lift-id: lift-id }
      (merge metrics {
        total-repairs: (+ (get total-repairs metrics) u1),
        total-maintenance-cost: (+ (get total-maintenance-cost metrics) cost),
        last-failure-date: start-date
      })
    )
    
    (var-set repair-nonce new-repair-id)
    (ok new-repair-id)
  )
)

(define-public (assign-work-order (work-order-id uint) (technician principal))
  (let
    (
      (work-order (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-technician-certified technician) err-unauthorized)
    
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order { assigned-technician: (some technician) })
    )
    (ok true)
  )
)

(define-public (complete-work-order (work-order-id uint))
  (let
    (
      (work-order (unwrap! (map-get? work-orders { work-order-id: work-order-id }) err-not-found))
    )
    (asserts! (is-technician-certified tx-sender) err-unauthorized)
    
    (map-set work-orders
      { work-order-id: work-order-id }
      (merge work-order {
        status: status-operational,
        completion-date: (some block-height)
      })
    )
    (ok true)
  )
)

(define-public (register-technician
    (technician principal)
    (certification-number (string-ascii 64))
    (certification-type (string-ascii 64))
    (expiration-date uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set technician-certifications
      { technician: technician }
      {
        certification-number: certification-number,
        certification-type: certification-type,
        expiration-date: expiration-date,
        verified: true,
        issued-date: block-height
      }
    )
    (ok true)
  )
)

(define-public (update-lift-status (lift-id uint) (new-status uint))
  (let
    (
      (lift (unwrap! (map-get? lifts { lift-id: lift-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner)
                  (is-technician-certified tx-sender)) err-unauthorized)
    
    (map-set lifts
      { lift-id: lift-id }
      (merge lift { status: new-status })
    )
    (ok true)
  )
)

(define-public (record-compliance
    (lift-id uint)
    (compliance-type (string-ascii 64))
    (status bool)
    (notes (string-ascii 256)))
  (let
    (
      (compliance-counter (default-to { count: u0 } (map-get? compliance-counters { lift-id: lift-id })))
      (new-record-id (+ (get count compliance-counter) u1))
    )
    (asserts! (is-some (map-get? lifts { lift-id: lift-id })) err-not-found)
    (asserts! (or (is-eq tx-sender contract-owner)
                  (is-technician-certified tx-sender)) err-unauthorized)
    
    (map-set compliance-records
      { lift-id: lift-id, record-id: new-record-id }
      {
        compliance-type: compliance-type,
        status: status,
        verification-date: block-height,
        verifier: tx-sender,
        notes: notes
      }
    )
    
    (map-set compliance-counters
      { lift-id: lift-id }
      { count: new-record-id }
    )
    
    (ok new-record-id)
  )
)

(define-public (update-lift-cycles (lift-id uint) (cycles uint))
  (let
    (
      (lift (unwrap! (map-get? lifts { lift-id: lift-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner)
                  (is-technician-certified tx-sender)) err-unauthorized)
    
    (map-set lifts
      { lift-id: lift-id }
      (merge lift { total-cycles: cycles })
    )
    (ok true)
  )
)

(define-public (decommission-lift (lift-id uint))
  (let
    (
      (lift (unwrap! (map-get? lifts { lift-id: lift-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set lifts
      { lift-id: lift-id }
      (merge lift { status: status-decommissioned })
    )
    (ok true)
  )
)


;; title: wheelchair-lift-maintenance-coordinator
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

