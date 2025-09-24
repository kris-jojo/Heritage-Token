;; Heritage Token - Historical Asset Valuation with Expert Appraisals
;; Built on Stacks Blockchain using Clarity
;; Implements SIP-009 NFT Standard

;; Define the contract
(define-constant contract-owner tx-sender)

;; Error constants
(define-constant err-owner-only (err u100))
(define-constant err-not-appraiser (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-already-appraised (err u103))
(define-constant err-not-token-owner (err u104))
(define-constant err-transfer-failed (err u105))
(define-constant err-insufficient-payment (err u106))

;; Data variables
(define-data-var next-token-id uint u1)
(define-data-var contract-name (string-ascii 32) "Heritage Token")
(define-data-var contract-symbol (string-ascii 10) "HTG")
(define-data-var appraisal-fee uint u1000000) ;; 1 STX in microSTX

;; Define the NFT
(define-non-fungible-token heritage-nft uint)

;; Maps for token data
(define-map tokens
  uint
  {
    owner: principal,
    name: (string-utf8 100),
    description: (string-utf8 500),
    asset-type: (string-ascii 50),
    creation-date: uint,
    historical-period: (string-ascii 100),
    provenance: (string-utf8 300),
    image-uri: (optional (string-utf8 200))
  }
)

;; Maps for appraisal data
(define-map appraisals
  uint
  {
    appraiser: principal,
    valuation: uint,
    appraisal-date: uint,
    authenticity-score: uint, ;; 1-100 scale
    condition-rating: uint,   ;; 1-10 scale
    notes: (string-utf8 300)
  }
)

;; Authorization and approval maps
(define-map approved-appraisers principal bool)
(define-map operator-approvals {owner: principal, operator: principal} bool)

;; Public functions

;; Add or remove approved appraisers (owner only)
(define-public (set-appraiser (appraiser principal) (approved bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set approved-appraisers appraiser approved))
  )
)

;; Update appraisal fee (owner only)
(define-public (set-appraisal-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set appraisal-fee new-fee))
  )
)

;; Mint a new heritage token
(define-public (mint-heritage-token 
    (recipient principal)
    (name (string-utf8 100))
    (description (string-utf8 500))
    (asset-type (string-ascii 50))
    (historical-period (string-ascii 100))
    (provenance (string-utf8 300))
    (image-uri (optional (string-utf8 200))))
  (let
    ((token-id (var-get next-token-id)))
    (try! (nft-mint? heritage-nft token-id recipient))
    (map-set tokens token-id
      {
        owner: recipient,
        name: name,
        description: description,
        asset-type: asset-type,
        creation-date: stacks-block-height,
        historical-period: historical-period,
        provenance: provenance,
        image-uri: image-uri
      }
    )
    (var-set next-token-id (+ token-id u1))
    (ok token-id)
  )
)

;; Submit expert appraisal (approved appraisers only)
(define-public (submit-appraisal 
    (token-id uint)
    (valuation uint)
    (authenticity-score uint)
    (condition-rating uint)
    (notes (string-utf8 300)))
  (begin
    (asserts! (default-to false (map-get? approved-appraisers tx-sender)) err-not-appraiser)
    (asserts! (is-some (map-get? tokens token-id)) err-token-not-found)
    (asserts! (is-none (map-get? appraisals token-id)) err-already-appraised)
    (ok (map-set appraisals token-id
      {
        appraiser: tx-sender,
        valuation: valuation,
        appraisal-date: stacks-block-height,
        authenticity-score: authenticity-score,
        condition-rating: condition-rating,
        notes: notes
      }
    ))
  )
)

;; Pay for appraisal service
(define-public (pay-for-appraisal (token-id uint))
  (let
    ((token-info (unwrap! (map-get? tokens token-id) err-token-not-found))
     (fee (var-get appraisal-fee)))
    (begin
      (asserts! (is-eq tx-sender (get owner token-info)) err-not-token-owner)
      (try! (stx-transfer? fee tx-sender contract-owner))
      (ok true)
    )
  )
)

;; Transfer heritage token (SIP-009 compliant)
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (is-eq sender (unwrap! (nft-get-owner? heritage-nft token-id) err-token-not-found)) err-not-token-owner)
    (try! (nft-transfer? heritage-nft token-id sender recipient))
    (match (map-get? tokens token-id)
      token-info 
        (ok (map-set tokens token-id (merge token-info {owner: recipient})))
      err-token-not-found
    )
  )
)

;; Set approval for operator (SIP-009)
(define-public (set-approval-for-all (operator principal) (approved bool))
  (ok (map-set operator-approvals {owner: tx-sender, operator: operator} approved))
)

;; Transfer from (for approved operators)
(define-public (transfer-from (token-id uint) (sender principal) (recipient principal))
  (let
    ((owner (unwrap! (nft-get-owner? heritage-nft token-id) err-token-not-found)))
    (begin
      (asserts! (or 
        (is-eq tx-sender owner)
        (default-to false (map-get? operator-approvals {owner: owner, operator: tx-sender}))
      ) err-not-token-owner)
      (try! (nft-transfer? heritage-nft token-id sender recipient))
      (match (map-get? tokens token-id)
        token-info 
          (ok (map-set tokens token-id (merge token-info {owner: recipient})))
        err-token-not-found
      )
    )
  )
)

;; Read-only functions

;; Get token metadata
(define-read-only (get-token-metadata (token-id uint))
  (map-get? tokens token-id)
)

;; Get token appraisal
(define-read-only (get-appraisal (token-id uint))
  (map-get? appraisals token-id)
)

;; Check if principal is approved appraiser
(define-read-only (is-appraiser (appraiser principal))
  (default-to false (map-get? approved-appraisers appraiser))
)

;; Get token owner (SIP-009)
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? heritage-nft token-id))
)

;; Get token URI (SIP-009)
(define-read-only (get-token-uri (token-id uint))
  (match (map-get? tokens token-id)
    token-info (ok (get image-uri token-info))
    (ok none)
  )
)

;; Check approval for all (SIP-009)
(define-read-only (is-approved-for-all (owner principal) (operator principal))
  (default-to false (map-get? operator-approvals {owner: owner, operator: operator}))
)

;; Get contract metadata
(define-read-only (get-contract-info)
  {
    name: (var-get contract-name),
    symbol: (var-get contract-symbol),
    total-supply: (- (var-get next-token-id) u1)
  }
)

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (- (var-get next-token-id) u1))
)

;; Get current appraisal fee
(define-read-only (get-appraisal-fee)
  (var-get appraisal-fee)
)

;; Get token value with appraisal
(define-read-only (get-token-value (token-id uint))
  (match (map-get? appraisals token-id)
    appraisal-info (ok (some (get valuation appraisal-info)))
    (ok none)
  )
)

;; Get comprehensive token info (metadata + appraisal)
(define-read-only (get-full-token-info (token-id uint))
  (let
    ((metadata (map-get? tokens token-id))
     (appraisal (map-get? appraisals token-id)))
    {
      metadata: metadata,
      appraisal: appraisal,
      owner: (nft-get-owner? heritage-nft token-id)
    }
  )
)

;; Initialize contract (set contract owner as first appraiser)
(map-set approved-appraisers contract-owner true)