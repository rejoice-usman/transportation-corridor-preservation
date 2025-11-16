
(define-map corridor-routes
  { route-id: uint }
  {
    route-name: (string-ascii 100),
    description: (string-ascii 200),
    total-length: uint,
    current-priority: (string-ascii 20),
    identified-by: principal,
    status: (string-ascii 20)
  }
)

(define-map right-of-way-parcels
  { parcel-id: uint }
  {
    route-id: uint,
    parcel-location: (string-ascii 100),
    parcel-size: uint,
    owner: principal,
    protection-status: (string-ascii 20),
    acquisition-priority: uint
  }
)

(define-map environmental-assessments
  { assessment-id: uint }
  {
    route-id: uint,
    assessment-type: (string-ascii 50),
    findings: (string-ascii 200),
    environmental-score: uint,
    mitigation-required: bool,
    assessment-date: uint
  }
)

(define-map community-engagement-records
  { engagement-id: uint }
  {
    route-id: uint,
    stakeholder-name: (string-ascii 50),
    engagement-type: (string-ascii 30),
    feedback: (string-ascii 150),
    support-level: (string-ascii 20)
  }
)

(define-data-var route-counter uint u0)
(define-data-var parcel-counter uint u0)
(define-data-var assessment-counter uint u0)
(define-data-var engagement-counter uint u0)
(define-data-var planning-director principal tx-sender)

(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-ROUTE-NOT-FOUND (err u404))
(define-constant ERR-PARCEL-NOT-FOUND (err u405))
(define-constant ERR-INVALID-LENGTH (err u400))
(define-constant ERR-ROUTE-EXISTS (err u409))

(define-public (identify-corridor-route (route-name (string-ascii 100)) (description (string-ascii 200)) (total-length uint))
  (begin
    (asserts! (is-eq tx-sender (var-get planning-director)) ERR-UNAUTHORIZED)
    (asserts! (> total-length u0) ERR-INVALID-LENGTH)
    (let ((route-id (var-get route-counter)))
      (map-set corridor-routes
        { route-id: route-id }
        {
          route-name: route-name,
          description: description,
          total-length: total-length,
          current-priority: "pending",
          identified-by: tx-sender,
          status: "identified"
        }
      )
      (var-set route-counter (+ route-id u1))
      (ok route-id)
    )
  )
)

(define-public (register-right-of-way-parcel (route-id uint) (parcel-location (string-ascii 100)) (parcel-size uint) (owner principal) (acquisition-priority uint))
  (let ((route (map-get? corridor-routes { route-id: route-id })))
    (match route
      route-data
        (begin
          (asserts! (is-eq tx-sender (var-get planning-director)) ERR-UNAUTHORIZED)
          (let ((parcel-id (var-get parcel-counter)))
            (map-set right-of-way-parcels
              { parcel-id: parcel-id }
              {
                route-id: route-id,
                parcel-location: parcel-location,
                parcel-size: parcel-size,
                owner: owner,
                protection-status: "pending",
                acquisition-priority: acquisition-priority
              }
            )
            (var-set parcel-counter (+ parcel-id u1))
            (ok parcel-id)
          )
        )
      ERR-ROUTE-NOT-FOUND
    )
  )
)

(define-public (conduct-environmental-assessment (route-id uint) (assessment-type (string-ascii 50)) (findings (string-ascii 200)) (environmental-score uint) (mitigation-required bool))
  (begin
    (asserts! (is-eq tx-sender (var-get planning-director)) ERR-UNAUTHORIZED)
    (asserts! (<= environmental-score u100) ERR-INVALID-LENGTH)
    (let ((assessment-id (var-get assessment-counter)))
      (map-set environmental-assessments
        { assessment-id: assessment-id }
        {
          route-id: route-id,
          assessment-type: assessment-type,
          findings: findings,
          environmental-score: environmental-score,
          mitigation-required: mitigation-required,
          assessment-date: u0
        }
      )
      (var-set assessment-counter (+ assessment-id u1))
      (ok assessment-id)
    )
  )
)

(define-public (record-community-engagement (route-id uint) (stakeholder-name (string-ascii 50)) (engagement-type (string-ascii 30)) (feedback (string-ascii 150)) (support-level (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender (var-get planning-director)) ERR-UNAUTHORIZED)
    (let ((engagement-id (var-get engagement-counter)))
      (map-set community-engagement-records
        { engagement-id: engagement-id }
        {
          route-id: route-id,
          stakeholder-name: stakeholder-name,
          engagement-type: engagement-type,
          feedback: feedback,
          support-level: support-level
        }
      )
      (var-set engagement-counter (+ engagement-id u1))
      (ok engagement-id)
    )
  )
)

(define-public (update-parcel-protection-status (parcel-id uint) (new-status (string-ascii 20)))
  (let ((parcel (map-get? right-of-way-parcels { parcel-id: parcel-id })))
    (match parcel
      parcel-data
        (begin
          (asserts! (is-eq tx-sender (var-get planning-director)) ERR-UNAUTHORIZED)
          (map-set right-of-way-parcels
            { parcel-id: parcel-id }
            (merge parcel-data { protection-status: new-status })
          )
          (ok true)
        )
      ERR-PARCEL-NOT-FOUND
    )
  )
)

(define-read-only (get-corridor-route (route-id uint))
  (map-get? corridor-routes { route-id: route-id })
)

(define-read-only (get-right-of-way-parcel (parcel-id uint))
  (map-get? right-of-way-parcels { parcel-id: parcel-id })
)

(define-read-only (get-environmental-assessment (assessment-id uint))
  (map-get? environmental-assessments { assessment-id: assessment-id })
)

(define-read-only (get-community-engagement (engagement-id uint))
  (map-get? community-engagement-records { engagement-id: engagement-id })
)

(define-read-only (get-route-count)
  (var-get route-counter)
)

