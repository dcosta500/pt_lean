import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 231/2011 — PRODER support for rural school centres in the Algarve (anexo, arts. 8–21, part)

## Articles formalized (all `[anexo]`, vigor 1900-01-01)
* art. 8 — beneficiary obligations a)–l), incl. the document-retention period of h)
  ("até três anos após a data de encerramento do PRODER") (`Obligations`, `art8Compliant`,
  `art8RetentionEnd`).
* art. 9 — non-reimbursable subsidy at 100 % of eligible expense, of which the national component
  (25 %) is borne by the beneficiary (`art9Support`, `art9NationalShare`, `art9OtherShare`).
* art. 12 — notice of the submission period at least 10 consecutive days ahead; date of sending is
  the date of submission; mandatory DRE Algarve opinion (`art12NoticeOk`, `art12Admissible`).
* art. 14 — DRAP-ALG opinion within 60 working days of the end of the submission period; decision
  communicated within 35 working days of receipt of the opinion; missing documents are a ground for
  non-approval (`art14OpinionDeadline`, `art14DecisionDeadline`, `art14RefusalGround`).
* art. 15 — IFAP sends the contract within 10 working days of notification of approval; the
  beneficiary returns it signed within 20 working days, failing which the right lapses
  (`art15SendDeadline`, `art15ReturnDeadline`, `art15Lapsed`).
* art. 16 — physical execution starts within six months of signature, extendable by the gestor
  (`art16StartDeadline`, `art16StartOk`).
* art. 18 — supporting documents within 5 working days of submission; accepted means of payment;
  advance against a guarantee of 110 %; last instalment at least 20 % of total eligible expense
  (`art18ProofDeadline`, `art18PaymentMeansOk`, `art18GuaranteeRequired`, `art18LastInstalmentOk`).
* art. 19 — analysis report within 30 working days of submission; missing elements as refusal
  ground (`art19ReportDeadline`, `art19RefusalGround`).
* art. 20 — payment within 10 working days of the expense authorisation; proportional reduction
  when the final eligible investment is below the approved one (`art20PaymentDeadline`,
  `art20AdjustedSupport`).
* art. 21 — controls from the contract date; 10 working days to comment on the visit report
  (`art21UnderControl`, `art21ReplyDeadline`).

## Modelling choices
* Days are `Date.toDays` numbers; "dias úteis" are counted with `Law.Prazos.addC C.biz` on an
  arbitrary calendar `C` (start day excluded). "10 dias seguidos" (art. 12) are calendar days.
* "seis meses" (art. 16) and "três anos" (art. 8 h)) use `Law.Prazos.addMonths` (CC 279 c)).
* Money in cents, rates in milli-percent (`Law.Common`). Products are kept exact (units of
  10⁻⁵ cent); the statute gives no rounding rule.
* "constituindo … fundamento para a não aprovação" (arts. 14 n.º 2, 19 n.º 2) is modelled as a
  *ground* that permits refusal, not as automatic refusal.
* Art. 15 n.º 2: the 20 working days run from the beneficiary's receipt of the contract (input),
  since the text attaches the period to the beneficiary "que dispõe de 20 dias úteis".
* Art. 8 a)–g), i)–l) and art. 12 n.º 3 (contents of the DRE opinion) turn on facts outside the
  text: they are Bool inputs.

## Notes (not findings)
* Art. 9 n.º 2: "taxa de apoio é de 100 %" while the 25 % national component is "assegurada pelos
  beneficiários" — so the beneficiary funds a quarter of its own 100 % support; only 75 % is
  external. Coherent design (public beneficiaries), shown in `art9_beneficiary_net`.
* Art. 14 n.º 5 refers to "parecer previsto no n.º 4"; the opinion is created by n.º 1 and timed by
  n.º 4 — same opinion, harmless.
* Art. 18 n.º 5 caps all earlier instalments (incl. any advance) at 80 % of total eligible expense
  (`art18_prior_le_80`).

## Findings
None.

## Left out
* Obligations under DL 37-A/2008 and EU Regulations 65/2011 and 1698/2005 (only referred to).
-/

namespace Law.Acts.Portaria_231_2011.P007

open Law Law.Prazos

/-! ## Art. 8 — obligations -/

/-- Facts relevant to the obligations of art. 8 a)–l) (each turns on facts outside the text). -/
structure Obligations where
  executesPerContract : Bool    -- a)
  publicProcurement : Bool      -- b)
  publicity : Bool              -- c)
  taxAndSocialSecurity : Bool   -- d)
  workSafety : Bool             -- e)
  reportsChanges : Bool         -- f)
  separateAccounting : Bool     -- g)
  keepsDocuments : Bool         -- h) (documents kept and organised; timing via `art8RetentionEnd`)
  specificAccount : Bool        -- i)
  maintainsInfrastructure : Bool -- j)
  opensCentresToCommunity : Bool -- l)
  deriving Repr

/-- Source: Portaria 231/2011 [anexo] art. 8 (vigor 1900-01-01). The beneficiary complies only if
every obligation a)–l) is met (in addition to those of DL 37-A/2008, not modelled). -/
def art8Compliant (o : Obligations) : Bool :=
  o.executesPerContract && o.publicProcurement && o.publicity && o.taxAndSocialSecurity &&
  o.workSafety && o.reportsChanges && o.separateAccounting && o.keepsDocuments &&
  o.specificAccount && o.maintainsInfrastructure && o.opensCentresToCommunity

/-- Source: Portaria 231/2011 [anexo] art. 8 h) (vigor 1900-01-01). Documents must be kept "até três
anos após a data de encerramento do PRODER": last day of the retention duty. -/
def art8RetentionEnd (proderClosure : Date) : Date := addMonths proderClosure 36

/-- Art. 8 h): is the retention duty still running on `today`? -/
def art8MustStillKeep (proderClosure today : Date) : Bool :=
  decide (today.key ≤ (art8RetentionEnd proderClosure).key)

/-! ## Art. 9 — form and level of support -/

/-- Source: Portaria 231/2011 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Support rate: 100 %. -/
def art9SupportRate : Rate := 100000

/-- Source: Portaria 231/2011 [anexo] art. 9 n.º 2 (vigor 1900-01-01). National component: 25 %,
borne by the beneficiaries. -/
def art9NationalRate : Rate := 25000

/-- Source: Portaria 231/2011 [anexo] art. 9 n.ºs 1–2 (vigor 1900-01-01). Non-reimbursable subsidy
of 100 % of eligible expense (exact, units of 10⁻⁵ cent). -/
def art9Support (eligible : Cents) : Int := scaled eligible art9SupportRate

/-- Source: Portaria 231/2011 [anexo] art. 9 n.º 2 (vigor 1900-01-01). National component of the
support (25 %), assured by the beneficiary itself (units of 10⁻⁵ cent). -/
def art9NationalShare (eligible : Cents) : Int := scaled eligible art9NationalRate

/-- The remainder of the support, not borne by the beneficiary (units of 10⁻⁵ cent). -/
def art9OtherShare (eligible : Cents) : Int := art9Support eligible - art9NationalShare eligible

/-- Support equals the eligible expense (converted to 10⁻⁵ cent). -/
theorem art9_full_cover (e : Cents) : art9Support e = e * 100000 := rfl

/-- The beneficiary's own contribution is exactly a quarter of the support it receives: only 75 %
of the eligible expense is externally financed. -/
theorem art9_beneficiary_net (e : Cents) :
    art9OtherShare e = e * 75000 ∧ 4 * art9NationalShare e = art9Support e := by
  unfold art9OtherShare art9Support art9NationalShare scaled art9SupportRate art9NationalRate
  constructor <;> omega

/-! ## Art. 12 — submission of applications -/

/-- Source: Portaria 231/2011 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Minimum notice: 10
consecutive days before the start of the submission period. -/
def art12MinNoticeDays : Nat := 10

/-- Source: Portaria 231/2011 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The opening is announced
"com uma antecedência não inferior a 10 dias seguidos" relative to the start of submission. -/
def art12NoticeOk (announced periodStart : Nat) : Bool :=
  decide (announced + art12MinNoticeDays ≤ periodStart)

/-- Source: Portaria 231/2011 [anexo] art. 12 n.ºs 1–3 (vigor 1900-01-01). An application is
admissible when sent (date of sending = date of submission, n.º 2) within the period, electronically
confirmed, and accompanied by the DRE Algarve opinion (n.º 3). -/
def art12Admissible (periodStart periodEnd sent : Nat) (confirmed hasDreOpinion : Bool) : Bool :=
  decide (periodStart ≤ sent ∧ sent ≤ periodEnd) && confirmed && hasDreOpinion

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 231/2011 [anexo] art. 14 n.º 4 (vigor 1900-01-01). DRAP-ALG opinion within 60
working days from the end of the submission period. -/
def art14OpinionDeadline (C : Cal) (submissionEnd : Nat) : Nat := addC C.biz submissionEnd 60

/-- Source: Portaria 231/2011 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Decision (gestor, after the
comissão de gestão) communicated by DRAP-ALG within 35 working days of receipt of the opinion. -/
def art14DecisionDeadline (C : Cal) (opinionReceived : Nat) : Nat := addC C.biz opinionReceived 35

/-- Source: Portaria 231/2011 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Failure to deliver requested
documents, or no reply, is a ground for non-approval (only when the request was made). -/
def art14RefusalGround (requested delivered : Bool) : Bool := requested && !delivered

/-- If the opinion arrives on time, the decision is communicated at the latest 95 working days
after the end of the submission period. -/
theorem art14_total_bound (C : Cal) (submissionEnd received : Nat)
    (h : received ≤ art14OpinionDeadline C submissionEnd) :
    art14DecisionDeadline C received ≤ addC C.biz submissionEnd 95 := by
  unfold art14DecisionDeadline art14OpinionDeadline at *
  have h1 := addC_mono_s C.biz h 35
  rw [← addC_add] at h1
  exact h1

/-! ## Art. 15 — financing contract -/

/-- Source: Portaria 231/2011 [anexo] art. 15 n.º 2 (vigor 1900-01-01). IFAP sends the contract within
10 working days of the gestor's notification of approval. -/
def art15SendDeadline (C : Cal) (approvalNotified : Nat) : Nat := addC C.biz approvalNotified 10

/-- Source: Portaria 231/2011 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The beneficiary has 20
working days to return the contract duly signed. -/
def art15ReturnDeadline (C : Cal) (contractReceived : Nat) : Nat := addC C.biz contractReceived 20

/-- Source: Portaria 231/2011 [anexo] art. 15 n.º 2 (vigor 1900-01-01). "sob pena de caducidade do
direito à celebração do contrato": the right lapses if the signed contract is not returned in time
(`returned = none` means never returned). -/
def art15Lapsed (C : Cal) (contractReceived : Nat) (returned : Option Nat) : Bool :=
  match returned with
  | none => true
  | some r => decide (art15ReturnDeadline C contractReceived < r)

/-! ## Art. 16 — execution -/

/-- Source: Portaria 231/2011 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Physical execution must start
within six months of the signature of the financing contract. -/
def art16StartDeadline (signature : Date) : Date := addMonths signature 6

/-- Source: Portaria 231/2011 [anexo] art. 16 n.ºs 1–2 (vigor 1900-01-01). Start is timely if within
six months, or within an extended deadline the gestor authorised "em casos excepcionais e
devidamente justificados" (`extension`, judgment of the gestor). -/
def art16StartOk (signature start : Date) (extension : Option Date) : Bool :=
  decide (start.key ≤ (art16StartDeadline signature).key) ||
  match extension with
  | none => false
  | some e => decide (start.key ≤ e.key)

/-! ## Art. 18 — payment claims -/

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Proofs of expense delivered
to DRAP-ALG within five working days of submission of the payment claim. -/
def art18ProofDeadline (C : Cal) (submitted : Nat) : Nat := addC C.biz submitted 5

/-- Means of payment of an expense. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Only expenses paid by bank
transfer, debit or cheque, evidenced by the bank statement, are accepted. -/
def art18PaymentMeansOk (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Guarantee rate for an
advance: 110 %. -/
def art18GuaranteeRate : Rate := 110000

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Guarantee required for an
advance (units of 10⁻⁵ cent); an advance is only possible when the contract provides for it. -/
def art18GuaranteeRequired (advance : Cents) : Int := scaled advance art18GuaranteeRate

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 4 (vigor 1900-01-01). An advance claim is admissible
if the contract provides for it and the guarantee posted covers 110 % of the advance. -/
def art18AdvanceOk (inContract : Bool) (advance guarantee : Cents) : Bool :=
  inContract && decide (art18GuaranteeRequired advance ≤ guarantee * 100000)

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Last-instalment floor: 20 %. -/
def art18LastMinRate : Rate := 20000

/-- Source: Portaria 231/2011 [anexo] art. 18 n.º 5 (vigor 1900-01-01). The last instalment must be
at least 20 % of total eligible expense of the operation. -/
def art18LastInstalmentOk (totalEligible last : Cents) : Bool :=
  decide (scaled totalEligible art18LastMinRate ≤ last * 100000)

/-- If the instalments add up to the total eligible expense, all earlier instalments (including any
advance) together are at most 80 % of it. -/
theorem art18_prior_le_80 (total last prior : Cents)
    (hsum : prior + last = total) (h : art18LastInstalmentOk total last = true) :
    prior * 100000 ≤ total * 80000 := by
  unfold art18LastInstalmentOk scaled art18LastMinRate at h
  simp only [decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-! ## Art. 19 — analysis of payment claims -/

/-- Source: Portaria 231/2011 [anexo] art. 19 n.º 1 (vigor 1900-01-01). DRAP-ALG analysis report
within 30 working days of the submission of the payment claim. -/
def art19ReportDeadline (C : Cal) (submitted : Nat) : Nat := addC C.biz submitted 30

/-- Source: Portaria 231/2011 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Failure to deliver requested
complementary elements, or no reply, is a ground for non-approval of the payment claim. -/
def art19RefusalGround (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 20 — payment -/

/-- Source: Portaria 231/2011 [anexo] art. 20 n.º 1 (vigor 1900-01-01). IFAP pays by transfer to the
specific account within 10 working days of the expense authorisation. -/
def art20PaymentDeadline (C : Cal) (authorised : Nat) : Nat := addC C.biz authorised 10

/-- Source: Portaria 231/2011 [anexo] art. 20 n.º 2 (vigor 1900-01-01). If the final eligible
investment is below the approved one, the support is reduced proportionally; returned as the exact
numerator over `approvedInv` (support × final / approved), i.e. `support * finalInv` when reduced,
`support * approvedInv` otherwise. -/
def art20AdjustedSupportNum (support approvedInv finalInv : Cents) : Int :=
  if finalInv < approvedInv then support * finalInv else support * approvedInv

/-- The adjustment never increases the support and is monotone in the final investment. -/
theorem art20_le_and_mono (s a f f' : Cents) (hs : 0 ≤ s) (h : f ≤ f') :
    art20AdjustedSupportNum s a f ≤ s * a ∧
    art20AdjustedSupportNum s a f ≤ art20AdjustedSupportNum s a f' := by
  unfold art20AdjustedSupportNum
  unfold Cents at *
  refine ⟨?_, ?_⟩
  · split
    · exact Int.mul_le_mul_of_nonneg_left (by omega) hs
    · exact Int.le_refl _
  · split <;> split
    · exact Int.mul_le_mul_of_nonneg_left h hs
    · exact Int.mul_le_mul_of_nonneg_left (by omega) hs
    · omega
    · exact Int.le_refl _

/-! ## Art. 21 — controls -/

/-- Source: Portaria 231/2011 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The operation is subject to
controls from the date the financing contract is concluded. -/
def art21UnderControl (contractDate day : Nat) : Bool := decide (contractDate ≤ day)

/-- Source: Portaria 231/2011 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Controls may be unannounced;
the beneficiary has 10 working days, from notification, to comment on the visit report. -/
def art21ReplyDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

end Law.Acts.Portaria_231_2011.P007
