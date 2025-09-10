;; Collection Integrity Framework
;; Enables secure botanical research collaboration with immutable provenance tracking
;; Maintains scientific data integrity through decentralized validation mechanisms

;; ===============================
;; PROTOCOL ERROR DEFINITIONS
;; ===============================

;; System Access and Permission Violations
(define-constant ERR_UNAUTHORIZED_ACCESS (err u800))
(define-constant ERR_SPECIMEN_NOT_FOUND (err u801))
(define-constant ERR_DUPLICATE_SPECIMEN_ID (err u802))
(define-constant ERR_INVALID_SPECIMEN_NAME (err u803))
(define-constant ERR_MORPHOLOGY_OUT_OF_BOUNDS (err u804))
(define-constant ERR_INSUFFICIENT_PRIVILEGES (err u805))

;; Protocol Administrator Definition
(define-constant SYSTEM_ADMINISTRATOR tx-sender)

;; ===============================
;; SPECIMEN TRACKING VARIABLES
;; ===============================

;; Global specimen registration counter
(define-data-var specimen-registration-counter uint u0)

;; ===============================
;; PRIMARY DATA STORAGE STRUCTURES
;; ===============================

;; Central specimen documentation repository
(define-map scientific-specimen-records
  { specimen-id: uint }
  {
    scientific-nomenclature: (string-ascii 80),
    specimen-guardian: principal,
    morphological-measurement: uint,
    registration-block: uint,
    scientific-description: (string-ascii 256),
    molecular-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
(define-map research-access-permissions
  { specimen-id: uint, researcher: principal }
  { has-examination-rights: bool }
)

;; ===============================
;; VALIDATION AND UTILITY FUNCTIONS
;; ===============================

;; Determines specimen record existence in the registry
(define-private (does-specimen-record-exist (specimen-id uint))
  (is-some (map-get? scientific-specimen-records { specimen-id: specimen-id }))
)

;; Validates scientific naming convention compliance
(define-private (validate-molecular-markers (molecular-markers (list 8 (string-ascii 40))))
  (and
    (> (len molecular-markers) u0)
    (<= (len molecular-markers) u8)
    (is-eq (len (filter validate-single-molecular-marker molecular-markers)) (len molecular-markers))
  )
)

;; Verifies curator authority over specimen record
(define-private (verify-specimen-ownership (specimen-id uint) (potential-owner principal))
  (match (map-get? scientific-specimen-records { specimen-id: specimen-id })
    specimen-details (is-eq (get specimen-guardian specimen-details) potential-owner)
    false
  )
)

;; Retrieves morphological data from specimen record
(define-private (get-specimen-morphology (specimen-id uint))
  (default-to u0 
    (get morphological-measurement 
      (map-get? scientific-specimen-records { specimen-id: specimen-id })
    )
  )
)

;; Validates individual molecular marker format
(define-private (validate-single-molecular-marker (molecular-marker (string-ascii 40)))
  (and 
    (> (len molecular-marker) u0)
    (< (len molecular-marker) u41)
  )
)

;; ===============================
;; SPECIMEN REGISTRATION FUNCTIONS
;; ===============================

;; Creates new specimen record in the biotaxonomic ledger
(define-public (register-biotaxonomic-specimen (scientific-name (string-ascii 80)) (morphology-data uint) (description (string-ascii 256)) (molecular-markers (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get specimen-registration-counter) u1))
    )
    ;; Validate scientific nomenclature requirements
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SPECIMEN_NAME)

    ;; Validate morphological measurement boundaries
    (asserts! (> morphology-data u0) ERR_MORPHOLOGY_OUT_OF_BOUNDS)
    (asserts! (< morphology-data u2000000000) ERR_MORPHOLOGY_OUT_OF_BOUNDS)

    ;; Validate taxonomic description parameters
    (asserts! (> (len description) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SPECIMEN_NAME)

    ;; Validate molecular identification markers
    (asserts! (validate-molecular-markers molecular-markers) ERR_INVALID_SPECIMEN_NAME)

    ;; Register specimen in distributed ledger
    (map-insert scientific-specimen-records
      { specimen-id: new-specimen-id }
      {
        scientific-nomenclature: scientific-name,
        specimen-guardian: tx-sender,
        morphological-measurement: morphology-data,
        registration-block: block-height,
        scientific-description: description,
        molecular-identifiers: molecular-markers
      }
    )

    ;; Grant initial research access to registrant
    (map-insert research-access-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { has-examination-rights: true }
    )

    ;; Update global registration sequence
    (var-set specimen-registration-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; Alternative specimen documentation method with restructured validation
(define-public (document-scientific-specimen (scientific-name (string-ascii 80)) (morphology-data uint) (description (string-ascii 256)) (molecular-markers (list 8 (string-ascii 40))))
  (let
    (
      (assigned-specimen-id (+ (var-get specimen-registration-counter) u1))
    )
    ;; Scientific name validation protocol
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SPECIMEN_NAME)

    ;; Morphological data boundary verification
    (asserts! (> morphology-data u0) ERR_MORPHOLOGY_OUT_OF_BOUNDS)
    (asserts! (< morphology-data u2000000000) ERR_MORPHOLOGY_OUT_OF_BOUNDS)

    ;; Taxonomic description compliance check
    (asserts! (> (len description) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SPECIMEN_NAME)

    ;; Molecular marker validation sequence
    (asserts! (validate-molecular-markers molecular-markers) ERR_INVALID_SPECIMEN_NAME)

    ;; Store specimen data in blockchain registry
    (map-insert scientific-specimen-records
      { specimen-id: assigned-specimen-id }
      {
        scientific-nomenclature: scientific-name,
        specimen-guardian: tx-sender,
        morphological-measurement: morphology-data,
        registration-block: block-height,
        scientific-description: description,
        molecular-identifiers: molecular-markers
      }
    )

    ;; Establish curator access privileges
    (map-insert research-access-permissions
      { specimen-id: assigned-specimen-id, researcher: tx-sender }
      { has-examination-rights: true }
    )

    ;; Increment specimen registration counter
    (var-set specimen-registration-counter assigned-specimen-id)
    (ok assigned-specimen-id)
  )
)

;; ===============================
;; SPECIMEN MODIFICATION FUNCTIONS
;; ===============================

;; Updates existing specimen record with revised scientific information
(define-public (revise-specimen-documentation (specimen-id uint) (updated-name (string-ascii 80)) (updated-morphology uint) (updated-description (string-ascii 256)) (updated-markers (list 8 (string-ascii 40))))
  (let
    (
      (current-specimen-data (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and curator permissions
    (asserts! (does-specimen-record-exist specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-guardian current-specimen-data) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Validate updated nomenclature standards
    (asserts! (> (len updated-name) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len updated-name) u81) ERR_INVALID_SPECIMEN_NAME)

    ;; Validate updated morphological parameters
    (asserts! (> updated-morphology u0) ERR_MORPHOLOGY_OUT_OF_BOUNDS)
    (asserts! (< updated-morphology u2000000000) ERR_MORPHOLOGY_OUT_OF_BOUNDS)

    ;; Validate updated taxonomic description
    (asserts! (> (len updated-description) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len updated-description) u257) ERR_INVALID_SPECIMEN_NAME)

    ;; Validate updated molecular identifiers
    (asserts! (validate-molecular-markers updated-markers) ERR_INVALID_SPECIMEN_NAME)

    ;; Apply revisions to specimen record
    (map-set scientific-specimen-records
      { specimen-id: specimen-id }
      (merge current-specimen-data { 
        scientific-nomenclature: updated-name, 
        morphological-measurement: updated-morphology, 
        scientific-description: updated-description, 
        molecular-identifiers: updated-markers 
      })
    )
    (ok true)
  )
)

;; Removes specimen record from the biotaxonomic registry
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (target-specimen-data (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen exists and user has removal authority
    (asserts! (does-specimen-record-exist specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-guardian target-specimen-data) tx-sender) ERR_INSUFFICIENT_PRIVILEGES)

    ;; Execute specimen record deletion
    (map-delete scientific-specimen-records { specimen-id: specimen-id })
    (ok true)
  )
)

;; ===============================
;; DATA RETRIEVAL AND QUERY FUNCTIONS
;; ===============================

;; Retrieves comprehensive specimen record for research visualization
(define-public (retrieve-specimen-details (specimen-id uint))
  (let
    (
      (specimen-data (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Construct complete specimen information package
    (ok {
      research-interface: "Biotaxonomic Specimen Details",
      scientific-nomenclature: (get scientific-nomenclature specimen-data),
      specimen-guardian: (get specimen-guardian specimen-data),
      scientific-description: (get scientific-description specimen-data),
      molecular-identifiers: (get molecular-identifiers specimen-data)
    })
  )
)

;; Optimized specimen data retrieval with minimal computational overhead
(define-public (fetch-essential-specimen-info (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Return core specimen identification data
    (ok {
      scientific-nomenclature: (get scientific-nomenclature specimen-record),
      specimen-guardian: (get specimen-guardian specimen-record),
      morphological-measurement: (get morphological-measurement specimen-record)
    })
  )
)

;; High-performance specimen visualization data generator
(define-public (create-specimen-visualization (specimen-id uint))
  (let
    (
      (visualization-data (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Generate comprehensive visualization dataset
    (ok {
      nomenclature: (get scientific-nomenclature visualization-data),
      custodian: (get specimen-guardian visualization-data),
      morphometry: (get morphological-measurement visualization-data),
      annotation: (get scientific-description visualization-data),
      markers: (get molecular-identifiers visualization-data)
    })
  )
)

;; Minimal specimen identification for citation purposes
(define-public (get-specimen-citation-data (specimen-id uint))
  (let
    (
      (citation-source (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Return minimal citation-ready information
    (ok {
      scientific-nomenclature: (get scientific-nomenclature citation-source),
      specimen-guardian: (get specimen-guardian citation-source)
    })
  )
)

;; Extracts taxonomic description field from specimen record
(define-public (get-scientific-description (specimen-id uint))
  (let
    (
      (description-source (unwrap! (map-get? scientific-specimen-records { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    (ok (get scientific-description description-source))
  )
)

;; ===============================
;; VALIDATION AND VERIFICATION FUNCTIONS
;; ===============================

;; Comprehensive validation for specimen registration parameters
(define-public (verify-registration-data (scientific-name (string-ascii 80)) (morphology-data uint) (description (string-ascii 256)) (molecular-markers (list 8 (string-ascii 40))))
  (begin
    ;; Scientific nomenclature compliance verification
    (asserts! (> (len scientific-name) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len scientific-name) u81) ERR_INVALID_SPECIMEN_NAME)

    ;; Morphological measurement range validation
    (asserts! (> morphology-data u0) ERR_MORPHOLOGY_OUT_OF_BOUNDS)
    (asserts! (< morphology-data u2000000000) ERR_MORPHOLOGY_OUT_OF_BOUNDS)

    ;; Scientific description format verification
    (asserts! (> (len description) u0) ERR_INVALID_SPECIMEN_NAME)
    (asserts! (< (len description) u257) ERR_INVALID_SPECIMEN_NAME)

    ;; Molecular marker standard compliance check
    (asserts! (validate-molecular-markers molecular-markers) ERR_INVALID_SPECIMEN_NAME)
    (ok true)
  )
)

