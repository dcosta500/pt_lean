import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DLR 18/2017/M (Madeira): regional land-use management system, articles 107 to 171 (batch 014)

## Articles formalized
* 107: who may order embargo/demolition; demolition costs borne by the owner, coercive collection once the 20-day
  voluntary-payment period after notification has run.
* 115: duration of medidas preventivas / normas provisórias (≤ 2 years + 1), causes of cessation, 4-year cooling-off
  before re-imposition, 10-day opinion on extension.
* 119: suspension of urbanistic procedures during public discussion of a new plan (180-day cap, exemptions, which
  rules govern the decision).
* 128: reserva de solo (lapse at the plan's term or, failing one, 5 years; exception of n.º 5; municipal duties).
* 129: municipal preference right and non-acceptance of the agreed price (valuation ≥ 20 % below).
* 133: expropriation grounds, 18-month owner deadlines of n.º 3 b), c) and the subsidiarity of n.º 5.
* 140: municipal reparcelamento, 15-day disagreement window and the acquisition route.
* 144: duty to indemnify (n.ºs 1-5, 7), the 3-year window of n.º 4 and the 5-year lapse of n.º 9.
* 159: four-yearly reports, 30-day minimum public discussion, bar on revision (n.ºs 5, 6).
* 164: 15-day deposit deadline and the dossier for plans.
* 167: transposition of planos especiais (n.º 6 condition, n.º 9 deadline 2025-07-31).
* 168: soil-classification deadlines (2026-12-31, 2027-12-31), suspension of funding applications and of plan norms.
* 171: entry into force 30 days after publication (2017-06-27).

## Modelling choices and readings
* Dates use `Law.Date`; "N anos/meses" are added by calendar (`addYears`, `addMonths`), with the day
  clamped to the last day of the target month (Código Civil, art. 279 c)). The period includes the
  computed date: a measure, a reserve or a right ends after that day, and an act on it is in time.
  `Law/Acts/DL_80_2015/P002.lean` reads the same rules of the national regime alike.
* `calendario` has the national holidays. The regional ones of Madeira (1 July and 26 December) are
  not modelled, and an end that falls on or after one of them may be later.
* The periods in days for an act (107 n.º 2, 115 n.º 6, 140 n.º 2, 164 and 168 n.º 7) are working
  days, `workingDays`. The act has no rule of its own, and the Código do Procedimento Administrativo
  applies: DL 4/2015 [anexo] art. 87 c).
* The 18 months of 133 n.º 3 and the four years of 159 are periods for an act: an end on a Sunday or
  holiday passes to the next working day (Código Civil, art. 279 e)), `passaFim`.
* 119 n.º 3: the 180 days are consecutive, the last day counts and the end does not pass, because
  they are the length of an effect and not a period for an act. The other reading: they run inside a
  procedure, they are not more than six months, and so they are working days (DL 4/2015 [anexo] art.
  87 c)). `Law/Acts/DL_80_2015/P002.lean` reads the same text of the national regime (art. 145)
  alike.
* 159 n.º 4: the minimum length of the public discussion is given in working days, because it runs
  inside the procedure. The other reading: consecutive days, as the length of an effect.
* Judgment facts ("interesse regional", "motivo legítimo", "casos excecionais devidamente fundamentados",
  "encargo ou dano anormal", imputability) are `Bool` inputs.
* 119 n.º 3 "regras urbanísticas em vigor à data da sua prática" is read as the rules in force at the date of the
  decision; n.º 4's "desde que" condition is read as attached to the reconstruction/alteration alternative only.
* 140 n.º 2: the 15 days are counted from the notification of n.º 1 (the text gives no trigger).
* 144 n.º 4 "três anos a contar da data da sua entrada em vigor" is read as the entry into force of the plan that is
  altered, revised or suspended; n.º 9 counts 5 years from the entry into force of the plan that causes the damage.
* 168 n.º 3 deadline is met if the first meeting or the proposal takes place on or before 2026-12-31.

## Comparisons with the national regime (read from the DB)
* 115 n.º 1 reproduces DL 80/2015 art. 141 n.º 1; the regional text drops n.º 2 of art. 141 (default of one year +
  six months when no term is fixed). Regionally the term must be fixed (`regional_requires_fixed_term`); an act that
  fixes none has no fallback term. Note, not a finding: n.º 1 makes the fixing mandatory.
* 119 reproduces DL 80/2015 art. 145 word for word (no theorem needed).
* 128: see the finding below; national DL 80/2015 art. 154 n.ºs 5-6 and Lei 31/2014 art. 18 n.º 1 attach the owner-
  default exception to the lapse at the fixed term.

## Findings
* `fixed_term_lapses_despite_owner_default`: depends on the reading. Art. 128 n.º 5: «O disposto no
  número anterior não se aplica quando a ausência de transmissão do prédio resulte [...] do
  incumprimento dos deveres urbanísticos, por parte do proprietário». N.º 4 has the 5-year default
  lapse; the lapse at a term fixed in the plan is in n.º 3 («findo o qual essa reserva caduca»).
  - "Número anterior" is only n.º 4: a reserve with a fixed term lapses even when the owner caused
    the non-transfer, while one without a term does not. Nationally the exception covers the fixed
    term too (DL 80/2015 art. 154 n.º 6, which excludes n.º 5, on both terms); the two rules differ
    exactly in that case (`regional_differs_from_national_iff`).
  - N.º 5 is read with n.º 3 and with the Lei de Bases, under which the reserve lapses «desde que o
    atraso não seja imputável à falta de iniciativa do proprietário ou ao incumprimento dos
    respetivos ónus ou deveres urbanísticos» (Lei 31/2014 art. 18 n.º 1): the owner's default also
    stops the lapse at a fixed term. No defect. `nationalReserveLapsed` gives the same result.

## Notes
* 168 n.º 6: «A partir da data estabelecida no n.º 2» read literally includes 2027-12-31, the last day of the n.º 2
  deadline: on that day a municipality still within the deadline is already subject to suspension
  (`n6_bites_on_deadline_day`). A one-day drafting overlap, not a finding.
* 167 n.º 9: the deadline 2025-07-31 has passed at the DB snapshot; the article attaches no consequence to missing it.

## Left out
* 107 n.º 3 (registration of orders) and 159 n.º 3, 164 n.º 3, 167 n.ºs 1-5, 7, 8 are organisational
  or descriptive and are not modelled beyond the docstrings.
-/

namespace Law.Acts.DLR_18_2017_M.P014

open Law Law.Date
open Law.Prazos (addMonths calendario cpaEnd passaFim)

/-! ### Date helpers -/

/-- Add `k` calendar years; day clamped to month length (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The last of `n` working days after `start`, in the administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def workingDays (start : Date) (n : Nat) : Date :=
  ofDays (cpaEnd calendario false start.toDays n)

/-- An optional event that has happened on or before `t`. -/
def doneBy (o : Option Date) (t : Date) : Bool :=
  match o with
  | some d => decide (d ≤ t)
  | none => false

/-! ### Art. 107 — embargo and demolition -/

inductive Authority
  | municipalPresident
  | regionalSecretariat
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 107 n.º 1 (vigor 1900-01-01). Who may order embargo or demolition: the
municipal president when works violate an intermunicipal/municipal plan; the regional secretariat for regional-
interest objectives. -/
def mayOrderEmbargo (a : Authority) (violatesMunicipalPlan regionalInterest : Bool) : Bool :=
  match a with
  | .municipalPresident => violatesMunicipalPlan
  | .regionalSecretariat => regionalInterest

/-- Source: DLR 18/2017/M [corpo] art. 107 n.º 2 (vigor 1900-01-01). Last day for voluntary payment of the
demolition costs by the owner: 20 working days after notification. -/
def demolitionPaymentDeadline (notified : Date) : Date := workingDays notified 20

/-- Notified on 1 March 2024: the 20th working day is 1 April, because 29 March was Good Friday. -/
example : demolitionPaymentDeadline ⟨2024, 3, 1⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-- Source: DLR 18/2017/M [corpo] art. 107 n.º 2 (vigor 1900-01-01). Coercive collection (with the services'
certificate as executive title) is available on `today` iff the 20 days have run and the owner has not paid. -/
def coerciveCollection (notified : Date) (paidOn : Option Date) (today : Date) : Bool :=
  decide (demolitionPaymentDeadline notified < today) && !doneBy paidOn today

theorem no_coercion_within_20_days (n t : Date) (p : Option Date) (h : t ≤ demolitionPaymentDeadline n) :
    coerciveCollection n p t = false := by
  simp only [coerciveCollection]
  have : ¬ (demolitionPaymentDeadline n < t) := Nat.not_lt.mpr h
  simp [this]

/-! ### Art. 115 — duration of medidas preventivas / normas provisórias -/

/-- Source: DLR 18/2017/M [corpo] art. 115 n.º 1 (vigor 1900-01-01). The term (months) must be fixed in the act and
be at most 2 years; an extension of at most 1 year is allowed only when necessary. -/
def validTerm (fixedMonths : Option Nat) (extensionMonths : Nat) (extensionNecessary : Bool) : Bool :=
  match fixedMonths with
  | none => false
  | some m => decide (m ≤ 24) && (extensionMonths == 0 || (extensionNecessary && decide (extensionMonths ≤ 12)))

theorem regional_requires_fixed_term (e : Nat) (b : Bool) : validTerm none e b = false := rfl

theorem total_at_most_36_months (m e : Nat) (b : Bool) (h : validTerm (some m) e b = true) : m + e ≤ 36 := by
  simp [validTerm] at h
  omega

/-- Source: DL 80/2015 [corpo] art. 141 n.º 2 (vigor 1900-01-01). National fallback, absent from the regional text:
without a fixed term the measures last one year, extendable by six months (months). -/
def nationalDefaultTermMonths : Nat × Nat := (12, 6)

structure MeasureState where
  revoked : Bool
  start : Date
  months : Nat
  planInForce : Bool
  planAbandoned : Bool
  interestCeased : Bool

/-- Source: DLR 18/2017/M [corpo] art. 115 n.º 2 (vigor 1900-01-01). The measures are in force unless revoked,
expired, superseded by the plan, the plan abandoned, or the exceptional public interest ceased. -/
def measureInForce (s : MeasureState) (today : Date) : Bool :=
  !s.revoked && decide (today ≤ addMonths s.start s.months) && !s.planInForce && !s.planAbandoned
    && !s.interestCeased

/-- Source: DLR 18/2017/M [corpo] art. 115 n.º 3 (vigor 1900-01-01). Medidas preventivas must be (totally or
partly) revoked when they prove unnecessary during the plan work. -/
def mustRevoke (provedUnnecessary : Bool) : Bool := provedUnnecessary

/-- Source: DLR 18/2017/M [corpo] art. 115 n.º 4 (vigor 1900-01-01). An area may be covered again only 4 years
after the lapse of the previous measures, save duly reasoned exceptional cases. -/
def mayReimpose (previousLapse today : Date) (exceptionalReasoned : Bool) : Bool :=
  exceptionalReasoned || decide (addYears previousLapse 4 < today)

/-- Source: DLR 18/2017/M [corpo] art. 115 n.º 6 (vigor 1900-01-01). On extension, the regional directorate's
opinion counts only if issued within 10 days. -/
def extensionOpinionConsidered (requested issued : Date) : Bool :=
  decide (issued ≤ workingDays requested 10)

/-! ### Art. 119 — suspension of procedures -/

/-- Source: DLR 18/2017/M [corpo] art. 119 n.º 4 (vigor 1900-01-01). Requests not suspended: made under normas
provisórias, or reconstruction/alteration works that do not create or worsen non-conformity or that improve safety
and salubrity. -/
def exemptFromSuspension (underProvisionalNorms reconstructionOrAlteration noNewNonconformity improvesSafety : Bool) :
    Bool :=
  underProvisionalNorms || (reconstructionOrAlteration && (noNewNonconformity || improvesSafety))

/-- Source: DLR 18/2017/M [corpo] art. 119 n.º 1 (vigor 1900-01-01) and n.º 3. Prior-information, prior-communication
and licensing procedures are suspended from the start of public discussion until the plan enters into force,
but never beyond 180 days from that start. -/
def procedureSuspended (inArea exempt : Bool) (discussionStart : Date) (planInForce : Option Date) (today : Date) :
    Bool :=
  inArea && !exempt && decide (discussionStart ≤ today) && !doneBy planInForce today
    && decide (today ≤ addDays discussionStart 180)

inductive DecisionRules
  | newPlanRules
  | rulesInForceAtDecision
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 119 n.º 2 (vigor 1900-01-01) and n.º 3. Rules governing the decision after a
suspension: the new rules if it ended with the plan's entry into force within 180 days, otherwise those in force
at the decision. -/
def rulesAfterSuspension (discussionStart : Date) (planInForce : Option Date) : DecisionRules :=
  match planInForce with
  | some d => if d ≤ addDays discussionStart 180 then .newPlanRules else .rulesInForceAtDecision
  | none => .rulesInForceAtDecision

/-- The 180th day after 1 January 2024 is 29 June: a plan that enters into force on that day still
governs. -/
example : rulesAfterSuspension ⟨2024, 1, 1⟩ (some ⟨2024, 6, 29⟩) = .newPlanRules ∧
    rulesAfterSuspension ⟨2024, 1, 1⟩ (some ⟨2024, 6, 30⟩) = .rulesInForceAtDecision := by decide

/-- Source: DLR 18/2017/M [corpo] art. 119 n.º 5 (vigor 1900-01-01). A new request under the discussed plan may be
filed during the suspension; its final decision waits for the rules to enter into force. -/
def newRequestDecidable (suspended : Bool) (plannedRulesInForce : Bool) : Bool := suspended && plannedRulesInForce

theorem suspension_at_most_180_days (a e : Bool) (s t : Date) (p : Option Date)
    (h : procedureSuspended a e s p t = true) : t ≤ addDays s 180 := by
  simp only [procedureSuspended, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

theorem exempt_never_suspended (a : Bool) (s t : Date) (p : Option Date) :
    procedureSuspended a true s p t = false := by
  simp [procedureSuspended]

/-! ### Art. 128 — reserva de solo -/

/-- Source: DLR 18/2017/M [corpo] art. 128 n.º 3 (vigor 1900-01-01) and n.º 4. Lapse date of a reserve on private
land: the term fixed in the plan or programming instrument, else 5 years after the plan's entry into force. -/
def reserveLapseDate (fixedTerm : Option Date) (planInForce : Date) : Date :=
  fixedTerm.getD (addYears planInForce 5)

/-- Source: DLR 18/2017/M [corpo] art. 128 n.º 3 (vigor 1900-01-01), n.º 4 and n.º 5. Literal reading: the reserve
lapses once its date passes without acquisition; the n.º 5 exception (non-transfer due to lack of plan execution or
the owner's breach) disapplies only "o número anterior", i.e. the default lapse of n.º 4. -/
def reserveLapsed (fixedTerm : Option Date) (planInForce : Date) (acquired ownerDefault : Bool) (today : Date) :
    Bool :=
  !acquired && decide (reserveLapseDate fixedTerm planInForce < today) &&
    (fixedTerm.isSome || !ownerDefault)

/-- Source: DL 80/2015 [corpo] art. 154 n.º 5 (vigor 2024-03-04) and n.º 6. National rule: the reserve lapses at the
end of the term (fixed or default) without acquisition, unless the non-transfer is due to the owner's breach. -/
def nationalReserveLapsed (fixedTerm : Option Date) (planInForce : Date) (acquired ownerDefault : Bool)
    (today : Date) : Bool :=
  !acquired && decide (reserveLapseDate fixedTerm planInForce < today) && !ownerDefault

/-- Finding that depends on the reading: if "número anterior" in art. 128 n.º 5 is only n.º 4, the
regional reserve with a fixed term lapses although the owner caused the non-transfer. If n.º 5 is
read with n.º 3 and Lei 31/2014 art. 18 n.º 1, it does not lapse, and there is no defect. -/
theorem fixed_term_lapses_despite_owner_default :
    reserveLapsed (some ⟨2025, 1, 1⟩) ⟨2020, 1, 1⟩ false true ⟨2026, 1, 1⟩ = true ∧
    reserveLapsed none ⟨2020, 1, 1⟩ false true ⟨2026, 1, 1⟩ = false := by decide

/-- With art. 128 n.º 5 read as covering only n.º 4, the regional and national rules differ exactly
when a term is fixed, the owner is in default, the term has passed and the land was not acquired. -/
theorem regional_differs_from_national_iff (f : Option Date) (p : Date) (a o : Bool) (t : Date) :
    reserveLapsed f p a o t ≠ nationalReserveLapsed f p a o t ↔
      (f.isSome = true ∧ o = true ∧ a = false ∧ reserveLapseDate f p < t) := by
  cases f <;> cases a <;> cases o <;> simp [reserveLapsed, nationalReserveLapsed]

/-- Source: DLR 18/2017/M [corpo] art. 128 n.º 6 (vigor 1900-01-01). Municipalities must declare the lapse and
redefine land use, unless the plan already sets a supplementary regime. Returns (declare, redefine). -/
def municipalDutiesOnLapse (lapsed supplementaryRegime : Bool) : Bool × Bool :=
  (lapsed, lapsed && !supplementaryRegime)

/-! ### Art. 129 — preference right -/

/-- Source: DLR 18/2017/M [corpo] art. 129 n.º 1 (vigor 1900-01-01). Municipal preference over onerous private-law
transfers within the execution of a plano de pormenor or unidade de execução. -/
def preferenceApplies (onerous privateLaw withinPlanExecution : Bool) : Bool :=
  onerous && privateLaw && withinPlanExecution

/-- Source: DLR 18/2017/M [corpo] art. 129 n.º 2 (vigor 1900-01-01). The preferent may reject the agreed price
when the official expert valuation is lower by at least 20 % (20 000 milli-percent) than that price. -/
def mayRejectPrice (valuation agreedPrice : Cents) : Bool :=
  decide ((agreedPrice - valuation) * 100000 ≥ agreedPrice * 20000)

theorem reject_iff_at_most_80_percent (v p : Cents) : mayRejectPrice v p = true ↔ 5 * v ≤ 4 * p := by
  simp only [mayRejectPrice, decide_eq_true_iff]
  unfold Cents at *
  omega

inductive PricePath
  | agreedPrice
  | preferentOffer
  | litigiousExpropriationValuation
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 129 n.º 3 (vigor 1900-01-01). Price paid: the agreed price unless rejected
under n.º 2; then the preferent's offer if the transferor accepts, else fixed as in litigious expropriation. -/
def preferencePrice (valuation agreedPrice : Cents) (rejects transferorAccepts : Bool) : PricePath :=
  if rejects && mayRejectPrice valuation agreedPrice then
    if transferorAccepts then .preferentOffer else .litigiousExpropriationValuation
  else .agreedPrice

/-! ### Art. 133 — expropriation -/

inductive ExpropriationGround
  | neededForPlanOrPublicWorks
  | adjacentStrips
  | unbuiltUrbanLand
  | substandardBuilding
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 133 n.º 3 b), c) and n.º 4 (vigor 1900-01-01). Last day to
start the works: 18 months after the notification, or the next working day. -/
def worksStartDeadline (notified : Date) : Date := passaFim (addMonths notified 18)

/-- Source: DLR 18/2017/M [corpo] art. 133 n.º 3 b) (vigor 1900-01-01), c) and n.º 4. Owner's
default: no start of works within 18 months of the notification, without legitimate reason. -/
def ownerInDefault (notified : Date) (worksStarted : Option Date) (legitimateReason : Bool)
    (today : Date) : Bool :=
  !legitimateReason && decide (worksStartDeadline notified < today) &&
    !doneBy worksStarted (worksStartDeadline notified)

/-- Notified on 10 February 2024: the 18 months end on Sunday, 10 August 2025. -/
example : worksStartDeadline ⟨2024, 2, 10⟩ = ⟨2025, 8, 11⟩ := by decide +kernel

/-- Source: DLR 18/2017/M [corpo] art. 133 n.º 1 (vigor 1900-01-01), n.º 3 and n.º 5. Expropriation is possible on a
listed ground (b, c require the owner's default) and only when an administrative servitude or other less
harmful means would not suffice. -/
def expropriable (g : ExpropriationGround) (ownerDefault lessHarmfulSuffices : Bool) : Bool :=
  !lessHarmfulSuffices &&
    match g with
    | .unbuiltUrbanLand | .substandardBuilding => ownerDefault
    | .neededForPlanOrPublicWorks | .adjacentStrips => true

theorem subsidiarity (g : ExpropriationGround) (o : Bool) : expropriable g o true = false := by
  simp [expropriable]

/-! ### Art. 140 — reparcelamento -/

inductive AcquisitionRoute
  | privateLaw
  | expropriation
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 140 n.º 2 (vigor 1900-01-01). An owner who disagrees within 15 days may have
the plot acquired by the municipality under private law or, failing that, by expropriation. -/
def reparcelAcquisition (notified : Date) (disagreedOn : Option Date) (privateLawPossible : Bool) :
    Option AcquisitionRoute :=
  match disagreedOn with
  | some d =>
    if notified ≤ d ∧ d ≤ workingDays notified 15 then
      some (if privateLawPossible then .privateLaw else .expropriation)
    else none
  | none => none

/-! ### Art. 144 — duty to indemnify -/

structure IndemnityClaim where
  compensationPossible : Bool
  /-- n.º 2: lapse/revocation/alteration of a valid licence, communication or prior information. -/
  consolidatedRightSacrificed : Bool
  /-- n.º 3: restriction of a registral plano de pormenor during its execution period. -/
  ppRestrictionDuringExecution : Bool
  /-- n.º 4: singular restriction imposing an abnormal burden or damage. -/
  singularAbnormalRestriction : Bool
  restrictionDate : Date
  /-- Entry into force of the plan that is altered, revised or suspended. -/
  alteredPlanInForce : Date
  /-- n.º 5: reasoned restriction from physical features, risks or lack of urban vocation. -/
  excludedGround : Bool

/-- Source: DLR 18/2017/M [corpo] art. 144 n.º 1 (vigor 1900-01-01), n.º 2, n.º 3, n.º 4 and n.º 5. Whether a
restriction is indemnifiable: compensation impossible, and one of the grounds of n.ºs 2-4 (n.º 4 within 3 years
of the altered plan's entry into force and not on an excluded ground). -/
def indemnifiable (c : IndemnityClaim) : Bool :=
  !c.compensationPossible &&
    (c.consolidatedRightSacrificed || c.ppRestrictionDuringExecution ||
      (c.singularAbnormalRestriction && decide (c.restrictionDate ≤ addYears c.alteredPlanInForce 3)
        && !c.excludedGround))

/-- Source: DLR 18/2017/M [corpo] art. 144 n.º 7 (vigor 1900-01-01). In the cases of n.ºs 2-4, expenses incurred for
a planned use later altered or suppressed by revision or suspension are indemnifiable if they lost utility. -/
def expensesIndemnifiable (c : IndemnityClaim) (useSuppressedByRevision lostUtility : Bool) : Bool :=
  indemnifiable c && useSuppressedByRevision && lostUtility

/-- Source: DLR 18/2017/M [corpo] art. 144 n.º 9 (vigor 1900-01-01). The right lapses 5 years after the entry into
force of the damaging plan. -/
def indemnityRightAlive (damagingPlanInForce today : Date) : Bool :=
  decide (today ≤ addYears damagingPlanInForce 5)

/-- The last day still counts: a measure of 12 months from 10 March 2024 is in force on 10 March
2025, and the right to indemnity for a plan of 10 March 2020 is alive on that same day. -/
example : measureInForce ⟨false, ⟨2024, 3, 10⟩, 12, false, false, false⟩ ⟨2025, 3, 10⟩ = true ∧
    measureInForce ⟨false, ⟨2024, 3, 10⟩, 12, false, false, false⟩ ⟨2025, 3, 11⟩ = false ∧
    indemnityRightAlive ⟨2020, 3, 10⟩ ⟨2025, 3, 10⟩ = true ∧
    indemnityRightAlive ⟨2020, 3, 10⟩ ⟨2025, 3, 11⟩ = false := by decide

theorem excluded_ground_only_via_n2_n3 (c : IndemnityClaim) (h : c.excludedGround = true)
    (h2 : c.consolidatedRightSacrificed = false) (h3 : c.ppRestrictionDuringExecution = false) :
    indemnifiable c = false := by
  simp [indemnifiable, h, h2, h3]

/-! ### Art. 159 — reports on the state of spatial planning -/

/-- Source: DLR 18/2017/M [corpo] art. 159 n.º 1 (vigor 1900-01-01) and n.º 2. The regional government and each
municipal council report every four years. -/
def nextReportDue (lastReport : Date) : Date := passaFim (addYears lastReport 4)

/-- Source: DLR 18/2017/M [corpo] art. 159 n.º 4 (vigor 1900-01-01). Public discussion of not less than 30 days. -/
def reportDiscussionValid (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DLR 18/2017/M [corpo] art. 159 n.º 5 (vigor 1900-01-01) and n.º 6. A programme or plan may be revised only
if the report was made on time, and the need for revision rests on it or on a specific evaluation report. -/
def revisionAllowed (lastReport today : Date) (reportMadeSince : Bool) (foundedInReport evaluationReport : Bool) :
    Bool :=
  (decide (today ≤ nextReportDue lastReport) || reportMadeSince) &&
    (foundedInReport || evaluationReport)

/-! ### Art. 164 — deposit -/

/-- Source: DLR 18/2017/M [corpo] art. 164 n.º 1 (vigor 2023-08-02) and n.º 2. Programmes, plans and preventive
measures go to the regional directorate within 15 days of publication in the JORAM. -/
def depositDeadline (published : Date) : Date := workingDays published 15

structure PlanDossier where
  fullDocuments : Bool
  assemblyDeliberationCopy : Bool
  environmentalReport : Option Bool  -- `none` when not required
  opinionsOrMinutes : Option Bool    -- `none` when not required
  discussionWeightingReport : Bool

/-- Source: DLR 18/2017/M [corpo] art. 164 n.º 2 (vigor 2023-08-02). A plan's deposit is complete and timely when
all required pieces are sent within 15 days of publication. -/
def planDepositOk (d : PlanDossier) (published sent : Date) : Bool :=
  d.fullDocuments && d.assemblyDeliberationCopy && d.environmentalReport.getD true && d.opinionsOrMinutes.getD true
    && d.discussionWeightingReport && decide (sent ≤ depositDeadline published)

/-! ### Art. 167 — instruments in force -/

/-- Source: DLR 18/2017/M [corpo] art. 167 n.º 9 (vigor 2023-08-02). Deadline for programas especiais revoking the
remaining planos especiais. -/
def specialProgrammesDeadline : Date := ⟨2025, 7, 31⟩

/-- Source: DLR 18/2017/M [corpo] art. 167 n.º 9 (vigor 2023-08-02). Whether a plano especial is still unrevoked
past the deadline. -/
def specialPlanOverdue (revokingProgrammeApproved : Option Date) (today : Date) : Bool :=
  decide (specialProgrammesDeadline < today) && !doneBy revokingProgrammeApproved specialProgrammesDeadline

/-- Source: DLR 18/2017/M [corpo] art. 167 n.º 6 (vigor 2023-08-02). A non-transposed plano especial norm may still
be corrected/altered in a municipality only if that adds no difficulty to transposition, as attested by the
municipal council. -/
def specialNormAlterationAllowed (transposed : Bool) (councilAttestsNoDifficulty : Bool) : Bool :=
  transposed || councilAttestsNoDifficulty

/-! ### Art. 168 — soil classification -/

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 2 (vigor 2025-12-31). Deadline for municipal plans to include the new
classification rules for the whole municipality. -/
def classificationDeadline : Date := ⟨2027, 12, 31⟩

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 3 (vigor 2025-12-31). Deadline for the first advisory-committee
meeting or the plan proposal. -/
def firstStepDeadline : Date := ⟨2026, 12, 31⟩

inductive FundingSector
  | health | education | housing | socialSupport | other
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 5 (vigor 2025-12-31). Imputability to the municipality is presumed
on failure to attend the meeting or to send the proposal in time (rebuttable). -/
def imputableToMunicipality (noShowOrLateProposal otherImputable rebutted : Bool) : Bool :=
  !rebutted && (noShowOrLateProposal || otherImputable)

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 3 (vigor 2025-12-31) and n.º 4. Applications for EU and national
funding (except health, education, housing, social support) are suspended after 2026-12-31 if the first step did
not take place for reasons imputable to the municipality, until documents and the request are submitted. -/
def fundingSuspended (sector : FundingSector) (firstStep : Option Date) (imputable : Bool)
    (cured : Option Date) (today : Date) : Bool :=
  (sector == .other) && imputable && !doneBy firstStep firstStepDeadline
    && decide (firstStepDeadline < today) && !doneBy cured today

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 6 (vigor 2025-12-31). From the n.º 2 date, plan norms are suspended
in any area still lacking the new classification for reasons imputable to the municipality (literal "a partir da
data", i.e. from 2027-12-31 inclusive). -/
def planNormsSuspended (classified : Option Date) (imputable : Bool) (today : Date) : Bool :=
  imputable && decide (classificationDeadline ≤ today) && !doneBy classified today

/-- Source: DLR 18/2017/M [corpo] art. 168 n.º 7 (vigor 2025-12-31). The municipality has 30 days from the
identification of the suspended provisions to answer. -/
def municipalReplyDeadline (identified : Date) : Date := workingDays identified 30

/-- Note: on 2027-12-31 a municipality that classifies later that same deadline day is still within n.º 2, but
the literal n.º 6 already suspends its norms. -/
theorem n6_bites_on_deadline_day :
    planNormsSuspended none true classificationDeadline = true ∧
    doneBy (some classificationDeadline) classificationDeadline = true := by decide

theorem exempt_sectors_never_suspended (s : FundingSector) (h : s ≠ .other) (f c : Option Date) (i : Bool)
    (t : Date) : fundingSuspended s f i c t = false := by
  cases s <;> simp_all [fundingSuspended]

/-! ### Art. 171 — entry into force -/

/-- Source: DLR 18/2017/M [corpo] art. 171 (vigor 1900-01-01). Entry into force 30 days after publication
(DR n.º 122/2017 of 2017-06-27). -/
def entryIntoForce : Date := addDays ⟨2017, 6, 27⟩ 30

theorem entryIntoForce_date : entryIntoForce = ⟨2017, 7, 27⟩ := by decide

end Law.Acts.DLR_18_2017_M.P014
