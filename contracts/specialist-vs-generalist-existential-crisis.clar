;; Specialist vs Generalist Existential Crisis Contract
;; A smart contract for tracking and evaluating developer skills,
;; questioning whether being a generalist or specialist is more valuable

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-value (err u103))
(define-constant err-unauthorized (err u104))

;; Minimum and maximum values for metrics
(define-constant min-skill-level u1)
(define-constant max-skill-level u100)
(define-constant crisis-threshold u70)

;; Data Variables
(define-data-var total-developers uint u0)
(define-data-var total-skills-registered uint u0)
(define-data-var global-crisis-level uint u0)

;; Data Maps

;; Developer profile with breadth vs depth metrics
(define-map developers
  principal
  {
    username: (string-ascii 50),
    total-skills: uint,
    breadth-score: uint,
    depth-score: uint,
    career-type: (string-ascii 20),
    crisis-level: uint,
    last-updated: uint,
    active: bool
  }
)

;; Individual skills for each developer
(define-map developer-skills
  { developer: principal, skill-id: uint }
  {
    skill-name: (string-ascii 50),
    proficiency: uint,
    years-experience: uint,
    last-used: uint,
    is-primary: bool
  }
)

;; Skill categories and their market value
(define-map skill-categories
  (string-ascii 50)
  {
    category-name: (string-ascii 50),
    market-demand: uint,
    specialist-bonus: uint,
    generalist-bonus: uint
  }
)

;; Career path evaluations
(define-map career-evaluations
  principal
  {
    generalist-score: uint,
    specialist-score: uint,
    recommended-path: (string-ascii 20),
    evaluation-date: uint,
    confidence-level: uint
  }
)

;; Private Functions

(define-private (calculate-breadth-score (total-skills uint))
  (if (> total-skills u20)
    u100
    (* total-skills u5)
  )
)

(define-private (calculate-depth-score (avg-proficiency uint))
  (if (> avg-proficiency max-skill-level)
    max-skill-level
    avg-proficiency
  )
)

(define-private (calculate-crisis-level (breadth uint) (depth uint))
  (let
    (
      (balance-diff (if (> breadth depth)
        (- breadth depth)
        (- depth breadth)
      ))
      (imbalance-factor (/ (* balance-diff u100) (+ breadth depth)))
    )
    (if (> imbalance-factor u50)
      (+ imbalance-factor u20)
      imbalance-factor
    )
  )
)

;; Public Functions

;; Register a new developer
(define-public (register-developer (username (string-ascii 50)))
  (let
    (
      (developer tx-sender)
    )
    (asserts! (is-none (map-get? developers developer)) err-already-exists)
    (ok (begin
      (map-set developers
        developer
        {
          username: username,
          total-skills: u0,
          breadth-score: u0,
          depth-score: u0,
          career-type: "undecided",
          crisis-level: u0,
          last-updated: burn-block-height,
          active: true
        }
      )
      (var-set total-developers (+ (var-get total-developers) u1))
    ))
  )
)

;; Add a skill to developer profile
(define-public (add-skill 
    (skill-id uint)
    (skill-name (string-ascii 50))
    (proficiency uint)
    (years-experience uint)
    (is-primary bool)
  )
  (let
    (
      (developer tx-sender)
      (developer-data (unwrap! (map-get? developers developer) err-not-found))
    )
    (asserts! (and (>= proficiency min-skill-level) (<= proficiency max-skill-level)) err-invalid-value)
    (asserts! (is-none (map-get? developer-skills { developer: developer, skill-id: skill-id })) err-already-exists)
    
    (ok (begin
      (map-set developer-skills
        { developer: developer, skill-id: skill-id }
        {
          skill-name: skill-name,
          proficiency: proficiency,
          years-experience: years-experience,
          last-used: burn-block-height,
          is-primary: is-primary
        }
      )
      (map-set developers
        developer
        (merge developer-data { 
          total-skills: (+ (get total-skills developer-data) u1),
          last-updated: burn-block-height
        })
      )
      (var-set total-skills-registered (+ (var-get total-skills-registered) u1))
      true
    ))
  )
)

;; Update skill proficiency
(define-public (update-skill-proficiency (skill-id uint) (new-proficiency uint))
  (let
    (
      (developer tx-sender)
      (skill-data (unwrap! (map-get? developer-skills { developer: developer, skill-id: skill-id }) err-not-found))
    )
    (asserts! (and (>= new-proficiency min-skill-level) (<= new-proficiency max-skill-level)) err-invalid-value)
    
    (ok (map-set developer-skills
      { developer: developer, skill-id: skill-id }
      (merge skill-data { 
        proficiency: new-proficiency,
        last-used: burn-block-height
      })
    ))
  )
)

;; Calculate and update developer metrics
(define-public (update-developer-metrics)
  (let
    (
      (developer tx-sender)
      (developer-data (unwrap! (map-get? developers developer) err-not-found))
      (total-skills (get total-skills developer-data))
      (breadth (calculate-breadth-score total-skills))
      (depth (get depth-score developer-data))
      (crisis (calculate-crisis-level breadth depth))
    )
    (ok (map-set developers
      developer
      (merge developer-data {
        breadth-score: breadth,
        crisis-level: crisis,
        last-updated: burn-block-height
      })
    ))
  )
)

;; Set career type (specialist or generalist)
(define-public (set-career-type (career-type (string-ascii 20)))
  (let
    (
      (developer tx-sender)
      (developer-data (unwrap! (map-get? developers developer) err-not-found))
    )
    (ok (map-set developers
      developer
      (merge developer-data { 
        career-type: career-type,
        last-updated: burn-block-height
      })
    ))
  )
)

;; Evaluate career path recommendation
(define-public (evaluate-career-path)
  (let
    (
      (developer tx-sender)
      (developer-data (unwrap! (map-get? developers developer) err-not-found))
      (breadth (get breadth-score developer-data))
      (depth (get depth-score developer-data))
      (generalist-score (+ breadth (/ depth u2)))
      (specialist-score (+ depth (/ breadth u2)))
      (recommended (if (> generalist-score specialist-score) "generalist" "specialist"))
      (score-diff (if (> generalist-score specialist-score)
        (- generalist-score specialist-score)
        (- specialist-score generalist-score)
      ))
      (confidence (if (> score-diff u30) u80 u50))
    )
    (ok (begin
      (map-set career-evaluations
        developer
        {
          generalist-score: generalist-score,
          specialist-score: specialist-score,
          recommended-path: recommended,
          evaluation-date: burn-block-height,
          confidence-level: confidence
        }
      )
      recommended
    ))
  )
)

;; Read-only functions

(define-read-only (get-developer-info (developer principal))
  (ok (unwrap! (map-get? developers developer) err-not-found))
)

(define-read-only (get-skill-info (developer principal) (skill-id uint))
  (ok (unwrap! (map-get? developer-skills { developer: developer, skill-id: skill-id }) err-not-found))
)

(define-read-only (get-career-evaluation (developer principal))
  (ok (unwrap! (map-get? career-evaluations developer) err-not-found))
)

(define-read-only (get-total-developers)
  (ok (var-get total-developers))
)

(define-read-only (get-total-skills)
  (ok (var-get total-skills-registered))
)

(define-read-only (is-in-crisis (developer principal))
  (let
    (
      (developer-data (unwrap! (map-get? developers developer) err-not-found))
      (crisis-level (get crisis-level developer-data))
    )
    (ok (>= crisis-level crisis-threshold))
  )
)


