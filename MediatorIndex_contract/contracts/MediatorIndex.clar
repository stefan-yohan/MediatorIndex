;; title: MediatorIndex
;; version: 1.0.0
;; summary: Mediator reputation oracle for blockchain dispute resolution
;; description: Tracks dispute resolution impartiality, precedent consistency,
;;              and party satisfaction across blockchain mediation cases.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-MEDIATOR-NOT-FOUND (err u101))
(define-constant ERR-CASE-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-REGISTERED (err u103))
(define-constant ERR-INVALID-RATING (err u104))
(define-constant ERR-ALREADY-RATED (err u105))
(define-constant ERR-NOT-CASE-PARTY (err u106))
(define-constant ERR-CASE-NOT-RESOLVED (err u107))
(define-constant ERR-INVALID-PARAMETERS (err u108))

;; Data Variables
(define-data-var next-case-id uint u1)
(define-data-var total-mediators uint u0)

;; Data Maps

;; Mediator profiles with reputation metrics
(define-map mediators
  principal
  {
    registered-at: uint,
    total-cases: uint,
    resolved-cases: uint,
    total-impartiality-score: uint,
    total-consistency-score: uint,
    total-satisfaction-score: uint,
    active: bool
  }
)

;; Individual mediation cases
(define-map cases
  uint
  {
    mediator: principal,
    party-a: principal,
    party-b: principal,
    created-at: uint,
    resolved-at: (optional uint),
    case-type: (string-ascii 50),
    status: (string-ascii 20),
    precedent-reference: (optional uint)
  }
)

;; Case ratings from parties
(define-map case-ratings
  { case-id: uint, party: principal }
  {
    impartiality: uint,
    consistency: uint,
    satisfaction: uint,
    rated-at: uint,
    comments: (optional (string-utf8 500))
  }
)

;; Track which parties have rated which cases
(define-map party-rated
  { case-id: uint, party: principal }
  bool
)

;; Public Functions

;; Register as a mediator
(define-public (register-mediator)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? mediators caller)) ERR-ALREADY-REGISTERED)
    (map-set mediators caller
      {
        registered-at: stacks-block-height,
        total-cases: u0,
        resolved-cases: u0,
        total-impartiality-score: u0,
        total-consistency-score: u0,
        total-satisfaction-score: u0,
        active: true
      }
    )
    (var-set total-mediators (+ (var-get total-mediators) u1))
    (ok true)
  )
)

;; Toggle mediator active status
(define-public (toggle-mediator-status)
  (let
    (
      (caller tx-sender)
      (mediator-data (unwrap! (map-get? mediators caller) ERR-MEDIATOR-NOT-FOUND))
    )
    (map-set mediators caller
      (merge mediator-data { active: (not (get active mediator-data)) })
    )
    (ok true)
  )
)

;; Create a new mediation case
(define-public (create-case
    (party-a principal)
    (party-b principal)
    (case-type (string-ascii 50))
    (precedent-ref (optional uint))
  )
  (let
    (
      (mediator tx-sender)
      (case-id (var-get next-case-id))
      (mediator-data (unwrap! (map-get? mediators mediator) ERR-MEDIATOR-NOT-FOUND))
    )
    (asserts! (get active mediator-data) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq party-a party-b)) ERR-INVALID-PARAMETERS)

    (map-set cases case-id
      {
        mediator: mediator,
        party-a: party-a,
        party-b: party-b,
        created-at: stacks-block-height,
        resolved-at: none,
        case-type: case-type,
        status: "open",
        precedent-reference: precedent-ref
      }
    )

    ;; Update mediator's case count
    (map-set mediators mediator
      (merge mediator-data { total-cases: (+ (get total-cases mediator-data) u1) })
    )

    (var-set next-case-id (+ case-id u1))
    (ok case-id)
  )
)

;; Resolve a mediation case
(define-public (resolve-case (case-id uint))
  (let
    (
      (case-data (unwrap! (map-get? cases case-id) ERR-CASE-NOT-FOUND))
      (mediator (get mediator case-data))
      (mediator-data (unwrap! (map-get? mediators mediator) ERR-MEDIATOR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender mediator) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status case-data) "open") ERR-INVALID-PARAMETERS)

    (map-set cases case-id
      (merge case-data
        {
          resolved-at: (some stacks-block-height),
          status: "resolved"
        }
      )
    )

    ;; Update mediator's resolved cases count
    (map-set mediators mediator
      (merge mediator-data
        { resolved-cases: (+ (get resolved-cases mediator-data) u1) }
      )
    )

    (ok true)
  )
)

;; Submit rating for a resolved case (only parties can rate)
(define-public (submit-rating
    (case-id uint)
    (impartiality uint)
    (consistency uint)
    (satisfaction uint)
    (comments (optional (string-utf8 500)))
  )
  (let
    (
      (caller tx-sender)
      (case-data (unwrap! (map-get? cases case-id) ERR-CASE-NOT-FOUND))
      (mediator (get mediator case-data))
      (mediator-data (unwrap! (map-get? mediators mediator) ERR-MEDIATOR-NOT-FOUND))
      (party-a (get party-a case-data))
      (party-b (get party-b case-data))
    )
    ;; Validate caller is a party in the case
    (asserts! (or (is-eq caller party-a) (is-eq caller party-b)) ERR-NOT-CASE-PARTY)

    ;; Validate case is resolved
    (asserts! (is-eq (get status case-data) "resolved") ERR-CASE-NOT-RESOLVED)

    ;; Validate ratings are in range (1-100)
    (asserts! (and (>= impartiality u1) (<= impartiality u100)) ERR-INVALID-RATING)
    (asserts! (and (>= consistency u1) (<= consistency u100)) ERR-INVALID-RATING)
    (asserts! (and (>= satisfaction u1) (<= satisfaction u100)) ERR-INVALID-RATING)

    ;; Check if party already rated
    (asserts! (is-none (map-get? party-rated { case-id: case-id, party: caller }))
              ERR-ALREADY-RATED)

    ;; Record the rating
    (map-set case-ratings
      { case-id: case-id, party: caller }
      {
        impartiality: impartiality,
        consistency: consistency,
        satisfaction: satisfaction,
        rated-at: stacks-block-height,
        comments: comments
      }
    )

    ;; Mark party as having rated
    (map-set party-rated { case-id: case-id, party: caller } true)

    ;; Update mediator's cumulative scores
    (map-set mediators mediator
      (merge mediator-data
        {
          total-impartiality-score: (+ (get total-impartiality-score mediator-data) impartiality),
          total-consistency-score: (+ (get total-consistency-score mediator-data) consistency),
          total-satisfaction-score: (+ (get total-satisfaction-score mediator-data) satisfaction)
        }
      )
    )

    (ok true)
  )
)

;; Read-only functions

;; Get mediator profile and reputation
(define-read-only (get-mediator (mediator principal))
  (ok (map-get? mediators mediator))
)

;; Get case details
(define-read-only (get-case (case-id uint))
  (ok (map-get? cases case-id))
)

;; Get case rating from a specific party
(define-read-only (get-case-rating (case-id uint) (party principal))
  (ok (map-get? case-ratings { case-id: case-id, party: party }))
)

;; Check if party has rated a case
(define-read-only (has-party-rated (case-id uint) (party principal))
  (ok (default-to false (map-get? party-rated { case-id: case-id, party: party })))
)

;; Calculate average impartiality score for a mediator
(define-read-only (get-average-impartiality (mediator principal))
  (match (map-get? mediators mediator)
    mediator-data
      (let
        (
          (total-ratings (* (get resolved-cases mediator-data) u2))
        )
        (if (> total-ratings u0)
          (ok (some (/ (get total-impartiality-score mediator-data) total-ratings)))
          (ok none)
        )
      )
    (ok none)
  )
)

;; Calculate average consistency score for a mediator
(define-read-only (get-average-consistency (mediator principal))
  (match (map-get? mediators mediator)
    mediator-data
      (let
        (
          (total-ratings (* (get resolved-cases mediator-data) u2))
        )
        (if (> total-ratings u0)
          (ok (some (/ (get total-consistency-score mediator-data) total-ratings)))
          (ok none)
        )
      )
    (ok none)
  )
)

;; Calculate average satisfaction score for a mediator
(define-read-only (get-average-satisfaction (mediator principal))
  (match (map-get? mediators mediator)
    mediator-data
      (let
        (
          (total-ratings (* (get resolved-cases mediator-data) u2))
        )
        (if (> total-ratings u0)
          (ok (some (/ (get total-satisfaction-score mediator-data) total-ratings)))
          (ok none)
        )
      )
    (ok none)
  )
)

;; Get overall reputation score (average of all three metrics)
(define-read-only (get-overall-reputation (mediator principal))
  (match (map-get? mediators mediator)
    mediator-data
      (let
        (
          (total-ratings (* (get resolved-cases mediator-data) u2))
          (total-score (+
            (get total-impartiality-score mediator-data)
            (+ (get total-consistency-score mediator-data)
               (get total-satisfaction-score mediator-data))
          ))
        )
        (if (> total-ratings u0)
          (ok (some (/ total-score (* total-ratings u3))))
          (ok none)
        )
      )
    (ok none)
  )
)

;; Get total number of mediators
(define-read-only (get-total-mediators)
  (ok (var-get total-mediators))
)

;; Get next case ID
(define-read-only (get-next-case-id)
  (ok (var-get next-case-id))
)
