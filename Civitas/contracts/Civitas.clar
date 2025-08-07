;; Civitas - Community Consensus Platform
;; A Bitcoin-secured platform for community decision-making and social coordination

;; Constants
(define-constant PLATFORM_ADMIN tx-sender)
(define-constant ERR_UNAUTHORIZED_ACCESS (err u200))
(define-constant ERR_DECISION_NOT_FOUND (err u201))
(define-constant ERR_VOTE_ALREADY_CAST (err u202))
(define-constant ERR_DECISION_PERIOD_ENDED (err u203))
(define-constant ERR_INSUFFICIENT_STANDING (err u204))
(define-constant ERR_INVALID_DECISION_DURATION (err u205))

;; Data Variables
(define-data-var decision-counter uint u0)
(define-data-var min-standing-to-propose uint u100)
(define-data-var decision-duration uint u1008) ;; ~1 week in blocks

;; Data Maps
(define-map community-decisions
  uint
  {
    subject: (string-ascii 100),
    details: (string-ascii 500),
    initiator: principal,
    launch-block: uint,
    deadline-block: uint,
    support-votes: uint,
    oppose-votes: uint,
    implemented: bool,
    category: (string-ascii 20) ;; "governance", "community", "treasury"
  }
)

(define-map member-votes
  {decision-id: uint, member: principal}
  {position: bool, influence: uint}
)

(define-map member-standing
  principal
  uint
)

(define-map member-profiles
  principal
  {
    display-name: (string-ascii 50),
    about: (string-ascii 200),
    registration-block: uint,
    contribution-count: uint
  }
)

(define-map community-posts
  uint
  {
    contributor: principal,
    message: (string-ascii 500),
    created-at: uint,
    endorsements: uint,
    linked-decision: (optional uint)
  }
)

(define-data-var contribution-counter uint u0)

;; Standing Management
(define-public (initialize-standing (amount uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_ADMIN) ERR_UNAUTHORIZED_ACCESS)
    (map-set member-standing tx-sender amount)
    (ok true)
  )
)

(define-private (grant-standing (member principal) (amount uint))
  (let ((current-standing (default-to u0 (map-get? member-standing member))))
    (map-set member-standing member (+ current-standing amount))
    true
  )
)

(define-read-only (get-member-standing (member principal))
  (default-to u0 (map-get? member-standing member))
)

;; Member Profile Management
(define-public (register-profile (display-name (string-ascii 50)) (about (string-ascii 200)))
  (let ((current-block stacks-block-height))
    (begin
      (map-set member-profiles tx-sender {
        display-name: display-name,
        about: about,
        registration-block: current-block,
        contribution-count: u0
      })
      (map-set member-standing tx-sender u10) ;; Starting standing
      (ok true)
    )
  )
)

(define-read-only (get-member-profile (member principal))
  (map-get? member-profiles member)
)

;; Decision System
(define-public (initiate-decision 
  (subject (string-ascii 100)) 
  (details (string-ascii 500))
  (category (string-ascii 20)))
  (let (
    (decision-id (+ (var-get decision-counter) u1))
    (member-standing-score (get-member-standing tx-sender))
    (launch-block stacks-block-height)
    (deadline-block (+ stacks-block-height (var-get decision-duration)))
  )
    (asserts! (>= member-standing-score (var-get min-standing-to-propose)) ERR_INSUFFICIENT_STANDING)
    (map-set community-decisions decision-id {
      subject: subject,
      details: details,
      initiator: tx-sender,
      launch-block: launch-block,
      deadline-block: deadline-block,
      support-votes: u0,
      oppose-votes: u0,
      implemented: false,
      category: category
    })
    (var-set decision-counter decision-id)
    (ok decision-id)
  )
)

(define-public (cast-vote (decision-id uint) (position bool))
  (let (
    (decision (unwrap! (map-get? community-decisions decision-id) ERR_DECISION_NOT_FOUND))
    (voter-standing (get-member-standing tx-sender))
    (current-block stacks-block-height)
  )
    (asserts! (<= current-block (get deadline-block decision)) ERR_DECISION_PERIOD_ENDED)
    (asserts! (is-none (map-get? member-votes {decision-id: decision-id, member: tx-sender})) ERR_VOTE_ALREADY_CAST)
    
    ;; Record the vote
    (map-set member-votes {decision-id: decision-id, member: tx-sender} {position: position, influence: voter-standing})
    
    ;; Update decision vote tallies
    (map-set community-decisions decision-id 
      (if position
        (merge decision {support-votes: (+ (get support-votes decision) voter-standing)})
        (merge decision {oppose-votes: (+ (get oppose-votes decision) voter-standing)})
      )
    )
    
    ;; Award participation standing
    (grant-standing tx-sender u1)
    (ok true)
  )
)

;; Community Features
(define-public (publish-contribution (message (string-ascii 500)) (linked-decision (optional uint)))
  (let (
    (contribution-id (+ (var-get contribution-counter) u1))
    (member-profile (unwrap! (get-member-profile tx-sender) (err u206)))
  )
    (map-set community-posts contribution-id {
      contributor: tx-sender,
      message: message,
      created-at: stacks-block-height,
      endorsements: u0,
      linked-decision: linked-decision
    })
    
    ;; Update member's contribution count
    (map-set member-profiles tx-sender (merge member-profile {contribution-count: (+ (get contribution-count member-profile) u1)}))
    
    (var-set contribution-counter contribution-id)
    (grant-standing tx-sender u2) ;; Award standing for contributing
    (ok contribution-id)
  )
)

(define-public (endorse-contribution (contribution-id uint))
  (let ((contribution (unwrap! (map-get? community-posts contribution-id) (err u207))))
    (map-set community-posts contribution-id (merge contribution {endorsements: (+ (get endorsements contribution) u1)}))
    (grant-standing (get contributor contribution) u1) ;; Award standing to contribution author
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-decision (decision-id uint))
  (map-get? community-decisions decision-id)
)

(define-read-only (get-member-vote (decision-id uint) (member principal))
  (map-get? member-votes {decision-id: decision-id, member: member})
)

(define-read-only (get-contribution (contribution-id uint))
  (map-get? community-posts contribution-id)
)

(define-read-only (get-decision-count)
  (var-get decision-counter)
)

(define-read-only (get-contribution-count)
  (var-get contribution-counter)
)

;; Administrative functions
(define-public (update-min-standing (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_ADMIN) ERR_UNAUTHORIZED_ACCESS)
    (ok (var-set min-standing-to-propose new-minimum))
  )
)

(define-public (update-decision-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_ADMIN) ERR_UNAUTHORIZED_ACCESS)
    (asserts! (> new-duration u0) ERR_INVALID_DECISION_DURATION)
    (ok (var-set decision-duration new-duration))
  )
)