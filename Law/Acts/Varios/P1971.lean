import Law.Common

/-!
# Varios batch 1971: DL 266/2012, DL 106/2017, DL 81-A/2019, DL 114/2019, DL 30-A/2022, DL 54/2022, DL 134/2023

## Articles formalized
* DL 266/2012 art. 12: base pay of IAPMEI intermediate managers as 85 % / 60 % of the vogal's base pay; the same
  proportions for representation expenses (n.º 4 "nos termos do número anterior").
* DL 106/2017 art. 9 (contraordenação grave with the coima of Lei 22/2008 art. 27 n.º 2, negligence punishable,
  art. 27 n.os 3-6 applied: halving for negligence, voluntary payment at the minimum, 40/60 split), art. 13 (entry
  into force 90 days after publication on 2017-08-29).
* DL 81-A/2019 art. 4 (acquisition price = net equity at 2018-12-31 less 10 %; suprimentos at nominal value plus
  interest accrued to entry into force), art. 7 (entry into force on the day after publication 2019-06-17; transfer on
  2019-12-01; statutes amended within 60 days after the transfer).
* DL 114/2019 art. 2 (conditions for fiscal coordenador posts: 10 fiscais, or 5 in small local authorities), art. 6 and
  art. 7 (six-month probation extended to the course length; course at least six months; pass mark 14/20; exemption),
  art. 11 (two years' mandatory stay after probation, indemnity = training costs), art. 15 (90-day option, recruitment
  ban for subsisting functions), art. 16 (10-day transition list; repositioning at an identical amount or an
  automatically created position).
* DL 30-A/2022 art. 3 (10-day opinions, silence = non-opposition), art. 4 (10-day DGEG decision with tacit approval;
  licence requested within three years), art. 4-A (8-day preliminary order, 30-day rejection window, landscape ground
  and its 2 % exception, 20 + 5-day hearing, start of works, exemption up to 1 MW), art. 5 (fence and 0,1 km distance
  rules), art. 6 (community-involvement proposal at 20 MW or 10 wind towers), art. 10 (report 180 days after entry into
  force), art. 11 (in force from the day after publication on 2022-04-18 until 2026-12-31).
* DL 54/2022 art. 4 (earmarked revenue: 20 %, one third, 20 %, 90 % shares), art. 5 (cumulative conditions for the
  national co-financing; 30-day proof of payment), art. 12 (in force until 2026-12-31).
* DL 134/2023 art. 2 (eligibility for the salary premium: first degree awarded in 2023 or later, category A/B income,
  at most 35 in the premium year, no art. 12.º-B CIRS, resident, regularized; joint IRS filing does not exclude).

## Modelling choices and readings
* Day periods are plain calendar days (`Date.addDays`); none of the acts says otherwise. Year periods use `addYears`
  (same day, 29 February clamped to 28). Durations given in months (probation, course, stay) are Nat month counts.
* Rates are `Rate` (milli-percent); amounts `Cents`, kept exact (no rounding: the texts do not round). DL 54/2022 art. 4
  mixes 20 %, 1/3 and 90 %, so the earmarked total is returned in units of 1/300 cent.
* DL 106/2017 art. 9: Lei 22/2008 art. 27 n.º 2 (read from the DB) is the frame 250-25 000 € (natural person) /
  500-50 000 € (legal person); art. 27 n.º 3 halves both limits for negligence.
* DL 114/2019 art. 15 n.º 2 and art. 16 n.º 2 and DL 54/2022 art. 5 n.º 4 a): the start of the 90-day option period, the
  entry into force of DL 114/2019, and the event starting the 30-day proof period are not in the batch text; parameters.
* DL 81-A/2019 art. 4 n.º 2: a negative net equity would give a negative price under the literal formula; kept literal.
* DL 30-A/2022 art. 4-A n.º 6 b) "área inferior a 2 % da totalidade afeta" is read as: the area already allocated to
  such projects is below 2 % of the municipal territory.
* DL 30-A/2022 art. 5: "preferencialmente" items (hedges, 0,1 km distance) are recorded as preferences; the fauna
  passage of artificial fences "até, pelo menos, 50 cm" is read as mandatory.

## Findings
None.

## Notes
* DL 106/2017 art. 13: 2017-08-29 + 90 days = 2017-11-27, the vigor date the DB shows for the act's other articles
  (`dl106_entry_into_force`).
* DL 114/2019 art. 6/7: since the course lasts at least six months, the probation always equals the course length; the
  six months of art. 6 never bind on their own (`probation_eq_course`). Harmless.
* DL 114/2019 art. 2 n.º 4 can never be met in a local authority with fewer than 10 fiscais, so there n.º 5 is the only
  route (`n4_unreachable_when_few_fiscais`).
* DL 81-A/2019: 33 500 shares at 67 % imply exactly 50 000 shares in all (`siresp_shares_consistent`). Interest on the
  suprimentos runs only to entry into force (2019-06-18), while the credits pass on 2019-12-01: 166 days without
  interest under the literal text (`suprimentos_interest_gap_days`); this is the agreed commercial term, not a finding.
* DL 30-A/2022 art. 4-A n.º 13 cites "n.º 4 do artigo seguinte"; the following article (art. 5) has no n.º 4. The
  duty to inform the DGEG stands regardless, so it is a drafting slip, not a finding. Art. 3 n.º 1 "sem prejuízo do n.º 4
  do artigo anterior" is not modelled (art. 2 is outside the batch).
* DL 30-A/2022 art. 4-A: the 20-day hearing notice plus 5-day hearing fits inside the 30-day rejection window
  (`hearing_fits_rejection_window`). DL 30-A/2022 and DL 54/2022 are both still in force at the DB snapshot.

## Left out
The illustrative list of community measures (DL 30-A/2022 art. 6 n.º 2), the RJUE grounds themselves (art. 4-A n.º 5),
DL 114/2019 art. 15 n.os 3 and 5 (communication, referral to Centros Qualifica). Triaged: DL 186/2014 art. 29 and
DL 187/2014 art. 32 (symbols approved by despacho).
-/

namespace Law.Acts.Varios.P1971

open Law

/-- Same day `k` years later, 29 February clamped to the end of February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## DL 266/2012 art. 12 -/

inductive IapmeiIntermediate | diretor | chefeDepartamento
  deriving DecidableEq, Repr

/-- Source: DL 266/2012 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Percentage of the vogal's base pay: director 85 %
(1.º grau, n.º 1), chefe de departamento 60 % (2.º grau, n.º 2). -/
def iapmeiShare : IapmeiIntermediate → Rate
  | .diretor => 85000
  | .chefeDepartamento => 60000

/-- Source: DL 266/2012 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Base pay, exact, in 10⁻⁵ cent. -/
def iapmeiBasePay (c : IapmeiIntermediate) (vogalBase : Cents) : Int := scaled vogalBase (iapmeiShare c)

/-- Source: DL 266/2012 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Representation expenses in the same proportions. -/
def iapmeiRepresentation (c : IapmeiIntermediate) (vogalRep : Cents) : Int := scaled vogalRep (iapmeiShare c)

theorem iapmei_ordering (v : Cents) (h : 0 < v) :
    iapmeiBasePay .chefeDepartamento v < iapmeiBasePay .diretor v ∧ iapmeiBasePay .diretor v < scaled v 100000 := by
  simp only [iapmeiBasePay, iapmeiShare, scaled]; unfold Cents at *; omega

/-! ## DL 106/2017 art. 9 and 13 -/

inductive Agent | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: Lei 22/2008 [decreto] art. 27 n.º 2 (vigor 2008-05-13). Coima frame (min, max) for contra-ordenações graves,
in cents; n.º 3: halved for negligence. -/
def statCoimaFrame (a : Agent) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match a with
    | .singular => (25000, 2500000)
    | .colectiva => (50000, 5000000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Behaviours punished by DL 106/2017 art. 9 n.º 1. -/
inductive AccidentStatBreach | art3n2 | art4 | portariaDeadline
  deriving DecidableEq, Repr

/-- Source: DL 106/2017 [corpo] art. 9 n.º 1-3 (vigor 1900-01-01). Every listed breach is a contraordenação grave
punished with Lei 22/2008 art. 27 n.º 2; negligence punishable (n.º 2) with art. 27 n.º 3 halving (n.º 3). -/
def accidentStatCoima (_b : AccidentStatBreach) (a : Agent) (negligent : Bool) : Cents × Cents :=
  statCoimaFrame a negligent

/-- Source: DL 106/2017 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Via Lei 22/2008 art. 27 n.º 5: voluntary payment by the
minimum of the frame. -/
def voluntaryPayment (b : AccidentStatBreach) (a : Agent) (negligent : Bool) : Cents :=
  (accidentStatCoima b a negligent).1

/-- Source: Lei 22/2008 [decreto] art. 27 n.º 6 (vigor 2008-05-13). Split of collected fines on the mainland:
(statistical authorities 40 %, State 60 %); in the Autonomous Regions all goes to the Region. Exact, 10⁻⁵ cent. -/
def statCoimaSplit (amount : Cents) (autonomousRegion : Bool) : Int × Int × Int :=
  if autonomousRegion then (0, 0, scaled amount 100000) else (scaled amount 40000, scaled amount 60000, 0)

theorem statCoima_negligent_halved (b : AccidentStatBreach) (a : Agent) :
    (accidentStatCoima b a true).2 * 2 = (accidentStatCoima b a false).2 ∧
    (accidentStatCoima b a true).1 * 2 = (accidentStatCoima b a false).1 := by
  cases b <;> cases a <;> decide

theorem statCoimaSplit_total (x : Cents) (r : Bool) :
    (statCoimaSplit x r).1 + (statCoimaSplit x r).2.1 + (statCoimaSplit x r).2.2 = scaled x 100000 := by
  cases r <;> simp [statCoimaSplit, scaled] <;> unfold Cents at * <;> omega

/-- Source: DL 106/2017 [corpo] art. 13 (vigor 1900-01-01). Entry into force 90 days after publication (2017-08-29). -/
def dl106EntryIntoForce : Date := Date.addDays ⟨2017, 8, 29⟩ 90

theorem dl106_entry_into_force : dl106EntryIntoForce = ⟨2017, 11, 27⟩ := by decide +kernel

/-! ## DL 81-A/2019 art. 4 and 7 -/

/-- Source: DL 81-A/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). 33 500 shares of 32,29 € (67 % of the capital). -/
def sirespSharesTransferred : Nat := 33500
/-- Source: DL 81-A/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Nominal value per share in cents. -/
def sirespNominal : Cents := 3229

theorem siresp_shares_consistent :
    sirespSharesTransferred * 100 % 67 = 0 ∧ sirespSharesTransferred * 100 / 67 = 50000 ∧
    (sirespSharesTransferred : Int) * sirespNominal = 108171500 := by decide

/-- Source: DL 81-A/2019 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Price = net equity at 2018-12-31 less 10 %, exact in
10⁻⁵ cent. -/
def sirespPrice (netEquity2018 : Cents) : Int := scaled netEquity2018 90000

/-- Source: DL 81-A/2019 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Suprimentos pass at nominal value plus interest
accrued up to the decree's entry into force. -/
def suprimentosPrice (nominal interestToEntry : Cents) : Cents := nominal + interestToEntry

/-- Source: DL 81-A/2019 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication
(2019-06-17), except art. 2 n.º 4, which takes effect with the transfer. -/
def dl81AEntryIntoForce : Date := Date.addDays ⟨2019, 6, 17⟩ 1

/-- Source: DL 81-A/2019 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Transfer of shares and suprimentos. -/
def sirespTransferDate : Date := ⟨2019, 12, 1⟩

/-- Source: DL 81-A/2019 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Statutes amended at most 60 days after the transfer. -/
def sirespStatutesDeadline : Date := Date.addDays sirespTransferDate 60

/-- Source: DL 81-A/2019 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Whether the statutes amendment on `d` is timely. -/
def statutesAmendmentTimely (d : Date) : Bool := decide (d ≤ sirespStatutesDeadline)

theorem siresp_dates :
    dl81AEntryIntoForce = ⟨2019, 6, 18⟩ ∧ sirespStatutesDeadline = ⟨2020, 1, 30⟩ := by decide +kernel

theorem suprimentos_interest_gap_days :
    sirespTransferDate.toDays - dl81AEntryIntoForce.toDays = 166 := by decide +kernel

/-! ## DL 114/2019 -/

/-- Source: DL 114/2019 [decreto] art. 2 n.º 4-5 (vigor 1900-01-01). May a fiscal coordenador post be provided for?
n.º 4: need to coordinate at least 10 fiscais and budget; n.º 5: local authority with fewer than 10 fiscais in total:
need to coordinate at least 5, impossibility within the organic structure, and budget (cumulative). -/
def coordinatorPostAllowed (localAuthority : Bool) (totalFiscais toCoordinate : Nat)
    (budgeted impossibleInStructure : Bool) : Bool :=
  if localAuthority && decide (totalFiscais < 10) then
    decide (5 ≤ toCoordinate) && impossibleInStructure && budgeted
  else
    decide (10 ≤ toCoordinate) && budgeted

theorem n4_unreachable_when_few_fiscais (total k : Nat) (h : total < 10) (hk : k ≤ total) :
    ¬ (10 ≤ k) := by omega

/-- Source: DL 114/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Minimum course length in months. -/
def courseMinMonths : Nat := 6

/-- Source: DL 114/2019 [decreto] art. 6 (vigor 1900-01-01). Probation lasts six months, but (art. 7 n.º 3) equals the
course length when that is longer. -/
def probationMonths (courseMonths : Nat) : Nat := max 6 courseMonths

theorem probation_eq_course (c : Nat) (h : courseMinMonths ≤ c) : probationMonths c = c := by
  simp only [probationMonths, courseMinMonths] at *; omega

/-- Source: DL 114/2019 [decreto] art. 7 n.º 1, 4-5 (vigor 1900-01-01). Integration requires passing the course
(final grade ≥ 14 on 0-20) unless exempt: attending or having attended a course when the portaria entered into force. -/
def courseRequirementMet (grade : Nat) (exemptUnderN5 : Bool) : Bool :=
  exemptUnderN5 || (decide (14 ≤ grade) && decide (grade ≤ 20))

/-- Source: DL 114/2019 [decreto] art. 11 n.º 1-2 (vigor 1900-01-01). Recruits by concurso who leave the body before two
years (24 months) after the end of probation owe the training costs of the course attributable to them. -/
def permanenceIndemnity (recruitedByConcurso : Bool) (monthsAfterProbation : Nat) (trainingCosts : Cents) : Cents :=
  if recruitedByConcurso && decide (monthsAfterProbation < 24) then trainingCosts else 0

/-- Source: DL 114/2019 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Option for assistente operacional within 90 days;
the start of the period is not stated, so it is a parameter. -/
def optionTimely (start d : Date) : Bool := decide (start ≤ d) && decide (d ≤ Date.addDays start 90)

/-- Source: DL 114/2019 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Only workers integrated in the subsisting careers or
holding the subsisting categories may be recruited or moved into the corresponding functions. -/
def mayRecruitForSubsistingFunctions (integratedInSubsisting : Bool) : Bool := integratedInSubsisting

/-- Source: DL 114/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Nominal transition list within 10 days of entry into
force (date parameter). -/
def transitionListTimely (entryIntoForce d : Date) : Bool := decide (d ≤ Date.addDays entryIntoForce 10)

/-- Result of repositioning: an existing position (index into the level amounts) or an automatically created one. -/
inductive Reposition | existing (idx : Nat) (amount : Cents) | created (amount : Cents)
  deriving DecidableEq, Repr

def Reposition.amount : Reposition → Cents
  | .existing _ a => a
  | .created a => a

/-- First index whose amount equals `p`. -/
def findLevel (levels : List Cents) (p : Cents) : Option Nat :=
  levels.findIdx? (· == p)

/-- Source: DL 114/2019 [decreto] art. 16 n.º 3-4 (vigor 1900-01-01). Repositioned at the position whose level equals the
current base pay (with integration adicionais); if none, at an automatically created position of that amount. -/
def reposition (levels : List Cents) (currentPay : Cents) : Reposition :=
  match findLevel levels currentPay with
  | some i => .existing i currentPay
  | none => .created currentPay

theorem reposition_preserves_pay (levels : List Cents) (p : Cents) : (reposition levels p).amount = p := by
  unfold reposition; split <;> rfl

/-! ## DL 30-A/2022 -/

/-- Source: DL 30-A/2022 [corpo] art. 11 (vigor 2024-12-31). Entry into force on the day after publication (2022-04-18). -/
def dl30AEntryIntoForce : Date := Date.addDays ⟨2022, 4, 18⟩ 1

/-- Source: DL 30-A/2022 [corpo] art. 11 (vigor 2024-12-31). In force until 31 December 2026. -/
def dl30AInForce (d : Date) : Bool := decide (dl30AEntryIntoForce ≤ d) && decide (d ≤ ⟨2026, 12, 31⟩)

/-- Outcome of a mandatory opinion or of a decision subject to a deadline. -/
inductive SilenceOutcome | expressDecision | nonOpposition | tacitApproval | pending
  deriving DecidableEq, Repr

/-- Source: DL 30-A/2022 [corpo] art. 3 n.º 1-2 (vigor 1900-01-01). Opinions due within 10 days of receipt; with no opinion
by then, it counts as non-opposition. `issued` = day the opinion was issued, if any; `today` the evaluation date. -/
def sectoralOpinion (received today : Date) (issued : Option Date) : SilenceOutcome :=
  let deadline := Date.addDays received 10
  match issued with
  | some d => if d ≤ deadline then .expressDecision else .nonOpposition
  | none => if deadline < today then .nonOpposition else .pending

/-- Source: DL 30-A/2022 [corpo] art. 4 n.º 2 (vigor 1900-01-01). DGEG decides on tests / experimental operation within 10
days of the prior notification; failing that, tacit approval. -/
def dgegTestDecision (notified today : Date) (decided : Option Date) : SilenceOutcome :=
  let deadline := Date.addDays notified 10
  match decided with
  | some d => if d ≤ deadline then .expressDecision else .tacitApproval
  | none => if deadline < today then .tacitApproval else .pending

/-- Source: DL 30-A/2022 [corpo] art. 4 n.º 1, 3 (vigor 1900-01-01). Operation may start after the grid operator's
communication and prior notice to the DGEG, without licence; the licence/certificate is requested within three years
of that communication. -/
def licenceRequestTimely (communication request : Date) : Bool :=
  decide (communication ≤ request) && decide (request ≤ addYears communication 3)

/-- Source: DL 30-A/2022 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Entry into operation after the licensing deadline of
DL 15/2022 (a parameter) makes the capacity reservation title or prior registration lapse. -/
def reservationLapses (licensingDeadline entryIntoOperation : Date) : Bool := decide (licensingDeadline < entryIntoOperation)

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 11 (vigor 2022-10-20). Projects up to 1 MW (1000 kW) are exempt from
urban prior control (they only notify the municipality, n.º 12). -/
def exemptFromUrbanControl (powerKW : Nat) : Bool := decide (powerKW ≤ 1000)

/-- Preliminary order of the mayor under art. 4-A n.º 4. -/
inductive PreliminaryOrder | aperfeicoamento | rejeicaoLiminar | none
  deriving DecidableEq, Repr

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 4 (vigor 2022-10-20). Within 8 days: improvement order if identification
(applicant, request, location) or an indispensable opinion/licence is missing and cannot be supplied ex officio;
otherwise liminary rejection if other instruction elements are missing or the request is manifestly unlawful. -/
def preliminaryOrder (missingIdentOrIndispensable otherElementsMissing manifestlyUnlawful : Bool) : PreliminaryOrder :=
  if missingIdentOrIndispensable then .aperfeicoamento
  else if otherElementsMissing || manifestlyUnlawful then .rejeicaoLiminar
  else .none

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 4 (vigor 2022-10-20). Deadline for the preliminary order. -/
def preliminaryOrderDeadline (submitted : Date) : Date := Date.addDays submitted 8

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 6-7 (vigor 2022-10-20). Landscape ground of rejection available unless a
favourable (or conditionally favourable, express or tacit) DIA exists, or projects already allocated (counted per n.º 7,
in any area unit) cover less than 2 % of the municipal territory. -/
def landscapeGroundAvailable (favourableDIA : Bool) (allocatedArea municipalArea : Nat) : Bool :=
  !(favourableDIA || decide (allocatedArea * 100 < 2 * municipalArea))

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 5, 8 (vigor 2022-10-20). Days after saneamento: notice of intention to
reject within 20, hearing within 5 of the notice, rejection within 30. -/
def rejectionWindowDays : Nat := 30
/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 8 (vigor 2022-10-20). Notice of intention to reject and hearing period. -/
def hearingNoticeDays : Nat := 20
/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 8 (vigor 2022-10-20). Hearing period after notice. -/
def hearingDays : Nat := 5

theorem hearing_fits_rejection_window : hearingNoticeDays + hearingDays ≤ rejectionWindowDays := by decide

/-- Source: DL 30-A/2022 [corpo] art. 4-A n.º 5, 9 (vigor 2022-10-20). Works may start on `d` when no express rejection
was issued within 30 days of saneamento (a rejection issued later does not stop it under n.º 9). -/
def mayStartWorks (saneamento d : Date) (rejectedOn : Option Date) : Bool :=
  let deadline := Date.addDays saneamento rejectionWindowDays
  decide (deadline < d) &&
    match rejectedOn with
    | some r => decide (deadline < r)
    | none => true

/-- Source: DL 30-A/2022 [corpo] art. 5 c) (vigor 1900-01-01). Fences: live hedges preferred; an artificial fence must
let fauna pass through mesh up to at least 50 cm height. -/
def fenceCompliant (liveHedge : Bool) (faunaMeshHeightCm : Nat) : Bool :=
  liveHedge || decide (50 ≤ faunaMeshHeightCm)

/-- Source: DL 30-A/2022 [corpo] art. 5 d) (vigor 1900-01-01). Preferential distance of at least 0,1 km (100 m) from rural
settlements and urban land, except urban land for economic activity. A preference, not a condition. -/
def distancePreferenceMet (distanceM : Nat) (urbanForEconomicActivity : Bool) : Bool :=
  urbanForEconomicActivity || decide (100 ≤ distanceM)

/-- Source: DL 30-A/2022 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Proposal of community-involvement projects required at
20 MW (20 000 kW) or more, or for wind farms with at least 10 towers. -/
def communityProjectRequired (powerKW : Nat) (wind : Bool) (towers : Nat) : Bool :=
  decide (20000 ≤ powerKW) || (wind && decide (10 ≤ towers))

/-- Source: DL 30-A/2022 [corpo] art. 10 (vigor 1900-01-01). DGEG/APA report due 180 days after entry into force. -/
def dl30AReportDeadline : Date := Date.addDays dl30AEntryIntoForce 180

theorem dl30A_dates :
    dl30AEntryIntoForce = ⟨2022, 4, 19⟩ ∧ dl30AReportDeadline = ⟨2022, 10, 16⟩ ∧ dl30AInForce snapshot = true := by
  decide +kernel

/-! ## DL 54/2022 -/

/-- Revenue bases of DL 54/2022 art. 4 (cents). -/
structure RevenueBases where
  taxes : Cents            -- a)
  lei10Balances : Cents    -- b)
  roadFinesForces : Cents  -- c) forces' share, DL 369/99 art. 1 n.º 1 b)
  roadFinesC : Cents       -- d) DL 369/99 art. 1 n.º 1 c)
  airportFee : Cents       -- e) forces' share of the airport security fee
  fga : Cents              -- f)
  realEstate : Cents       -- g) alienation / other exploitation of real estate
  vatRefunds : Cents       -- h)
  other : Cents            -- i)

/-- Source: DL 54/2022 [decreto] art. 4 (vigor 1900-01-01). Earmarked revenue in units of 1/300 cent: a), b), f), h), i)
in full; c) 20 %; d) one third; e) 20 %; g) 90 %. -/
def earmarked300 (r : RevenueBases) : Int :=
  300 * (r.taxes + r.lei10Balances + r.fga + r.vatRefunds + r.other)
  + 60 * r.roadFinesForces + 100 * r.roadFinesC + 60 * r.airportFee + 270 * r.realEstate

/-- Source: DL 54/2022 [decreto] art. 5 n.º 2 (vigor 1900-01-01). National co-financing only when cumulatively: the
acquisition is planned and approved under the decree, authorized by the minister, and the application approved. -/
def nationalCofinancing (plannedApproved ministerAuthorized applicationApproved : Bool) : Bool :=
  plannedApproved && ministerAuthorized && applicationApproved

/-- Source: DL 54/2022 [decreto] art. 5 n.º 4 a) (vigor 1900-01-01). Proof of payment to SGMAI within 30 days (start
event not stated: parameter). -/
def proofOfPaymentTimely (start sent : Date) : Bool := decide (sent ≤ Date.addDays start 30)

/-- Source: DL 54/2022 [decreto] art. 12 (vigor 1900-01-01). In force until 31 December 2026; commitments beyond that
date remain financed. -/
def dl54InForce (d : Date) : Bool := decide (d ≤ ⟨2026, 12, 31⟩)

/-- Source: DL 54/2022 [decreto] art. 12 (vigor 1900-01-01). A commitment remains financed if made while in force. -/
def commitmentFinanced (committedOn : Date) : Bool := dl54InForce committedOn

theorem dl54_in_force_at_snapshot : dl54InForce snapshot = true := by decide +kernel

/-! ## DL 134/2023 art. 2 -/

structure PremiumApplicant where
  firstDegreeYear : Nat        -- year of the first licenciado/mestre degree (or recognized foreign degree)
  hasQualifyingDegree : Bool
  catAorBIncome : Bool
  ageInPremiumYear : Nat
  art12BCIRS : Bool
  resident : Bool
  regularized : Bool
  filesIRSinPT : Bool
  jointFiling : Bool

/-- Source: DL 134/2023 [corpo] art. 2 n.º 1, 3, 4 (vigor 2026-05-27). Eligibility for the salary premium: IRS return in
Portugal, first degree awarded in 2023 or later, category A or B income, at most 35 in the premium year, no art. 12.º-B
CIRS, residence, regularized tax and contribution status; joint filing (n.º 4) does not exclude. -/
def premiumEligible (a : PremiumApplicant) : Bool :=
  a.filesIRSinPT && a.hasQualifyingDegree && decide (2023 ≤ a.firstDegreeYear) && a.catAorBIncome &&
  decide (a.ageInPremiumYear ≤ 35) && !a.art12BCIRS && a.resident && a.regularized

theorem premium_joint_filing_irrelevant (a : PremiumApplicant) (b : Bool) :
    premiumEligible { a with jointFiling := b } = premiumEligible a := rfl

/-- A first degree before 2023 excludes even a master's awarded later ("primeiro grau académico obtido"). -/
theorem premium_first_degree_counts (a : PremiumApplicant) (h : a.firstDegreeYear < 2023) :
    premiumEligible a = false := by
  simp [premiumEligible]; intros; omega

end Law.Acts.Varios.P1971
