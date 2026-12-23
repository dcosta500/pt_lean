import Law.Common
import Law.Prazos.Counting

/-!
# DL 76/2019 — Anexo III: bases of the electricity concessions (RNT, RND, BT), batch 028

The DB context `anexo3` holds three sets of concession bases with overlapping labels:
* Anexo III (RNT concession): Base XXXVII (resgate), Base XXXIX (termo);
* Anexo IV (RND, média e alta tensão): Bases III, VII, XIV, XXVIII, XXX, XXXIII, XXXIV, XXXV, XXXVII;
* Anexo V (BT municipal concessions): Bases III, XV, XXX, XXXII, XXXV, XXXVI, XXXVII, XXXIX.
Because the DB key is (act, ctx, label), "Base XXXVII" and "Base XXXIX" each name two or three different
articles; every one of them is formalized below, and each docstring says which annex it encodes.

## Articles formalized
All 20 texts of the batch (13 distinct labels): concession terms (35 / 20 years), renewal notice (2 years),
resgate (10 / 5 years from the start, ≥ 1 year notice, assumed assets, indemnity reference value),
end-of-term measures (last 2 years, continuation ≤ 1 year), RND network composition (< 10 MVA producers),
interruptions (36 h notice, exceptions, indemnity), caução (ceilings 25 000 000 € / 250 000 €, recourse,
1-month reconstitution, release after 1 year), contractual fines (ceilings 10 000 000 € / 50 000 €, levy from
the caução after 30 days), extinction (causes, quitação presumed after 1 year), resolution for breach
(grounds a)-i), excuses, prior warning, creditors' period ≤ 3 months, effect from communication).

## Modelling choices and readings
* Money in cents (`Law.Cents`). Dates are `Law.Date`; "n anos"/"um mês" that run from a
  fact are counted as calendar months with `addMonths` (same day, clamped to the last day of a
  shorter month). Hours (36 h) and days (30 days) are plain naturals.
* Resgate "decorridos que sejam 10 anos sobre a data de início do respetivo prazo" does not say whether the
  10 years must have run when the notice is sent or only when the resgate takes effect. Both readings are
  encoded (`resgateOkEffect`, `resgateOkNotice`); `resgate_notice_reading_stricter` and
  `resgate_readings_differ` give the relation and a separating case.
* Indemnity (resgate): the third entity "deve atender" to the net book value and lost profits; the amount is
  not fully determined, so we compute only the reference value the text names (net book value, or effective
  state value for abnormally deteriorated assets, plus lost profits as input). Anexos IV/V add that only
  ERSE-approved assets count (`indemnityRef_rnd_le_rnt`).
* Judgment ("interesse público", "medidas adequadas", "força maior", "violação grave", agreement of the
  concedente with the creditors' solution) is a `Bool` input.
* The notices of renewal and of resgate are counted back from the act, by the general rule of the
  Código Civil, art. 279 c) (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or
  the end of that month.

## Notes (not findings)
* Anexo V Base III n.º 1 fixes 20 years while n.º 2 says the term "é estabelecido no caderno de encargos";
  read as the tender documents stating the statutory term, no conflict.
* Anexo V Base XXXVI n.º 2 excuses only força maior; Anexo IV Base XXXIV n.º 2 also excuses facts the
  concedente accepts as justified (`excuse_bt_narrower`). A deliberate difference, noted only.
* Base XXVIII n.º 2 (Anexo IV) / Base XXX n.º 2 (Anexo V) let the caução be used for fines unpaid and
  uncontested, with no waiting period; the fines bases (n.º 3) require 30 days after notification but also
  cover contested fines whose reclamação failed (`levy_paths_differ`). Both are permissive; together they make
  the 30-day wait inoperative for uncontested fines (`uncontested_wait_bypassed`).
* `contested_fine_only_by_fines_base`: Anexo IV Base XXX n.º 3 and Anexo V Base XXXII n.º 3 send the
  fines to «a caução a que se refere a base XVIII», but in both annexes the caução is in another
  base, XXVIII (IV) and XXX (V). It is not a finding because these bases are no longer in force:
  they are part of DL 172/2006, which anexo III republishes, and DL 15/2022 art. 305 d) revoked «O
  Decreto-Lei n.º 172/2006, de 23 de agosto, na sua redação atual». DL 15/2022 art. 306 only keeps
  «A regulamentação vigente e relativa aos decretos-leis revogados». The theorem remains: in the
  encoding, only the fines base allows a contested and rejected fine to be taken from the caução.

## Findings
None. The wrong reference to «base XVIII» is in the notes, with the act that revoked the text.

## Left out
Anexo III Base XXXIX n.º 3 and Anexo IV Base XXXIII n.º 4 / Base VII n.º 3 are encoded only as Bool
conditions (rights transfer, prior vistoria, project documents); penalties for resolution are left to the
contract (Base XXXIV/XXXVI n.º 7); the forms of caução (n.º 5) are an enum without further rules.
-/

namespace Law.Acts.DL_76_2019.P028

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helper -/

/-- Add `k` calendar months, keeping the day and clamping it to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The three concessions of the context: Anexo III (RNT), Anexo IV (RND MT/AT), Anexo V (BT). -/
inductive Annex | rnt | rnd | bt
  deriving DecidableEq, Repr

/-! ## Term and renewal -/

/-- Source: DL 76/2019 [anexo3] art. Base III n.º 1 (vigor 1900-01-01). Anexo IV: RND concession lasts 35 years from the contract. -/
def termYearsRND : Nat := 35

/-- Source: DL 76/2019 [anexo3] art. Base III n.º 1 e n.º 2 (vigor 1900-01-01). Anexo V: BT concession lasts 20 years from the contract (stated in the caderno de encargos). -/
def termYearsBT : Nat := 20

def termEnd (contract : Date) (years : Nat) : Date := addYears contract years

/-- Source: DL 76/2019 [anexo3] art. Base III n.º 2 a n.º 4 (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. Anexo IV: renewal needs public interest and
either the concedente's notice (via DGEG) at least 2 years before the term, or an agreement reached
up to the term. -/
def renewalValidRND (contract : Date) (publicInterest : Bool) (notice agreement : Option Date) : Bool :=
  let e := termEnd contract termYearsRND
  publicInterest &&
    ((match notice with | some n => decide (n ≤ mesesAntes e 24) | none => false) ||
     (match agreement with | some a => decide (a ≤ e) | none => false))

/-- Contract of 28 February 2023, so the term ends on 28 February 2058: a notice of 29 February 2056
is a day late. -/
example : renewalValidRND ⟨2023, 2, 28⟩ true (some ⟨2056, 2, 29⟩) none = false := by decide

/-! ## Resgate (Anexo III Base XXXVII, Anexo IV Base XXXV, Anexo V Base XXXVII) -/

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.º 1 (Anexo III), art. Base XXXV n.º 1 (Anexo IV),
art. Base XXXVII n.º 1 (Anexo V) (vigor 1900-01-01). Years from the start of the term before a resgate. -/
def resgateMinYears : Annex → Nat
  | .rnt => 10
  | .rnd => 10
  | .bt => 5

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.º 2 (Anexo III / Anexo V), art. Base XXXV n.º 2 (Anexo IV) (vigor 1900-01-01). Registered letter at least one year before the effective date. -/
def resgateNoticeYears : Nat := 1

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.ºs 1 e 2 (Anexos III e V), art. Base XXXV n.ºs 1
e 2 (Anexo IV) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted
back. Reading E: the waiting period must have run at the effective date of the resgate. -/
def resgateOkEffect (a : Annex) (start notice eff : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (addYears start (resgateMinYears a) ≤ eff) &&
    decide (notice ≤ mesesAntes eff (12 * resgateNoticeYears))

/-- Notice on 29 February 2056 for 28 February 2057: the last day was 28 February 2056. -/
example : resgateOkEffect .rnt ⟨2040, 1, 1⟩ ⟨2056, 2, 29⟩ ⟨2057, 2, 28⟩ true = false := by decide

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.ºs 1 e 2 (Anexos III e V), art. Base XXXV n.ºs 1
e 2 (Anexo IV) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted
back. Reading N: the waiting period must have run when the resgate notice is sent. -/
def resgateOkNotice (a : Annex) (start notice eff : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (addYears start (resgateMinYears a) ≤ notice) &&
    decide (notice ≤ mesesAntes eff (12 * resgateNoticeYears))

/-- A notice given at least one year before a date is not after that date. -/
theorem mesesAntes_12_le (e : Date) (h1 : 1 ≤ e.m) (h2 : e.m ≤ 12) :
    (mesesAntes e 12).key ≤ e.key := by
  simp only [mesesAntes, Date.key]
  omega

theorem resgate_notice_reading_stricter (a : Annex) (s n e : Date) (pi : Bool)
    (h1 : 1 ≤ e.m) (h2 : e.m ≤ 12) :
    resgateOkNotice a s n e pi = true → resgateOkEffect a s n e pi = true := by
  unfold resgateOkNotice resgateOkEffect
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨hp, hs⟩, hn⟩
  have a1 : (addYears s (resgateMinYears a)).key ≤ n.key := hs
  have a2 : n.key ≤ (mesesAntes e 12).key := hn
  exact ⟨⟨hp, Nat.le_trans a1 (Nat.le_trans a2 (mesesAntes_12_le e h1 h2))⟩, hn⟩

/-- RND concession signed 2020-01-01: notice on 2029-06-01 for 2030-06-01 passes reading E, fails reading N. -/
theorem resgate_readings_differ :
    resgateOkEffect .rnd ⟨2020,1,1⟩ ⟨2029,6,1⟩ ⟨2030,6,1⟩ true = true ∧
    resgateOkNotice .rnd ⟨2020,1,1⟩ ⟨2029,6,1⟩ ⟨2030,6,1⟩ true = false := by decide

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.º 3 (Anexo III), art. Base XXXV n.º 3 (Anexo IV) (vigor 1900-01-01). Assets the State
takes over: those allocated at the notice date, plus those acquired during the notice period if authorised. -/
def assetAssumed (allocatedAtNotice acquiredDuringNotice authorised : Bool) : Bool :=
  allocatedAtNotice || (acquiredDuringNotice && authorised)

structure Asset where
  gross : Cents
  amortization : Cents
  /-- comparticipações, subsídios a fundo perdido, incl. value of assets ceded by the concedente -/
  subsidies : Cents
  abnormallyDeteriorated : Bool
  effectiveStateValue : Cents
  erseApproved : Bool
  reverted : Bool

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.º 6 e n.º 7 (Anexo III), art. Base XXXV n.º 6 e n.º 8 (Anexo IV) (vigor 1900-01-01).
Value of an asset: net book value, or value by effective state if abnormally deteriorated by poor upkeep. -/
def assetValue (x : Asset) : Cents :=
  if x.abnormallyDeteriorated then x.effectiveStateValue else x.gross - x.amortization - x.subsidies

/-- Source: DL 76/2019 [anexo3] art. Base XXXV n.º 7 (Anexo IV), art. Base XXXVII n.º 7 (Anexo V) (vigor 1900-01-01).
Assets counted: reverted ones; in Anexos IV and V only those approved by ERSE for tariffs. -/
def assetCounted : Annex → Asset → Bool
  | .rnt, x => x.reverted
  | _, x => x.reverted && x.erseApproved

def sumBy (f : Asset → Cents) : List Asset → Cents
  | [] => 0
  | x :: xs => f x + sumBy f xs

/-- Source: DL 76/2019 [anexo3] art. Base XXXVII n.º 5 (Anexo III / Anexo V), art. Base XXXV n.º 5 (Anexo IV) (vigor 1900-01-01).
Reference value for the resgate indemnity: counted assets plus lost profits (fixed by a third entity). -/
def indemnityRef (a : Annex) (assets : List Asset) (lostProfits : Cents) : Cents :=
  sumBy (fun x => if assetCounted a x then assetValue x else 0) assets + lostProfits

theorem indemnityRef_rnd_le_rnt (assets : List Asset) (lp : Cents)
    (h : ∀ x ∈ assets, 0 ≤ assetValue x) :
    indemnityRef .rnd assets lp ≤ indemnityRef .rnt assets lp := by
  unfold indemnityRef
  suffices sumBy (fun x => if assetCounted .rnd x then assetValue x else 0) assets ≤
      sumBy (fun x => if assetCounted .rnt x then assetValue x else 0) assets from
    Int.add_le_add_right this lp
  induction assets with
  | nil => simp [sumBy]
  | cons x xs ih =>
    simp only [sumBy]
    have hx := h x (List.mem_cons_self ..)
    have ih' := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    have hp : (if assetCounted .rnd x then assetValue x else 0) ≤
        (if assetCounted .rnt x then assetValue x else 0) := by
      cases hr : x.reverted <;> cases he : x.erseApproved <;> simp [assetCounted, hr, he] <;> omega
    exact Int.add_le_add hp ih'

/-! ## End of term (Anexo III Base XXXIX, Anexo IV Base XXXVII, Anexo V Base XXXIX) -/

/-- Source: DL 76/2019 [anexo3] art. Base XXXIX n.º 1 (Anexo III / Anexo V), art. Base XXXVII n.º 1 (Anexo IV) (vigor 1900-01-01).
Transition measures may be taken in the last two years of the term. -/
def inTransitionWindow (termEndDate t : Date) : Bool :=
  decide (termEndDate ≤ addYears t 2) && decide (t ≤ termEndDate)

/-- Source: DL 76/2019 [anexo3] art. Base XXXIX n.º 2 (Anexo III / Anexo V), art. Base XXXVII n.º 2 (Anexo IV) (vigor 1900-01-01).
If not renewed nor a new operator chosen, the contract may be continued by agreement for at most one year. -/
def continuationOk (termEndDate untilDate : Date) (renewedOrDecided agreed : Bool) : Bool :=
  !renewedOrDecided && agreed && decide (untilDate ≤ addYears termEndDate 1)

/-- Source: DL 76/2019 [anexo3] art. Base XXXIX n.º 3 (vigor 1900-01-01). Anexo III: on extinction, rights against third parties
needed for continuity of the service pass to the concedente. -/
def rightTransfers (extinct neededForContinuity : Bool) : Bool := extinct && neededForContinuity

/-- Without renewal, an RND concession signed 2020-03-01 can last at most until 2056-03-01 (35 + 1 years). -/
theorem rnd_max_life :
    continuationOk (termEnd ⟨2020,3,1⟩ termYearsRND) ⟨2056,3,1⟩ false true = true ∧
    continuationOk (termEnd ⟨2020,3,1⟩ termYearsRND) ⟨2056,3,2⟩ false true = false := by decide

/-! ## RND composition (Anexo IV Base VII) -/

inductive Installation
  | reception | transmission | deliveryToBTDistributor | deliveryToMTATClient
  | producerMetering (installedKVA : Nat) (physicallyOnRND : Bool)
  | other

/-- Source: DL 76/2019 [anexo3] art. Base VII n.º 1 e n.º 2 (vigor 1900-01-01). Anexo IV: installations forming the MT/AT network;
metering at producer connection points only if installed power < 10 MVA and physically connected to the RND. -/
def partOfMTATNetwork : Installation → Bool
  | .reception | .transmission | .deliveryToBTDistributor | .deliveryToMTATClient => true
  | .producerMetering kva onRnd => decide (kva < 10000) && onRnd
  | .other => false

theorem producer_metering_cliff :
    partOfMTATNetwork (.producerMetering 9999 true) = true ∧
    partOfMTATNetwork (.producerMetering 10000 true) = false := by decide

/-! ## Interruptions (Anexo IV Base XIV, Anexo V Base XV) -/

inductive InterruptionReason | publicInterest | service

structure Interruption where
  reason : InterruptionReason
  imperativeWorks : Bool
  alternativesExhausted : Bool
  urgentSafetyWorks : Bool
  urgentLoadShedding : Bool
  noticeHours : Nat
  adequateMeasuresTaken : Bool

/-- Source: DL 76/2019 [anexo3] art. Base XIV n.º 1 e n.º 2 (Anexo IV), art. Base XV n.º 1 e n.º 2 (Anexo V) (vigor 1900-01-01).
Service interruptions need imperative works and exhausted alternative supply. -/
def interruptionAllowed (i : Interruption) : Bool :=
  match i.reason with
  | .publicInterest => true
  | .service => i.imperativeWorks && i.alternativesExhausted

/-- Source: DL 76/2019 [anexo3] art. Base XIV n.º 3 (Anexo IV), art. Base XV n.º 3 (Anexo V) (vigor 1900-01-01).
At least 36 hours' notice to those affected, unless urgent safety works or urgent load shedding. -/
def noticeOk (i : Interruption) : Bool :=
  i.urgentSafetyWorks || i.urgentLoadShedding || decide (36 ≤ i.noticeHours)

/-- Source: DL 76/2019 [anexo3] art. Base XIV n.º 4 (Anexo IV), art. Base XV n.º 4 (Anexo V) (vigor 1900-01-01).
The concessionária owes indemnity if it did not take adequate measures to avoid the situation. -/
def interruptionIndemnityDue (i : Interruption) : Bool := !i.adequateMeasuresTaken

/-! ## Caução (Anexo IV Base XXVIII, Anexo V Base XXX) -/

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 1 (Anexo IV), art. Base XXX n.º 1 (Anexo V) (vigor 1900-01-01).
Caução ceiling: 25 000 000 € (RND), 250 000 € (BT). -/
def caucaoMax : Annex → Option Cents
  | .rnd => some 2500000000
  | .bt => some 25000000
  | .rnt => none

/-- Source: DL 76/2019 [anexo3] art. Base XXX n.º 6 (vigor 1900-01-01). Anexo V: the caução base does not apply to contracts
in force when the decree-law entered into force. -/
def caucaoBaseApplies : Annex → Bool → Bool
  | .bt, inForceAtEntry => !inForceAtEntry
  | _, _ => true

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 1 (Anexo IV), art. Base XXX n.º 1 (Anexo V) (vigor 1900-01-01).
An ordered caução is lawful in amount if within the ceiling. -/
def caucaoAmountOk (a : Annex) (amount : Cents) : Bool :=
  match caucaoMax a with
  | some m => decide (0 ≤ amount) && decide (amount ≤ m)
  | none => false

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 2 (Anexo IV), art. Base XXX n.º 2 (Anexo V) (vigor 1900-01-01).
Recourse to the caução without court decision for fines unpaid and uncontested, by order. -/
def caucaoRecourse (unpaid contested order : Bool) : Bool := unpaid && !contested && order

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 3 (Anexo IV), art. Base XXX n.º 3 (Anexo V) (vigor 1900-01-01).
After a draw, the caução must be reconstituted within one month of the date of use. -/
def reconstitutionTimely (useDate reconstituted : Date) : Bool :=
  decide (useDate ≤ reconstituted) && decide (reconstituted ≤ addMonths useDate 1)

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 4 (Anexo IV), art. Base XXX n.º 4 (Anexo V) (vigor 1900-01-01).
Release one year after extinction of the contract, or earlier (after extinction) by agreement. -/
def caucaoReleasable (extinction t : Date) (agreement : Bool) : Bool :=
  decide (addYears extinction 1 ≤ t) || (agreement && decide (extinction ≤ t))

inductive CaucaoForm | cash | autonomousBankGuarantee (textApproved : Bool) | otherLegal

/-- Source: DL 76/2019 [anexo3] art. Base XXVIII n.º 5 (Anexo IV), art. Base XXX n.º 5 (Anexo V) (vigor 1900-01-01).
Admissible forms; a bank guarantee needs its text approved (DGEG / câmara municipal). -/
def caucaoFormOk : CaucaoForm → Bool
  | .cash => true
  | .autonomousBankGuarantee ok => ok
  | .otherLegal => true

/-! ## Contractual fines (Anexo IV Base XXX, Anexo V Base XXXII) -/

/-- Source: DL 76/2019 [anexo3] art. Base XXX n.º 1 (Anexo IV), art. Base XXXII n.º 1 (Anexo V) (vigor 1900-01-01).
Fine ceiling: 10 000 000 € (RND), 50 000 € (BT). -/
def fineMax : Annex → Option Cents
  | .rnd => some 1000000000
  | .bt => some 5000000
  | .rnt => none

def fineAmountOk (a : Annex) (amount : Cents) : Bool :=
  match fineMax a with
  | some m => decide (0 ≤ amount) && decide (amount ≤ m)
  | none => false

/-- Source: DL 76/2019 [anexo3] art. Base XXX n.º 3 (Anexo IV), art. Base XXXII n.º 3 (Anexo V) (vigor 1900-01-01).
Fines not paid voluntarily or whose reclamação failed may be taken from the caução 30 days after notification, by order. -/
def fineLevy (unpaid reclamationRejected : Bool) (daysSinceNotification : Nat) (order : Bool) : Bool :=
  (unpaid || reclamationRejected) && decide (30 ≤ daysSinceNotification) && order

theorem fine_ceiling_below_caucao :
    fineMax .rnd = some 1000000000 ∧ caucaoMax .rnd = some 2500000000 ∧
    fineMax .bt = some 5000000 ∧ caucaoMax .bt = some 25000000 := by decide

/-- A fine contested and rejected: only the fines base allows a levy. Not a finding: DL 15/2022 art.
305 d) revoked DL 172/2006, to which these bases belong. -/
theorem contested_fine_only_by_fines_base :
    caucaoRecourse true true true = false ∧ fineLevy true true 30 true = true := by decide

theorem levy_paths_differ :
    caucaoRecourse true false true = true ∧ fineLevy true false 10 true = false := by decide

/-- For uncontested unpaid fines, the caução base allows recourse whatever the days elapsed. -/
theorem uncontested_wait_bypassed (d : Nat) :
    caucaoRecourse true false true = true ∨ fineLevy true false d true = true := by
  left; rfl

/-! ## Extinction (Anexo IV Base XXXIII, Anexo V Base XXXV) -/

inductive ExtinctionCause | agreement | resolution | resgate | expiry
  deriving DecidableEq, Repr

/-- Source: DL 76/2019 [anexo3] art. Base XXXIII n.º 1 (Anexo IV), art. Base XXXV n.º 1 (Anexo V) (vigor 1900-01-01).
The concession ends only by agreement, resolution, resgate or expiry of the term. -/
def extinctionCauses : List ExtinctionCause := [.agreement, .resolution, .resgate, .expiry]

/-- Source: DL 76/2019 [anexo3] art. Base XXXIII n.º 3 (Anexo IV), art. Base XXXV n.º 3 (Anexo V) (vigor 1900-01-01).
Quitação of guarantee funds is presumed one year after extinction unless contrary declaration. -/
def quitacao (extinction t : Date) (expressQuitacao contraryDeclaration : Bool) : Bool :=
  expressQuitacao || (!contraryDeclaration && decide (addYears extinction 1 ≤ t))

/-- Source: DL 76/2019 [anexo3] art. Base XXXIII n.º 2 a n.º 4 (Anexo IV), art. Base XXXV n.º 2 a n.º 4 (Anexo V) (vigor 1900-01-01).
An asset/fund passes to the concedente if allocated to the concession and not a quitted guarantee fund; possession needs prior vistoria. -/
def transfersToConcedente (allocated guaranteeFund quitted : Bool) : Bool :=
  allocated && !(guaranteeFund && quitted)

def possessionMayBeTaken (vistoriaDone : Bool) : Bool := vistoriaDone

/-! ## Resolution for breach (Anexo IV Base XXXIV, Anexo V Base XXXVI) -/

inductive Ground
  | deviation | suspension | obstruction | refusalMaintenance | fraudulentPrices
  | bankruptcy | unauthorisedTransfer | seriousBreach | refusalCaucaoReconstitution
  | exclusivityChange | other
  deriving DecidableEq, Repr

/-- Source: DL 76/2019 [anexo3] art. Base XXXIV n.º 1 (Anexo IV), art. Base XXXVI n.º 1 (Anexo V) (vigor 1900-01-01). Grounds a) to i). -/
def isGround : Ground → Bool
  | .exclusivityChange | .other => false
  | _ => true

structure Breach where
  ground : Ground
  forceMajeure : Bool
  acceptedAsJustified : Bool
  mereNegligence : Bool
  correctable : Bool
  warnedAndUncorrected : Bool
  creditorsNotified : Bool
  creditorsPeriodMonths : Nat
  creditorsSolutionAccepted : Bool

/-- Source: DL 76/2019 [anexo3] art. Base XXXIV n.º 2 (Anexo IV), art. Base XXXVI n.º 2 (Anexo V) (vigor 1900-01-01).
Excuses: força maior; in Anexo IV also facts accepted as justified by the member of Government. -/
def excused : Annex → Breach → Bool
  | .bt, b => b.forceMajeure
  | _, b => b.forceMajeure || b.acceptedAsJustified

/-- Source: DL 76/2019 [anexo3] art. Base XXXIV n.º 1 a n.º 4 (Anexo IV), art. Base XXXVI n.º 1 a n.º 4 (Anexo V) (vigor 1900-01-01).
The concedente may resolve: ground, not excused, prior warning for correctable negligence, creditors notified with a
period of at most 3 months and no accepted solution. -/
def concedenteMayResolve (a : Annex) (b : Breach) : Bool :=
  isGround b.ground && !excused a b &&
    (!(b.mereNegligence && b.correctable) || b.warnedAndUncorrected) &&
    b.creditorsNotified && decide (b.creditorsPeriodMonths ≤ 3) && !b.creditorsSolutionAccepted

/-- Source: DL 76/2019 [anexo3] art. Base XXXIV n.º 5 (Anexo IV), art. Base XXXVI n.º 5 (Anexo V) (vigor 1900-01-01).
The concessionária may not resolve on the ground of a change of the exclusivity regime from EU law. -/
def concessionariaGroundAdmissible (g : Ground) : Bool := g != .exclusivityChange

/-- Source: DL 76/2019 [anexo3] art. Base XXXIV n.º 6 (Anexo IV), art. Base XXXVI n.º 6 (Anexo V) (vigor 1900-01-01).
Resolution takes effect on the date of communication by registered letter with acknowledgement. -/
def resolutionEffective (communication t : Date) : Bool := decide (communication ≤ t)

theorem excuse_bt_narrower :
    ∃ b : Breach, excused .rnd b = true ∧ excused .bt b = false :=
  ⟨⟨.seriousBreach, false, true, false, false, false, true, 3, false⟩, by decide⟩

theorem creditors_period_cap (a : Annex) (b : Breach) (h : concedenteMayResolve a b = true) :
    b.creditorsPeriodMonths ≤ 3 := by
  unfold concedenteMayResolve at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.2

end Law.Acts.DL_76_2019.P028
