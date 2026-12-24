import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 108/2018 (proteção contra radiações ionizantes), batch 002

## Articles formalized
Art. 34, 35, 37, 38, 39, 41 (licensing and registo procedure: deadlines, start conditions, validity, renewal,
suspension, revocation, lapse); art. 45, 46, 47, 49 (sealed sources: Folha de Registo, caução, transfer, titular duties);
art. 59 (share of fees going to the Fundo Ambiental); art. 63, 66, 67, 68 (protection of exposed workers, age limit,
dose limits for workers, apprentices and students); art. 71, 72 (dose restrictions); art. 73, 74, 75, 76 (category A/B,
individual monitoring, records and the central dose register); art. 78 (zones); art. 84 (aircrew); art. 86 (medical
classification and appeal).

## Modelling choices and readings
* General rule, art. 189 (vigor 1900-01-01): «Os prazos previstos no presente decreto-lei contam-se
  nos termos previstos no Código do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87, the
  day of the event is not counted (b)), the period is suspended on Saturdays, Sundays and holidays
  (c)) unless it has more than six months (d)), and an end on a day on which the service is closed
  moves to the next working day (f)).
* So the periods in days are counted by `cpaEnd C false` from the day of the trigger, and every day
  is a day index on the calendar `C`. The notices of 35 n.º 6 a), 37 n.º 4 and 39 n.º 1 ("dias
  antes", "antecedência") count the same days, back from the expiry or the visit, whose day is not
  counted; the day of the filing can be one of them. There is no transfer. The inventory of 49
  n.º 1 b) has a fixed last day, 31 January, and only the transfer acts on it.
* The other times are not periods for an act before a service, so their end is not transferred and
  may be a Sunday or a holiday: the validity of the registo and of the licence (35 n.º 5, 38 n.º 2
  h)), the year to start the practice (35 n.º 8 a), 41 n.º 5) and the keeping of records (75, 76).
  All have more than six months. The yearly review of 78 n.º 5 is a frequency. "Imediatamente" (49)
  is no period.
* Art. 34 n.º 2, «não junte os elementos solicitados»: only what is delivered from the
  notification on answers it (`art34n2Rejected`), because the elements are those that the
  notification asks for. The alternative is that an applicant who had already joined them did not
  fail to do so.
* Doses are natural numbers of microsievert (1 mSv = 1000 uSv) per year; equivalent doses likewise.
* "Um ano" and "cinco anos" in dates use `addYears`, which keeps month and day; 29 February maps to 28 February
  (the text does not say).
* Art. 34 n.º 1: when the application does not conform, the despacho is a convite (a) if the defect can be cured and an
  indeferimento liminar (b) if it cannot; this correspondence is the natural reading of "insuscetível de suprimento".
* Art. 35 n.º 4 a): "20 dias após a submissão" is read as: the start is allowed only once the 20 days of art. 34 n.º 1
  have run, i.e. strictly after day 20. Art. 35 n.º 1 and 2: the 30 days run from day 20 (no convite) or from the
  applicant's answer (convite).
* Art. 38 n.º 1: the three triggers are successive events; when several apply the period is read as running from the
  latest (the decision cannot precede the last step). `art38_trigger_readings_differ` shows the case where reading it as
  the earliest gives a different deadline.
* Art. 39 n.º 4: the 60 days run from the application or, if the authority holds a vistoria, from the vistoria.
* Art. 41 n.º 1 ("pode") is discretionary, n.º 4 ("é ... revogada quando") is read as mandatory when a ground is met;
  facts such as "significativos efeitos negativos" are Bool inputs.
* Art. 46: amounts are exact, in units of 10^-5 cent (`Law.scaled`); the text gives no rounding rule. The acquisition
  cost is a parameter; the caução is per source.
* Art. 67 n.º 3: the five-year window is supplied by the caller (the text does not say which five consecutive years
  among those containing the exceedance). Art. 67 n.º 4 a): either 20 mSv in the year, or 100 mSv over five consecutive
  years with no year above 50 mSv.
* Art. 68 n.º 4: the limits of art. 65 (members of the public) are outside this batch and are a parameter.
* Art. 71/72: "não excedam 30 %" is at most 30 % of the limit, compared quantity by quantity. Art. 72 n.º 1: the
  restrictions of all authorised practices affecting the same individual are read as having to sum to at most the limit.
* Art. 73: potential exposures (n.º 2) are added to the expected normal doses before applying the thresholds of n.º 1 a).
* Art. 75 n.º 5 / art. 76 n.º 3: the record is kept until the later of the worker's 75th birthday (or the date he or she
  would have turned 75) and 40 years after the end of the exposing activity.
* Art. 78 n.º 2: a zona controlada uses doses that are "possíveis", a zona vigiada doses that are "prováveis"; both are
  inputs. "Três décimas de um dos limites" of art. 67 is read against the annual limits (effective 20 mSv, lens 20 mSv,
  skin and extremities 500 mSv). Where both apply the controlled zone prevails (the stricter classification).
* Art. 84: the 1 mSv trigger is strict ("superior a").
* Art. 86 n.º 5: additional examinations suspend the 30-day period; the working days of suspension
  are added to the 30.
* Judgment facts (adequacy, relevance, "significativos") are Bool inputs, never decided here.

## Observation (not claimed as a finding)
`lens_controlled_below_supervised`: with the annual lens limit of 20 mSv, three tenths is 6 mSv, below the 15 mSv that
defines a zona vigiada for the lens; so for the lens the zona vigiada criterion is never the operative one
(`lens_supervised_implies_controlled`). This is how the underlying directive is built and the text does not say whether
the classes are exclusive, so it is not reported as an error.

## Findings
* `art75_n6_cites_81_not_91` (art. 75): a wrong cross-reference. N.º 3 b) lists the exposures of
  «artigos 82.º, 91.º e 129.º», while n.º 6 lists «82.º, 81.º, 129.º, 147.º e 149.º». Art. 81 is the
  radiological control of the workplace and describes no exposure; art. 91 (special-licence
  exposures) does. The slip has no effect on those exposures: art. 91 n.º 2 f) itself orders that
  their doses «são registadas separadamente na ficha médica referida no artigo 88.º e no registo
  individual referido no artigo 75.º».
* `apprentice_16_18_gap` (art. 63, 66, 68): depends on the reading. Art. 63 n.º 2 makes the
  «condições de exposição e a proteção operacional dos aprendizes e estudantes com idade entre 16 e
  18 anos» equivalent to those of category B, but art. 66 lets an under-18 be exposed only through
  art. 68 n.º 2, and art. 68 n.º 2 (and art. 73 n.º 3) speak only of «estudantes».
  - art. 63 n.º 2 describes apprentices who can be exposed: no other article lets them be, so an
    apprentice aged 16 or 17 has the conditions of category B and may not be assigned to exposure;
  - the rules add up: the young apprentice is not an exposed worker, has the limits of the public
    (art. 68 n.º 4) and, when present, the operational protection of category B. No defect.

## Left out
Art. 37 n.os 1, 2, 3, 5, 6, 8 (technical assessment, auto content), art. 38 n.º 2 i), art. 45 and 49 duties that turn on
"regularmente", "adequadas" and similar; art. 59 n.º 1 (who bears costs); art. 63 n.º 1 measures themselves (only
whether they are all in place); art. 75 n.º 3, 4; art. 76 n.os 1, 2, 4 to 7 (organisation of the register); art. 78 n.os 1, 3,
4; art. 84 n.º 1; art. 86 n.os 3 (only who designates), 6.
-/

namespace Law.Acts.DL_108_2018.P002

open Law
open Law.Prazos (Cal cpaEnd roll addC addC_mono_s roll_mono)

/-! ## Shared helpers -/

/-- Same month and day `n` years later; 29 February becomes 28 February. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, if t.m = 2 ∧ t.d = 29 then 28 else t.d⟩

/-- Source: DL 108/2018 [decreto] art. 189 (vigor 1900-01-01). At least `days` days of the CPA from
`first`, included if it is a working day, to the eve of `last`: the notice required before an expiry
or a visit. -/
def filedAtLeastDaysBefore (C : Cal) (first last : Date) (days : Nat) : Bool :=
  decide (addC C.biz (first.toDays - 1) days < last.toDays)

/-- Annual doses in microsievert (effective and the three equivalent doses). -/
structure AnnualDoses where
  effective : Nat := 0
  lens : Nat := 0
  skin : Nat := 0
  extremities : Nat := 0
  deriving DecidableEq, Repr

inductive Category | A | B
  deriving DecidableEq, Repr

/-- A person for the purposes of the age rules. -/
structure Person where
  age : Nat
  isApprentice : Bool := false
  isStudent : Bool := false

/-! ## Art. 34: procedure -/

inductive Despacho | convite | indeferimentoLiminar
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 34 n.º 1 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
Last day for the despacho: 20 days from the submission. -/
def art34n1Deadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 20

/-- Source: DL 108/2018 [decreto] art. 34 n.º 1 (vigor 2024-01-01). Kind of despacho: convite if the defect can be cured (a), indeferimento liminar if not (b). -/
def art34n1Kind (correctable : Bool) : Despacho :=
  if correctable then .convite else .indeferimentoLiminar

/-- Source: DL 108/2018 [decreto] art. 34 n.º 1 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
A non-conforming application requires, within 20 days of submission, the despacho of the right kind.
-/
def art34n1Complied (C : Cal) (conforms correctable : Bool) (submitted : Nat)
    (issued : Option (Despacho × Nat)) : Bool :=
  conforms ||
    match issued with
    | none => false
    | some (k, day) =>
      decide (submitted ≤ day) && decide (day ≤ art34n1Deadline C submitted) &&
        decide (k = art34n1Kind correctable)

/-- Source: DL 108/2018 [decreto] art. 34 n.º 2 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
After a convite the application is rejected if the elements are not delivered within 60 days of the
notification (`notified`), or are delivered deficiently. What was delivered before the notification
does not answer it. -/
def art34n2Rejected (C : Cal) (invited : Bool) (notified : Nat) (deliveredDay : Option Nat)
    (deficient : Bool) (today : Nat) : Bool :=
  invited &&
    match deliveredDay.filter (notified ≤ ·) with
    | none => decide (cpaEnd C false notified 60 < today)
    | some d => decide (cpaEnd C false notified 60 < d) || deficient

/-- Source: DL 108/2018 [decreto] art. 34 n.º 3 (vigor 2024-01-01). For licensed practices, activity may start only after the licence is issued and notified. -/
def art34n3MayStartLicensed (licenceIssued licenceNotified : Bool) : Bool :=
  licenceIssued && licenceNotified

/-! ## Art. 35: registo -/

/-- Source: DL 108/2018 [decreto] art. 35 n.os 1 and 2 (vigor 2024-01-01) and art. 189 (vigor
1900-01-01). Last day to make the inscription and notify the number: 30 days after the end of the
period of art. 34 n.º 1, or after the applicant's answer to a convite. -/
def art35n1Deadline (C : Cal) (invited : Bool) (submitted responseDay : Nat) : Nat :=
  cpaEnd C false (if invited then responseDay else art34n1Deadline C submitted) 30

/-- Source: DL 108/2018 [decreto] art. 35 n.º 3 (vigor 2024-01-01). The elements the inscription must contain. -/
structure InscriptionContent where
  nameAndSeat : Bool := false
  practiceAndLocation : Bool := false
  operatingLimitsAndConditions : Bool := false
  radiationProtectionDelegate : Bool := false
  designCharacteristics : Bool := false

/-- Source: DL 108/2018 [decreto] art. 35 n.º 3 a) to e) (vigor 2024-01-01). The inscription is complete only if all five elements are present. -/
def art35n3Complete (c : InscriptionContent) : Bool :=
  c.nameAndSeat && c.practiceAndLocation && c.operatingLimitsAndConditions && c.radiationProtectionDelegate
    && c.designCharacteristics

/-- Source: DL 108/2018 [decreto] art. 35 n.º 4 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
The practice may start (a) once the 20 days after submission have run if no convite or indeferimento
liminar was issued in time, (b) otherwise after the inscription date notified by the authority, for
an inscription not earlier than the submission. -/
def art35n4MayStart (C : Cal) (submitted : Nat) (despachoIssuedInTime : Bool)
    (inscriptionDay : Option Nat) (today : Nat) : Bool :=
  if despachoIssuedInTime then
    match inscriptionDay with
    | none => false
    | some d => decide (submitted ≤ d) && decide (d < today)
  else decide (art34n1Deadline C submitted < today)

/-- Source: DL 108/2018 [decreto] art. 35 n.º 5 (vigor 2024-01-01). The registo is valid for five years: last day of validity counted from the inscription date. -/
def art35n5Expiry (inscription : Date) : Date := addYears inscription 5

/-- Source: DL 108/2018 [decreto] art. 35 n.º 6 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
A renewal request is regular if filed at least 60 days before the expiry (a) and instructed with the
elements of art. 32 (b). -/
def art35n6RenewalRegular (C : Cal) (filing expiry : Date) (instructedWithArt32 : Bool) : Bool :=
  filedAtLeastDaysBefore C filing expiry 60 && instructedWithArt32

/-- Source: DL 108/2018 [decreto] art. 35 n.º 7 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
Automatic renewal: no decision within 60 days of the submission, request filed in time and no
changes to the installation or equipment. -/
def art35n7AutoRenewed (C : Cal) (submitted : Nat) (decisionDay : Option Nat) (today : Nat)
    (filedInTime changed : Bool) : Bool :=
  let deadline := cpaEnd C false submitted 60
  let decidedInTime :=
    match decisionDay with
    | none => false
    | some d => decide (submitted ≤ d) && decide (d ≤ deadline)
  decide (deadline < today) && !decidedInTime && filedInTime && !changed

/-- Source: DL 108/2018 [decreto] art. 35 n.º 8 (vigor 2024-01-01). The registo may be suspended when the practice was not started one year after notification (a), the operation does not match the registo (b) or inspection conditions were not implemented (c). -/
def art35n8MaySuspend (notified today : Date) (started nonConforming conditionsNotImplemented : Bool) : Bool :=
  (!started && decide (addYears notified 1 < today)) || nonConforming || conditionsNotImplemented

/-- Source: DL 108/2018 [decreto] art. 35 n.º 9 (vigor 2024-01-01). A modification of the registered practice follows the procedure of art. 40, on pain of lapse of the registo. -/
def art35n9Lapses (modified followedArt40 : Bool) : Bool := modified && !followedArt40

/-! ## Art. 37: safety assessment -/

/-- Source: DL 108/2018 [decreto] art. 37 n.º 4 and art. 189 (vigor 1900-01-01). The vistoria date
must be communicated at least two days ahead. -/
def art37n4NoticeOk (C : Cal) (communicated vistoria : Date) : Bool :=
  filedAtLeastDaysBefore C communicated vistoria 2

/-- A visit announced on Sunday, 2 March 2025, can be on Wednesday and not on Tuesday, which has
only Monday before it. Announced on Monday, it can also be on Wednesday. -/
theorem vistoria_anunciada_ao_domingo :
    art37n4NoticeOk Law.Prazos.pt ⟨2025, 3, 2⟩ ⟨2025, 3, 4⟩ = false ∧
      art37n4NoticeOk Law.Prazos.pt ⟨2025, 3, 2⟩ ⟨2025, 3, 5⟩ = true ∧
      art37n4NoticeOk Law.Prazos.pt ⟨2025, 3, 3⟩ ⟨2025, 3, 5⟩ = true := by
  decide +kernel

/-- Source: DL 108/2018 [decreto] art. 37 n.º 7 and art. 189 (vigor 1900-01-01). The applicant has
10 days from the communication of the results to respond. -/
def art37n7ResponseInTime (C : Cal) (communicated response : Nat) : Bool :=
  decide (communicated ≤ response) && decide (response ≤ cpaEnd C false communicated 10)

/-! ## Art. 38: licensing decision -/

/-- Source: DL 108/2018 [decreto] art. 38 n.º 1 and art. 189 (vigor 1900-01-01). Deadline for the
final decision: 30 days from the latest of the applicable triggers (assessment communicated,
documents delivered, end of the corrective period); `none` if no trigger occurred. -/
def art38n1Deadline (C : Cal) (triggerDays : List Nat) : Option Nat :=
  match triggerDays.max? with
  | none => none
  | some m => some (cpaEnd C false m 30)

/-- Source: DL 108/2018 [decreto] art. 38 n.º 1 and art. 189 (vigor 1900-01-01). The alternative
reading: the 30 days run from the earliest trigger. -/
def art38n1DeadlineEarliest (C : Cal) (triggerDays : List Nat) : Option Nat :=
  match triggerDays.min? with
  | none => none
  | some m => some (cpaEnd C false m 30)

/-- Content of a licence. -/
structure LicenceContent where
  holder : Bool := false
  legalResponsibilities : Bool := false
  location : Bool := false
  technicalResponsibles : Bool := false
  operatingLimits : Bool := false
  specificConditions : Bool := false
  dischargeLimitsApplicable : Bool := false
  dischargeLimits : Bool := false
  issueDate : Option Date := none
  expiryDate : Option Date := none
  otherElementsRelevant : Bool := false
  otherElementsIncluded : Bool := false

/-- Source: DL 108/2018 [decreto] art. 38 n.º 2 h) (vigor 1900-01-01). Issue date and validity present, validity not beyond five years. -/
def art38n2hOk (c : LicenceContent) : Bool :=
  match c.issueDate, c.expiryDate with
  | some i, some e => decide (e ≤ addYears i 5)
  | _, _ => false

/-- Source: DL 108/2018 [decreto] art. 38 n.º 2 (vigor 1900-01-01). A licence must include items a) to f), h), g) when applicable and i) whenever the authority finds other elements relevant. -/
def art38n2Complete (c : LicenceContent) : Bool :=
  c.holder && c.legalResponsibilities && c.location && c.technicalResponsibles && c.operatingLimits
    && c.specificConditions && (!c.dischargeLimitsApplicable || c.dischargeLimits) && art38n2hOk c
    && (!c.otherElementsRelevant || c.otherElementsIncluded)

/-! ## Art. 39: renewal of the licence -/

/-- Source: DL 108/2018 [decreto] art. 39 n.º 1 and art. 189 (vigor 1900-01-01). The renewal request
is filed at least 60 days before the licence expires. -/
def art39n1FiledInTime (C : Cal) (filing expiry : Date) : Bool :=
  filedAtLeastDaysBefore C filing expiry 60

/-- Source: DL 108/2018 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The request is a requerimento with the elements of art. 33. -/
def art39n2Instructed (requerimento elementsOfArt33 : Bool) : Bool := requerimento && elementsOfArt33

/-- Source: DL 108/2018 [decreto] art. 39 n.º 3 (vigor 1900-01-01). A document that instructed the previous request and is still valid need not be filed again. -/
def art39n3MustFileAgain (instructedPrevious stillValid : Bool) : Bool := !(instructedPrevious && stillValid)

/-- Source: DL 108/2018 [decreto] art. 39 n.º 4 and art. 189 (vigor 1900-01-01). Renewal decision
deadline: 60 days from the request, or from the vistoria if one is held. -/
def art39n4Deadline (C : Cal) (requested : Nat) (vistoriaDay : Option Nat) : Nat :=
  cpaEnd C false (vistoriaDay.getD requested) 60

/-- Source: DL 108/2018 [decreto] art. 39 n.º 6 (vigor 1900-01-01). An unfavourable decision must be accompanied by a corrective period or a notification to request an alteration under art. 40. -/
def art39n6Complied (favourable correctivePeriodFixed alterationRequested : Bool) : Bool :=
  favourable || correctivePeriodFixed || alterationRequested

/-! ## Art. 41: suspension, revocation, lapse -/

/-- Source: DL 108/2018 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Grounds for suspension: inspection conditions not implemented (a) or the operation does not conform to the licensed project (b). -/
def art41n2MaySuspend (conditionsNotImplemented nonConforming : Bool) : Bool :=
  conditionsNotImplemented || nonConforming

/-- Source: DL 108/2018 [decreto] art. 41 n.º 3 (vigor 1900-01-01). A suspension lasts as long as the facts that caused it persist. -/
def art41n3SuspensionContinues (factsPersist : Bool) : Bool := factsPersist

/-- Source: DL 108/2018 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Grounds for (total or partial) revocation, a) to e); the licence "é revogada" when any holds. -/
def art41n4Revoked (unmitigableNegativeEffects repeatedBreach preventiveMeasuresNotAssured prohibitedOperations unlicensedOperations : Bool) : Bool :=
  unmitigableNegativeEffects || repeatedBreach || preventiveMeasuresNotAssured || prohibitedOperations || unlicensedOperations

/-- Source: DL 108/2018 [decreto] art. 41 n.º 5 (vigor 1900-01-01). The licence lapses if the practice is not started within one year of issue, or at the expiry date. -/
def art41n5Lapsed (issue expiry today : Date) (start : Option Date) : Bool :=
  let notStartedInTime :=
    match start with
    | none => true
    | some s => decide (addYears issue 1 < s)
  (decide (addYears issue 1 < today) && notStartedInTime) || decide (expiry ≤ today)

/-! ## Art. 45 to 47, 49: sealed sources -/

/-- Source: DL 108/2018 [decreto] art. 45 n.os 1 and 3 (vigor 2024-01-01). A prior Folha de Registo Normalizada is required for holding a sealed source (or equipment incorporating it) above the exemption level, except permanent brachytherapy implants. -/
def art45FolhaRequired (isSealedSourceOrEquipment : Bool) (activityBq exemptionLevelBq : Nat) (permanentBrachytherapyImplant : Bool) : Bool :=
  isSealedSourceOrEquipment && decide (exemptionLevelBq < activityBq) && !permanentBrachytherapyImplant

/-- Elements accompanying the Folha de Registo Normalizada. -/
structure Art45Annex where
  drawingsNeeded : Bool := false
  drawings : Bool := false
  disposalArrangements : Bool := false
  accessPrevention : Bool := false
  cautionProof : Bool := false
  insuranceApplicable : Bool := false
  insurancePolicy : Bool := false

/-- Source: DL 108/2018 [decreto] art. 45 n.º 2 (vigor 2024-01-01). The annex is complete: drawings when the complexity justifies, disposal arrangements, access prevention, proof of caução, insurance policy when applicable. -/
def art45n2Complete (a : Art45Annex) : Bool :=
  (!a.drawingsNeeded || a.drawings) && a.disposalArrangements && a.accessPrevention && a.cautionProof
    && (!a.insuranceApplicable || a.insurancePolicy)

/-- Source: DL 108/2018 [decreto] art. 45 n.º 4 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
The holder reports the date of receipt of the sources within 10 days of receipt. -/
def art45n4ReportInTime (C : Cal) (received reported : Nat) : Bool :=
  decide (received ≤ reported) && decide (reported ≤ cpaEnd C false received 10)

/-- A sealed source or equipment for the caução. -/
structure SourceCost where
  cost : Cents
  /-- the source's cost can be separated from the equipment in which it is incorporated -/
  separable : Bool

/-- Source: DL 108/2018 [decreto] art. 46 n.os 1 and 2 (vigor 1900-01-01). Caução per source: 10 % of the source's cost, or 5 % of the equipment's cost if the two cannot be separated (units of 10^-5 cent). -/
def art46CautionScaled (s : SourceCost) : Int :=
  scaled s.cost (if s.separable then 10000 else 5000)

/-- Source: DL 108/2018 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Total caução for a list of sources. -/
def art46TotalScaled (l : List SourceCost) : Int := (l.map art46CautionScaled).foldl (· + ·) 0

/-- Source: DL 108/2018 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The caução is provided at the latest when the source enters national territory. -/
def art46n1Timely (provisionDay entryDay : Nat) : Bool := decide (provisionDay ≤ entryDay)

/-- Source: DL 108/2018 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The caução is returned when the holder proves the source was returned to the supplier or transferred to another holder. -/
def art46n3Refundable (returnedToSupplier transferred : Bool) : Bool := returnedToSupplier || transferred

/-- Source: DL 108/2018 [decreto] art. 47 n.º 2 (vigor 1900-01-01). The transferee's caução equals the transferor's, whatever the contract type. -/
def art47n2TransfereeCaution (transferorCaution : Int) : Int := transferorCaution

/-- Source: DL 108/2018 [decreto] art. 47 n.º 3 and art. 189 (vigor 1900-01-01). The release of the
transferor's caução is due within 30 days of the transfer, and not before it. -/
def art47n3ReleaseInTime (C : Cal) (transferDay releaseDay : Nat) : Bool :=
  decide (transferDay ≤ releaseDay) && decide (releaseDay ≤ cpaEnd C false transferDay 30)

/-- Source: DL 108/2018 [decreto] art. 49 n.º 1 b) and art. 189 (vigor 1900-01-01). Last day to send
the inventory of a year: 31 January of the following year, or the next working day if the
authority's service is closed then. -/
def art49n1bDeadline (C : Cal) (inventoryYear : Nat) : Nat :=
  roll C.opn (Date.toDays ⟨inventoryYear + 1, 1, 31⟩)

/-- Source: DL 108/2018 [decreto] art. 49 n.º 1 b) and art. 189 (vigor 1900-01-01). The inventory is
sent on time if on or before the deadline. -/
def art49n1bInTime (C : Cal) (inventoryYear : Nat) (sent : Date) : Bool :=
  decide (sent.toDays ≤ art49n1bDeadline C inventoryYear)

/-- Source: DL 108/2018 [decreto] art. 49 n.º 1 f) and i) (vigor 1900-01-01). Loss, theft, unauthorised use, incident or accident must be notified "imediatamente", read as zero elapsed days. -/
def art49n1fiImmediate (elapsedDays : Nat) : Bool := decide (elapsedDays = 0)

/-- Source: DL 108/2018 [decreto] art. 49 n.º 1 h) (vigor 1900-01-01). Before transferring a source the holder must confirm that the new holder is licensed. -/
def art49n1hMayTransfer (newHolderLicensed : Bool) : Bool := newHolderLicensed

/-- Source: DL 108/2018 [decreto] art. 49 n.º 1 g) (vigor 1900-01-01). A disused source must be returned to the supplier, transferred to a new holder or classified as radioactive waste. -/
def art49n1gDisposed (returned transferred classifiedAsWaste : Bool) : Bool := returned || transferred || classifiedAsWaste

/-- Source: DL 108/2018 [decreto] art. 49 n.º 2 (vigor 1900-01-01). The information on the inventory (a) and on incidents (i) must include photographs of the source, container, transport packaging and device. -/
def art49n2PhotosRequired (isInventoryOrIncidentInformation : Bool) : Bool := isInventoryOrIncidentInformation

/-! ## Art. 59: Fundo Ambiental -/

/-- Source: DL 108/2018 [decreto] art. 59 n.º 2 (vigor 1900-01-01). 10 % of the fees collected by the authority revert to the Fundo Ambiental (units of 10^-5 cent). -/
def art59n2ShareScaled (fees : Cents) : Int := scaled fees 10000

/-- The Fundo share never exceeds the fees collected (for non-negative fees). -/
theorem art59_share_le (fees : Int) (h : 0 ≤ fees) : art59n2ShareScaled fees ≤ scaled fees 100000 := by
  unfold art59n2ShareScaled scaled
  have := Int.mul_le_mul_of_nonneg_left (show (10000 : Int) ≤ 100000 by decide) h
  exact this

/-! ## Art. 63, 66: operational protection and age -/

/-- The six bases of operational protection. -/
structure ProtectionBasis where
  priorSafetyAssessment : Bool := false
  optimisation : Bool := false
  classification : Bool := false
  controlAndMonitoring : Bool := false
  healthSurveillance : Bool := false
  educationAndTraining : Bool := false

/-- Source: DL 108/2018 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Operational protection rests on all six bases a) to f). -/
def art63n1Complete (b : ProtectionBasis) : Bool :=
  b.priorSafetyAssessment && b.optimisation && b.classification && b.controlAndMonitoring && b.healthSurveillance
    && b.educationAndTraining

/-- Source: DL 108/2018 [decreto] art. 63 n.os 2 and 3 (vigor 1900-01-01). Apprentices and students aged 16 to 17 are treated as category B; external workers are covered like any other. -/
def art63n2Category (p : Person) : Option Category :=
  if (p.isApprentice || p.isStudent) && decide (16 ≤ p.age) && decide (p.age < 18) then some .B else none

/-- Source: DL 108/2018 [decreto] art. 66 (vigor 1900-01-01). Under 18, a person may be assigned a function making him or her an exposed worker only as a student aged 16 or more required to use sources (art. 68 n.º 2). -/
def art66MayBeAssignedExposed (p : Person) (requiredToUseSources : Bool) : Bool :=
  decide (18 ≤ p.age) || (p.isStudent && requiredToUseSources && decide (16 ≤ p.age))

/-- Finding that depends on the reading: an apprentice aged 17 is given category B protection by
art. 63 n.º 2 but may not be assigned to exposure by art. 66 (art. 68 n.º 2 speaks only of students,
so the limits are those of the public, n.º 4). A defect only if art. 63 n.º 2 is about apprentices
who can be exposed. -/
theorem apprentice_16_18_gap :
    let p : Person := { age := 17, isApprentice := true }
    art63n2Category p = some .B ∧ art66MayBeAssignedExposed p true = false := by
  decide

/-! ## Art. 67, 68: dose limits -/

/-- Source: DL 108/2018 [decreto] art. 67 n.º 2 (vigor 1900-01-01). Annual effective dose limit for exposed workers: 20 mSv. -/
def workerEffectiveLimit : Nat := 20000

/-- Source: DL 108/2018 [decreto] art. 67 n.º 4 (vigor 1900-01-01). Annual equivalent dose limits: lens 20 mSv, skin and extremities 500 mSv. -/
def workerLensAnnualLimit : Nat := 20000
def workerSkinLimit : Nat := 500000
def workerExtremitiesLimit : Nat := 500000

/-- Source: DL 108/2018 [decreto] art. 67 n.º 1 (vigor 1900-01-01). The dose counted against the limits is the sum of the annual occupational exposures of all authorised practices, radon at workplaces and other existing-exposure situations; emergency exposure (art. 128) is not counted. -/
def art67n1CountedDose (practices : List Nat) (radonAtWork existingSituations _emergency : Nat) : Nat :=
  practices.foldl (· + ·) 0 + radonAtWork + existingSituations

/-- Source: DL 108/2018 [decreto] art. 67 n.os 2 and 3 (vigor 1900-01-01). Effective dose of a year: at most 20 mSv, or up to 50 mSv if the authority authorises and the average of the five consecutive years of `window` is at most 20 mSv (sum at most 100 mSv). -/
def art67EffectiveOk (authorised : Bool) (current : Nat) (window : List Nat) : Bool :=
  decide (current ≤ workerEffectiveLimit)
    || (authorised && decide (current ≤ 50000) && decide (window.length = 5)
        && decide (window.foldl (· + ·) 0 ≤ 5 * workerEffectiveLimit))

/-- Source: DL 108/2018 [decreto] art. 67 n.º 4 a) (vigor 1900-01-01). Lens: 20 mSv in each year, or 100 mSv over five consecutive years with no year above 50 mSv. -/
def art67n4aLensOk (window : List Nat) : Bool :=
  window.all (fun x => decide (x ≤ workerLensAnnualLimit))
    || (decide (window.length = 5) && decide (window.foldl (· + ·) 0 ≤ 100000) && window.all (fun x => decide (x ≤ 50000)))

/-- Source: DL 108/2018 [decreto] art. 67 n.º 4 b) and c) (vigor 1900-01-01). Skin (averaged over 1 cm²) and extremities: 500 mSv per year each. -/
def art67n4bcOk (skin extremities : Nat) : Bool :=
  decide (skin ≤ workerSkinLimit) && decide (extremities ≤ workerExtremitiesLimit)

/-- No year can exceed 50 mSv effective dose, whatever the authorisation. -/
theorem art67_effective_cap (a : Bool) (c : Nat) (w : List Nat) (h : art67EffectiveOk a c w = true) : c ≤ 50000 := by
  unfold art67EffectiveOk workerEffectiveLimit at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Exceeding 20 mSv in a year is possible only with authorisation. -/
theorem art67_exceedance_needs_authorisation (c : Nat) (w : List Nat) (h : 20000 < c) :
    art67EffectiveOk false c w = false := by
  unfold art67EffectiveOk workerEffectiveLimit
  simp
  omega

theorem sum_le_of_all_le (l : List Nat) (k : Nat) (h : l.all (fun x => decide (x ≤ k)) = true) :
    l.foldl (· + ·) 0 ≤ l.length * k := by
  have key : ∀ (l : List Nat) (acc : Nat), l.all (fun x => decide (x ≤ k)) = true →
      l.foldl (· + ·) acc ≤ acc + l.length * k := by
    intro l
    induction l with
    | nil => intro acc _; simp
    | cons x xs ih =>
      intro acc hx
      simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hx
      have := ih (acc + x) hx.2
      simp only [List.foldl_cons, List.length_cons]
      have : (xs.length + 1) * k = xs.length * k + k := by rw [Nat.add_mul]; simp
      omega
  have := key l 0 h
  simpa using this

/-- The annual 20 mSv alternative for the lens adds nothing over five years: a five-year window with every year at most
20 mSv already satisfies the 100 mSv / 50 mSv alternative. -/
theorem lens_annual_subsumed (w : List Nat) (hl : w.length = 5) (h : w.all (fun x => decide (x ≤ 20000)) = true) :
    (decide (w.length = 5) && decide (w.foldl (· + ·) 0 ≤ 100000) && w.all (fun x => decide (x ≤ 50000))) = true := by
  have hs := sum_le_of_all_le w 20000 h
  have h50 : w.all (fun x => decide (x ≤ 50000)) = true := by
    simp only [List.all_eq_true, decide_eq_true_eq] at h ⊢
    intro x hx; have := h x hx; omega
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨hl, ?_⟩, h50⟩
  omega

/-- Source: DL 108/2018 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Apprentices and students aged 18 or more who work with sources have the same limits as exposed workers (effective dose rule of art. 67). -/
def art68n1EffectiveOk (authorised : Bool) (current : Nat) (window : List Nat) : Bool :=
  art67EffectiveOk authorised current window

/-- Source: DL 108/2018 [decreto] art. 68 n.os 2 and 3 (vigor 1900-01-01). Students aged 16 to 17 required to use sources: effective dose at most 6 mSv per year, lens 15 mSv, skin 150 mSv, extremities 150 mSv. -/
def art68n23Ok (d : AnnualDoses) : Bool :=
  decide (d.effective ≤ 6000) && decide (d.lens ≤ 15000) && decide (d.skin ≤ 150000) && decide (d.extremities ≤ 150000)

/-- The annual limits of art. 65 for members of the public (outside this batch; parameter). -/
structure PublicLimits where
  effective : Nat
  lens : Nat
  skin : Nat
  extremities : Nat

/-- Source: DL 108/2018 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Apprentices and students not covered by n.os 1 to 3 have the limits of art. 65 for members of the public. -/
def art68n4Ok (p : PublicLimits) (d : AnnualDoses) : Bool :=
  decide (d.effective ≤ p.effective) && decide (d.lens ≤ p.lens) && decide (d.skin ≤ p.skin)
    && decide (d.extremities ≤ p.extremities)

/-! ## Art. 71, 72: dose restrictions -/

/-- Source: DL 108/2018 [decreto] art. 71 n.os 2 and 3 (vigor 1900-01-01). When planning an installation, the occupational dose restriction is at most 30 % of the limit, unless the authority permitted or determined this other value. -/
def art71RestrictionOk (restriction limit : Nat) (authorityApprovedValue : Bool) : Bool :=
  decide (100 * restriction ≤ 30 * limit) || authorityApprovedValue

/-- Source: DL 108/2018 [decreto] art. 72 n.os 2 and 3 (vigor 1900-01-01). Same rule for the public: restriction at most 30 % of the limit unless the authority approved another value. -/
def art72RestrictionOk (restriction limit : Nat) (authorityApprovedValue : Bool) : Bool :=
  decide (100 * restriction ≤ 30 * limit) || authorityApprovedValue

/-- Source: DL 108/2018 [decreto] art. 72 n.º 1 (vigor 1900-01-01). The restrictions of all authorised practices affecting the same member of the public must be compatible with the limit: read as their sum at most the limit. -/
def art72n1Compatible (restrictions : List Nat) (limit : Nat) : Bool :=
  decide (restrictions.foldl (· + ·) 0 ≤ limit)

/-- With three practices each restricted to 30 % of the limit the sum is within the limit. -/
theorem three_practices_at_30pct (k : Nat) : art72n1Compatible [3 * k, 3 * k, 3 * k] (10 * k) = true := by
  unfold art72n1Compatible; simp; omega

/-- With four practices each at the 30 % maximum the sum exceeds the limit: the 30 % cap of n.º 2 does not by itself
give the compatibility required by n.º 1. -/
theorem four_practices_at_30pct (k : Nat) (hk : 0 < k) :
    (∀ r ∈ [3 * k, 3 * k, 3 * k, 3 * k], art72RestrictionOk r (10 * k) false = true) ∧
    art72n1Compatible [3 * k, 3 * k, 3 * k, 3 * k] (10 * k) = false := by
  refine ⟨?_, ?_⟩
  · intro r hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    unfold art72RestrictionOk
    rcases hr with h | h | h | h <;> subst h <;> simp <;> omega
  · unfold art72n1Compatible; simp; omega

/-! ## Art. 73: classification -/

/-- Source: DL 108/2018 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Classification takes potential exposures into account: expected normal and potential doses are added. -/
def art73n2Total (normal potential : AnnualDoses) : AnnualDoses :=
  ⟨normal.effective + potential.effective, normal.lens + potential.lens, normal.skin + potential.skin,
    normal.extremities + potential.extremities⟩

/-- Source: DL 108/2018 [decreto] art. 73 n.º 1 a) (vigor 1900-01-01). Category A: likely to receive more than 6 mSv effective, or more than 15 mSv to the lens, or more than 150 mSv to skin or extremities per year. -/
def art73n1aCategoryA (d : AnnualDoses) : Bool :=
  decide (6000 < d.effective) || decide (15000 < d.lens) || decide (150000 < d.skin) || decide (150000 < d.extremities)

/-- Source: DL 108/2018 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Category A if the thresholds are exceeded, otherwise category B. -/
def art73n1Category (d : AnnualDoses) : Category := if art73n1aCategoryA d then .A else .B

/-- Source: DL 108/2018 [decreto] art. 73 n.º 3 (vigor 1900-01-01). Apprentices and students aged 18 or more are classified like workers; students aged 16 to 17 are category B; apprentices aged 16 to 17 are not covered. -/
def art73n3Category (p : Person) (d : AnnualDoses) : Option Category :=
  if 18 ≤ p.age then some (art73n1Category d)
  else if p.isStudent && decide (16 ≤ p.age) then some .B
  else none

/-- Source: DL 108/2018 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Who classifies: the titular, or the employer for external workers. -/
inductive Classifier | titular | employer
  deriving DecidableEq, Repr

def art73n1Classifier (external : Bool) : Classifier := if external then .employer else .titular

/-- Source: DL 108/2018 [decreto] art. 73 n.º 4 (vigor 1900-01-01). Classification is done before the worker takes up duties involving radiation. -/
def art73n4Timely (classifiedBeforeDuties : Bool) : Bool := classifiedBeforeDuties

/-- The art. 68 n.os 2 and 3 limits coincide with the category A thresholds, so a 16-to-17-year-old student within those
limits can never meet the category A criteria: the classification of such students as category B (art. 73 n.º 3) is
consistent with their dose limits. -/
theorem student_within_limits_not_A (d : AnnualDoses) (h : art68n23Ok d = true) : art73n1aCategoryA d = false := by
  unfold art68n23Ok at h
  unfold art73n1aCategoryA
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not]
  omega

/-! ## Art. 74: individual monitoring -/

/-- Source: DL 108/2018 [decreto] art. 74 n.º 1 a) and b) (vigor 1900-01-01). Maximum interval, in months, between individual dosimetry readings: monthly for category A, at most quarterly for B. -/
def art74n1MaxIntervalMonths : Category → Nat
  | .A => 1
  | .B => 3

/-- Source: DL 108/2018 [decreto] art. 74 n.º 1 (vigor 1900-01-01). Monitoring interval respects the maximum for the category and is done by a recognised dosimetry service. -/
def art74n1Ok (c : Category) (intervalMonths : Nat) (recognisedService : Bool) : Bool :=
  recognisedService && decide (intervalMonths ≤ art74n1MaxIntervalMonths c)

/-- Source: DL 108/2018 [decreto] art. 74 n.º 3 (vigor 1900-01-01). Estimates may replace individual measurements only when measurement is impossible or inopportune. -/
def art74n3EstimateAllowed (measurementImpossibleOrInopportune : Bool) : Bool := measurementImpossibleOrInopportune

/-- Source: DL 108/2018 [decreto] art. 74 n.º 5 (vigor 1900-01-01). Results are communicated to the titular and kept for five years: kept long enough if at least five years. -/
def art74n5RetentionOk (keptYears : Nat) : Bool := decide (5 ≤ keptYears)

/-! ## Art. 75, 76: records and central register -/

inductive MonitoringKind | individualMeasurement | estimate
  deriving DecidableEq, Repr

inductive Reporter | dosimetryService | titular
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 75 n.º 2 (vigor 1900-01-01). The dosimetry service reports results of art. 74 n.os 1 and 2, the titular reports estimates under art. 74 n.º 3. -/
def art75n2Reporter : MonitoringKind → Reporter
  | .individualMeasurement => .dosimetryService
  | .estimate => .titular

/-- Source: DL 108/2018 [decreto] art. 75 n.º 5 (vigor 1900-01-01). Retention end: the later of the worker's 75th birthday and 40 years after the end of the exposing activity. -/
def art75n5RetentionUntil (birth endOfActivity : Date) : Date :=
  let a := addYears birth 75
  let b := addYears endOfActivity 40
  if a ≤ b then b else a

/-- Source: DL 108/2018 [decreto] art. 76 n.º 3 (vigor 1900-01-01). The central dose register keeps the information for the same period as art. 75 n.º 5. -/
def art76n3RetentionUntil (birth endOfActivity : Date) : Date := art75n5RetentionUntil birth endOfActivity

/-- The retention end is never before either of the two minimum dates. -/
theorem retention_at_least_both (birth e : Date) :
    addYears birth 75 ≤ art75n5RetentionUntil birth e ∧ addYears e 40 ≤ art75n5RetentionUntil birth e := by
  unfold art75n5RetentionUntil
  by_cases h : addYears birth 75 ≤ addYears e 40
  · simp [h]
    show (addYears e 40).key ≤ (addYears e 40).key
    exact Nat.le_refl _
  · simp only [h, if_false]
    refine ⟨Nat.le_refl _, ?_⟩
    have : ¬ (addYears birth 75).key ≤ (addYears e 40).key := h
    show (addYears e 40).key ≤ (addYears birth 75).key
    omega

/-- Source: DL 108/2018 [decreto] art. 75 n.º 7 a) (vigor 1900-01-01). Before the start of the activity, the employer records the data of the external worker and employer. -/
def art75n7aTimely (recordedDay startDay : Nat) : Bool := decide (recordedDay < startDay)

/-- Data the titular records after the end of an external worker's activity. -/
structure ExternalEndRecord where
  period : Bool := false
  effectiveDoseEstimate : Bool := false
  equivalentDoseEstimates : Bool := false
  incorporationEstimate : Bool := false

/-- Source: DL 108/2018 [decreto] art. 75 n.º 7 b) (vigor 1900-01-01). After the end of each activity: period and effective dose always; equivalent doses if exposure was not uniform; incorporation if radionuclides were incorporated. -/
def art75n7bComplete (nonUniform incorporation : Bool) (r : ExternalEndRecord) : Bool :=
  r.period && r.effectiveDoseEstimate && (!nonUniform || r.equivalentDoseEstimates)
    && (!incorporation || r.incorporationEstimate)

/-- Source: DL 108/2018 [decreto] art. 75 n.º 7 b) (vigor 1900-01-01). The end-of-activity record is made after the end of the activity. -/
def art75n7bTimely (recordedDay endDay : Nat) : Bool := decide (endDay ≤ recordedDay)

/-- Source: DL 108/2018 [decreto] art. 75 n.º 3 b) (vigor 1900-01-01). Articles whose exposures are to be reported with circumstances and measures taken (82, 91, 129). -/
def art75n3bArticles : List Nat := [82, 91, 129]

/-- Source: DL 108/2018 [decreto] art. 75 n.º 6 (vigor 1900-01-01). Articles whose exposures are to be recorded separately, as written in the text (82, 81, 129, 147, 149). -/
def art75n6Articles : List Nat := [82, 81, 129, 147, 149]

/-- Finding: n.º 3 b) lists art. 91 and not 81; n.º 6 lists art. 81 and not 91. Art. 81 (workplace
radiological control) contains no exposure, while art. 91 (special-licence exposures) does. Only the
cross-reference is wrong: art. 91 n.º 2 f) orders the separate record by itself. -/
theorem art75_n6_cites_81_not_91 :
    (91 ∈ art75n3bArticles ∧ 81 ∉ art75n3bArticles) ∧ (81 ∈ art75n6Articles ∧ 91 ∉ art75n6Articles) := by
  decide

/-! ## Art. 78: zones -/

/-- Source: DL 108/2018 [decreto] art. 78 n.º 2 a) (vigor 2024-01-01). Zona controlada: the possible annual dose may exceed 6 mSv effective, or three tenths of an art. 67 limit (lens 20 mSv, skin and extremities 500 mSv). -/
def isControlledZone (possible : AnnualDoses) : Bool :=
  decide (6000 < possible.effective) || decide (3 * workerEffectiveLimit < 10 * possible.effective)
    || decide (3 * workerLensAnnualLimit < 10 * possible.lens) || decide (3 * workerSkinLimit < 10 * possible.skin)
    || decide (3 * workerExtremitiesLimit < 10 * possible.extremities)

/-- Source: DL 108/2018 [decreto] art. 78 n.º 2 b) (vigor 2024-01-01). Zona vigiada: the probable annual dose may exceed 1 mSv effective, 15 mSv to the lens, or 50 mSv to skin or extremities. -/
def isSupervisedZone (probable : AnnualDoses) : Bool :=
  decide (1000 < probable.effective) || decide (15000 < probable.lens) || decide (50000 < probable.skin)
    || decide (50000 < probable.extremities)

inductive ZoneClass | controlled | supervised | none
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 78 n.º 2 (vigor 2024-01-01). Classification of an area; the controlled zone prevails where both criteria hold. -/
def classifyZone (possible probable : AnnualDoses) : ZoneClass :=
  if isControlledZone possible then .controlled else if isSupervisedZone probable then .supervised else .none

/-- Source: DL 108/2018 [decreto] art. 78 n.º 5 (vigor 2024-01-01). The classification of areas is reviewed every year: review overdue if more than one year has passed since the last one. -/
def art78n5ReviewOverdue (lastReview today : Date) : Bool := decide (addYears lastReview 1 < today)

/-- Source: DL 108/2018 [decreto] art. 78 n.º 6 (vigor 2024-01-01). A person who is not an exposed worker may be let into a classified zone for a visit or task unrelated to the practice if protected as a member of the public and the stay is recorded. -/
def art78n6VisitAllowed (isExposedWorker publicEquivalentProtection stayRecorded : Bool) : Bool :=
  !isExposedWorker && publicEquivalentProtection && stayRecorded

/-- A lens dose of 10 mSv makes an area controlled (above 3/10 of 20 mSv) but not supervised (needs more than 15 mSv). -/
theorem lens_controlled_below_supervised :
    let d : AnnualDoses := { lens := 10000 }
    isControlledZone d = true ∧ isSupervisedZone d = false := by decide

/-- Any area whose probable lens dose is above 15 mSv, with a possible dose at least as high, is already controlled
by the three-tenths criterion. -/
theorem lens_supervised_implies_controlled (pos prob : AnnualDoses) (h : 15000 < prob.lens) (hle : prob.lens ≤ pos.lens) :
    isControlledZone pos = true := by
  unfold isControlledZone workerLensAnnualLimit
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  omega

/-! ## Art. 84: aircrew -/

/-- Source: DL 108/2018 [decreto] art. 84 n.º 2 (vigor 1900-01-01). Every route operated has had its cosmic radiation level assessed. -/
def art84n2AllRoutesAssessed (operated assessed : List Nat) : Bool := operated.all (fun r => assessed.contains r)

/-- Source: DL 108/2018 [decreto] art. 84 n.º 3 (vigor 1900-01-01). The measures are required when the crew's effective dose is likely to exceed 1 mSv per year. -/
def art84n3Triggered (likelyEffectiveDoseMicroSv : Nat) : Bool := decide (1000 < likelyEffectiveDoseMicroSv)

/-- Measures taken by the airline. -/
structure AircrewMeasures where
  resultsUsedInScheduling : Bool := false
  crewAndFrequentPassengersInformed : Bool := false
  pregnantCrewProtectedPerArt69 : Bool := false

/-- Source: DL 108/2018 [decreto] art. 84 n.º 3 a) to c) (vigor 1900-01-01). Above the trigger all three measures are required (c only if there is pregnant crew); at or below it nothing is required. -/
def art84n3Complied (likelyEffectiveDoseMicroSv : Nat) (hasPregnantCrew : Bool) (m : AircrewMeasures) : Bool :=
  !art84n3Triggered likelyEffectiveDoseMicroSv
    || (m.resultsUsedInScheduling && m.crewAndFrequentPassengersInformed
        && (!hasPregnantCrew || m.pregnantCrewProtectedPerArt69))

/-! ## Art. 86: medical classification -/

inductive MedicalClass | apto | aptoCondicionalmente | inaptoTemporariamente | inaptoDefinitivamente
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 86 n.º 2 and art. 189 (vigor 1900-01-01). The appeal to the
ACT is lodged within 15 days of notification of the classification. -/
def art86n2AppealInTime (C : Cal) (notified appealed : Nat) : Bool :=
  decide (notified ≤ appealed) && decide (appealed ≤ cpaEnd C false notified 15)

/-- Source: DL 108/2018 [decreto] art. 86 n.º 3 (vigor 1900-01-01). The second doctor of the board is designated by the worker, or by the ACT if the worker does not. -/
inductive Designator | worker | act
  deriving DecidableEq, Repr

def art86n3SecondDoctorDesignator (workerDesignated : Bool) : Designator := if workerDesignated then .worker else .act

/-- Source: DL 108/2018 [decreto] art. 86 n.º 4 and art. 189 (vigor 1900-01-01). The board meets
within 60 days of the appeal. -/
def art86n4BoardInTime (C : Cal) (appealed meetingDay : Nat) : Bool :=
  decide (appealed ≤ meetingDay) && decide (meetingDay ≤ cpaEnd C false appealed 60)

/-- Source: DL 108/2018 [decreto] art. 86 n.os 4 and 5 and art. 189 (vigor 1900-01-01). Deadline for
the decision: 30 days from the board meeting, plus the working days (`suspendedDays`) of that period
during which it was suspended awaiting additional examinations. -/
def art86n45DecisionDeadline (C : Cal) (meetingDay suspendedDays : Nat) : Nat :=
  cpaEnd C false meetingDay (30 + suspendedDays)

/-- Source: DL 108/2018 [decreto] art. 86 n.º 4 and art. 189 (vigor 1900-01-01). The decision is in
time from the meeting of the board to the deadline. -/
def art86n45DecisionInTime (C : Cal) (meetingDay suspendedDays decisionDay : Nat) : Bool :=
  decide (meetingDay ≤ decisionDay) &&
    decide (decisionDay ≤ art86n45DecisionDeadline C meetingDay suspendedDays)

/-- The latest possible decision day without suspension: the board meets on the last of the 60 days
and the 30 days run from then. -/
theorem art86_latest_without_suspension (C : Cal) (a m : Nat)
    (h : art86n4BoardInTime C a m = true) :
    art86n45DecisionDeadline C m 0 ≤ cpaEnd C false (cpaEnd C false a 60) 30 := by
  have hm : m ≤ cpaEnd C false a 60 := by
    simp only [art86n4BoardInTime, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.2
  have hc (s n : Nat) : cpaEnd C false s n = roll C.opn (addC C.biz s n) := by simp [cpaEnd]
  unfold art86n45DecisionDeadline
  rw [Nat.add_zero, hc m, hc (cpaEnd C false a 60)]
  exact roll_mono C.opn (addC_mono_s C.biz hm 30)

/-! ## Art. 38 reading check -/

/-- With triggers on Monday 2 March and Monday 13 April 2026, reading the period from the latest
gives 26 May, from the earliest 14 April. -/
theorem art38_trigger_readings_differ :
    art38n1Deadline Law.Prazos.pt [Date.toDays ⟨2026, 3, 2⟩, Date.toDays ⟨2026, 4, 13⟩] =
        some (Date.toDays ⟨2026, 5, 26⟩) ∧
      art38n1DeadlineEarliest Law.Prazos.pt
        [Date.toDays ⟨2026, 3, 2⟩, Date.toDays ⟨2026, 4, 13⟩] =
        some (Date.toDays ⟨2026, 4, 14⟩) := by
  decide +kernel

end Law.Acts.DL_108_2018.P002
