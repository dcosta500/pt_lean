import Law.Common

/-!
# DL 79/2023 — Museus e Monumentos de Portugal, E. P. E. (creation decree and Estatutos), batch 007

## Articles formalized
[decreto] 5 (who manages each group of museums, 31-12-2023 cut-off), 10 (end of directors' commissions,
deadlines of end-February and end of 1st semester 2024), 11 (labour-code regime, 60-day deadline for the internal
regulation), 11-A (60 € holiday availability supplement, annual update by the TRU percentage),
12 (selection of transferred workers, 30-day option, default public bond, exclusions, special triggers),
16 (1 M€ statutory capital until the despacho, transition period not counted for board mandates);
[anexo] 7 (board of three, 3-year mandate, at most two consecutive renewals), 12 (supervisory body,
fiscal único must be a ROC/SROC, 3 years renewable once), 13 (conselho consultivo: composition, simple majority
with casting vote, ≥ 2 meetings a year, 5 working days' notice), 14 (conselho de curadores: idem, semestral
meetings), 16 (directors: competition, 3-year commission renewable without limit, service time counted).

## Modelling choices and readings
* The DL's entry-into-force date is not in this batch: it is a parameter `entry`.
* Periods "de 30 dias a contar de" / "no prazo de 60 dias após": start day excluded, end = start + n days
  (`Date.addDays`). A late option under art. 12 is treated as no option (n.º 7).
* Art. 5 n.º 5 "ficam sob gestão [MMP] até à sua efetiva transferência para os municípios, caso haja manifestação
  de interesse": main reading — MMP manages in any case; municipal interest only conditions the transfer
  (`managerOf`). The alternative (interest conditions MMP management itself) leaves an untransferred museum
  with no manager once the DRCs are gone; `art5_n5_readings_differ` shows the case. Noted, not a finding.
* Art. 12 n.º 15 "30 dias a contar da data de conclusão do período experimental ou da data de aprovação do
  regulamento interno, caso este ainda não tenha sido aprovado nessa data" = 30 days from the later of the two.
* Art. 16 n.º 2: a board appointment made during the transition (up to 31-12-2023) is counted from 1-1-2024,
  for both the 3-year mandate and the renewal limit of anexo art. 7 n.º 2.
* Anexo 13 / 14 "maioria simples ... voto de qualidade": more yes than no among votes cast; on a tie the
  president's vote decides. Working days for the notice = Monday–Friday minus a holiday predicate (input),
  counted strictly between convocation and meeting.
* Anexo 13 n.º 2 e) "um representante de cada CCDR": the number of CCDRs is outside the text, a parameter.
* Art. 11-A: the supplement update is kept exact (units of 10⁻⁵ cent); the text gives no rounding.

## Notes (not findings)
* Art. 10 n.º 2 keeps outgoing directors in office until the competitions end, with no outer limit
  (n.º 3-4 only bound the preparation and opening of the competitions).
* Art. 12 n.º 17 fixes the option period from 1-1-2024 (ends 31-1-2024, `art12_n17_deadline`), whereas the
  general rule (n.º 3) and n.º 15 count it from the approval of the internal regulation. If that regulation was
  not yet approved, the n.º 17 workers opted without it; whether it was approved is a fact outside the DB.
* Anexo 7 (board: max 9 consecutive years), anexo 12 n.º 5 (fiscal único: max 6) and anexo 16 n.º 3 (directors:
  no limit) differ by design (`renewal_limits_differ`).
* In the conselho consultivo the board president votes (n.º 2 a)) and the other members sit without vote
  (n.º 7); in the conselho de curadores all board members sit without vote. Membership in both is unpaid.

## Findings
None.

## Left out
Anexo II (list of MMP), the procedure of RVP art. 36, Lei 35/2014 art. 4 and Lei 12-A/2008 art. 109 (only
referred to), the parecer competences of the advisory bodies (no decidable condition).
-/

namespace Law.Acts.DL_79_2023.P007

open Law

/-- Calendar-year shift (anniversary). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- The 31-12-2023 cut-off used throughout the transitional articles. -/
def cutoff2023 : Date := ⟨2023, 12, 31⟩

/-! ## Art. 5 — management of museums -/

/-- Groups of equipment named in art. 5. -/
inductive MuseumGroup
  | anexoII_MMP         -- n.º 1: MMP of anexo II
  | ljf_cace_adf        -- n.º 2: LJF, CACE, Arquivo de Documentação Fotográfica
  | dl22_2019_anexoII   -- n.º 3/4: museums of anexo II of DL 22/2019
  | bragaMirandaBraganca -- n.º 3/5: D. Diogo de Sousa, Biscainhos, Terra de Miranda, Abade de Baçal
  deriving DecidableEq, Repr

inductive Manager
  | mmp | drc | municipality | unassigned
  deriving DecidableEq, Repr

/-- Has the transfer to the municipality taken effect by date `t`? -/
def transferredBy (transferAt : Option Date) (t : Date) : Bool :=
  match transferAt with
  | some d => decide (d ≤ t)
  | none => false

/-- Source: DL 79/2023 [decreto] art. 5 n.º 1-5 (vigor 1900-01-01). Manager of a museum group on date `t`
(main reading of n.º 5: MMP manages untransferred museums after 2023 regardless of municipal interest). -/
def managerOf (g : MuseumGroup) (t : Date) (transferAt : Option Date) : Manager :=
  match g with
  | .anexoII_MMP | .ljf_cace_adf => .mmp
  | .dl22_2019_anexoII | .bragaMirandaBraganca =>
    if transferredBy transferAt t then .municipality
    else if t ≤ cutoff2023 then .drc
    else .mmp

/-- Source: DL 79/2023 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Alternative reading: MMP management of the
four Braga/Miranda/Bragança museums only "caso haja manifestação de interesse"; otherwise no manager is named. -/
def managerOfAlt (g : MuseumGroup) (t : Date) (transferAt : Option Date) (municipalInterest : Bool) : Manager :=
  match g with
  | .bragaMirandaBraganca =>
    if transferredBy transferAt t then .municipality
    else if t ≤ cutoff2023 then .drc
    else if municipalInterest then .mmp else .unassigned
  | g => managerOf g t transferAt

/-- The two readings of n.º 5 part exactly when there is no interest, no transfer, after 2023. -/
theorem art5_n5_readings_differ :
    managerOf .bragaMirandaBraganca ⟨2024, 6, 1⟩ none = .mmp ∧
    managerOfAlt .bragaMirandaBraganca ⟨2024, 6, 1⟩ none false = .unassigned := by decide

/-- After the cut-off, no museum of art. 5 is left with the DRCs (main reading). -/
theorem art5_no_drc_after_2023 (g : MuseumGroup) (t : Date) (tr : Option Date) (h : cutoff2023 < t) :
    managerOf g t tr ≠ .drc := by
  have h' : ¬ (t ≤ cutoff2023) := fun h2 => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h2)
  cases g <;> simp [managerOf, h'] <;> split <;> simp

/-! ## Art. 10 — commissions of service of current directors -/

inductive Holder
  | mmpDirector | ljfDirector | caceCurator
  | art5n3MuseumDirector   -- directors of the museums of art. 5 n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 79/2023 [decreto] art. 10 n.º 1, 5 (vigor 1900-01-01). Date on which the commission ceases
automatically (`none`: this DL does not end it, the museum having been transferred by 31-12-2023). -/
def commissionCeases (h : Holder) (entry : Date) (transferredBy2023 : Bool) : Option Date :=
  match h with
  | .art5n3MuseumDirector => if transferredBy2023 then none else some ⟨2024, 1, 1⟩
  | _ => some entry

/-- Source: DL 79/2023 [decreto] art. 10 n.º 2, 5 (vigor 1900-01-01). The holder stays in functions on `t`
while the commission runs or, after it ceased, until the selection competition is concluded. -/
def staysInFunctions (h : Holder) (entry t : Date) (transferredBy2023 competitionConcluded : Bool) : Bool :=
  match commissionCeases h entry transferredBy2023 with
  | none => true
  | some c => decide (t < c) || !competitionConcluded

/-- Source: DL 79/2023 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The board sets the terms of the competitions
"até ao final de fevereiro de 2024". -/
def termsDeadline : Date := ⟨2024, 2, Date.daysInMonth 2024 2⟩

/-- Source: DL 79/2023 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Competitions opened "até ao final do 1.º
semestre de 2024". -/
def openingDeadline : Date := ⟨2024, 6, 30⟩

def termsOnTime (d : Date) : Bool := decide (d ≤ termsDeadline)
def openingOnTime (d : Date) : Bool := decide (d ≤ openingDeadline)

/-- 2024 is a leap year: the terms deadline is 29 February. -/
theorem termsDeadline_is_feb29 : termsDeadline = ⟨2024, 2, 29⟩ := by decide

/-- n.º 2 sets no outer limit: if the competition never concludes the holder stays indefinitely. -/
theorem stays_while_no_competition (h : Holder) (entry t : Date) (tr : Bool) :
    staysInFunctions h entry t tr false = true := by
  unfold staysInFunctions; split <;> simp

/-! ## Art. 11 — workers' regime and internal regulation -/

inductive Regime | labourCode | publicEmployment
  deriving DecidableEq, Repr

/-- Source: DL 79/2023 [decreto] art. 11 n.º 1 (vigor 1900-01-01). MMP workers are under the Código do Trabalho,
save the transitional regime of art. 12 (workers who keep their public bond). -/
def workerRegime (keptPublicBondUnderArt12 : Bool) : Regime :=
  if keptPublicBondUnderArt12 then .publicEmployment else .labourCode

/-- Source: DL 79/2023 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The board sends the internal labour
regulation for government approval within 60 days after entry into force. -/
def regulationDeadline (entry : Date) : Date := entry.addDays 60

def regulationOnTime (entry sent : Date) : Bool := decide (sent ≤ regulationDeadline entry)

/-! ## Art. 11-A — availability supplement on public holidays -/

/-- Source: DL 79/2023 [decreto] art. 11-A n.º 1 (vigor 2026-09-08). Fixed supplement per day of effective normal
work on a holiday: € 60,00. -/
def supplementBase : Cents := 6000

/-- Source: DL 79/2023 [decreto] art. 11-A n.º 1 (vigor 2026-09-08). Supplement due: only to MMP workers in public
support and reception at the cultural equipment, for normal (not extra) work effectively done on a normal working
day that is a holiday; added on top of the legal holiday pay. -/
def supplementDue (mmpWorker publicSupportRole : Bool) (holidayDaysNormalWork : Nat) (perDay : Cents) : Cents :=
  if mmpWorker && publicSupportRole then holidayDaysNormalWork * perDay else 0

/-- Source: DL 79/2023 [decreto] art. 11-A n.º 1 (vigor 2026-09-08). "sem prejuízo da remuneração legalmente já
prevista": total pay for holiday work = legal holiday pay + supplement. -/
def holidayWorkPay (legalPay : Cents) (mmpWorker publicSupportRole : Bool) (days : Nat) (perDay : Cents) : Cents :=
  legalPay + supplementDue mmpWorker publicSupportRole days perDay

/-- Source: DL 79/2023 [decreto] art. 11-A n.º 2 (vigor 2026-09-08). Annual update by the TRU increase
percentage `pct` (milli-percent); exact result in 10⁻⁵ cent. -/
def updatedPerDay (prev : Cents) (pct : Rate) : Int := scaled prev (100000 + pct)

/-- The supplement never reduces the legal holiday pay. -/
theorem holidayWorkPay_ge_legal (lp : Cents) (w r : Bool) (d : Nat) (p : Cents) (hp : 0 ≤ p) :
    lp ≤ holidayWorkPay lp w r d p := by
  unfold holidayWorkPay supplementDue
  simp only [Cents] at *
  split
  · have : (0 : Int) ≤ (d : Int) * p := Int.mul_nonneg (Int.natCast_nonneg d) hp
    omega
  · omega

/-- A non-negative TRU increase never lowers the supplement. -/
theorem update_nondecreasing (prev : Cents) (pct : Rate) (h0 : 0 ≤ prev) (hp : 0 ≤ pct) :
    prev * 100000 ≤ updatedPerDay prev pct := by
  unfold updatedPerDay scaled
  have : 0 ≤ prev * pct := Int.mul_nonneg h0 hp
  simp only [Cents, Rate] at *
  rw [Int.mul_add]
  omega

/-! ## Art. 12 — transitional regime of DGPC / DRC workers -/

/-- Source: DL 79/2023 [decreto] art. 12 n.º 2 a)-e) (vigor 1900-01-01). General selection criteria for the
workers who move to MMP (any one suffices). -/
structure Criteria where
  dgpcPostInMission : Bool      -- a)
  workInMMPorLJF : Bool         -- b)
  commMarketingDivision : Bool  -- c)
  maintenanceDivision : Bool    -- d)
  drcPostInMission : Bool       -- e)

def selected (c : Criteria) : Bool :=
  c.dgpcPostInMission || c.workInMMPorLJF || c.commMarketingDivision || c.maintenanceDivision || c.drcPostInMission

/-- What starts the 30-day option period. -/
inductive OptionTrigger
  | general (regApproval : Date)                   -- n.º 3
  | afterTransitional (endOfSituation : Date)       -- n.º 10-11
  | pendingCompetition (probationEnd regApproval : Date) -- n.º 14-15
  | lateMuseum                                      -- n.º 17: museums of art. 5 n.º 3 not transferred in 2023
  deriving Repr

def later (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 79/2023 [decreto] art. 12 n.º 3, 11, 15, 17 (vigor 1900-01-01). Last day of the 30-day option
period, by trigger. -/
def optionDeadline : OptionTrigger → Date
  | .general r => r.addDays 30
  | .afterTransitional e => e.addDays 30
  | .pendingCompetition p r => (later p r).addDays 30
  | .lateMuseum => (⟨2024, 1, 1⟩ : Date).addDays 30

theorem art12_n17_deadline : optionDeadline .lateMuseum = ⟨2024, 1, 31⟩ := by decide

inductive Choice | keepPublic | labourContract
  deriving DecidableEq, Repr

inductive Bond | publicBond | labourContract | unchangedTransitional
  deriving DecidableEq, Repr

/-- Source: DL 79/2023 [decreto] art. 12 n.º 3, 4, 7, 8 (vigor 1900-01-01). Resulting bond: workers in a
transitional situation at DGPC/DRC (mobility, cedência) have no option (n.º 8); a labour contract requires a timely
choice by written agreement (n.º 3 b), 4); anything else keeps the public bond (n.º 3 a), 7). -/
def resultingBond (transitionalAtDGPC : Bool) (choice : Option Choice) (choiceDate deadline : Date)
    (writtenAgreement : Bool) : Bond :=
  if transitionalAtDGPC then .unchangedTransitional
  else match choice with
    | some .labourContract =>
      if writtenAgreement && decide (choiceDate ≤ deadline) then .labourContract else .publicBond
    | _ => .publicBond

inductive SocialProtection | generalSocialSecurity | keepsCurrent
  deriving DecidableEq, Repr

/-- Source: DL 79/2023 [decreto] art. 12 n.º 3 b), 5, 6 (vigor 1900-01-01). Labour-contract workers move to the
general social-security regime and keep all public service time; public-bond workers keep their regime. -/
def socialProtection : Bond → SocialProtection
  | .labourContract => .generalSocialSecurity
  | _ => .keepsCurrent

/-- Source: DL 79/2023 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Public service time counted in full. -/
def countedSeniority (publicServiceYears mmpYears : Nat) : Nat := publicServiceYears + mmpYears

/-- Without a timely written choice for a labour contract the worker keeps the public bond. -/
theorem default_public_bond (ch : Option Choice) (d dl : Date) (w : Bool)
    (h : ¬ (ch = some .labourContract ∧ w = true ∧ d ≤ dl)) :
    resultingBond false ch d dl w = .publicBond := by
  unfold resultingBond
  rcases ch with _ | _ | _
  · rfl
  · rfl
  · by_cases hw : w = true <;> by_cases hd : d ≤ dl <;> simp_all

/-! ## Art. 16 and anexo art. 7 — capital and board mandates -/

/-- Source: DL 79/2023 [decreto] art. 16 n.º 1 (vigor 2024-01-30). Statutory capital: € 1 000 000 until the
despacho of Estatutos art. 5, fully paid by the State in cash. -/
def statutoryCapital (despacho : Option Cents) : Cents :=
  match despacho with
  | some c => c
  | none => 100000000

def capitalPaidUp (despacho : Option Cents) (paidByStateInCash : Cents) : Bool :=
  paidByStateInCash == statutoryCapital despacho

/-- Source: DL 79/2023 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Board: president + two vogais. -/
def boardSize : Nat := 1 + 2

/-- Source: DL 79/2023 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Mandate of three years. -/
def boardMandateYears : Nat := 3

/-- Source: DL 79/2023 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Renewable up to two consecutive renewals. -/
def boardMayRenew (consecutiveRenewalsSoFar : Nat) : Bool := consecutiveRenewalsSoFar < 2

/-- Source: DL 79/2023 [decreto] art. 16 n.º 2 (vigor 2024-01-30). The transition period up to 31-12-2023 is not
counted for anexo art. 7 n.º 2: a mandate starting then is counted from 1-1-2024. -/
def countedStart (appointment : Date) : Date :=
  if appointment ≤ cutoff2023 then ⟨2024, 1, 1⟩ else appointment

def boardMandateEnd (appointment : Date) : Date := addYears (countedStart appointment) boardMandateYears

/-- Every board appointment during the transition gets a mandate counted to 1-1-2027. -/
theorem transition_mandate_end (a : Date) (h : a ≤ cutoff2023) : boardMandateEnd a = ⟨2027, 1, 1⟩ := by
  simp [boardMandateEnd, countedStart, h, addYears, boardMandateYears]

/-! ## Anexo art. 12 — supervisory body -/

inductive Supervisor | conselhoFiscal | fiscalUnico
  deriving DecidableEq, Repr

/-- Source: DL 79/2023 [anexo] art. 12 n.º 1, 4, 5 (vigor 1900-01-01). Valid appointment: by despacho of the
finance and culture ministers; a fiscal único must be a ROC or a SROC. -/
def supervisorAppointmentValid (s : Supervisor) (byJointDespacho isROCorSROC : Bool) : Bool :=
  byJointDespacho && (s != .fiscalUnico || isROCorSROC)

/-- Source: DL 79/2023 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Fiscal único: three-year mandate, renewable once. -/
def fiscalUnicoMayRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < 1

def fiscalUnicoMandateYears : Nat := 3

/-! ## Anexo art. 16 — directors -/

/-- Source: DL 79/2023 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Directors of MMP and LJF are appointed by board
deliberation after a selection competition. -/
def directorAppointmentValid (boardDeliberation competitionHeld : Bool) : Bool :=
  boardDeliberation && competitionHeld

/-- Source: DL 79/2023 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Commission of three years, renewable for equal
periods with no limit. -/
def directorMayRenew (_renewalsSoFar : Nat) : Bool := true

def directorMandateYears : Nat := 3

/-- Source: DL 79/2023 [anexo] art. 16 n.º 4 (vigor 1900-01-01). For a public-bond worker, commission years count
as service in the career and category of origin. -/
def originCareerYears (publicBond : Bool) (originYears commissionYears : Nat) : Nat :=
  if publicBond then originYears + commissionYears else originYears

/-- Source: DL 79/2023 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Directors of MMP meet at least once a year. -/
def directorsMeetingsOk (meetingsInYear : Nat) : Bool := 1 ≤ meetingsInYear

/-- Maximum consecutive years in office given mandate length and allowed renewals. -/
def maxConsecutiveYears (mandate renewals : Nat) : Nat := mandate * (renewals + 1)

/-- Board 9 years, fiscal único 6, directors unbounded (renewal always allowed). -/
theorem renewal_limits_differ :
    maxConsecutiveYears boardMandateYears 2 = 9 ∧ boardMayRenew 2 = false ∧
    maxConsecutiveYears fiscalUnicoMandateYears 1 = 6 ∧ fiscalUnicoMayRenew 1 = false ∧
    ∀ n, directorMayRenew n = true := ⟨rfl, rfl, rfl, rfl, fun _ => rfl⟩

/-! ## Anexo arts. 13-14 — advisory bodies -/

/-- Source: DL 79/2023 [anexo] art. 13 n.º 2 a)-q), 7 (vigor 1900-01-01). Voting members of the conselho
consultivo: a)-d) 4, e) one per CCDR, f) 1, g) 5 directors, h) 1, i)-q) 9; board vogais and fiscal sit without vote. -/
def consultivoVoting (nCCDR : Nat) : Nat := 2 + 2 + nCCDR + 1 + 5 + 1 + 9

theorem consultivoVoting_eq (n : Nat) : consultivoVoting n = n + 20 := by
  unfold consultivoVoting; omega

/-- Source: DL 79/2023 [anexo] art. 14 n.º 2 a)-e), 7 (vigor 1900-01-01). Voting members of the conselho de
curadores: 5 personalities, the president of the acquisition Fund (once created), INCM, WMF Portugal, diaspora
council; all board members sit without vote. -/
def curadoresVoting (fundCreated : Bool) : Nat := 5 + (if fundCreated then 1 else 0) + 1 + 1 + 1

/-- Source: DL 79/2023 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Simple majority of votes cast, president's
casting vote on a tie (same rule in anexo art. 14 n.º 3). -/
def resolutionPasses (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (no < yes) || (yes == no && presidentYes)

/-- Source: DL 79/2023 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Conselho de curadores: simple majority with
president's casting vote. -/
def curadoresPasses (yes no : Nat) (presidentYes : Bool) : Bool := resolutionPasses yes no presidentYes

/-- The casting vote matters only on a tie. -/
theorem casting_only_on_tie (y n : Nat) (h : y ≠ n) :
    resolutionPasses y n true = resolutionPasses y n false := by
  have : (y == n) = false := by simp [h]
  simp [resolutionPasses, this]

/-- Source: DL 79/2023 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Conselho consultivo meets at least twice a year. -/
def consultivoScheduleOk (meetingsInYear : Nat) : Bool := 2 ≤ meetingsInYear

/-- Source: DL 79/2023 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Conselho de curadores meets every semester. -/
def curadoresScheduleOk (firstSemester secondSemester : Nat) : Bool := 1 ≤ firstSemester && 1 ≤ secondSemester

/-- Two meetings in one semester satisfy the consultivo rule but not the curadores rule. -/
theorem schedules_differ : consultivoScheduleOk (2 + 0) = true ∧ curadoresScheduleOk 2 0 = false := by decide

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- Working days strictly between `a` and `b`. -/
def workingDaysBetween (holiday : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter (fun k => decide (1 ≤ k) && isWorkingDay holiday (a.addDays k))).length

/-- Source: DL 79/2023 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Convocation at least five working days ahead,
stating date, time, place and agenda (same rule in anexo art. 14 n.º 4). -/
def noticeValid (holiday : Date → Bool) (sent meeting : Date) (statesDateTimePlaceAgenda : Bool) : Bool :=
  statesDateTimePlaceAgenda && decide (5 ≤ workingDaysBetween holiday sent meeting)

/-- Source: DL 79/2023 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Conselho de curadores convocation rule. -/
def curadoresNoticeValid (holiday : Date → Bool) (sent meeting : Date) (ok : Bool) : Bool :=
  noticeValid holiday sent meeting ok

/-- A convocation one calendar week ahead (Monday to Monday) is too short; Monday to Tuesday suffices. -/
theorem week_notice_too_short :
    noticeValid (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ true = false ∧
    noticeValid (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 15⟩ true = true := by decide

end Law.Acts.DL_79_2023.P007
