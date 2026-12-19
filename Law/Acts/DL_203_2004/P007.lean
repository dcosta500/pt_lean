import Law.Common

/-!
# DL 203/2004 — Regime jurídico do internato médico, batch 007

## Articles formalized ([corpo])
4 (initial year of 12 months + specific training; five training blocks), 9 (10 % supplement for holders of
internship bodies), 12-A (preferential vacancies: 30 % cap, permanence obligation, 50 km / regional limit,
refund of the training grant), 13 (link to the ARS, duration of the fixed-term contract, suspension and
30-day / next-day resumption), 15 (start on 1 January, non-appearance sanctions with one-year bar, postponement,
presentation deadlines), 16 (40-hour week, ban on accumulation save teaching, part-time for PhD), 19 (change of
specialty area: two-year window after the ano comum, single acceptance; single second specialty).

## Triaged
29 (`superseded`): regulation within 180 days and the ano comum programme by 30 September 2004 — spent deadlines.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Art. 9 supplement kept exact with `Law.scaled`.
* Months are counted as calendar months (`addMonths`, day of month kept; no end-of-month normalisation).
* Art. 12-A n.º 10: "sendo descontados, proporcionalmente, os montantes correspondentes ao tempo prestado" read as
  refund = grant × (obligation − time served) / obligation, time in whole months, served time capped at the
  obligation. The statute does not state rounding: we floor to the cent. Non-completion of the internship for a
  reason imputable to the intern (other than failing the final evaluation) means no time served after
  conclusion, so the full grant is refunded.
* Art. 12-A n.º 7: the 50 km radius applies to the mainland; in an autonomous region the limit is the region's
  area (input). "Devidamente fundamentados" and the ministerial authorisation are Bool inputs.
* Art. 15 n.º 2 c): the one-year bar is counted from the 1 January start date that was missed.
* Art. 15 n.º 4 / art. 13 n.º 7: "no dia imediato ao da respectiva cessação" = cessation + 1 day; "até 30 dias
  após" = on or before end of service + 30 days.
* Art. 19 n.º 2: "durante o prazo de dois anos a contar da mesma data" = up to the second calendar anniversary of
  the conclusion of the ano comum, inclusive.
* Art. 16 n.º 2: the authorisation "nos termos da lei" and the kind of teaching post are Bool inputs; n.º 5 is
  discretionary ("pode ser concedido"), so eligibility is decided and the grant is an input.

## Notes (not findings)
* Art. 13 n.º 3 says "O vínculo previsto no número anterior", but n.º 2 is revoked; the link is the one in n.º 1.
  Drafting slip that changes nothing.
* Art. 13 n.º 7 (resume within 30 days after military/civic service) and art. 15 n.º 4 (present up to 30 days
  after end of military/civic service) agree: `military_deadlines_agree`.
* Art. 12-A n.º 4 counts repetitions in the permanence obligation, so each repeated month raises both the
  obligation and the refund exposure (`obligation_mono_repetitions`).

## Findings
None.

## Left out
Content of the training programmes (art. 4 n.º 3), ARS/ACSS planning criteria (art. 12-A n.º 2), the amount of the
grant (portaria, art. 12-A n.º 8), the compensation between ARS (n.º 9), the Estatutos of the Armed Forces / GNR
(art. 13 n.º 6), the annual despacho (art. 13 n.º 8), art. 61 of DL 73/90 (art. 9: treated as a Bool input).
-/

namespace Law.Acts.DL_203_2004.P007

open Law

/-- Add `k` calendar months, keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := (t.m - 1) + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-! ## Art. 4 — structure of the internship -/

/-- Source: DL 203/2004 [corpo] art. 4 n.º 2 (vigor 2007-03-14). Duration of the ano comum, in months. -/
def anoComumMonths : Nat := 12

/-- Source: DL 203/2004 [corpo] art. 4 n.º 3 (vigor 2007-03-14). The five training blocks of the ano comum. -/
inductive Bloco
  | medicinaInterna | pediatriaGeral | obstetricia | cirurgiaGeral | cuidadosPrimarios
  deriving DecidableEq, Repr

/-- Source: DL 203/2004 [corpo] art. 4 n.º 1 (vigor 2007-03-14). The two successive periods of the internship. -/
inductive Periodo
  | formacaoInicial | formacaoEspecifica
  deriving DecidableEq, Repr

/-- Source: DL 203/2004 [corpo] art. 4 n.º 1 (vigor 2007-03-14). Which period a date falls in, given the start of
the ano comum (no interruptions): the first 12 months are the ano comum, then specific training. -/
def periodoAt (start t : Date) : Periodo :=
  if t < addMonths start anoComumMonths then .formacaoInicial else .formacaoEspecifica

/-- Source: DL 203/2004 [corpo] art. 15 n.º 1 (vigor 2009-02-14). The internship starts on 1 January of the year. -/
def internshipStart (y : Nat) : Date := ⟨y, 1, 1⟩

/-- Arts. 4 + 15: without postponement, specific training begins exactly on 1 January of the following year. -/
theorem specific_starts_next_jan1 (y : Nat) :
    addMonths (internshipStart y) anoComumMonths = internshipStart (y + 1) := by
  simp [addMonths, internshipStart, anoComumMonths]

/-! ## Art. 9 — supplement for holders of internship bodies -/

/-- Source: DL 203/2004 [corpo] art. 9 (vigor 1900-01-01). Supplement rate: 10 %. -/
def supplementRate : Rate := 10000

/-- Source: DL 203/2004 [corpo] art. 9 (vigor 1900-01-01). Supplement (exact, 10⁻⁵ cent) for a holder of an internship
body not covered by art. 61 of DL 73/90, computed on the full-time remuneration of their category and step. -/
def supplement (coveredByArt61 : Bool) (fullTimeRemuneration : Cents) : Int :=
  if coveredByArt61 then 0 else scaled fullTimeRemuneration supplementRate

/-! ## Art. 12-A — preferential vacancies -/

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 1 (vigor 2009-08-09). Preferential vacancies may not exceed 30 % of
the annual total (checked exactly: 100·pref ≤ 30·total). -/
def prefCapOk (preferential total : Nat) : Bool := 100 * preferential ≤ 30 * total

/-- The cap allows at most ⌊30 % · total⌋ preferential vacancies; e.g. 10 vacancies admit 3, 9 admit only 2. -/
theorem prefCap_floor (p t : Nat) : prefCapOk p t = true ↔ p ≤ 30 * t / 100 := by
  simp [prefCapOk]; omega

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 4 (vigor 2009-08-09). Permanence obligation (months): equal to the
specialised training programme, including repetitions. -/
def obligationMonths (programmeMonths repetitionMonths : Nat) : Nat := programmeMonths + repetitionMonths

theorem obligation_mono_repetitions (p r r' : Nat) (h : r ≤ r') :
    obligationMonths p r ≤ obligationMonths p r' := by
  unfold obligationMonths; omega

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 7 (vigor 2009-08-09). Whether the obligation may be served in a different
public establishment: justified ARS proposal + ministerial (or regional) authorisation, same health region unless
ARS/regions agree otherwise, and within 50 km (mainland) or within the autonomous region. -/
def alternativePlacementOk (justifiedProposal authorised sameRegion interRegionAgreement inAutonomousRegion
    withinRegionArea : Bool) (distanceKm : Nat) : Bool :=
  justifiedProposal && authorised && (sameRegion || interRegionAgreement) &&
    (if inAutonomousRegion then withinRegionArea else decide (distanceKm ≤ 50))

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 10 (vigor 2009-08-09). Whether the grant must be refunded: breach of the
permanence obligation, or non-completion imputable to the intern other than failing the final evaluation. -/
def refundDue (breachedPermanence notCompletedImputable failedFinalEvaluation : Bool) : Bool :=
  breachedPermanence || (notCompletedImputable && !failedFinalEvaluation)

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 10 (vigor 2009-08-09). Amount to refund: the grant received, less the
proportional share for months served after conclusion in the establishment of need (floored to the cent). -/
def refundAmount (received : Cents) (obligation served : Nat) : Cents :=
  if obligation = 0 then 0
  else received * ((obligation - min served obligation : Nat) : Int) / (obligation : Int)

theorem refund_full_when_nothing_served (g : Cents) (o : Nat) (ho : 0 < o) :
    refundAmount g o 0 = g := by
  unfold refundAmount
  have : o ≠ 0 := by omega
  simp [this]

theorem refund_zero_when_served (g : Cents) (o s : Nat) (hs : o ≤ s) :
    refundAmount g o s = 0 := by
  unfold refundAmount
  split
  · rfl
  · have : min s o = o := Nat.min_eq_right hs
    simp [this]

/-- The refund never exceeds the grant received (non-negative grant). -/
theorem refund_le_received (g : Cents) (hg : 0 ≤ g) (o s : Nat) : refundAmount g o s ≤ g := by
  unfold refundAmount
  split
  · exact hg
  · rename_i ho
    have hopos : (0 : Int) < (o : Int) := by omega
    have hk : ((o - min s o : Nat) : Int) ≤ (o : Int) := by omega
    have : g * ((o - min s o : Nat) : Int) ≤ g * (o : Int) := Int.mul_le_mul_of_nonneg_left hk hg
    have h2 : g * ((o - min s o : Nat) : Int) / (o : Int) ≤ g * (o : Int) / (o : Int) :=
      Int.ediv_le_ediv hopos this
    rwa [Int.mul_ediv_cancel g (by omega)] at h2

/-- Source: DL 203/2004 [corpo] art. 12-A n.º 12 (vigor 2009-08-09). A preferential vacancy can never become a normal
one: the only admissible conversion is the identity. -/
def conversionAllowed (fromPreferential toPreferential : Bool) : Bool :=
  !fromPreferential || toPreferential

/-! ## Art. 13 — link, contract duration, suspension -/

/-- Source: DL 203/2004 [corpo] art. 13 n.º 3 (vigor 2009-02-14). Form of the link: a prior open-ended public
employment relationship gives a comissão de serviço, otherwise a fixed-term (termo resolutivo incerto) contract. -/
inductive Vinculo | contratoTermoIncerto | comissaoServico
  deriving DecidableEq, Repr

def vinculoFor (priorOpenEndedPublicEmployment : Bool) : Vinculo :=
  if priorOpenEndedPublicEmployment then .comissaoServico else .contratoTermoIncerto

/-- Source: DL 203/2004 [corpo] art. 13 n.º 4 (vigor 2009-02-14). The contract / comissão lasts until the end of the
programme (incl. repetitions and interruptions); for a preferential vacancy it continues until the open-ended
contract is actually signed (also art. 12-A n.º 6). Returns whether the link is still in force. -/
def linkInForce (programmeEndReached preferential openEndedSigned : Bool) : Bool :=
  if preferential then !openEndedSigned else !programmeEndReached

/-- Source: DL 203/2004 [corpo] art. 13 n.º 7 (vigor 2009-02-14). Cause of a suspension of the internship count. -/
inductive Suspensao | servicoMilitarOuCivico | interrupcaoArt17
  deriving DecidableEq, Repr

/-- Source: DL 203/2004 [corpo] art. 13 n.º 7 (vigor 2009-02-14). Last day to resume: 30 days after military/civic
service ends; the day after the end of an interruption granted under art. 17 n.º 2. -/
def resumeDeadline (cause : Suspensao) (endDate : Date) : Date :=
  match cause with
  | .servicoMilitarOuCivico => endDate.addDays 30
  | .interrupcaoArt17 => endDate.addDays 1

/-! ## Art. 15 — placement, non-appearance, postponement -/

/-- Source: DL 203/2004 [corpo] art. 15 n.º 2 (vigor 2009-02-14). Consequences of not appearing on 1 January:
placement annulled, the contract held elsewhere for the internship ends, and a one-year bar on application. -/
structure NonAppearance where
  placementAnnulled : Bool
  otherContractCeases : Bool
  barUntil : Date
  deriving Repr

def nonAppearance (y : Nat) (appeared : Bool) : Option NonAppearance :=
  if appeared then none else some ⟨true, true, internshipStart (y + 1)⟩

/-- Source: DL 203/2004 [corpo] art. 15 n.º 2 c) (vigor 2009-02-14). Barred from the admission competition or from
placement in specific training on date `t` after missing the start of year `y`. -/
def barred (y : Nat) (appeared : Bool) (t : Date) : Bool :=
  !appeared && decide (t < internshipStart (y + 1))

/-- Source: DL 203/2004 [corpo] art. 15 n.º 3 (vigor 2009-02-14). Grounds for which ACSS may authorise postponement
(if duly and timely justified; the authorisation itself is discretionary). -/
inductive Impedimento | doenca | parentalidade | servicoMilitarOuCivico | forcaMaior
  deriving DecidableEq, Repr

def postponementEligible (_g : Impedimento) (dulyAndTimelyJustified : Bool) : Bool := dulyAndTimelyJustified

/-- Source: DL 203/2004 [corpo] art. 15 n.º 4 (vigor 2009-02-14). Last day to present after a postponement: the day
after the impediment ends; up to 30 days after military or civic service ends. -/
def presentationDeadline (g : Impedimento) (cessation : Date) : Date :=
  match g with
  | .servicoMilitarOuCivico => cessation.addDays 30
  | _ => cessation.addDays 1

/-- Arts. 13 n.º 7 and 15 n.º 4 give the same 30-day period after military/civic service. -/
theorem military_deadlines_agree (d : Date) :
    resumeDeadline .servicoMilitarOuCivico d = presentationDeadline .servicoMilitarOuCivico d := rfl

/-! ## Art. 16 — working time -/

/-- Source: DL 203/2004 [corpo] art. 16 n.º 1 (vigor 2009-02-14). Weekly hours of interns. -/
def weeklyHours : Nat := 40

/-- Source: DL 203/2004 [corpo] art. 16 n.º 2 (vigor 2009-02-14). Accumulation of another public function is barred
unless it is a teaching post (DL 312/84, or a school/institute giving health training) and authorised. -/
def accumulationAllowed (isTeachingPost authorised : Bool) : Bool := isTeachingPost && authorised

/-- Source: DL 203/2004 [corpo] art. 16 n.º 5 (vigor 2009-02-14). Part-time is open only to interns admitted to a
doctoral programme in medical research, and is granted at discretion. -/
def partTime (admittedToMedicalPhD granted : Bool) : Bool := admittedToMedicalPhD && granted

/-! ## Art. 19 — change of specialty area -/

/-- Source: DL 203/2004 [corpo] art. 19 n.º 2 (vigor 2009-02-14). An intern may sit a new seriation test to change
area only after concluding the ano comum and up to two years from that date. -/
def changeWindowOpen (anoComumEnd t : Date) : Bool :=
  decide (anoComumEnd ≤ t) && decide (t ≤ ⟨anoComumEnd.y + 2, anoComumEnd.m, anoComumEnd.d⟩)

/-- Source: DL 203/2004 [corpo] art. 19 n.º 4 (vigor 2009-02-14). Acceptance of a new vacancy (different establishment
or area) is allowed only once. -/
def mayAcceptNewVacancy (previousChangeAcceptances : Nat) : Bool := previousChangeAcceptances == 0

/-- Source: DL 203/2004 [corpo] art. 19 n.º 6 (vigor 2009-02-14). After concluding the internship in one area, the
doctor may apply (new seriation test) to a second area; n.º 7: accepting a second area exhausts this. -/
def maySeekSecondArea (internshipConcluded acceptedSecondArea : Bool) : Bool :=
  internshipConcluded && !acceptedSecondArea

/-- With the internship starting on 1 January (art. 15) and the ano comum lasting 12 months (art. 4), the window for
changing area runs from 1 January of year y+1 to 1 January of year y+3. -/
theorem change_window_dates (y : Nat) (t : Date) :
    changeWindowOpen (addMonths (internshipStart y) anoComumMonths) t =
      (decide (internshipStart (y + 1) ≤ t) && decide (t ≤ internshipStart (y + 3))) := by
  simp [changeWindowOpen, addMonths, internshipStart, anoComumMonths]

end Law.Acts.DL_203_2004.P007
