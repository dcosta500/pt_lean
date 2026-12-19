import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames

/-!
# DL 267/2002 (fuel storage installations and filling stations): licensing procedure, licence,
# inspections, coimas, accidents, third-party complaints

## Articles formalized (text from `data/dre.sqlite3`)
* art. 3: a) when an event is an «acidente» (incl. spills ≥ 50 l / 50 kg); i) form of the operating
  title by licensing authority (alvará de autorização de utilização vs licença de exploração).
* art. 5: municipal competence (n.º 1 a)–c)), with the art. 6 n.º 1 exception (annex I storage, DGEG).
* art. 8: 10-day conformity check, refusal of incomplete applications, supplementary-information
  request up to the 5th day, effect of non-compliance, fee items due with the application.
* art. 9: dispatch to consulted bodies by the end of the art. 8 n.º 2 period; 10-day answer on which
  bodies must be consulted; reuse of prior opinions (≤ 1 year, or no change of assumptions).
* art. 10: 20-day opinion period, irregularity request by the 10th day, 3-day request to the applicant,
  suspension, silence = favourable opinion.
* art. 12: 10-day minimum notice of the inspection committee; initial-inspection convocation within
  10 days of the opinions; reduction by agreement of all convened bodies; n.º 12 fee document (10 days)
  and final-inspection convocation (20 days from payment).
* art. 13: 15-day decision after the initial inspection, 10-day redecision, right to sue (n.º 6),
  lapse of the approval for non-execution of the works (n.º 8).
* art. 14: 10-day licence deadline, provisional licence ≤ 1 year with extensions of ≤ 1 year,
  15-day replacement of the responsible technician, annex II exemption (n.º 7), tacit approval (n.º 8)
  and its effectiveness conditions (n.º 9).
* art. 15: licence in force (no lapse by time; urban-planning term; public-domain title; revocation
  grounds); 30-day communications of n.ºs 3–4.
* art. 16: which events must be registered (averbamento) and the 30-day periods (n.ºs 1, 2), n.º 4.
* art. 19: five-yearly inspection, 5-year certificate, renewal request ≥ 30 days before expiry,
  who may inspect (n.ºs 5, 8, 9), temporary closure without a valid certificate (n.º 10),
  classes B1/B2 excluded (n.º 12).
* art. 20: precautionary closure by sealing for at most six months; lifting on request after inspection.
* art. 23: 30-day payment period.
* art. 26: coima frames (250–3 740 € natural persons, 3 740–44 890 € legal persons), negligence and
  attempt punishable; combined with RGCO art. 17 (reused from `Law.Coimas`).
* art. 28: destination of coima proceeds (100 % municipality; 60 % State / 40 % DGEG).
* art. 30: 24-hour accident communication, semi-annual communication of the register to DGEG.
* art. 33: third-party complaints: 10-day transmission, 30-day opinions, 30-day decision.

## Modelling choices and readings
* Day periods are day indices in the procedure's own count. The DL states no counting rule; under the
  CPA counting (`Law.Prazos.cpaEnd`) these would be business days. All rules here are linear in that
  count, so the theorems hold under any counting that is additive.
* "até ao quinto dia do prazo" (art. 8 n.º 3) and "até ao décimo dia do prazo" (art. 10 n.º 2) are
  read as `start + 5` / `start + 10` inclusive.
* Art. 3 a): a spill at or above the threshold is read as always included in «acidente» (the
  «incluindo»), any other unforeseen event only if it creates the risk/harm described.
* Art. 5 n.º 1 c): the 50 m³ global capacity is expressed in litres (50 000 l), strict inequality.
* Art. 9 n.º 4: «mais de um ano» is measured with Código Civil month arithmetic (`Law.Prazos.addMonths`,
  12 months).
* Art. 12 n.º 4: when no opinion is received (tacit favourable opinion, art. 10 n.º 4), the 10 days are
  read as running from the end of the opinion period; `opinionsDay` is that day.
* Art. 14 n.º 9 requires n.ºs 4 and 5; since n.º 7 disapplies n.º 5 to annex II installations, the
  technician condition is dropped for them (`tacitEffective`).
* Art. 19 n.º 8 («da responsabilidade da DGEG») is read as making DGEG the only inspector of annex I
  installations; n.º 9 lets the licensing entity inspect classes A1–A3 only when an EIC cannot.
* Art. 26: no separate negligence maximum is set, so RGCO art. 17 n.º 4 (`Law.Coimas.n4Allows`)
  halves the maximum for negligence.
* Judgment facts («casos justificados», «perigo grave», «considere necessário», «gravemente») are Bool inputs.

## Findings
None.

## Notes (not findings)
* Art. 13 n.º 6 gives a right to sue if the initial inspection is not convened within 40 days of receipt.
  Without suspensions, the maximal compliant chain art. 8 n.º 2 (10) + art. 10 n.º 1 (20) +
  art. 12 n.º 4 (10) is exactly 40 days (`chain_meets_40`, `chain_40_tight`): there is no slack.
  The suspensions of art. 8 n.º 3 and art. 10 n.º 3 are not mentioned in art. 13 n.º 6; if the 40 days
  are not suspended, a licensor that used a suspension and met every other deadline can still be sued
  (`chain_suspension_readings_differ`). The suspensions are expressly of «a instrução» / «o prazo de
  apreciação do projecto», which supports reading the 40 days as suspended too, so this is a note.
* Art. 13 n.º 1 counts 15 days from the inspection itself, whose date has only a minimum notice
  (art. 12 n.º 2) and no maximum, so the procedure has no overall bound.
* The colectivas maximum 44 890 € is 1,81 € below the RGCO art. 17 n.º 2 maximum and the natural-person
  maximum 3 740 € is 0,98 € below RGCO n.º 1; both frames are within RGCO (`art26_within_rgco`).
  The two frames share the value 3 740 € (`art26_frames_touch`); harmless.
* Art. 8 n.º 5 cites art. 22 n.º 1 a) (appraisal of projects) and d) (licensing inspections); the cited
  alíneas match their subject (art. 22 read in the DB).
* Art. 16 n.º 1 c) does not say when the 30 days start for a suspension «por prazo superior a um ano»;
  the period is modelled from the day the suspension exceeds one year (an input).

## Left out
Pure definitions of art. 3 b)–h), j)–u) (product and installation categories used only as names),
the RJUE procedure of art. 5 n.ºs 2–4, the content of the portaria of art. 4 n.º 2, art. 19 n.ºs 6, 7,
11 (EIC collaboration and statute) and art. 23 n.º 2 (payment means), which carry no decidable condition.
-/

namespace Law.Acts.DL_267_2002.P007
open Law

/-! ## Art. 3 — accident; form of the operating title -/

inductive FuelPhase | liquid | gas
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 3 a) (vigor 2026-10-03). Spill threshold: 50 l for liquids,
50 kg for gases (quantity in litres resp. kilograms). -/
def spillThreshold : FuelPhase → Nat
  | .liquid => 50
  | .gas => 50

/-- Source: DL 267/2002 [decreto] art. 3 a) (vigor 2026-10-03). An unforeseen event in the fuel
installation is an accident if it creates imminent or actual risk of injury, death, damage to property
or the environment, and in any case if it is a spill ≥ the threshold. `spill` = 0 if none. -/
def isAccident (unforeseen inInstallation riskOrHarm : Bool) (ph : FuelPhase) (spill : Nat) : Bool :=
  unforeseen && inInstallation && (riskOrHarm || decide (spillThreshold ph ≤ spill))

inductive Licensor | municipality | centralAdministration
  deriving DecidableEq, Repr

inductive TitleForm | alvaraAutorizacaoUtilizacao | licencaExploracao
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 3 i) (vigor 2026-10-03). The operating title takes the form of an
alvará de autorização de utilização (câmara municipal) or licença de exploração (administração central). -/
def titleForm : Licensor → TitleForm
  | .municipality => .alvaraAutorizacaoUtilizacao
  | .centralAdministration => .licencaExploracao

/-- A spill just at the threshold is an accident even with no other risk; one litre less is not. -/
theorem spill_threshold_cliff (ph : FuelPhase) :
    isAccident true true false ph 50 = true ∧ isAccident true true false ph 49 = false := by
  cases ph <;> decide

/-! ## Art. 5 — municipal competence -/

inductive Facility
  /-- storage of petroleum products; `inAnnexI` = listed in annex I (art. 6 n.º 1) -/
  | storage (inAnnexI : Bool)
  /-- filling station; `onRegionalOrNationalRoad` = located on the regional or national road network -/
  | posto (onRegionalOrNationalRoad : Bool)
  /-- GPL distribution network (DL 125/97) with associated reservoirs of global capacity in litres -/
  | gplNetwork (reservoirLitres : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 6 n.º 1 (vigor 2026-10-03). Annex I storage installations are
excepted from art. 5 n.º 1 a); DGEG licenses them. -/
def dgegLicensesStorage (inAnnexI : Bool) : Bool := inAnnexI

/-- Source: DL 267/2002 [decreto] art. 5 n.º 1 a)–c) (vigor 2026-10-03). The câmara municipal is
competent for storage (a, minus the art. 6 n.º 1 exception), filling stations off the regional and
national road networks (b), and GPL networks whose reservoirs total < 50 m³ = 50 000 l (c). -/
def municipalCompetent : Facility → Bool
  | .storage a => !dgegLicensesStorage a
  | .posto r => !r
  | .gplNetwork c => decide (c < 50000)

/-- A GPL network at exactly 50 m³ is outside municipal competence. -/
theorem gpl_50m3_not_municipal :
    municipalCompetent (.gplNetwork 50000) = false ∧ municipalCompetent (.gplNetwork 49999) = true := by
  decide

/-! ## Art. 8 — application -/

/-- Source: DL 267/2002 [decreto] art. 8 n.º 2 (vigor 2026-10-03). The licensor checks completeness
within at most 10 days of receipt `r`. -/
def art8CheckDeadline (r : Nat) : Nat := r + 10

/-- Source: DL 267/2002 [decreto] art. 8 n.º 2 (vigor 2026-10-03). Receipt is refused iff some
mandatory instructional element is missing. -/
def art8Refuse (allMandatoryElements : Bool) : Bool := !allMandatoryElements

/-- Source: DL 267/2002 [decreto] art. 8 n.º 3 (vigor 2026-10-03). A supplementary-information request
on day `q` is timely iff made by the 5th day of the n.º 2 period. -/
def art8InfoRequestTimely (r q : Nat) : Bool := decide (r ≤ q ∧ q ≤ r + 5)

/-- Source: DL 267/2002 [decreto] art. 8 n.º 4 (vigor 2026-10-03). If the applicant does not supply the
information, the application is assessed without it, unless a CPA art. 119 n.º 3 situation applies
(then that rule governs; result `none`). -/
def art8AssessWithoutInfo (supplied cpa119n3 : Bool) : Option Bool :=
  if supplied then some false else if cpa119n3 then none else some true

inductive Art22Item | a_projectAppraisal | d_licensingInspection
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 8 n.º 5 (vigor 2026-10-03). Fees due with the application:
art. 22 n.º 1 a) (project appraisal) and d) (initial inspection). -/
def art8FeesWithApplication : List Art22Item := [.a_projectAppraisal, .d_licensingInspection]

/-! ## Art. 9 — consulted bodies -/

/-- Source: DL 267/2002 [decreto] art. 9 n.º 2 (vigor 2008-11-05). The licensor sends the application to
the bodies to consult by the end of the art. 8 n.º 2 period. -/
def art9DispatchDeadline (r : Nat) : Nat := art8CheckDeadline r

/-- Source: DL 267/2002 [decreto] art. 9 n.º 3 (vigor 2008-11-05). Prior request for the list of bodies:
notified within 10 days of the request `q`. -/
def art9ListDeadline (q : Nat) : Nat := q + 10

/-- Source: DL 267/2002 [decreto] art. 9 n.º 4 (vigor 2008-11-05). Prior opinions delivered with the
application avoid a new consultation iff not more than one year has elapsed since their issue, or,
if it has, the factual and legal assumptions have not changed. -/
def art9NewConsultation (priorOpinions : Bool) (issued applied : Date) (assumptionsChanged : Bool) : Bool :=
  !(priorOpinions && (decide (applied ≤ Law.Prazos.addMonths issued 12) || !assumptionsChanged))

/-- Exactly one year after issue the opinions are still reusable even if assumptions changed; the
next day they are not. -/
theorem art9_one_year_cliff :
    art9NewConsultation true ⟨2024, 3, 10⟩ ⟨2025, 3, 10⟩ true = false ∧
    art9NewConsultation true ⟨2024, 3, 10⟩ ⟨2025, 3, 11⟩ true = true := by decide

/-! ## Art. 10 — opinion periods -/

/-- Source: DL 267/2002 [decreto] art. 10 n.ºs 1, 3 (vigor 2008-11-05). Opinion due 20 days (not
extendable) after the body receives the request `s`, plus `susp` days of suspension under n.º 3. -/
def art10OpinionDeadline (s susp : Nat) : Nat := s + 20 + susp

/-- Source: DL 267/2002 [decreto] art. 10 n.º 2 (vigor 2008-11-05). A body's request to invite the
applicant to remedy omissions is valid iff received by the licensor by the 10th day of the period. -/
def art10IrregularityRequestTimely (s q : Nat) : Bool := decide (s ≤ q ∧ q ≤ s + 10)

/-- Source: DL 267/2002 [decreto] art. 10 n.º 3 (vigor 2008-11-05). The licensor asks the applicant
within three days (`q` = day it received the body's request). -/
def art10ApplicantRequestDeadline (q : Nat) : Nat := q + 3

/-- Source: DL 267/2002 [decreto] art. 10 n.º 4 (vigor 2008-11-05). Effective opinion: an opinion
issued on day `d` with content `fav` counts only if issued within the deadline; failure to issue in time
is a favourable opinion. -/
def art10EffectiveFavourable (deadline : Nat) : Option (Nat × Bool) → Bool
  | none => true
  | some (d, fav) => if d ≤ deadline then fav else true

/-- An unfavourable opinion issued one day late is worth a favourable one. -/
theorem art10_late_unfavourable_is_favourable (dl : Nat) :
    art10EffectiveFavourable dl (some (dl + 1, false)) = true := by
  simp [art10EffectiveFavourable]

/-! ## Art. 12 — inspections -/

/-- Source: DL 267/2002 [decreto] art. 12 n.ºs 2, 11 (vigor 2026-10-03). Convocation of the inspection
committee on day `c` for an inspection on day `v`: at least 10 days' notice, or the reduced notice
`agreed` (≤ 10) when all convened bodies agree. -/
def art12NoticeOk (c v : Nat) (agreed : Option Nat) : Bool :=
  let n := match agreed with | some k => min k 10 | none => 10
  decide (c + n ≤ v)

/-- Source: DL 267/2002 [decreto] art. 12 n.ºs 4, 11 (vigor 2026-10-03). The initial-inspection
convocation must be issued within 10 days of receipt of the opinions (`o`), or the shorter period
agreed by all convened bodies. -/
def art12InitialConvocationDeadline (o : Nat) (agreed : Option Nat) : Nat :=
  o + (match agreed with | some k => min k 10 | none => 10)

/-- Source: DL 267/2002 [decreto] art. 12 n.º 12 (vigor 2026-10-03). Fee document for the final
inspection: issued within 10 days of the request `q`. -/
def art12FeeDocDeadline (q : Nat) : Nat := q + 10

/-- Source: DL 267/2002 [decreto] art. 12 n.º 12 (vigor 2026-10-03). Final inspection convened within
20 days of payment `p`. -/
def art12FinalConvocationDeadline (p : Nat) : Nat := p + 20

/-- Source: DL 267/2002 [decreto] art. 12 n.º 9 (vigor 2026-10-03). An inspection takes place if the
Portaria 1188/2003 requires it or the licensor considers it necessary. -/
def art12InspectionHeld (requiredByPortaria licensorConsidersNecessary : Bool) : Bool :=
  requiredByPortaria || licensorConsidersNecessary

/-! ## Art. 13 — project decision -/

/-- Source: DL 267/2002 [decreto] art. 13 n.º 1 (vigor 2026-10-03). Decision within 15 days of the
initial inspection `v`. -/
def art13DecisionDeadline (v : Nat) : Nat := v + 15

/-- Source: DL 267/2002 [decreto] art. 13 n.º 3 (vigor 2026-10-03). New decision within 10 days of
resubmission `s` of the modified project. -/
def art13RedecisionDeadline (s : Nat) : Nat := s + 10

/-- Source: DL 267/2002 [decreto] art. 13 n.º 6 (vigor 2026-10-03). The applicant may sue for the due act
if the initial inspection is not convened within 40 days of receipt `r`, or no decision is taken within
the n.º 1 period. `convened`/`decided` = day of the act, if any; `today` = current day. -/
def art13MaySue (r today : Nat) (convened : Option Nat) (inspection : Option Nat) (decided : Option Nat) : Bool :=
  let lateConv := match convened with
    | some c => decide (r + 40 < c)
    | none => decide (r + 40 < today)
  let lateDec := match inspection with
    | none => false
    | some v => match decided with
      | some d => decide (art13DecisionDeadline v < d)
      | none => decide (art13DecisionDeadline v < today)
  lateConv || lateDec

/-- Source: DL 267/2002 [decreto] art. 13 n.ºs 2, 8 (vigor 2026-10-03). The approval lapses iff a
completion deadline `dl` was fixed, the works were not completed by it, and no extension was granted
on a reasoned request made before the deadline (an extension replaces `dl` by `newDl`). -/
def art13Lapses (dl : Option Nat) (completed : Option Nat)
    (extension : Option (Nat × Nat)) : Bool :=
  match dl with
  | none => false
  | some d =>
    let eff := match extension with
      | some (req, newDl) => if req < d then newDl else d
      | none => d
    match completed with
    | some c => decide (eff < c)
    | none => true

/-- Without a fixed completion period the approval never lapses under n.º 8. -/
theorem art13_no_deadline_no_lapse (c : Option Nat) (e : Option (Nat × Nat)) :
    art13Lapses none c e = false := rfl

/-- An extension requested on the deadline day itself is not «antes do respetivo termo». -/
theorem art13_extension_on_last_day_ignored (d c newDl : Nat) (h : d < c) :
    art13Lapses (some d) (some c) (some (d, newDl)) = true := by
  simp [art13Lapses, h]

/-! ### Chain to art. 13 n.º 6 -/

/-- Days of a fully compliant chain: application received `r`, dispatch to bodies `d`, opinions
deemed received `o`, initial-inspection convocation `c`, with suspension `s` under art. 10 n.º 3. -/
def chainCompliant (r d o c s : Nat) : Prop :=
  r ≤ d ∧ d ≤ art9DispatchDeadline r ∧ d ≤ o ∧ o ≤ art10OpinionDeadline d s ∧
  o ≤ c ∧ c ≤ art12InitialConvocationDeadline o none

/-- Without suspension, a licensor that meets every deadline convenes within the 40 days of art. 13 n.º 6. -/
theorem chain_meets_40 (r d o c : Nat) (h : chainCompliant r d o c 0) : c ≤ r + 40 := by
  unfold chainCompliant art9DispatchDeadline art8CheckDeadline art10OpinionDeadline
    art12InitialConvocationDeadline at h
  simp at h; omega

/-- The 40 days leave no slack: each step used to its limit reaches day 40 exactly. -/
theorem chain_40_tight (r : Nat) : chainCompliant r (r + 10) (r + 30) (r + 40) 0 := by
  unfold chainCompliant art9DispatchDeadline art8CheckDeadline art10OpinionDeadline
    art12InitialConvocationDeadline
  simp

/-- With a suspension of `s > 0` days, a compliant chain can convene after day 40; whether the
applicant may then sue depends on whether the 40 days of art. 13 n.º 6 are suspended too. -/
theorem chain_suspension_readings_differ (r s : Nat) (hs : 0 < s) :
    chainCompliant r (r + 10) (r + 30 + s) (r + 40 + s) s ∧
    art13MaySue r (r + 40 + s) (some (r + 40 + s)) none none = true := by
  refine ⟨?_, ?_⟩
  · unfold chainCompliant art9DispatchDeadline art8CheckDeadline art10OpinionDeadline
      art12InitialConvocationDeadline
    simp; omega
  · simp [art13MaySue]; omega

/-! ## Art. 14 — operating licence -/

/-- Source: DL 267/2002 [decreto] art. 14 n.º 1 (vigor 2026-10-03). Licence granted within 10 days of
the final inspection or of the imposed corrections (`s`). -/
def art14LicenceDeadline (s : Nat) : Nat := s + 10

/-- Source: DL 267/2002 [decreto] art. 14 n.ºs 2–3 (vigor 2026-10-03). A provisional licence (only in
justified cases) and each extension (only if duly justified) last no more than one year: periods given
as (start, end) dates. -/
def art14ProvisionalOk (justified : Bool) (initial : Date × Date)
    (extensions : List (Bool × Date × Date)) : Bool :=
  justified && decide (initial.2 ≤ Law.Prazos.addMonths initial.1 12) &&
  extensions.all (fun e => e.1 && decide (e.2.2 ≤ Law.Prazos.addMonths e.2.1 12))

/-- Source: DL 267/2002 [decreto] art. 14 n.ºs 6–7 (vigor 2026-10-03). On cessation, impediment or death
of the responsible technician, the holder communicates the new one within 15 days (`e` = event day);
not applicable to annex II installations (`none`). -/
def art14TechnicianDeadline (annexII : Bool) (e : Nat) : Option Nat :=
  if annexII then none else some (e + 15)

inductive TacitTrigger
  /-- n.º 1 period running from the final inspection / corrections on day `s` -/
  | licencePeriod (s : Nat)
  /-- fee document not issued within art. 12 n.º 12 (request on day `q`) -/
  | feeDocNotIssued (q : Nat)
  /-- final inspection not convened within art. 12 n.º 12 (payment on day `p`) -/
  | inspectionNotConvened (p : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 14 n.º 8 (vigor 2026-10-03). Day at whose end tacit approval
forms: end of the n.º 1 period, or 10 days after the end of the applicable art. 12 n.º 12 period. -/
def art14TacitDay : TacitTrigger → Nat
  | .licencePeriod s => art14LicenceDeadline s
  | .feeDocNotIssued q => art12FeeDocDeadline q + 10
  | .inspectionNotConvened p => art12FinalConvocationDeadline p + 10

/-- Source: DL 267/2002 [decreto] art. 14 n.ºs 4, 5, 7, 9 (vigor 2026-10-03). Tacit approval produces
effects only once the applicant has proved civil-liability insurance (n.º 4) and designated the
responsible technician with the term of responsibility (n.º 5, not applicable to annex II, n.º 7). -/
def tacitEffective (insured technicianDesignated annexII : Bool) : Bool :=
  insured && (annexII || technicianDesignated)

/-- Tacit approval needs insurance in every case. -/
theorem tacit_needs_insurance (t a : Bool) : tacitEffective false t a = false := by
  cases t <;> cases a <;> rfl

/-- Tacit approval through a non-issued fee document forms 20 days after the inspection request;
through a non-convened inspection, 30 days after payment. -/
theorem tacit_days (q p : Nat) :
    art14TacitDay (.feeDocNotIssued q) = q + 20 ∧ art14TacitDay (.inspectionNotConvened p) = p + 30 := by
  simp [art14TacitDay, art12FeeDocDeadline, art12FinalConvocationDeadline]

/-! ## Art. 15 — validity of the licence -/

structure LicenceState where
  /-- n.º 2 term from urban-planning constraints (as extended under n.º 3; `none` if never set or lifted under n.º 4) -/
  urbanTerm : Option Date
  /-- installation on public-domain land -/
  publicDomain : Bool
  /-- the private-use title of the public domain has ceased to have effect -/
  domainTitleCeased : Bool
  /-- revoked (n.º 6 or general law) -/
  revoked : Bool

/-- Source: DL 267/2002 [decreto] art. 15 n.ºs 1, 2, 4, 5 (vigor 2026-10-03). A licence does not lapse
with time, except at the urban-planning term (n.º 2), immediately on cessation of the public-domain
title (n.º 5), or by revocation. -/
def licenceInForce (s : LicenceState) (today : Date) : Bool :=
  !s.revoked && !(s.publicDomain && s.domainTitleCeased) &&
  (match s.urbanTerm with | none => true | some e => decide (today ≤ e))

/-- Source: DL 267/2002 [decreto] art. 15 n.º 6 (vigor 2026-10-03). Specific revocation grounds: false
data in the application, cessation of the facts justifying the licence, or serious violation of rules. -/
def art15RevocationGround (falseData factsCeased seriousViolation : Bool) : Bool :=
  falseData || factsCeased || seriousViolation

/-- Source: DL 267/2002 [decreto] art. 15 n.ºs 3–4 (vigor 2026-10-03). The constraint authority
communicates the change or cessation of the constraints within 30 days (`c` = day of the change). -/
def art15CommunicationDeadline (c : Nat) : Nat := c + 30

/-- Without an urban term, domain issue or revocation, a licence is in force at every date. -/
theorem licence_no_time_lapse (pd : Bool) (d : Date) :
    licenceInForce ⟨none, pd, false, false⟩ d = true := by
  cases pd <;> rfl

/-! ## Art. 16 — registration of changes -/

inductive Art16Event
  | productChange
  /-- suspension of activity, from `start` to `stop` -/
  | suspension (start stop : Date)
  | capacityReduction
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 16 n.º 1 a), c), d) (vigor 2026-10-03). Events that must be
registered: product change, suspension for more than one year, reduction of storage capacity. -/
def art16MustRegister : Art16Event → Bool
  | .productChange => true
  | .suspension a b => decide (Law.Prazos.addMonths a 12 < b)
  | .capacityReduction => true

/-- Source: DL 267/2002 [decreto] art. 16 n.ºs 1–2 (vigor 2026-10-03). The request is due within 30
days of the event (n.º 1, holder) or of the transfer/lease contract (n.º 2, new holder). -/
def art16RequestDeadline (e : Nat) : Nat := e + 30

/-- Source: DL 267/2002 [decreto] art. 16 n.º 4 (vigor 2026-10-03). A cessation communication is
complete only with the cancellation request and evidence of compliance with art. 21. -/
def art16CessationComplete (cancellationRequest art21Evidence : Bool) : Bool :=
  cancellationRequest && art21Evidence

/-- A suspension of exactly one year need not be registered; one day more must. -/
theorem art16_suspension_cliff :
    art16MustRegister (.suspension ⟨2025, 1, 1⟩ ⟨2026, 1, 1⟩) = false ∧
    art16MustRegister (.suspension ⟨2025, 1, 1⟩ ⟨2026, 1, 2⟩) = true := by decide

/-! ## Art. 19 — periodic inspections -/

inductive AnnexIIClass | A1 | A2 | A3 | B1 | B2
  deriving DecidableEq, Repr

inductive InstKind
  | annexI
  | annexII (c : AnnexIIClass)
  | other
  deriving DecidableEq, Repr

inductive Inspector | eicAuthorizedByDGEG | dgeg | licensingEntity | otherEntity
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 19 n.º 12 (vigor 2026-10-03). Classes B1 and B2 are outside art. 19. -/
def art19Applies : InstKind → Bool
  | .annexII .B1 | .annexII .B2 => false
  | _ => true

/-- Source: DL 267/2002 [decreto] art. 19 n.ºs 5, 8, 9 (vigor 2026-10-03). Who may carry out the periodic
inspection: DGEG for annex I (vistoria periódica); EIC authorized by DGEG otherwise; for classes A1–A3
also the licensing entity when an EIC cannot. -/
def art19MayInspect (k : InstKind) (eicPossible : Bool) : Inspector → Bool
  | .dgeg => k == .annexI
  | .eicAuthorizedByDGEG => k != .annexI && art19Applies k
  | .licensingEntity =>
      (k == .annexII .A1 || k == .annexII .A2 || k == .annexII .A3) && !eicPossible
  | .otherEntity => false

/-- Source: DL 267/2002 [decreto] art. 19 n.ºs 1, 4 (vigor 2026-10-03). Inspection every five years;
the certificate issued on `d` is valid for five years. -/
def art19CertificateExpiry (d : Date) : Date := Law.Prazos.addMonths d 60

/-- Source: DL 267/2002 [decreto] art. 19 n.º 4 (vigor 2026-10-03). The renewal request must be filed
at least 30 days before the certificate's end. -/
def art19RenewalTimely (expiry request : Date) : Bool := decide (request.toDays + 30 ≤ expiry.toDays)

/-- Source: DL 267/2002 [decreto] art. 19 n.º 10 (vigor 2026-10-03). Failure to present a valid
certificate is ground for temporary closure until it is presented. -/
def art19ClosureGround (k : InstKind) (validCertificate : Bool) : Bool :=
  art19Applies k && !validCertificate

/-- The licensing entity may inspect only A1–A3 installations, and only when no EIC can. -/
theorem art19_licensing_entity_fallback (k : InstKind) :
    art19MayInspect k true .licensingEntity = false := by
  cases k <;> simp [art19MayInspect]

/-! ## Art. 20 — precautionary measures -/

/-- Source: DL 267/2002 [decreto] art. 20 n.º 1 a) (vigor 2012-11-08). Preventive closure by sealing on
serious danger, lawful only for at most six months (`start` to `stop`). -/
def art20ClosureOk (seriousDanger : Bool) (start stop : Date) : Bool :=
  seriousDanger && decide (stop ≤ Law.Prazos.addMonths start 6)

/-- Source: DL 267/2002 [decreto] art. 20 n.º 2 (vigor 2012-11-08). Measures cease on the interested
party's request after an inspection shows the causes have ceased. -/
def art20Lift (requested inspectionShowsCeased : Bool) : Bool := requested && inspectionShowsCeased

/-- Six months from 31 August end on 28 February (non-leap year), per Código Civil month arithmetic. -/
theorem art20_month_end :
    art20ClosureOk true ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    art20ClosureOk true ⟨2025, 8, 31⟩ ⟨2026, 3, 1⟩ = false := by decide

/-! ## Art. 23 — payment -/

/-- Source: DL 267/2002 [decreto] art. 23 n.º 1 (vigor 2008-11-05). Fees and chargeable expenses are
paid within 30 days (`g` = day the payment slip is issued). -/
def art23PaymentDeadline (g : Nat) : Nat := g + 30

/-! ## Art. 26 — coimas -/

inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 26 n.º 1 (vigor 2026-10-03). Coima frame in cents:
250–3 740 € (natural persons), 3 740–44 890 € (legal persons). -/
def art26Frame : Offender → Nat × Nat
  | .natural => (25000, 374000)
  | .legal => (374000, 4489000)

/-- Source: DL 267/2002 [decreto] art. 26 n.ºs 1–2 (vigor 2026-10-03). A coima `c` (cents) is admissible:
within the frame; for negligence (punishable, n.º 2, no separate maximum) the maximum is halved
(RGCO art. 17 n.º 4, `Law.Coimas.n4Allows`). -/
def art26Admissible (o : Offender) (negligent : Bool) (c : Nat) : Prop :=
  (art26Frame o).1 ≤ c ∧ c ≤ (art26Frame o).2 ∧ (negligent = true → Law.Coimas.n4Allows (art26Frame o).2 c)

/-- Both frames lie within the RGCO art. 17 general limits. -/
theorem art26_within_rgco :
    Law.Coimas.rgcoMinNat ≤ (art26Frame .natural).1 ∧ (art26Frame .natural).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (art26Frame .legal).2 ≤ Law.Coimas.rgcoMaxLeg := by decide

/-- The two frames meet at 3 740 €: the natural-person maximum is the legal-person minimum. -/
theorem art26_frames_touch (c : Nat) :
    (art26Admissible .natural false c ∧ art26Admissible .legal false c) ↔ c = 374000 := by
  simp [art26Admissible, art26Frame]; omega

/-- For negligence the legal-person frame is 3 740 – 22 445 €, still non-empty. -/
theorem art26_negligent_legal (c : Nat) :
    art26Admissible .legal true c ↔ 374000 ≤ c ∧ c ≤ 2244500 := by
  simp [art26Admissible, art26Frame, Law.Coimas.n4Allows]; omega

/-! ## Art. 28 — destination of proceeds -/

inductive Authority | municipalPresident | dgegDirector
  deriving DecidableEq, Repr

/-- Source: DL 267/2002 [decreto] art. 28 n.ºs 1–2 (vigor 2026-10-03). Shares (milli-percent) of
(municipality, State, DGEG). -/
def art28Shares : Authority → Rate × Rate × Rate
  | .municipalPresident => (100000, 0, 0)
  | .dgegDirector => (0, 60000, 40000)

/-- Every split distributes exactly 100 % (the revoked alínea b) leaves no gap). -/
theorem art28_total (a : Authority) :
    (art28Shares a).1 + (art28Shares a).2.1 + (art28Shares a).2.2 = 100000 := by
  cases a <;> decide

/-! ## Art. 30 — accidents -/

/-- Source: DL 267/2002 [decreto] art. 30 n.º 1 (vigor 2026-10-03). The licence holder communicates an
accident to the licensor within 24 hours (`h` = hour of the accident, in hours). -/
def art30CommunicationDeadlineHours (h : Nat) : Nat := h + 24

/-- Source: DL 267/2002 [decreto] art. 30 n.º 2 (vigor 2026-10-03). The register is communicated to
DGEG every semester: number of communications due in `semesters` semesters. -/
def art30DgegCommunications (semesters : Nat) : Nat := semesters

/-- Source: DL 267/2002 [decreto] art. 30 n.ºs 1, 3 (vigor 2026-10-03). An event triggers the duty to
communicate (and the licensor's immediate information of IGAMAOT) iff it is an accident (art. 3 a)). -/
def art30MustCommunicate (unforeseen inInstallation riskOrHarm : Bool) (ph : FuelPhase) (spill : Nat) : Bool :=
  isAccident unforeseen inInstallation riskOrHarm ph spill

/-! ## Art. 33 — third-party complaints -/

/-- Source: DL 267/2002 [decreto] art. 33 n.º 1 (vigor 1900-01-01). A body receiving a complaint on day
`r` transmits it with its opinion to the licensor within 10 days. -/
def art33TransmitDeadline (r : Nat) : Nat := r + 10

/-- Source: DL 267/2002 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Consulted bodies give their opinion
within at most 30 days of consultation `c`. -/
def art33OpinionDeadline (c : Nat) : Nat := c + 30

/-- Source: DL 267/2002 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Decision within at most 30 days of
receipt of the opinions `o`. -/
def art33DecisionDeadline (o : Nat) : Nat := o + 30

/-- A complaint lodged with the licensor, which consults on the day of receipt, is decided at the latest
60 days later. -/
theorem art33_max_direct (r : Nat) : art33DecisionDeadline (art33OpinionDeadline r) = r + 60 := by
  simp [art33DecisionDeadline, art33OpinionDeadline]

end Law.Acts.DL_267_2002.P007
