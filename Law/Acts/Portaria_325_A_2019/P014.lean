import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 325-A/2019 (Programa Apícola Nacional 2020-2022), batch 014

## Articles formalized
* 68 (alteration of approved applications): one request per year, by 20 May of the ano apícola, the three
  cumulative conditions a)-c); IFAP forwards in 5 working days, binding opinion in 7 working days; the
  exceptional 21-30 June 2021 window for actions 1.1 and 2.1 of the ano apícola 2022 (no condition c), and
  condition a) only for expense of the extension period, n.º 5).
* 69 (execution): window 1 August of the previous civil year to 31 July; action 1.1 in 2022 until 31 December 2022.
* 70 (payment requests): supporting documents per action (n.º 3 vs n.º 4), at most two intermediate requests
  and one final by 1 August (n.º 5), forwarding of action 5.1 requests (5 + 10 working days), the 2021 (one
  request by 23 August 2021) and 2022 (extra intermediate by 25 October 2022, final by 25 January 2023) exceptions.
* 73 (reductions): non-compliance means no aid for the action; the 5 % / 30 % deviation bands.
* 75 (performance indicators): deadline 12 January of each year.
* 76 (GAPA): composition (14 entities, GPP chairs) and the 7 working-day period to name representatives.
* 77 (communications): reporting deadlines (31 December, end of the ano apícola, 12 December).
* 78 (transitional, ano apícola 2020): 30 consecutive days of applications, expenses from 1 August 2019,
  training proof until the first payment request, the Vespa velutina application window and its 20 May 2020 bar.

## Modelling choices and readings
* The ano apícola `Y` runs from 1 August `Y-1` to 31 July `Y` (art. 69 n.º 1); "20 de maio do ano apícola" is
  20 May of the civil year `Y`.
* Working days ("dias úteis") are counted with `Law.Prazos.addC` over a calendar parameter `biz` on day
  numbers (`Date.toDays`). 68 n.º 2 and 70 n.º 6: the opinion period is read as running from the evaluator's
  receipt, taken to be the day IFAP forwards it.
* 68 n.º 1: "um único pedido anual" is the input `priorRequests = 0`; a) is three Bool inputs (before execution,
  before any control notification, before the payment request).
* 68 n.º 4: the June 2021 window replaces the 20 May deadline for those actions; the single-request rule and
  b) still apply (the text disapplies only c)). n.º 5 is read as: a) is required only when the alteration
  concerns expense of the extension period (Bool input).
* 73 n.º 2: the text does not say against which amount the deviation is measured. The main reading measures
  `(pedida - apurada)` against the ajuda apurada; `deviationPayment` takes the base as an argument and
  `readings_differ` shows the base matters (105 asked, 100 determined: full payment against the asked amount,
  a 5-unit reduction against the determined one). A negative deviation (asked < determined) counts as 0.
  b) "redução na ajuda apurada de valor igual à diferença detetada" is apurada - (pedida - apurada).
* 75 n.º 2 (which indicators) depends on "em função das medidas" without a mapping in the text; only the
  deadline is encoded.

## Theorems
* `payment_le_determined`, `payment_nonneg`: 73 n.º 2 never pays more than the ajuda apurada nor a negative sum.
* `cliff_at_5`, `cliff_at_30`: the band edges are cliffs (5 % deviation costs 5 % of the aid; just above
  30 % the whole remaining 70 % is lost).
* `bands_cover`: the three bands of 73 n.º 2 cover every deviation without overlap.
* `transitional_start_matches_general`: 78 n.º 3 (expenses from 1 August 2019) equals the general start of
  art. 69 n.º 1 for 2020, so the exception that 69 n.º 1 reserves to 78 n.º 2 changes nothing there.
* `final_2022_after_extension`: the 2022 final request deadline (70 n.º 8) falls after the end of the
  extended 1.1 execution (69 n.º 2), whereas the general 1 August deadline does not.

## Notes (not findings)
* 68 n.º 5 speaks of "período de prorrogação do prazo", which 68 n.º 4 does not define; the only extension in
  this batch is 69 n.º 2 (action 1.1, 2022). For action 2.1 there is then no extension-period expense, so
  condition a) never applies to it in the June 2021 window. The text does not settle this; recorded as a note.
* 68 n.º 4: the window (June 2021) for the ano apícola 2022 lies before that year starts (1 August 2021); this
  is consistent with altering already-approved applications and is not a finding.
* 69 n.º 1 "salvo o disposto no n.º 2 do artigo 78.º": 78 n.º 2 only applies the Chapter X deadlines to 2020;
  the remission changes nothing computable.
* 68 n.º 3 (reallocation by the criteria of art. 67) is a remission; art. 67 is not in this batch.
* 73 n.º 1 keeps art. 9 of Reg. (UE) 2015/1368 as a cumulative regime; not encoded.
* 76 n.º 1 (triénio 2020-2022) and 78 are spent transitional rules, encoded as data.
-/

namespace Law.Acts.Portaria_325_A_2019.P014

open Law

/-! ## Common: actions of the programme -/

/-- Actions of the PAN mentioned in arts. 68-70; action 2.2 is split as art. 70 n.º 3-4 split it. -/
inductive Action
  | a11 | a12 | a21 | a22Combat | a22Outreach | a23 | a31 | a32 | a41 | a51 | a61 | a71 | a72
  deriving DecidableEq, Repr

/-- Start of the ano apícola `y` (1 August of the previous civil year). -/
def yearStart (y : Nat) : Date := ⟨y - 1, 8, 1⟩

/-! ## Art. 68 — alteration of approved applications -/

/-- An alteration request (art. 68). -/
structure Alteration where
  year : Nat               -- ano apícola of the application
  action : Action
  submitted : Date
  priorRequests : Nat      -- alteration requests already made this year
  beforeExecution : Bool
  beforeControlNotice : Bool
  beforePaymentRequest : Bool
  changesMeasure : Bool    -- transfer to a different measure
  increasesAid : Bool
  concernsExtensionExpense : Bool  -- n.º 5: expense of the extension period
  deriving Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Condition a): before execution, any control notification and the payment request. -/
def condA (r : Alteration) : Bool :=
  r.beforeExecution && r.beforeControlNotice && r.beforePaymentRequest

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 1 (vigor 1900-01-01). General route: single annual request by 20 May and conditions a), b), c). -/
def generalAdmissible (r : Alteration) : Bool :=
  r.priorRequests == 0 && decide (r.submitted ≤ ⟨r.year, 5, 20⟩) &&
    condA r && !r.changesMeasure && !r.increasesAid

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Ano apícola 2022, actions 1.1 and 2.1, 21-30 June 2021, c) not applicable; n.º 5: a) only for extension-period expense. -/
def exceptional2022Admissible (r : Alteration) : Bool :=
  r.year == 2022 && (r.action == .a11 || r.action == .a21) &&
    decide (⟨2021, 6, 21⟩ ≤ r.submitted) && decide (r.submitted ≤ (⟨2021, 6, 30⟩ : Date)) &&
    r.priorRequests == 0 && (condA r || !r.concernsExtensionExpense) && !r.changesMeasure

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 1 (vigor 1900-01-01). An alteration is admissible on either route. -/
def admissible (r : Alteration) : Bool := generalAdmissible r || exceptional2022Admissible r

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 2 (vigor 1900-01-01). IFAP forwards within 5 working days of presentation (day numbers). -/
def alterationForwardBy (biz : Nat → Bool) (presented : Nat) : Nat := Law.Prazos.addC biz presented 5

/-- Source: Portaria 325-A/2019 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Binding opinion sent to IFAP within 7 working days of receipt. -/
def alterationOpinionBy (biz : Nat → Bool) (received : Nat) : Nat := Law.Prazos.addC biz received 7

/-- Outside the exceptional window, an alteration that increases the aid is never admissible. -/
theorem increase_only_in_2022_window (r : Alteration) (h : r.increasesAid = true)
    (ha : admissible r = true) : exceptional2022Admissible r = true := by
  unfold admissible generalAdmissible at ha; simp [h] at ha; exact ha

/-! ## Art. 69 — execution window -/

/-- Source: Portaria 325-A/2019 [decreto] art. 69 n.º 1 (vigor 1900-01-01). End of execution: 31 July; n.º 2: action 1.1 in 2022 until 31 December 2022. -/
def executionEnd (y : Nat) (a : Action) : Date :=
  if y = 2022 ∧ a = .a11 then ⟨2022, 12, 31⟩ else ⟨y, 7, 31⟩

/-- Source: Portaria 325-A/2019 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Material and financial execution must lie between 1 August of the previous year and the end date. -/
def withinExecution (y : Nat) (a : Action) (d : Date) : Bool :=
  decide (yearStart y ≤ d) && decide (d ≤ executionEnd y a)

/-! ## Art. 70 — payment requests -/

/-- Kind of supporting documents required (art. 70 n.º 3 vs n.º 4). -/
inductive Proof | expenseAndPayment | executionProof
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 3 (vigor 2022-08-25). Invoices and bank proof for 1.1, 1.2, 2.2 (combat), 2.3, 3.1, 3.2, 4.1, 6.1, 7.1, 7.2; n.º 4: execution proof for 2.1, 2.2 (outreach), 5.1. -/
def proofRequired : Action → Proof
  | .a21 | .a22Outreach | .a51 => .executionProof
  | _ => .expenseAndPayment

/-- Who defines the execution proof (art. 70 n.º 4). -/
inductive Definer | DGAV | INIAV
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 4 (vigor 2022-08-25). DGAV defines the proof for 2.1 and 2.2 outreach, INIAV for 5.1. -/
def proofDefiner : Action → Option Definer
  | .a21 | .a22Outreach => some .DGAV
  | .a51 => some .INIAV
  | _ => none

/-- A year's set of payment requests (art. 70 n.º 5). -/
structure PaymentRequests where
  year : Nat
  intermediates : List Date
  final : Option Date
  deriving Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 5 (vigor 2022-08-25). At most two intermediate requests and one final, all by 1 August of the execution year. -/
def generalRequestsOk (p : PaymentRequests) : Bool :=
  let lim : Date := ⟨p.year, 8, 1⟩
  decide (p.intermediates.length ≤ 2) && p.intermediates.all (fun d => decide (d ≤ lim)) &&
    (match p.final with | none => true | some d => decide (d ≤ lim))

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 7 (vigor 2022-08-25). Ano apícola 2021, applications under art. 63 n.º 5: a single request by 23 August 2021. -/
def requests2021Ok (p : PaymentRequests) : Bool :=
  (p.intermediates.length + (if p.final.isSome then 1 else 0) ≤ 1) &&
    p.intermediates.all (fun d => decide (d ≤ (⟨2021, 8, 23⟩ : Date))) &&
    (match p.final with | none => true | some d => decide (d ≤ (⟨2021, 8, 23⟩ : Date)))

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 8 (vigor 2022-08-25). Action 1.1, 2022: one extra intermediate request (expense 1 Aug-31 Dec 2022) by 25 October 2022, final by 25 January 2023. -/
def requests2022a11Ok (general : List Date) (extra : Option Date) (final : Option Date) : Bool :=
  decide (general.length ≤ 2) && general.all (fun d => decide (d ≤ (⟨2022, 8, 1⟩ : Date))) &&
    (match extra with | none => true | some d => decide (d ≤ (⟨2022, 10, 25⟩ : Date))) &&
    (match final with | none => true | some d => decide (d ≤ (⟨2023, 1, 25⟩ : Date)))

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 6 (vigor 2022-08-25). Action 5.1 requests forwarded by IFAP within 5 working days of receipt. -/
def a51ForwardBy (biz : Nat → Bool) (received : Nat) : Nat := Law.Prazos.addC biz received 5

/-- Source: Portaria 325-A/2019 [decreto] art. 70 n.º 6 (vigor 2022-08-25). Opinion on action 5.1 requests within 10 working days. -/
def a51OpinionBy (biz : Nat → Bool) (forwarded : Nat) : Nat := Law.Prazos.addC biz forwarded 10

/-- The 2022 final deadline lies after the extended end of action 1.1; the general 1 August one does not. -/
theorem final_2022_after_extension :
    executionEnd 2022 .a11 < ⟨2023, 1, 25⟩ ∧ ¬ (executionEnd 2022 .a11 ≤ ⟨2022, 8, 1⟩) := by decide

/-! ## Art. 73 — reductions and exclusions -/

/-- Source: Portaria 325-A/2019 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Any non-compliance: no aid for the action. -/
def aidAfterCompliance (compliant : Bool) (aid : Cents) : Cents := if compliant then aid else 0

/-- Band of the deviation `(asked - determined) / base`, compared exactly (no division). -/
inductive Band | below5 | from5to30 | above30
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 73 n.º 2 (vigor 1900-01-01). a) under 5 %, b) 5 % to 30 % inclusive, c) over 30 %. -/
def band (base asked determined : Cents) : Band :=
  let diff := max 0 (asked - determined)
  if diff * 100 < 5 * base then .below5
  else if diff * 100 ≤ 30 * base then .from5to30
  else .above30

/-- Source: Portaria 325-A/2019 [decreto] art. 73 n.º 2 (vigor 1900-01-01). a) full ajuda apurada; b) apurada minus the difference; c) nothing. -/
def deviationPayment (base asked determined : Cents) : Cents :=
  match band base asked determined with
  | .below5 => determined
  | .from5to30 => determined - max 0 (asked - determined)
  | .above30 => 0

/-- Main reading: the deviation is measured against the ajuda apurada. -/
def payment (asked determined : Cents) : Cents := deviationPayment determined asked determined

theorem bands_cover (b a d : Cents) :
    band b a d = .below5 ∨ band b a d = .from5to30 ∨ band b a d = .above30 := by
  cases band b a d <;> simp

theorem payment_le_determined (a d : Cents) (hd : 0 ≤ d) : payment a d ≤ d := by
  unfold payment deviationPayment band
  simp only [Cents] at *
  split <;> (rename_i h; split at h <;> (try split at h) <;> simp_all <;> omega)

theorem payment_nonneg (a d : Cents) (hd : 0 ≤ d) : 0 ≤ payment a d := by
  unfold payment deviationPayment band
  simp only [Cents] at *
  split <;> (rename_i h; split at h <;> (try split at h) <;> simp_all <;> omega)

/-- At exactly 5 % the payment drops by 5 % of the aid; one unit less of deviation pays in full. -/
theorem cliff_at_5 : payment 104 100 = 100 ∧ payment 105 100 = 95 := by decide

/-- At 30 % 70 % of the aid is paid; just above, nothing. -/
theorem cliff_at_30 : payment 130 100 = 70 ∧ payment 131 100 = 0 := by decide

/-- The base of the deviation matters: 105 asked, 100 determined. -/
theorem readings_differ :
    deviationPayment 105 105 100 = 100 ∧ deviationPayment 100 105 100 = 95 := by decide

/-! ## Art. 75 — performance indicators -/

/-- Source: Portaria 325-A/2019 [decreto] art. 75 n.º 1 (vigor 2021-06-18). Indicators sent to the GPP by 12 January of each year. -/
def indicatorsOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 1, 12⟩)

/-! ## Art. 76 — GAPA -/

/-- Entities of the GAPA (art. 76 n.º 2 a)-n)). -/
inductive GapaMember
  | GPP | IFAP | DRAP | DRDRAcores | DRAAcores | DRADRMadeira | DGAV | ICNF | INIAV | FNAP | CONFAGRI
  | CAP | CNA | FENAPICOLA
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 76 n.º 2 (vigor 1900-01-01). One representative of each of the 14 entities; GPP chairs. -/
def gapaMembers : List GapaMember :=
  [.GPP, .IFAP, .DRAP, .DRDRAcores, .DRAAcores, .DRADRMadeira, .DGAV, .ICNF, .INIAV, .FNAP, .CONFAGRI,
   .CAP, .CNA, .FENAPICOLA]

/-- Source: Portaria 325-A/2019 [decreto] art. 76 n.º 3 (vigor 1900-01-01). Entities b)-n) (all but the GPP) name effective and alternate representatives within 7 working days of entry into force. -/
def mustNameRepresentatives (m : GapaMember) : Bool := m != .GPP

/-- Source: Portaria 325-A/2019 [decreto] art. 76 n.º 3 (vigor 1900-01-01). Deadline: 7th working day after entry into force (day numbers). -/
def representativesBy (biz : Nat → Bool) (entryIntoForce : Nat) : Nat :=
  Law.Prazos.addC biz entryIntoForce 7

theorem gapa_size : gapaMembers.length = 14 ∧ (gapaMembers.filter mustNameRepresentatives).length = 13 := by
  decide

/-! ## Art. 77 — communications to the GPP -/

/-- Reports due to the GPP (art. 77). -/
inductive Report
  | evaluationReport   -- n.º 1 a): DRAP, RA services, INIAV, DGAV
  | ifapFinancial      -- n.º 1 b)
  | federationActivity -- n.º 1 c)
  | ifapControls       -- n.º 2
  | dgavSanitary       -- n.º 3
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 77 n.º 1 (vigor 1900-01-01). Deadline by 31 December (n.º 1), end of the ano apícola 31 July (n.º 2), 12 December (n.º 3), for reports of civil year `y` / ano apícola `y`. -/
def reportDeadline (y : Nat) : Report → Date
  | .ifapControls => ⟨y, 7, 31⟩
  | .dgavSanitary => ⟨y, 12, 12⟩
  | _ => ⟨y, 12, 31⟩

/-! ## Art. 78 — transitional rules for the ano apícola 2020 -/

/-- Source: Portaria 325-A/2019 [decreto] art. 78 n.º 1 (vigor 1900-01-01). 2020 applications: from the day after entry into force, for 30 consecutive days. -/
def applications2020Open (entryIntoForce d : Date) : Bool :=
  decide (entryIntoForce.toDays + 1 ≤ d.toDays) && decide (d.toDays ≤ entryIntoForce.toDays + 30)

/-- Source: Portaria 325-A/2019 [decreto] art. 78 n.º 3 (vigor 1900-01-01). 2020: expenses eligible from 1 August 2019. -/
def eligibleFrom2020 : Date := ⟨2019, 8, 1⟩

/-- Source: Portaria 325-A/2019 [decreto] art. 78 n.º 4 (vigor 1900-01-01). 2020, action 1.1: technician training proof may be filed up to the first payment request. -/
def trainingProofOnTime (firstPaymentRequest filed : Date) : Bool := decide (filed ≤ firstPaymentRequest)

/-- Source: Portaria 325-A/2019 [decreto] art. 78 n.º 5 (vigor 1900-01-01). 2020 Vespa velutina (art. 21 a)-b)) applications: open from the day after the manual is published, unless published after 20 May 2020. -/
def vespaApplicationsOpenFrom (published : Date) : Option Nat :=
  if published ≤ (⟨2020, 5, 20⟩ : Date) then some (published.toDays + 1) else none

theorem transitional_start_matches_general : eligibleFrom2020 = yearStart 2020 := by decide

end Law.Acts.Portaria_325_A_2019.P014
