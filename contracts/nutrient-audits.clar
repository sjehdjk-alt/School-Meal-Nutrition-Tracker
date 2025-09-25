;; title: nutrient-audits
;; version: 1.0.0
;; summary: Independent nutritional testing and quality verification system
;; description: Handles lab testing results, compliance verification, and audit reporting

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-data (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-audit-exists (err u204))
(define-constant err-invalid-auditor (err u205))

;; Compliance thresholds
(define-constant min-compliance-score u70) ;; 70% minimum compliance
(define-constant max-variance-percent u15) ;; 15% maximum variance allowed

;; data vars
(define-data-var next-audit-id uint u1)
(define-data-var audit-admin principal tx-sender)
(define-data-var total-audits-conducted uint u0)

;; data maps
;; Store audit results for specific meals
(define-map audit-results
    { audit-id: uint }
    {
        menu-id: uint,
        meal-index: uint,
        school-id: (string-ascii 50),
        auditor-id: (string-ascii 50),
        audit-date: uint,
        sample-size: uint,
        conducted-by: principal,
        audit-status: (string-ascii 20), ;; pending, completed, verified
        lab-certification: (string-ascii 100)
    }
)

;; Store actual measured nutritional values from lab testing
(define-map measured-nutrients
    { audit-id: uint }
    {
        actual-calories: uint,
        actual-protein-grams: uint,
        actual-carbs-grams: uint,
        actual-fat-grams: uint,
        actual-fiber-grams: uint,
        actual-sodium-mg: uint,
        actual-sugar-grams: uint,
        moisture-content-percent: uint,
        ash-content-percent: uint
    }
)

;; Store compliance analysis comparing actual vs promised values
(define-map compliance-analysis
    { audit-id: uint }
    {
        promised-calories: uint,
        promised-protein: uint,
        promised-carbs: uint,
        promised-fat: uint,
        promised-fiber: uint,
        promised-sodium: uint,
        promised-sugar: uint,
        calories-variance-percent: uint,
        protein-variance-percent: uint,
        overall-compliance-score: uint,
        meets-standards: bool
    }
)

;; Track authorized auditors and labs
(define-map authorized-auditors
    { auditor-id: (string-ascii 50) }
    {
        auditor-name: (string-ascii 100),
        lab-name: (string-ascii 100),
        certification-number: (string-ascii 50),
        authorized-by: principal,
        authorized-date: uint,
        active-status: bool,
        total-audits-completed: uint
    }
)

;; Store audit history for schools
(define-map school-audit-history
    { school-id: (string-ascii 50), audit-period: uint }
    {
        total-audits: uint,
        passed-audits: uint,
        failed-audits: uint,
        average-compliance-score: uint,
        last-audit-date: uint,
        compliance-trend: (string-ascii 20) ;; improving, declining, stable
    }
)

;; Track quality assurance metrics
(define-map quality-metrics
    { school-id: (string-ascii 50) }
    {
        total-meals-audited: uint,
        total-compliance-violations: uint,
        average-nutrient-accuracy: uint,
        last-major-violation: uint,
        current-quality-rating: (string-ascii 20), ;; excellent, good, fair, poor
        improvement-plan-active: bool
    }
)

;; public functions
;; Register a new authorized auditor
(define-public (authorize-auditor
    (auditor-id (string-ascii 50))
    (auditor-name (string-ascii 100))
    (lab-name (string-ascii 100))
    (certification-number (string-ascii 50)))
    (begin
        ;; Only admin can authorize auditors
        (asserts! (is-eq tx-sender (var-get audit-admin)) err-owner-only)
        (asserts! (> (len auditor-id) u0) err-invalid-data)
        (asserts! (> (len auditor-name) u0) err-invalid-data)
        (asserts! (> (len lab-name) u0) err-invalid-data)
        
        ;; Register the auditor
        (map-set authorized-auditors
            { auditor-id: auditor-id }
            {
                auditor-name: auditor-name,
                lab-name: lab-name,
                certification-number: certification-number,
                authorized-by: tx-sender,
                authorized-date: stacks-block-height,
                active-status: true,
                total-audits-completed: u0
            }
        )
        (ok true)
    )
)

;; Submit audit results for a meal
(define-public (submit-audit-results
    (menu-id uint)
    (meal-index uint)
    (school-id (string-ascii 50))
    (auditor-id (string-ascii 50))
    (sample-size uint)
    (lab-certification (string-ascii 100))
    ;; Measured nutritional values
    (actual-calories uint)
    (actual-protein-grams uint)
    (actual-carbs-grams uint)
    (actual-fat-grams uint)
    (actual-fiber-grams uint)
    (actual-sodium-mg uint)
    (actual-sugar-grams uint)
    (moisture-content-percent uint)
    (ash-content-percent uint))
    (let (
        (audit-id (var-get next-audit-id))
        (auditor-info (unwrap! (map-get? authorized-auditors { auditor-id: auditor-id }) err-invalid-auditor))
    )
        (begin
            ;; Validate auditor is authorized and active
            (asserts! (get active-status auditor-info) err-unauthorized)
            (asserts! (> sample-size u0) err-invalid-data)
            (asserts! (> (len school-id) u0) err-invalid-data)
            
            ;; Store audit metadata
            (map-set audit-results
                { audit-id: audit-id }
                {
                    menu-id: menu-id,
                    meal-index: meal-index,
                    school-id: school-id,
                    auditor-id: auditor-id,
                    audit-date: stacks-block-height,
                    sample-size: sample-size,
                    conducted-by: tx-sender,
                    audit-status: "completed",
                    lab-certification: lab-certification
                }
            )
            
            ;; Store measured nutritional values
            (map-set measured-nutrients
                { audit-id: audit-id }
                {
                    actual-calories: actual-calories,
                    actual-protein-grams: actual-protein-grams,
                    actual-carbs-grams: actual-carbs-grams,
                    actual-fat-grams: actual-fat-grams,
                    actual-fiber-grams: actual-fiber-grams,
                    actual-sodium-mg: actual-sodium-mg,
                    actual-sugar-grams: actual-sugar-grams,
                    moisture-content-percent: moisture-content-percent,
                    ash-content-percent: ash-content-percent
                }
            )
            
            ;; Update auditor stats
            (map-set authorized-auditors
                { auditor-id: auditor-id }
                (merge auditor-info { total-audits-completed: (+ (get total-audits-completed auditor-info) u1) })
            )
            
            ;; Update global audit counter
            (var-set next-audit-id (+ audit-id u1))
            (var-set total-audits-conducted (+ (var-get total-audits-conducted) u1))
            
            (ok audit-id)
        )
    )
)

;; Verify compliance by comparing actual vs promised values
(define-public (verify-compliance
    (audit-id uint)
    (promised-calories uint)
    (promised-protein uint)
    (promised-carbs uint)
    (promised-fat uint)
    (promised-fiber uint)
    (promised-sodium uint)
    (promised-sugar uint))
    (let (
        (audit-info (unwrap! (map-get? audit-results { audit-id: audit-id }) err-not-found))
        (measured (unwrap! (map-get? measured-nutrients { audit-id: audit-id }) err-not-found))
        (actual-calories (get actual-calories measured))
        (actual-protein (get actual-protein-grams measured))
    )
        (begin
            ;; Only audit admin can verify compliance
            (asserts! (is-eq tx-sender (var-get audit-admin)) err-owner-only)
            
            ;; Calculate variance percentages
            (let (
                (calories-variance (calculate-variance promised-calories actual-calories))
                (protein-variance (calculate-variance promised-protein actual-protein))
                (compliance-score (calculate-compliance-score 
                    promised-calories actual-calories 
                    promised-protein actual-protein
                    (get actual-sodium-mg measured)
                ))
                (meets-standards (>= compliance-score min-compliance-score))
            )
                ;; Store compliance analysis
                (map-set compliance-analysis
                    { audit-id: audit-id }
                    {
                        promised-calories: promised-calories,
                        promised-protein: promised-protein,
                        promised-carbs: promised-carbs,
                        promised-fat: promised-fat,
                        promised-fiber: promised-fiber,
                        promised-sodium: promised-sodium,
                        promised-sugar: promised-sugar,
                        calories-variance-percent: calories-variance,
                        protein-variance-percent: protein-variance,
                        overall-compliance-score: compliance-score,
                        meets-standards: meets-standards
                    }
                )
                
                ;; Update audit status
                (map-set audit-results
                    { audit-id: audit-id }
                    (merge audit-info { audit-status: "verified" })
                )
                
                (ok compliance-score)
            )
        )
    )
)

;; Update school quality metrics
(define-public (update-quality-metrics
    (school-id (string-ascii 50))
    (meals-audited uint)
    (compliance-violations uint)
    (nutrient-accuracy uint)
    (quality-rating (string-ascii 20))
    (improvement-plan-active bool))
    (begin
        ;; Only audit admin can update metrics
        (asserts! (is-eq tx-sender (var-get audit-admin)) err-owner-only)
        (asserts! (> (len school-id) u0) err-invalid-data)
        (asserts! (<= nutrient-accuracy u100) err-invalid-data)
        
        (map-set quality-metrics
            { school-id: school-id }
            {
                total-meals-audited: meals-audited,
                total-compliance-violations: compliance-violations,
                average-nutrient-accuracy: nutrient-accuracy,
                last-major-violation: stacks-block-height,
                current-quality-rating: quality-rating,
                improvement-plan-active: improvement-plan-active
            }
        )
        (ok true)
    )
)

;; Generate audit report for a school
(define-public (generate-school-audit-summary
    (school-id (string-ascii 50))
    (audit-period uint)
    (total-audits uint)
    (passed-audits uint)
    (average-score uint)
    (trend (string-ascii 20)))
    (begin
        ;; Only audit admin can generate reports
        (asserts! (is-eq tx-sender (var-get audit-admin)) err-owner-only)
        (asserts! (>= total-audits passed-audits) err-invalid-data)
        
        (let ((failed-audits (- total-audits passed-audits)))
            (map-set school-audit-history
                { school-id: school-id, audit-period: audit-period }
                {
                    total-audits: total-audits,
                    passed-audits: passed-audits,
                    failed-audits: failed-audits,
                    average-compliance-score: average-score,
                    last-audit-date: stacks-block-height,
                    compliance-trend: trend
                }
            )
            (ok true)
        )
    )
)

;; read only functions
;; Get audit results
(define-read-only (get-audit-results (audit-id uint))
    (map-get? audit-results { audit-id: audit-id })
)

;; Get measured nutrients
(define-read-only (get-measured-nutrients (audit-id uint))
    (map-get? measured-nutrients { audit-id: audit-id })
)

;; Get compliance analysis
(define-read-only (get-compliance-analysis (audit-id uint))
    (map-get? compliance-analysis { audit-id: audit-id })
)

;; Get authorized auditor info
(define-read-only (get-auditor-info (auditor-id (string-ascii 50)))
    (map-get? authorized-auditors { auditor-id: auditor-id })
)

;; Get school audit history
(define-read-only (get-school-audit-history (school-id (string-ascii 50)) (audit-period uint))
    (map-get? school-audit-history { school-id: school-id, audit-period: audit-period })
)

;; Get quality metrics for a school
(define-read-only (get-quality-metrics (school-id (string-ascii 50)))
    (map-get? quality-metrics { school-id: school-id })
)

;; Get next audit ID
(define-read-only (get-next-audit-id)
    (var-get next-audit-id)
)

;; Get total audits conducted
(define-read-only (get-total-audits)
    (var-get total-audits-conducted)
)

;; Get audit admin
(define-read-only (get-audit-admin)
    (var-get audit-admin)
)

;; Check if meal passes compliance standards
(define-read-only (check-meal-compliance (audit-id uint))
    (match (map-get? compliance-analysis { audit-id: audit-id })
        compliance-data (ok {
            compliance-score: (get overall-compliance-score compliance-data),
            meets-standards: (get meets-standards compliance-data),
            calories-variance: (get calories-variance-percent compliance-data),
            protein-variance: (get protein-variance-percent compliance-data)
        })
        (err err-not-found)
    )
)

;; private functions
;; Calculate percentage variance between promised and actual values
(define-private (calculate-variance (promised uint) (actual uint))
    (if (is-eq promised u0)
        u0
        (if (> actual promised)
            (/ (* (- actual promised) u100) promised)
            (/ (* (- promised actual) u100) promised)
        )
    )
)

;; Calculate overall compliance score based on multiple factors
(define-private (calculate-compliance-score (promised-calories uint) (actual-calories uint) (promised-protein uint) (actual-protein uint) (actual-sodium uint))
    (let (
        (calorie-variance (calculate-variance promised-calories actual-calories))
        (protein-variance (calculate-variance promised-protein actual-protein))
        (calorie-accuracy (- u100 (min calorie-variance u100)))
        (protein-accuracy (- u100 (min protein-variance u100)))
        (sodium-penalty (if (> actual-sodium u2300) u10 u0)) ;; Penalty for high sodium
    )
        ;; Calculate weighted average: 40% calories, 40% protein, 20% sodium compliance
        (let (
            (weighted-score (+ 
                (/ (* calorie-accuracy u40) u100)
                (/ (* protein-accuracy u40) u100)
                (/ (* (- u100 sodium-penalty) u20) u100)
            ))
        )
            (min weighted-score u100)
        )
    )
)

;; Helper function to get minimum of two values
(define-private (min (a uint) (b uint))
    (if (< a b) a b)
)
