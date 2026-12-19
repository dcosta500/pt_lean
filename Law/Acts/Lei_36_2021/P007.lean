import Law.Common

/-!
# Lei n.º 36/2021 (Lei-quadro do estatuto de utilidade pública) — batch 007

Articles formalized:
* context `decreto`: art. 3 (transitional confirmation calendar for statutes granted by administrative act,
  10-year duration from the communication, caducity, foundations exception);
* context `anexo`: art. 8 (cumulative requirements, dispensation of the 3-year activity period, competition bar,
  tacit dispensation of the municipal opinion after 60 days), art. 12 (duties and their deadlines), art. 17
  (initiative, one-year bar after liminar rejection, 120-day decision period), art. 18 (duration 10 / up to 15 /
  up to 20 years, reassessment at 15), art. 19 (renewal window, caducity, tacit approval, SGPCM notice), art. 21
  (revocation grounds, "violação reiterada", sanation, re-application bars), art. 25 (ONGA: 3 years of APA
  registration, cessation, art. 12 duties not applicable), art. 27 (legislative attribution: prerequisites and
  60-day minimum public consultation), art. 34 (coima frames, revenue split).
Triaged: none (`results/triage/Lei_36_2021_007.jsonl` is empty).

## Modelling choices and readings
* "Data de entrada em vigor da presente lei" (decreto art. 3 n.º 1 e)) is 2021-07-01, read from decreto art. 20
  n.º 1 (`entryIntoForce`, with its own Source line). The upper bound of alínea e) is read as inclusive.
* Year/month periods ("passado um ano", "dez anos a contar", "seis meses a contar") are `addYears` / `addMonths`:
  same day N years/months later, clamped to the last day of the month when that day does not exist. Day periods
  (60, 120 days) are plain calendar days (`Date.addDays`); the CPA counting rules are not applied. These are readings.
* Judgement facts (fins de interesse geral, manifesta relevância social, distortion of competition, "desvio de fins",
  falsas declarações, …) are `Bool` inputs.
* Art. 19 n.º 3 window "entre um ano e seis meses antes do respetivo termo" is read inclusively:
  `minusYears term 1 ≤ request ≤ minusMonths term 6`. N.º 4 sanctions a request "não …
  apresentado com a antecedência prevista": a request made *earlier* than one year before the term is read as also
  outside the window (it does not have "the" prescribed antecedence); the other reading is noted, not decided.
* Art. 19 n.º 7: "um ano antes do prazo estipulado no n.º 3" has two readings (one year before the window opens =
  two years before the term; or one year before the window closes = 18 months before the term). Both are encoded
  (`noticeDateOpen`, `noticeDateClose`); the notice precedes the opening of the window (proved for
  the first reading, `notice_before_window_open`; checked on a sample term for the second). The CPA art. 128 decision period of n.º 6 is a parameter (`cpaDays`), not read here.
* Art. 21 n.º 2: "violação reiterada" = unsanated failures of art. 12 n.º 1 b)–e) in two consecutive years or in
  three (interpolated) years within the validity period. Since three years with two consecutive already qualify,
  this is encoded as "some consecutive pair, or at least three years". Failures sanated under n.º 3 do not count.
  For ONGA (art. 25 n.º 4) duties b), c), d) do not apply, so only duty e) can count.
* Art. 34 n.º 3: the split is encoded as State = ⌊amount/2⌋ and SGPCM = the rest (the statute does not round);
  n.º 4 (autonomous regions) takes the whole amount for the region. N.º 2 (tentativa punível) is a Bool on the
  offence; the reduced frame for attempt comes from the general regime and is not encoded.
* Art. 18 n.º 2: "por até 15 / 20 anos" is read as a ceiling on the duration granted in the exceptional case; the
  reassessment "ao fim de 15 anos" is required only when the project duration grant exceeds 15 years.

## Notes (not findings)
* Decreto art. 3: since n.º 4 counts the ten years from the communication, an entity that communicates early gets
  an earlier expiry than one that communicates on the last day (`earlier_communication_earlier_expiry`).
* Decreto art. 3: the five calendar ranges are contiguous and disjoint for every valid date up to the entry into
  force (`art3_calendar_total`, `art3_calendar_disjoint`).
* Anexo art. 25 n.º 1 requires three years of APA registration independently of art. 8 n.º 1 h): a dispensation
  under art. 8 n.º 2 does not make an ONGA without three years of registration eligible
  (`onga_dispensation_does_not_cover_apa_registration`). This is a cumulative requirement, not a conflict.

## Findings
None.

## Left out
Decreto art. 3 n.º 3 (portal ePortugal, channel only); anexo art. 8 n.º 3 (SGPCM may ask the Ministério Público);
art. 12 n.º 2 and the content of duties a), e), h)–j) beyond Bool flags; art. 17 n.º 1, 3–5 (portaria, optional
opinions, instruction); art. 19 n.º 2, 5; art. 21 n.º 6, 7 (registry cancellation); art. 25 n.º 2; art. 34 n.º 5.
-/

namespace Law.Acts.Lei_36_2021.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same month and day `n` years earlier, clamped to the last day of the month. -/
def minusYears (t : Date) (n : Nat) : Date :=
  ⟨t.y - n, t.m, min t.d (Date.daysInMonth (t.y - n) t.m)⟩

/-- Same day `k` months later, clamped to the last day of the month (assumes `1 ≤ t.m`). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `k` months earlier, clamped (assumes `1 ≤ t.m`, `k ≤ 12 * t.y`). -/
def minusMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

example : addMonths ⟨2024, 12, 31⟩ 6 = ⟨2025, 6, 30⟩ := by decide
example : minusMonths ⟨2031, 3, 31⟩ 6 = ⟨2030, 9, 30⟩ := by decide

/-! ## Decreto art. 3 — transitional confirmation of existing statutes -/

/-- Source: Lei 36/2021 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The law enters into force on 1 July 2021. -/
def entryIntoForce : Date := ⟨2021, 7, 1⟩

/-- The five alíneas of decreto art. 3 n.º 1. -/
inductive Art3Tranche | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Grant-date range of each alínea (inclusive). -/
def Art3Tranche.applies : Art3Tranche → Date → Prop
  | .a, g => g ≤ ⟨1980, 12, 31⟩
  | .b, g => ⟨1981, 1, 1⟩ ≤ g ∧ g ≤ ⟨1990, 12, 31⟩
  | .c, g => ⟨1991, 1, 1⟩ ≤ g ∧ g ≤ ⟨2000, 12, 31⟩
  | .d, g => ⟨2001, 1, 1⟩ ≤ g ∧ g ≤ ⟨2010, 12, 31⟩
  | .e, g => ⟨2011, 1, 1⟩ ≤ g ∧ g ≤ entryIntoForce

instance (t : Art3Tranche) (g : Date) : Decidable (t.applies g) := by
  cases t <;> unfold Art3Tranche.applies <;> infer_instance

/-- Source: Lei 36/2021 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Communication deadline of each alínea. -/
def Art3Tranche.deadline : Art3Tranche → Date
  | .a => ⟨2023, 12, 31⟩
  | .b => ⟨2024, 12, 31⟩
  | .c => ⟨2025, 12, 31⟩
  | .d => ⟨2026, 12, 31⟩
  | .e => ⟨2027, 12, 31⟩

/-- Source: Lei 36/2021 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Deadline for a private legal person whose
statute (utilidade pública or utilidade pública administrativa) was granted by administrative act on `g`;
`none` when no alínea covers `g` (grants after the entry into force follow the anexo regime). -/
def art3Deadline (g : Date) : Option Date :=
  if Art3Tranche.applies .a g then some Art3Tranche.a.deadline
  else if Art3Tranche.applies .b g then some Art3Tranche.b.deadline
  else if Art3Tranche.applies .c g then some Art3Tranche.c.deadline
  else if Art3Tranche.applies .d g then some Art3Tranche.d.deadline
  else if Art3Tranche.applies .e g then some Art3Tranche.e.deadline
  else none

theorem dle {a b : Date} : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- A date whose month and day are in range (enough for the arithmetic below). -/
def RoughlyValid (g : Date) : Prop := 1 ≤ g.m ∧ g.m ≤ 12 ∧ 1 ≤ g.d ∧ g.d ≤ 31

/-- The calendar has no hole: every (roughly valid) grant date up to the entry into force falls in some alínea. -/
theorem art3_calendar_total (g : Date) (hv : RoughlyValid g) (h : g ≤ entryIntoForce) :
    ∃ t : Art3Tranche, t.applies g := by
  obtain ⟨h1, h2, h3, h4⟩ := hv
  have h' : g.key ≤ 20210701 := h
  by_cases ha : g.key ≤ 19801231
  · exact ⟨.a, ha⟩
  by_cases hb : g.key ≤ 19901231
  · refine ⟨.b, ?_, hb⟩; show 19810101 ≤ g.key; simp only [Date.key] at *; omega
  by_cases hc : g.key ≤ 20001231
  · refine ⟨.c, ?_, hc⟩; show 19910101 ≤ g.key; simp only [Date.key] at *; omega
  by_cases hd : g.key ≤ 20101231
  · refine ⟨.d, ?_, hd⟩; show 20010101 ≤ g.key; simp only [Date.key] at *; omega
  · refine ⟨.e, ?_, h'⟩; show 20110101 ≤ g.key; simp only [Date.key] at *; omega

/-- The alíneas never overlap. -/
theorem art3_calendar_disjoint (g : Date) (s t : Art3Tranche) (hs : s.applies g) (ht : t.applies g) : s = t := by
  cases s <;> cases t <;>
    simp only [Art3Tranche.applies, entryIntoForce, dle, Date.key] at hs ht <;>
    first | rfl | omega

/-- Status of a pre-existing statute under decreto art. 3. -/
inductive Art3Status
  | generalTerms        -- n.º 2: private-law foundations, status ends only under the general terms
  | validUntil (d : Date) -- n.º 4: ten years from the communication
  | lapsed               -- n.º 5: caducidade for lack of a timely communication
  | outsideScope         -- no alínea covers the grant date
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [decreto] art. 3 n.º 1, n.º 2, n.º 4, n.º 5 (vigor 1900-01-01). Outcome for an entity
granted the statute on `grant`, given whether it is a private-law foundation and the date of its communication
to the SGPCM, if any. -/
def art3Status (isPrivateFoundation : Bool) (grant : Date) (communication : Option Date) : Art3Status :=
  if isPrivateFoundation then .generalTerms
  else match art3Deadline grant with
    | none => .outsideScope
    | some dl =>
      match communication with
      | some c => if c ≤ dl then .validUntil (addYears c 10) else .lapsed
      | none => .lapsed

/-- Communicating earlier (in an earlier year) yields an earlier ten-year expiry (n.º 4 counts from the
communication). -/
theorem earlier_communication_earlier_expiry (c₁ c₂ : Date) (hm : c₁.m ≤ 12) (h : c₁.y < c₂.y) :
    addYears c₁ 10 < addYears c₂ 10 := by
  show (addYears c₁ 10).key < (addYears c₂ 10).key
  have hd : Date.daysInMonth (c₁.y + 10) c₁.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp only [Date.key, addYears]
  omega

/-- A private-law foundation keeps its statute under the general terms whatever it communicates. -/
theorem foundation_never_lapses (g : Date) (c : Option Date) : art3Status true g c = .generalTerms := rfl

/-! ## Anexo art. 8 — requirements for attribution -/

/-- Facts relevant to art. 8 (judgement facts are inputs). -/
structure Applicant where
  legalFormArt6 : Bool            -- a) one of the forms of art. 6
  generalInterestEnds : Bool      -- b) ends of general/regional/local interest, specified in the statutes
  cooperatesWithAdministration : Bool -- c)
  municipalOpinion : Bool         -- d) reasoned opinion of the câmara municipal presented
  daysSinceOpinionRequest : Nat   -- n.º 5: days since the opinion was requested
  councilApprovedOpinion : Bool   -- n.º 5: whether the câmara approved the opinion
  minMembersOk : Bool             -- e) minimum members under art. 7, when applicable
  nonDiscriminatoryAdmission : Bool -- f) (associations / cooperatives)
  regularlyConstituted : Bool     -- g)
  yearsOfActivity : Nat           -- h)
  resourcesOk : Bool              -- i)
  memberRegister : Bool           -- j)
  publicWebsite : Bool            -- k)
  accountsOk : Bool               -- l)
  nationalOrInternational : Bool  -- n.º 2 a)
  manifestSocialRelevance : Bool  -- n.º 2 b)
  dispensationGranted : Bool      -- n.º 2: reasoned despacho of the competent member of Government
  distortsCompetition : Bool      -- n.º 4: exclusive/principal market activity sensibly distorting competition

/-- Source: Lei 36/2021 [anexo] art. 8 n.º 5 (vigor 1900-01-01). The municipal opinion is dispensed when the
câmara has not approved it within 60 days of the request. -/
def opinionRequirementMet (a : Applicant) : Bool :=
  a.municipalOpinion || (!a.councilApprovedOpinion && 60 < a.daysSinceOpinionRequest)

/-- Source: Lei 36/2021 [anexo] art. 8 n.º 1 h), n.º 2 (vigor 1900-01-01). Three years of effective activity, or a
reasoned dispensation when the activity is national/international or of manifest social relevance. -/
def activityRequirementMet (a : Applicant) : Bool :=
  decide (3 ≤ a.yearsOfActivity) ||
    (a.dispensationGranted && (a.nationalOrInternational || a.manifestSocialRelevance))

/-- Source: Lei 36/2021 [anexo] art. 8 n.º 1, n.º 4 (vigor 1900-01-01). The statute can be attributed only if all
requirements of n.º 1 hold (with n.º 2 and n.º 5) and there is no sensible distortion of competition. -/
def eligibleArt8 (a : Applicant) : Bool :=
  a.legalFormArt6 && a.generalInterestEnds && a.cooperatesWithAdministration && opinionRequirementMet a &&
  a.minMembersOk && a.nonDiscriminatoryAdmission && a.regularlyConstituted && activityRequirementMet a &&
  a.resourcesOk && a.memberRegister && a.publicWebsite && a.accountsOk && !a.distortsCompetition

/-- N.º 4 is an absolute bar: satisfying every other requirement does not help. -/
theorem competition_bar (a : Applicant) (h : a.distortsCompetition = true) : eligibleArt8 a = false := by
  simp [eligibleArt8, h]

/-- A dispensation without either n.º 2 condition does not cure missing activity years. -/
theorem dispensation_needs_condition (a : Applicant) (hy : a.yearsOfActivity < 3)
    (hn : a.nationalOrInternational = false) (hr : a.manifestSocialRelevance = false) :
    activityRequirementMet a = false := by
  simp [activityRequirementMet, hn, hr]; omega

/-! ## Anexo art. 25 — ONGA -/

/-- Source: Lei 36/2021 [anexo] art. 25 n.º 1 (vigor 1900-01-01). An ONGA may apply only after three years of
effective and relevant activity and uninterrupted APA registration (on top of art. 8). -/
def ongaEligible (a : Applicant) (yearsApaRegistration : Nat) (uninterrupted relevantActivity : Bool) : Bool :=
  eligibleArt8 a && decide (3 ≤ yearsApaRegistration) && uninterrupted && relevantActivity

/-- The art. 8 n.º 2 dispensation does not reach the ONGA registration requirement of art. 25 n.º 1. -/
theorem onga_dispensation_does_not_cover_apa_registration (a : Applicant) (y : Nat) (u r : Bool) (hy : y < 3) :
    ongaEligible a y u r = false := by
  simp [ongaEligible]; omega

/-- Source: Lei 36/2021 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Suspension or annulment of the APA registration
ends the statute. -/
def ongaStatusCeases (apaRegistrationSuspendedOrAnnulled : Bool) : Bool := apaRegistrationSuspendedOrAnnulled

/-! ## Anexo art. 12 — duties and their deadlines -/

/-- Source: Lei 36/2021 [anexo] art. 12 n.º 1 b), c), d) (vigor 1900-01-01). Accounts, activity report and
(where art. 7 applies) membership count are due six months after the close of the financial year. -/
def annualFilingDeadline (yearClose : Date) : Date := addMonths yearClose 6

/-- Source: Lei 36/2021 [anexo] art. 12 n.º 1 f) (vigor 1900-01-01). Amendments to the statutes or internal
regulations are notified within three months of the amendment. -/
def amendmentNoticeDeadline (amendment : Date) : Date := addMonths amendment 3

/-- Source: Lei 36/2021 [anexo] art. 12 n.º 1 g) (vigor 1900-01-01). Records are kept for at least five years. -/
def retentionCompliant (yearsKept : Nat) : Bool := decide (5 ≤ yearsKept)

example : annualFilingDeadline ⟨2024, 12, 31⟩ = ⟨2025, 6, 30⟩ := by decide

/-- Yearly performance of the duties of art. 12 n.º 1 b)–e) (each `true` = failed). -/
structure YearDuties where
  b : Bool
  c : Bool
  d : Bool
  e : Bool
  sanated : Bool  -- art. 21 n.º 3: missing elements later presented

/-- Source: Lei 36/2021 [anexo] art. 12 n.º 1 b)–e), art. 21 n.º 3, art. 25 n.º 4 (vigor 1900-01-01). Whether a
year counts as a failure for art. 21 n.º 2: an unsanated failure of b)–e); for ONGA, b), c), d) do not apply. -/
def YearDuties.counts (isOnga : Bool) (y : YearDuties) : Bool :=
  !y.sanated && (if isOnga then y.e else y.b || y.c || y.d || y.e)

/-! ## Anexo art. 21 — revocation -/

/-- Some two consecutive entries are `true`. -/
def hasConsecutive : List Bool → Bool
  | x :: y :: r => (x && y) || hasConsecutive (y :: r)
  | _ => false

/-- Source: Lei 36/2021 [anexo] art. 21 n.º 2 (vigor 1900-01-01). "Violação reiterada": counted failures in two
consecutive years or three interpolated years within the validity period (one entry per year). -/
def reiterated (isOnga : Bool) (years : List YearDuties) : Bool :=
  let fs := years.map (YearDuties.counts isOnga)
  hasConsecutive fs || decide (3 ≤ fs.count true)

/-- Revocation grounds of art. 21 n.º 1. -/
inductive RevocationGround | lostRequirement | dutyViolation | falseStatement
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [anexo] art. 21 n.º 1, n.º 2 (vigor 1900-01-01). Which ground (if any) is available:
a) supervening failure of an art. 8 requirement; b) grave (deviation of ends) or reiterated violation of art. 12;
c) false statements. -/
def revocationGrounds (lostReq deviationOfEnds falseStmt isOnga : Bool) (years : List YearDuties) :
    List RevocationGround :=
  (if lostReq then [.lostRequirement] else []) ++
  (if deviationOfEnds || reiterated isOnga years then [.dutyViolation] else []) ++
  (if falseStmt then [.falseStatement] else [])

/-- Source: Lei 36/2021 [anexo] art. 21 n.º 4, n.º 5 (vigor 1900-01-01). Earliest new application after revocation:
one year for ground a), five years for grounds b) or c). -/
def reapplyAfterRevocation (revocation : Date) : RevocationGround → Date
  | .lostRequirement => addYears revocation 1
  | .dutyViolation => addYears revocation 5
  | .falseStatement => addYears revocation 5

/-- Sanating every failure (n.º 3) always avoids "violação reiterada". -/
theorem all_sanated_not_reiterated (o : Bool) (ys : List YearDuties) (h : ∀ y ∈ ys, y.sanated = true) :
    reiterated o ys = false := by
  have hz : ys.map (YearDuties.counts o) = ys.map (fun _ => false) :=
    List.map_congr_left (fun y hy => by simp [YearDuties.counts, h y hy])
  have hc : ∀ n, hasConsecutive (List.replicate n false) = false := by
    intro n; induction n with
    | zero => rfl
    | succ k ih => cases k with
      | zero => rfl
      | succ j => simp [List.replicate_succ, hasConsecutive] at ih ⊢; exact ih
  simp [reiterated, hz, List.map_const', hc, List.count_replicate]

/-- An ONGA failing duties b), c) and d) every year is never in reiterated violation (art. 25 n.º 4). -/
theorem onga_bcd_failures_do_not_count (ys : List YearDuties) (he : ∀ y ∈ ys, y.e = false) :
    reiterated true ys = false := by
  have hz : ys.map (YearDuties.counts true) = ys.map (fun _ => false) :=
    List.map_congr_left (fun y hy => by simp [YearDuties.counts, he y hy])
  have hc : ∀ n, hasConsecutive (List.replicate n false) = false := by
    intro n; induction n with
    | zero => rfl
    | succ k ih => cases k with
      | zero => rfl
      | succ j => simp [List.replicate_succ, hasConsecutive] at ih ⊢; exact ih
  simp [reiterated, hz, List.map_const', hc, List.count_replicate]

/-- Over a ten-year statute, a non-ONGA can fail (unsanated) in two non-consecutive years without reiteration;
a third year triggers it. -/
example :
    let ok : YearDuties := ⟨false, false, false, false, false⟩
    let bad : YearDuties := ⟨true, false, false, false, false⟩
    reiterated false [bad, ok, bad, ok, ok, ok, ok, ok, ok, ok] = false ∧
    reiterated false [bad, ok, bad, ok, ok, ok, ok, ok, ok, bad] = true := by decide

/-! ## Anexo art. 17 — attribution procedure -/

/-- Source: Lei 36/2021 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Attribution depends on private initiative:
there is no procedure without a request. -/
def procedureMayStart (requestFiled : Bool) : Bool := requestFiled

/-- Source: Lei 36/2021 [anexo] art. 17 n.º 6 (vigor 1900-01-01). After a liminar rejection the applicant may apply
again only once one year has passed from the rejection. -/
def reapplyAfterLiminarRejection (rejection : Date) : Date := addYears rejection 1

/-- Source: Lei 36/2021 [anexo] art. 17 n.º 7 (vigor 1900-01-01). The decision is due 120 days after the request,
or after the perfected request when an invitation to perfect (n.º 5) was issued. -/
def decisionDeadline (request : Date) (perfected : Option Date) : Date :=
  match perfected with
  | some p => Date.addDays p 120
  | none => Date.addDays request 120

/-! ## Anexo art. 18 — duration -/

/-- Grounds for the duration under art. 18. -/
inductive DurationGround
  | standard             -- n.º 1
  | exceptionalImpact    -- n.º 2 a)
  | specificProject      -- n.º 2 b)
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [anexo] art. 18 n.º 1, n.º 2 (vigor 1900-01-01). Whether a granted duration (years) is
lawful: ten years as a rule; on a duly reasoned request, up to 15 years for exceptional social impact, or up to 20
years tied to the duration of a specific project. -/
def durationLawful (g : DurationGround) (reasonedRequest : Bool) (projectYears years : Nat) : Bool :=
  match g with
  | .standard => years == 10
  | .exceptionalImpact => reasonedRequest && decide (years ≤ 15)
  | .specificProject => reasonedRequest && decide (years ≤ 20) && decide (years ≤ projectYears)

/-- Source: Lei 36/2021 [anexo] art. 18 n.º 2 b) (vigor 1900-01-01). A reassessment at year 15 is due when a
project-based statute runs longer than 15 years. -/
def reassessmentAt15 (g : DurationGround) (years : Nat) : Bool :=
  g == .specificProject && decide (15 < years)

/-- No lawful grant exceeds 20 years. -/
theorem duration_le_20 (g : DurationGround) (r : Bool) (p y : Nat) (h : durationLawful g r p y = true) :
    y ≤ 20 := by
  cases g <;> simp [durationLawful] at h <;> omega

/-! ## Anexo art. 19 — renewal -/

/-- Source: Lei 36/2021 [anexo] art. 19 n.º 3 (vigor 2021-07-01). The renewal request is on time when filed
between one year and six months before the term (both ends included). -/
def renewalOnTime (term request : Date) : Bool :=
  decide (minusYears term 1 ≤ request) && decide (request ≤ minusMonths term 6)

/-- Outcome of a renewal under art. 19. -/
inductive RenewalOutcome
  | lapsesAtTerm         -- n.º 4: caducidade at the term; new attribution procedure needed
  | tacitlyRenewed (years : Nat) -- n.º 6: same duration as the previous statute
  | pendingOrDecided     -- decided expressly or still within the decision period
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [anexo] art. 19 n.º 1, n.º 4, n.º 6 (vigor 2021-07-01). A late (or early) request makes
the statute lapse at its term; an on-time request not decided within the CPA art. 128 period (`cpaDays`, a
parameter) is tacitly granted for the same duration as the previous statute. -/
def renewalOutcome (term request today : Date) (previousYears cpaDays : Nat) (decided : Bool) : RenewalOutcome :=
  if !renewalOnTime term request then .lapsesAtTerm
  else if !decided && Date.addDays request cpaDays < today then .tacitlyRenewed previousYears
  else .pendingOrDecided

/-- Source: Lei 36/2021 [anexo] art. 19 n.º 7 (vigor 2021-07-01). SGPCM notice date, reading "prazo do n.º 3" as
the opening of the window (one year before the term). -/
def noticeDateOpen (term : Date) : Date := minusYears (minusYears term 1) 1

/-- Source: Lei 36/2021 [anexo] art. 19 n.º 7 (vigor 2021-07-01). SGPCM notice date, reading "prazo do n.º 3" as
the close of the window (six months before the term). -/
def noticeDateClose (term : Date) : Date := minusYears (minusMonths term 6) 1

/-- Under the first reading the notice comes before the window opens. -/
theorem notice_before_window_open (term : Date) (hy : 2 ≤ term.y) :
    noticeDateOpen term < minusYears term 1 := by
  show (noticeDateOpen term).key < (minusYears term 1).key
  have h1 : Date.daysInMonth (term.y - 1 - 1) term.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp only [noticeDateOpen, minusYears, Date.key]
  omega

/-- The two readings of n.º 7 give different dates (here, six months apart). -/
example : noticeDateOpen ⟨2031, 7, 1⟩ = ⟨2029, 7, 1⟩ ∧ noticeDateClose ⟨2031, 7, 1⟩ = ⟨2030, 1, 1⟩ := by decide

/-- Under the second reading too the notice precedes the opening of the window (checked on a sample term). -/
example : noticeDateClose ⟨2031, 7, 1⟩ < minusYears ⟨2031, 7, 1⟩ 1 := by decide

/-- A request filed more than one year before the term is outside the window under our reading. -/
example : renewalOnTime ⟨2031, 7, 1⟩ ⟨2030, 6, 30⟩ = false ∧ renewalOnTime ⟨2031, 7, 1⟩ ⟨2030, 7, 1⟩ = true ∧
    renewalOnTime ⟨2031, 7, 1⟩ ⟨2031, 1, 1⟩ = true ∧ renewalOnTime ⟨2031, 7, 1⟩ ⟨2031, 1, 2⟩ = false := by decide

/-! ## Anexo art. 27 — attribution by legislative act -/

/-- Source: Lei 36/2021 [anexo] art. 27 n.º 1, n.º 2 (vigor 1900-01-01). A new category with the statute by
legislative act requires permanent, reasoned general-interest ends implying mandatory cooperation with the
Administration, and all the prior steps: study, hearing of representative associations (when they exist), public
consultation of at least 60 days with the study, identification of the applicable regime, update of the annexes. -/
def legislativeAttributionLawful (permanentEndsMandatoryCooperation study : Bool)
    (representativeAssociationsExist heard : Bool) (consultationDays : Nat) (regimeIdentified annexesUpdated : Bool) :
    Bool :=
  permanentEndsMandatoryCooperation && study && (!representativeAssociationsExist || heard) &&
  decide (60 ≤ consultationDays) && regimeIdentified && annexesUpdated

/-! ## Anexo art. 34 — contraordenação -/

/-- Offender type for the coima frame. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Source: Lei 36/2021 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Coima frame in cents for false or improper use of
the utilidade pública designation: 50 € to 1 000 € (natural persons), 500 € to 10 000 € (legal persons). -/
def coimaFrame : Offender → Cents × Cents
  | .natural => (5000, 100000)
  | .legal => (50000, 1000000)

/-- Source: Lei 36/2021 [anexo] art. 34 n.º 1, n.º 2 (vigor 1900-01-01). The offence: false designation, or improper
use with intent to deceive a public authority, obtain an illegitimate benefit or harm another; attempt is
punishable. -/
def offence (falseDesignation improperUse intentDeceiveOrBenefitOrHarm attemptOnly : Bool) : Bool :=
  -- `attemptOnly`: the conduct was only attempted; n.º 2 makes it punishable all the same
  let _ := attemptOnly
  falseDesignation || (improperUse && intentDeceiveOrBenefitOrHarm)

/-- Source: Lei 36/2021 [anexo] art. 34 n.º 3, n.º 4 (vigor 1900-01-01). Destination of the coima proceeds:
(State, SGPCM, autonomous region). 50 % / 50 %, except in the autonomous regions, which keep the whole amount. -/
def coimaSplit (amount : Cents) (inAutonomousRegion : Bool) : Cents × Cents × Cents :=
  if inAutonomousRegion then (0, 0, amount) else (amount / 2, amount - amount / 2, 0)

theorem coimaSplit_total (a : Int) (r : Bool) :
    (coimaSplit a r).1 + (coimaSplit a r).2.1 + (coimaSplit a r).2.2 = a := by
  cases r
  · show a / 2 + (a - a / 2) + 0 = a
    omega
  · show (0 : Int) + 0 + a = a
    omega

/-- The legal-person frame is exactly ten times the natural-person frame at both ends. -/
theorem coima_legal_is_tenfold :
    (coimaFrame .legal).1 = 10 * (coimaFrame .natural).1 ∧
    (coimaFrame .legal).2 = 10 * (coimaFrame .natural).2 := by decide

end Law.Acts.Lei_36_2021.P007
