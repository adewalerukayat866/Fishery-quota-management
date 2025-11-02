;; Fishery Quota Management System
;; Sustainable fishing platform with quota tracking and conservation enforcement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-vessel-not-found (err u101))
(define-constant err-quota-exceeded (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-vessel-suspended (err u104))
(define-constant err-protected-species (err u105))
(define-constant err-restricted-zone (err u106))
(define-constant err-seasonal-closure (err u107))
(define-constant err-quota-not-found (err u108))
(define-constant err-insufficient-quota (err u109))
(define-constant err-vessel-already-registered (err u110))

;; Data Variables
(define-data-var vessel-counter uint u0)
(define-data-var catch-report-counter uint u0)
(define-data-var violation-counter uint u0)
(define-data-var authority principal tx-sender)

;; Vessel Registration
(define-map vessels
    (string-ascii 50)
    {
        operator: principal,
        name: (string-ascii 100),
        registration-date: uint,
        is-active: bool,
        is-suspended: bool,
        total-catches: uint,
        violations: uint,
        license-fee: uint
    }
)

;; Quota Allocation
(define-map quotas
    {vessel-id: (string-ascii 50), species: (string-ascii 50)}
    {
        allocated: uint,
        used: uint,
        season-start: uint,
        season-end: uint,
        is-active: bool
    }
)

;; Catch Reports
(define-map catch-reports
    uint
    {
        vessel-id: (string-ascii 50),
        species: (string-ascii 50),
        quantity: uint,
        location-lat: int,
        location-lon: int,
        timestamp: uint,
        reported-by: principal,
        verified: bool
    }
)

;; Species Restrictions
(define-map species-regulations
    (string-ascii 50)
    {
        is-protected: bool,
        min-size: uint,
        max-size: uint,
        seasonal-closure-start: uint,
        seasonal-closure-end: uint,
        daily-limit: uint
    }
)

;; Protected Areas
(define-map protected-zones
    uint
    {
        name: (string-ascii 100),
        center-lat: int,
        center-lon: int,
        radius: uint,
        is-active: bool,
        established-date: uint
    }
)

(define-data-var zone-counter uint u0)

;; Violations
(define-map violations
    uint
    {
        vessel-id: (string-ascii 50),
        violation-type: (string-ascii 100),
        timestamp: uint,
        penalty: uint,
        resolved: bool
    }
)

;; Vessel Locations (most recent)
(define-map vessel-locations
    (string-ascii 50)
    {
        latitude: int,
        longitude: int,
        timestamp: uint,
        zone-name: (string-ascii 50)
    }
)

;; Read-only functions

;; Get vessel information
(define-read-only (get-vessel-info (vessel-id (string-ascii 50)))
    (ok (map-get? vessels vessel-id))
)

;; Get quota status
(define-read-only (get-quota-status (vessel-id (string-ascii 50)) (species (string-ascii 50)))
    (ok (map-get? quotas {vessel-id: vessel-id, species: species}))
)

;; Check remaining quota
(define-read-only (check-quota-balance (vessel-id (string-ascii 50)) (species (string-ascii 50)))
    (match (map-get? quotas {vessel-id: vessel-id, species: species})
        quota-data
            (ok (- (get allocated quota-data) (get used quota-data)))
        err-quota-not-found
    )
)

;; Get catch report
(define-read-only (get-catch-report (report-id uint))
    (ok (map-get? catch-reports report-id))
)

;; Get species regulations
(define-read-only (get-species-regulations (species (string-ascii 50)))
    (ok (map-get? species-regulations species))
)

;; Get violation details
(define-read-only (get-violation (violation-id uint))
    (ok (map-get? violations violation-id))
)

;; Get vessel location
(define-read-only (get-vessel-location (vessel-id (string-ascii 50)))
    (ok (map-get? vessel-locations vessel-id))
)

;; Check if species is protected
(define-read-only (is-species-protected (species (string-ascii 50)))
    (match (map-get? species-regulations species)
        regulations
            (ok (get is-protected regulations))
        (ok false)
    )
)

;; Public functions

;; Register a new vessel
(define-public (register-vessel 
    (vessel-id (string-ascii 50))
    (vessel-name (string-ascii 100))
    (license-fee uint)
)
    (let
        (
            (sender tx-sender)
        )
        ;; Check vessel doesn't exist
        (asserts! (is-none (map-get? vessels vessel-id)) err-vessel-already-registered)
        (asserts! (> license-fee u0) err-invalid-amount)
        
        ;; Pay license fee
        (try! (stx-transfer? license-fee sender (as-contract tx-sender)))
        
        ;; Register vessel
        (map-set vessels vessel-id {
            operator: sender,
            name: vessel-name,
            registration-date: block-height,
            is-active: true,
            is-suspended: false,
            total-catches: u0,
            violations: u0,
            license-fee: license-fee
        })
        
        (var-set vessel-counter (+ (var-get vessel-counter) u1))
        (ok true)
    )
)

;; Allocate quota to vessel
(define-public (allocate-quota
    (vessel-id (string-ascii 50))
    (species (string-ascii 50))
    (amount uint)
    (season-start uint)
    (season-end uint)
)
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
        )
        ;; Only authority can allocate
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; Check vessel is active
        (asserts! (get is-active vessel-data) err-vessel-suspended)
        
        ;; Allocate quota
        (map-set quotas {vessel-id: vessel-id, species: species} {
            allocated: amount,
            used: u0,
            season-start: season-start,
            season-end: season-end,
            is-active: true
        })
        
        (ok true)
    )
)

;; Report a catch
(define-public (report-catch
    (vessel-id (string-ascii 50))
    (species (string-ascii 50))
    (quantity uint)
    (latitude int)
    (longitude int)
)
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
            (quota-data (unwrap! (map-get? quotas {vessel-id: vessel-id, species: species}) err-quota-not-found))
            (species-regs (map-get? species-regulations species))
            (report-id (+ (var-get catch-report-counter) u1))
            (new-used (+ (get used quota-data) quantity))
        )
        ;; Check vessel operator
        (asserts! (is-eq tx-sender (get operator vessel-data)) err-not-authorized)
        
        ;; Check vessel status
        (asserts! (not (get is-suspended vessel-data)) err-vessel-suspended)
        (asserts! (get is-active vessel-data) err-vessel-suspended)
        
        ;; Check species protection
        (match species-regs
            regs
                (asserts! (not (get is-protected regs)) err-protected-species)
            true
        )
        
        ;; Check quota
        (asserts! (<= new-used (get allocated quota-data)) err-quota-exceeded)
        (asserts! (> quantity u0) err-invalid-amount)
        
        ;; Record catch
        (map-set catch-reports report-id {
            vessel-id: vessel-id,
            species: species,
            quantity: quantity,
            location-lat: latitude,
            location-lon: longitude,
            timestamp: block-height,
            reported-by: tx-sender,
            verified: false
        })
        
        ;; Update quota usage
        (map-set quotas {vessel-id: vessel-id, species: species}
            (merge quota-data {used: new-used})
        )
        
        ;; Update vessel stats
        (map-set vessels vessel-id
            (merge vessel-data {total-catches: (+ (get total-catches vessel-data) u1)})
        )
        
        ;; Update location
        (map-set vessel-locations vessel-id {
            latitude: latitude,
            longitude: longitude,
            timestamp: block-height,
            zone-name: "Open-Sea"
        })
        
        (var-set catch-report-counter report-id)
        (ok report-id)
    )
)

;; Transfer quota between vessels
(define-public (transfer-quota
    (from-vessel (string-ascii 50))
    (to-vessel (string-ascii 50))
    (species (string-ascii 50))
    (amount uint)
)
    (let
        (
            (from-vessel-data (unwrap! (map-get? vessels from-vessel) err-vessel-not-found))
            (to-vessel-data (unwrap! (map-get? vessels to-vessel) err-vessel-not-found))
            (from-quota (unwrap! (map-get? quotas {vessel-id: from-vessel, species: species}) err-quota-not-found))
            (to-quota-opt (map-get? quotas {vessel-id: to-vessel, species: species}))
            (available (- (get allocated from-quota) (get used from-quota)))
        )
        ;; Check authorization
        (asserts! (is-eq tx-sender (get operator from-vessel-data)) err-not-authorized)
        
        ;; Check sufficient quota
        (asserts! (>= available amount) err-insufficient-quota)
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; Update from-vessel quota
        (map-set quotas {vessel-id: from-vessel, species: species}
            (merge from-quota {allocated: (- (get allocated from-quota) amount)})
        )
        
        ;; Update to-vessel quota
        (match to-quota-opt
            to-quota
                (map-set quotas {vessel-id: to-vessel, species: species}
                    (merge to-quota {allocated: (+ (get allocated to-quota) amount)})
                )
            (map-set quotas {vessel-id: to-vessel, species: species} {
                allocated: amount,
                used: u0,
                season-start: (get season-start from-quota),
                season-end: (get season-end from-quota),
                is-active: true
            })
        )
        
        (ok true)
    )
)

;; Report violation
(define-public (report-violation
    (vessel-id (string-ascii 50))
    (violation-type (string-ascii 100))
    (penalty uint)
)
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
            (violation-id (+ (var-get violation-counter) u1))
        )
        ;; Only authority can report violations
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        ;; Record violation
        (map-set violations violation-id {
            vessel-id: vessel-id,
            violation-type: violation-type,
            timestamp: block-height,
            penalty: penalty,
            resolved: false
        })
        
        ;; Update vessel violations count
        (map-set vessels vessel-id
            (merge vessel-data {violations: (+ (get violations vessel-data) u1)})
        )
        
        (var-set violation-counter violation-id)
        (ok violation-id)
    )
)

;; Suspend vessel
(define-public (suspend-vessel (vessel-id (string-ascii 50)))
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
        )
        ;; Only authority can suspend
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        ;; Suspend vessel
        (map-set vessels vessel-id
            (merge vessel-data {is-suspended: true, is-active: false})
        )
        
        (ok true)
    )
)

;; Reinstate vessel
(define-public (reinstate-vessel (vessel-id (string-ascii 50)))
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
        )
        ;; Only authority can reinstate
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        ;; Reinstate vessel
        (map-set vessels vessel-id
            (merge vessel-data {is-suspended: false, is-active: true})
        )
        
        (ok true)
    )
)

;; Set species regulations
(define-public (set-species-regulations
    (species (string-ascii 50))
    (is-protected bool)
    (min-size uint)
    (max-size uint)
    (seasonal-start uint)
    (seasonal-end uint)
    (daily-limit uint)
)
    (begin
        ;; Only authority can set regulations
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        (map-set species-regulations species {
            is-protected: is-protected,
            min-size: min-size,
            max-size: max-size,
            seasonal-closure-start: seasonal-start,
            seasonal-closure-end: seasonal-end,
            daily-limit: daily-limit
        })
        
        (ok true)
    )
)

;; Designate protected zone
(define-public (designate-protected-zone
    (zone-name (string-ascii 100))
    (center-lat int)
    (center-lon int)
    (radius uint)
)
    (let
        (
            (zone-id (+ (var-get zone-counter) u1))
        )
        ;; Only authority can designate zones
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        (map-set protected-zones zone-id {
            name: zone-name,
            center-lat: center-lat,
            center-lon: center-lon,
            radius: radius,
            is-active: true,
            established-date: block-height
        })
        
        (var-set zone-counter zone-id)
        (ok zone-id)
    )
)

;; Verify catch report
(define-public (verify-catch (report-id uint))
    (let
        (
            (report-data (unwrap! (map-get? catch-reports report-id) err-quota-not-found))
        )
        ;; Only authority can verify
        (asserts! (is-eq tx-sender (var-get authority)) err-not-authorized)
        
        (map-set catch-reports report-id
            (merge report-data {verified: true})
        )
        
        (ok true)
    )
)

;; Update vessel location
(define-public (update-location
    (vessel-id (string-ascii 50))
    (latitude int)
    (longitude int)
    (zone-name (string-ascii 50))
)
    (let
        (
            (vessel-data (unwrap! (map-get? vessels vessel-id) err-vessel-not-found))
        )
        ;; Check authorization
        (asserts! (is-eq tx-sender (get operator vessel-data)) err-not-authorized)
        
        (map-set vessel-locations vessel-id {
            latitude: latitude,
            longitude: longitude,
            timestamp: block-height,
            zone-name: zone-name
        })
        
        (ok true)
    )
)

