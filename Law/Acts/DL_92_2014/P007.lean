import Law.Common
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 92/2014 (private vocational schools) — batch 007

## Formalized
Articles formalized (context `corpo`): 13, 16, 20, 25, 36, 38, 57, 67. Nothing triaged
(`results/triage/DL_92_2014_007.jsonl` is empty).

## Modelling choices and readings
* Art. 13 n.º 2, art. 16 n.º 4, art. 20 n.º 3 and art. 36 n.º 3 are modelled on a count of elapsed
  days supplied by the caller. The act has no counting rule; a decision period of the
  Administration is counted in working days (Código do Procedimento Administrativo, art. 87.º c)),
  and the caller counts them. "No prazo de N dias ... decorrido o prazo" is read as: the silence
  effect arises once more than N days have elapsed without a decision; a decision on day N is in
  time. The count of art. 20 n.º 3 (calendar days) does not say on which day the 90th falls, so
  its end is not passed from a Sunday or holiday here.
* Art. 13: silence on a request to change the school's name is a tacit refusal; art. 16 n.º 4: silence on a request
  for authorization to operate is a tacit approval (90 days, or 120 days for "escolas profissionais de referência
  empresarial" under art. 36 n.º 3). `silence_opposite_effects` shows the two regimes side by side.
* Art. 16 n.º 2: the request must be filed by 28 February for the following school year; art. 67
  n.º 2 opens an extra 30-day window after entry into force for school year 2014-2015. The act has
  no counting rule, and the request is made to the Administration: the 30 days are working days
  (Código do Procedimento Administrativo of 1991, art. 72.º, the same as art. 87.º of that of
  2015; `Law.Prazos.cpaEnd`). Other reading: calendar days, which end on 23 July 2014. The fixed
  date passes from a Sunday or holiday to the next working day (Código Civil art. 279 e),
  `Law.Prazos.passaFim`). Other reading: also from a Saturday, when the service is closed. The
  other readings are not encoded.
* Entry into force (art. 70, read from the DB: "1.º dia útil seguinte ao da sua publicação";
  publication 2014-06-20 per the DB header) is a parameter; in `Law.Prazos.calendario` that day is
  2014-06-23. The calendar has the national holidays; the municipal ones are not in it.
* Art. 25 n.º 4: "habilitações académicas de nível superior e qualificações profissionais adequadas ou, em
  substituição destas últimas, experiência pedagógica de, pelo menos, três anos" is read as
  higher education ∧ (adequate qualifications ∨ experience ≥ 3 years). "Adequadas" is a `Bool` input.
* Art. 38 n.º 2: the in-company share is measured against the technological component's total hours (FCT excluded),
  in exact integer arithmetic (2 × company ≥ total). N.º 3: all FCT hours must be in company/socio-professional
  context.
* Art. 57 n.º 2: "valor correspondente à parte por ele investido" is taken as an input (the State's share value);
  "mais de 20 anos" is strict: alienation date after the 20th anniversary of the grant date.

## Findings
None.

## Notes (not findings)
* Art. 57 n.º 2: the 20-year exception is worded on "o momento de atribuição do apoio ... e o de alienação"; in the
  case of extinction of the school's activity there is no alienation date, so read literally the time exception
  does not apply to extinction (only the reinvestment exception does). Encoded literally (`art57_extinction_no_time_exception`).
* Art. 20 n.º 3 sets a 90-day deadline only for heirs and legatees; transfers inter vivos have no deadline.
* Art. 67 n.º 2: with the 90-day tacit approval of art. 16 n.º 4, a request filed at the end of the 30-day window
  in mid-2014 could be decided well into the 2014-2015 school year; a practical consequence of a spent transitional
  rule, not an inconsistency.

## Left out
* Art. 67 n.º 1 (old regulations stay in force where not contradicted) has nothing to compute.
* Art. 36 n.os 1 and 2 (requirements of art. 14 plus a judgment-based relevance test; ANQEP
  hearings), except the `Bool` inputs that the deadline of n.º 3 needs.
-/

namespace Law.Acts.DL_92_2014.P007

open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-! ## Art. 13 — change of name -/

/-- Status of a request after some days. -/
inductive Status where
  | pending
  | decidedGranted
  | decidedRefused
  | tacitlyGranted
  | tacitlyRefused
  deriving DecidableEq, Repr

/-- Source: DL 92/2014 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Deadline (days) for the authorization of a change of name. -/
def art13_deadline : Nat := 30

/-- Source: DL 92/2014 [corpo] art. 13 n.º 2-3 (vigor 1900-01-01). Name change: express decision if one was taken
within 30 days; after the deadline without decision the request is deemed refused. -/
def art13_status (daysElapsed : Nat) (decision : Option Bool) : Status :=
  match decision with
  | some true => .decidedGranted
  | some false => .decidedRefused
  | none => if daysElapsed > art13_deadline then .tacitlyRefused else .pending

/-! ## Art. 16 and 36 — authorization to operate -/

/-- Source: DL 92/2014 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Base deadline of 90 days.
Source: DL 92/2014 [corpo] art. 36 n.º 3 (vigor 1900-01-01). 120 days for schools of "referência empresarial". -/
def art16_deadline (referenciaEmpresarial : Bool) : Nat :=
  if referenciaEmpresarial then 120 else 90

/-- Source: DL 92/2014 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Authorization to operate: after the deadline,
counted from the regular filing, without a decision the request is deemed granted (and the applicant must then
notify DGEstE of the start date). -/
def art16_status (referenciaEmpresarial : Bool) (daysElapsed : Nat) (decision : Option Bool) : Status :=
  match decision with
  | some true => .decidedGranted
  | some false => .decidedRefused
  | none => if daysElapsed > art16_deadline referenciaEmpresarial then .tacitlyGranted else .pending

/-- Source: DL 92/2014 [corpo] art. 16 n.º 4 (vigor 1900-01-01). After a tacit approval the applicant must
communicate the start date to DGEstE. -/
def art16_mustNotifyStart (s : Status) : Bool := s == .tacitlyGranted

/-- Source: DL 92/2014 [corpo] art. 16 n.º 2 (vigor 1900-01-01). A request for the school year
`startYear`/`startYear+1` is in time iff filed by 28 February of `startYear`, or the next working
day if that is a Sunday or holiday.
Source: DL 92/2014 [corpo] art. 67 n.º 2 (vigor 1900-01-01). For 2014-2015, new private schools may
also file within 30 working days after the entry into force (`entry`).
Source: DL 442/1991 [anexo] art. 72 n.º 1 (vigor 2015-04-07). The count of working days. -/
def art16RequestInTime (entry : Date) (newSchool : Bool) (startYear : Nat) (filed : Date) :
    Bool :=
  decide (filed ≤ passaFim ⟨startYear, 2, 28⟩) ||
  (newSchool && startYear == 2014 &&
    decide (filed.toDays ≤ cpaEnd calendario false entry.toDays 30))

/-- Silence means refusal for a name change but approval for operation: from day 31 to day 90 the name
change is refused while the operation request is still pending, and after day 90 the two point in opposite directions. -/
theorem silence_opposite_effects (d : Nat) (h : d > 90) :
    art13_status d none = .tacitlyRefused ∧ art16_status false d none = .tacitlyGranted := by
  unfold art13_status art16_status art13_deadline art16_deadline
  simp
  omega

/-- The longer deadline of art. 36 n.º 3: between day 91 and day 120 an ordinary school is tacitly authorized,
a "referência empresarial" school is not. -/
theorem art36_gap (d : Nat) (h1 : 90 < d) (h2 : d ≤ 120) :
    art16_status false d none = .tacitlyGranted ∧ art16_status true d none = .pending := by
  unfold art16_status art16_deadline
  simp
  omega

/-- Days 1..30 are the only days in which a silent name-change request is still open. -/
theorem art13_pending_iff (d : Nat) : art13_status d none = .pending ↔ d ≤ 30 := by
  unfold art13_status art13_deadline
  by_cases h : d > 30 <;> simp [h] <;> omega

/-- Art. 67 n.º 2 only extends the deadline for new schools and only for 2014-2015. -/
theorem art67_only_2014 (entry filed : Date) (y : Nat) (hy : y ≠ 2014) (nw : Bool) :
    art16RequestInTime entry nw y filed = decide (filed ≤ passaFim ⟨y, 2, 28⟩) := by
  unfold art16RequestInTime
  have : (y == 2014) = false := by simp [hy]
  simp [this]

/-- With entry into force on 2014-06-23 (the first working day after the publication of Friday,
2014-06-20), a new school filing on 2014-08-04 is in time for 2014-2015, one filing on 2014-08-05
is not. -/
example : [21, 22, 23].map (fun d => calendario.biz (Date.toDays ⟨2014, 6, d⟩)) =
      [false, false, true] ∧
    art16RequestInTime ⟨2014, 6, 23⟩ true 2014 ⟨2014, 8, 4⟩ = true ∧
    art16RequestInTime ⟨2014, 6, 23⟩ true 2014 ⟨2014, 8, 5⟩ = false := by decide +kernel

/-- 28 February 2016 was a Sunday: the request of Monday the 29th is in time. -/
example : art16RequestInTime ⟨2014, 6, 23⟩ false 2016 ⟨2016, 2, 29⟩ = true ∧
    art16RequestInTime ⟨2014, 6, 23⟩ false 2016 ⟨2016, 3, 1⟩ = false := by decide +kernel

/-! ## Art. 20 — transfer of the authorization -/

/-- How the authorization is acquired. -/
inductive Transfer where
  | interVivos
  | mortisCausa (daysSinceDeath : Nat)

/-- Source: DL 92/2014 [corpo] art. 20 n.º 1-3 (vigor 1900-01-01). The transfer is valid when the acquirer, heir or
legatee meets the requirements and requests the authorization in their name from DGEstE; an heir or legatee must
request it within 90 days after the holder's death. -/
def art20_transferOk (meetsRequirements requested : Bool) : Transfer → Bool
  | .interVivos => meetsRequirements && requested
  | .mortisCausa d => meetsRequirements && requested && decide (d ≤ 90)

/-! ## Art. 25 — pedagogical direction -/

/-- Source: DL 92/2014 [corpo] art. 25 n.º 1-2 (vigor 1900-01-01). The body is collegial whenever the school also
operates in polos or delegações (otherwise the promoter may choose). -/
def art25_mustBeCollegial (hasPolosOrDelegacoes : Bool) : Bool := hasPolosOrDelegacoes

/-- Source: DL 92/2014 [corpo] art. 25 n.º 3-4 (vigor 1900-01-01). Eligibility of the pedagogical director or
president: no same office in another school; higher education; and adequate professional qualifications or, in
their place, at least three years of teaching experience. -/
def art25_directorEligible (sameOfficeElsewhere higherEducation adequateQualifications : Bool)
    (yearsTeachingExperience : Nat) : Bool :=
  !sameOfficeElsewhere && higherEducation && (adequateQualifications || decide (3 ≤ yearsTeachingExperience))

/-- Experience never substitutes the higher-education degree. -/
theorem art25_degree_required (s q : Bool) (y : Nat) :
    art25_directorEligible s false q y = false := by
  simp [art25_directorEligible]

/-! ## Art. 38 — dual training curriculum -/

/-- Source: DL 92/2014 [corpo] art. 38 n.º 2-3 (vigor 1900-01-01). At least 50 % of the technological component's
total hours (excluding FCT) in company / school-enterprise / socio-professional context, and all FCT hours in company
or socio-professional context. -/
def art38_ok (techTotalHours techInCompanyHours fctTotalHours fctInCompanyHours : Nat) : Bool :=
  decide (techTotalHours ≤ 2 * techInCompanyHours) && fctInCompanyHours == fctTotalHours

/-! ## Art. 57 — assets acquired with public support -/

/-- How the State-funded asset leaves the school. -/
inductive Exit where
  | alienation (date : Date)
  | extinction

/-- Source: DL 92/2014 [corpo] art. 57 n.º 2 (vigor 1900-01-01). "Mais de 20 anos" between the grant and the
alienation: the alienation date is after the 20th anniversary of the grant. -/
def art57_moreThan20Years (grant alienation : Date) : Bool :=
  decide (({ grant with y := grant.y + 20 } : Date) < alienation)

/-- Source: DL 92/2014 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Alienation needs prior authorization of the
education minister. -/
def art57_needsPriorAuthorization (acquiredWithPublicSupport : Bool) : Bool := acquiredWithPublicSupport

/-- Source: DL 92/2014 [corpo] art. 57 n.º 2 (vigor 1900-01-01). Amount reverting to the State: the value of the
State's share, unless it is proven to be reinvested with an identical purpose or, on alienation, more than 20 years
have passed since the grant. -/
def art57_reversion (stateShare : Cents) (grant : Date) (reinvestedSamePurpose : Bool) : Exit → Cents
  | .alienation a => if reinvestedSamePurpose || art57_moreThan20Years grant a then 0 else stateShare
  | .extinction => if reinvestedSamePurpose then 0 else stateShare

/-- On extinction, the age of the grant is irrelevant (note in header). -/
theorem art57_extinction_no_time_exception (s : Cents) (g1 g2 : Date) (r : Bool) :
    art57_reversion s g1 r .extinction = art57_reversion s g2 r .extinction := rfl

/-- The exact 20th anniversary is not yet "mais de 20 anos". -/
example : art57_moreThan20Years ⟨2004, 5, 10⟩ ⟨2024, 5, 10⟩ = false ∧
    art57_moreThan20Years ⟨2004, 5, 10⟩ ⟨2024, 5, 11⟩ = true := by decide

end Law.Acts.DL_92_2014.P007
