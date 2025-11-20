;; VaultLock - Time-Locked Savings Vault
;; Version: v1.0

(define-constant ERR-LOCK-ACTIVE (err u100))
(define-constant ERR-NO-LOCK (err u101))
(define-constant ERR-NOT-OWNER (err u102))
(define-constant ERR-CONTRACT-PAUSED (err u103))

(define-data-var admin principal tx-sender)
(define-data-var paused bool false)

;; Each user -> (amount, unlock height)
(define-map vaults
  {user: principal}
  {amount: uint, unlock-height: uint}
)

;; helper function to emit events
(define-private (emit (data {event: (string-ascii 32)})) (print data))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; ADMIN FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-public (pause)
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-OWNER)
    (var-set paused true)
    (emit {event: "paused"})
    (ok true)
  )
)

(define-public (resume)
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-OWNER)
    (var-set paused false)
    (emit {event: "resumed"})
    (ok true)
  )
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; USER FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Deposit STX into the vault for a given lock duration
(define-public (deposit (lock-period uint))
  (let ((existing (map-get? vaults {user: tx-sender})))
    (begin
      (asserts! (is-eq false (var-get paused)) ERR-CONTRACT-PAUSED)
      ;; Ensure no active lock
      (asserts! (is-none existing) ERR-LOCK-ACTIVE)

      ;; Transfer STX to contract
      (try! (stx-transfer? (stx-get-balance tx-sender) tx-sender (as-contract tx-sender)))

      ;; Save lock record
      (let ((amount (stx-get-balance (as-contract tx-sender)))
            (unlock (+ stacks-block-height lock-period)))
        (map-set vaults {user: tx-sender} {amount: amount, unlock-height: unlock})
        (emit {event: "locked"})
        (ok unlock)
      )
    )
  )
)

;; Withdraw after the lock expires
(define-public (withdraw)
  (let ((record (unwrap! (map-get? vaults {user: tx-sender}) ERR-NO-LOCK))
        (amount (get amount record))
        (unlock (get unlock-height record))
      )
    (begin
      (asserts! (>= stacks-block-height unlock) ERR-LOCK-ACTIVE)
      (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
      (map-delete vaults {user: tx-sender})
      (emit {event: "withdrawn"})
      (ok amount)
    )
  )
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; READ-ONLY FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-read-only (get-vault (user principal))
  (map-get? vaults {user: user})
)

(define-read-only (is-locked (user principal))
  (let ((record (map-get? vaults {user: user})))
    (if (is-some record)
        (let ((unlock (get unlock-height (unwrap-panic record))))
          (ok (< stacks-block-height unlock)))
        (ok false)
    )
  )
)
