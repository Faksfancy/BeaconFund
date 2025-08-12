;; Beacon Fund - A decentralized humanitarian aid distribution system
;; Manages resource allocation, stakeholder verification, and transparent fund distribution
;; for emergency response and humanitarian assistance operations.

;; Error constants
;;
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_INVALID_AMOUNT (err u2))
(define-constant ERR_INSUFFICIENT_RESOURCES (err u3))
(define-constant ERR_STAKEHOLDER_NOT_FOUND (err u4))
(define-constant ERR_STAKEHOLDER_EXISTS (err u5))
(define-constant ERR_NOT_CONFIRMED (err u8))
(define-constant ERR_UNCHANGED_STATE (err u9))
(define-constant resource-lockup-period u86400) ;; 24 hours in seconds

;; State variables
;;
(define-data-var total-resource-pool uint u0)
(define-data-var protocol-guardian principal tx-sender)
(define-data-var minimum-contribution uint u1)
(define-data-var maximum-contribution uint u1000000000)
(define-data-var protocol-active bool false)

;; Data mappings
(define-map contributor-ledger principal uint)
(define-map verified-stakeholders principal uint)
(define-map resource-claim-timestamps principal uint)

;; Private helper functions
(define-private (execute-resource-transfer (stakeholder-data {stakeholder: principal, allocation: uint}))
  (let ((stakeholder (get stakeholder stakeholder-data))
        (allocation (get allocation stakeholder-data)))
    (try! (as-contract (stx-transfer? allocation tx-sender stakeholder)))
    (print {event: "resource-deployed", stakeholder: stakeholder, amount: allocation})
    (ok true)
  )
)

;; Public interface functions
;;
(define-public (contribute-resources (amount uint))
  (if (and (not (var-get protocol-active))
           (>= amount (var-get minimum-contribution))
           (<= amount (var-get maximum-contribution)))
    (begin
      (map-set contributor-ledger tx-sender (+ (get-contribution-amount tx-sender) amount))
      (var-set total-resource-pool (+ (var-get total-resource-pool) amount))
      (print {event: "resources-contributed", contributor: tx-sender, amount: amount})
      (ok amount)
    )
    (err u100) ;; Error: Invalid contribution or protocol suspended
  )
)

(define-public (register-stakeholder (stakeholder principal) (allocation uint))
  (if (and (is-eq tx-sender (var-get protocol-guardian))
           (is-none (map-get? verified-stakeholders stakeholder))
           (> allocation u0))
    (begin
      (map-set verified-stakeholders stakeholder allocation)
      (print {event: "stakeholder-verified", stakeholder: stakeholder, allocation: allocation})
      (ok (tuple (stakeholder stakeholder) (allocation allocation)))
    )
    (err u101) ;; Error: Unauthorized or invalid parameters
  )
)

(define-public (claim-resources (amount uint))
  (let (
    (stakeholder-allocation (default-to u0 (map-get? verified-stakeholders tx-sender)))
    (last-claim-timestamp (default-to u0 (map-get? resource-claim-timestamps tx-sender)))
    (current-timestamp (unwrap-panic (get-block-info? time u0)))
  )
    (if (and (not (var-get protocol-active))
             (> stakeholder-allocation u0)
             (>= stakeholder-allocation amount)
             (>= (- current-timestamp last-claim-timestamp) resource-lockup-period))
      (begin
        (map-set verified-stakeholders tx-sender (- stakeholder-allocation amount))
        (var-set total-resource-pool (- (var-get total-resource-pool) amount))
        (map-set resource-claim-timestamps tx-sender current-timestamp)
        (print {event: "resources-claimed", stakeholder: tx-sender, amount: amount})
        (as-contract (stx-transfer? amount tx-sender 'ST000000000000000000002AMW42H))
      )
      (err u102) ;; Error: Invalid claim or lockup period active
    )
  )
)

(define-public (transfer-guardian-role (new-guardian principal))
  (let ((current-guardian (var-get protocol-guardian)))
    (begin
      (asserts! (is-eq tx-sender current-guardian) ERR_UNAUTHORIZED)
      (asserts! (not (is-eq new-guardian current-guardian)) (err u6))
      (var-set protocol-guardian new-guardian)
      (ok new-guardian)
    )
  )
)

(define-public (update-contribution-bounds (new-minimum uint) (new-maximum uint))
  (if (and (is-eq tx-sender (var-get protocol-guardian)) (< new-minimum new-maximum))
    (begin
      (var-set minimum-contribution new-minimum)
      (var-set maximum-contribution new-maximum)
      (print {event: "contribution-bounds-updated", minimum: new-minimum, maximum: new-maximum})
      (ok true)
    )
    (err u104) ;; Error: Unauthorized or invalid bounds
  )
)

(define-public (toggle-protocol-state (new-state bool))
  (let ((current-state (var-get protocol-active)))
    (begin
      (asserts! (is-eq tx-sender (var-get protocol-guardian)) ERR_UNAUTHORIZED)
      (asserts! (not (is-eq new-state current-state)) ERR_UNCHANGED_STATE)
      (var-set protocol-active new-state)
      (print {event: "protocol-state-changed", active: new-state})
      (ok new-state)
    )
  )
)

(define-public (modify-stakeholder-allocation (stakeholder principal) (new-allocation uint))
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-guardian)) ERR_UNAUTHORIZED)
    (asserts! (> new-allocation u0) ERR_INVALID_AMOUNT)
    (asserts! (is-some (map-get? verified-stakeholders stakeholder)) ERR_STAKEHOLDER_NOT_FOUND)
    (ok (map-set verified-stakeholders stakeholder new-allocation))
  )
)

(define-public (revoke-stakeholder (stakeholder principal))
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-guardian)) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? verified-stakeholders stakeholder)) ERR_STAKEHOLDER_NOT_FOUND)
    (map-delete verified-stakeholders stakeholder)
    (ok true)
  )
)

(define-public (confirm-stakeholder-revocation (stakeholder principal) (confirm bool))
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-guardian)) ERR_UNAUTHORIZED)
    (asserts! confirm ERR_NOT_CONFIRMED)
    (asserts! (is-some (map-get? verified-stakeholders stakeholder)) ERR_STAKEHOLDER_NOT_FOUND)
    (map-delete verified-stakeholders stakeholder)
    (print {event: "stakeholder-revoked", stakeholder: stakeholder})
    (ok true)
  )
)

(define-public (request-contribution-return (amount uint))
  (let ((contribution (get-contribution-amount tx-sender))
        (current-timestamp (unwrap-panic (get-block-info? time u0))))
    (if (and (<= amount contribution) 
             (>= (- current-timestamp (unwrap-panic (get-block-info? time u0))) resource-lockup-period))
      (begin
        (map-set contributor-ledger tx-sender (- contribution amount))
        (var-set total-resource-pool (- (var-get total-resource-pool) amount))
        (as-contract (stx-transfer? amount tx-sender 'ST000000000000000000002AMW42H))
      )
      (err u110) ;; Error: Return period expired or invalid amount
    )
  )
)

(define-public (emergency-protocol-halt)
  (if (is-eq tx-sender (var-get protocol-guardian))
    (begin
      (var-set protocol-active true)
      (print {event: "emergency-halt-activated", guardian: tx-sender})
      (ok true)
    )
    (err u105) ;; Error: Unauthorized
  )
)

(define-public (log-protocol-audit (action-type (string-ascii 32)) (actor principal))
  (let ((current-timestamp (unwrap-panic (get-block-info? time u0))))
    (ok true)
  )
)

;; Read-only functions
;;
(define-read-only (get-contribution-amount (contributor principal))
  (default-to u0 (map-get? contributor-ledger contributor))
)

(define-read-only (get-total-resource-pool)
  (ok (var-get total-resource-pool))
)

(define-read-only (is-protocol-active)
  (ok (var-get protocol-active))
)

(define-read-only (get-stakeholder-allocation (stakeholder principal))
  (ok (default-to u0 (map-get? verified-stakeholders stakeholder)))
)

(define-read-only (get-protocol-guardian)
  (ok (var-get protocol-guardian))
)

(define-read-only (get-participant-history (participant principal))
  (ok (tuple (contributions (map-get? contributor-ledger participant)) 
             (claims (map-get? resource-claim-timestamps participant))))
)