;; Phytological-Codex-Repository Protocol Implementation
;; Advanced distributed ledger system for plant specimen documentation and verification
;; Enables secure botanical research collaboration with immutable record keeping
;; Maintains scientific integrity through cryptographic specimen authentication

;; ===============================
;; STORAGE INFRASTRUCTURE LAYER
;; ===============================

;; Botanical specimen repository mapping structure
(define-map specimen-codex-registry
  { specimen-id: uint }
  {
    scientific-designation: (string-ascii 80),
    specimen-curator: principal,
    biometric-measurement: uint,
    catalog-timestamp: uint,
    research-metadata: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
(define-map researcher-access-permissions
  { specimen-id: uint, researcher: principal }
  { access-granted: bool }
)

;; ===============================
;; SYSTEM CONFIGURATION CONSTANTS
;; ===============================

;; Error handling definitions for protocol violations
(define-constant ERR_SPECIMEN_ALREADY_EXISTS (err u702))
(define-constant ERR_INVALID_SCIENTIFIC_NAME (err u703))
(define-constant ERR_UNAUTHORIZED_ACCESS (err u700))
(define-constant ERR_SPECIMEN_NOT_FOUND (err u701))
(define-constant ERR_INVALID_MEASUREMENTS (err u704))
(define-constant ERR_INSUFFICIENT_PRIVILEGES (err u705))

;; Protocol administrator designation
(define-constant CONTRACT_ADMINISTRATOR tx-sender)

;; Global specimen counter for unique identification
(define-data-var specimen-counter uint u0)

;; ===============================
;; INTERNAL VALIDATION FUNCTIONS
;; ===============================

;; Verification function for specimen existence in registry
(define-private (specimen-record-exists (specimen-id uint))
  (is-some (map-get? specimen-codex-registry { specimen-id: specimen-id }))
)

;; Authentication function for specimen curator privileges
(define-private (verify-curator-authority (specimen-id uint) (curator principal))
  (match (map-get? specimen-codex-registry { specimen-id: specimen-id })
    specimen-record (is-eq (get specimen-curator specimen-record) curator)
    false
  )
)

;; Validation function for genetic marker data integrity
(define-private (validate-genetic-markers (markers (list 8 (string-ascii 40))))
  (and
    (> (len markers) u0)
    (<= (len markers) u8)
    (is-eq (len (filter validate-single-marker markers)) (len markers))
  )
)

;; Individual genetic marker validation routine
(define-private (validate-single-marker (marker (string-ascii 40)))
  (and 
    (> (len marker) u0)
    (< (len marker) u41)
  )
)

;; Biometric data extraction from specimen record
(define-private (get-specimen-measurements (specimen-id uint))
  (default-to u0 
    (get biometric-measurement 
      (map-get? specimen-codex-registry { specimen-id: specimen-id })
    )
  )
)

;; ===============================
;; PUBLIC INTERFACE OPERATIONS
;; ===============================

;; Primary specimen registration function with comprehensive validation
(define-public (register-botanical-specimen (scientific-name (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (genetic-data (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific nomenclature validation protocols
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Biometric measurement boundary verification
    (asserts! (> measurements u0) ERR_INVALID_MEASUREMENTS)
    (asserts! (< measurements u2000000000) ERR_INVALID_MEASUREMENTS)

    ;; Research metadata content validation
    (asserts! (> (len metadata) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len metadata) u257) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Genetic marker data structure validation
    (asserts! (validate-genetic-markers genetic-data) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Specimen record creation and storage
    (map-insert specimen-codex-registry
      { specimen-id: new-specimen-id }
      {
        scientific-designation: scientific-name,
        specimen-curator: tx-sender,
        biometric-measurement: measurements,
        catalog-timestamp: block-height,
        research-metadata: metadata,
        genetic-identifiers: genetic-data
      }
    )

    ;; Initial access permissions establishment
    (map-insert researcher-access-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Counter increment for next specimen
    (var-set specimen-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; Alternative specimen cataloging implementation
(define-public (catalog-plant-specimen (scientific-name (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (genetic-data (list 8 (string-ascii 40))))
  (let
    (
      (next-specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Input parameter validation sequence
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (> measurements u0) ERR_INVALID_MEASUREMENTS)
    (asserts! (< measurements u2000000000) ERR_INVALID_MEASUREMENTS)
    (asserts! (> (len metadata) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len metadata) u257) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (validate-genetic-markers genetic-data) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Registry insertion with complete specimen data
    (map-insert specimen-codex-registry
      { specimen-id: next-specimen-id }
      {
        scientific-designation: scientific-name,
        specimen-curator: tx-sender,
        biometric-measurement: measurements,
        catalog-timestamp: block-height,
        research-metadata: metadata,
        genetic-identifiers: genetic-data
      }
    )

    ;; Curator access privilege initialization
    (map-insert researcher-access-permissions
      { specimen-id: next-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Specimen counter advancement
    (var-set specimen-counter next-specimen-id)
    (ok next-specimen-id)
  )
)

;; Specimen record modification function with authority verification
(define-public (update-specimen-record (specimen-id uint) (updated-name (string-ascii 80)) (updated-measurements uint) (updated-metadata (string-ascii 256)) (updated-genetic-data (list 8 (string-ascii 40))))
  (let
    (
      (current-record (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Existence and authority validation
    (asserts! (specimen-record-exists specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator current-record) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Updated data validation procedures
    (asserts! (> (len updated-name) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len updated-name) u81) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (> updated-measurements u0) ERR_INVALID_MEASUREMENTS)
    (asserts! (< updated-measurements u2000000000) ERR_INVALID_MEASUREMENTS)
    (asserts! (> (len updated-metadata) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len updated-metadata) u257) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (validate-genetic-markers updated-genetic-data) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Record update with merged data
    (map-set specimen-codex-registry
      { specimen-id: specimen-id }
      (merge current-record { 
        scientific-designation: updated-name, 
        biometric-measurement: updated-measurements, 
        research-metadata: updated-metadata, 
        genetic-identifiers: updated-genetic-data 
      })
    )
    (ok true)
  )
)

;; Specimen removal function with curator verification
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Authority and existence verification
    (asserts! (specimen-record-exists specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator specimen-record) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Registry removal operation
    (map-delete specimen-codex-registry { specimen-id: specimen-id })
    (ok true)
  )
)

;; ===============================
;; DATA RETRIEVAL OPERATIONS
;; ===============================

;; Comprehensive specimen data visualization function
(define-public (display-specimen-details (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Complete specimen information package
    (ok {
      display-interface: "Specimen Details Panel",
      scientific-designation: (get scientific-designation specimen-data),
      specimen-curator: (get specimen-curator specimen-data),
      research-metadata: (get research-metadata specimen-data),
      genetic-identifiers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Essential specimen information retrieval function
(define-public (get-specimen-essentials (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Core specimen data extraction
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      specimen-curator: (get specimen-curator specimen-data),
      biometric-measurement: (get biometric-measurement specimen-data)
    })
  )
)

;; Complete specimen visualization data assembly
(define-public (assemble-visualization-data (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Full visualization dataset construction
    (ok {
      designation: (get scientific-designation specimen-data),
      curator: (get specimen-curator specimen-data),
      measurements: (get biometric-measurement specimen-data),
      metadata: (get research-metadata specimen-data),
      genetic-markers: (get genetic-identifiers specimen-data)
    })
  )
)

;; Minimal specimen identification data retrieval
(define-public (get-minimal-specimen-info (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Minimal identification information
    (ok {
      scientific-designation: (get scientific-designation specimen-data),
      specimen-curator: (get specimen-curator specimen-data)
    })
  )
)

;; Research metadata extraction function
(define-public (retrieve-research-metadata (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? specimen-codex-registry { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    (ok (get research-metadata specimen-data))
  )
)

;; Input parameter validation utility function
(define-public (verify-registration-parameters (scientific-name (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (genetic-data (list 8 (string-ascii 40))))
  (begin
    ;; Scientific nomenclature standards verification
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Biometric measurement range validation
    (asserts! (> measurements u0) ERR_INVALID_MEASUREMENTS)
    (asserts! (< measurements u2000000000) ERR_INVALID_MEASUREMENTS)

    ;; Research metadata format verification
    (asserts! (> (len metadata) u0) ERR_INVALID_SCIENTIFIC_NAME)
    (asserts! (< (len metadata) u257) ERR_INVALID_SCIENTIFIC_NAME)

    ;; Genetic marker structure validation
    (asserts! (validate-genetic-markers genetic-data) ERR_INVALID_SCIENTIFIC_NAME)
    (ok true)
  )
)

