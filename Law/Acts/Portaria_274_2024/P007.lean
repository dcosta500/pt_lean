import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 274/2024 (PEPAC — investimento agrícola, tipologias C 2.1.1 / C 2.1.2), part 7

## Articles formalized (all `[decreto]`)
* art. 3 d), e): "operação não concluída" (physical and financial execution ≤ 50 %) and "pequena exploração"
  (≤ 20 ha of eligible area and previous-year turnover incl. SIGC aid ≤ 120 000 €). The other definitions
  (a, b, c, f, g) are purely classificatory and enter only as inputs.
* art. 6: eligibility of operations — investment band (n.ºs 1 and 9), conditions a)–e), the VAL exemption
  (n.º 3), the aviso dispensation of c) (n.º 4), environmental conditions of C 2.1.2 (n.º 2), irrigation
  (n.ºs 5–8: RBMP and meters, 7,5 % potential saving, 5 % effective reduction, exemptions).
* art. 7 n.ºs 2–3: temporal eligibility (never before 2023-01-01) and pre-submission expenses (first
  non-advance payment request within 60 days of signing the termo de aceitação).
* art. 12: opinion within 45 dias úteis and decision within 60 dias úteis of the application deadline,
  communication within 5 dias úteis of the decision; missing complementary elements ground non-approval.
* art. 13: 30 dias úteis to submit the termo de aceitação, under pain of caducidade, save justified reason.
* art. 14: retention of documents (3 years or longer national period), 5-year lock on leasing/selling
  co-financed assets (unless authorised) and on parcel ownership, revocation grounds (n.ºs 5, 7, 8),
  unit-cost proof (n.º 6), extension (n.º 4).
* art. 15: start within 6 months and conclusion within 24 months of the termo, aviso override, extension.
* art. 17: advance ≤ 50 % of approved public expenditure with a 100 % guarantee, minimum 10 % per request,
  interim requests within 90 consecutive days, last request within 90 days of conclusion (else rejected,
  save IFAP extension), unit-cost exemption (n.º 10), closure-year deadline (n.º 14).
* art. 18: payment-request opinion within 45 dias úteis; missing elements ground non-approval.
* art. 21 n.ºs 3–4: proportional + additional reduction when declared exceeds validated by more than 10 %,
  capped at the full support.
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent (`Rate`), areas in m² (20 ha = 200 000 m²).
* Day numbers are `Date.toDays`; "dias úteis" are counted with `Law.Prazos.addC C.biz` for any calendar `C`
  (start day excluded). Periods in months use `Law.Prazos.addMonths`. "dias seguidos" (art. 17) are counted
  as plain calendar days (no end-of-period transfer; the text says nothing about it).
* art. 3 d) «execução física e financeira igual ou inferior a 50 %» is read conjunctively (both ≤ 50 %,
  `notConcluded`); the disjunctive reading differs exactly when one of the two exceeds 50 %
  (`notConcluded_readings_differ`).
* art. 6 n.º 1 b): the text names the measure (VAL at the REFI rate) but no threshold, so viability is a
  `Bool` input. n.º 3's exemption for "investimentos complementares" of C 2.1.1 is modelled as the VAL test
  being assessed only on the non-exempt part (still an input). n.º 2 conditions apply "quando aplicável":
  one `Bool` per category (applicable → met). Conditions n.º 5 a)–b) are inputs.
* art. 6 n.º 7 «redução efetiva do consumo de água de 5 %» is read as "at least 5 %".
* art. 6 n.º 8: whether «que não tenham incidência em massas de águas» qualifies only the reuse
  investments (reading A) or all three exempt kinds (reading B) is unclear; both are given and differ
  exactly for energy-only / reservoir investments that do affect water bodies (`exempt8_readings_differ`).
* art. 7 n.º 3 «no prazo máximo de 60 dias» does not say "seguidos" (unlike art. 17) nor "úteis": both the
  continuous (CC 279) and the CPA 87 count are offered (`due7Cont`, `due7Cpa`); the latter always spans at
  least 82 calendar days (`due7Cpa_floor`).
* art. 14 n.ºs 5, 7, 8: «fundamento suscetível de determinar a revogação» gives a *ground*, not automatic
  revocation; modelled as `revocationGround` (the decision itself is discretionary).
* art. 21 n.º 3: «diferença ... superior a 10 %» does not say 10 % of what; reading `validated` (base =
  validated amount) and `declared` (base = declared amount) differ (`threshold_readings_differ`). The
  additional reduction is the difference itself; n.º 4 caps the total reductions at the full support, i.e.
  the payable amount is floored at 0.

## Findings
* art. 6 n.ºs 1 and 9: n.º 1 requires «um investimento total superior a 50 000 euros», and n.º 9
  admits, in the territories without an Estratégia de Desenvolvimento Local (EDL), «operações com
  investimento total inferior a 50 000 euros e igual ou superior a 5000 euros» (wording of Portaria
  426/2026/1). Outside EDL territories an operation of exactly 50 000 € meets neither number,
  although 49 999,99 € and 50 000,01 € are both eligible (`gap_at_50000`). The gap is only there: in
  EDL territories no operation of 50 000 € fits this portaria either (`exactly_50000_excluded`), but
  Portaria 247/2025 art. 10 n.º 1 admits, in another support, a total investment «igual ou inferior
  a 50 000 euros».

## Notes (not findings)
* art. 21 n.º 3 creates a deliberate cliff: declaring 110 001 against a validated 100 000 pays 89 999,
  declaring 110 000 pays 100 000 (`reduction_cliff`); payment never exceeds the validated amount.
* art. 17 n.ºs 6 and 7 together: if request amounts are measured in public expenditure (so they sum to at
  most the approved amount), there are at most 10 non-advance requests (`at_most_ten_requests`); and a beneficiary
  whose spending in 90 days stays below 10 % of the approved public expenditure cannot meet both n.º 7 and
  n.º 6 at once; this turns on the beneficiary's own spending, so it is noted, not claimed.
* art. 14 n.º 2 e) can be lifted by authorisation, g) (parcel ownership) cannot: an authorised sale of
  co-financed installations together with the parcels within 5 years still breaches g) (`auth_does_not_cover_g`).
* art. 3 d) labels an operation with > 50 % execution as "materially concluded"; harmless by design.

## Left out
art. 3 a), b), c), f), g) (classifications only); art. 12 n.ºs 1, 4, 5 (competence and hearing); art. 14
n.º 1 a)–c), e)–j), n.º 2 b)–d), n.º 3 (qualitative duties, kept as one `Bool`); art. 17 n.ºs 1–2, 5
(procedure, proportional regularisation without a formula); art. 18 n.ºs 3–5; art. 21 n.ºs 1–2 (refer to
Reg. (UE) 2021/2116 and anexo III, not in this batch).
-/

namespace Law.Acts.Portaria_274_2024.P007

open Law Law.Prazos

/-! ## art. 3 — definitions -/

/-- Source: Portaria 274/2024 [decreto] art. 3 d) (vigor 1900-01-01). "Operações não concluídas materialmente nem
totalmente executadas": physical and financial execution both ≤ 50 % (conjunctive reading). -/
def notConcluded (phys fin : Rate) : Bool := decide (phys ≤ 50000) && decide (fin ≤ 50000)

/-- Disjunctive reading of art. 3 d) (either execution measure ≤ 50 %). -/
def notConcludedOr (phys fin : Rate) : Bool := decide (phys ≤ 50000) || decide (fin ≤ 50000)

theorem notConcluded_readings_differ :
    notConcluded 60000 40000 = false ∧ notConcludedOr 60000 40000 = true := by decide

/-- Source: Portaria 274/2024 [decreto] art. 3 e) (vigor 1900-01-01). "Pequena exploração": eligible area
≤ 20 ha (200 000 m²) and previous-year turnover including SIGC aid ≤ 120 000 €. -/
def smallFarm (eligibleAreaM2 : Nat) (turnoverPrevInclSIGC : Cents) : Bool :=
  decide (eligibleAreaM2 ≤ 200000) && decide (turnoverPrevInclSIGC ≤ 12000000)

/-! ## art. 6 — eligibility of operations -/

inductive Tipologia | c211 | c212 | other
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2024 [decreto] art. 6 n.º 1, n.º 9 (vigor 2026-09-09). Investment band: total investment
> 50 000 €, or, in territories not covered by an EDL (Eixo D), 5 000 € ≤ investment < 50 000 €. -/
def amountOK (invTotal : Int) (inEDL : Bool) : Bool :=
  decide (invTotal > 5000000) || (!inEDL && decide (500000 ≤ invTotal) && decide (invTotal < 5000000))

/-- Exactly 50 000 € meets neither n.º 1 nor n.º 9 of this portaria, in any territory. It is a
finding only outside EDL territories: inside them Portaria 247/2025 art. 10 n.º 1 admits that
investment in another support. -/
theorem exactly_50000_excluded (inEDL : Bool) : amountOK 5000000 inEDL = false := by
  cases inEDL <;> decide

/-- Finding: outside EDL territories exactly 50 000 € is not eligible, while both neighbours are. -/
theorem gap_at_50000 :
    amountOK 4999999 false = true ∧ amountOK 5000000 false = false ∧ amountOK 5000001 false = true := by
  decide

/-- Inside EDL territories nothing up to 50 000 € qualifies under this portaria. -/
theorem edl_floor (x : Int) (h : x ≤ 5000000) : amountOK x true = false := by
  simpa [amountOK] using h

/-- art. 6 n.º 8 exempt kinds. -/
inductive Exempt8 | none | energyOnlyExisting | reservoir | reuse
  deriving DecidableEq, Repr

/-- An irrigation investment (art. 6 n.ºs 5–8). -/
structure Irrigation where
  rbmpNotified : Bool          -- n.º 5 a) plano de gestão de bacia hidrográfica notificado (whole area)
  meters : Bool                -- n.º 5 b) contadores existentes ou instalados
  improvement : Bool           -- n.º 6 melhoria de regadio
  potentialSaving : Rate       -- n.º 6 poupança potencial (avaliação ex ante)
  affectsPoorQuantityBody : Bool -- n.º 7 massa de água em estado inferior a bom por quantidade
  effectiveReduction : Rate    -- n.º 7 redução efetiva do consumo
  kind : Exempt8               -- n.º 8
  affectsWaterBodies : Bool    -- n.º 8 incidência em massas de águas subterrâneas ou de superfície

/-- Source: Portaria 274/2024 [decreto] art. 6 n.º 8 (vigor 2026-09-09). Reading A: the "sem incidência"
qualifier attaches only to reuse investments. -/
def exempt8A (i : Irrigation) : Bool :=
  match i.kind with
  | .none => false
  | .energyOnlyExisting | .reservoir => true
  | .reuse => !i.affectsWaterBodies

/-- Reading B of art. 6 n.º 8: the qualifier attaches to all three kinds. -/
def exempt8B (i : Irrigation) : Bool := i.kind != .none && !i.affectsWaterBodies

/-- Source: Portaria 274/2024 [decreto] art. 6 n.ºs 5, 6, 7, 8 (vigor 2026-09-09). Irrigation conditions:
RBMP and meters; improvement ⇒ potential saving ≥ 7,5 %; poor-quantity water body ⇒ effective
reduction ≥ 5 %; n.ºs 6–7 lifted by the n.º 8 exemption (reading chosen by `exempt`). -/
def irrigationOK (exempt : Irrigation → Bool) (i : Irrigation) : Bool :=
  i.rbmpNotified && i.meters &&
  (exempt i || ((!i.improvement || decide (i.potentialSaving ≥ 7500)) &&
                (!i.affectsPoorQuantityBody || decide (i.effectiveReduction ≥ 5000))))

theorem exempt8_readings_differ :
    let i : Irrigation := ⟨true, true, true, 0, true, 0, .reservoir, true⟩
    irrigationOK exempt8A i = true ∧ irrigationOK exempt8B i = false := by decide

/-- Inputs for art. 6. -/
structure Operation where
  invTotal : Cents
  inEDL : Bool
  fitsObjectivesArt2 : Bool
  execPhys : Rate              -- at submission
  execFin : Rate
  viableVAL : Bool             -- n.º 1 b), on the non-exempt part (n.º 3)
  coherent : Bool              -- n.º 1 c)
  cDispensedByAviso : Bool     -- n.º 4
  legal : Bool                 -- n.º 1 d)
  otherFunding : Bool          -- n.º 1 e) pending/approved/financed under FEADER or other EU funds
  withdrewOther : Bool         -- n.º 1 e) desistência
  tipologia : Tipologia
  envConditionsMet : Bool      -- n.º 2 a)–d), each where applicable
  irrigation : Option Irrigation

/-- Source: Portaria 274/2024 [decreto] art. 6 n.ºs 1-5, 9 (vigor 2026-09-09). Eligibility of an operation:
investment band, a) not concluded (art. 3 d)), b) VAL viability except C 2.1.2 (n.º 3), c) coherence
unless dispensed (n.º 4), d) legality, e) no double funding unless withdrawn, n.º 2 for C 2.1.2,
irrigation conditions (n.ºs 5–8). -/
def eligible (exempt : Irrigation → Bool) (o : Operation) : Bool :=
  amountOK o.invTotal o.inEDL && o.fitsObjectivesArt2 &&
  notConcluded o.execPhys o.execFin &&
  (o.tipologia == .c212 || o.viableVAL) &&
  (o.cDispensedByAviso || o.coherent) &&
  o.legal &&
  (!o.otherFunding || o.withdrewOther) &&
  (o.tipologia != .c212 || o.envConditionsMet) &&
  (match o.irrigation with | none => true | some i => irrigationOK exempt i)

theorem c212_no_val (e : Irrigation → Bool) (o : Operation) (h : o.tipologia = .c212) :
    eligible e o = eligible e { o with viableVAL := true } := by
  simp [eligible, h]

/-! ## art. 7 — temporal eligibility -/

/-- Source: Portaria 274/2024 [decreto] art. 7 n.º 2 (vigor 2026-09-09). An expense is temporally eligible
when on/after the aviso's start date, that start date is not before 2023-01-01, and the operation is
not materially concluded (art. 3 d)). -/
def temporallyEligible (avisoStart expense : Date) (phys fin : Rate) : Bool :=
  decide ((⟨2023, 1, 1⟩ : Date) ≤ avisoStart) && decide (avisoStart ≤ expense) && notConcluded phys fin

theorem never_before_2023 (a e : Date) (p f : Rate) (h : e < (⟨2023, 1, 1⟩ : Date)) :
    temporallyEligible a e p f = false := by
  simp only [temporallyEligible, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left
  by_cases h1 : (⟨2023, 1, 1⟩ : Date) ≤ a
  · right; intro h2
    change Date.key _ ≤ Date.key _ at h1 h2; change Date.key _ < Date.key _ at h
    simp only [Date.key] at *; omega
  · left; exact h1

/-- Source: Portaria 274/2024 [decreto] art. 7 n.º 3 (vigor 2026-09-09). Pre-submission expenses are eligible
iff presented in the first payment request (an earlier advance request does not count) submitted by
`due` — 60 days from signing the termo de aceitação (count given by `due7Cont` / `due7Cpa`). -/
def preSubmissionEligible (inFirstNonAdvanceRequest : Bool) (requestDay due : Nat) : Bool :=
  inFirstNonAdvanceRequest && decide (requestDay ≤ due)

/-- Continuous reading of the 60 days (CC 279). -/
def due7Cont (C : Cal) (signDay : Nat) : Nat := ccEnd C signDay 60
/-- CPA 87 reading of the 60 days (suspended on weekends/holidays). -/
def due7Cpa (C : Cal) (signDay : Nat) : Nat := cpaEnd C false signDay 60

/-- Under the CPA reading the 60 days always span at least 82 calendar days. -/
theorem due7Cpa_floor (C : Cal) (s : Nat) : s + 82 ≤ due7Cpa C s := by
  have := cpa_weekend_floor C s 60 (by decide); simpa [due7Cpa] using this

/-! ## art. 12 — analysis and decision of applications -/

/-- Source: Portaria 274/2024 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Opinion due 45 dias úteis after the
application deadline. -/
def opinionDue (C : Cal) (deadline : Nat) : Nat := addC C.biz deadline 45

/-- Source: Portaria 274/2024 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Decision due 60 dias úteis after the
application deadline; communication due 5 dias úteis after the decision. -/
def decisionDue (C : Cal) (deadline : Nat) : Nat := addC C.biz deadline 60
def communicationDue (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

/-- Source: Portaria 274/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Failure to deliver requested
elements, or no answer, grounds non-approval. -/
def nonApprovalGround12 (requested delivered : Bool) : Bool := requested && !delivered

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDue C s < decisionDue C s :=
  addC_strict _ _ (by decide)

/-- A decision on its last day must be communicated within 65 dias úteis of the deadline. -/
theorem communication_latest (C : Cal) (s : Nat) :
    communicationDue C (decisionDue C s) = addC C.biz s 65 := by
  simp [communicationDue, decisionDue, ← addC_add]

/-! ## art. 13 — termo de aceitação -/

/-- Source: Portaria 274/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). 30 dias úteis from notification of
availability; late submission makes the approval lapse, unless a justified reason not imputable to the
beneficiary is accepted by the managing authority. -/
def termoDue (C : Cal) (notif : Nat) : Nat := addC C.biz notif 30
def approvalLapses (C : Cal) (notif submitted : Option Nat) (justifiedNotImputable accepted : Bool) : Bool :=
  match notif with
  | none => false
  | some n =>
    let late := match submitted with | none => true | some d => decide (termoDue C n < d)
    late && !(justifiedNotImputable && accepted)

theorem on_time_never_lapses (C : Cal) (n d : Nat) (h : d ≤ termoDue C n) (j a : Bool) :
    approvalLapses C (some n) (some d) j a = false := by
  simp [approvalLapses]; omega

/-! ## art. 15 — execution deadlines -/

/-- Source: Portaria 274/2024 [decreto] art. 15 n.ºs 1-2 (vigor 1900-01-01). Start within 6 months and
conclusion within 24 months of the authenticated submission of the termo, unless the aviso sets
otherwise; an authorised extension replaces the date (only if later). -/
def effectiveDue (base : Date) (aviso ext : Option Date) : Date :=
  let b := aviso.getD base
  match ext with
  | some e => if b ≤ e then e else b
  | none => b
def startDue (termo : Date) (aviso ext : Option Date) : Date := effectiveDue (addMonths termo 6) aviso ext
def endDue (termo : Date) (aviso ext : Option Date) : Date := effectiveDue (addMonths termo 24) aviso ext

theorem extension_never_shortens (b : Date) (a : Option Date) (e : Date) :
    a.getD b ≤ effectiveDue b a (some e) := by
  simp only [effectiveDue]; split
  · assumption
  · exact Nat.le_refl _

/-! ## art. 14 — obligations -/

/-- Source: Portaria 274/2024 [decreto] art. 14 n.º 1 d) (vigor 2026-09-09). Documents kept 3 years from the
closure (or Commission acceptance), or the longer national period if any. -/
def retentionEnd (closure : Date) (national : Option Date) : Date :=
  let t := addMonths closure 36
  match national with
  | some n => if t ≤ n then n else t
  | none => t

/-- Source: Portaria 274/2024 [decreto] art. 14 n.º 2 e), g) (vigor 2026-09-09). Five years from the
settlement of the last payment: no leasing/selling of co-financed equipment, plantations, installations
without prior authorisation (e); keep ownership of the parcels and SIP registration (g, no exception). -/
def lockEnd (lastPayment : Date) : Date := addMonths lastPayment 60
def breachE (lastPayment disposal : Date) (authorised : Bool) : Bool :=
  decide (disposal < lockEnd lastPayment) && !authorised
def breachG (lastPayment parcelTransfer : Date) : Bool := decide (parcelTransfer < lockEnd lastPayment)

theorem auth_does_not_cover_g (lp t : Date) (h : t < lockEnd lp) :
    breachE lp t true = false ∧ breachG lp t = true := by
  simp [breachE, breachG, h]

/-- Source: Portaria 274/2024 [decreto] art. 14 n.ºs 2 a), f), 6 (vigor 2026-09-09). Proof of start / non-interruption:
a non-advance payment request in the period, or — for operations wholly under unit costs — also a
dated geo-referenced photo or another document defined in specific rules. -/
def proofOK (unitCostsOnly nonAdvanceRequest geoPhoto otherDoc : Bool) : Bool :=
  nonAdvanceRequest || (unitCostsOnly && (geoPhoto || otherDoc))

/-- Source: Portaria 274/2024 [decreto] art. 14 n.ºs 4, 5, 7, 8 (vigor 2026-09-09). Grounds for revocation:
missed start proof (2 a) or non-interruption proof (2 f) unless extended (n.º 4), breach of art. 17
n.º 8 (n.º 7, without prejudice to the IFAP extension of art. 17 n.º 9), or missed art. 15 deadlines
(n.º 8). Revocation itself is discretionary ("suscetível"). -/
def revocationGround (startProofMissed interruptionProofMissed extended14 lastRequestLate ifapExtended
    art15Missed : Bool) : Bool :=
  ((startProofMissed || interruptionProofMissed) && !extended14) ||
  (lastRequestLate && !ifapExtended) || art15Missed

/-! ## art. 17 — payment requests -/

/-- Source: Portaria 274/2024 [decreto] art. 17 n.º 4 (vigor 2026-09-09). Advance ≤ 50 % of the approved public
expenditure, against a guarantee of 100 % of the advance. -/
def advanceOK (advance approvedPublic guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100000 ≤ approvedPublic * 50000) && decide (guarantee ≥ advance)

/-- Source: Portaria 274/2024 [decreto] art. 17 n.ºs 6, 10 (vigor 2026-09-09). Each request ≥ 10 % of the approved
public expenditure, except projects approved exclusively with unit costs. -/
def requestMinOK (unitCostsOnly : Bool) (amount approvedPublic : Cents) : Bool :=
  unitCostsOnly || decide (amount * 100000 ≥ approvedPublic * 10000)

/-- Source: Portaria 274/2024 [decreto] art. 17 n.ºs 7, 8, 9, 10, 14 (vigor 2026-09-09). Interim request within 90
consecutive days of settlement of the previous one (not for unit-cost-only projects); last request within
90 days of conclusion, else rejected, unless IFAP extends; in the PEPAC closure year, the last request
must be in by six months before the closure date (`closureLimit`). -/
def interimDue (prevSettled : Nat) : Nat := prevSettled + 90
def lastRequestRejected (conclusion submitted : Nat) (ifapExtended : Bool) : Bool :=
  decide (conclusion + 90 < submitted) && !ifapExtended
/-- Six months before a date (same day number, clamped to the month length). -/
def monthsBefore (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩
def closureLimit (closure : Date) : Date := monthsBefore closure 6
def closureYearOK (closure submitted : Date) : Bool := decide (submitted ≤ closureLimit closure)

example : closureLimit ⟨2029, 12, 31⟩ = ⟨2029, 6, 30⟩ := by decide

theorem sum_ge (pub : Int) : ∀ l : List Int, (∀ a ∈ l, a * 10 ≥ pub) → l.sum * 10 ≥ l.length * pub
  | [], _ => by simp
  | a :: l, h => by
    have ha := h a (by simp)
    have ih := sum_ge pub l (fun b hb => h b (by simp [hb]))
    simp only [List.sum_cons, List.length_cons]
    push_cast
    rw [Int.add_mul, Int.add_mul, Int.one_mul]; omega

/-- n.º 6: requests that each meet the 10 % floor and together stay within the approved public
expenditure are at most 10. -/
theorem at_most_ten_requests (pub : Int) (hp : 0 < pub) (l : List Int)
    (h : ∀ a ∈ l, requestMinOK false a pub = true) (hs : l.sum ≤ pub) : l.length ≤ 10 := by
  have h' : ∀ a ∈ l, a * 10 ≥ pub := by
    intro a ha; have := h a ha
    simp only [requestMinOK, Bool.false_or, decide_eq_true_eq] at this; simp only [Cents] at *; omega
  have := sum_ge pub l h'
  have h3 : (l.length : Int) * pub ≤ 10 * pub := by omega
  have h4 : (l.length : Int) ≤ 10 := Int.le_of_mul_le_mul_right h3 hp
  omega

/-! ## art. 18 — analysis of payment requests -/

/-- Source: Portaria 274/2024 [decreto] art. 18 n.ºs 1-2 (vigor 1900-01-01). Opinion within 45 dias úteis of
submission; failure to deliver requested complementary elements grounds non-approval of the request. -/
def paymentOpinionDue (C : Cal) (submitted : Nat) : Nat := addC C.biz submitted 45
def nonApprovalGround18 (requested delivered : Bool) : Bool := requested && !delivered

/-! ## art. 21 — reductions -/

inductive Base | validated | declared
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2024 [decreto] art. 21 n.ºs 3-4 (vigor 1900-01-01). If declared − validated exceeds 10 %
(of the base chosen by the reading), pay the validated amount minus the difference; total reductions never
exceed the full support (payable ≥ 0). -/
def over10 (b : Base) (declared validated : Int) : Bool :=
  match b with
  | .validated => decide ((declared - validated) * 100000 > validated * 10000)
  | .declared => decide ((declared - validated) * 100000 > declared * 10000)
def payable (b : Base) (declared validated : Int) : Int :=
  if over10 b declared validated then max 0 (validated - (declared - validated)) else validated

theorem threshold_readings_differ :
    payable .validated 11100 10000 = 8900 ∧ payable .declared 11100 10000 = 10000 := by decide

theorem reduction_cliff :
    payable .validated 11000000 10000000 = 10000000 ∧ payable .validated 11000100 10000000 = 8999900 := by
  decide

theorem payable_le_validated (b : Base) (d v : Int) (hv : 0 ≤ v) : payable b d v ≤ v ∧ 0 ≤ payable b d v := by
  cases b <;> simp only [payable, over10] <;> split <;> rename_i h <;> simp only [decide_eq_true_eq] at h <;> omega

end Law.Acts.Portaria_274_2024.P007
