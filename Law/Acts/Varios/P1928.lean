import Law.Common

/-!
# Varios batch 1928: Lei de Defesa Nacional (as Declaração de Rectificação 52/2009), DLR 19/2006/A, DLR 22/2023/A,
# DL 56/1981, DL 4/1982 (Casas do Povo), DL 195/1984, DL 36/1992 (consolidated accounts of credit institutions),
# DL 129/1993

## Articles formalized
* Declaração de Rectificação 52/2009 arts. 11 (r: two-thirds of those present AND more than the absolute majority
  of the deputies in office), 16 (composition of the CSDN, restricted formation of n.º 4, casting vote, quarterly
  meetings), 18 (composition of the CSM, secretaries of State unless the minister decides otherwise, quarterly
  meetings), 33 (military candidates: barred in war, special licence in peace, 10/25 working-day deadline, lapse of
  the licence, recall of reservists).
* DLR 19/2006/A arts. 12 (31 March, recipient by medium), 15 (15 May of the following year; 30 April for the
  requesting structures), 16 (coimas to the Fundo Regional do Emprego; 50 % of the SHST coimas to the FAT).
* DLR 22/2023/A arts. 3 (succession from 2007-01-01; no interruption when at most 7 consecutive days elapse),
  5 (six months of effective service per year; which absences are excluded), 6 (10 working days to complain,
  5 working days to decide).
* DL 56/1981 art. 10 (three-year military commissions; two-year civil commissions extendable by one year at a time).
* DL 4/1982 arts. 7 (n.º 2 c: accounts open for 8 days before the general meeting), 9 (who may use the facilities;
  over-16 non-members), 15 (three-year terms, vacancies end with the others, re-election, staff barred), 35 (entry
  into force 30 days after publication).
* DL 195/1984 arts. 5 (3 % ad valorem fixed duty within the supply plan), 11 (180 days from entry into force).
* DL 36/1992 arts. 1 (c: associate presumed at ≥ 20 % of votes), 2 (who must consolidate, exclusive control a)-g),
  joint control, n.º 4 aggregation), 4 (exemption: 100 %, board shares ignored for a) only, or ≥ 90 % with
  approval; cumulative conditions a)-e); listed companies excluded).
* DL 129/1993 arts. 9 (quarterly meetings; extraordinary on request of one third), 24 (coima 200 000$00 to
  500 000$00), 26 (deprivation of benefits for at most two years after re-enrolment).

Triaged: Acórdão do STJ 6/2024 (open-textured: the uniformised rule is a probability-increase judgment).

## Modelling choices and readings
* "No prazo de N dias a contar de X": last day = X + N calendar days (`withinDays`). Working-day periods
  (DR 52/2009 art. 33 n.º 4, DLR 22/2023/A art. 6) take the number of working days elapsed as an input, since
  holidays are outside the text.
* DR 52/2009 art. 11 r): «dois terços dos Deputados presentes» compared exactly (`3 * votes ≥ 2 * present`);
  «superior à maioria absoluta dos Deputados em efectividade de funções» read as `2 * votes > inOffice`.
* DR 52/2009 art. 33 n.º 6 b): «suspenso por período superior a 90 dias» is strict.
* DLR 19/2006/A art. 15 n.º 2: «que o solicitem ao empregador, até 30 de Abril de cada ano» is read as a delivery
  deadline (the structures that ask get it by 30 April); the other reading (the request must be made by 30 April)
  is `art15n2RequestReading`.
* DLR 22/2023/A art. 3 n.º 4: «não tenham decorrido mais do que sete dias consecutivos» between the cessation and
  the start is read as `start − cessation ≤ 7` calendar days.
* DLR 22/2023/A art. 5: durations are in days; the length of «seis meses» is a parameter (`sixMonths`). An
  absence for unpaid leave, cedência or mobility with suspension counts as effective service unless it exceeds
  six months; sickness absences that deduct from seniority never count.
* DL 4/1982 art. 9 n.º 2 «maiores de 16 anos» read as aged 16 or more completed years (`age ≥ 16`); DL 4/1982
  art. 35 «30 dias após a sua publicação» = publication date (1982-01-11, from the DR header) + 30 days.
* DL 36/1992 art. 2 n.º 2 d) is read as in Varios P1929 for DL 147/1994: «estes» = the votes by which the
  majority was appointed (≥ 40 % of the total); «superior àquela» compares capital fractions.
* DL 36/1992 art. 4 n.º 2 excludes board-qualifying shares «Para efeitos da alínea a)» only; they are counted in
  the 90 % test of b) (`dl36Art4HoldingTest`).
* Amounts of DL 129/1993 art. 24 are in escudos (Int), as in the text. DL 195/1984 art. 11: entry into force is a
  parameter.
* Judgement facts (special circumstances, significant influence, dominant influence, the minister's contrary
  decision) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* DR 52/2009 art. 11 r): with a low attendance two-thirds of those present is not enough (`art11r_two_thirds_not_enough`);
  with full attendance the second condition is implied (`art11r_full_house`).
* DR 52/2009 art. 16 n.º 4: the restricted formation keeps the Chief of Staff of the Armed Forces and branch chiefs
  but drops the deputies, the representatives of the Republic and the regional presidents (`art16_restricted_drops_deputies`).
* DLR 19/2006/A art. 15: under the delivery reading the requesting structures get the balanço social 15 days before
  the deadline for the Observatório (`art15_structures_earlier`).
* DLR 22/2023/A art. 5: one extra day of unpaid leave beyond six months can cost the year's point
  (`art5_leave_cliff`); this is the drafting choice of n.º 2, not an inconsistency.
* DL 36/1992 art. 2 n.º 2 c) is covered by f) (`dl36Art2_c_implies_f`): redundancy.

## Left out
The list of competences in DR 52/2009 art. 11 a)-q) (organisational), DR 52/2009 art. 16 n.os 1, 7-9 and art. 18
n.º 1 (organisational), DLR 19/2006/A art. 12 n.os 2-3 and art. 15 n.os 3-4 (services' internal tasks), the
members' duties of DL 4/1982 art. 7 n.º 3 and n.º 2 a), b), d), e) (no condition), the content of the directive
references in DL 36/1992 art. 4.
-/

namespace Law.Acts.Varios.P1928

open Law

/-! ## Shared helpers -/

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Declaração de Rectificação 52/2009 (Lei de Defesa Nacional) -/

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 11 r) (vigor 2014-08-30). Election of two deputies to the CSDN: two-thirds of the deputies present, provided this exceeds the absolute majority of the deputies in office. -/
def art11rElected (votes present inOffice : Nat) : Bool :=
  decide (3 * votes ≥ 2 * present) && decide (2 * votes > inOffice)

/-- Two-thirds of a thin house is not enough: 100 of 150 present, 230 in office. -/
theorem art11r_two_thirds_not_enough : art11rElected 100 150 230 = false := by decide

/-- With every deputy in office present, two-thirds (when at least one votes) already exceeds the absolute majority. -/
theorem art11r_full_house (v n : Nat) (hv : 0 < v) (h : 3 * v ≥ 2 * n) : art11rElected v n n = true := by
  simp [art11rElected]
  omega

/-- Members of the Conselho Superior de Defesa Nacional (art. 16 n.º 3 a)-j)). -/
inductive CSDNMember
  | primeMinister | deputyPMOrMinisterOfState | ministersDefenceForeignInternalFinance
  | ministersIndustryEnergyTransportComms | cemgfa | representativesOfRepublic | regionalPresidents
  | chairDefenceCommittee | branchChiefs | twoDeputies
  deriving DecidableEq, Repr

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 16 n.os 3-4 (vigor 1900-01-01). Full composition, and the restricted composition (a) to e) and i)) when exercising art. 17 n.º 2 competences; whether the member sits (deputy PM/ministers of State only if they exist). -/
def art16Sits (m : CSDNMember) (exercisingArt17n2 deputyPMExists : Bool) : Bool :=
  let present := match m with
    | .deputyPMOrMinisterOfState => deputyPMExists
    | _ => true
  let inRestricted := match m with
    | .primeMinister | .deputyPMOrMinisterOfState | .ministersDefenceForeignInternalFinance
    | .ministersIndustryEnergyTransportComms | .cemgfa | .branchChiefs => true
    | _ => false
  present && (!exercisingArt17n2 || inRestricted)

theorem art16_restricted_drops_deputies :
    art16Sits .twoDeputies true true = false ∧ art16Sits .representativesOfRepublic true true = false ∧
    art16Sits .regionalPresidents true true = false ∧ art16Sits .branchChiefs true true = true := by decide

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The President of the Republic chairs with a casting vote: majority of votes cast, the chair deciding a tie. -/
def art16Passes (votesFor votesAgainst : Nat) (presidentVotesFor : Bool) : Bool :=
  decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && presidentVotesFor)

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Invited persons participate without voting. -/
def art16Votes (invited : Bool) : Bool := !invited

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 16 n.º 6 (vigor 1900-01-01). The CSDN meets ordinarily every three months: a quarter complies with at least one ordinary meeting; extraordinary meetings are convened by the President (own initiative or PM request). -/
def art16QuarterCompliant (ordinaryMeetings : Nat) : Bool := decide (ordinaryMeetings ≥ 1)

/-- Members of the Conselho Superior Militar. -/
inductive CSMMember | minister | cemgfa | branchChiefs | secretaryOfStateAssisting | other
  deriving DecidableEq, Repr

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 18 n.os 2-4 (vigor 1900-01-01). Composition of the CSM: minister (chair), CEMGFA, branch chiefs, and the assisting secretaries of State unless the minister decides otherwise. -/
def art18Member (m : CSMMember) (ministerExcludedSecretaries : Bool) : Bool :=
  match m with
  | .minister | .cemgfa | .branchChiefs => true
  | .secretaryOfStateAssisting => !ministerExcludedSecretaries
  | .other => false

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 18 n.os 5-6 (vigor 1900-01-01). Others attend only when convened or invited by the minister (own initiative or at a member's request); ordinary meeting every three months. -/
def art18Attends (m : CSMMember) (ministerExcludedSecretaries convenedOrInvited : Bool) : Bool :=
  art18Member m ministerExcludedSecretaries || convenedOrInvited

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 18 n.º 6 (vigor 1900-01-01). A quarter complies with at least one ordinary meeting. -/
def art18QuarterCompliant (ordinaryMeetings : Nat) : Bool := decide (ordinaryMeetings ≥ 1)

/-- Situation of the country for art. 33. -/
inductive Time | peace | war
  deriving DecidableEq, Repr

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.os 1-3 (vigor 2014-08-30). A serving member of the forces may stand for the n.º 1 organs only in peacetime, with the special licence of the branch Chief of Staff, requested as an independent candidate naming the election. -/
def art33MayStand (t : Time) (serving licenceGranted requestStatesIndependentAndElection : Bool) : Bool :=
  match t with
  | .war => !serving
  | .peace => !serving || (licenceGranted && requestStatesIndependentAndElection)

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.º 4 (vigor 2014-08-30). The licence must be granted within 10 working days (service in Portugal) or 25 (abroad). -/
def art33LicenceDeadline (servesAbroad : Bool) : Nat := if servesAbroad then 25 else 10

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.º 4 (vigor 2014-08-30). The licence is granted in time if granted within the working-day deadline (working days elapsed: input). -/
def art33GrantedInTime (servesAbroad : Bool) (workingDaysElapsed : Nat) : Bool :=
  decide (workingDaysElapsed ≤ art33LicenceDeadline servesAbroad)

/-- Events relevant to the lapse of the special licence. -/
structure LicenceFacts where
  finalResultsKnown : Bool
  elected : Bool
  mandateExtinguished : Bool
  suspensionDays : Nat
  warSiegeOrEmergencyDeclared : Bool
  deriving Repr

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.º 6 (vigor 2014-08-30). The licence lapses (return to the previous situation) when not elected on the final count, when the mandate ends or is suspended over 90 days, or on a declaration of war, siege or emergency. -/
def art33LicenceLapses (f : LicenceFacts) : Bool :=
  (f.finalResultsKnown && !f.elected) ||
  (f.elected && (f.mandateExtinguished || decide (f.suspensionDays > 90))) ||
  f.warSiegeOrEmergencyDeclared

theorem art33_suspension_90_keeps (f : LicenceFacts) (he : f.elected = true)
    (hm : f.mandateExtinguished = false) (hw : f.warSiegeOrEmergencyDeclared = false) (hs : f.suspensionDays = 90) :
    art33LicenceLapses f = false := by
  simp [art33LicenceLapses, he, hm, hw, hs]

/-- Organs referred to in art. 33 n.º 1. -/
inductive Organ | sovereignty | regionalGovernment | local | europeanParliament
  deriving DecidableEq, Repr

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.º 7 (vigor 2014-08-30). A reservist outside active service holding a regional or local office may be recalled only on a declaration of war, siege or emergency (which suspends the mandate); holders of sovereign or EP office are not covered by this protection. -/
def art33MayRecall (o : Organ) (warSiegeOrEmergency : Bool) : Bool :=
  match o with
  | .regionalGovernment | .local => warSiegeOrEmergency
  | .sovereignty | .europeanParliament => true

/-- Source: Declaração de Rectificação 52/2009 [corpo] art. 33 n.º 5 (vigor 2014-08-30). Time in the mandate counts as time in rank and effective service for seniority. -/
def art33SeniorityDays (serviceDays mandateDays : Nat) : Nat := serviceDays + mandateDays

/-! ## DLR 19/2006/A -/

/-- Medium of the annual continuous-training report. -/
inductive Medium | paper | electronic
  deriving DecidableEq, Repr

/-- Recipients of the report. -/
inductive Recipient | inspeccaoRegionalTrabalho | observatorioEmprego
  deriving DecidableEq, Repr

/-- Source: DLR 19/2006/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). Paper: two copies to the Inspecção Regional do Trabalho; electronic: to the Observatório on its website. -/
def art12Recipient : Medium → Recipient × Nat
  | .paper => (.inspeccaoRegionalTrabalho, 2)
  | .electronic => (.observatorioEmprego, 1)

/-- Source: DLR 19/2006/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). The report is sent by 31 March of each year. -/
def art12Timely (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 3, 31⟩)

/-- Source: DLR 19/2006/A [corpo] art. 15 n.º 1 (vigor 1900-01-01). The balanço social for year `y` is presented to the Observatório by 15 May of `y + 1`. -/
def art15ObservatorioDeadline (y : Nat) : Date := ⟨y + 1, 5, 15⟩

/-- Source: DLR 19/2006/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Delivery reading: the balanço social is presented by 30 April of each year to the requesting worker structures and employers' associations sitting in the Comissão Permanente de Concertação Social. -/
def art15StructuresTimely (requested sitsInCPCS : Bool) (year : Nat) (delivered : Date) : Bool :=
  !(requested && sitsInCPCS) || decide (delivered ≤ ⟨year, 4, 30⟩)

/-- Source: DLR 19/2006/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Alternative reading: only structures that request by 30 April are entitled to receive it. -/
def art15n2RequestReading (sitsInCPCS : Bool) (year : Nat) (requestDate : Date) : Bool :=
  sitsInCPCS && decide (requestDate ≤ ⟨year, 4, 30⟩)

theorem art15_structures_earlier (y : Nat) :
    (⟨y + 1, 4, 30⟩ : Date).toDays + 15 = (art15ObservatorioDeadline y).toDays := by
  simp [art15ObservatorioDeadline, Date.toDays]

/-- Allocation of the coimas of a proceeding instructed by the Inspecção Regional do Trabalho. -/
structure CoimaAllocation where
  fundoRegionalEmprego : Cents
  fundoAcidentesTrabalho : Cents
  deriving Repr

/-- Source: DLR 19/2006/A [corpo] art. 16 n.os 1-2 (vigor 1900-01-01). Coimas in IRT proceedings go to the Fundo Regional do Emprego (earmarked for the IRT's costs); of the SHST coimas, the Fund transfers 50 % yearly to the Fundo de Acidentes de Trabalho. -/
def art16Allocation (otherCoimas shstCoimas : Cents) : CoimaAllocation :=
  { fundoRegionalEmprego := otherCoimas + (shstCoimas - shstCoimas / 2),
    fundoAcidentesTrabalho := shstCoimas / 2 }

/-- Nothing is lost: the two shares add up to the total collected. -/
theorem art16_conserves (o s : Cents) :
    (art16Allocation o s).fundoRegionalEmprego + (art16Allocation o s).fundoAcidentesTrabalho = o + s := by
  simp [art16Allocation]
  unfold Cents at *
  omega

/-! ## DLR 22/2023/A -/

/-- Kind of employer move under art. 3. -/
inductive Move
  | withinAzoresSRS     -- n.º 2: between services of the Azores Serviço Regional de Saúde
  | fromSNSOrMadeiraSRS  -- n.º 3: from the SNS or the Madeira SRS into the Azores SRS
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 22/2023/A [corpo] art. 3 n.º 4 (vigor 2026-01-04). No interruption: at most seven consecutive days between the definitive cessation of the old bond and the definitive start of the new one. -/
def art3NoInterruption (cessation start : Date) : Bool :=
  decide (cessation.toDays ≤ start.toDays) && decide (start.toDays - cessation.toDays ≤ 7)

/-- Source: DLR 22/2023/A [corpo] art. 3 n.os 1-3 (vigor 2026-01-04). Nurses keep the full count of service time for pay-position changes on a succession of public employers occurring from 1 January 2007: a permanent contract, a definitive move within the Azores SRS (n.º 2) or from the SNS / Madeira SRS (n.º 3), without interruption (n.º 2 condition). -/
def art3FullCount (nursingCareer permanentContract definitive : Bool) (mv : Move) (cessation start : Date) : Bool :=
  nursingCareer && definitive && decide ((⟨2007, 1, 1⟩ : Date) ≤ start) &&
  match mv with
  | .withinAzoresSRS => permanentContract && art3NoInterruption cessation start
  | .fromSNSOrMadeiraSRS => true
  | .other => false

theorem art3_seven_days_ok : art3NoInterruption ⟨2024, 1, 1⟩ ⟨2024, 1, 8⟩ = true := by decide
theorem art3_eight_days_breaks : art3NoInterruption ⟨2024, 1, 1⟩ ⟨2024, 1, 9⟩ = false := by decide

/-- Absences in a year relevant to art. 5 (in days). -/
structure YearService where
  daysInPost : Nat           -- days at the original workplace or in mobility without suspension
  suspensionAbsence : Nat    -- unpaid leave, cedência or mobility with suspension (included in `daysInPost`)
  seniorityDeductingSickness : Nat  -- sickness absences deducting seniority (included in `daysInPost`)
  deriving Repr

/-- Source: DLR 22/2023/A [corpo] art. 5 n.º 2 (vigor 1900-01-01). Effective service: suspension-type absences are excluded only when over six months; seniority-deducting sickness absences always. -/
def art5EffectiveDays (sixMonths : Nat) (s : YearService) : Nat :=
  let excludedLeave := if s.suspensionAbsence > sixMonths then s.suspensionAbsence else 0
  s.daysInPost - excludedLeave - s.seniorityDeductingSickness

/-- Source: DLR 22/2023/A [corpo] art. 5 n.º 1 (vigor 1900-01-01). A year earns points only with at least six months of effective service. -/
def art5YearCounts (sixMonths : Nat) (s : YearService) : Bool := decide (art5EffectiveDays sixMonths s ≥ sixMonths)

/-- One extra day of unpaid leave past six months loses the year (year of 365 days, six months = 182 days). -/
theorem art5_leave_cliff :
    art5YearCounts 182 ⟨365, 182, 0⟩ = true ∧ art5YearCounts 182 ⟨365, 183, 0⟩ = true ∧
    art5YearCounts 182 ⟨365, 184, 0⟩ = false := by decide

/-- Source: DLR 22/2023/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). The worker may complain within 10 working days of the communication (working days elapsed: input). -/
def art6ComplaintTimely (workingDaysSinceCommunication : Nat) : Bool := decide (workingDaysSinceCommunication ≤ 10)

/-- Source: DLR 22/2023/A [corpo] art. 6 n.º 3 (vigor 1900-01-01). The decision is notified within at most five working days of receipt of the complaint. -/
def art6DecisionTimely (workingDaysSinceReceipt : Nat) : Bool := decide (workingDaysSinceReceipt ≤ 5)

/-- Source: DLR 22/2023/A [corpo] art. 6 n.º 1 (vigor 1900-01-01). The communication of points must give the yearly breakdown and the grounds. -/
def art6CommunicationValid (yearlyBreakdown grounds : Bool) : Bool := yearlyBreakdown && grounds

/-! ## DL 56/1981 -/

/-- Source: DL 56/1981 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Commissions of attachés, assistants and other military staff in their offices: normal duration three years. -/
def dl56MilitaryCommissionEnd (start : Date) : Date := addYears start 3

/-- Source: DL 56/1981 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Civil staff: two years, extendable successively by one year each time special circumstances justify it (only justified extensions count). -/
def dl56CivilCommissionEnd (start : Date) (extensions : List Bool) : Date :=
  addYears start (2 + (extensions.filter id).length)

theorem dl56_unjustified_extension_ignored (s : Date) (e : List Bool) :
    dl56CivilCommissionEnd s (false :: e) = dl56CivilCommissionEnd s e := by
  simp [dl56CivilCommissionEnd]

/-! ## DL 4/1982 (Casas do Povo) -/

/-- Source: DL 4/1982 [corpo] art. 7 n.º 2 c) (vigor 1900-01-01). Members may examine accounts, budgets and books in the 8 days before the general meeting convened to consider them. -/
def dl4Art7MayExamine (day meeting : Date) : Bool :=
  decide (day.toDays < meeting.toDays) && decide (meeting.toDays ≤ day.toDays + 8)

/-- Status of a person seeking to use a Casa do Povo. -/
inductive Person
  | member
  | dependantNotEligible         -- family member in the member's charge who cannot legally be a member
  | nonResident                  -- cannot be a member: lives outside the area
  | underMinimumAge              -- cannot be a member: below the minimum age
  | other
  deriving DecidableEq, Repr

/-- Source: DL 4/1982 [corpo] art. 9 n.os 1-2 (vigor 1900-01-01). Use of facilities and socio-cultural activities: members and their ineligible dependants; non-residents or under-age persons may be admitted on recognition, if aged over 16. -/
def dl4Art9MayUseFacilities (p : Person) (age : Nat) (recognised : Bool) : Bool :=
  match p with
  | .member | .dependantNotEligible => true
  | .nonResident | .underMinimumAge => recognised && decide (age ≥ 16)
  | .other => false

/-- Source: DL 4/1982 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The services of art. 2 n.º 3 a) are open to their users, members or not. -/
def dl4Art9MayUseServices (isUser : Bool) : Bool := isUser

/-- Source: DL 4/1982 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Three-year term for members of the general-meeting board, the direcção and the conselho fiscal; a member filling a vacancy leaves at the end of the others' term. -/
def dl4Art15TermEnd (elected : Date) (fillsVacancyOfTermStartedOn : Option Date) : Date :=
  match fillsVacancyOfTermStartedOn with
  | none => addYears elected 3
  | some start => addYears start 3

/-- Source: DL 4/1982 [corpo] art. 15 n.os 2 and 5 (vigor 1900-01-01). Re-election allowed (previous terms are no bar); staff of the Casa do Povo may not be members of its organs. -/
def dl4Art15Eligible (isWorkerOfCasaDoPovo : Bool) : Bool := !isWorkerOfCasaDoPovo

/-- Source: DL 4/1982 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Office is unpaid; only the expenses it causes are compensated. -/
def dl4Art15Payment (expenses : Cents) : Cents := expenses

/-- Publication date of DL 4/1982 (DR n.º 8/1982, Série I de 1982-01-11). -/
def dl4Publication : Date := ⟨1982, 1, 11⟩

/-- Source: DL 4/1982 [corpo] art. 35 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def dl4EntryIntoForce : Date := Date.addDays dl4Publication 30

theorem dl4_entry_date : dl4EntryIntoForce = ⟨1982, 2, 10⟩ := by decide +kernel

/-! ## DL 195/1984 -/

/-- Source: DL 195/1984 [corpo] art. 5 (vigor 1900-01-01). Fish bought under arts. 1-2 and landed in national ports bears a fixed 3 % ad valorem duty for the quantities of the Plano de Abastecimento de Pescado (art. 3); other quantities are not covered by this article (`none`). -/
def dl195Art5Duty (customsValue : Cents) (withinPlan landedInNationalPort : Bool) : Option Cents :=
  if withinPlan && landedInNationalPort then some (customsValue * 3 / 100) else none

/-- Source: DL 195/1984 [corpo] art. 11 (vigor 1900-01-01). The Direcção-Geral das Pescas proposes scrapping criteria and incentives within 180 days of entry into force (entry date: parameter). -/
def dl195Art11Timely (entryIntoForce proposal : Date) : Bool := withinDays entryIntoForce proposal 180

/-! ## DL 36/1992 -/

/-- Source: DL 36/1992 [corpo] art. 1 c) (vigor 1900-01-01). Associate: significant influence, presumed (rebuttably) at 20 % or more of the voting rights. -/
def dl36Art1Associate (participated influenceShown presumptionRebutted : Bool) (votes totalVotes : Nat) : Bool :=
  participated && (influenceShown || (decide (5 * votes ≥ totalVotes) && !presumptionRebutted))

/-- Source: DL 36/1992 [corpo] art. 2 n.º 4 a) (vigor 1900-01-01). Votes and appointment rights of the parent include those of its subsidiaries, their subsidiaries and persons acting on its account. -/
def dl36Art2n4Votes (own subsidiaries nominees : Nat) : Nat := own + subsidiaries + nominees

/-- Source: DL 36/1992 [corpo] art. 2 n.º 4 b) (vigor 1900-01-01). Total votes of the subsidiary exclude votes on own shares held by it, its subsidiaries or nominees. -/
def dl36Art2n4Total (total treasury : Nat) : Nat := total - treasury

/-- Facts relevant to exclusive control (votes already aggregated under n.º 4). -/
structure ControlFacts where
  votes : Nat
  totalVotes : Nat
  holdsCapital : Bool
  rightToAppointOrRemoveMajority : Bool
  dominantInfluenceByContract : Bool
  majorityAppointedSolelyByItsVotes : Bool
  ownCapitalFraction : Nat
  largestOtherCapitalFraction : Nat
  agreementGivesVoteMajority : Bool
  dominantInfluenceInFact : Bool
  unifiedManagement : Bool
  deriving Repr

/-- Source: DL 36/1992 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Exclusive control by an institution: any of a)-g). -/
def dl36Art2ExclusiveControl (f : ControlFacts) : Bool :=
  decide (2 * f.votes > f.totalVotes) ||                                        -- a)
  (f.rightToAppointOrRemoveMajority && f.holdsCapital) ||                       -- b)
  (f.dominantInfluenceByContract && f.holdsCapital) ||                          -- c)
  (f.holdsCapital && f.majorityAppointedSolelyByItsVotes && decide (5 * f.votes ≥ 2 * f.totalVotes) &&
    decide (f.largestOtherCapitalFraction ≤ f.ownCapitalFraction)) ||          -- d)
  f.agreementGivesVoteMajority ||                                               -- e)
  f.dominantInfluenceInFact ||                                                  -- f)
  f.unifiedManagement                                                           -- g)

/-- Source: DL 36/1992 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Joint control: effective control by a limited number of holders, decisions by common accord. -/
def dl36Art2JointControl (limitedHolders commonAccord : Bool) : Bool := limitedHolders && commonAccord

/-- d) gives control at 40 % of the votes without a majority. -/
theorem dl36Art2_d_without_majority :
    dl36Art2ExclusiveControl ⟨40, 100, true, false, false, true, 40, 30, false, false, false⟩ = true := by decide

/-- d) fails at 39 % of the votes, all else equal. -/
theorem dl36Art2_d_39_fails :
    dl36Art2ExclusiveControl ⟨39, 100, true, false, false, true, 39, 30, false, false, false⟩ = false := by decide

/-- c) is covered by f) whenever the contractual dominant influence is dominant influence in fact. -/
theorem dl36Art2_c_implies_f (f : ControlFacts) (h : f.dominantInfluenceInFact = true) :
    dl36Art2ExclusiveControl f = true := by
  simp [dl36Art2ExclusiveControl, h]

/-- Kind of institution under art. 2 n.º 1. -/
inductive InstitutionKind
  | creditOrFinancial   -- a)-j): banks, Caixa Central, Montepio, savings banks SA, IFIC, investment, leasing,
                        --        factoring, credit-purchase and brokerage companies
  | holding             -- l): holding companies (e.g. SGPS)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 36/1992 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Duty to prepare consolidated accounts and report: an a)-j) institution controlling (exclusively, or jointly with companies outside the consolidation) one or more companies; a holding company (l) controlling, directly or indirectly, an a)-j) institution. -/
def dl36Art2MustConsolidate (k : InstitutionKind) (controlledCompanies controlledCreditInstitutions : Nat) : Bool :=
  match k with
  | .creditOrFinancial => decide (controlledCompanies ≥ 1)
  | .holding => decide (controlledCreditInstitutions ≥ 1)
  | .other => false

/-- Source: DL 36/1992 [corpo] art. 4 n.os 1-2 (vigor 1900-01-01). Holding test: the EU parent holds all the capital (ignoring board/audit members' qualifying shares, for a) only) or at least 90 % with the other holders' approval (b). -/
def dl36Art4HoldingTest (parentShares totalShares boardQualifyingShares : Nat) (othersApproved : Bool) : Bool :=
  decide (parentShares ≥ totalShares - boardQualifyingShares) ||
    (decide (10 * parentShares ≥ 9 * totalShares) && othersApproved)

/-- Cumulative conditions of art. 4 n.º 3 a)-e). -/
structure Art4Conditions where
  parentIsCreditInstitutionAndGuarantor : Bool
  consolidatedByEUParent : Bool
  preparedUnderParentLawDirective : Bool
  publishedInPortuguese : Bool
  annexMentionsParentAndExemption : Bool
  deriving Repr

/-- Source: DL 36/1992 [corpo] art. 4 (vigor 1900-01-01). Exemption from art. 2: seat in Portugal, subsidiary of an EU parent, holding test, all n.º 3 conditions, and no securities admitted (or being admitted) to a regulated market (n.º 4). -/
def dl36Art4Exempt (seatInPortugal subsidiaryOfEUParent : Bool) (parentShares totalShares boardShares : Nat)
    (othersApproved : Bool) (c : Art4Conditions) (listedOrBeingListed : Bool) : Bool :=
  seatInPortugal && subsidiaryOfEUParent && dl36Art4HoldingTest parentShares totalShares boardShares othersApproved &&
    c.parentIsCreditInstitutionAndGuarantor && c.consolidatedByEUParent && c.preparedUnderParentLawDirective &&
    c.publishedInPortuguese && c.annexMentionsParentAndExemption && !listedOrBeingListed

/-- All but the board-qualifying shares counts as all (a): no approval needed. -/
theorem dl36Art4_board_shares_ignored (p b : Nat) : dl36Art4HoldingTest p (p + b) b false = true := by
  simp [dl36Art4HoldingTest]

/-- Below 90 % the exemption is impossible even with unanimous approval (no board shares). -/
theorem dl36Art4_below_90 (p t : Nat) (h : 10 * p < 9 * t) (o : Bool) : dl36Art4HoldingTest p t 0 o = false := by
  simp [dl36Art4HoldingTest]
  omega

/-! ## DL 129/1993 -/

/-- Source: DL 129/1993 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The Conselho Nacional meets every three months; extraordinarily when convened by the president, on his initiative or at the request of one third of its members. -/
def dl129Art9Extraordinary (presidentInitiative : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || decide (3 * requesting ≥ members)

/-- Source: DL 129/1993 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Experts may attend without vote when expressly convened after a Council resolution. -/
def dl129Art9ExpertAttends (expresslyConvened councilResolved : Bool) : Bool := expresslyConvened && councilResolved

/-- Source: DL 129/1993 [corpo] art. 24 (vigor 1900-01-01). False declarations or omissions breaching art. 23 on social-action requirements: coima of 200 000$00 to 500 000$00 (escudos). -/
def dl129Art24CoimaValid (coima : Int) : Bool := decide (200000 ≤ coima ∧ coima ≤ 500000)

/-- Source: DL 129/1993 [corpo] art. 26 (vigor 1900-01-01). Once established in the art. 25 proceedings, false declarations or omissions entail, after re-enrolment, loss of the institution's social benefits for at most two years. -/
def dl129Art26PrivationEnd (reEnrolment : Date) : Date := addYears reEnrolment 2

/-- Source: DL 129/1993 [corpo] art. 26 (vigor 1900-01-01). A deprivation period is lawful if established in proceedings and ending no later than two years after re-enrolment. -/
def dl129Art26PrivationValid (establishedInProceedings : Bool) (reEnrolment privationEnd : Date) : Bool :=
  establishedInProceedings && decide (reEnrolment ≤ privationEnd) &&
    decide (privationEnd ≤ dl129Art26PrivationEnd reEnrolment)

end Law.Acts.Varios.P1928
