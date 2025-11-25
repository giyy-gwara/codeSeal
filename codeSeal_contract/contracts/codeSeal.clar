;; title: codeSeal
;; version: 1.0.0
;; summary: Mints signature hashes for software repositories to establish verifiable on-chain authorship
;; description: Manages open-source licenses and contribution proofs for software projects

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-sealed (err u101))
(define-constant err-not-found (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-license (err u104))

;; data vars
(define-data-var seal-nonce uint u0)

;; data maps

;; Store repository seals (signature hashes)
(define-map repository-seals
  { repo-hash: (buff 32) }
  {
    owner: principal,
    signature-hash: (buff 64),
    license-type: (string-ascii 50),
    timestamp: uint,
    seal-id: uint,
    metadata-uri: (optional (string-utf8 256))
  }
)

;; Store contributors for each repository
(define-map repository-contributors
  { repo-hash: (buff 32), contributor: principal }
  {
    contribution-hash: (buff 64),
    timestamp: uint,
    proof-uri: (optional (string-utf8 256))
  }
)

;; Track repository ownership
(define-map owner-repositories
  { owner: principal, seal-id: uint }
  { repo-hash: (buff 32) }
)

;; Valid open-source license types
(define-map valid-licenses
  { license-type: (string-ascii 50) }
  { active: bool }
)

;; Initialize common open-source licenses
(map-set valid-licenses { license-type: "MIT" } { active: true })
(map-set valid-licenses { license-type: "Apache-2.0" } { active: true })
(map-set valid-licenses { license-type: "GPL-3.0" } { active: true })
(map-set valid-licenses { license-type: "BSD-3-Clause" } { active: true })
(map-set valid-licenses { license-type: "ISC" } { active: true })
(map-set valid-licenses { license-type: "AGPL-3.0" } { active: true })
(map-set valid-licenses { license-type: "LGPL-3.0" } { active: true })
(map-set valid-licenses { license-type: "MPL-2.0" } { active: true })

;; public functions

;; Seal a repository with a signature hash
(define-public (seal-repository
    (repo-hash (buff 32))
    (signature-hash (buff 64))
    (license-type (string-ascii 50))
    (metadata-uri (optional (string-utf8 256))))
  (let
    (
      (current-nonce (var-get seal-nonce))
      (new-seal-id (+ current-nonce u1))
    )
    ;; Check if repository already sealed
    (asserts! (is-none (map-get? repository-seals { repo-hash: repo-hash })) err-already-sealed)

    ;; Check if license is valid
    (asserts! (is-license-valid license-type) err-invalid-license)

    ;; Create the seal
    (map-set repository-seals
      { repo-hash: repo-hash }
      {
        owner: tx-sender,
        signature-hash: signature-hash,
        license-type: license-type,
        timestamp: stacks-block-height,
        seal-id: new-seal-id,
        metadata-uri: metadata-uri
      }
    )

    ;; Track owner's repository
    (map-set owner-repositories
      { owner: tx-sender, seal-id: new-seal-id }
      { repo-hash: repo-hash }
    )

    ;; Increment nonce
    (var-set seal-nonce new-seal-id)

    (ok new-seal-id)
  )
)

;; Add a contributor to a repository
(define-public (add-contribution
    (repo-hash (buff 32))
    (contribution-hash (buff 64))
    (proof-uri (optional (string-utf8 256))))
  (let
    (
      (seal (unwrap! (map-get? repository-seals { repo-hash: repo-hash }) err-not-found))
    )
    ;; Repository must exist
    (asserts! (is-some (map-get? repository-seals { repo-hash: repo-hash })) err-not-found)

    ;; Record the contribution
    (map-set repository-contributors
      { repo-hash: repo-hash, contributor: tx-sender }
      {
        contribution-hash: contribution-hash,
        timestamp: stacks-block-height,
        proof-uri: proof-uri
      }
    )

    (ok true)
  )
)

;; Transfer repository ownership
(define-public (transfer-repository-ownership
    (repo-hash (buff 32))
    (new-owner principal))
  (let
    (
      (seal (unwrap! (map-get? repository-seals { repo-hash: repo-hash }) err-not-found))
      (seal-id (get seal-id seal))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq tx-sender (get owner seal)) err-unauthorized)

    ;; Update seal with new owner
    (map-set repository-seals
      { repo-hash: repo-hash }
      (merge seal { owner: new-owner })
    )

    ;; Update owner tracking
    (map-delete owner-repositories { owner: tx-sender, seal-id: seal-id })
    (map-set owner-repositories
      { owner: new-owner, seal-id: seal-id }
      { repo-hash: repo-hash }
    )

    (ok true)
  )
)

;; Add a new valid license type (contract owner only)
(define-public (add-valid-license (license-type (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set valid-licenses { license-type: license-type } { active: true }))
  )
)

;; Deactivate a license type (contract owner only)
(define-public (deactivate-license (license-type (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set valid-licenses { license-type: license-type } { active: false }))
  )
)

;; read only functions

;; Get repository seal information
(define-read-only (get-repository-seal (repo-hash (buff 32)))
  (ok (map-get? repository-seals { repo-hash: repo-hash }))
)

;; Get contributor information for a repository
(define-read-only (get-contribution (repo-hash (buff 32)) (contributor principal))
  (ok (map-get? repository-contributors { repo-hash: repo-hash, contributor: contributor }))
)

;; Check if an address is the owner of a repository
(define-read-only (is-repository-owner (repo-hash (buff 32)) (address principal))
  (match (map-get? repository-seals { repo-hash: repo-hash })
    seal (ok (is-eq (get owner seal) address))
    (ok false)
  )
)

;; Get repository by owner and seal-id
(define-read-only (get-owner-repository (owner principal) (seal-id uint))
  (ok (map-get? owner-repositories { owner: owner, seal-id: seal-id }))
)

;; Check if a license type is valid
(define-read-only (is-license-valid (license-type (string-ascii 50)))
  (match (map-get? valid-licenses { license-type: license-type })
    license-info (get active license-info)
    false
  )
)

;; Get current seal nonce
(define-read-only (get-seal-nonce)
  (ok (var-get seal-nonce))
)

;; Verify if a repository is sealed
(define-read-only (is-repository-sealed (repo-hash (buff 32)))
  (ok (is-some (map-get? repository-seals { repo-hash: repo-hash })))
)

;; Get all seal information including verification status
(define-read-only (get-full-seal-info (repo-hash (buff 32)))
  (match (map-get? repository-seals { repo-hash: repo-hash })
    seal (ok (some {
      owner: (get owner seal),
      signature-hash: (get signature-hash seal),
      license-type: (get license-type seal),
      timestamp: (get timestamp seal),
      seal-id: (get seal-id seal),
      metadata-uri: (get metadata-uri seal),
      is-sealed: true
    }))
    (ok none)
  )
)
