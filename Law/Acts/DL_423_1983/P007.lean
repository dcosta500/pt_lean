import Law.Common

/-!
# DL 423/1983 (utilidade turística) — batch 007: arts. 5, 11, 12, 13, 15, 16, 21, 22, 23, 24, 25, 26, 31

Formalized:
* art. 5: the three cases in which tourist utility (UT) may be granted (new; existing with qualifying works approved
  in advance by the DGT; existing with a capacity increase of at least 50 %) and re-attribution after the term.
* art. 11: the prior-UT term (at most 3 years), its one extension by an equal period on a request filed "até 90 dias
  do termo", the start of the term at project approval when the grant rested on a preliminary design, and the 1-month
  filing of the approved project (unless the DGT approved it).
* art. 12: the 6-month period to request confirmation of a prior UT and its three triggers; opening = authorization.
* art. 13: the 6-month period to request a definitive UT outside art. 12, counted from authorized opening.
* art. 15: effects cease at publication of the revocation (only for the future); 30-day payment period after notice.
* art. 16: the benefit menu (n.º 1 a) to c)), exemptions at most 7 years from (re)opening, reductions at most 50 % and
  7 years, the despacho fixing alínea b) benefits.
* art. 21: automatic cessation for elements withdrawn from unitary operation; 8-day reporting duty with joint
  liability on default; liquidation of sisa/selo when art. 20 n.º 1 benefits were used (30 days, art. 15 n.º 2).
* arts. 22 to 26: the statutory benefit schedules by type (hotels and tourist complexes 7 + 7 years; campsites 3 + 2;
  restaurants 3 + 3; spas 3 + 2; turismo de habitação 3 years from the end of works) and the prior-UT add-on.
* art. 31: 2-month communication of a change of owner/operator, failing which the new holder cannot rely on the UT.

Triaged: none.

Modelling choices and readings:
* "dias" are calendar days (`Date.addDays`); "meses"/"anos" are calendar months/years with day clamping
  (`addMonths`). A window "pelo prazo de n anos ... e nos k anos seguintes" is [start, start+n) then [start+n, start+n+k).
* Judgments (works "que visem valorizar ... a categoria e a qualidade dos serviços", "de interesse para o turismo",
  "requerimento fundamentado") are Bool inputs.
* art. 5 n.º 1 c): "aumentem a sua capacidade em, pelo menos, 50%" is `2 * new ≥ 3 * old`.
* art. 11 n.º 3: "apresentado, até 90 dias do termo do prazo inicial" is read as "no later than 90 days before the end"
  (`art11_extensionRequestTimely`); the other reading, "within the last 90 days", is `art11_extensionRequestInLast90`.
  `art11_readings_overlap_only_at_boundary`: the two readings agree only on the single day end − 90. A drafting
  ambiguity, noted, not a finding.
* art. 16 n.º 1 c): "diminuição para metade dos prazos" is encoded as `2 * applied = statutory` (no rounding stated).
* art. 22 n.º 1 "redução a 50% das taxas" is a reduction of 50 %, the maximum allowed by art. 16 n.º 3.
  `schedules_respect_art16`: every statutory schedule (arts. 22-26) keeps exemptions and reductions within 7 years
  each and the reduction at 50 %.
* art. 22 n.º 2 (and arts. 23 n.º 2, 24 n.º 2) refer to art. 17 (outside the batch, read from the DB): prior-UT holders
  get the benefits from the date of attribution if the deadline for (re)opening or end of works is met. Encoded as
  `art17_priorBenefitsFromAttribution` with its own Source line.
* Category references: art. 22 cites art. 3 n.º 1 a) and c), art. 24 b), art. 25 e); art. 3 n.º 1 (read from the DB,
  vigor 1994-02-13) lists a) hotels, b) restaurants, c) tourist complexes, d) entertainment equipment, e) spas,
  f) turismo de habitação. The references match.
* Note: art. 3 n.º 1 in the DB text does not list "parques de campismo", so the art. 23 schedule for new campsites has
  no matching category in the current list (`campsite_not_in_art3`). Dead after the art. 3 amendment, harmless; a note.
* art. 26 counts from "termo das respectivas obras", art. 16 n.º 2 from (re)opening; with opening after the end of
  works the 3-year art. 26 exemption still ends within 7 years of opening (`art26_within_art16_cap`).

Findings: none.

Left out: art. 15 n.º 1 / art. 31 n.º 3 communication duties of the administration (no deadline); art. 12 n.º 3
(what the Commission checks, judgment); art. 21 n.º 3 tax amounts (sisa / selo rates are elsewhere).
-/

namespace Law.Acts.DL_423_1983.P007

open Law

/-- Calendar months with day clamping. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` is on or before the last day of a period of `k` months started on `start`. -/
def withinMonths (start d : Date) (k : Nat) : Bool := decide (d ≤ addMonths start k)

/-- `d` is in the year window [start + a years, start + b years). -/
def inYears (start d : Date) (a b : Nat) : Bool :=
  decide (addMonths start (12 * a) ≤ d) && decide (d < addMonths start (12 * b))

/-! ## Art. 5 — when UT may be granted -/

structure Project where
  isNew : Bool
  /-- remodelação, beneficiação ou reequipamento totais ou parciais -/
  hasWorks : Bool
  /-- works "que visem valorizar ou aumentar a respectiva categoria e a qualidade dos serviços" (judgment) -/
  worksUpgrade : Bool
  /-- works "previamente aprovados pela Direcção-Geral do Turismo" -/
  worksPreApprovedDGT : Bool
  oldCapacity : Nat
  newCapacity : Nat

/-- Source: DL 423/1983 [corpo] art. 5 n.º 1 (vigor 1900-01-01). UT only for new projects, qualifying works
    (n.º 2: upgrading and pre-approved by the DGT) or a capacity increase of at least 50 %. -/
def art5_eligible (p : Project) : Bool :=
  p.isNew
  || (p.hasWorks && p.worksUpgrade && p.worksPreApprovedDGT)
  || (!p.isNew && decide (2 * p.newCapacity ≥ 3 * p.oldCapacity))

/-- Source: DL 423/1983 [corpo] art. 5 n.º 3 (vigor 1900-01-01). UT may be granted again to the same project once the
    previous term has elapsed and it meets the requirements again. -/
def art5_reattributionAllowed (previousTermEnd today : Date) (meetsAgain : Bool) : Bool :=
  decide (previousTermEnd < today) && meetsAgain

/-- An existing project whose works lack prior DGT approval and whose capacity grows by less than half is not
    eligible, however much it upgrades. -/
theorem art5_unapproved_works_small_growth_ineligible (p : Project)
    (hn : p.isNew = false) (ha : p.worksPreApprovedDGT = false) (hc : 2 * p.newCapacity < 3 * p.oldCapacity) :
    art5_eligible p = false := by
  simp [art5_eligible, hn, ha]; omega

/-! ## Art. 11 — term of the prior UT -/

/-- Source: DL 423/1983 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Maximum prior-UT term: 3 years (in months). -/
def art11_maxPriorTermMonths : Nat := 36

/-- Source: DL 423/1983 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The term fixed in the despacho is lawful. -/
def art11_termLawful (termMonths : Nat) : Bool := decide (termMonths ≤ art11_maxPriorTermMonths)

/-- Source: DL 423/1983 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Start of the prior-UT term: the project approval
    date if the grant rested on the preliminary design (anteprojecto), otherwise the despacho date. -/
def art11_termStart (despacho : Date) (onAnteprojecto : Bool) (projectApproval : Date) : Date :=
  if onAnteprojecto then projectApproval else despacho

/-- Source: DL 423/1983 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Extension request filed no later than 90 days
    before the end of the initial term (main reading). -/
def art11_extensionRequestTimely (termEnd request : Date) : Bool :=
  decide (request.toDays + 90 ≤ termEnd.toDays)

/-- Source: DL 423/1983 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Alternative reading: request within the last 90
    days of the initial term. -/
def art11_extensionRequestInLast90 (termEnd request : Date) : Bool :=
  decide (termEnd.toDays ≤ request.toDays + 90) && decide (request.toDays ≤ termEnd.toDays)

/-- Source: DL 423/1983 [corpo] art. 11 n.º 3 (vigor 1900-01-01). End of the prior UT: initial term, extended once by
    an equal period on a reasoned, timely request. -/
def art11_priorEnd (start : Date) (termMonths : Nat) (reasoned timely : Bool) : Date :=
  if reasoned && timely then addMonths start (2 * termMonths) else addMonths start termMonths

/-- Source: DL 423/1983 [corpo] art. 11 n.º 5 (vigor 1900-01-01). The approved project must reach the Commission
    within 1 month of approval, unless the DGT approved it. -/
def art11_projectFiledInTime (approvedByDGT : Bool) (approval filed : Date) : Bool :=
  approvedByDGT || withinMonths approval filed 1

/-- The two readings of "até 90 dias do termo" agree only on the day exactly 90 days before the end. -/
theorem art11_readings_overlap_only_at_boundary (e r : Date) :
    (art11_extensionRequestTimely e r = true ∧ art11_extensionRequestInLast90 e r = true) ↔
      r.toDays + 90 = e.toDays := by
  simp [art11_extensionRequestTimely, art11_extensionRequestInLast90]; omega

/-- With a lawful term and the extension, the prior UT never lasts more than 6 years from its start. -/
theorem art11_total_months_le_72 (t : Nat) (h : art11_termLawful t = true) (r q : Bool) :
    (if r && q then 2 * t else t) ≤ 72 := by
  simp [art11_termLawful, art11_maxPriorTermMonths] at h
  split <;> omega

/-! ## Arts. 12 and 13 — confirmation and definitive requests -/

inductive ConfirmTrigger
  | opening (authorized : Date)      -- a) abertura ao público
  | reopening (authorized : Date)    -- b) reabertura após obras
  | endOfWorks (date : Date)         -- c) termo das obras, nos restantes casos

/-- Source: DL 423/1983 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Start of the 6-month confirmation period; by n.º 2
    the (re)opening date is the date of authorization to operate. -/
def art12_start : ConfirmTrigger → Date
  | .opening d | .reopening d | .endOfWorks d => d

/-- Source: DL 423/1983 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Confirmation of a prior UT requested within 6 months
    of the trigger. -/
def art12_confirmationTimely (t : ConfirmTrigger) (request : Date) : Bool :=
  withinMonths (art12_start t) request 6

/-- Source: DL 423/1983 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Definitive UT outside art. 12 validly requested only
    within 6 months of opening (n.º 2: opening = date of authorization to operate). -/
def art13_definitiveTimely (authorizedOpening request : Date) : Bool :=
  withinMonths authorizedOpening request 6

/-- Arts. 12 a) and 13 set the same deadline for the same opening. -/
theorem art12_art13_agree_on_opening (d r : Date) :
    art12_confirmationTimely (.opening d) r = art13_definitiveTimely d r := rfl

/-! ## Art. 15 — revocation -/

/-- Source: DL 423/1983 [corpo] art. 15 n.º 1 (vigor 1900-01-01). UT effects hold only before publication of the
    revocation despacho (n.º 2: revocation only for the future). -/
def art15_effectsActive (granted revocationPublished : Option Date) (d : Date) : Bool :=
  match granted with
  | none => false
  | some g => decide (g ≤ d) && (match revocationPublished with
      | none => true
      | some p => decide (d < p))

/-- Source: DL 423/1983 [corpo] art. 15 n.º 2 (vigor 1900-01-01). After notice, sisa paid / mais-valias form filed
    within 30 days, failing which an auto de notícia is drawn up. -/
def art15_autoDeNoticia (notified : Date) (complied : Option Date) : Bool :=
  match complied with
  | none => true
  | some c => decide (notified.addDays 30 < c)

/-- Revocation never undoes effects on dates before its publication. -/
theorem art15_prospective (g p d : Date) (hg : g ≤ d) (hd : d < p) :
    art15_effectsActive (some g) (some p) d = true := by
  simp [art15_effectsActive, hg, hd]

/-! ## Art. 16 — benefit menu and caps -/

/-- Source: DL 423/1983 [corpo] art. 16 n.º 2 (vigor 1994-03-31). Exemptions last at most 7 years from (re)opening
    (save art. 17). -/
def art16_maxExemptionYears : Nat := 7

/-- Source: DL 423/1983 [corpo] art. 16 n.º 3 (vigor 1994-03-31). Reductions up to 50 % of the rates (milli-percent),
    at most 7 years. -/
def art16_maxReduction : Rate := 50000

/-- Source: DL 423/1983 [corpo] art. 16 n.º 3 (vigor 1994-03-31). Maximum duration of reductions. -/
def art16_maxReductionYears : Nat := 7

/-- Source: DL 423/1983 [corpo] art. 16 n.º 1 c) (vigor 1994-03-31). Depreciation periods are halved. -/
def art16_halvedPeriodOk (statutoryMonths appliedMonths : Nat) : Bool := decide (2 * appliedMonths = statutoryMonths)

/-- Source: DL 423/1983 [corpo] art. 16 n.º 2 (vigor 1994-03-31). A benefit grant (exemption years, reduction rate and
    years) respects the art. 16 caps; n.º 4: alínea b) measure and term are set by the despacho (inputs). -/
def art16_grantLawful (exemptYears : Nat) (reduction : Rate) (reductionYears : Nat) : Bool :=
  decide (exemptYears ≤ art16_maxExemptionYears) && decide (0 ≤ reduction) &&
  decide (reduction ≤ art16_maxReduction) && decide (reductionYears ≤ art16_maxReductionYears)

/-! ## Art. 17 (outside the batch) -/

/-- Source: DL 423/1983 [corpo] art. 17 (vigor 1900-01-01). Holders of a prior UT get the art. 16 n.º 1 benefits from
    the date of attribution if the fixed deadline for (re)opening or end of works is observed. -/
def art17_priorBenefitsFromAttribution (attribution deadline actual : Date) : Option Date :=
  if actual ≤ deadline then some attribution else none

/-! ## Arts. 22-26 — statutory schedules -/

/-- Categories of art. 3 n.º 1 (DB text vigor 1994-02-13) plus the campsites of art. 23. -/
inductive Kind
  | hotel | restaurant | touristComplex | entertainment | spa | habitacao | campsite
  deriving DecidableEq, Repr

/-- Source: DL 423/1983 [corpo] art. 3 n.º 1 (vigor 1994-02-13). Kinds listed in art. 3 n.º 1 a) to f). -/
def art3_listed : Kind → Bool
  | .campsite => false
  | _ => true

structure Schedule where
  /-- years of exemption of art. 16 n.º 1 a) -/
  exemptA : Nat
  /-- whether the exemption also covers art. 16 n.º 1 b) -/
  alsoB : Bool
  /-- years of the 50 % reduction following the exemption -/
  reductionYears : Nat
  /-- reduction rate (milli-percent) -/
  reduction : Rate
  /-- years of halved depreciation (art. 16 n.º 1 c)) following the exemption -/
  halfDeprYears : Nat
  deriving Repr

/-- Source: DL 423/1983 [corpo] art. 22 n.º 1 (vigor 1900-01-01). New hotels and tourist complexes (art. 3 n.º 1 a), c)):
    exemption a) 7 years from opening, then 50 % reduction 7 years. -/
def art22_schedule : Schedule := ⟨7, false, 7, 50000, 0⟩

/-- Source: DL 423/1983 [corpo] art. 23 n.º 1 (vigor 1900-01-01). New campsites: art. 22 regime with 3 years of
    exemption and 2 of reduction. -/
def art23_schedule : Schedule := ⟨3, false, 2, 50000, 0⟩

/-- Source: DL 423/1983 [corpo] art. 24 n.º 1 (vigor 1900-01-01). New restaurants (art. 3 n.º 1 b)): exemptions a) and
    b) 3 years from opening, then halved depreciation the 3 following years. -/
def art24_schedule : Schedule := ⟨3, true, 0, 0, 3⟩

/-- Source: DL 423/1983 [corpo] art. 25 n.º 1 (vigor 1900-01-01). New spas (art. 3 n.º 1 e)): exemptions a) and b)
    3 years, then 50 % reduction and halved depreciation the 2 following years. -/
def art25_schedule : Schedule := ⟨3, true, 2, 50000, 2⟩

/-- Source: DL 423/1983 [corpo] art. 26 (vigor 1900-01-01). Turismo de habitação: exemptions a) and b) 3 years from the
    end of works. -/
def art26_schedule : Schedule := ⟨3, true, 0, 0, 0⟩

/-- Statutory schedule for a new project of the given kind (none for entertainment equipment: despacho, art. 16 n.º 4
    and art. 11 n.º 1). -/
def scheduleFor : Kind → Option Schedule
  | .hotel | .touristComplex => some art22_schedule
  | .campsite => some art23_schedule
  | .restaurant => some art24_schedule
  | .spa => some art25_schedule
  | .habitacao => some art26_schedule
  | .entertainment => none

structure BenefitsOn where
  exemptA : Bool
  exemptB : Bool
  reduction : Rate
  halfDepreciation : Bool
  deriving Repr, DecidableEq

/-- Source: DL 423/1983 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Benefits on date `d` for a schedule counted from
    `start` (opening, or end of works for art. 26), the later windows following the exemption. -/
def benefitsOn (s : Schedule) (start d : Date) : BenefitsOn :=
  let ex := inYears start d 0 s.exemptA
  { exemptA := ex
    exemptB := ex && s.alsoB
    reduction := if inYears start d s.exemptA (s.exemptA + s.reductionYears) then s.reduction else 0
    halfDepreciation := inYears start d s.exemptA (s.exemptA + s.halfDeprYears) }

/-- Source: DL 423/1983 [corpo] art. 22 n.º 2 (vigor 1900-01-01). With a prior UT the exemptions a) and b) run also
    from attribution (art. 17) up to the statutory start, if the deadline was met (arts. 23 n.º 2, 24 n.º 2 likewise). -/
def art22_priorExemptOn (attribution deadline actual start d : Date) : Bool :=
  match art17_priorBenefitsFromAttribution attribution deadline actual with
  | some a => decide (a ≤ d) && decide (d < start)
  | none => false

/-- Every statutory schedule of arts. 22-26 stays within the art. 16 n.º 2/3 caps. -/
theorem schedules_respect_art16 (k : Kind) (s : Schedule) (h : scheduleFor k = some s) :
    art16_grantLawful s.exemptA s.reduction s.reductionYears = true := by
  cases k <;> simp [scheduleFor] at h <;> subst h <;> decide

/-- Campsites (art. 23) are not among the kinds art. 3 n.º 1 allows UT for (note: dead branch). -/
theorem campsite_not_in_art3 : art3_listed .campsite = false ∧ (scheduleFor .campsite).isSome = true := by
  exact ⟨rfl, rfl⟩

/-- Art. 26 counts from the end of works; if opening is no earlier, the 3-year exemption is inside the art. 16 n.º 2
    7-year window from opening (stated on day counts: 3 years ≤ 1096 days, 7 years ≥ 2555 days). -/
theorem art26_within_art16_cap (worksEnd opening : Nat) (h : worksEnd ≤ opening) :
    worksEnd + 1096 ≤ opening + 2555 := by omega

/-! ## Art. 21 — withdrawal from unitary operation -/

/-- Source: DL 423/1983 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Benefits cease automatically for any element
    withdrawn from unitary operation, regardless of revocation. -/
def art21_elementBenefits (benefitsActive withdrawn : Bool) : Bool := benefitsActive && !withdrawn

/-- Source: DL 423/1983 [corpo] art. 21 n.º 2 (vigor 1900-01-01). The operator reports to the DGT and the tax office
    within 8 days of being told; otherwise it is jointly liable for the owner's taxes. -/
def art21_operatorJointlyLiable (toldOn : Date) (reportedDGT reportedTax : Option Date) : Bool :=
  let late : Option Date → Bool := fun r => match r with
    | none => true
    | some x => decide (toldOn.addDays 8 < x)
  late reportedDGT || late reportedTax

/-- Source: DL 423/1983 [corpo] art. 21 n.º 3 (vigor 1900-01-01). If the owner of the withdrawn element used the
    art. 20 n.º 1 benefits, sisa and stamp duty become due (payment within 30 days of notice, art. 15 n.º 2). -/
def art21_acquisitionTaxesDue (withdrawn usedArt20 : Bool) : Bool := withdrawn && usedArt20

/-! ## Art. 31 — change of holder -/

/-- Source: DL 423/1983 [corpo] art. 31 n.º 1 (vigor 1900-01-01). The new owner/operator can rely on the UT only if
    the change is communicated to the DGT within 2 months, with supporting documents (n.º 2). -/
def art31_newHolderMayRely (changeDate : Date) (communicated : Option Date) (withDocuments : Bool) : Bool :=
  match communicated with
  | none => false
  | some c => withinMonths changeDate c 2 && withDocuments

end Law.Acts.DL_423_1983.P007
