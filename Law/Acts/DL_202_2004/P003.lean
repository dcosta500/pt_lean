import Law.Common
import Law.Prazos.Counting

/-!
# DL 202/2004 (caça): conselhos cinegéticos municipais, territorial limit, exclusion from ZCM, information

## Articles formalized
158 (only the 15-day opinion of alínea d)), 160 (limit on the area of hunting zones), 167 n.º 1 (time limit to ask
for the exclusion of land from a ZCM), 168 n.º 2 (court clerks must send certified final decisions within 15 days).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); a period of n days is nominal: its last day is trigger plus n, the trigger not
  counted. The transfer of an end falling on a closed day is not applied.
* Art. 158 d): the text does not say what starts the 15 days; the start (the day the opinion is requested) is an input.
  "findo o qual pode o procedimento prosseguir" is read as: strictly after the last day. The opinion of alínea e) has no
  deadline and alíneas a), b), c) and f) are tasks without decidable condition, so they are not encoded.
* Art. 160 n.º 1: the "período de cinco anos após a entrada em vigor da Lei n.º 173/99" is an input (`inPeriod`), as
  its dates are not in this text. The limit is 50 % of the municipality's area unless a despacho (n.º 2) sets another
  percentage; that despacho must follow the hearing of the councils (`councilsHeard`). The exception for
  "situações existentes" is read as exempting the areas of zones existing at the date of entry into force of the
  decree-law: the exempt area is an input subtracted from the counted area. The "designadamente" grounds of n.º 3 are
  not exhaustive and not decidable, so they are not encoded.
* Art. 167 n.º 1: "um ano sobre a data de publicação" is read as ending on the anniversary (`addMonths 12`),
  inclusive. N.º 2 applies a different (older) rule to ZCM created under DL 227-B/2000, whose text is not in this
  batch: the request is then not judged by n.º 1 (`OldRegime`).
* Art. 168 n.º 2: the 15 days run from the trânsito em julgado; a certificate sent on the 15th day is on time.

## Findings
None.

## Left out
Art. 158 a) to c), e), f); art. 160 n.º 3 grounds; art. 167 n.º 2 content; art. 168 n.º 1, 3 and 4 (reference or
organisational).
-/

namespace Law.Acts.DL_202_2004.P003

open Law Law.Prazos

/-! ### Artigo 158.º d) -/

/-- The matters on which the municipal hunting council gives an opinion within 15 days (alínea d)). -/
inductive OpinionMatter
  | concessionZCAorZCT
  | creationOrTransferZCNorZCM
  | annexationOfRusticLandToHuntingZone
  | transferOfManagementOfNonOrderedLand
  | renewalOfTransferOfManagementOfNonOrderedLand
  deriving DecidableEq, Repr

/-- Number of days to give the opinion. -/
def opinionDays : Nat := 15

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). Last day of the 15-day period for the opinion. -/
def opinionDeadline (requested : Nat) : Nat := requested + opinionDays

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). The procedure may proceed and be decided
without the opinion once the 15 days are over and no opinion has been issued. -/
def mayProceedWithoutOpinion (_m : OpinionMatter) (requested today : Nat) (opinionIssued : Bool) : Bool :=
  !opinionIssued && opinionDeadline requested < today

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). The opinion is on time when given on or
before the last day. -/
def opinionOnTime (requested given : Nat) : Bool := given ≤ opinionDeadline requested

theorem proceed_cliff (m : OpinionMatter) (r : Nat) :
    mayProceedWithoutOpinion m r (r + 15) false = false ∧ mayProceedWithoutOpinion m r (r + 16) false = true := by
  simp [mayProceedWithoutOpinion, opinionDeadline, opinionDays]

/-- An opinion that arrives late still has no bearing once the procedure may proceed: the two tests are
complementary on the day the opinion would arrive. -/
theorem late_iff_may_proceed (m : OpinionMatter) (r d : Nat) :
    opinionOnTime r d = false ↔ mayProceedWithoutOpinion m r d false = true := by
  simp [opinionOnTime, mayProceedWithoutOpinion]

/-! ### Artigo 160.º -/

/-- Source: DL 202/2004 [decreto] art. 160 n.º 1 e 2 (vigor 1900-01-01). The percentage limit: 50 % unless a despacho
of the Minister, after hearing the councils, has set another. -/
def areaLimitPercent (despacho : Option Nat) (councilsHeard : Bool) : Nat :=
  match despacho with
  | some p => if councilsHeard then p else 50
  | none => 50

/-- Source: DL 202/2004 [decreto] art. 160 n.º 1 (vigor 1900-01-01). The area of non-national, non-municipal
hunting zones in a municipality respects the limit: during the five-year period, the counted area (excluding areas of
situations existing at the entry into force of the decree-law) is at most the percentage of the municipality's area.
Outside the period the article imposes no limit. -/
def areaWithinLimit (inPeriod : Bool) (zonesArea existingExempt municipalityArea pct : Nat) : Bool :=
  !inPeriod || 100 * (zonesArea - existingExempt) ≤ pct * municipalityArea

theorem no_limit_outside_period (z e m p : Nat) : areaWithinLimit false z e m p = true := by
  simp [areaWithinLimit]

/-- A despacho without the hearing of the councils does not change the limit. -/
theorem despacho_needs_hearing (p : Nat) : areaLimitPercent (some p) false = 50 := rfl

/-- A higher percentage never makes a compliant area non-compliant. -/
theorem limit_mono (ip : Bool) (z e m p q : Nat) (h : p ≤ q) :
    areaWithinLimit ip z e m p = true → areaWithinLimit ip z e m q = true := by
  simp only [areaWithinLimit, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq]
  intro hp
  rcases hp with hp | hp
  · exact Or.inl hp
  · exact Or.inr (Nat.le_trans hp (Nat.mul_le_mul_right _ h))

/-! ### Artigo 167.º n.º 1 -/

/-- The regime governing a ZCM exclusion request. -/
inductive ZcmRegime
  | currentDecree
  | oldRegimeDL227B2000
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 167 n.º 1 (vigor 2011-01-10). Last day to request the exclusion of the land of
art. 28 n.º 1: one year after the publication of the despacho of creation or renewal. -/
def exclusionDeadline (publication : Date) : Date := addMonths publication 12

/-- Source: DL 202/2004 [decreto] art. 167 n.º 1 e 2 (vigor 2011-01-10). The request is within time under n.º 1;
for ZCM created under DL 227-B/2000 n.º 1 does not apply (n.º 2) and this function returns `none`. -/
def exclusionRequestInTime (r : ZcmRegime) (publication request : Date) : Option Bool :=
  match r with
  | .currentDecree => some (decide (request ≤ exclusionDeadline publication))
  | .oldRegimeDL227B2000 => none

theorem old_regime_not_judged (p q : Date) : exclusionRequestInTime .oldRegimeDL227B2000 p q = none := rfl

theorem exclusion_cliff :
    exclusionRequestInTime .currentDecree ⟨2020, 3, 10⟩ ⟨2021, 3, 10⟩ = some true ∧
    exclusionRequestInTime .currentDecree ⟨2020, 3, 10⟩ ⟨2021, 3, 11⟩ = some false := by decide

/-! ### Artigo 168.º n.º 2 -/

/-- Source: DL 202/2004 [decreto] art. 168 n.º 2 (vigor 2018-04-12). Last day for the court clerk's office to send to
the DGRF the certificate of the final decision, 15 days after it became res judicata. -/
def certificateDeadline (transitInJulgado : Nat) : Nat := transitInJulgado + 15

/-- Source: DL 202/2004 [decreto] art. 168 n.º 2 (vigor 2018-04-12). The certificate was sent on time. -/
def certificateOnTime (transitInJulgado sent : Nat) : Bool := sent ≤ certificateDeadline transitInJulgado

theorem certificate_cliff (t : Nat) :
    certificateOnTime t (t + 15) = true ∧ certificateOnTime t (t + 16) = false := by
  simp [certificateOnTime, certificateDeadline]

end Law.Acts.DL_202_2004.P003
