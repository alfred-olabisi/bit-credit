;; Title: BitCredit Protocol - Bitcoin-Native Trustless Lending
;;
;; Summary: 
;; Revolutionary peer-to-pool lending infrastructure leveraging Bitcoin's security 
;; through Stacks Layer 2, featuring algorithmic credit scoring and adaptive 
;; collateralization mechanisms for the decentralized economy.
;;
;; Description:
;; BitCredit introduces a paradigm shift in decentralized finance by creating 
;; Bitcoin's first comprehensive credit ecosystem. Users establish on-chain 
;; creditworthiness through verifiable transaction history, enabling progressive 
;; collateral reduction and preferential interest rates. The protocol implements 
;; sophisticated risk assessment algorithms that automatically adjust loan terms 
;; based on borrower reputation, creating a self-sustaining credit marketplace 
;; that grows stronger with each successful transaction. Built natively for 
;; Bitcoin's UTXO model and optimized for Stacks' Clarity smart contract language, 
;; ensuring maximum security and transparency.

;; PROTOCOL CONSTANTS

(define-constant CONTRACT-OWNER tx-sender)

;; Error Codes
(define-constant ERR-UNAUTHORIZED (err u1))
(define-constant ERR-INSUFFICIENT-BALANCE (err u2))
(define-constant ERR-INVALID-AMOUNT (err u3))
(define-constant ERR-LOAN-NOT-FOUND (err u4))
(define-constant ERR-LOAN-DEFAULTED (err u5))
(define-constant ERR-INSUFFICIENT-SCORE (err u6))
(define-constant ERR-ACTIVE-LOAN (err u7))
(define-constant ERR-NOT-DUE (err u8))
(define-constant ERR-INVALID-DURATION (err u9))
(define-constant ERR-INVALID-LOAN-ID (err u10))

;; Credit Score Parameters
(define-constant MIN-SCORE u50)
(define-constant MAX-SCORE u100)
(define-constant MIN-LOAN-SCORE u70)

;; DATA STRUCTURES

;; User Credit Profile Mapping
(define-map UserScores
  { user: principal }
  {
    score: uint,
    total-borrowed: uint,
    total-repaid: uint,
    loans-taken: uint,
    loans-repaid: uint,
    last-update: uint,
  }
)

;; Loan Registry
(define-map Loans
  { loan-id: uint }
  {
    borrower: principal,
    amount: uint,
    collateral: uint,
    due-height: uint,
    interest-rate: uint,
    is-active: bool,
    is-defaulted: bool,
    repaid-amount: uint,
  }
)

;; User Active Loan Tracking
(define-map UserLoans
  { user: principal }
  { active-loans: (list 20 uint) }
)

;; PROTOCOL STATE VARIABLES

(define-data-var next-loan-id uint u0)
(define-data-var total-stx-locked uint u0)

;; CORE PROTOCOL FUNCTIONS

;; Initialize Credit Profile
;; Creates a new credit profile for first-time protocol users
(define-public (initialize-score)
  (let ((sender tx-sender))
    (asserts! (is-none (map-get? UserScores { user: sender })) ERR-UNAUTHORIZED)
    (ok (map-set UserScores { user: sender } {
      score: MIN-SCORE,
      total-borrowed: u0,
      total-repaid: u0,
      loans-taken: u0,
      loans-repaid: u0,
      last-update: stacks-block-height,
    }))
  )
)