import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 481/2009 — PRODER action 4.3.1 «Serviços de aconselhamento agrícola», batch 007

Regulation in the [anexo]: subaction 4.3.1.1 (development of advisory services, aid to the
advisory entities) and 4.3.1.2 (purchase of advisory services, aid to farmers).

## Articles formalized (all, [anexo])
4 d) (young farmer: more than 18 and less than 40 years old at application), 8 (operation
eligibility: ≤ 3 years, start after recognition, funding, coherence), 9 (beneficiary obligations,
with the 5-year periods of h) and i) and the 6-month report of l)), 10 (60 % split 30/20/10 per
year, capped by the de minimis ceiling), 12 (concurso announced 10 consecutive days ahead; date of
sending = date of application), 14 (40 + 15 working days; missing documents → non-approval),
16 (10 working days to send the contract, 20 to return it, caducidade), 17 (start ≤ 6 months,
conclusion ≤ 36 months from signature, extension), 18 (5 working days for proofs, admissible
payment means, last instalment ≥ 20 %, ≤ 12 requests), 19 (30 working days, ≥ 1 visit),
20 (beneficiary eligibility, one service per three years), 22 (≤ 80 %, caps 1 500 € / 1 250 €),
25 (60 + 15 working days), 26 (5 working days, single payment request), 27 (30 working days),
28 (payment within 10 working days), 29 (control windows, 10 working days to answer).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); aid amounts are exact via `Law.scaled`
  (units of 10⁻⁵ cent). The de minimis ceiling of Reg. (CE) 1998/2006 (art. 10 n.º 3) is a
  parameter (the regulation is not in the DB); other de minimis aid of the entity is not modelled.
* Working-day periods use `Law.Prazos.addC` over a calendar `Cal`; days are `Date.toDays` numbers.
  Month/year periods use `Law.Prazos.addMonths` (CC 279 c)); "cinco anos" = 60 months.
* Art. 4 d): age in completed years. "mais de 18" read as ≥ 19 completed years (reading A) or as
  "past the 18th birthday" (≥ 18, reading B); they differ only at 18 completed years
  (`young_readings_differ_only_at_18`).
* Art. 8 a) "sem prejuízo do disposto no artigo 31.º": art. 31 (read) is a transitional rule on
  expenses made after recognition; it is an input flag here.
* Art. 12 n.º 1 "com a antecedência de 10 dias seguidos" read as "at least 10 days before".
* Art. 16 n.º 2: the 20 working days are counted from the beneficiary's receipt of the contract
  (the text does not say from when).
* Art. 20 n.º 2 "um serviço por cada período de três anos" read as a rolling 36-month window.
* Judgment calls ("coerência técnica e financeira", "casos excepcionais e devidamente
  justificados", "quando se justifique") are Bool inputs.

## Notes (not findings)
* Art. 9 i) "durante o período de cinco anos ... ou até ao termo da operação" lacks h)'s "se tal termo
  ultrapassar os cinco anos": read as the later date (like h)) or the earlier one the lock on
  equipment differs (`lock_readings_differ`: 5 years vs under 3 years for an operation ending at
  month 35). The parallel with h) favours the later date.
* Art. 17: absent an extension the operation concludes ≤ 36 months after signature, so the second
  limb of art. 9 h) ("se tal termo ultrapassar os cinco anos") only bites after an art. 17 n.º 2
  extension; such an extension can also take the operation past art. 8's three-year maximum and
  past the third year of art. 10 n.º 2's split (no share for a 4th year). Post-approval extension,
  so a note.
* Art. 18 n.º 4 vs art. 10 n.º 2: if "montante da última prestação" were the aid paid and every
  payment only paid the share of its own year, the last (3rd-year) instalment would be ≤ 10 % of the
  cost, below the 20 % floor (`last_instalment_vs_year3_share`). Payments follow execution (n.º 4),
  so the last one may cover expenses of earlier years, and the usual reading is the expense of the
  last claim: a note.
* Arts. 14 / 25: if the parecer is received on its last day, the decision reaches the applicant at
  the latest 55 (4.3.1.1) / 75 (4.3.1.2) working days after the close of applications
  (`decision_chain_431_1`, `decision_chain_431_2`).
* Art. 22: the 80 % rate stops mattering above 1 875 € (priority farmers) / 1 562,50 € (others) of
  eligible cost (`cap_binds_priority`, `cap_binds_other`).
* Art. 28 cites art. 9 j) and art. 21 c): both (read) require a specific bank account; consistent.

## Findings
None.

## Left out
Art. 4 a)–c), e)–g) (definitions with nothing to decide; e) "termo da operação" is the contract
date used as an input), art. 9 a)–g), j) and art. 20 n.º 1 a)–g) as Bool conditions only,
art. 14 n.º 1 / 25 n.º 1 (contents of the parecer, ranking by art. 11 / 23 not in this batch),
art. 19 n.º 3, 5 / 27 n.º 3–4 (contents and communication of the report), art. 29 n.º 1 reference
to Reg. 1698/2005 art. 72 (not in the DB), DL 37-A/2008 obligations and caducidade rule (not read).
-/

namespace Law.Acts.Portaria_481_2009.P007

open Law Law.Prazos

/-! ## Art. 4 d) — young farmer -/

/-- Age in completed years at date `t` of someone born on `b`. -/
def ageAt (b t : Date) : Nat :=
  t.y - b.y - (if t.m < b.m || (t.m == b.m && t.d < b.d) then 1 else 0)

/-- Source: Portaria 481/2009 [anexo] art. 4 d) (vigor 1900-01-01). Young farmer, reading A: «mais de 18 e menos de 40 anos» at the application date, in completed years (19..39). -/
def youngFarmerA (age : Nat) : Bool := 18 < age && age < 40

/-- Source: Portaria 481/2009 [anexo] art. 4 d) (vigor 1900-01-01). Young farmer, reading B: past the 18th birthday and before the 40th (18..39 completed years). -/
def youngFarmerB (age : Nat) : Bool := 18 ≤ age && age < 40

/-- Source: Portaria 481/2009 [anexo] art. 4 d) (vigor 1900-01-01). Young farmer from birth date and application date (reading A). -/
def youngFarmer (birth application : Date) : Bool := youngFarmerA (ageAt birth application)

theorem young_readings_differ_only_at_18 (a : Nat) :
    youngFarmerA a ≠ youngFarmerB a ↔ a = 18 := by
  unfold youngFarmerA youngFarmerB
  by_cases h : a = 18
  · subst h; decide
  · constructor
    · intro hne; exfalso; apply hne
      by_cases h1 : 18 < a <;> by_cases h2 : a < 40 <;> simp_all <;> omega
    · intro h'; exact absurd h' h

/-! ## Art. 8 — operation eligibility (4.3.1.1) -/

/-- Source: Portaria 481/2009 [anexo] art. 8 (vigor 1900-01-01). Maximum duration of the operation: three years (months). -/
def maxDurationMonths : Nat := 36

/-- Source: Portaria 481/2009 [anexo] art. 8 a)-c) (vigor 1900-01-01). Eligible operation: lasts at most three years, starts after recognition as advisory entity (or the art. 31 transitional case applies), funding secured, technical and financial coherence. -/
def operationEligible (recognition start finish : Date) (art31 funding coherent : Bool) : Bool :=
  decide (finish ≤ addMonths start maxDurationMonths) &&
  (decide (recognition < start) || art31) && funding && coherent

/-! ## Art. 9 — obligations of the beneficiaries (4.3.1.1) -/

/-- The Bool obligations of art. 9 a)-g), j). -/
structure Art9Duties where
  executesPerContract : Bool    -- a)
  publicises : Bool             -- b)
  publicProcurement : Bool      -- c) (true when not applicable)
  taxAndSocialSecurity : Bool   -- d)
  safetyAtWork : Bool           -- e)
  legalConditionsUntilEnd : Bool -- f)
  accounting : Bool             -- g)
  specificBankAccount : Bool    -- j)

/-- Source: Portaria 481/2009 [anexo] art. 9 h) (vigor 1900-01-01). End of the duty to keep the advisory-entity requirements: five years from the contract, or the term of the operation if later. -/
def keepRequirementsUntil (contract termo : Date) : Date :=
  let five := addMonths contract 60
  if termo ≤ five then five else termo

/-- Source: Portaria 481/2009 [anexo] art. 9 i) (vigor 1900-01-01). End of the ban on leasing, selling or encumbering co-financed equipment without authorisation, reading «ou até ao termo» as the later date. -/
def equipmentLockLater (contract termo : Date) : Date :=
  let five := addMonths contract 60
  if termo ≤ five then five else termo

/-- Source: Portaria 481/2009 [anexo] art. 9 i) (vigor 1900-01-01). Same, reading «ou até ao termo» as the earlier date. -/
def equipmentLockEarlier (contract termo : Date) : Date :=
  let five := addMonths contract 60
  if termo ≤ five then termo else five

/-- Source: Portaria 481/2009 [anexo] art. 9 i) (vigor 1900-01-01). A disposal of equipment on date `d` breaches i) unless authorised beforehand by the managing authority (reading: later date). -/
def equipmentDisposalBreach (contract termo d : Date) (authorised : Bool) : Bool :=
  !authorised && decide (contract ≤ d) && decide (d ≤ equipmentLockLater contract termo)

/-- Source: Portaria 481/2009 [anexo] art. 9 l) (vigor 1900-01-01). Impact report due six months after the aid is received in full. -/
def reportDue (fullReceipt : Date) : Date := addMonths fullReceipt 6

/-- Source: Portaria 481/2009 [anexo] art. 9 a)-l) (vigor 1900-01-01). Compliance at date `today`: Bool duties, requirements kept, no unauthorised disposal, report delivered if due. -/
def art9Compliant (o : Art9Duties) (contract termo today : Date)
    (requirementsKept : Bool) (disposal : Option (Date × Bool))
    (fullReceipt : Option Date) (reportDelivered : Option Date) : Bool :=
  o.executesPerContract && o.publicises && o.publicProcurement && o.taxAndSocialSecurity &&
  o.safetyAtWork && o.legalConditionsUntilEnd && o.accounting && o.specificBankAccount &&
  (requirementsKept || decide (keepRequirementsUntil contract termo < today)) &&
  (match disposal with
   | none => true
   | some (d, auth) => !equipmentDisposalBreach contract termo d auth) &&
  (match fullReceipt with
   | none => true
   | some r =>
     match reportDelivered with
     | some s => decide (s ≤ reportDue r)
     | none => decide (today ≤ reportDue r))

/-- The two readings of art. 9 i) differ: operation signed 15 Jan 2010, ending 31 Dec 2012. -/
theorem lock_readings_differ :
    equipmentLockLater ⟨2010, 1, 15⟩ ⟨2012, 12, 31⟩ = ⟨2015, 1, 15⟩ ∧
    equipmentLockEarlier ⟨2010, 1, 15⟩ ⟨2012, 12, 31⟩ = ⟨2012, 12, 31⟩ := by decide

/-! ## Art. 10 — aid for 4.3.1.1 -/

/-- Source: Portaria 481/2009 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Aid level: 60 % of the total eligible cost (milli-percent). -/
def rate431_1 : Rate := 60000

/-- Source: Portaria 481/2009 [anexo] art. 10 n.º 2 a)-c) (vigor 1900-01-01). Share of year `k` (1..3): 30 %, 20 %, 10 % of the total eligible cost; none otherwise. -/
def yearShare : Nat → Rate
  | 1 => 30000
  | 2 => 20000
  | 3 => 10000
  | _ => 0

/-- Source: Portaria 481/2009 [anexo] art. 10 n.º 1-3 (vigor 1900-01-01). Non-repayable aid (10⁻⁵ cent): 60 % of the eligible cost, limited to the de minimis ceiling (cents) for three financial years per entity. -/
def aid431_1 (cost deMinimisCeiling : Cents) : Int :=
  min (scaled cost rate431_1) (deMinimisCeiling * 100000)

/-- Source: Portaria 481/2009 [anexo] art. 10 n.º 2-3 (vigor 1900-01-01). Aid of year `k`: the year share, scaled down proportionally when the ceiling binds (exact rational: numerator / 60000). -/
def yearAidNum (cost deMinimisCeiling : Cents) (k : Nat) : Int :=
  aid431_1 cost deMinimisCeiling * yearShare k

theorem shares_sum : yearShare 1 + yearShare 2 + yearShare 3 = rate431_1 := by decide

theorem aid431_1_le (cost c : Cents) : aid431_1 cost c ≤ scaled cost rate431_1 := by
  unfold aid431_1; omega

/-! ## Art. 12 — applications -/

/-- Source: Portaria 481/2009 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The concurso is announced by the managing authority at least 10 consecutive days before the publicity of the opening notice (days as `toDays`). -/
def announcementOk (announced avisoPublicity : Nat) : Bool := announced + 10 ≤ avisoPublicity

/-- Source: Portaria 481/2009 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The date of electronic sending is the date of application. -/
def applicationDate (sent : Date) : Date := sent

/-! ## Arts. 14 and 25 — analysis and decision of applications -/

/-- Source: Portaria 481/2009 [anexo] art. 14 n.º 3 (vigor 1900-01-01). DRAP opinion due 40 working days after the close of applications (4.3.1.1). -/
def opinionDue431_1 (C : Cal) (close : Nat) : Nat := addC C.biz close 40

/-- Source: Portaria 481/2009 [anexo] art. 25 n.º 3 (vigor 1900-01-01). DRAP opinion due 60 working days after the close of applications (4.3.1.2). -/
def opinionDue431_2 (C : Cal) (close : Nat) : Nat := addC C.biz close 60

/-- Source: Portaria 481/2009 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Decision communicated within 15 working days of receipt of the opinion. Same rule in Source: Portaria 481/2009 [anexo] art. 25 n.º 4 (vigor 1900-01-01). -/
def decisionDue (C : Cal) (opinionReceived : Nat) : Nat := addC C.biz opinionReceived 15

/-- Source: Portaria 481/2009 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Requested documents missing or no answer is ground for non-approval. Same rule in Source: Portaria 481/2009 [anexo] art. 25 n.º 2 (vigor 1900-01-01). -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

theorem decision_chain_431_1 (C : Cal) (close : Nat) :
    decisionDue C (opinionDue431_1 C close) = addC C.biz close 55 := by
  unfold decisionDue opinionDue431_1; rw [← addC_add]

theorem decision_chain_431_2 (C : Cal) (close : Nat) :
    decisionDue C (opinionDue431_2 C close) = addC C.biz close 75 := by
  unfold decisionDue opinionDue431_2; rw [← addC_add]

/-! ## Art. 16 — financing contract -/

/-- Source: Portaria 481/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 working days of receiving the manager's decision. -/
def contractSendDue (C : Cal) (decisionReceived : Nat) : Nat := addC C.biz decisionReceived 10

/-- Source: Portaria 481/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The beneficiary has 20 working days (from receipt of the contract) to return it signed. -/
def contractReturnDue (C : Cal) (contractReceived : Nat) : Nat := addC C.biz contractReceived 20

/-- Source: Portaria 481/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The right to sign the contract lapses (caducidade) if it is not returned signed in time. -/
def rightLapses (C : Cal) (contractReceived : Nat) (returned : Option Nat) : Bool :=
  match returned with
  | none => true
  | some r => decide (contractReturnDue C contractReceived < r)

/-! ## Art. 17 — execution periods (4.3.1.1) -/

/-- Source: Portaria 481/2009 [anexo] art. 17 n.º 1-2 (vigor 1900-01-01). Physical execution starts ≤ 6 months and concludes ≤ 36 months after signature, plus any extension the manager authorises in exceptional, justified cases. -/
def executionOk (signature start finish : Date) (exceptional authorised : Bool)
    (extStart extFinish : Nat) : Bool :=
  let e := exceptional && authorised
  let es := if e then extStart else 0
  let ef := if e then extFinish else 0
  decide (start ≤ addMonths signature (6 + es)) && decide (finish ≤ addMonths signature (36 + ef))

/-! ## Arts. 18, 19, 26, 27, 28 — payment requests and payment -/

inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 481/2009 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Only transfer, debit or cheque, proved by bank statement, are accepted. Same rule in Source: Portaria 481/2009 [anexo] art. 26 n.º 3 (vigor 1900-01-01). -/
def meansAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 481/2009 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Proofs of expenditure delivered to the DRAP within 5 working days of the payment request. Same period in Source: Portaria 481/2009 [anexo] art. 26 n.º 2 (vigor 1900-01-01) (with a copy of the action plan). -/
def proofsDue (C : Cal) (requestDay : Nat) : Nat := addC C.biz requestDay 5

/-- Source: Portaria 481/2009 [anexo] art. 18 n.º 4 (vigor 1900-01-01). The last instalment is at least 20 % of the total eligible expenditure. -/
def lastInstalmentOk (last totalEligible : Cents) : Bool := 100 * last ≥ 20 * totalEligible

/-- Source: Portaria 481/2009 [anexo] art. 18 n.º 5 (vigor 1900-01-01). At most 12 payment requests per operation (4.3.1.1). -/
def maxRequests431_1 : Nat := 12

/-- Source: Portaria 481/2009 [anexo] art. 26 n.º 4 (vigor 1900-01-01). A single payment request, for the advisory service provided (4.3.1.2). -/
def maxRequests431_2 : Nat := 1

/-- Source: Portaria 481/2009 [anexo] art. 18 n.º 1-5 (vigor 1900-01-01). A schedule of payment requests (amounts in cents, all with accepted means) is admissible. -/
def scheduleOk (instalments : List Cents) (totalEligible : Cents) (allMeansOk : Bool) : Bool :=
  allMeansOk && decide (instalments.length ≤ maxRequests431_1) &&
  (match instalments.getLast? with
   | none => true
   | some l => lastInstalmentOk l totalEligible)

/-- Source: Portaria 481/2009 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Analysis report within 30 working days of the payment request. Same in Source: Portaria 481/2009 [anexo] art. 27 n.º 1 (vigor 1900-01-01). -/
def analysisDue (C : Cal) (requestDay : Nat) : Nat := addC C.biz requestDay 30

/-- Source: Portaria 481/2009 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Missing complementary elements are ground for non-approval of the payment request. Same in Source: Portaria 481/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). -/
def paymentNonApproval (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 481/2009 [anexo] art. 19 n.º 4 (vigor 1900-01-01). At least one on-site visit during execution. -/
def visitsOk (visitsDuringExecution : Nat) : Bool := 1 ≤ visitsDuringExecution

/-- Source: Portaria 481/2009 [anexo] art. 28 (vigor 1900-01-01). IFAP pays by bank transfer into the specific account within 10 working days of the expenditure authorisation. -/
def paymentDue (C : Cal) (authorisation : Nat) : Nat := addC C.biz authorisation 10

/-- Reading where the last instalment can only pay the 3rd-year share (≤ 10 % of the cost):
then the 20 % floor of art. 18 n.º 4 is unreachable for any positive cost. -/
theorem last_instalment_vs_year3_share (cost last : Cents) (hc : 0 < cost)
    (h : 100000 * last ≤ scaled cost (yearShare 3)) : lastInstalmentOk last cost = false := by
  unfold lastInstalmentOk; unfold scaled yearShare at h
  simp only [Cents] at *; simp only [decide_eq_false_iff_not]; omega

/-! ## Art. 20 — eligibility of farmers (4.3.1.2) -/

/-- The conditions of art. 20 n.º 1 a)-g). -/
structure FarmerConditions where
  isLegalPerson : Bool
  legallyConstituted : Bool  -- a) (only for legal persons)
  taxSocialRegular : Bool    -- b)
  notExcluded : Bool         -- c)
  holdsHolding : Bool        -- d)
  legalConditions : Bool     -- e)
  accounting : Bool          -- f)
  contractedRecognised : Bool -- g)

/-- Source: Portaria 481/2009 [anexo] art. 20 n.º 1-2 (vigor 1900-01-01). Eligible farmer: conditions a)-g) (a) only for legal persons) and no other supported service in the preceding three years (rolling window). -/
def farmerEligible (f : FarmerConditions) (previousService : Option Date) (now : Date) : Bool :=
  (!f.isLegalPerson || f.legallyConstituted) && f.taxSocialRegular && f.notExcluded &&
  f.holdsHolding && f.legalConditions && f.accounting && f.contractedRecognised &&
  (match previousService with
   | none => true
   | some p => decide (addMonths p 36 ≤ now))

/-! ## Art. 22 — aid for 4.3.1.2 -/

/-- Source: Portaria 481/2009 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Maximum aid level: 80 % of the total eligible cost, for three years. -/
def rate431_2 : Rate := 80000

/-- Source: Portaria 481/2009 [anexo] art. 22 n.º 2 a)-b) (vigor 1900-01-01). Cap: 1 500 € for young farmers or farmers in nitrate-vulnerable or Natura 2000 areas, 1 250 € for the others (cents). -/
def cap431_2 (young nitrates natura : Bool) : Cents :=
  if young || nitrates || natura then 150000 else 125000

/-- Source: Portaria 481/2009 [anexo] art. 22 n.º 1-2 (vigor 1900-01-01). Maximum non-repayable aid (10⁻⁵ cent): min(80 % of cost, cap). -/
def maxAid431_2 (cost : Cents) (young nitrates natura : Bool) : Int :=
  min (scaled cost rate431_2) (cap431_2 young nitrates natura * 100000)

theorem cap_binds_priority (cost : Cents) (h : 187500 < cost) :
    maxAid431_2 cost true false false = 150000 * 100000 := by
  unfold maxAid431_2 cap431_2 scaled rate431_2; simp only [Cents] at *; simp; omega

theorem cap_binds_other (cost : Cents) (h : 156250 < cost) :
    maxAid431_2 cost false false false = 125000 * 100000 := by
  unfold maxAid431_2 cap431_2 scaled rate431_2; simp only [Cents] at *; simp; omega

theorem rate_applies_other (cost : Cents) (h : cost ≤ 156250) :
    maxAid431_2 cost false false false = cost * 80000 := by
  unfold maxAid431_2 cap431_2 scaled rate431_2; simp only [Cents] at *; simp; omega

/-! ## Art. 29 — control -/

inductive Subaction | dev431_1 | acq431_2
  deriving DecidableEq, Repr

/-- Source: Portaria 481/2009 [anexo] art. 29 n.º 1, 2, 4 (vigor 1900-01-01). Operation open to control on date `d`: from the contract (4.3.1.1 only, n.º 1) until 24 months after final payment (both subactions, n.º 2 and 4). -/
def subjectToControl (s : Subaction) (contract finalPayment : Date) (d : Date) : Bool :=
  let upper := decide (d ≤ addMonths finalPayment 24)
  match s with
  | .dev431_1 => decide (contract ≤ d) && upper
  | .acq431_2 => upper

/-- Source: Portaria 481/2009 [anexo] art. 29 n.º 3-4 (vigor 1900-01-01). Controls may be unannounced; the beneficiary answers on the visit report within 10 working days of notification. -/
def controlAnswerDue (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

end Law.Acts.Portaria_481_2009.P007
