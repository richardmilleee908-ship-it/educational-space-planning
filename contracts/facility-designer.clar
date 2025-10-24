;; title: facility-designer
;; version: 1.0.0
;; summary: Educational facility design platform
;; description: Manages enrollment forecasting, classroom allocation, furniture selection, and layout optimization for educational space planners

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-space (err u102))
(define-constant err-invalid-allocation (err u103))

(define-data-var project-nonce uint u0)

(define-map projects
  { project-id: uint }
  {
    facility: principal,
    project-name: (string-ascii 100),
    total-square-feet: uint,
    allocated-square-feet: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map enrollment-forecasts
  { project-id: uint }
  {
    projected-students: uint,
    forecast-year: uint,
    growth-rate: uint
  }
)

(define-map classroom-allocations
  { project-id: uint, room-index: uint }
  {
    room-type: (string-ascii 50),
    capacity: uint,
    square-feet: uint
  }
)

(define-map furniture-selections
  { project-id: uint, furniture-index: uint }
  {
    furniture-type: (string-ascii 50),
    quantity: uint,
    unit-cost: uint
  }
)

(define-public (create-project (facility principal) (project-name (string-ascii 100)) (total-sqft uint))
  (let
    (
      (proj-id (+ (var-get project-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set projects
      { project-id: proj-id }
      {
        facility: facility,
        project-name: project-name,
        total-square-feet: total-sqft,
        allocated-square-feet: u0,
        status: "planning",
        created-at: stacks-block-height
      }
    )
    (var-set project-nonce proj-id)
    (ok proj-id)
  )
)

(define-public (set-enrollment-forecast (project-id uint) (students uint) (year uint) (growth uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set enrollment-forecasts
      { project-id: project-id }
      {
        projected-students: students,
        forecast-year: year,
        growth-rate: growth
      }
    )
    (ok true)
  )
)

(define-public (allocate-classroom (project-id uint) (room-index uint) (room-type (string-ascii 50)) (capacity uint) (sqft uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (new-allocated (+ (get allocated-square-feet project) sqft))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-allocated (get total-square-feet project)) err-insufficient-space)
    (map-set classroom-allocations
      { project-id: project-id, room-index: room-index }
      {
        room-type: room-type,
        capacity: capacity,
        square-feet: sqft
      }
    )
    (map-set projects
      { project-id: project-id }
      (merge project { allocated-square-feet: new-allocated })
    )
    (ok true)
  )
)

(define-public (select-furniture (project-id uint) (furniture-index uint) (furniture-type (string-ascii 50)) (quantity uint) (unit-cost uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set furniture-selections
      { project-id: project-id, furniture-index: furniture-index }
      {
        furniture-type: furniture-type,
        quantity: quantity,
        unit-cost: unit-cost
      }
    )
    (ok true)
  )
)

(define-public (finalize-design (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set projects
      { project-id: project-id }
      (merge project { status: "finalized" })
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

(define-read-only (get-enrollment-forecast (project-id uint))
  (ok (map-get? enrollment-forecasts { project-id: project-id }))
)

(define-read-only (get-classroom-allocation (project-id uint) (room-index uint))
  (ok (map-get? classroom-allocations { project-id: project-id, room-index: room-index }))
)

(define-read-only (get-furniture-selection (project-id uint) (furniture-index uint))
  (ok (map-get? furniture-selections { project-id: project-id, furniture-index: furniture-index }))
)
