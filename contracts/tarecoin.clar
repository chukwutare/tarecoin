;; Tarecoin - a simple fungible token implemented in Clarity
;; This contract provides a SIP-010-like interface for fungible tokens.

(define-constant ERR-NOT-OWNER u100)
(define-constant ERR-ALREADY-INITIALIZED u101)
(define-constant ERR-INSUFFICIENT-BALANCE u102)
(define-constant ERR-NOT-INITIALIZED u103)

(define-data-var owner (optional principal) none)
(define-data-var initialized bool false)
(define-data-var total-supply uint u0)
(define-map balances principal uint)

(define-read-only (get-name)
  (ok "Tarecoin")
)

(define-read-only (get-symbol)
  (ok "TARE")
)

(define-read-only (get-decimals)
  (ok u6)
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-balance (who principal))
  (ok (default-to u0 (map-get? balances who)))
)

;; One-time initializer: sets the owner and optionally mints an initial supply to the caller.
(define-public (initialize (initial-supply uint))
  (begin
    (asserts! (not (var-get initialized)) (err ERR-ALREADY-INITIALIZED))
    (var-set owner (some tx-sender))
    (if (> initial-supply u0)
      (begin
        (map-set balances tx-sender initial-supply)
        (var-set total-supply initial-supply)
        true
      )
      true
    )
    (var-set initialized true)
    (ok true)
  )
)

(define-private (is-owner)
  (is-eq (var-get owner) (some tx-sender))
)

(define-public (mint (recipient principal) (amount uint))
  (begin
    (asserts! (var-get initialized) (err ERR-NOT-INITIALIZED))
    (asserts! (is-owner) (err ERR-NOT-OWNER))
    (let ((old (default-to u0 (map-get? balances recipient))))
      (map-set balances recipient (+ old amount))
      (var-set total-supply (+ (var-get total-supply) amount))
      (ok true)
    )
  )
)

(define-public (burn (amount uint))
  (begin
    (asserts! (var-get initialized) (err ERR-NOT-INITIALIZED))
    (let ((sender-balance (default-to u0 (map-get? balances tx-sender))))
      (asserts! (>= sender-balance amount) (err ERR-INSUFFICIENT-BALANCE))
      (map-set balances tx-sender (- sender-balance amount))
      (var-set total-supply (- (var-get total-supply) amount))
      (ok true)
    )
  )
)

(define-public (transfer (recipient principal) (amount uint))
  (begin
    (asserts! (var-get initialized) (err ERR-NOT-INITIALIZED))
    (let ((sender-balance (default-to u0 (map-get? balances tx-sender))))
      (asserts! (>= sender-balance amount) (err ERR-INSUFFICIENT-BALANCE))
      (map-set balances tx-sender (- sender-balance amount))
      (let ((rec-bal (default-to u0 (map-get? balances recipient))))
        (map-set balances recipient (+ rec-bal amount))
        (ok true)
      )
    )
  )
)
