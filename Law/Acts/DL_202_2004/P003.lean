import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 202/2004 (caça): conselhos cinegéticos municipais, territorial limit, exclusion from ZCM, information

## Articles formalized
158 (only the 15-day opinion of alínea d)), 160 (limit on the area of hunting zones), 167 n.º 1 (time limit to ask
for the exclusion of land from a ZCM), 168 n.º 2 (court clerks must send certified final decisions within 15 days).

## Modelling choices and readings
* Counting: the act has no rule of its own. Art. 158 d) is a period of an administrative procedure
  and runs in working days (DL 4/2015 [anexo] art. 87 b), c), f)); the other reading counts
  consecutive days (Código Civil art. 279).
* Art. 158 d): the text does not say what starts the 15 days; the start (the day the opinion is
  requested) is an input. "findo o qual pode o procedimento prosseguir" is read as: strictly after
  the last day, and an opinion given after it no longer stops the procedure. The opinion of alínea
  e) has no deadline and alíneas a), b), c) and f) are tasks without decidable condition, so they
  are not encoded.
* Art. 160 n.º 1: the "período de cinco anos após a entrada em vigor da Lei n.º 173/99" is an
  input (`inPeriod`), as its dates are not in this text: that law was to enter into force one year
  after its publication (Lei 173/1999 art. 53), so the five years ended in September 2005. The
  limit is 50 % of the municipality's area unless a despacho (n.º 2) sets another percentage; that
  despacho must follow the hearing of the councils (`councilsHeard`). The exception for "situações
  existentes" is read as exempting the areas of zones existing at the date of entry into force of
  the decree-law: the exempt area is an input subtracted from the counted area. The
  "designadamente" grounds of n.º 3 are not exhaustive and not decidable, so they are not encoded.
* Art. 167 n.º 1: the "prazo de um ano" is counted by the calendar (`addMonths 12`). It is a request
  to the Administration, so an end on a Saturday, Sunday or holiday passes to the next working day
  (DL 4/2015 [anexo] art. 87 f)). N.º 2 applies a different (older) rule to ZCM created under DL
  227-B/2000, whose text is not in this batch: the request is then not judged by n.º 1
  (`oldRegimeDL227B2000`).
* Art. 168 n.º 2: the 15 consecutive days run from the trânsito em julgado, and an end on a Sunday
  or holiday passes (Código Civil arts. 279 e) and 296). They are counted to the letter; read as
  two weeks (art. 279 d)), they end one day earlier, before the end passes: from Saturday, 16 May
  2026, the two weeks end on Saturday, 30 May, and the 15 days on Monday, 1 June. The case is over
  and the certificate informs the DGRF; the other reading takes it as an act of the court case,
  under the Código de Processo Civil, with the judicial holidays.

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

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). Last of the 15 working
days for the opinion asked on `pedido`. -/
def opinionDeadline (pedido : Date) : Date := fimDiasUteis pedido 15

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). On the day `hoje` the
procedure may proceed and be decided without the opinion: the 15 days are over and none was given in
them. `parecer` = the day of the opinion, if any. -/
def mayProceedWithoutOpinion (_m : OpinionMatter) (pedido : Date) (parecer : Option Date)
    (hoje : Date) : Bool :=
  emFalta (opinionDeadline pedido) hoje parecer

/-- Source: DL 202/2004 [decreto] art. 158 alínea d) (vigor 1900-01-01). The opinion is on time when
given on or before the last day. -/
def opinionOnTime (pedido dado : Date) : Bool := decide (dado ≤ opinionDeadline pedido)

/-- Opinion asked on Monday, 2-3-2026: the last day is 23-3. One given on 11-4 changes nothing. -/
theorem proceed_cliff (materia : OpinionMatter) :
    mayProceedWithoutOpinion materia ⟨2026, 3, 2⟩ none ⟨2026, 3, 23⟩ = false ∧
    mayProceedWithoutOpinion materia ⟨2026, 3, 2⟩ none ⟨2026, 3, 24⟩ = true ∧
    mayProceedWithoutOpinion materia ⟨2026, 3, 2⟩ (some ⟨2026, 4, 11⟩) ⟨2026, 4, 13⟩ = true := by
  cases materia <;> decide +kernel

/-- An opinion that arrives late has no bearing: after the last day, the procedure may proceed
iff the opinion was not on time. -/
theorem late_iff_may_proceed (materia : OpinionMatter) (pedido dado hoje : Date)
    (h : opinionDeadline pedido < hoje) :
    opinionOnTime pedido dado = false ↔
      mayProceedWithoutOpinion materia pedido (some dado) hoje = true := by
  simp [opinionOnTime, mayProceedWithoutOpinion, emFalta, h]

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

/-- Source: DL 202/2004 [decreto] art. 167 n.º 1 (vigor 2011-01-10). Last day to request the
exclusion of the land of art. 28 n.º 1: one year after the publication of the despacho of creation
or renewal, passed from a Saturday, Sunday or holiday to the next working day. -/
def exclusionDeadline (publication : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths publication 12).toDays)

/-- Source: DL 202/2004 [decreto] art. 167 n.º 1 e 2 (vigor 2011-01-10). The request is within time under n.º 1;
for ZCM created under DL 227-B/2000 n.º 1 does not apply (n.º 2) and this function returns `none`. -/
def exclusionRequestInTime (r : ZcmRegime) (publication request : Date) : Option Bool :=
  match r with
  | .currentDecree => some (decide (request ≤ exclusionDeadline publication))
  | .oldRegimeDL227B2000 => none

theorem old_regime_not_judged (p q : Date) : exclusionRequestInTime .oldRegimeDL227B2000 p q = none := rfl

theorem exclusion_cliff :
    exclusionRequestInTime .currentDecree ⟨2020, 3, 10⟩ ⟨2021, 3, 10⟩ = some true ∧
    exclusionRequestInTime .currentDecree ⟨2020, 3, 10⟩ ⟨2021, 3, 11⟩ = some false := by
  decide +kernel

/-- Published on 10-5-2025: the year ends on Sunday, 10-5-2026, and the request may come on the
11th. -/
example : exclusionDeadline ⟨2025, 5, 10⟩ = ⟨2026, 5, 11⟩ := by decide +kernel

/-! ### Artigo 168.º n.º 2 -/

/-- Source: DL 202/2004 [decreto] art. 168 n.º 2 (vigor 2018-04-12). Last day for the court clerk's
office to send to the DGRF the certificate of the final decision: 15 days after it became res
judicata (`transito`). -/
def certificateDeadline (transito : Date) : Date := passaFim (transito.addDays 15)

/-- Source: DL 202/2004 [decreto] art. 168 n.º 2 (vigor 2018-04-12). The certificate was sent on
time. -/
def certificateOnTime (transito envio : Date) : Bool :=
  decide (envio ≤ certificateDeadline transito)

/-- Res judicata on 16-5-2026: the 15 days end on Sunday, 31-5, and pass to 1-6. -/
theorem certificate_cliff :
    certificateOnTime ⟨2026, 5, 16⟩ ⟨2026, 6, 1⟩ = true ∧
    certificateOnTime ⟨2026, 5, 16⟩ ⟨2026, 6, 2⟩ = false := by
  decide +kernel

end Law.Acts.DL_202_2004.P003
