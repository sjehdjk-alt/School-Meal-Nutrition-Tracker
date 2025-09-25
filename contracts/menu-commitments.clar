;; title: menu-commitments
;; version: 1.0.0
;; summary: School meal menu planning and nutritional commitment tracking
;; description: Manages weekly menus with nutrient targets and allergen information

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-data (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; data vars
(define-data-var next-menu-id uint u1)
(define-data-var school-admin principal tx-sender)

;; data maps
;; Store weekly menu commitments
(define-map menu-commitments
    { menu-id: uint }
    {
        week-start: uint,
        week-end: uint,
        school-id: (string-ascii 50),
        created-by: principal,
        created-at: uint,
        status: (string-ascii 20),
        total-meals: uint
    }
)

;; Store individual meal details within a menu
(define-map meal-details
    { menu-id: uint, meal-index: uint }
    {
        meal-name: (string-ascii 100),
        meal-type: (string-ascii 20), ;; breakfast, lunch, dinner, snack
        day-of-week: uint, ;; 1-7 (Monday-Sunday)
        calories-target: uint,
        protein-grams: uint,
        carbs-grams: uint,
        fat-grams: uint,
        fiber-grams: uint,
        sodium-mg: uint,
        sugar-grams: uint,
        serving-size: (string-ascii 50)
    }
)

;; Store allergen information for meals
(define-map meal-allergens
    { menu-id: uint, meal-index: uint }
    {
        contains-nuts: bool,
        contains-dairy: bool,
        contains-gluten: bool,
        contains-eggs: bool,
        contains-soy: bool,
        contains-shellfish: bool,
        contains-fish: bool,
        other-allergens: (string-ascii 200)
    }
)

;; Store nutritional targets for the school
(define-map school-nutrition-targets
    { school-id: (string-ascii 50) }
    {
        min-calories-per-meal: uint,
        max-calories-per-meal: uint,
        min-protein-percent: uint,
        max-sodium-mg: uint,
        min-fiber-grams: uint,
        max-sugar-grams: uint,
        updated-by: principal,
        updated-at: uint
    }
)

;; Track menu approval status
(define-map menu-approvals
    { menu-id: uint }
    {
        approved-by: principal,
        approved-at: uint,
        approval-status: (string-ascii 20), ;; pending, approved, rejected
        comments: (string-ascii 500)
    }
)

;; public functions
;; Create a new weekly menu commitment
(define-public (create-menu-commitment 
    (week-start uint) 
    (week-end uint) 
    (school-id (string-ascii 50))
    (total-meals uint))
    (let ((menu-id (var-get next-menu-id)))
        (begin
            ;; Validate inputs
            (asserts! (> week-end week-start) err-invalid-data)
            (asserts! (> total-meals u0) err-invalid-data)
            (asserts! (> (len school-id) u0) err-invalid-data)
            
            ;; Store menu commitment
            (map-set menu-commitments
                { menu-id: menu-id }
                {
                    week-start: week-start,
                    week-end: week-end,
                    school-id: school-id,
                    created-by: tx-sender,
                    created-at: stacks-block-height,
                    status: "draft",
                    total-meals: total-meals
                }
            )
            
            ;; Initialize approval record
            (map-set menu-approvals
                { menu-id: menu-id }
                {
                    approved-by: tx-sender,
                    approved-at: u0,
                    approval-status: "pending",
                    comments: ""
                }
            )
            
            ;; Increment menu ID for next use
            (var-set next-menu-id (+ menu-id u1))
            (ok menu-id)
        )
    )
)

;; Add meal details to a menu
(define-public (add-meal-to-menu
    (menu-id uint)
    (meal-index uint)
    (meal-name (string-ascii 100))
    (meal-type (string-ascii 20))
    (day-of-week uint)
    (calories-target uint)
    (protein-grams uint)
    (carbs-grams uint)
    (fat-grams uint)
    (fiber-grams uint)
    (sodium-mg uint)
    (sugar-grams uint)
    (serving-size (string-ascii 50)))
    (let ((menu-info (unwrap! (map-get? menu-commitments { menu-id: menu-id }) err-not-found)))
        (begin
            ;; Validate menu exists and caller is authorized
            (asserts! (is-eq (get created-by menu-info) tx-sender) err-unauthorized)
            (asserts! (and (>= day-of-week u1) (<= day-of-week u7)) err-invalid-data)
            (asserts! (> calories-target u0) err-invalid-data)
            (asserts! (> (len meal-name) u0) err-invalid-data)
            
            ;; Store meal details
            (map-set meal-details
                { menu-id: menu-id, meal-index: meal-index }
                {
                    meal-name: meal-name,
                    meal-type: meal-type,
                    day-of-week: day-of-week,
                    calories-target: calories-target,
                    protein-grams: protein-grams,
                    carbs-grams: carbs-grams,
                    fat-grams: fat-grams,
                    fiber-grams: fiber-grams,
                    sodium-mg: sodium-mg,
                    sugar-grams: sugar-grams,
                    serving-size: serving-size
                }
            )
            (ok true)
        )
    )
)

;; Add allergen information for a meal
(define-public (set-meal-allergens
    (menu-id uint)
    (meal-index uint)
    (contains-nuts bool)
    (contains-dairy bool)
    (contains-gluten bool)
    (contains-eggs bool)
    (contains-soy bool)
    (contains-shellfish bool)
    (contains-fish bool)
    (other-allergens (string-ascii 200)))
    (let ((menu-info (unwrap! (map-get? menu-commitments { menu-id: menu-id }) err-not-found)))
        (begin
            ;; Validate authorization
            (asserts! (is-eq (get created-by menu-info) tx-sender) err-unauthorized)
            
            ;; Store allergen information
            (map-set meal-allergens
                { menu-id: menu-id, meal-index: meal-index }
                {
                    contains-nuts: contains-nuts,
                    contains-dairy: contains-dairy,
                    contains-gluten: contains-gluten,
                    contains-eggs: contains-eggs,
                    contains-soy: contains-soy,
                    contains-shellfish: contains-shellfish,
                    contains-fish: contains-fish,
                    other-allergens: other-allergens
                }
            )
            (ok true)
        )
    )
)

;; Set nutritional targets for a school
(define-public (set-nutrition-targets
    (school-id (string-ascii 50))
    (min-calories-per-meal uint)
    (max-calories-per-meal uint)
    (min-protein-percent uint)
    (max-sodium-mg uint)
    (min-fiber-grams uint)
    (max-sugar-grams uint))
    (begin
        ;; Only school admin can set targets
        (asserts! (is-eq tx-sender (var-get school-admin)) err-owner-only)
        (asserts! (> max-calories-per-meal min-calories-per-meal) err-invalid-data)
        (asserts! (> (len school-id) u0) err-invalid-data)
        
        (map-set school-nutrition-targets
            { school-id: school-id }
            {
                min-calories-per-meal: min-calories-per-meal,
                max-calories-per-meal: max-calories-per-meal,
                min-protein-percent: min-protein-percent,
                max-sodium-mg: max-sodium-mg,
                min-fiber-grams: min-fiber-grams,
                max-sugar-grams: max-sugar-grams,
                updated-by: tx-sender,
                updated-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Approve or reject a menu
(define-public (approve-menu
    (menu-id uint)
    (approval-status (string-ascii 20))
    (comments (string-ascii 500)))
    (let ((menu-info (unwrap! (map-get? menu-commitments { menu-id: menu-id }) err-not-found)))
        (begin
            ;; Only school admin can approve
            (asserts! (is-eq tx-sender (var-get school-admin)) err-owner-only)
            
            ;; Update approval status
            (map-set menu-approvals
                { menu-id: menu-id }
                {
                    approved-by: tx-sender,
                    approved-at: stacks-block-height,
                    approval-status: approval-status,
                    comments: comments
                }
            )
            
            ;; Update menu status
            (map-set menu-commitments
                { menu-id: menu-id }
                (merge menu-info { status: approval-status })
            )
            (ok true)
        )
    )
)

;; read only functions
;; Get menu commitment details
(define-read-only (get-menu-commitment (menu-id uint))
    (map-get? menu-commitments { menu-id: menu-id })
)

;; Get meal details
(define-read-only (get-meal-details (menu-id uint) (meal-index uint))
    (map-get? meal-details { menu-id: menu-id, meal-index: meal-index })
)

;; Get meal allergen information
(define-read-only (get-meal-allergens (menu-id uint) (meal-index uint))
    (map-get? meal-allergens { menu-id: menu-id, meal-index: meal-index })
)

;; Get nutrition targets for a school
(define-read-only (get-nutrition-targets (school-id (string-ascii 50)))
    (map-get? school-nutrition-targets { school-id: school-id })
)

;; Get menu approval status
(define-read-only (get-menu-approval (menu-id uint))
    (map-get? menu-approvals { menu-id: menu-id })
)

;; Get current menu ID counter
(define-read-only (get-next-menu-id)
    (var-get next-menu-id)
)

;; Get school admin
(define-read-only (get-school-admin)
    (var-get school-admin)
)

;; Check if meal meets nutrition targets
(define-read-only (validate-meal-nutrition 
    (menu-id uint) 
    (meal-index uint) 
    (school-id (string-ascii 50)))
    (let (
        (meal (unwrap! (map-get? meal-details { menu-id: menu-id, meal-index: meal-index }) (err u404)))
        (targets (unwrap! (map-get? school-nutrition-targets { school-id: school-id }) (err u405)))
        (calories (get calories-target meal))
        (sodium (get sodium-mg meal))
        (fiber (get fiber-grams meal))
        (sugar (get sugar-grams meal))
    )
        (ok {
            calories-valid: (and 
                (>= calories (get min-calories-per-meal targets))
                (<= calories (get max-calories-per-meal targets))
            ),
            sodium-valid: (<= sodium (get max-sodium-mg targets)),
            fiber-valid: (>= fiber (get min-fiber-grams targets)),
            sugar-valid: (<= sugar (get max-sugar-grams targets))
        })
    )
)

;; private functions
;; Update school admin (only current admin)
(define-private (update-school-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender (var-get school-admin)) err-owner-only)
        (var-set school-admin new-admin)
        (ok true)
    )
)
