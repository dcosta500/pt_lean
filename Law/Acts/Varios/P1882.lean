import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1882: Portaria 91/2020 (COVID-19 rent support: income drop, IHRU loans, sworn statements),
# DLR 18/2004/A (Azores vehicle inspection), DLR 12/2009/M (Madeira tourist developments), DLR 21/2010/M art. 8
# (firefighters' access to care homes), DLR 18/2012/M (Madeira gas installations), DLR 9/2013/M art. 3
# (Madeira health authorities), DLR 5/2023/A arts. 3 and 22 (Azores inclusive education)

## Articles formalized
* Portaria 91/2020 art. 4 (income drop > 20 %: household sum, reference month, cat. B homologous option),
  art. 6-A (quarterly proof, cessation, Q1 2021 rule, maintenance test, 10-working-day presumption, loan window,
  30-day reply), art. 7 (sworn statement, 60-day proof, restitution).
* DLR 18/2004/A art. 3 (technical director: licensed inspector with >= 3 years), art. 6-A (inspection periodicity
  per category), art. 6-B (tractor inspection validity), art. 12 (mobile-centre circulation, 3 working days after
  reopening), art. 13 (40/24/36 split of coimas, n.º 3 redirection, n.º 5 half cap), art. 14 (coima frames,
  responsible party), art. 15 (1-year and 6-month transitional deadlines).
* DLR 12/2009/M art. 3 (presumption of tourist exploitation, 30 days), art. 5 (agroturismo, 80 % soil ratio),
  art. 10 (15-day communication, cassation except campsites), art. 11 (competence, prior hearing, 3-day audit
  notice), art. 14 (3-day notice, closing of plural-property developments, publicity), art. 18 (coima frames).
* DLR 21/2010/M art. 8 (15 years of service plus need).
* DLR 18/2012/M art. 8 (30-day / 5-day communications, who must communicate), art. 13 (coima frames, natural
  person cap 3 750 €), art. 18 (entry into force 30 days after publication).
* DLR 9/2013/M art. 3 (3-year commission, eligibility order, 90-day renewal window, 90-day gestão corrente,
  exceptional accumulation).
* DLR 5/2023/A art. 3 q) (PEI revised three years before the compulsory-schooling age limit), art. 22 (EMAEI hours).

## Modelling choices and readings
* Money in `Cents`, shares in `Rate` (milli-percent). Months as a single index `year * 12 + (month - 1)`.
* Day counts in working days are inputs counted by the caller; calendar periods from a date exclude the start day.
* The periods of Portaria 91/2020 are «contados em dias seguidos nos termos do artigo 279.º do
  Código Civil» (art. 8 n.º 2), so an end on a Sunday or holiday passes to the next working day
  (`fimDoPrazo`). It is the same for the year of DLR 18/2004/A art. 15 n.º 1, a period for an act.
  The six months of art. 15 n.º 2, to be «nas condições previstas», do not pass.
* DLR 12/2009/M art. 10 n.º 1: the «quinze dias» are counted as fifteen days, and the end passes.
  Art. 279.º d) of the Código Civil, which makes them two weeks, is only for a case of doubt, and
  the text gives none. By that other reading they end one day earlier, before the end passes. Third
  reading: working days, if the communication is part of the procedure of the permit (Código do
  Procedimento Administrativo, art. 87).
* "um ano", "seis meses" after a date: the corresponding day `n` years / months later, or the last
  day of the month when there is none (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`).
* Portaria 91/2020 art. 4: the household chooses one basis (February 2020 or previous month); a member with
  mostly cat. B income whose previous-month invoicing is not representative may use the homologous period instead.
  "em mais de 20 %" is strict.
* Portaria 91/2020 art. 6-A n.º 4: "é igual ou inferior a 20 %" is read as the income *drop* being <= 20 %, the exact
  complement of art. 4 (`maintenance_complement`). Read literally it compares the income itself with 20 % of
  nothing stated; recorded as a note.
* Portaria 91/2020 art. 6-A n.º 2 is modelled twice: literally (cessation from the month after delivery of the
  proofs, so no start month when nothing is delivered) and purposively (month after the month in which the proofs
  were due). The purposive reading reproduces n.º 3 for the first quarter of 2021 (`q1_2021_purposive_matches_n3`).
* DLR 18/2004/A art. 6-B "por um ano ... ou até à próxima deslocação": both readings (whichever ends earlier /
  later) are given; they differ (`tractor_readings_differ`).
* DLR 18/2004/A art. 12 n.º 2 "deficiência do tipo 2 referida no artigo 10.º" is read as any type-2 deficiency
  (art. 10 extends the type-2 list of DL 554/99 with missing insurance); a Bool input.
* DLR 9/2013/M art. 3 n.º 5 "no prazo de 90 dias anterior ao seu termo" is read as within the last 90 days before
  the end of the commission.
* DLR 5/2023/A art. 22 n.º 1 b): the extra "duas horas por cada 500 alunos ou fração" is counted on the students
  beyond 500 (`emaeiHours`); counting on the total gives more hours (`emaei_readings_differ`).
* DLR 18/2012/M art. 13 n.º 3 caps the maximum for natural persons at 3 750 €; every minimum is below it, so no
  frame becomes empty (`gas_natural_frames_nonempty`).

## Findings
* `cessation_literal_none_on_nondelivery`, `cessation_purposive_on_nondelivery` (depend on the
  reading): by Portaria 91/2020 art. 6-A n.º 2 «A falta de entrega dos comprovativos» makes the
  support cease «a partir do mês seguinte ao da entrega dos comprovativos». If «entrega» is the
  actual delivery, a failure to deliver has no such month and n.º 2 gives no date for it. If it is
  the delivery due under n.º 1 («no mês subsequente ao de cada trimestre»), the support ceases in
  the month after the proofs were due and the defect disappears. N.º 3 gives the date only for the
  first quarter of 2021 («a partir de 1 de maio de 2021»), the one of the second reading
  (`q1_2021_purposive_matches_n3`). Portaria 325/2021, which gave this text, is not in the DB.

## Notes (not findings)
* DLR 18/2004/A art. 14 n.º 2 still names alínea a) of n.º 1, which is revoked: harmless dead reference.
* DLR 18/2004/A art. 14 n.º 1 b): the reduced frame (30-150 €) is exactly half of the full one
  (`reduced_frame_is_half`). Art. 13: the shares add to 100 % in both cases of n.º 3 (`coima_split_total`).
* DLR 12/2009/M art. 18 n.º 1 a), f), g) revoked; frames only for b)-e).
* DLR 18/2012/M art. 8 n.º 4 "nova entidade explorada" is a slip for "exploradora"; it changes nothing.
* DLR 18/2012/M art. 18: entry into force on 2012-09-15 (`gas_entry_into_force`).

## Left out
DLR 12/2009/M art. 3 n.º 4-5 (list of types, delegation), art. 11 n.os 5-7 (procedure, plaque model);
DLR 18/2004/A art. 13 n.º 2 and art. 14 n.º 6 (who collects / processes); DLR 21/2010/M art. 8 n.º 1 (protocol
conditions); DLR 5/2023/A art. 3 a)-p), r) (definitions). Triaged: DLR 12/2009/M art. 19 (competence only).
-/

namespace Law.Acts.Varios.P1882

open Law
open Law.Prazos (addMonths calendario ccEnd emFalta passaFim)

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- Month index `year * 12 + (month - 1)`. -/
abbrev MonthIdx := Nat

def monthIdx (y m : Nat) : MonthIdx := y * 12 + (m - 1)

/-! ## Portaria 91/2020 -/

/-- Household-wide reference basis of art. 4 n.º 1. -/
inductive Basis | feb2020 | previousMonth
  deriving DecidableEq, Repr

/-- One member of the household for art. 4. -/
structure Member where
  incomeNow : Cents          -- month in which the cause of the change occurs
  incomeFeb2020 : Cents
  incomePrevMonth : Cents
  incomeHomologous : Cents   -- same month of the previous year
  mostlyCatB : Bool          -- most income from cat. B CIRS work
  prevNotRepresentative : Bool
  optsHomologous : Bool

/-- Source: Portaria 91/2020 [corpo] art. 4 n.º 2 (vigor 2021-02-03). A cat. B member whose previous-month invoicing is not representative may opt for the homologous period; the others keep the n.º 1 basis. -/
def memberReference (b : Basis) (m : Member) : Cents :=
  if m.optsHomologous && m.mostlyCatB && m.prevNotRepresentative then m.incomeHomologous
  else match b with
    | .feb2020 => m.incomeFeb2020
    | .previousMonth => m.incomePrevMonth

/-- Strict drop above 20 %: `before - now > 20 % of before`. -/
def dropOver20 (before now : Cents) : Bool := decide (5 * (before - now) > before)

/-- Source: Portaria 91/2020 [corpo] art. 4 n.º 1 (vigor 2021-02-03). Income drop: household income in the month of the cause, compared with the sum of the members' reference incomes, falls by more than 20 % (COVID-19 causation is an input). -/
def incomeDropShown (covidCause : Bool) (b : Basis) (hh : List Member) : Bool :=
  covidCause &&
  dropOver20 ((hh.map (memberReference b)).foldl (· + ·) 0) ((hh.map (·.incomeNow)).foldl (· + ·) 0)

/-- The homologous option is closed to a member who does not meet both conditions of n.º 2. -/
theorem homologous_needs_catB (b : Basis) (m : Member) (h : m.mostlyCatB = false) :
    memberReference b m = (match b with | .feb2020 => m.incomeFeb2020 | .previousMonth => m.incomePrevMonth) := by
  simp [memberReference, h]

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 1 (vigor 2021-12-30). Proof of continued income drop for a quarter is due in the month after the quarter (quarter `q` = months 3q..3q+2 of the index). -/
def proofDueMonth (quarterLastMonth : MonthIdx) : MonthIdx := quarterLastMonth + 1

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 4 (vigor 2021-12-30). The drop is no longer maintained when the quarter's average monthly income has fallen by 20 % or less against the reference (computed under art. 5 n.º 5 of Lei 4-C/2020, an input). -/
def dropNotMaintained (reference quarterAverage : Cents) : Bool :=
  decide (5 * (reference - quarterAverage) ≤ reference)

/-- n.º 4 is the exact complement of the art. 4 threshold. -/
theorem maintenance_complement (r a : Int) : dropNotMaintained r a = !dropOver20 r a := by
  unfold dropNotMaintained dropOver20
  by_cases h : 5 * (r - a) ≤ r
  · have h' : ¬ (5 * (r - a) > r) := by omega
    simp [h, h']
  · have h' : 5 * (r - a) > r := by omega
    simp [h, h']

/-- Outcome of the quarterly proof under art. 6-A n.º 2. -/
inductive ProofOutcome
  | maintained (deliveredIn : MonthIdx)
  | notMaintained (deliveredIn : MonthIdx)
  | notDelivered
  deriving DecidableEq, Repr

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 2 (vigor 2021-12-30). Literal reading: cessation from the month after the month of delivery of the proofs; with no delivery there is no such month. -/
def cessationLiteral : ProofOutcome → Option MonthIdx
  | .maintained _ => none
  | .notMaintained d => some (d + 1)
  | .notDelivered => none

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 2 (vigor 2021-12-30). Purposive reading: on non-delivery, cessation from the month after the month in which the proofs were due. -/
def cessationPurposive (dueMonth : MonthIdx) : ProofOutcome → Option MonthIdx
  | .maintained _ => none
  | .notMaintained d => some (d + 1)
  | .notDelivered => some (dueMonth + 1)

/-- Finding (depends on the reading): if «entrega» is the actual delivery, a failure to deliver
fixes no cessation month. -/
theorem cessation_literal_none_on_nondelivery : cessationLiteral .notDelivered = none := rfl

/-- The other reading: if «entrega» is the delivery due under n.º 1, the support ceases in the month
after the proofs were due and there is no defect. -/
theorem cessation_purposive_on_nondelivery (due : MonthIdx) :
    cessationPurposive due .notDelivered = some (due + 1) := rfl

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 3 (vigor 2021-12-30). For Q1 2021 incomes, cessation applies to rents falling due from 1 May 2021. -/
def q1_2021CessationFrom : Date := ⟨2021, 5, 1⟩

/-- Q1 2021 proofs are due in April 2021; the purposive reading of n.º 2 gives May 2021, matching n.º 3. -/
theorem q1_2021_purposive_matches_n3 :
    cessationPurposive (proofDueMonth (monthIdx 2021 3)) .notDelivered
      = some (monthIdx q1_2021CessationFrom.y q1_2021CessationFrom.m) := by decide

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 5 (vigor 2021-12-30). Conversion conditions are presumed met if the borrower says nothing within 10 working days of IHRU's notice; the conversion is effective only once the proofs are delivered. -/
def conversionPresumed (workingDaysSinceNotice : Nat) (objected : Bool) : Bool :=
  workingDaysSinceNotice > 10 && !objected

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 5 (vigor 2021-12-30). Effectiveness of the presumed conversion. -/
def conversionEffective (presumed proofsDelivered : Bool) : Bool := presumed && proofsDelivered

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 6 (vigor 2021-12-30). Loan amounts covered: granted between 1 April 2020 and the legal end of the support (an input), for borrowers meeting art. 5 n.os 2-5 of Lei 4-C/2020 (input). -/
def loanAmountCovered (granted supportEnd : Date) (meetsConversionReqs : Bool) : Bool :=
  decide ((⟨2020, 4, 1⟩ : Date) ≤ granted) && decide (granted ≤ supportEnd) && meetsConversionReqs

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 7 (vigor 2021-12-30). Conversion requests are instructed with full proofs: the art. 7 sworn-statement option is not available. -/
def sworn7Available (isConversionRequest : Bool) : Bool := !isConversionRequest

/-- Source: Portaria 91/2020 [corpo] art. 6-A n.º 8 (vigor 2021-12-30). On the day `hoje` the
request may be left unassessed: the 30 days to answer IHRU's request for clarification, of day
`asked`, are over without an answer. -/
def requestNotAssessed (asked hoje : Date) (answered : Option Date) : Bool :=
  emFalta (fimDoPrazo asked 30) hoje answered

/-- Source: Portaria 91/2020 [corpo] art. 7 n.º 2 (vigor 2021-02-03). After a sworn statement (n.º 1: by the tenant, or by a certified accountant for self-employed with organised accounts), the proofs are due within 60 days of submission. -/
def proofDeadline (submission : Date) : Date := fimDoPrazo submission 60

/-- A request of 29 July 2020: the 60th day is Sunday, 27 September, and passes to Monday. -/
example : proofDeadline ⟨2020, 7, 29⟩ = ⟨2020, 9, 28⟩ := by decide +kernel

/-- Source: Portaria 91/2020 [corpo] art. 7 n.º 3 (vigor 2021-02-03). On the day `hoje`, amounts
already paid must be refunded if the period for the proofs is over without them, the declarations
are false, or an error in the sworn statement affects access. -/
def mustRefund (usedSwornStatement : Bool) (submission hoje : Date) (proofsDelivered : Option Date)
    (falseDeclaration errorAffectingAccess : Bool) : Bool :=
  (usedSwornStatement && emFalta (proofDeadline submission) hoje proofsDelivered) ||
    falseDeclaration || errorAffectingAccess

/-! ## DLR 18/2004/A (Azores vehicle inspection) -/

/-- Source: DLR 18/2004/A [decreto] art. 3 (vigor 1900-01-01). A licensed inspector who has carried out technical inspections for at least three years may also be technical director (besides the DL 550/99 art. 8 n.º 2 route, an input). -/
def technicalDirectorEligible (meetsNationalRoute licensedInspector : Bool) (yearsInspecting : Nat) : Bool :=
  meetsNationalRoute || (licensedInspector && yearsInspecting ≥ 3)

/-- Vehicle categories of art. 6-A a)-h). -/
inductive VehicleCat
  | heavyPassenger | heavyGoods | trailerOver3500 | lightPublicOrAmbulance
  | lightGoods | lightPassenger | schoolOrInstruction | otherLight
  deriving DecidableEq, Repr

/-- Source: DLR 18/2004/A [decreto] art. 6-A (vigor 1900-01-01). First inspection (years after first registration) and interval in years. -/
def periodicity : VehicleCat → Nat × Nat
  | .heavyPassenger | .heavyGoods | .trailerOver3500 | .lightPublicOrAmbulance | .schoolOrInstruction => (1, 1)
  | .lightGoods | .lightPassenger | .otherLight => (4, 2)

/-- Source: DLR 18/2004/A [decreto] art. 6-A (vigor 1900-01-01). Is an inspection due `k` years after the first registration? -/
def inspectionDue (c : VehicleCat) (k : Nat) : Bool :=
  let (first, every) := periodicity c
  k ≥ first && (k - first) % every == 0

theorem light_passenger_not_due_odd_after_4 : ∀ j : Fin 20,
    inspectionDue .lightPassenger (5 + 2 * j.val) = false := by decide

/-- Source: DLR 18/2004/A [decreto] art. 6-B (vigor 2025-03-25). Tractor inspection validity, reading "or" as whichever ends earlier. -/
def tractorValidEarlier (inspection : Date) (nextVisit : Option Date) (t : Date) : Bool :=
  decide (t ≤ addMonths inspection 12) && match nextVisit with
    | none => true
    | some v => decide (t ≤ v)

/-- Source: DLR 18/2004/A [decreto] art. 6-B (vigor 2025-03-25). Tractor inspection validity, reading "or" as whichever ends later. -/
def tractorValidLater (inspection : Date) (nextVisit : Option Date) (t : Date) : Bool :=
  decide (t ≤ addMonths inspection 12) || match nextVisit with
    | none => false
    | some v => decide (t ≤ v)

/-- With the centre returning after more than a year, the two readings disagree in between. -/
theorem tractor_readings_differ :
    tractorValidLater ⟨2025, 4, 1⟩ (some ⟨2026, 6, 1⟩) ⟨2026, 5, 1⟩ = true ∧
    tractorValidEarlier ⟨2025, 4, 1⟩ (some ⟨2026, 6, 1⟩) ⟨2026, 5, 1⟩ = false := by decide

/-- Why a failed vehicle stays away from the mobile centre (art. 12 n.º 1). -/
inductive AbsenceReason | centreClosed | retainedForRepair | retainedForResale
  deriving DecidableEq, Repr

/-- Source: DLR 18/2004/A [decreto] art. 12 n.os 1-2 (vigor 1900-01-01). On islands served only by a mobile centre, a failed vehicle may circulate until the next inspection period with the required documents (repair declaration and invoice, or retention declaration), unless failed for a type-2 deficiency. -/
def mobileCentreMayCirculate (onlyMobileCentre type2 : Bool) (r : AbsenceReason)
    (repairDeclaration invoice retentionDeclaration : Bool) : Bool :=
  onlyMobileCentre && !type2 && match r with
    | .centreClosed => repairDeclaration && invoice
    | .retainedForRepair | .retainedForResale => retentionDeclaration

/-- Source: DLR 18/2004/A [decreto] art. 12 n.º 5 (vigor 1900-01-01). The vehicle is failed if not presented within three working days after the centre reopens, or if a deficiency remains. -/
def failedAfterReopening (presentedOnWorkingDay : Option Nat) (deficiencyRemains : Bool) : Bool :=
  match presentedOnWorkingDay with
  | none => true
  | some d => d > 3 || deficiencyRemains

/-- Shares of the coima proceeds. -/
structure CoimaSplit where
  region : Rate
  frt : Rate
  inspector : Rate
  deriving DecidableEq, Repr

/-- Source: DLR 18/2004/A [decreto] art. 13 n.os 1, 3 (vigor 1900-01-01). 40 % Region, 24 % Fundo Regional dos Transportes, 36 % inspecting entity; if that entity is a regional body, its 36 % goes to the Fund. -/
def coimaSplit (inspectorIsRegionalBody : Bool) : CoimaSplit :=
  if inspectorIsRegionalBody then ⟨40000, 60000, 0⟩ else ⟨40000, 24000, 36000⟩

theorem coima_split_total (b : Bool) :
    (coimaSplit b).region + (coimaSplit b).frt + (coimaSplit b).inspector = 100000 := by
  cases b <;> decide

/-- Source: DLR 18/2004/A [decreto] art. 13 n.º 5 (vigor 1900-01-01). The Fund may assign to road-safety protocols at most half of the n.º 4 amount. -/
def protocolAllocationOk (n4Amount allocated : Cents) : Bool := decide (2 * allocated ≤ n4Amount)

/-- Offences of art. 14 n.º 1 (a) revoked). -/
inductive InspOffence | noDocuments | noRepair | authorisedEntityBreach
  deriving DecidableEq, Repr

/-- Who answers for the offence (art. 14 n.os 2-4). -/
inductive InspLiable | driver | ownerOrHolder | authorisedEntity
  deriving DecidableEq, Repr

/-- Source: DLR 18/2004/A [decreto] art. 14 n.º 1 (vigor 2025-03-25). Coima frame in cents; b) drops to 30-150 € if the documents are shown within eight days. Negligence is always punished (n.º 5). -/
def inspCoimaFrame : InspOffence → (documentsShownWithin8Days : Bool) → Cents × Cents
  | .noDocuments, true => (3000, 15000)
  | .noDocuments, false => (6000, 30000)
  | .noRepair, _ => (25000, 125000)
  | .authorisedEntityBreach, _ => (100000, 500000)

/-- Source: DLR 18/2004/A [decreto] art. 14 n.os 2-4 (vigor 2025-03-25). Responsible party: driver for b), owner or registered holder for c), authorised entity for d). -/
def inspLiable : InspOffence → InspLiable
  | .noDocuments => .driver
  | .noRepair => .ownerOrHolder
  | .authorisedEntityBreach => .authorisedEntity

theorem reduced_frame_is_half :
    2 * (inspCoimaFrame .noDocuments true).1 = (inspCoimaFrame .noDocuments false).1 ∧
    2 * (inspCoimaFrame .noDocuments true).2 = (inspCoimaFrame .noDocuments false).2 := by decide

/-- Source: DLR 18/2004/A [decreto] art. 15 n.º 1 (vigor 1900-01-01). Authorised entities must prove
compliance within one year of entry into force. On the day `hoje` the year is over without that
proof, and the authorisation is revoked. -/
def authorisationRevoked (entryIntoForce hoje : Date) (proofDate : Option Date) : Bool :=
  emFalta (passaFim (addMonths entryIntoForce 12)) hoje proofDate

/-- In force on 29 February 2024, the year ends on Friday, 28 February 2025: on 1 March the proof is
missing. -/
example : authorisationRevoked ⟨2024, 2, 29⟩ ⟨2025, 3, 1⟩ none = true := by
  decide +kernel

/-- Source: DLR 18/2004/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Centres operating at entry into force must meet DL 550/99 art. 26 n.º 6 within six months. -/
def centreCompliantInTime (entryIntoForce compliance : Date) : Bool :=
  decide (compliance ≤ addMonths entryIntoForce 6)

/-! ## DLR 12/2009/M (Madeira tourist developments) -/

/-- Source: DLR 12/2009/M [corpo] art. 3 n.os 2-3 (vigor 2017-06-28). Exploitation is presumed if advertised or intermediated, or if furnished and offered to the public with complementary services for periods under 30 days; the presumption is rebuttable (e.g. registered lease, local-lodging registration). -/
def touristExploitationPresumed (advertised furnishedOffered complementaryServices : Bool)
    (periodDays : Nat) (rebutted : Bool) : Bool :=
  (advertised || (furnishedOffered && complementaryServices && periodDays < 30)) && !rebutted

/-- Source: DLR 12/2009/M [corpo] art. 5 n.os 1, 3 (vigor 2017-06-28). Agroturismo: rebuilt/rehabilitated/extended existing buildings, integrated, with an organic farm open to guests, and at least 80 % of the area (excluding the main pre-existing building's footprint) in farming. -/
def agroturismoOk (existingBuildingWorks integrated organicFarmForGuests : Bool)
    (totalM2 mainFootprintM2 farmM2 : Nat) : Bool :=
  existingBuildingWorks && integrated && organicFarmForGuests &&
  decide (100 * farmM2 ≥ 80 * (totalM2 - mainFootprintM2))

/-- The municipality informs the Direção Regional do Turismo within fifteen days of issuing the
permit. Source: DLR 12/2009/M [corpo] art. 10 n.º 1 (vigor 2017-06-28). -/
def permitCommunicatedInTime (issued communicated : Date) : Bool :=
  decide (communicated ≤ passaFim (issued.addDays 15))

/-- Issued on 1 March 2021, the fifteenth day is Tuesday the 16th. Issued on 6 March 2021, it is
Sunday the 21st, and the end passes to the 22nd. -/
example : [⟨2021, 3, 16⟩, ⟨2021, 3, 17⟩].map (permitCommunicatedInTime ⟨2021, 3, 1⟩) =
      [true, false] ∧
    [⟨2021, 3, 22⟩, ⟨2021, 3, 23⟩].map (permitCommunicatedInTime ⟨2021, 3, 6⟩) =
      [true, false] := by decide +kernel

/-- Kinds relevant to arts. 10-11. -/
inductive DevKind | campsite | turismoHabitacao | turismoRural | other
  deriving DecidableEq, Repr

/-- Source: DLR 12/2009/M [corpo] art. 10 n.º 2 (vigor 2017-06-28). On lapse of the permit the opening title is cancelled and seized, except for campsites. -/
def titleCancelled (permitLapsed : Bool) (k : DevKind) : Bool := permitLapsed && k != .campsite

/-- Source: DLR 12/2009/M [corpo] art. 11 n.os 1-2 (vigor 2017-06-28). DRT classifies all kinds except campsites; turismo de habitação and rural need prior hearing of the municipality. -/
def drtMayClassify (k : DevKind) (municipalityHeard : Bool) : Bool :=
  match k with
  | .campsite => false
  | .turismoHabitacao | .turismoRural => municipalityHeard
  | .other => true

/-- Source: DLR 12/2009/M [corpo] art. 11 n.os 3-4 (vigor 2017-06-28). An audit may proceed with at least 3 days' notice; absence of a duly convened representative does not prevent it. -/
def auditMayProceed (daysNotice : Nat) (representativePresent dulyConvened : Bool) : Bool :=
  daysNotice ≥ 3 && (representativePresent || dulyConvened)

/-- Source: DLR 12/2009/M [corpo] art. 14 n.º 1 (vigor 2017-06-28). Operating periods (and changes) are communicated to the DRT at least three days before they take effect. -/
def periodCommunicatedInTime (daysBefore : Nat) : Bool := daysBefore ≥ 3

/-- Source: DLR 12/2009/M [corpo] art. 14 n.º 2 (vigor 2017-06-28). A plural-property development may close only by a majority of the owners of tourist units representing more than half of the permillage, in line with the operator's proposal. -/
def pluralClosingAllowed (ownersFor ownersTotal permillageFor : Nat) (matchesOperatorProposal : Bool) : Bool :=
  decide (2 * ownersFor > ownersTotal) && decide (permillageFor > 500) && matchesOperatorProposal

/-- Source: DLR 12/2009/M [corpo] art. 14 n.º 3 (vigor 2017-06-28). The period must be posted outside unless open every day of the year. -/
def periodPostingRequired (openAllYear : Bool) : Bool := !openAllYear

/-- Offences of art. 18 n.º 1 still in force. -/
inductive TourOffence | noPlaque | worksWithoutConformity | identification | periodNotCommunicated
  deriving DecidableEq, Repr

/-- Source: DLR 12/2009/M [corpo] art. 18 n.os 2-3 (vigor 2017-06-28). Coima frames in cents: b), e) 100-500 € / 1000-5000 €; c), d) 500-2500 € / 5000-22000 € (natural / legal person). Negligence punishable (n.º 4). -/
def tourCoimaFrame (o : TourOffence) (legalPerson : Bool) : Cents × Cents :=
  match o, legalPerson with
  | .noPlaque, false | .periodNotCommunicated, false => (10000, 50000)
  | .noPlaque, true | .periodNotCommunicated, true => (100000, 500000)
  | .worksWithoutConformity, false | .identification, false => (50000, 250000)
  | .worksWithoutConformity, true | .identification, true => (500000, 2200000)

/-- Legal persons always face a frame at least ten times the natural-person minimum. -/
theorem tour_legal_min_tenfold : ∀ o, (tourCoimaFrame o true).1 = 10 * (tourCoimaFrame o false).1 := by
  intro o; cases o <;> decide

/-! ## DLR 21/2010/M -/

/-- Source: DLR 21/2010/M [corpo] art. 8 n.º 2 (vigor 2018-11-23). Firefighters and officers of the associations / federation with at least fifteen years of good conduct and effective service who prove material and family need. -/
def careHomeAccessEligible (coveredRole : Bool) (yearsService : Nat) (provenNeed : Bool) : Bool :=
  coveredRole && yearsService ≥ 15 && provenNeed

/-! ## DLR 18/2012/M (Madeira gas installations) -/

/-- Who must make a communication under art. 8. -/
inductive GasParty | transferor | owner
  deriving DecidableEq, Repr

/-- Source: DLR 18/2012/M [corpo] art. 8 n.os 1-4 (vigor 1900-01-01). Transfer of ownership: transferor, 30 days; change of operator: owner, 5 days, with the new operator's declaration. Returns (who, days). -/
def gasCommunication (ownershipTransfer : Bool) : GasParty × Nat :=
  if ownershipTransfer then (.transferor, 30) else (.owner, 5)

/-- Source: DLR 18/2012/M [corpo] art. 8 n.os 1-4 (vigor 1900-01-01). Communication is compliant. -/
def gasCommunicationOk (ownershipTransfer : Bool) (daysElapsed : Nat) (operatorDeclaration : Bool) : Bool :=
  daysElapsed ≤ (gasCommunication ownershipTransfer).2 && (ownershipTransfer || operatorDeclaration)

/-- Coima tiers of art. 13 n.º 1. -/
inductive GasTier | a | b | c
  deriving DecidableEq, Repr

/-- Source: DLR 18/2012/M [corpo] art. 13 n.os 1, 3 (vigor 1900-01-01). Frames in cents: a) 250-10 000 €, b) 500-17 500 €, c) 1250-30 000 €; for a natural person the maximum is 3 750 €. Attempt and negligence punishable (n.º 2). -/
def gasCoimaFrame (t : GasTier) (naturalPerson : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match t with
    | .a => (25000, 1000000)
    | .b => (50000, 1750000)
    | .c => (125000, 3000000)
  (lo, if naturalPerson then min hi 375000 else hi)

theorem gas_natural_frames_nonempty : ∀ t, (gasCoimaFrame t true).1 ≤ (gasCoimaFrame t true).2 := by
  intro t; cases t <;> decide

/-- With the cap, all three tiers share the same natural-person maximum (3 750 €). -/
theorem gas_natural_cap_flattens : (gasCoimaFrame .a true).2 = (gasCoimaFrame .c true).2 := by decide

/-- Source: DLR 18/2012/M [corpo] art. 18 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 2012-08-16). -/
def gasEntryIntoForce : Date := (⟨2012, 8, 16⟩ : Date).addDays 30

theorem gas_entry_into_force : gasEntryIntoForce = ⟨2012, 9, 15⟩ := by decide +kernel

/-! ## DLR 9/2013/M -/

/-- Source: DLR 9/2013/M [corpo] art. 3 n.º 3 (vigor 2024-12-05). Designation for three years, renewable, of a public-health specialist or, only if impossible, a specialist in a relevant area, in the medical careers. -/
def healthAuthorityEligible (inMedicalCareer publicHealthSpecialist relevantSpecialist
    publicHealthImpossible : Bool) : Bool :=
  inMedicalCareer && (publicHealthSpecialist || (publicHealthImpossible && relevantSpecialist))

/-- Source: DLR 9/2013/M [corpo] art. 3 n.º 3 (vigor 2024-12-05). Commission length in years. -/
def commissionYears : Nat := 3

/-- Source: DLR 9/2013/M [corpo] art. 3 n.º 5 (vigor 2024-12-05). Renewal of a local delegate's commission is proposed within the 90 days before its end. -/
def renewalProposalInWindow (daysBeforeEnd : Nat) : Bool := daysBeforeEnd ≤ 90

/-- Source: DLR 9/2013/M [corpo] art. 3 n.º 6 (vigor 2024-12-05). After non-renewal, gestão corrente may not exceed 90 days. -/
def gestaoCorrenteOk (daysSinceEnd : Nat) : Bool := daysSinceEnd ≤ 90

/-- Source: DLR 9/2013/M [corpo] art. 3 n.º 8 (vigor 2024-12-05). Accumulation of health-authority functions is authorised (expressly, with reasons) only when a public-health specialist cannot be designated and a relevant-area specialist is. -/
def accumulationMayBeAuthorised (publicHealthImpossible relevantDesignated reasoned : Bool) : Bool :=
  publicHealthImpossible && relevantDesignated && reasoned

/-! ## DLR 5/2023/A -/

/-- Source: DLR 5/2023/A [corpo] art. 3 q) (vigor 1900-01-01). The individual education programme must be revised by the age three years before the compulsory-schooling age limit (a parameter). -/
def peiRevisionAge (ageLimit : Nat) : Nat := ageLimit - 3

/-- Ceiling division. -/
def ceilDiv (n k : Nat) : Nat := (n + k - 1) / k

/-- Source: DLR 5/2023/A [corpo] art. 22 n.º 1 (vigor 1900-01-01). EMAEI teaching-load hours: two per 250 students or fraction up to 500, plus two per 500 students or fraction beyond 500. -/
def emaeiHours (students : Nat) : Nat :=
  2 * ceilDiv (min students 500) 250 + (if students > 500 then 2 * ceilDiv (students - 500) 500 else 0)

/-- Alternative reading of n.º 1 b): the 500-student blocks counted on the whole roll. -/
def emaeiHoursTotalReading (students : Nat) : Nat :=
  2 * ceilDiv (min students 500) 250 + (if students > 500 then 2 * ceilDiv students 500 else 0)

theorem emaei_cliff_at_501 : emaeiHours 500 = 4 ∧ emaeiHours 501 = 6 := by decide

theorem emaei_readings_differ : emaeiHours 1000 = 6 ∧ emaeiHoursTotalReading 1000 = 8 := by decide

/-- Source: DLR 5/2023/A [corpo] art. 22 n.os 2-3 (vigor 1900-01-01). Weekly hours for EMAEI coordination (4), and tempos for a technical opinion with direct assessment (2, in the non-teaching component). -/
def emaeiCoordinationHours : Nat := 4

/-- Source: DLR 5/2023/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). Tempos credited for a technical opinion requiring direct assessment of the student. -/
def technicalOpinionTempos : Nat := 2

end Law.Acts.Varios.P1882
