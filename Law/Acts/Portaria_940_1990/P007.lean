import Law.Common

/-!
# Portaria 940/1990 — Regulamento dos direitos de obtentor (plant variety rights), batch 007

The Portaria develops the plant-breeders' rights regime of Decreto-Lei n.º 213/90 (art. 1, read from the DB).

## Articles formalized (all, [corpo])
5 (D/H/S + novelty conditions, denomination and other requirements), 6 (term 15 / 20 years),
11 (priority claim: < 1 year, UPOV member, retroactive filing date, documents within 3 months, delivery-date cap,
fee), 14 (5-working-day analysis, 15–30-day period for missing elements, refusal without refund),
15 (two-month opposition window, formal content of an opposition, 30-day reply), 18 (one-month reply to the
examination report), 24 (transmission by contract or succession, one-month communication + fee),
26 (compulsory licence: conditions a–e incl. 3 years since grant, 2–4-year term, renewal, revocation).

## Modelling choices and readings
* "Distinta", "homogénea", "estável", denomination conformity, public interest, "injustificadamente",
  adequacy of means and guarantees are judgment calls: `Bool` inputs.
* Art. 5 n.º 1 d): a variety stays new unless it was first sold (with the breeder's consent) *more than* one year
  (Portugal) or six / four years (abroad, woody / herbaceous) before the filing date; the first consented sale in
  each territory is an input. We apply the consent qualifier to both territories (it sits between them in the text).
* Art. 11 n.º 2: with priority recognised, the filing date used for novelty is the foreign filing date
  (`effectiveFilingDate`). "há menos de um ano" is strict: a foreign filing exactly one year earlier gives no
  priority (`priority_exactly_one_year_refused`). Art. 11 n.º 6 (fee) has no stated sanction; we treat it as a
  condition of a properly filed claim, alongside the n.º 4 sanction (documents within three months).
* Art. 11 n.º 5: the end of the "prazo de prioridade" is read as foreign filing + 1 year, so the latest delivery
  date is that date + 4 years.
* Art. 6 states no starting point for the 15 / 20 years; the start date is an input.
* Months / years are calendar months with the day clamped to the end of the month (`addMonths`). Day periods
  without "úteis" (art. 14 n.º 3, art. 15 n.º 4) are calendar days. Working days (art. 14 n.º 1) = Monday–Friday
  minus a holiday predicate (input); the analysis is timely if fewer than 5 working days have fully elapsed
  between entry and the analysis day.
* Art. 15 n.º 2 "nos dois meses seguintes à data da publicação": publication < d ≤ publication + 2 months.
* Art. 18 n.º 2 and art. 24 n.º 2 give no explicit trigger date; the sending date / date of succession is an input.
  Neither article states the consequence of lateness; we only decide timeliness.
* Art. 26: the CENARVE "pode" grant: the conditions of n.º 1 and n.º 3 are necessary, not sufficient
  (`licenceConditionsMet`).

## Notes (not findings)
* Art. 11 n.º 5 refers to "o material de multiplicação a que se refere o n.º 3 do artigo 16.º", but art. 16 has
  only two numbers; the delivery of multiplication material is in art. 17 n.º 3 (both read from the DB). The cap
  on the delivery date is unaffected, so this is a drafting slip.
* Woody plants get both the longer foreign novelty grace (6 vs 4 years, art. 5) and the longer term (20 vs 15,
  art. 6): `woody_longer_grace_and_term`.
* Priority can turn a variety that is not new on the national filing date into a new one
  (`priority_rescues_novelty`) — the intended effect of art. 11 n.º 2.

## Findings
None.

## Left out
Fee amounts (not in these articles), publication contents of art. 15 n.º 1 (informational), the procedural effects
of opposition beyond the deadlines, the content of the "justa contrapartida" (art. 26 n.º 2, judgment after hearing).
-/

namespace Law.Acts.Portaria_940_1990.P007

open Law

/-- Calendar months added to a date, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

inductive PlantKind | herbaceous | woody
  deriving DecidableEq, Repr

/-! ## Art. 5 — requirements for the grant -/

/-- Source: Portaria 940/1990 [corpo] art. 5 n.º 1 d) (vigor 1900-01-01). Foreign grace period: 6 years woody, 4 herbaceous. -/
def foreignGraceYears : PlantKind → Nat
  | .woody => 6
  | .herbaceous => 4

/-- Source: Portaria 940/1990 [corpo] art. 5 n.º 1 d) (vigor 1900-01-01). Novelty: no consented sale in Portugal more than 1 year, nor abroad more than 6/4 years, before the filing date. -/
def isNew (kind : PlantKind) (filing : Date) (firstSaleDomestic firstSaleAbroad : Option Date) : Bool :=
  (match firstSaleDomestic with
   | none => true
   | some s => decide (filing ≤ addYears s 1)) &&
  (match firstSaleAbroad with
   | none => true
   | some s => decide (filing ≤ addYears s (foreignGraceYears kind)))

structure Application where
  kind : PlantKind
  distinct : Bool        -- art. 5 n.º 1 a)
  homogeneous : Bool     -- art. 5 n.º 1 b)
  stable : Bool          -- art. 5 n.º 1 c)
  firstSaleDomestic : Option Date
  firstSaleAbroad : Option Date
  denominationOk : Bool  -- art. 5 n.º 2
  otherRequirementsOk : Bool -- art. 5 n.º 2

/-- Source: Portaria 940/1990 [corpo] art. 5 n.º 1-2 (vigor 1900-01-01). Grant requires D, H, S, novelty at the (effective) filing date, a conforming denomination and the other requirements. -/
def grantable (a : Application) (filing : Date) : Bool :=
  a.distinct && a.homogeneous && a.stable &&
  isNew a.kind filing a.firstSaleDomestic a.firstSaleAbroad &&
  a.denominationOk && a.otherRequirementsOk

/-! ## Art. 6 — term -/

/-- Source: Portaria 940/1990 [corpo] art. 6 (vigor 1900-01-01). Term of the right: 15 years herbaceous, 20 woody. -/
def termYears : PlantKind → Nat
  | .herbaceous => 15
  | .woody => 20

/-- Source: Portaria 940/1990 [corpo] art. 6 (vigor 1900-01-01). End of the right, from a start date the article leaves unstated. -/
def rightExpiry (kind : PlantKind) (start : Date) : Date := addYears start (termYears kind)

theorem woody_longer_grace_and_term :
    foreignGraceYears .woody > foreignGraceYears .herbaceous ∧ termYears .woody > termYears .herbaceous := by
  decide

/-! ## Art. 11 — priority -/

structure PriorityClaim where
  foreignFiling : Date
  upovMember : Bool       -- n.º 1
  regularFiling : Bool    -- n.º 1 "regularmente requerido"
  docsSubmitted : Option Date  -- n.º 3-4
  feePaid : Bool          -- n.º 6
  intendedDelivery : Option Date  -- n.º 5

/-- Source: Portaria 940/1990 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Priority may be claimed for a regular filing in a UPOV member made less than one year before. -/
def priorityAvailable (national : Date) (c : PriorityClaim) : Bool :=
  c.upovMember && c.regularFiling &&
  decide (c.foreignFiling ≤ national) && decide (national < addYears c.foreignFiling 1)

/-- Source: Portaria 940/1990 [corpo] art. 11 n.º 3-4 (vigor 1900-01-01). Certified documents with the application or within the following three months, else no priority. -/
def docsTimely (national : Date) (c : PriorityClaim) : Bool :=
  match c.docsSubmitted with
  | none => false
  | some d => decide (d ≤ addMonths national 3)

/-- Source: Portaria 940/1990 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Indicated delivery date at most 4 years after the end of the (one-year) priority period. -/
def deliveryDateOk (c : PriorityClaim) : Bool :=
  match c.intendedDelivery with
  | none => true
  | some d => decide (d ≤ addYears (addYears c.foreignFiling 1) 4)

/-- Source: Portaria 940/1990 [corpo] art. 11 n.º 1, n.º 4, n.º 6 (vigor 1900-01-01). Priority recognised: available, documents in time, fee paid. -/
def priorityRecognised (national : Date) (c : PriorityClaim) : Bool :=
  priorityAvailable national c && docsTimely national c && c.feePaid

/-- Source: Portaria 940/1990 [corpo] art. 11 n.º 2 (vigor 1900-01-01). With priority, the foreign filing date counts as the filing date. -/
def effectiveFilingDate (national : Date) (c : Option PriorityClaim) : Date :=
  match c with
  | some c => if priorityRecognised national c then c.foreignFiling else national
  | none => national

theorem effectiveFilingDate_le (national : Date) (c : Option PriorityClaim) :
    effectiveFilingDate national c ≤ national := by
  unfold effectiveFilingDate
  cases c with
  | none => exact Nat.le_refl _
  | some c =>
    by_cases h : priorityRecognised national c = true
    · simp only [h, if_true]
      simp only [priorityRecognised, priorityAvailable, Bool.and_eq_true, decide_eq_true_eq] at h
      exact h.1.1.1.2
    · simp only [h]; exact Nat.le_refl _

/-- A foreign filing exactly one year before the national filing gives no priority ("há menos de um ano"). -/
theorem priority_exactly_one_year_refused :
    priorityAvailable ⟨2021, 6, 1⟩ ⟨⟨2020, 6, 1⟩, true, true, some ⟨2021, 6, 1⟩, true, none⟩ = false := by
  decide

/-- Priority can make new a variety sold in Portugal more than a year before the national filing. -/
theorem priority_rescues_novelty :
    let a : Application := ⟨.herbaceous, true, true, true, some ⟨2020, 3, 1⟩, none, true, true⟩
    let c : PriorityClaim := ⟨⟨2021, 2, 1⟩, true, true, some ⟨2021, 6, 1⟩, true, none⟩
    grantable a ⟨2021, 6, 1⟩ = false ∧
    grantable a (effectiveFilingDate ⟨2021, 6, 1⟩ (some c)) = true := by
  decide

/-- Late documents (more than three months) lose the priority, even if the claim was otherwise available. -/
theorem late_docs_lose_priority :
    let c : PriorityClaim := ⟨⟨2021, 2, 1⟩, true, true, some ⟨2021, 9, 2⟩, true, none⟩
    priorityAvailable ⟨2021, 6, 1⟩ c = true ∧ effectiveFilingDate ⟨2021, 6, 1⟩ (some c) = ⟨2021, 6, 1⟩ := by
  decide

/-! ## Art. 14 — acceptance and refusal -/

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  decide (t.weekday < 5) && !holiday t

/-- Working days strictly between `a` and `b`. -/
def workingDaysStrictlyBetween (holiday : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter (fun i =>
      i ≠ 0 && isWorkingDay holiday (Date.ofDays (a.toDays + i)))).length

/-- Source: Portaria 940/1990 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Analysis of the application within five working days of its entry at CENARVE. -/
def analysisTimely (holiday : Date → Bool) (entry analysis : Date) : Bool :=
  decide (entry ≤ analysis) && decide (workingDaysStrictlyBetween holiday entry analysis < 5)

/-- Source: Portaria 940/1990 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Period fixed for missing elements: not less than 15 nor more than 30 days. -/
def elementsPeriodValid (days : Nat) : Bool := decide (15 ≤ days ∧ days ≤ 30)

inductive Art14Outcome | accepted | pending | refusedNoRefund
  deriving DecidableEq, Repr

/-- Source: Portaria 940/1990 [corpo] art. 14 n.º 2-4 (vigor 1900-01-01). Complete → accepted; missing elements delivered in the fixed period → accepted; otherwise refused once it lapses, fees not refunded. -/
def art14Outcome (complete : Bool) (requestDate : Date) (fixedDays : Nat)
    (delivered : Option Date) (today : Date) : Art14Outcome :=
  if complete then .accepted
  else
    let deadline := requestDate.addDays fixedDays
    match delivered with
    | some d => if d ≤ deadline then .accepted else .refusedNoRefund
    | none => if deadline < today then .refusedNoRefund else .pending

/-- Entry on Friday 2024-03-01, no holidays: the fifth working day is Friday 2024-03-08; the following Monday is late. -/
theorem analysis_deadline_example :
    analysisTimely (fun _ => false) ⟨2024, 3, 1⟩ ⟨2024, 3, 8⟩ = true ∧
    analysisTimely (fun _ => false) ⟨2024, 3, 1⟩ ⟨2024, 3, 11⟩ = false := by
  decide

/-! ## Art. 15 — publication and oppositions -/

/-- Source: Portaria 940/1990 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Opposition within the two months following publication in the Boletim. -/
def oppositionTimely (publication filed : Date) : Bool :=
  decide (publication < filed) && decide (filed ≤ addMonths publication 2)

structure Opposition where
  inTriplicate : Bool
  authorIdentified : Bool     -- n.º 3 a)
  applicationIdentified : Bool -- n.º 3 b)
  groundsStated : Bool        -- n.º 3 c)

/-- Source: Portaria 940/1990 [corpo] art. 15 n.º 2-3 (vigor 1900-01-01). Admissible opposition: timely, in triplicate, with author, application/Boletim and grounds. -/
def oppositionAdmissible (publication filed : Date) (o : Opposition) : Bool :=
  oppositionTimely publication filed && o.inTriplicate && o.authorIdentified &&
  o.applicationIdentified && o.groundsStated

/-- Source: Portaria 940/1990 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Applicant's reply within 30 days of being notified of the opposition. -/
def replyTimely (notified reply : Date) : Bool := decide (reply ≤ notified.addDays 30)

/-! ## Art. 18 — examination report -/

/-- Source: Portaria 940/1990 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Applicant's comments on the DHS report within one month. -/
def reportCommentsTimely (sent comments : Date) : Bool := decide (comments ≤ addMonths sent 1)

/-! ## Art. 24 — transmission -/

inductive TransferMode | contract | succession | other
  deriving DecidableEq, Repr

/-- Source: Portaria 940/1990 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Rights pass by contract or by succession. -/
def transmissible : TransferMode → Bool
  | .contract => true
  | .succession => true
  | .other => false

/-- Source: Portaria 940/1990 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The successor notifies CENARVE within one month and pays the fee. -/
def successorCompliant (mode : TransferMode) (succeeded : Date) (notified : Option Date) (feePaid : Bool) : Bool :=
  transmissible mode &&
  (match notified with
   | none => false
   | some d => decide (d ≤ addMonths succeeded 1)) && feePaid

/-! ## Art. 26 — compulsory licences -/

structure LicenceRequest where
  requested : Bool          -- n.º 1 "a pedido dos interessados"
  publicInterest : Bool     -- n.º 1
  meansAdequate : Bool      -- n.º 3 a)
  unjustifiedRefusal : Bool -- n.º 3 b)
  guarantees : Bool         -- n.º 3 c)
  feePaid : Bool            -- n.º 3 e)
  rightGranted : Date
  decision : Date

/-- Source: Portaria 940/1990 [corpo] art. 26 n.º 1, n.º 3 (vigor 1900-01-01). Necessary conditions for a compulsory licence, incl. three years since the grant (d). -/
def licenceConditionsMet (r : LicenceRequest) : Bool :=
  r.requested && r.publicInterest && r.meansAdequate && r.unjustifiedRefusal && r.guarantees &&
  decide (addYears r.rightGranted 3 ≤ r.decision) && r.feePaid

/-- Source: Portaria 940/1990 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Licence term between two and four years. -/
def licenceTermValid (years : Nat) : Bool := decide (2 ≤ years ∧ years ≤ 4)

/-- Source: Portaria 940/1990 [corpo] art. 26 n.º 4-5 (vigor 1900-01-01). Renewable while the conditions persist; revocable for the licensee's non-compliance. -/
def licenceRenewable (conditionsStillMet : Bool) : Bool := conditionsStillMet

/-- Source: Portaria 940/1990 [corpo] art. 26 n.º 5 (vigor 1900-01-01). Revocation ground: licensee's failure to meet its obligations. -/
def licenceRevocable (licenseeNonCompliant : Bool) : Bool := licenseeNonCompliant

/-- No compulsory licence can be decided before the third anniversary of the grant, whatever else holds. -/
theorem no_licence_before_three_years (r : LicenceRequest) (h : r.decision < addYears r.rightGranted 3) :
    licenceConditionsMet r = false := by
  have : ¬ (addYears r.rightGranted 3 ≤ r.decision) := by
    intro h'; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [licenceConditionsMet, this]

end Law.Acts.Portaria_940_1990.P007
