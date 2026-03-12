(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_POLL_NOT_FOUND (err u101))
(define-constant ERR_POLL_ENDED (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_INVALID_OPTION (err u104))
(define-constant ERR_INVALID_SIGNATURE (err u105))
(define-constant ERR_POLL_NOT_ENDED (err u106))
(define-constant ERR_INVALID_POLL_DURATION (err u107))
(define-constant ERR_INVALID_DELEGATE (err u108))
(define-constant ERR_DELEGATION_NOT_FOUND (err u109))
(define-constant ERR_SELF_DELEGATION (err u110))
(define-constant ERR_NO_VOTE_CAST (err u111))
(define-constant ERR_PUBLIC_KEY_NOT_FOUND (err u112))

(define-data-var poll-counter uint u0)

(define-map polls uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    end-block: uint,
    options: (list 10 (string-ascii 50)),
    active: bool
})

(define-map poll-votes { poll-id: uint, voter: principal } {
    option: uint,
    block-height: uint
})

(define-map poll-results { poll-id: uint, option: uint } uint)

(define-map vote-signatures { poll-id: uint, voter: principal } (buff 65))

(define-map voter-public-keys principal (buff 33))

(define-map poll-delegations { poll-id: uint, delegator: principal } {
    delegate: principal,
    delegated-at: uint
})

(define-map delegation-votes { poll-id: uint, delegate: principal, option: uint } uint)

(define-map poll-comments { poll-id: uint, voter: principal } (string-ascii 280))

(define-read-only (get-poll (poll-id uint))
    (map-get? polls poll-id))

(define-read-only (get-poll-results (poll-id uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (ok {
            poll: poll,
            results: (get-poll-vote-counts poll-id)
        })))

(define-read-only (get-option-votes (poll-id uint) (option-index uint))
    (default-to u0 (map-get? poll-results { poll-id: poll-id, option: option-index })))

(define-private (get-poll-vote-counts (poll-id uint))
    (list
        (get-option-votes poll-id u0)
        (get-option-votes poll-id u1)
        (get-option-votes poll-id u2)
        (get-option-votes poll-id u3)
        (get-option-votes poll-id u4)
        (get-option-votes poll-id u5)
        (get-option-votes poll-id u6)
        (get-option-votes poll-id u7)
        (get-option-votes poll-id u8)
        (get-option-votes poll-id u9)))

(define-read-only (has-voted (poll-id uint) (voter principal))
    (is-some (map-get? poll-votes { poll-id: poll-id, voter: voter })))

(define-read-only (get-vote (poll-id uint) (voter principal))
    (map-get? poll-votes { poll-id: poll-id, voter: voter }))

(define-read-only (is-poll-active (poll-id uint))
    (match (get-poll poll-id)
        poll (and 
                (get active poll)
                (< stacks-block-height (get end-block poll)))
        false))

(define-read-only (get-current-poll-id)
    (ok (var-get poll-counter)))

(define-read-only (get-delegation (poll-id uint) (delegator principal))
    (map-get? poll-delegations { poll-id: poll-id, delegator: delegator }))

(define-read-only (has-delegation (poll-id uint) (delegator principal))
    (is-some (get-delegation poll-id delegator)))

(define-read-only (get-delegated-votes (poll-id uint) (delegate principal) (option uint))
    (default-to u0 (map-get? delegation-votes { poll-id: poll-id, delegate: delegate, option: option })))

(define-read-only (get-all-poll-ids)
    (ok (list 
        u1 u2 u3 u4 u5 u6 u7 u8 u9 u10
        u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
    )))

(define-private (increment-vote-count (poll-id uint) (option uint))
    (let ((current-count (default-to u0 (map-get? poll-results { poll-id: poll-id, option: option }))))
        (map-set poll-results { poll-id: poll-id, option: option } (+ current-count u1))))

(define-private (validate-option (poll-id uint) (option uint))
    (match (get-poll poll-id)
        poll (< option (len (get options poll)))
        false))

(define-private (validate-signature (message (string-ascii 100)) (signature (buff 65)) (public-key (buff 33)))
    (secp256k1-verify (sha256 (unwrap-panic (to-consensus-buff? message))) signature public-key))

(define-private (create-vote-message (poll-id uint) (option uint) (voter principal))
    (concat 
        (concat "VOTE:" (uint-to-ascii poll-id))
        (concat ":" (uint-to-ascii option))))

(define-private (uint-to-ascii (value uint))
    (if (is-eq value u0) "0"
    (if (is-eq value u1) "1"
    (if (is-eq value u2) "2"
    (if (is-eq value u3) "3"
    (if (is-eq value u4) "4"
    (if (is-eq value u5) "5"
    (if (is-eq value u6) "6"
    (if (is-eq value u7) "7"
    (if (is-eq value u8) "8"
    (if (is-eq value u9) "9"
    "X")))))))))))

(define-public (create-poll 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (duration uint)
    (options (list 10 (string-ascii 50))))
    (let ((poll-id (+ (var-get poll-counter) u1))
          (end-block (+ stacks-block-height duration)))
        (asserts! (> duration u0) ERR_INVALID_POLL_DURATION)
        (asserts! (> (len options) u1) ERR_INVALID_OPTION)
        (map-set polls poll-id {
            title: title,
            description: description,
            creator: tx-sender,
            end-block: end-block,
            options: options,
            active: true
        })
        (var-set poll-counter poll-id)
        (ok poll-id)))

(define-public (vote-gasless 
    (poll-id uint)
    (option uint)
    (voter principal)
    (signature (buff 65))
    (public-key (buff 33)))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND))
          (vote-message (create-vote-message poll-id option voter)))
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (asserts! (not (has-voted poll-id voter)) ERR_ALREADY_VOTED)
        (asserts! (validate-option poll-id option) ERR_INVALID_OPTION)
        (asserts! (validate-signature vote-message signature public-key) ERR_INVALID_SIGNATURE)
        (map-set poll-votes { poll-id: poll-id, voter: voter } {
            option: option,
            block-height: stacks-block-height
        })
        (map-set vote-signatures { poll-id: poll-id, voter: voter } signature)
        (increment-vote-count poll-id option)
        (ok true)))

(define-public (vote-direct (poll-id uint) (option uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (asserts! (not (has-voted poll-id tx-sender)) ERR_ALREADY_VOTED)
        (asserts! (validate-option poll-id option) ERR_INVALID_OPTION)
        (map-set poll-votes { poll-id: poll-id, voter: tx-sender } {
            option: option,
            block-height: stacks-block-height
        })
        (increment-vote-count poll-id option)
        (ok true)))

(define-public (end-poll (poll-id uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (is-eq tx-sender (get creator poll)) ERR_NOT_AUTHORIZED)
        (asserts! (get active poll) ERR_POLL_ENDED)
        (map-set polls poll-id (merge poll { active: false }))
        (ok true)))

(define-public (extend-poll (poll-id uint) (additional-duration uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND))
          (new-end (+ (get end-block poll) additional-duration)))
        (asserts! (is-eq tx-sender (get creator poll)) ERR_NOT_AUTHORIZED)
        (asserts! (get active poll) ERR_POLL_ENDED)
        (asserts! (> additional-duration u0) ERR_INVALID_POLL_DURATION)
        (map-set polls poll-id (merge poll { end-block: new-end }))
        (ok true)))

(define-public (transfer-poll-creator (poll-id uint) (new-creator principal))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (is-eq tx-sender (get creator poll)) ERR_NOT_AUTHORIZED)
        (asserts! (get active poll) ERR_POLL_ENDED)
        (map-set polls poll-id (merge poll { creator: new-creator }))
        (ok true)))

(define-public (delegate-vote (poll-id uint) (delegate principal))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (asserts! (not (is-eq tx-sender delegate)) ERR_SELF_DELEGATION)
        (asserts! (not (has-voted poll-id tx-sender)) ERR_ALREADY_VOTED)
        (map-set poll-delegations { poll-id: poll-id, delegator: tx-sender } {
            delegate: delegate,
            delegated-at: stacks-block-height
        })
        (ok true)))

(define-public (revoke-delegation (poll-id uint))
    (let ((delegation (unwrap! (get-delegation poll-id tx-sender) ERR_DELEGATION_NOT_FOUND)))
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (map-delete poll-delegations { poll-id: poll-id, delegator: tx-sender })
        (ok true)))

(define-private (increment-delegated-vote-count (poll-id uint) (delegate principal) (option uint))
    (let ((current-count (default-to u0 (map-get? delegation-votes { poll-id: poll-id, delegate: delegate, option: option }))))
        (map-set delegation-votes { poll-id: poll-id, delegate: delegate, option: option } (+ current-count u1))))

(define-public (vote-with-delegations (poll-id uint) (option uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND))
          (delegator-count u0))
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (asserts! (validate-option poll-id option) ERR_INVALID_OPTION)
        (map-set poll-votes { poll-id: poll-id, voter: tx-sender } {
            option: option,
            block-height: stacks-block-height
        })
        (increment-vote-count poll-id option)
        (ok true)))

(define-read-only (get-poll-winner (poll-id uint))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (not (get active poll)) ERR_POLL_NOT_ENDED)
        (ok (calculate-winner poll-id))))

(define-private (calculate-winner (poll-id uint))
    (let ((votes0 (get-option-votes poll-id u0))
          (votes1 (get-option-votes poll-id u1))
          (votes2 (get-option-votes poll-id u2))
          (votes3 (get-option-votes poll-id u3))
          (votes4 (get-option-votes poll-id u4))
          (votes5 (get-option-votes poll-id u5))
          (votes6 (get-option-votes poll-id u6))
          (votes7 (get-option-votes poll-id u7))
          (votes8 (get-option-votes poll-id u8))
          (votes9 (get-option-votes poll-id u9)))
        (let ((max01 (if (> votes1 votes0) u1 u0))
              (max23 (if (> votes3 votes2) u3 u2))
              (max45 (if (> votes5 votes4) u5 u4))
              (max67 (if (> votes7 votes6) u7 u6))
              (max89 (if (> votes9 votes8) u9 u8)))
            (let ((max0123 (if (> (get-option-votes poll-id max23) (get-option-votes poll-id max01)) max23 max01))
                  (max4567 (if (> (get-option-votes poll-id max67) (get-option-votes poll-id max45)) max67 max45))
                  (max8900 (if (> (get-option-votes poll-id max89) u0) max89 u0)))
                (let ((max03456 (if (> (get-option-votes poll-id max4567) (get-option-votes poll-id max0123)) max4567 max0123)))
                    (if (> (get-option-votes poll-id max8900) (get-option-votes poll-id max03456))
                        max8900
                        max03456))))))

(define-public (batch-vote-gasless (votes (list 20 {
    poll-id: uint,
    option: uint,
    voter: principal,
    signature: (buff 65),
    public-key: (buff 33)
})))
    (ok (map process-single-vote votes)))

(define-private (process-single-vote (vote-data {
    poll-id: uint,
    option: uint,
    voter: principal,
    signature: (buff 65),
    public-key: (buff 33)
}))
    (vote-gasless 
        (get poll-id vote-data)
        (get option vote-data)
        (get voter vote-data)
        (get signature vote-data)
        (get public-key vote-data)))

(define-read-only (get-signature (poll-id uint) (voter principal))
    (map-get? vote-signatures { poll-id: poll-id, voter: voter }))

(define-read-only (get-voter-public-key (voter principal))
    (map-get? voter-public-keys voter))

(define-public (set-voter-public-key (public-key (buff 33)))
    (begin
        (map-set voter-public-keys tx-sender public-key)
        (ok true)))

(define-private (get-contract-principal)
    (as-contract tx-sender))

(define-private (create-vote-payload-v2 (poll-id uint) (option uint) (voter principal))
    {
        contract: (get-contract-principal),
        voter: voter,
        poll-id: poll-id,
        option: option
    })

(define-private (validate-signature-v2
    (payload {
        contract: principal,
        voter: principal,
        poll-id: uint,
        option: uint
    })
    (signature (buff 65))
    (public-key (buff 33)))
    (secp256k1-verify
        (sha256 (unwrap-panic (to-consensus-buff? payload)))
        signature
        public-key))

(define-public (vote-gasless-registered
    (poll-id uint)
    (option uint)
    (voter principal)
    (signature (buff 65)))
    (let (
        (poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND))
        (public-key (unwrap! (get-voter-public-key voter) ERR_PUBLIC_KEY_NOT_FOUND))
        (payload (create-vote-payload-v2 poll-id option voter))
    )
        (asserts! (is-poll-active poll-id) ERR_POLL_ENDED)
        (asserts! (not (has-voted poll-id voter)) ERR_ALREADY_VOTED)
        (asserts! (validate-option poll-id option) ERR_INVALID_OPTION)
        (asserts! (validate-signature-v2 payload signature public-key) ERR_INVALID_SIGNATURE)
        (map-set poll-votes { poll-id: poll-id, voter: voter } {
            option: option,
            block-height: stacks-block-height
        })
        (map-set vote-signatures { poll-id: poll-id, voter: voter } signature)
        (increment-vote-count poll-id option)
        (ok true)))

(define-public (add-comment (poll-id uint) (comment (string-ascii 280)))
    (let ((poll (unwrap! (get-poll poll-id) ERR_POLL_NOT_FOUND)))
        (asserts! (has-voted poll-id tx-sender) ERR_NO_VOTE_CAST)
        (map-set poll-comments { poll-id: poll-id, voter: tx-sender } comment)
        (ok true)))

(define-read-only (get-comment (poll-id uint) (voter principal))
    (map-get? poll-comments { poll-id: poll-id, voter: voter }))
