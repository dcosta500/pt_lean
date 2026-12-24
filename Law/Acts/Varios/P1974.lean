import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1974: Joker prize control and payment (Portaria 550/2001), GMO-free zones (Portaria 904/2006),
# injunction transition (Portaria 220-A/2008), medical staff appraisal (Portaria 209/2011), IDA youth-association
# support (Portaria 155/2013), fishing VMS exemption (Portaria 286-D/2014)

## Articles formalized
* Portaria 550/2001 art. 13 n.º 5 (sampling below 5 000 €, direct jury control from 5 000 €), art. 15 (place and
  method of payment by value band, terminal and online channels, identification means, start of payment, legal
  representatives, 90-day lapse), art. 16 (who may complain, written / remote form with required elements, 12 / 60-day
  lapse period from the contest date, accumulation rule).
* Portaria 904/2006 art. 4 (3000 ha contiguous, competent DRA = largest share, 30 working days to decide), art. 7
  (5 years from publication, automatic renewal if circumstances unchanged), art. 10 (renewal request at least 30 days
  before the end, signed by all requesting farmers), art. 12 (municipal initiative: positive opinion of farmers'
  structures, absolute majority of the votes of members present).
* Portaria 220-A/2008 art. 10 (one year for electronic payment), art. 15 (paper title: 1/3 UC), art. 16 (transitional
  filing modes, the date each counts from, which count as electronic).
* Portaria 209/2011 art. 2 (personal scope), art. 9 (individual objectives: ≥ 3 domains incl. a) and e), weights 60-85 %
  for domain a), ≥ 50 % quantification, 2-5 indicators, written grounds without agreement), art. 13 (weighted final
  score, ≥ 60 % / ≤ 40 %), art. 14 n.º 2 (external experts, ≥ 1 year), art. 15 (single appraiser or 3- / 2-member team,
  majority with the chair prevailing on a tie), art. 16 (appraisal of team members: 2 elected + 1 designated, or all
  designated; majority).
* Portaria 155/2013 art. 3 (eligible entities, ages 18-30 and 18-35), art. 4 (electronic filing within 5 working days of
  the IEFP application, with proof), art. 5 (70 % / 30 % tranches, proportional recalculation, refunds, first-come
  allocation within the budget), art. 6 (final report within 30 days; late / missing → full refund).
* Portaria 286-D/2014 art. 1 (vessels 12 m ≤ length < 15 m) and art. 2 (exemption conditions and exclusions).

## Modelling choices and readings
* Money in cents, lengths in centimetres, areas in hundredths of a hectare, sea time in minutes, weights in percent.
* «decorridos N dias sobre / a contar de» a date: the period ends on `date + N` (`addDays`). Years
  end on the same day N years later, or the last day of the month if it does not exist
  (`addYears`). Working days are an input predicate; «no prazo de N dias úteis contados a partir
  de» a date ends on the N-th working day after it.
* Portaria 550/2001: the contest (concurso) date and the draw (sorteio) date are taken as the same day. Art. 15 n.º 5
  «após o prazo das reclamações» uses the 12-day period of art. 16 n.º 4, so payment of a big prize starts on day 13.
* Portaria 550/2001 art. 16 n.º 4 «acumulação com prémios de valor superior a 5000»: accumulation is an input list of
  the other prizes on the same receipt; the clause is applied literally (strictly above 5 000 €).
* Portaria 904/2006 art. 4 n.º 2 «a maior parte da área»: read as the DRA with the strictly largest share (plurality).
* Portaria 209/2011 art. 9: each objective belongs to one domain of n.º 1 and carries a weight in percent of the
  «objectivos individuais» parameter; n.º 3 i) is read on the same base (sum of weights of quantification objectives).
* Portaria 209/2011 art. 15 n.º 8: «votação da maioria … prevalecendo, em caso de empate, a apreciação» of the chair:
  any vote without a strict majority (2-2 is impossible; 1-1 in a 2-member team, 1-1-1 in a 3-member team) is a tie.
* Portaria 155/2013 art. 5 n.º 9: proportional recalculation kept exact (`amount × actual / planned` compared by
  cross-multiplication); the statute gives no rounding.
* Portaria 220-A/2008 art. 10 states no starting event for the one-year period; it is an input.

## Findings
* `art16_majority_none_on_three_way_split`, `art15_three_way_split_chair`: Portaria 209/2011 art. 16
  n.º 6 («é a que resultar da votação da maioria dos elementos da equipa de avaliação») has no rule
  for a vote without a majority, such as three different scores, unlike art. 15 n.º 8,
  «prevalecendo, em caso de empate, a apreciação efetuada pelo avaliador a que se refere a alínea a)
  do n.º 2». The parameter does not stay without a result: the Código do Procedimento Administrativo
  (DL 4/2015, anexo) has the general rules. By art. 32 n.º 2, without a majority or a tie,
  «procede-se imediatamente a nova votação» and, if that fails, the next meeting decides by «maioria
  relativa»; by art. 33 n.º 1, «Em caso de empate na votação, o presidente tem voto de qualidade,
  ou, sendo caso disso, de desempate, salvo se a votação se tiver efetuado por escrutínio secreto»,
  the case of n.os 2 and 3 (a new vote and, in the end, «maioria relativa»). By art. 31 n.º 2, «As
  deliberações que envolvam um juízo de valor sobre comportamentos ou qualidades de pessoas são
  tomadas por escrutínio secreto»: if this evaluation is one of them, the president has no casting
  vote. Art. 16 n.º 1 does not name a president, who then depends on the election of CPA art. 21
  n.º 1 («a eleger pelos membros que o compõem»). Only in the case of art.
  16 n.º 5 is there a person with the powers of the evaluator of art. 15 n.º 2 a), the one who
  presides there.

## Notes (not findings)
* Portaria 550/2001 art. 16 n.º 4 uses «igual ou superior a 5000» for the 12-day period but «superior a 5000» for the
  accumulation exception: a small prize on a receipt with a prize of exactly 5 000 € keeps 60 days while that prize has
  12 (`accumulation_boundary`). Probably a slip; it only matters at exactly 5 000 €.
* Portaria 550/2001: the value bands of art. 13 n.º 5, art. 15 n.º 1-2 and n.º 3 / n.º 6 all switch at 5 000 €
  (`dept_only_iff_direct_control`, `terminal_dept_iff_online_inperson`); every complaint period closes before the
  90-day lapse of the right to the prize (`complaint_closes_before_lapse`).
* Portaria 904/2006 art. 10 says «Decorrido o prazo» yet requires the request 30 days before the end of the period;
  modelled as the 30-day advance rule. Art. 4 n.º 2: with two DRAs holding equal largest shares no DRA is competent
  (`dra_tie_none`). Art. 3 c) (read this session) waives the area documents for a whole-municipality zone but not the
  3000 ha minimum of art. 4 n.º 1.
* Portaria 220-A/2008 art. 16: a filer without CITIUS access who delivers the file under n.º 3 has the delivery date
  even if the fee is confirmed later, while under n.º 2 the later confirmation date counts
  (`no_citius_date_earlier`). N.º 1 and 2 expired on 2008-04-30.
* Portaria 209/2011 art. 13 n.º 2: with the two weights summing to 100 the minimum 60 % and maximum 40 % are the same
  condition (`art13_bounds_equiv`). In a 2-member team (art. 15 n.º 3) the chair's assessment always prevails
  (`art15_two_member_chair_prevails`).
* Portaria 155/2013 art. 5: when an internship ends before 70 % of its planned duration the recalculated support is
  below the 70 % first tranche already paid (`early_end_below_first_tranche`).

## Left out
Portaria 550/2001 art. 13 n.º 1-4 and art. 15 n.º 3 a), g), h), n.º 9 (operations of the central system); Portaria
904/2006 art. 12 n.º 5-6 publicity (procedure) and n.º 4 (elided in the DB); Portaria 209/2011 art. 9 n.º 2 (kinds
of objective) beyond the quantification flag, art. 14 n.º 1 (list of participants); Portaria 155/2013 art. 5 n.º 3-4
eligible expense kinds (input), n.º 10 and art. 6 n.º 3 (inspection powers). Triaged: Portaria 220-A/2008 art. 4 and
art. 17 (spent transitional rules).
-/

namespace Law.Acts.Varios.P1974

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- Same day `k` years later, or the last day of the month if it does not exist. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Portaria 550/2001 (Joker) -/

/-- Source: Portaria 550/2001 [corpo] art. 13 n.º 5 (vigor 2013-03-22). 5 000 € threshold, in cents. -/
def bigPrize : Cents := 500000

inductive Control | sampling | directByJury
  deriving DecidableEq, Repr

/-- Source: Portaria 550/2001 [corpo] art. 13 n.º 5 (vigor 2013-03-22). Winning bets below 5 000 € are checked by sampling, from 5 000 € directly by the jury. -/
def prizeControl (v : Cents) : Control := if v < bigPrize then .sampling else .directByJury

inductive PayPlace | anyMediatorOrDept | deptOnly
  deriving DecidableEq, Repr

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 1 (vigor 2017-07-28). Below 5 000 €: any mediator or the Departamento de Jogos; n.º 2: from 5 000 € only the Departamento de Jogos. -/
def payPlace (v : Cents) : PayPlace := if v < bigPrize then .anyMediatorOrDept else .deptOnly

inductive TerminalPay | cashPaid | bankTransfer | bankTransferAfterId | deptTransferAfterId
  deriving DecidableEq, Repr

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 3 (vigor 2017-07-28). Receipt bets: b) ≤ 150 € paid and stamped "PAGO"; c) 150-2 000 € bank transfer; e) 2 000-5 000 € transfer after identification at a mediator or the Department; f) ≥ 5 000 € transfer at the Department after identification. -/
def terminalPay (v : Cents) : TerminalPay :=
  if v ≤ 15000 then .cashPaid
  else if v < 200000 then .bankTransfer
  else if v < bigPrize then .bankTransferAfterId
  else .deptTransferAfterId

inductive OnlinePay | toPlayerCard | toLinkedAccount | linkedAccountAfterFormAndId | accountAfterFormAndInPersonId
  deriving DecidableEq, Repr

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 6 (vigor 2017-07-28). Online channels: a) ≤ 150 € to the player card; b) 150-2 000 € to the linked account; c) 2 000-5 000 € after a form and identification; d) ≥ 5 000 € after a form and in-person identification at the Department. -/
def onlinePay (v : Cents) : OnlinePay :=
  if v ≤ 15000 then .toPlayerCard
  else if v < 200000 then .toLinkedAccount
  else if v < bigPrize then .linkedAccountAfterFormAndId
  else .accountAfterFormAndInPersonId

inductive IdMeans | citizenCardOnline | certifiedCopy | inPersonAtDept
  deriving DecidableEq, Repr

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 6 c) (vigor 2017-07-28). Online prize may be paid given the electronic form (where required) and identification: any of i)-iii) for 2 000-5 000 €, in person for ≥ 5 000 € (d). -/
def onlinePayable (v : Cents) (formFilled : Bool) (id : Option IdMeans) : Bool :=
  match onlinePay v with
  | .linkedAccountAfterFormAndId => formFilled && id.isSome
  | .accountAfterFormAndInPersonId => formFilled && id == some .inPersonAtDept
  | _ => true

/-- Source: Portaria 550/2001 [corpo] art. 16 n.º 4 (vigor 2013-03-22). Complaint period in days from the contest date: 12 for prizes ≥ 5 000 €, 60 otherwise, 12 when accumulated with prizes above 5 000 €. -/
def complaintDays (v : Cents) (others : List Cents) : Nat :=
  if bigPrize ≤ v then 12
  else if others.any (fun o => decide (bigPrize < o)) then 12
  else 60

/-- Source: Portaria 550/2001 [corpo] art. 16 n.º 5 (vigor 2013-03-22). Lapse period: a complaint received at the Department after the period is not considered. -/
def complaintAdmissible (contest received : Date) (v : Cents) (others : List Cents) : Bool :=
  decide (received ≤ contest.addDays (complaintDays v others))

/-- Source: Portaria 550/2001 [corpo] art. 16 n.º 1 (vigor 2013-03-22). Right to complain: holder of a receipt who presented it at a mediator and was told there is no prize, it was already paid, or another obstacle to payment. -/
def mayComplain (holdsReceipt presentedAtMediator refused : Bool) : Bool :=
  holdsReceipt && presentedAtMediator && refused

/-- Source: Portaria 550/2001 [corpo] art. 16 n.º 3 (vigor 2013-03-22). Remote complaints (telegram, e-mail, fax, telex) need at least items a)-e); n.º 2: otherwise the written form delivered at the Department. -/
def complaintFormOk (writtenFormAtDept : Bool) (remote : Bool)
    (nameAddress contestWeekDate terminalNo ticketNumbers reason : Bool) : Bool :=
  writtenFormAtDept || (remote && nameAddress && contestWeekDate && terminalNo && ticketNumbers && reason)

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 4 (vigor 2017-07-28). Payment of prizes below 5 000 € starts the day after the draw; n.º 5: prizes ≥ 5 000 € after the complaint period (art. 16 n.º 4: 12 days). -/
def paymentStart (contest : Date) (v : Cents) : Date :=
  if v < bigPrize then contest.addDays 1 else contest.addDays (12 + 1)

/-- Source: Portaria 550/2001 [corpo] art. 15 n.º 8 (vigor 2017-07-28). The right to the prize lapses 90 days after the contest; n.º 7: a prize of a person lacking capacity is paid only to the legal representative. -/
def prizeClaimable (contest claim : Date) (winnerIncapable payeeIsLegalRep : Bool) : Bool :=
  decide (claim ≤ contest.addDays 90) && (!winnerIncapable || payeeIsLegalRep)

theorem dept_only_iff_direct_control (v : Cents) :
    payPlace v = .deptOnly ↔ prizeControl v = .directByJury := by
  unfold payPlace prizeControl
  by_cases h : v < bigPrize <;> simp [h]

theorem terminal_dept_iff_online_inperson (v : Cents) :
    terminalPay v = .deptTransferAfterId ↔ onlinePay v = .accountAfterFormAndInPersonId := by
  unfold terminalPay onlinePay
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < bigPrize <;> simp [h1, h2, h3]

theorem terminal_dept_iff_place (v : Int) :
    terminalPay v = .deptTransferAfterId ↔ payPlace v = .deptOnly := by
  unfold terminalPay payPlace bigPrize
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;> simp [h1, h2, h3] <;> omega

theorem complaint_closes_before_lapse (v : Cents) (others : List Cents) : complaintDays v others < 90 := by
  unfold complaintDays; split
  · decide
  · split <;> decide

/-- A small prize accumulated with a prize of exactly 5 000 € keeps 60 days; the 5 000 € prize has 12. -/
theorem accumulation_boundary :
    complaintDays 100000 [500000] = 60 ∧ complaintDays 500000 [100000] = 12 ∧
    complaintDays 100000 [500001] = 12 := by decide

/-! ## Portaria 904/2006 (GMO-free zones) -/

/-- Source: Portaria 904/2006 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Total area of the holdings at least 3000 ha, contiguous (area in hundredths of a ha). -/
def zoneAreaOk (areaCentiHa : Nat) (contiguous : Bool) : Bool := contiguous && decide (300000 ≤ areaCentiHa)

/-- Source: Portaria 904/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). When the area spans several DRA, the competent one is where the largest part lies (pairs: DRA id, area). -/
def competentDRA (shares : List (Nat × Nat)) : Option Nat :=
  (shares.find? (fun p => shares.all (fun q => q.1 == p.1 || decide (q.2 < p.2)))).map Prod.fst

/-- Source: Portaria 904/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Decision within 30 working days from the filing date. -/
def decisionTimely (isWorkingDay : Date → Bool) (filed decided : Date) : Bool :=
  decide (filed ≤ decided) &&
    dentroDeDiasUteis (porData isWorkingDay) filed 30 decided

/-- Filed on Friday, 9 January 2026: the last day is Friday, 20 February, and Saturday is late. -/
example : [20, 21].map (fun d => decisionTimely (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 2, d⟩) = [true, false] := by decide +kernel

theorem dra_tie_none : competentDRA [(1, 150000), (2, 150000)] = none ∧
    competentDRA [(1, 120000), (2, 100000), (3, 90000)] = some 1 := by decide

/-- Source: Portaria 904/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). End of the k-th five-year period counted from publication (k = 1 is the first). -/
def periodEnd (published : Date) (k : Nat) : Date := addYears published (5 * k)

/-- Source: Portaria 904/2006 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Renewal for an equal period: automatic without change of circumstances, else only on a granted renewal request (art. 10). -/
def renews (circumstancesChanged requestGranted : Bool) : Bool := !circumstancesChanged || requestGranted

/-- Source: Portaria 904/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The zone is in force at `t` if `t` is after publication and every period ended by `t` was renewed (`renewed k` for the end of period k+1). -/
def zoneInForce (published t : Date) (renewed : Nat → Bool) : Bool :=
  decide (published ≤ t) &&
    (List.range (t.y - published.y + 1)).all (fun k => !decide (periodEnd published (k + 1) ≤ t) || renewed k)

theorem unchanged_zone_stays (published t : Date) (h : published ≤ t) :
    zoneInForce published t (fun _ => renews false false) = true := by
  simp [zoneInForce, renews, h]

/-- Source: Portaria 904/2006 [corpo] art. 10 n.º 1 (vigor 1900-01-01). After a change of circumstances the renewal request is submitted at least 30 days before the end of the period, signed by all requesting farmers. -/
def renewalRequestOk (periodEndDate submitted : Date) (requesters signers : List Nat) : Bool :=
  decide (submitted.addDays 30 ≤ periodEndDate) && requesters.all (fun r => signers.contains r)

/-- Source: Portaria 904/2006 [corpo] art. 12 n.º 3 (vigor 2007-12-25). Municipal request: n.º 2 positive opinion of farmers' representative structures, then approval by an absolute majority of the votes of the members present. -/
def municipalRequestApproved (farmersOpinionPositive : Bool) (yes present : Nat) : Bool :=
  farmersOpinionPositive && decide (present < 2 * yes)

/-! ## Portaria 220-A/2008 (injunction) -/

/-- Source: Portaria 220-A/2008 [corpo] art. 10 (vigor 1900-01-01). Electronic payment must be made within one year (the start is not stated: input); subject to art. 9 n.º 3. -/
def electronicPaymentDeadline (start : Date) : Date := addYears start 1

/-- Source: Portaria 220-A/2008 [corpo] art. 15 (vigor 1900-01-01). Paper copy of the enforceable title: an additional 1/3 UC, returned exactly in thirds of a cent (UC is a parameter). -/
def paperTitleFeeThirdsOfCent (uc : Cents) : Int := uc

inductive Filing
  | paperByPost (registration : Date)
  | fileAtRegistry (delivery paymentConfirmed : Date) (paidAtDelivery : Bool)
  | fileNoCitiusAccess (delivery : Date)

def lastTransitionalDay : Date := ⟨2008, 4, 30⟩

/-- Source: Portaria 220-A/2008 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Paper by registered post and (n.º 2) file at the registry only until 2008-04-30; n.º 3 file delivery by those without CITIUS access, no end date. -/
def filingAllowed : Filing → Bool
  | .paperByPost r => decide (r ≤ lastTransitionalDay)
  | .fileAtRegistry d _ _ => decide (d ≤ lastTransitionalDay)
  | .fileNoCitiusAccess _ => true

/-- Source: Portaria 220-A/2008 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Date of the act: postal registration (n.º 1); delivery, or payment confirmation if unpaid at delivery (n.º 2); delivery (n.º 3). -/
def filingDate : Filing → Date
  | .paperByPost r => r
  | .fileAtRegistry d c paid => if paid then d else c
  | .fileNoCitiusAccess d => d

/-- Source: Portaria 220-A/2008 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Filings under n.º 2 and 3 count as electronic, including for the reduced court fee. -/
def countsAsElectronic : Filing → Bool
  | .paperByPost _ => false
  | _ => true

theorem no_citius_date_earlier (d c : Date) (h : d < c) :
    filingDate (.fileNoCitiusAccess d) < filingDate (.fileAtRegistry d c false) := by
  simpa [filingDate] using h

/-! ## Portaria 209/2011 (appraisal of physicians) -/

/-- Source: Portaria 209/2011 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Applies only to non-unionised physicians who: n.º 2/3 hold an open-ended public contract in the special medical career (covered or excluded entity), or n.º 4 a fixed-term one of at least 6 months; n.º 5 not interns in specialist training. -/
def portaria209Applies (unionised openEndedMedicalCareer : Bool) (fixedTermMonths : Option Nat)
    (internInTraining : Bool) : Bool :=
  !unionised && !internInTraining &&
    (openEndedMedicalCareer || match fixedTermMonths with | some m => decide (6 ≤ m) | none => false)

inductive Domain | care | training | research | organisation | attitude
  deriving DecidableEq, Repr

structure Objective where
  domain : Domain
  weight : Nat          -- percent of the «objectivos individuais» parameter
  quantification : Bool -- n.º 2 b) quantification of medical acts
  indicators : Nat

def weightOf (os : List Objective) (p : Objective → Bool) : Nat :=
  ((os.filter p).map Objective.weight).foldl (· + ·) 0

/-- Source: Portaria 209/2011 [decreto] art. 9 n.º 1 (vigor 1900-01-01). At least three domains; n.º 3 e) domains a) and e) and quantification objectives mandatory; g) weights; h) domain a) 60-85 %; i) quantification ≥ 50 %; j) 2-5 indicators each. -/
def objectivesValid (os : List Objective) : Bool :=
  let covered := [Domain.care, .training, .research, .organisation, .attitude].filter
    (fun d => os.any (fun o => o.domain == d))
  decide (3 ≤ covered.length) &&
  os.any (fun o => o.domain == .care) && os.any (fun o => o.domain == .attitude) &&
  os.any (fun o => o.quantification) &&
  decide (weightOf os (fun _ => true) = 100) &&
  decide (60 ≤ weightOf os (fun o => o.domain == .care)) &&
  decide (weightOf os (fun o => o.domain == .care) ≤ 85) &&
  decide (50 ≤ weightOf os (fun o => o.quantification)) &&
  os.all (fun o => decide (2 ≤ o.indicators) && decide (o.indicators ≤ 5))

/-- Source: Portaria 209/2011 [decreto] art. 9 n.º 3 c) (vigor 1900-01-01). Objectives fixed without the appraisee's agreement need written grounds made known to the appraisee. -/
def fixingOk (agreed writtenGroundsNotified : Bool) : Bool := agreed || writtenGroundsNotified

theorem objectives_satisfiable :
    objectivesValid [⟨.care, 70, true, 3⟩, ⟨.attitude, 15, false, 2⟩, ⟨.training, 15, false, 2⟩] = true ∧
    objectivesValid [⟨.care, 90, true, 3⟩, ⟨.attitude, 5, false, 2⟩, ⟨.training, 5, false, 2⟩] = false ∧
    objectivesValid [⟨.care, 60, false, 3⟩, ⟨.attitude, 20, false, 2⟩, ⟨.training, 20, true, 2⟩] = false := by
  decide

/-- Source: Portaria 209/2011 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Weights: objectives at least 60 %, competences at most 40 %. -/
def finalWeightsOk (wObj wComp : Nat) : Bool := decide (wObj + wComp = 100) && decide (60 ≤ wObj) && decide (wComp ≤ 40)

/-- Source: Portaria 209/2011 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Final appraisal = weighted arithmetic mean of the two parameters, times 100 (weights in percent). -/
def finalScore100 (wObj sObj sComp : Nat) : Nat := wObj * sObj + (100 - wObj) * sComp

theorem art13_bounds_equiv (wObj wComp : Nat) (h : wObj + wComp = 100) : 60 ≤ wObj ↔ wComp ≤ 40 := by omega

theorem art13_final_between (w a b : Nat) (hw : w ≤ 100) (hab : a ≤ b) :
    100 * a ≤ finalScore100 w a b ∧ finalScore100 w a b ≤ 100 * b := by
  unfold finalScore100
  have e1 : w * a + (100 - w) * a = 100 * a := by rw [← Nat.add_mul, Nat.add_sub_cancel' hw]
  have e2 : w * b + (100 - w) * b = 100 * b := by rw [← Nat.add_mul, Nat.add_sub_cancel' hw]
  have h1 : (100 - w) * a ≤ (100 - w) * b := Nat.mul_le_mul_left _ hab
  have h2 : w * a ≤ w * b := Nat.mul_le_mul_left _ hab
  omega

/-- Source: Portaria 209/2011 [decreto] art. 14 n.º 2 (vigor 2026-03-28). An outside physician may be called, at the appraisee's request, if experienced in similar functions for at least one year and not in the appraisee's service. -/
def expertMayIntervene (requestedByAppraisee : Bool) (monthsExperience : Nat) (inAppraiseeService : Bool) : Bool :=
  requestedByAppraisee && decide (12 ≤ monthsExperience) && !inAppraiseeService

/-- Source: Portaria 209/2011 [decreto] art. 15 n.º 2 (vigor 2026-03-28). Number of appraisers: 1 (direct superior) by default, 3 if the appraisee opts for a team, n.º 3: 2 if moreover the service has few physicians. -/
def appraiserCount (optsForTeam fewPhysicians : Bool) : Nat :=
  if !optsForTeam then 1 else if fewPhysicians then 2 else 3

/-- Value with a strict majority among the votes, if any. -/
def majority (votes : List Nat) : Option Nat :=
  votes.find? (fun v => decide (votes.length < 2 * votes.count v))

/-- Source: Portaria 209/2011 [decreto] art. 15 n.º 8 (vigor 2026-03-28). Team result per parameter: majority vote; on a tie the chair's (direct superior's) assessment prevails. -/
def teamResult (chair : Nat) (others : List Nat) : Nat := (majority (chair :: others)).getD chair

/-- Source: Portaria 209/2011 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Team members are appraised by 3 physicians: 2 chosen or elected by the clinical body and 1 designated; n.º 5: all 3 designated when election is not feasible. -/
def memberPanelOk (elected designated : Nat) (electionFeasible : Bool) : Bool :=
  if electionFeasible then elected == 2 && designated == 1 else elected == 0 && designated == 3

/-- Source: Portaria 209/2011 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Each parameter = the
majority vote of the panel. `none`: no majority in this vote; art. 16 has no rule for it and the CPA
(arts. 32, 33) applies. -/
def memberPanelResult (votes : List Nat) : Option Nat := majority votes

theorem art15_two_member_chair_prevails (p q : Nat) : teamResult p [q] = p := by
  unfold teamResult majority
  by_cases h : q = p
  · subst h; simp [List.find?]
  · have h' : p ≠ q := fun e => h e.symm
    simp [List.find?, h, h']

/-- In art. 15 the chair's assessment decides a vote with three different scores. -/
theorem art15_three_way_split_chair : teamResult 5 [3, 1] = 5 := by decide

/-- Finding (missing rule): in art. 16 n.º 6 the same vote gives no majority, and the article does
not say what follows. The general rules of the CPA (arts. 32 and 33) then give the result. -/
theorem art16_majority_none_on_three_way_split : memberPanelResult [5, 3, 1] = none ∧
    memberPanelResult [3, 3, 1] = some 3 := by decide

/-! ## Portaria 155/2013 (IDA) -/

inductive Applicant | cnj | youthAssociation | studentAssociation | federation | other
  deriving DecidableEq, Repr

/-- Source: Portaria 155/2013 [decreto] art. 3 n.º 1 (vigor 2026-05-30). CNJ, youth / student associations and federations with active RNAJ registration and IEFP-approved projects for young people aged 18-30; n.º 2: also interns aged 18-35 in the situations of art. 3 of Portaria 131/2017 (input). -/
def idaEligible (a : Applicant) (rnajActive iefpProject : Bool) (interns : List (Nat × Bool)) : Bool :=
  a != .other && rnajActive && iefpProject &&
    interns.all (fun (age, special) => decide (18 ≤ age) && (decide (age ≤ 30) || (special && decide (age ≤ 35))))

/-- Source: Portaria 155/2013 [decreto] art. 4 n.º 2 (vigor 2026-05-30). Electronic request (n.º 1) within 5 working days of the Estágios Profissionais application, with its proof (n.º 4), else rejected. -/
def idaRequestTimely (isWorkingDay : Date → Bool) (iefpApplication request : Date) (electronic proofAttached : Bool) : Bool :=
  electronic && proofAttached && decide (iefpApplication ≤ request) &&
    dentroDeDiasUteis (porData isWorkingDay) iefpApplication 5 request

/-- From Friday, 9 January 2026, the last day is Friday the 16th, and Saturday is late. -/
example : [16, 17].map (fun d => idaRequestTimely (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩ true true) = [true, false] := by decide +kernel

/-- Source: Portaria 155/2013 [decreto] art. 5 n.º 2 (vigor 2026-05-30). Tranches: a) 70 % on approval, b) 30 % after approval of the final report (exact, in units of 1/100 cent). -/
def tranches100 (amount : Cents) : Int × Int := (70 * amount, 30 * amount)

/-- Source: Portaria 155/2013 [decreto] art. 5 n.º 9 (vigor 2026-05-30). Early completion: support recalculated in proportion to actual duration; returned as numerator over `planned`. -/
def recalculatedTimesPlanned (amount : Cents) (actualDays : Nat) : Int := amount * actualDays

/-- Source: Portaria 155/2013 [decreto] art. 5 n.º 8 (vigor 2026-05-30). Unjustified part of the support is returned to IPDJ; n.º 7: misapplied sums (n.º 3-5) are also returned. -/
def refundDue (supportPaid justified misapplied : Cents) : Cents :=
  max (supportPaid - justified) 0 + misapplied

/-- Source: Portaria 155/2013 [decreto] art. 5 n.º 6 (vigor 2026-05-30). Applications served in order of arrival while the budget lasts (eligible and of quality); returns which are funded. -/
def allocate (budget : Cents) : List (Cents × Bool) → List Bool
  | [] => []
  | (amt, ok) :: rest =>
    if ok && decide (amt ≤ budget) then true :: allocate (budget - amt) rest else false :: allocate budget rest

/-- Source: Portaria 155/2013 [decreto] art. 6 n.º 1 (vigor 2026-05-30). Final report within 30 days of the end of the internship; n.º 2: missing, incomplete or late report → full refund of the support. -/
def reportRefund (supportPaid : Cents) (internshipEnd : Date) (report : Option Date) (complete : Bool) : Cents :=
  match report with
  | some d => if complete && decide (d ≤ internshipEnd.addDays 30) then 0 else supportPaid
  | none => supportPaid

theorem early_end_below_first_tranche (amount : Cents) (actual planned : Nat) (ha : 0 < amount)
    (h : 10 * actual < 7 * planned) :
    100 * recalculatedTimesPlanned amount actual < (tranches100 amount).1 * planned := by
  unfold recalculatedTimesPlanned tranches100
  have h' : (100 * actual : Int) < 70 * planned := by omega
  have key := Int.mul_lt_mul_of_pos_left h' ha
  have e1 : 100 * (amount * (actual : Int)) = amount * (100 * actual) := Int.mul_left_comm _ _ _
  have e2 : 70 * amount * (planned : Int) = amount * (70 * planned) := by
    rw [Int.mul_assoc]; exact Int.mul_left_comm _ _ _
  simp only [e1, e2]
  exact key

/-! ## Portaria 286-D/2014 (VMS / electronic logbook exemption) -/

/-- Source: Portaria 286-D/2014 [decreto] art. 1 (vigor 1900-01-01). Scope: national fishing vessels with length overall ≥ 12 m and < 15 m (cm). -/
def inScope (lengthCm : Nat) : Bool := decide (1200 ≤ lengthCm) && decide (lengthCm < 1500)

/-- Source: Portaria 286-D/2014 [decreto] art. 2 n.º 1 (vigor 2022-11-23). Exempt if in scope and a) fishes only in Portuguese territorial waters or b) spends no more than 24 h at sea per trip; n.º 2: not if a) fishes species under Reg. 2016/2336 or 2016/1627, b) lands or transships outside national ports, d) is licensed for purse seine. -/
def vmsExempt (lengthCm : Nat) (territorialOnly : Bool) (maxTripMinutes : Nat)
    (regulatedSpecies landsAbroad purseSeine : Bool) : Bool :=
  inScope lengthCm && (territorialOnly || decide (maxTripMinutes ≤ 24 * 60)) &&
    !(regulatedSpecies || landsAbroad || purseSeine)

theorem multi_day_territorial_exempt : vmsExempt 1300 true (72 * 60) false false false = true ∧
    vmsExempt 1300 false (24 * 60 + 1) false false false = false := by decide

end Law.Acts.Varios.P1974
