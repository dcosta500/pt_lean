import Law.Common

/-!
# Regulamento 70/2023 — parish cemetery regulation, batch 007

Regulamento n.º 70/2023 (DR n.º 13/2023, II série, 2023-01-18), a Junta de Freguesia cemetery regulation.

## Articles formalized (all, [decreto])
2 (opening hours by season), 7 (kinds of jazigo / sepultura, 3-year temporary period, coffin rules, 0,4 mm zinc),
8 (24 h before inumação, health-authority exception), 11 (no opening before 3 years save judicial warrant),
12 (exhumation after 3 years, notice period, abandoned bones), 13 (successive 2-year re-inumação),
14 (trasladação before 3 years only in metal coffins), 18 (concession request, 30-day edital for 1st-degree
relatives, 8-day payment), 19 (choice/demarcation, 8-day payment, advance deposit + 8-day request),
20 (alvará within 30 days), 21 (24 / 12-month construction periods, extension, caducidade),
27 (minimum grave dimensions, 0,40 m gaps, 0,60 m access), 29 (jazigo cells, ≤ 5 stacked, capela 1,50 × 2,30 m),
34 (abandonment: > 10 years + 60 days after edital), 36 (declaration of prescription), 37 (30 days to claim
remains), 40 (authorisation for ceremonies, 24 h notice), 42 (coimas 250 € / 100 €).

## Modelling choices and readings
* Lengths in millimetres, times of day in minutes since midnight, money in cents.
* Periods are given as elapsed counts (hours, days, months, years) since the trigger the article names; the
  calendar arithmetic is not modelled.
* Season (art. 2), "motivos ponderosos" (art. 40), "casos devidamente fundamentados" (art. 21), the order of
  the autoridade de saúde (art. 8), a judicial warrant (art. 11), completed mineralisation (art. 13) and
  interruption of prescription under civil law (art. 34 n.º 2) are Bool inputs.
* Art. 2: closing time read as exclusive (open on `[09:00, 17:00)` / `[09:00, 19:00)`).
* Art. 8: both conditions (24 h elapsed and assento/boletim drawn up) are required; the health-authority
  order lifts only the 24-hour requirement (the text says "antes de decorrido o prazo").
* Art. 34: "por período superior a dez anos" is strict (> 10); the 60-day claim period must have run out.

## Notes (not findings)
* Art. 18 n.º 3 "o requerimento inicial será diferido" — literally "postponed"; the context (n.º 4 lets the
  initial request proceed only if no relative applies) points to "indeferido". Both give the same outcome for
  the initial request while relatives' requests prevail; modelled as "initial request does not proceed".
* Art. 18 n.º 4 refers to "o período referido no número anterior", which itself refers to the 30 days of n.º 2.
* Art. 37 counts the 30 days from the "declaração de abandono", while art. 36 calls the act "declaração de
  prescrição"; read as the same act.
* Art. 11 n.º 2 and art. 12 n.º 1 agree (`exhumation_rules_agree`); art. 14 n.º 2 concerns remains in jazigo /
  metal coffins, so it does not conflict with the ban on opening a sepultura.
* Art. 42 fixes single amounts rather than frames; no distinction for negligence or legal persons.

## Findings
* Art. 18 n.º 5-6 and art. 19 n.º 2 (depends on the reading) both set the 8-day payment period for
  the concession fee, but from different triggers: n.º 5 from the notification sent «Deliberada a
  concessão»; art. 19 n.º 2 «a partir da atribuição», at the choice and demarcation of the plot (n.º
  1). If they are two periods, each with its own start, and the demarcation takes place after the
  notification, the concession already «torna-se sem efeito» under art. 18 n.º 6 while the art. 19
  period is still running (`payment_triggers_conflict`). If they are the same period, which art. 19
  n.º 2 orders to be counted from the attribution of the plot, the defect disappears; no definition
  encodes that reading, and no rule says which start prevails.

## Left out
Art. 7 n.º 4 (forbidden coffin materials: qualitative), art. 12 n.º 2 (length of the notice period is not
stated), art. 20 n.º 2-5 (alvará contents, second copies), art. 29 n.º 3 (qualitative construction conditions),
art. 34 n.º 3 / art. 36 n.º 2 (publicity), art. 42 n.º 4 (competence), the Tabela of fees.
-/

namespace Law.Acts.Regulamento_70_2023.P007

open Law

/-! ## Art. 2 — opening hours -/

inductive Season | winter | summer
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 2 (vigor 1900-01-01). Closing time in minutes: 17:00 in winter, 19:00 in summer. -/
def closingMinute : Season → Nat
  | .winter => 17 * 60
  | .summer => 19 * 60

/-- Source: Regulamento 70/2023 [decreto] art. 2 (vigor 1900-01-01). Open every day from 09:00 until closing time. -/
def isOpen (s : Season) (minute : Nat) : Bool :=
  9 * 60 ≤ minute && minute < closingMinute s

theorem summer_extends_winter (m : Nat) : isOpen .winter m = true → isOpen .summer m = true := by
  simp [isOpen, closingMinute]; omega

/-! ## Art. 7 — places of inumação -/

inductive JazigoKind | subterraneo | capela | misto
  deriving DecidableEq, Repr

inductive Place | sepulturaTemporaria | sepulturaPerpetua | jazigo (k : JazigoKind)
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 7 n.º 3 a) (vigor 1900-01-01). Temporary graves: 3 years (período legal), then exhumation may follow. -/
def temporaryPeriodYears : Nat := 3

inductive Coffin | wood (dense : Bool) (paintedSlowDecay : Bool) | zinc (sheetMicrons : Nat)
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 7 n.º 4-5 (vigor 1900-01-01). No zinc or dense / slow-decaying painted wood in temporary graves; in jazigos only zinc coffins with sheet ≥ 0,4 mm. -/
def coffinAllowed : Place → Coffin → Bool
  | .sepulturaTemporaria, .zinc _ => false
  | .sepulturaTemporaria, .wood dense painted => !dense && !painted
  | .sepulturaPerpetua, _ => true
  | .jazigo _, .zinc t => 400 ≤ t
  | .jazigo _, .wood _ _ => false

/-- No coffin is admissible both in a temporary grave and in a jazigo. -/
theorem no_coffin_fits_both (c : Coffin) (k : JazigoKind) :
    ¬ (coffinAllowed .sepulturaTemporaria c = true ∧ coffinAllowed (.jazigo k) c = true) := by
  cases c <;> simp [coffinAllowed]

/-! ## Art. 8 — time before inumação -/

/-- Source: Regulamento 70/2023 [decreto] art. 8 n.º 1-2 (vigor 1900-01-01). Inumação / sealing in zinc needs 24 h since death and the assento or boletim de óbito; a health-authority order lifts only the 24 h. -/
def inumacaoAllowed (hoursSinceDeath : Nat) (assentoLavrado healthAuthorityOrder : Bool) : Bool :=
  assentoLavrado && (24 ≤ hoursSinceDeath || healthAuthorityOrder)

theorem early_inumacao_needs_order (h : Nat) (a o : Bool) (hl : h < 24)
    (hok : inumacaoAllowed h a o = true) : o = true := by
  simp [inumacaoAllowed] at hok
  rcases hok with ⟨_, h24 | ho⟩
  · omega
  · exact ho

/-! ## Art. 11-13 — exhumation -/

/-- Source: Regulamento 70/2023 [decreto] art. 11 n.º 2 (vigor 1900-01-01). No grave may be opened before 3 years from inumação, save a judicial warrant. -/
def openingAllowed (yearsSinceInumacao : Nat) (judicialWarrant : Bool) : Bool :=
  3 ≤ yearsSinceInumacao || judicialWarrant

/-- Source: Regulamento 70/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Ordinary exhumation may take place once 3 years have passed since inumação. -/
def ordinaryExhumationAllowed (yearsSinceInumacao : Nat) : Bool :=
  temporaryPeriodYears ≤ yearsSinceInumacao

theorem exhumation_rules_agree (y : Nat) :
    ordinaryExhumationAllowed y = openingAllowed y false := by
  simp [ordinaryExhumationAllowed, openingAllowed, temporaryPeriodYears]

/-- Source: Regulamento 70/2023 [decreto] art. 12 n.º 2-3 (vigor 1900-01-01). After the notice period lapses with no step by the interested parties, the bones are deemed abandoned and reburied deeper in the same grave. -/
def bonesAbandoned (noticePeriodElapsed interestedActed : Bool) : Bool :=
  noticePeriodElapsed && !interestedActed

/-- Source: Regulamento 70/2023 [decreto] art. 13 (vigor 1900-01-01). If decomposition is incomplete, re-inumação for successive 2-year periods: the k-th later attempt is at 3 + 2k years. -/
def exhumationAttemptYear (k : Nat) : Nat := temporaryPeriodYears + 2 * k

theorem attempts_always_permitted (k : Nat) :
    ordinaryExhumationAllowed (exhumationAttemptYear k) = true := by
  simp [ordinaryExhumationAllowed, exhumationAttemptYear, temporaryPeriodYears]

/-! ## Art. 14 — trasladação -/

/-- Source: Regulamento 70/2023 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Before 3 years since inumação, trasladação only of remains in properly protected metal coffins. -/
def trasladacaoAllowed (yearsSinceInumacao : Nat) (metalCoffinProtected : Bool) : Bool :=
  3 ≤ yearsSinceInumacao || metalCoffinProtected

/-! ## Art. 18-19 — concession procedure -/

/-- Source: Regulamento 70/2023 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Edital period for 1st-degree relatives when the applicants are not such relatives. -/
def editalDays : Nat := 30

/-- Source: Regulamento 70/2023 [decreto] art. 18 n.º 2-4 (vigor 1900-01-01). Whether the initial request proceeds: directly if applicants are 1st-degree relatives; otherwise only after the 30 days with no relative's request. -/
def initialRequestProceeds (applicantFirstDegree : Bool) (daysSinceEdital : Nat)
    (relativeRequested : Bool) : Bool :=
  applicantFirstDegree || (editalDays ≤ daysSinceEdital && !relativeRequested)

/-- Source: Regulamento 70/2023 [decreto] art. 18 n.º 5-6 (vigor 1900-01-01). Concession lapses if the fee is not paid within 8 days of the notification. -/
def art18Lapsed (daysSinceNotification : Nat) (paid : Bool) : Bool :=
  !paid && 8 < daysSinceNotification

/-- Source: Regulamento 70/2023 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Fee due within 8 days from the attribution at choice and demarcation of the plot. -/
def art19PaymentOverdue (daysSinceDemarcation : Nat) (paid : Bool) : Bool :=
  !paid && 8 < daysSinceDemarcation

/-- Finding (depends on the reading): if the two periods are distinct and the demarcation happens
`gap > 0` days after the notification, then on every day `d` with `8 < d ≤ 8 + gap` after the
notification the concession has lapsed under art. 18 n.º 6 while the art. 19 n.º 2 period (counted
from the demarcation) is still running. If they are one period counted from the attribution, there
is no conflict. -/
theorem payment_triggers_conflict (gap d : Nat) (h1 : 8 < d) (h2 : d ≤ 8 + gap) :
    art18Lapsed d false = true ∧ art19PaymentOverdue (d - gap) false = false := by
  simp [art18Lapsed, art19PaymentOverdue]; omega

/-- Source: Regulamento 70/2023 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The concession deliberation lapses if the interested parties fail to appear for choice and demarcation. -/
def deliberationLapsesForAbsence (appeared : Bool) : Bool := !appeared

/-- Source: Regulamento 70/2023 [decreto] art. 19 n.º 3-4 (vigor 1900-01-01). Inumação before the request, with the fee deposited in advance: the request is due within 8 days after the inumação, else the deposit is lost and the grave falls under the temporary regime. -/
structure AdvanceOutcome where
  depositForfeited : Bool
  temporaryRegime : Bool
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 19 n.º 3-4 (vigor 1900-01-01). Outcome of the advance inumação given the day the request was filed (none = not filed). -/
def advanceInumacao (requestDay : Option Nat) : AdvanceOutcome :=
  match requestDay with
  | some d => if d ≤ 8 then ⟨false, false⟩ else ⟨true, true⟩
  | none => ⟨true, true⟩

/-! ## Art. 20-21 — alvará and construction -/

/-- Source: Regulamento 70/2023 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Alvará issued within 30 days after the art. 19 formalities. -/
def alvaraLate (daysSinceFormalities : Nat) (issued : Bool) : Bool :=
  !issued && 30 < daysSinceFormalities

inductive Works | jazigo | revestimentoPerpetua
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Construction period in months from the construction alvará: 24 for jazigos, 12 for lining perpetual graves. -/
def worksMonths : Works → Nat
  | .jazigo => 24
  | .revestimentoPerpetua => 12

/-- Source: Regulamento 70/2023 [decreto] art. 21 n.º 1-3 (vigor 1900-01-01). Concession lapses (fees lost, materials to the Junta) if works are unfinished after the period plus any extension granted by the President. -/
def concessionLapsesForWorks (w : Works) (monthsElapsed extensionMonths : Nat) (finished : Bool) : Bool :=
  !finished && worksMonths w + extensionMonths < monthsElapsed

/-! ## Art. 27, 29 — dimensions (mm) -/

structure Grave where
  length : Nat
  width : Nat
  depth : Nat
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Minimum grave dimensions: adults 2 × 0,65 × 1,15 m; children 1 × 0,55 × 1 m. -/
def minGrave (adult : Bool) : Grave :=
  if adult then ⟨2000, 650, 1150⟩ else ⟨1000, 550, 1000⟩

/-- Source: Regulamento 70/2023 [decreto] art. 27 n.º 1 and n.º 3 (vigor 1900-01-01). Grave compliant: minimum dimensions, gaps ≥ 0,40 m, access ≥ 0,60 m. -/
def graveCompliant (adult : Bool) (g : Grave) (gap access : Nat) : Bool :=
  let m := minGrave adult
  m.length ≤ g.length && m.width ≤ g.width && m.depth ≤ g.depth && 400 ≤ gap && 600 ≤ access

theorem adult_grave_meets_child_minimum (g : Grave) (gap acc : Nat) :
    graveCompliant true g gap acc = true → graveCompliant false g gap acc = true := by
  simp [graveCompliant, minGrave]; omega

/-- Source: Regulamento 70/2023 [decreto] art. 29 n.º 1-2 and n.º 4 (vigor 1900-01-01). Jazigo cells ≥ 2 × 0,75 × 0,55 m, at most 5 stacked above ground; capela at least 1,50 m front and 2,30 m deep. -/
def jazigoCompliant (cellLen cellWidth cellHeight cellsAbove : Nat) (capela : Bool) (front deep : Nat) : Bool :=
  2000 ≤ cellLen && 750 ≤ cellWidth && 550 ≤ cellHeight && cellsAbove ≤ 5 &&
    (!capela || (1500 ≤ front && 2300 ≤ deep))

/-! ## Art. 34, 36, 37 — abandonment and prescription -/

/-- Source: Regulamento 70/2023 [decreto] art. 34 n.º 1-2 (vigor 1900-01-01). Abandonment: concessionaires unknown / of unknown residence, no exercise for > 10 years since last inumação or works (unless interrupted), and no claim within 60 days of the editais. -/
def abandoned (unknownOrAbsent : Bool) (yearsInactive : Nat) (interrupted : Bool)
    (daysSinceEdital : Nat) (claimed : Bool) : Bool :=
  unknownOrAbsent && 10 < yearsInactive && !interrupted && 60 < daysSinceEdital && !claimed

/-- Source: Regulamento 70/2023 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Prescription may be declared after the 60 days of art. 34 (or after the judicial notification of art. 35) with no claim. -/
def prescriptionDeclarable (art34Abandoned art35NotifiedNoInterest claimed : Bool) : Bool :=
  (art34Abandoned || art35NotifiedNoInterest) && !claimed

/-- Source: Regulamento 70/2023 [decreto] art. 37 (vigor 1900-01-01). Remains removed from a prescribed grave go to the perpetual reserved place if unclaimed within 30 days of the declaration. -/
def remainsToReservedPlace (daysSinceDeclaration : Nat) (claimed : Bool) : Bool :=
  !claimed && 30 < daysSinceDeclaration

theorem ten_years_exact_not_enough (u i c : Bool) (d : Nat) : abandoned u 10 i d c = false := by
  simp [abandoned]

/-! ## Art. 40 — ceremonies -/

inductive Ceremony | armedForce | band | fieldMass | reportage
  deriving DecidableEq, Repr

/-- Source: Regulamento 70/2023 [decreto] art. 40 n.º 1-2 (vigor 1900-01-01). These need Junta authorisation, requested at least 24 h in advance save weighty reasons. -/
def requestTimely (_c : Ceremony) (hoursInAdvance : Nat) (weightyReasons : Bool) : Bool :=
  24 ≤ hoursInAdvance || weightyReasons

/-! ## Art. 42 — coimas -/

/-- Source: Regulamento 70/2023 [decreto] art. 42 n.º 2-3 (vigor 1900-01-01). Coima: 250 € for damaging graves (art. 38 f)), plus damages; 100 € for any other breach without a special penalty. -/
def coima (damagingGraves : Bool) : Cents :=
  if damagingGraves then 25000 else 10000

theorem damage_coima_higher : coima false < coima true := by decide

end Law.Acts.Regulamento_70_2023.P007
