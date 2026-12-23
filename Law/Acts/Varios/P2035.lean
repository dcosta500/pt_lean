import Law.Common
import Law.Prazos.Counting

/-!
# Varios, batch 2035 — uranium-miners' early pension (DL 28/2005), PSP pre-retirement transition
# (DL 157/2005), social networks CSF/CLAS (DL 115/2006), pharmacy dispensing and State co-payment
# (DL 242-B/2006), entry into force (DL 171/2007, DL 390/2007), TNDM II (DL 158/2007), TNSJ statutes
# (DL 159/2007)

## Articles formalized
* DL 28/2005 [corpo] art. 3 (55-year floor on the anticipated pension age), art. 6 (15-day duty to report
  starting work in the mining sector, leading to suspension), art. 7 (EDM bears the charges; protocol within
  60 days of entry into force).
* DL 157/2005 [decreto] art. 4 (conditions met by 31-12-2005 keep the old pre-retirement regime; retirement
  without reduction after five years of pre-retirement; service up to 31-12-2005 counted with the EPPSP
  art. 62 increase).
* DL 115/2006 [corpo] art. 12 (freguesias of ≤ 500 inhabitants: no own CSF, but must join an
  interfreguesias commission), art. 16 (CSF membership conditions), art. 18 (CSF presidency, two-year
  elected fallback), art. 21 (CLAS composition: ≥ 10 institutions may appoint one representative; five
  representatives per 30 freguesias; representation system above 75 entities or by unanimity), art. 22
  (CLAS membership conditions), art. 24 (CLAS presidency, delegation without subdelegation, two-year
  elected fallback), art. 27 (executive core: odd number 3–7, three mandatory members, two-year elections).
* DL 242-B/2006 [corpo] art. 4 (grounds for refusal, 20-day validity of prescriptions), art. 6 (exit with
  120 days' notice, one-year lock-out save public interest), art. 8 (sending by day 10 of the next month,
  payment one month after that limit).
* DL 171/2007 [corpo] art. 4 (in force 30 days after publication on 2007-05-08 → 2007-06-07).
* DL 390/2007 [corpo] art. 11 (in force 180 days after publication on 2007-12-10 → 2008-06-07).
* DL 158/2007 [decreto] art. 10 (staff transition, option within 30 days), art. 13 (internal regulation
  within 90 days), art. 15 (three-year contrato-programa; first one within 120 days, two years 2008–2009).
* DL 159/2007 [anexo] art. 6 (board of three, three-year renewable term), art. 7 n.º 1 c) (operations above
  25 % of the statutory capital need ministerial approval) and n.º 2 (delegation only on the chair's proposal),
  art. 9 (meetings, quorum, no abstention, casting vote), art. 13 (single auditor: ROC, three years,
  renewable once), art. 15 (artistic director: jury 3 or 5, four-year term renewable twice, nine months'
  notice, interim ≤ 12 months, ≤ 2 own productions a year).

Nothing triaged.

## Modelling choices and readings
* Day periods: "no prazo de k dias" counted from a trigger date `t` is met by any act on or before
  `t.addDays k` (the trigger day not counted). For DL 242-B/2006 art. 4 n.º 2 ("20 dias contados, de forma
  contínua, da data da prescrição") the reading that counts the prescription day as day 1 ends one day earlier;
  `validity_readings_differ` gives the exact day where they part. Note only.
* Month and year periods keep the day of month (no normalisation); the ARS payment deadline of art. 8 n.º 4 is
  day 10 of the second month after the supply month.
* Unknown dates (entry into force of DL 28/2005 and DL 158/2007) are parameters; the EPPSP art. 62 increase
  (DL 157/2005 art. 4 n.º 4) is a parameter in milli-percent, since that text is not in this batch.
* "maioria dos membros que compõem" = more than half of all members; "por maioria" (art. 24 n.º 4, art. 18
  n.º 2 "maioria das entidades") likewise counted on all members/entities.
* DL 115/2006 art. 16 n.º 1 cites "alínea b) do n.º 1 do artigo anterior" but art. 15 has no numbered
  paragraphs; it is read as art. 15 b). Harmless, note only.
* DL 159/2007 art. 9 n.º 1 "por solicitação de dois membros": two board members suffice (at least two).
* Judgment calls (justified case for prescriptions, public interest recognised by INFARMED, "casos excecionais",
  ministerial approvals, relevance for local social development) are Bool inputs.
* A notice of some months before an act is counted back from the act (`Law.Prazos.mesesAntes`): the
  last day is the corresponding one, or the end of a shorter month.

## Findings
* DL 115/2006 art. 27 n.º 3 has a wrong reference: «Os elementos do núcleo executivo não abrangidos
  pelo n.º 1 são eleitos pelos CLAS de dois em dois anos». N.º 1 only sets the number of members
  («número ímpar de elementos, não inferior a três e não superior a sete»). The members who do not
  need an election by the CLAS are those of n.º 2 («Integram obrigatoriamente o núcleo executivo»),
  where the non-profit entity is «eleita entre os parceiros deste grupo», so the reference should
  be to n.º 2. The other members, 0 to 4, are elected (`intended_n3_elects_up_to_four`).
  `elected_literal_eq_zero` only shows what the reference, taken as written, would give.

## Left out
* DL 158/2007 art. 10 n.º 4 and DL 159/2007 art. 7 n.º 1 a), b), d)–p): competences without a decidable
  condition (kept as prose). DL 159/2007 art. 15 n.º 3 (contents of the ministerial despacho).
-/

namespace Law.Acts.Varios.P2035

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- Act on `act` meets a period of `k` days running from `start` (start day not counted). -/
def withinDays (start act : Date) (k : Nat) : Bool := act ≤ start.addDays k

/-- Add `k` months keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Add `k` years keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Absolute majority: more than half of `total`. -/
def absMajority (votes total : Nat) : Bool := total < 2 * votes

/-! ## DL 28/2005 -/

/-- Source: DL 28/2005 [corpo] art. 3 (vigor 1900-01-01). The anticipated old-age pension age may not go below
55 years of age of the beneficiary. -/
def anticipationFloor : Nat := 55

/-- Source: DL 28/2005 [corpo] art. 3 (vigor 1900-01-01). An anticipated access age is admissible only at 55 or
more. -/
def anticipatedAgeAdmissible (age : Nat) : Bool := anticipationFloor ≤ age

/-- Source: DL 28/2005 [corpo] art. 6 (vigor 1900-01-01). Invalidity/old-age pensioners under this decree who
start activity in the mining sector must tell the Centro Nacional de Pensões within 15 days, for suspension. -/
def miningReportDays : Nat := 15

/-- Source: DL 28/2005 [corpo] art. 6 (vigor 1900-01-01). Whether the duty applies and whether it was met;
`none` = no duty (not a pensioner under this decree or no mining activity). -/
def miningReportOk (pensionerUnderDecree startsMining : Bool) (start : Date) (report : Option Date) :
    Option Bool :=
  if pensionerUnderDecree && startsMining then
    some (match report with
          | some r => withinDays start r miningReportDays
          | none => false)
  else none

/-- Source: DL 28/2005 [corpo] art. 6 (vigor 1900-01-01). The pension is to be suspended whenever the duty
arises (the communication is "para efeito de suspensão da pensão"). -/
def pensionSuspended (pensionerUnderDecree startsMining : Bool) : Bool :=
  pensionerUnderDecree && startsMining

/-- Source: DL 28/2005 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Who bears the financial charges. -/
inductive Payer | edm | other deriving DecidableEq, Repr

/-- Source: DL 28/2005 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The charges are borne by Empresa de
Desenvolvimento Mineiro, SGPS, S. A. -/
def chargesPayer : Payer := .edm

/-- Source: DL 28/2005 [corpo] art. 7 n.º 2 n.º 3 (vigor 1900-01-01). The IGFSS–EDM protocol fixing the
charges must be signed within 60 days of the decree's entry into force (`vigor`, a parameter). -/
def protocolInTime (vigor signed : Date) : Bool := withinDays vigor signed 60

theorem age_floor_sharp : anticipatedAgeAdmissible 55 = true ∧ anticipatedAgeAdmissible 54 = false := by
  decide

/-! ## DL 157/2005 -/

/-- Source: DL 157/2005 [decreto] art. 4 n.º 1 (vigor 2013-01-01). Cut-off date of the old regime. -/
def psCutoff : Date := ⟨2005, 12, 31⟩

/-- Source: DL 157/2005 [decreto] art. 4 n.º 1 (vigor 2013-01-01). PSP police staff who met, by 31-12-2005,
the then-applicable conditions for pre-retirement may apply at any time; the application is decided under the
pre-2006 regime. `conditionsMetOn` = date the old conditions were first met. -/
def oldRegimeApplies (police : Bool) (conditionsMetOn : Date) : Bool :=
  police && decide (conditionsMetOn ≤ psCutoff)

/-- Source: DL 157/2005 [decreto] art. 4 n.º 3 (vigor 2013-01-01). Retirement without pension reduction under
the pre-2006 rules is guaranteed to staff who applied under n.º 1, were granted pre-retirement, and complete
five years in that situation (`preRetStart` = start of pre-retirement, `onDate` = date assessed). -/
def retirementWithoutReduction (appliedUnderN1 granted : Bool) (preRetStart onDate : Date) : Bool :=
  appliedUnderN1 && granted && decide (addYears preRetStart 5 ≤ onDate)

/-- Source: DL 157/2005 [decreto] art. 4 n.º 4 (vigor 2013-01-01). Effective service up to 31-12-2005 counts,
for pre-retirement and retirement, with the increase of EPPSP art. 62 (pre-2006 wording); `increase` is that
increase in milli-percent (parameter), service in days. Result in units of 1/100000 day. -/
def countedService (daysUpToCutoff daysAfter : Nat) (increase : Nat) : Nat :=
  daysUpToCutoff * (100000 + increase) + daysAfter * 100000

theorem counted_service_ge_actual (a b inc : Nat) :
    (a + b) * 100000 ≤ countedService a b inc := by
  unfold countedService; rw [Nat.add_mul, Nat.mul_add]; omega

/-! ## DL 115/2006 -/

/-- Source: DL 115/2006 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Freguesias with ≤ 500 inhabitants are not
obliged to form their own CSF. -/
def ownCsfMandatory (inhabitants : Nat) : Bool := 500 < inhabitants

/-- Source: DL 115/2006 [corpo] art. 12 n.º 2 n.º 3 (vigor 1900-01-01). Arrangement of a freguesia: an own CSF,
or an interfreguesias commission (same concelho, created by the CLAS on the juntas' proposal). Small freguesias
must be in an interfreguesias commission. -/
inductive CsfForm | own | interfreguesias | none deriving DecidableEq, Repr

/-- Source: DL 115/2006 [corpo] art. 12 n.º 1 n.º 3 (vigor 1900-01-01). Compliance of a freguesia's arrangement:
large ones need some commission (own as the rule, interfreguesias allowed by n.º 2); small ones must be in an
interfreguesias commission. -/
def csfCompliant (inhabitants : Nat) (f : CsfForm) : Bool :=
  if ownCsfMandatory inhabitants then f != .none else f == .interfreguesias

/-- Source: DL 115/2006 [corpo] art. 16 (vigor 1900-01-01). Category of a candidate CSF member (art. 15
alíneas). -/
inductive CsfCat | junta | publicService | nonProfit | communityGroup | person deriving DecidableEq, Repr

/-- Source: DL 115/2006 [corpo] art. 16 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Admission to a CSF: prior CLAS
membership always; public services (art. 15 b)) must act in the area or be relevant locally; categories c)–e)
need approval by a majority of all CSF members, under the internal-regulation criteria. -/
def csfAdmissible (c : CsfCat) (inClas actsInArea relevant meetsCriteria : Bool)
    (votesFor members : Nat) : Bool :=
  inClas &&
  match c with
  | .junta => true
  | .publicService => actsInArea || relevant
  | _ => meetsCriteria && absMajority votesFor members

/-- Source: DL 115/2006 [corpo] art. 18 n.º 1 n.º 2 (vigor 1900-01-01). CSF chair: the junta president; if
impossible, a member elected every two years by a majority of the entities. -/
def csfChairElectedValid (juntaPresidentImpossible : Bool) (votesFor entities termYears : Nat) : Bool :=
  juntaPresidentImpossible && absMajority votesFor entities && termYears == 2

/-- Source: DL 115/2006 [corpo] art. 21 n.º 1 c) (vigor 1900-01-01). Institutions of one intervention area may
designate a single representative when they are 10 or more. -/
def institutionsMayDesignateOne (institutionsInArea : Nat) : Bool := 10 ≤ institutionsInArea

/-- Source: DL 115/2006 [corpo] art. 21 n.º 1 d) (vigor 1900-01-01). Freguesia seats on the CLAS when the
representative option is used: five representatives per 30 freguesias (each started block of 30 counted). -/
def freguesiaRepresentatives (freguesias : Nat) : Nat := 5 * ((freguesias + 29) / 30)

/-- Source: DL 115/2006 [corpo] art. 21 n.º 1 d) (vigor 1900-01-01). Same, counting only full blocks of 30. -/
def freguesiaRepresentativesFull (freguesias : Nat) : Nat := 5 * (freguesias / 30)

/-- Source: DL 115/2006 [corpo] art. 21 n.º 4 (vigor 1900-01-01). A representation system must be defined in the
internal regulation when the members unanimously deem it necessary or more than 75 entities are represented. -/
def representationSystemRequired (unanimous : Bool) (entities : Nat) : Bool :=
  unanimous || 75 < entities

/-- Source: DL 115/2006 [corpo] art. 22 n.º 1 n.º 2 (vigor 1900-01-01). CLAS admission: art. 21 n.º 1 c) and
n.º 2 a) entities must act in the area or be relevant; n.º 2 b) entities/persons need approval by a majority of
all CLAS members under the regulation's criteria. -/
inductive ClasCat | institution | nonProfit | forProfitOrPerson | other deriving DecidableEq, Repr

/-- Source: DL 115/2006 [corpo] art. 22 n.º 1 n.º 2 (vigor 1900-01-01). Admission test. -/
def clasAdmissible (c : ClasCat) (actsInArea relevant meetsCriteria : Bool) (votesFor members : Nat) : Bool :=
  match c with
  | .institution | .nonProfit => actsInArea || relevant
  | .forProfitOrPerson => meetsCriteria && absMajority votesFor members
  | .other => true

/-- Source: DL 115/2006 [corpo] art. 24 n.º 1 n.º 3 n.º 4 (vigor 1900-01-01). Who may chair the CLAS. -/
inductive ClasChair
  | mayor
  | councillorByDelegation
  | subdelegate
  | electedMember (votesFor members termYears : Nat)

/-- Source: DL 115/2006 [corpo] art. 24 n.º 1 n.º 3 n.º 4 (vigor 1900-01-01). The mayor chairs; may delegate to
a councillor (no subdelegation); if the mayor cannot, another member is elected by majority for two years. -/
def clasChairValid (mayorImpossible : Bool) : ClasChair → Bool
  | .mayor => !mayorImpossible
  | .councillorByDelegation => !mayorImpossible
  | .subdelegate => false
  | .electedMember v n t => mayorImpossible && absMajority v n && t == 2

/-- Source: DL 115/2006 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Size of the executive core: odd, 3 to 7. -/
def coreSizeValid (n : Nat) : Bool := n % 2 == 1 && 3 ≤ n && n ≤ 7

/-- Source: DL 115/2006 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Mandatory members: social security, the
municipality and one elected non-profit. -/
def mandatoryCoreMembers : Nat := 3

/-- Source: DL 115/2006 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Composition check. -/
def coreValid (n : Nat) (hasSS hasCM hasNonProfit : Bool) : Bool :=
  coreSizeValid n && hasSS && hasCM && hasNonProfit

/-- Source: DL 115/2006 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Only to compare: the reference
taken as written. N.º 1 covers all `n` elements, so none is left to elect. -/
def electedLiteral (n : Nat) : Nat := n - n

/-- Source: DL 115/2006 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The rule applied (the reference is
to n.º 2): the elements beyond the three mandatory ones are elected every two years. -/
def electedIntended (n : Nat) : Nat := n - mandatoryCoreMembers

/-- Finding (wrong reference): n.º 3 points to n.º 1, which covers every member. The election
applies all the same, to the members that n.º 2 does not name. -/
theorem elected_literal_eq_zero (n : Nat) : electedLiteral n = 0 := by
  unfold electedLiteral; omega

/-- With the reference to n.º 2, the CLAS elects 0, 2 or 4 members. -/
theorem intended_n3_elects_up_to_four (n : Nat) (h : coreSizeValid n = true) :
    electedIntended n ≤ 4 ∧ electedIntended n % 2 = 0 := by
  unfold coreSizeValid at h; unfold electedIntended mandatoryCoreMembers
  simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  omega

theorem small_freguesia_cannot_stand_alone (h : Nat) (hs : h ≤ 500) :
    csfCompliant h .own = false ∧ csfCompliant h .interfreguesias = true := by
  simp [csfCompliant, ownCsfMandatory]; omega

theorem freguesia_readings_differ :
    freguesiaRepresentatives 31 = 10 ∧ freguesiaRepresentativesFull 31 = 5 ∧
    freguesiaRepresentativesFull 29 = 0 := by decide

/-! ## DL 242-B/2006 -/

/-- Source: DL 242-B/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Prescriptions are valid 20 continuous days
from the prescription date, save duly justified cases (e.g. renewable prescriptions). -/
def prescriptionValidityDays : Nat := 20

/-- Source: DL 242-B/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Within validity (prescription day not
counted, so the last valid day is `prescribed + 20`). -/
def withinValidity (justifiedException : Bool) (prescribed dispensed : Date) : Bool :=
  justifiedException || withinDays prescribed dispensed prescriptionValidityDays

/-- Source: DL 242-B/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Alternative reading: prescription day is
day 1, so the last valid day is `prescribed + 19`. -/
def withinValidityDay1 (justifiedException : Bool) (prescribed dispensed : Date) : Bool :=
  justifiedException || withinDays prescribed dispensed (prescriptionValidityDays - 1)

/-- Source: DL 242-B/2006 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The pharmacy must refuse dispensing a
co-paid prescribed medicine when any of a)–e) holds. -/
def mustRefuse (wrongModel corrected notAuthenticated psychotropicRulesBroken justifiedException : Bool)
    (prescribed dispensed : Date) : Bool :=
  wrongModel || corrected || notAuthenticated ||
  !withinValidity justifiedException prescribed dispensed || psychotropicRulesBroken

theorem validity_readings_differ :
    withinValidity false ⟨2024, 1, 1⟩ ⟨2024, 1, 21⟩ = true ∧
    withinValidityDay1 false ⟨2024, 1, 1⟩ ⟨2024, 1, 21⟩ = false := by decide

/-- Source: DL 242-B/2006 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Exit from the State co-payment system needs
at least 120 days' notice to the ARS: exit date no earlier than notice + 120 days. -/
def exitNoticeOk (noticeGiven exitDate : Date) : Bool := noticeGiven.addDays 120 ≤ exitDate

/-- Source: DL 242-B/2006 [corpo] art. 6 n.º 2 (vigor 1900-01-01). After exit the pharmacy cannot rejoin for one
year, save public interest recognised by INFARMED. -/
def mayRejoin (exitDate request : Date) (publicInterest : Bool) : Bool :=
  publicInterest || addYears exitDate 1 ≤ request

/-- Source: DL 242-B/2006 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Deadline for sending prescriptions and the
monthly invoice to the ARS: day 10 of the month after the supply month (`y`, `m`). -/
def sendDeadline (y m : Nat) : Date := addMonths ⟨y, m, 10⟩ 1

/-- Source: DL 242-B/2006 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The State co-payment is paid within one month
of the sending deadline. -/
def paymentDeadline (y m : Nat) : Date := addMonths (sendDeadline y m) 1

theorem december_supply_paid_by_feb10 : paymentDeadline 2024 12 = ⟨2025, 2, 10⟩ := by decide

/-! ## DL 171/2007 and DL 390/2007 -/

/-- Source: DL 171/2007 [corpo] art. 4 (vigor 1900-01-01). In force 30 days after publication
(DR of 2007-05-08). -/
def dl171_2007_inForce : Date := Date.addDays ⟨2007, 5, 8⟩ 30

/-- Source: DL 390/2007 [corpo] art. 11 (vigor 1900-01-01). In force 180 days after publication
(DR of 2007-12-10). -/
def dl390_2007_inForce : Date := Date.addDays ⟨2007, 12, 10⟩ 180

theorem in_force_dates :
    dl171_2007_inForce = ⟨2007, 6, 7⟩ ∧ dl390_2007_inForce = ⟨2008, 6, 7⟩ := by decide

/-! ## DL 158/2007 (TNDM II) -/

/-- Source: DL 158/2007 [decreto] art. 10 n.º 2 (vigor 2013-03-12). Options of civil servants. -/
inductive StaffOption | stayCivilService | contract deriving DecidableEq, Repr

/-- Source: DL 158/2007 [decreto] art. 10 n.º 1 n.º 2 (vigor 2013-03-12). Regime after transition: contract
staff keep their position; civil servants choosing a) stay in the civil service in posts extinguished when
vacated; choosing b) they move to individual contract with all public service counted for seniority. Returns
(public-service status kept, post extinguished on vacancy, prior service counted). -/
def transition (civilServant : Bool) (opt : StaffOption) : Bool × Bool × Bool :=
  if civilServant then
    match opt with
    | .stayCivilService => (true, true, true)
    | .contract => (false, false, true)
  else (false, false, true)

/-- Source: DL 158/2007 [decreto] art. 10 n.º 3 (vigor 2013-03-12). The option is communicated to the board
within 30 days (counted from entry into force, `vigor` a parameter). -/
def optionInTime (vigor communicated : Date) : Bool := withinDays vigor communicated 30

/-- Source: DL 158/2007 [decreto] art. 13 (vigor 2013-03-12). Internal regulation sent for approval within 90
days of entry into force. -/
def regulationInTime (vigor sent : Date) : Bool := withinDays vigor sent 90

/-- Source: DL 158/2007 [decreto] art. 15 n.º 1 (vigor 2013-03-12). Ordinary contrato-programa length (years). -/
def programmeYears : Nat := 3

/-- Source: DL 158/2007 [decreto] art. 15 n.º 2 (vigor 2013-03-12). The first contrato-programa: signed within
120 days of entry into force, lasting two years (2008 and 2009). -/
def firstProgrammeValid (vigor signed : Date) (startYear years : Nat) : Bool :=
  withinDays vigor signed 120 && startYear == 2008 && years == 2

/-! ## DL 159/2007 (TNSJ statutes) -/

/-- Source: DL 159/2007 [anexo] art. 6 n.º 1 n.º 3 (vigor 2023-10-18). Board: chair plus two members, three-year
renewable term; members stay until replaced. -/
structure BoardRules where
  members : Nat := 3
  termYears : Nat := 3
  renewalsMax : Option Nat := none
  holdOverUntilReplaced : Bool := true

/-- Source: DL 159/2007 [anexo] art. 6 n.º 1 n.º 3 (vigor 2023-10-18). The TNSJ board rules. -/
def tnsjBoard : BoardRules := {}

/-- Source: DL 159/2007 [anexo] art. 7 n.º 1 c) (vigor 2013-03-12). Loans or financial operations above 25 % of
the statutory capital require approval by the finance and culture ministers (amounts in cents). -/
def needsMinisterialApproval (operation statutoryCapital : Cents) : Bool :=
  statutoryCapital * 25 < operation * 100

/-- Source: DL 159/2007 [anexo] art. 7 n.º 1 c) (vigor 2013-03-12). The board may proceed with the operation. -/
def operationAuthorised (operation statutoryCapital : Cents) (approved : Bool) : Bool :=
  !needsMinisterialApproval operation statutoryCapital || approved

/-- Source: DL 159/2007 [anexo] art. 7 n.º 2 (vigor 2013-03-12). Delegation of board competences is valid only on
the chair's proposal and with limits recorded in the minutes. -/
def delegationValid (proposedByChair limitsInMinutes : Bool) : Bool := proposedByChair && limitsInMinutes

theorem exactly_quarter_no_approval (c : Cents) :
    needsMinisterialApproval (c * 25) (c * 100) = false := by
  simp only [needsMinisterialApproval, decide_eq_false_iff_not]; unfold Cents at *
  omega

/-- Source: DL 159/2007 [anexo] art. 9 n.º 1 (vigor 2023-10-18). Ordinary meetings at least fortnightly
(gap in days ≤ 15); extraordinary on call of the chair or at request of two board members or the auditor. -/
def ordinaryGapOk (gapDays : Nat) : Bool := gapDays ≤ 15

/-- Source: DL 159/2007 [anexo] art. 9 n.º 1 (vigor 2023-10-18). Extraordinary meeting is properly triggered. -/
def extraordinaryTriggered (chairCalls : Bool) (membersRequesting : Nat) (auditorRequests : Bool) : Bool :=
  chairCalls || 2 ≤ membersRequesting || auditorRequests

/-- Source: DL 159/2007 [anexo] art. 9 n.º 4 n.º 5 (vigor 2023-10-18). Outcome of a board vote: quorum is a
majority of the members present; no abstention, proxy or postal votes allowed; the chair has a casting vote.
`none` = invalid deliberation. -/
def boardDecision (members present yes no : Nat) (abstentionsOrProxies : Bool) (chairVotedYes : Bool) :
    Option Bool :=
  if !absMajority present members || abstentionsOrProxies || yes + no != present then none
  else if yes > no then some true
  else if no > yes then some false
  else some chairVotedYes

theorem tie_broken_by_chair (c : Bool) : boardDecision 3 2 1 1 false c = some c := by
  cases c <;> decide

/-- Source: DL 159/2007 [anexo] art. 13 n.º 2 n.º 4 (vigor 2013-03-12). The single auditor (and its alternate)
must be a ROC or ROC firm; term of three years renewable only once, so at most six years in total. -/
def auditorAppointmentValid (isRoc alternateIsRoc : Bool) (previousTerms : Nat) : Bool :=
  isRoc && alternateIsRoc && previousTerms ≤ 1

/-- Source: DL 159/2007 [anexo] art. 13 n.º 2 (vigor 2013-03-12). Term of office of the auditor in years. -/
def auditorTermYears : Nat := 3

theorem auditor_max_six_years (k : Nat) (h : auditorAppointmentValid true true k = true) :
    (k + 1) * auditorTermYears ≤ 6 := by
  simp [auditorAppointmentValid] at h; unfold auditorTermYears; omega

/-- Source: DL 159/2007 [anexo] art. 15 n.º 4 (vigor 2023-10-18). Selection jury: three or five members, chaired
by the board chair; with five, one of the board members also sits. -/
def juryValid (size : Nat) (chairIn : Bool) (boardMembersIn : Nat) : Bool :=
  (size == 3 || size == 5) && chairIn && (size != 5 || 1 ≤ boardMembersIn)

/-- Source: DL 159/2007 [anexo] art. 15 n.º 7 (vigor 2023-10-18); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Artistic director's term: four years, renewable without
competition up to twice, on a reasoned board proposal at least nine months before the end of the
current term (dates: `termEnd`, `proposal`). -/
def renewalValid (previousRenewals : Nat) (proposal termEnd : Date) : Bool :=
  previousRenewals < 2 && proposal ≤ mesesAntes termEnd 9

/-- Term that ends on 28 February 2026: the last day for the proposal is 28 May. -/
example :
    renewalValid 0 ⟨2025, 5, 28⟩ ⟨2026, 2, 28⟩ = true ∧
    renewalValid 0 ⟨2025, 5, 29⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 159/2007 [anexo] art. 15 n.º 7 (vigor 2023-10-18). Maximum tenure of one artistic director
without a new competition (years). -/
def maxTenureYears : Nat := 4 * (1 + 2)

/-- Source: DL 159/2007 [anexo] art. 15 n.º 8 (vigor 2023-10-18). The mandate starts on 1 January save duly
reasoned exceptional cases. -/
def mandateStartOk (start : Date) (exceptional : Bool) : Bool :=
  exceptional || (start.m == 1 && start.d == 1)

/-- Source: DL 159/2007 [anexo] art. 15 n.º 9 (vigor 2023-10-18). Interim designation without competition after
resignation or vacancy, for at most 12 months. -/
def interimValid (vacancyOrResignation : Bool) (months : Nat) : Bool :=
  vacancyOrResignation && months ≤ 12

/-- Source: DL 159/2007 [anexo] art. 15 n.º 13 (vigor 2023-10-18). At most two productions a year for which
author's rights are due to the artistic director. -/
def ownProductionsOk (n : Nat) : Bool := n ≤ 2

/-- Source: DL 159/2007 [anexo] art. 15 n.º 10 n.º 11 (vigor 2023-10-18). The deputy serves for the director's
mandate and leaves when the director leaves early. -/
def deputyInOffice (directorInOffice : Bool) : Bool := directorInOffice

theorem max_tenure_twelve : maxTenureYears = 12 ∧ renewalValid 2 ⟨2025, 1, 1⟩ ⟨2026, 1, 1⟩ = false := by
  decide

end Law.Acts.Varios.P2035
