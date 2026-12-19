import Law.Common

/-!
# DL 483-D/1988 (SINPEDIP, Sistema de Incentivos Financeiros PEDIP), selected articles

## Articles formalized
* 2 (condições gerais de acesso): the six company conditions, their extension to other promoters (n.º 2) and the
  exemption from b)-f) for companies constituted in the 90 days before the candidacy (n.º 3).
* 5 (condições específicas, technology projects): start 90 days after the candidacy (land and feasibility studies
  excepted), own funds above a regulation percentage of total assets, and the n.º 2 extra conditions.
* 6 (aplicações relevantes, technology projects): the six expense classes, the 20 % ceiling of e), the patent
  window of f).
* 9 (aplicações relevantes, innovation and modernisation): exclusions of a), the vehicle ceiling (20 %), the
  one-year limit on studies, the land exception for extractive industry, used equipment.
* 12 (aplicações relevantes, quality / design / environment): asset classes, 25 % ceiling on quality consultancy,
  used goods.
* 14 (condições específicas, one-off equipment): human means, acquisition at most 30 days before the candidacy,
  no serious environmental effect.
* 18 (competências): who analyses (IAPMEI or LNETI, n.º 6), who decides (IAPMEI board for art. 1 n.º 4 d), else the
  Minister after the comissão de selecção), and the n.º 8 contradictory timeline (30 + 30 + 15 days).
* 20 (prazos de apreciação): 60-day instruction, IAPMEI forwarding to LNETI within 5 days and LNETI's 60 days,
  10 working days for clarifications with suspension and deemed withdrawal, ICEP 10 working days, proposal 60 days
  after entry, IAPMEI board 30 days, comissão 15 days.
* 23 (pagamento): payment after completion on documents, the n.º 2 job-component condition, and the chronological
  waiting list (n.º 3).
* 29 (obrigações): obligations of n.º 1 (not for art. 1 n.º 4 d) projects), the disposal ban of n.º 2, the four-year
  job-maintenance duty of n.º 3.
* 31 (resolução): grounds, restitution within 60 days with interest, the five-year candidacy bar for false
  information and its ministerial exception.

## Modelling choices and readings
* Dates are day numbers (`Law.Date.toDays`). Money in integer cents, rates in milli-percent (100 % = 100000).
  Judgment facts ("capacidade técnica", "adequados", "clara justificação económica e técnica") are `Bool` inputs.
  Regulation values (art. 2 n.º 1 b) indicators, art. 5 n.º 1 b) percentage) are parameters.
* Art. 2 n.º 3 "nos 90 dias anteriores à candidatura": constitution day `c` with `cand - 90 ≤ c ≤ cand`.
* Art. 6 n.º 1 e) and 12 n.º 1 c) "cujo valor não exceda 20 % [25 %] do total do projecto": read as an
  all-or-nothing eligibility test (A) or as a cap on the eligible amount (B). `ceilingReadingsDiffer6` shows the two
  differ exactly when the item exceeds the ceiling. Which items of e) the relative clause qualifies (only patents or
  all consultancy) is a flag-free choice here: the ceiling is applied to the whole e) aggregate; "total do projecto"
  is a parameter.
* Art. 9 n.º 1 a) 3): "no valor que ultrapasse 20 % do total das aplicações relevantes" excludes only the excess.
  Because the total includes the admitted vehicles themselves, the self-consistent admitted amount is
  `min V (O / 4)` (O = other relevant applications); the naive reading takes 20 % of `O + V`. Both are given;
  `vehicleSelfConsistent_ok` proves the first meets the 20 % test, `vehicleNaive_can_exceed` shows the naive one can
  break it.
* Art. 6 n.º 1 f): the anchor of the "período máximo de dois anos" is not stated; it is a parameter (`anchor`).
* Art. 20 n.º 3: the suspension extends the IAPMEI / LNETI periods by the days the promoter's reply period ran;
  modelled as calendar days `susp` added to the deadline. The 10 working days themselves are a count input.
* Art. 23 n.º 1 "no prazo máximo de 30 dias": whether it limits payment (from the documents) or presentation of the
  documents (from completion) is not clear; `PaymentReading` carries both.
* Art. 31 n.º 2: the interest computation basis (period, simple or compound) is not stated; simple interest on a
  day count `days` over 365, exact (no rounding). The reference rate is a parameter.
* Art. 31 n.º 5: the start of the five years is not stated; read from the notification of termination (parameter).

## Notes (not findings)
* Art. 20 n.º 1 tells the collaborating entities to instruct "nos termos do n.º 4 do artigo 18.º", which concerns the
  Direcção-Geral de Concorrência e Preços; the intended reference is presumably n.º 3. Read literally it still
  only fixes the 60-day period, so it is a note.
* Art. 5 n.º 2 applies to "projectos referidos no n.º 1 do artigo 4.º", which is the whole of subcapítulo I, so it
  applies to every project covered by art. 5.
* Art. 29 n.º 2 runs the disposal ban "até que sejam atingidos os objectivos", but projects under art. 1 n.º 4 d)
  are excluded from the n.º 1 b) duty to reach them; for them the ban has no stated end (`disposalBan_no_end`).
* Art. 20 n.º 2 + n.º 6: if LNETI's 60 days run from its receipt of the file, IAPMEI may forward it on day 5 and LNETI
  may deliver on day 65, after the n.º 6 deadline (day 60 after entry): `lneti_window_overruns_proposal_deadline`.
  The text does not say from when LNETI's 60 days run; read from the entry of the candidacy, there is no conflict.
  Kept as a note because the reading is open.

## Findings
None.

## Left out
Art. 18 n.º 1 a)-d), 3-5 and 7 (organisational competences, consultation of other bodies), art. 20 n.º 4
(information duty before requests by external consultants), art. 31 n.º 6 (cumulation with other measures).
-/

namespace Law.Acts.DL_483_D_1988.P007

open Law

/-! ## Article 2 -/

/-- The company facts relevant to art. 2 n.º 1. -/
structure Company where
  technicalAndManagement : Bool   -- a) capacidade técnica e de gestão
  indicatorsAboveRegulation : Bool -- b) indicadores superiores aos valores do regulamento
  accountsPOC : Bool              -- c) contabilidade actualizada e organizada segundo o POC
  noDebtsOrAgreement : Bool       -- d) não devedora, ou pagamento assegurado por acordo
  cadastreRequested : Bool        -- e) registo requerido
  cadastreCommitment : Bool       -- e) compromisso de requerer o registo
  operatingLicence : Bool         -- f) licença de laboração
  constitutionDay : Nat           -- day number of the acto de constituição

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 1 e) (vigor 1991-05-19). Days allowed to request the industrial
cadastre registration when the company only commits to it. -/
def cadastreCommitmentDays : Nat := 30

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 3 (vigor 1991-05-19). Window before the candidacy in which
constitution exempts the company from b)-f). -/
def newCompanyWindow : Nat := 90

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 3 (vigor 1991-05-19). Constitution in the 90 days before the
candidacy (day `cand`). -/
def isNewCompany (c : Company) (cand : Nat) : Bool :=
  cand ≤ c.constitutionDay + newCompanyWindow && c.constitutionDay ≤ cand

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 1 (vigor 1991-05-19). Conditions a)-f); e) is met by a request
or by the commitment to request within 30 days. -/
def conditionsAtoF (c : Company) : Bool :=
  c.technicalAndManagement && c.indicatorsAboveRegulation && c.accountsPOC && c.noDebtsOrAgreement &&
  (c.cadastreRequested || c.cadastreCommitment) && c.operatingLicence

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 3 (vigor 1991-05-19). General access: a) always, b)-f) unless the
company was constituted in the 90 days before the candidacy. -/
def generalAccess (c : Company) (cand : Nat) : Bool :=
  if isNewCompany c cand then c.technicalAndManagement else conditionsAtoF c

/-- Source: DL 483-D/1988 [corpo] art. 2 n.º 2 (vigor 1991-05-19). Other promoters must meet the conditions
"sempre que aplicáveis": each condition is checked only where `applicable` says so. -/
def otherPromoterAccess (applicable : Fin 6 → Bool) (met : Fin 6 → Bool) : Bool :=
  (List.finRange 6).all fun i => !applicable i || met i

/-- A newly constituted company needs only capacity a). -/
theorem new_company_only_needs_a (c : Company) (cand : Nat) (h : isNewCompany c cand = true) :
    generalAccess c cand = c.technicalAndManagement := by
  simp [generalAccess, h]

/-- The exemption is a cliff: same company, candidacy on day 90 vs day 91 after constitution. -/
theorem new_company_cliff (c : Company) (hA : c.technicalAndManagement = true)
    (hF : c.operatingLicence = false) :
    generalAccess c (c.constitutionDay + 90) = true ∧
    generalAccess c (c.constitutionDay + 91) = false := by
  simp [generalAccess, isNewCompany, newCompanyWindow, conditionsAtoF, hA, hF]

/-! ## Article 5 -/

/-- Facts of a technology project for art. 5. -/
structure TechProject where
  candidacyDay : Nat
  startDay : Nat              -- start of works other than land and feasibility studies
  ownFunds : Cents
  totalAssets : Cents
  resourcesAdequate : Bool    -- n.º 1 c)
  viabilityOrRelevance : Bool -- n.º 2 a)
  collaborationDefined : Bool -- n.º 2 b)
  policyRelevant : Bool       -- n.º 2 c)

/-- Source: DL 483-D/1988 [corpo] art. 5 n.º 1 a) (vigor 1991-05-19). Days after the candidacy before the project
may start (land acquisition and prior feasibility studies excepted). -/
def startWaitDays : Nat := 90

/-- Source: DL 483-D/1988 [corpo] art. 5 n.º 1 b) (vigor 1991-05-19). Own funds strictly above `pct` (regulation)
of total assets: `ownFunds * 100000 > totalAssets * pct`. -/
def ownFundsOk (p : TechProject) (pct : Rate) : Bool :=
  decide (p.totalAssets * pct < p.ownFunds * 100000)

/-- Source: DL 483-D/1988 [corpo] art. 5 n.º 1 e n.º 2 (vigor 1991-05-19). All conditions; n.º 2 applies to
projects of art. 4 n.º 1 (`art4n1`). -/
def techProjectOk (p : TechProject) (pct : Rate) (art4n1 : Bool) : Bool :=
  decide (p.candidacyDay + startWaitDays ≤ p.startDay) && ownFundsOk p pct && p.resourcesAdequate &&
  (!art4n1 || (p.viabilityOrRelevance && p.collaborationDefined && p.policyRelevant))

/-- "Superior a": own funds exactly at the percentage fail. -/
theorem ownFunds_equal_fails (p : TechProject) (pct : Rate)
    (h : p.ownFunds * 100000 = p.totalAssets * pct) : ownFundsOk p pct = false := by
  simp [ownFundsOk, h]

/-! ## Article 6 -/

/-- Expense classes of art. 6 n.º 1, amounts in cents. -/
structure TechExpenses where
  staff : Cents          -- a)
  current : Cents        -- b)
  subcontract : Cents    -- c)
  equipment : Cents      -- d)
  consultancy : Cents    -- e)
  patentFees : Cents     -- f), already restricted to the window

/-- Source: DL 483-D/1988 [corpo] art. 6 n.º 1 e) (vigor 1991-05-19). Ceiling on e): 20 % of the project total. -/
def consultancyCeiling : Rate := 20000

/-- Source: DL 483-D/1988 [corpo] art. 6 n.º 1 e) (vigor 1991-05-19). Reading A: e) counts only if it does not
exceed 20 % of the project total (all or nothing). -/
def consultancyA (x total : Cents) : Cents :=
  if x * 100000 ≤ total * consultancyCeiling then x else 0

/-- Source: DL 483-D/1988 [corpo] art. 6 n.º 1 e) (vigor 1991-05-19). Reading B: e) counts up to 20 % of the
project total (cap), floored to the cent. -/
def consultancyB (x total : Cents) : Cents :=
  if x * 100000 ≤ total * consultancyCeiling then x else total * consultancyCeiling / 100000

/-- Source: DL 483-D/1988 [corpo] art. 6 n.º 1 f) (vigor 1991-05-19). A patent fee paid on day `d` counts if before
industrial exploitation and within two years (730 days, years as 365 days) of `anchor`. -/
def patentFeeRelevant (d anchor exploitationStart : Nat) : Bool :=
  d < exploitationStart && anchor ≤ d && d ≤ anchor + 2 * 365

/-- Source: DL 483-D/1988 [corpo] art. 6 n.º 1 (vigor 1991-05-19). Relevant expenses under reading A or B of e). -/
def techRelevant (e : TechExpenses) (total : Cents) (capReading : Bool) : Cents :=
  e.staff + e.current + e.subcontract + e.equipment +
  (if capReading then consultancyB e.consultancy total else consultancyA e.consultancy total) + e.patentFees

/-- The readings coincide up to the ceiling and differ above it whenever the ceiling is at least one cent. -/
theorem ceilingReadingsDiffer6 (x total : Int) :
    (x * 100000 ≤ total * 20000 → consultancyA x total = consultancyB x total) ∧
    (total * 20000 < x * 100000 → 100000 ≤ total * 20000 →
      consultancyA x total = 0 ∧ 0 < consultancyB x total) := by
  refine ⟨fun h => by simp [consultancyA, consultancyB, consultancyCeiling, h], fun h h1 => ?_⟩
  have hn : ¬ (x * 100000 ≤ total * 20000) := by omega
  simp only [consultancyA, consultancyB, consultancyCeiling, hn, if_false]
  refine ⟨trivial, ?_⟩
  show (0:Int) < total * 20000 / 100000
  omega

/-! ## Article 9 -/

/-- Kinds of fixed asset relevant to art. 9 n.º 1 a). -/
inductive Asset9 where
  | land | buildingProductive | buildingOther | vehicle | furniture | socialEquipment
  | socialEquipmentRequiredByLaw | otherTangible
  deriving DecidableEq, Repr

/-- Source: DL 483-D/1988 [corpo] art. 9 n.º 1 a) e n.º 2 (vigor 1900-01-01). Whether a tangible asset kind is
relevant (vehicles subject to the ceiling separately); land only for extractive concessions (n.º 2). -/
def asset9Relevant (k : Asset9) (extractiveLand : Bool) : Bool :=
  match k with
  | .land => extractiveLand
  | .buildingOther | .furniture | .socialEquipment => false
  | _ => true

/-- Source: DL 483-D/1988 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Used equipment counts only in exceptional,
justified cases on request. -/
def usedEquipmentRelevant (used exceptionalJustified requested : Bool) : Bool :=
  !used || (exceptionalJustified && requested)

/-- Source: DL 483-D/1988 [corpo] art. 9 n.º 1 b) (vigor 1900-01-01). A study counts unless concluded more than one
year (365 days) before the candidacy. -/
def studyRelevant (concluded cand : Nat) : Bool :=
  decide (cand ≤ concluded + 365)

/-- Source: DL 483-D/1988 [corpo] art. 9 n.º 1 a) 3) (vigor 1900-01-01). Naive reading: vehicles admitted up to 20 %
of the gross total `O + V`. -/
def vehicleNaive (O V : Cents) : Cents := min V ((O + V) * 20 / 100)

/-- Source: DL 483-D/1988 [corpo] art. 9 n.º 1 a) 3) (vigor 1900-01-01). Self-consistent reading: the admitted
vehicle amount `v` must be at most 20 % of the relevant total `O + v`, i.e. `v ≤ O / 4`. -/
def vehicleSelfConsistent (O V : Cents) : Cents := min V (O / 4)

theorem vehicleSelfConsistent_ok (O V : Int) (hO : 0 ≤ O) (hV : 0 ≤ V) :
    vehicleSelfConsistent O V ≤ V ∧ 0 ≤ vehicleSelfConsistent O V ∧
    vehicleSelfConsistent O V * 100 ≤ (O + vehicleSelfConsistent O V) * 20 := by
  show min V (O / 4) ≤ V ∧ 0 ≤ min V (O / 4) ∧ min V (O / 4) * 100 ≤ (O + min V (O / 4)) * 20
  rw [Int.min_def]
  split <;> omega

/-- The naive reading can admit vehicles above 20 % of the relevant total. -/
theorem vehicleNaive_can_exceed :
    let v := vehicleNaive 100 100
    (100 + v) * 20 < v * 100 := by
  decide

/-! ## Article 12 -/

/-- Source: DL 483-D/1988 [corpo] art. 12 n.º 1 c) (vigor 1991-05-19). Ceiling on quality-management consultancy:
25 % of the project total. -/
def qualityConsultancyCeiling : Rate := 25000

/-- Source: DL 483-D/1988 [corpo] art. 12 n.º 1 c) (vigor 1991-05-19). Admitted consultancy, reading A (all or
nothing) or B (cap). -/
def qualityConsultancy (x total : Cents) (capReading : Bool) : Cents :=
  if x * 100000 ≤ total * qualityConsultancyCeiling then x
  else if capReading then total * qualityConsultancyCeiling / 100000 else 0

/-- Source: DL 483-D/1988 [corpo] art. 12 n.º 1 e n.º 2 (vigor 1991-05-19). Relevant applications: machinery and
IT (excluding used goods unless justified on request) plus the admitted consultancy. -/
def qualityRelevant (machinery it consult total : Cents) (used exceptionalJustified requested capReading : Bool) :
    Cents :=
  (if usedEquipmentRelevant used exceptionalJustified requested then machinery + it else 0) +
  qualityConsultancy consult total capReading

/-- The 25 % ceiling of art. 12 is looser than the 20 % of art. 6: an item at 25 % passes 12 and fails 6 (A). -/
theorem quality_vs_tech_ceiling :
    qualityConsultancy 25 100 false = 25 ∧ consultancyA 25 100 = 0 := by decide

/-! ## Article 14 -/

/-- Source: DL 483-D/1988 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Maximum days between acquisition and candidacy. -/
def equipmentAcquisitionDays : Nat := 30

/-- Source: DL 483-D/1988 [corpo] art. 14 (vigor 1900-01-01). One-off equipment access: human means, acquisition
not more than 30 days before the candidacy (later acquisition is fine), no serious environmental implication. -/
def equipmentAccess (humanMeans seriousEnvImpact : Bool) (acquired cand : Nat) : Bool :=
  humanMeans && decide (cand ≤ acquired + equipmentAcquisitionDays) && !seriousEnvImpact

/-! ## Article 18 -/

/-- The subsystem (subcapítulo / art. 1 n.º 4 alínea) of a project. -/
inductive Track where
  | technology   -- a), subcapítulo I
  | innovation   -- b), subcapítulo II
  | quality      -- c), subcapítulo III
  | equipment    -- d), subcapítulo IV
  deriving DecidableEq, Repr

inductive Body where
  | iapmei | lneti | iapmeiBoard | minister
  deriving DecidableEq, Repr

/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 6 (vigor 1991-05-19). Who analyses: LNETI for technology projects,
unless special institutional incompatibility, otherwise IAPMEI. -/
def analyst (t : Track) (incompatibility : Bool) : Body :=
  if t = .technology && !incompatibility then .lneti else .iapmei

/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 2 e n.º 7 (vigor 1991-05-19). Who decides: IAPMEI board for one-off
equipment, otherwise the Minister (after the comissão de selecção). -/
def decider (t : Track) : Body :=
  if t = .equipment then .iapmeiBoard else .minister

/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 8 (vigor 1991-05-19). Days for the promoter's counter-allegations. -/
def allegationDays : Nat := 30
/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 8 (vigor 1991-05-19). Days for IAPMEI to forward them to the comissão. -/
def forwardAllegationDays : Nat := 30
/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 8 (vigor 1991-05-19). Days for the comissão to submit to the Minister. -/
def commissionAllegationDays : Nat := 15

/-- Source: DL 483-D/1988 [corpo] art. 18 n.º 8 (vigor 1991-05-19). Latest days: allegations, IAPMEI submission and
comissão submission, counted from the communication of the unfavourable opinion (day `n`), each period running from
the end of the previous one when the promoter uses its full period, or from the actual allegation day `a`. -/
def allegationTimeline (n a : Nat) : Option (Nat × Nat × Nat) :=
  if a ≤ n + allegationDays then
    some (a, a + forwardAllegationDays, a + forwardAllegationDays + commissionAllegationDays)
  else none   -- late allegations: outside the n.º 8 procedure

theorem allegation_max_span (n a : Nat) (h : a ≤ n + 30) :
    ∃ x y, allegationTimeline n a = some (a, x, y) ∧ y ≤ n + 75 := by
  refine ⟨a + 30, a + 30 + 15, ?_, ?_⟩
  · simp [allegationTimeline, allegationDays, forwardAllegationDays, commissionAllegationDays, h]
  · omega

/-! ## Article 20 -/

/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 1 (vigor 1991-05-19). Instruction period of the collaborating entities. -/
def instructionDays : Nat := 60
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 2 (vigor 1991-05-19). Days for IAPMEI to send a technology project to LNETI. -/
def forwardToLnetiDays : Nat := 5
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 2 (vigor 1991-05-19). LNETI opinion period. -/
def lnetiDays : Nat := 60
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 3 (vigor 1991-05-19). Working days for the promoter's clarifications. -/
def clarificationWorkingDays : Nat := 10
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 5 (vigor 1991-05-19). Working days for the ICEP information. -/
def icepWorkingDays : Nat := 10
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 6 (vigor 1991-05-19). Days after entry for the decision proposal. -/
def proposalDays : Nat := 60
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 7 (vigor 1991-05-19). Decision period of the IAPMEI board (art. 1 n.º 4 d)). -/
def boardDecisionDays : Nat := 30
/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 8 (vigor 1991-05-19). Comissão de selecção period from the proposal. -/
def commissionDays : Nat := 15

/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 3 (vigor 1991-05-19). Outcome of a clarification request: the
candidacy is deemed withdrawn if no reply within 10 working days, unless the failure is not imputable to the promoter. -/
def deemedWithdrawn (replyWorkingDays : Option Nat) (notImputable : Bool) : Bool :=
  match replyWorkingDays with
  | some w => decide (clarificationWorkingDays < w) && !notImputable
  | none => !notImputable

/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 6 e n.º 3 (vigor 1991-05-19). Proposal deadline (day) from entry
`e`, extended by the `susp` days of the promoter's reply period. -/
def proposalDeadline (e susp : Nat) : Nat := e + proposalDays + susp

/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 7 e n.º 8 (vigor 1991-05-19). Decision-stage deadline after the proposal
day `p`: 30 days for the IAPMEI board (one-off equipment) or 15 days for the comissão to submit to the Minister. -/
def decisionStageDeadline (t : Track) (p : Nat) : Nat :=
  if t = .equipment then p + boardDecisionDays else p + commissionDays

/-- Source: DL 483-D/1988 [corpo] art. 20 n.º 2 (vigor 1991-05-19). Latest LNETI opinion day if its 60 days run
from its receipt `r` of the file, which IAPMEI must send within 5 days of entry `e`. -/
def lnetiDeadlineFromReceipt (e r : Nat) : Option Nat :=
  if r ≤ e + forwardToLnetiDays then some (r + lnetiDays) else none

/-- Read with LNETI's 60 days counted from its receipt, a fully lawful use of n.º 2 periods ends after the n.º 6
deadline (no suspension). -/
theorem lneti_window_overruns_proposal_deadline (e : Nat) :
    lnetiDeadlineFromReceipt e (e + 5) = some (e + 65) ∧ proposalDeadline e 0 < e + 65 := by
  simp [lnetiDeadlineFromReceipt, proposalDeadline, forwardToLnetiDays, lnetiDays, proposalDays]

/-! ## Article 23 -/

/-- Readings of the 30-day period of art. 23 n.º 1. -/
inductive PaymentReading where
  | paymentWithin30   -- IAPMEI pays within 30 days of the documents
  | documentsWithin30 -- the promoter presents documents within 30 days of completion
  deriving DecidableEq, Repr

/-- Source: DL 483-D/1988 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The day by which the 30-day period ends: from
the documents `docs` (payment reading) or from completion `done` (presentation reading). -/
def paymentPeriodEnd (r : PaymentReading) (done docs : Nat) : Nat :=
  match r with
  | .paymentWithin30 => docs + 30
  | .documentsWithin30 => done + 30

/-- Source: DL 483-D/1988 [corpo] art. 23 n.º 1 e n.º 2 (vigor 1900-01-01). Payable portions: the main incentive after
completion with documents; the job component of art. 3 n.º 3 only on proof of Social Security registration. -/
def payable (main jobs : Cents) (completed docsPresented ssProof : Bool) : Cents :=
  (if completed && docsPresented then main else 0) + (if ssProof then jobs else 0)

/-- Source: DL 483-D/1988 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Waiting-list order: by entry date (earlier first). -/
def waitlistInsert (entry : Nat) : List Nat → List Nat
  | [] => [entry]
  | x :: xs => if entry < x then entry :: x :: xs else x :: waitlistInsert entry xs

theorem mem_waitlistInsert (e z : Nat) (l : List Nat) (h : z ∈ waitlistInsert e l) : z = e ∨ z ∈ l := by
  induction l with
  | nil => simp [waitlistInsert] at h; exact Or.inl h
  | cons x xs ih =>
    unfold waitlistInsert at h
    split at h
    · simpa using h
    · simp at h
      rcases h with h | h
      · exact Or.inr (by simp [h])
      · rcases ih h with h' | h'
        · exact Or.inl h'
        · exact Or.inr (List.mem_cons_of_mem _ h')

/-- Inserting by entry date keeps the waiting list in chronological order. -/
theorem waitlistInsert_sorted (e : Nat) (l : List Nat) (h : l.Pairwise (· ≤ ·)) :
    (waitlistInsert e l).Pairwise (· ≤ ·) := by
  induction l with
  | nil => simp [waitlistInsert]
  | cons x xs ih =>
    rw [List.pairwise_cons] at h
    unfold waitlistInsert
    split
    · rename_i hlt
      refine List.Pairwise.cons ?_ (List.Pairwise.cons h.1 h.2)
      intro y hy
      simp at hy
      rcases hy with rfl | hy
      · omega
      · have := h.1 y hy; omega
    · rename_i hge
      refine List.Pairwise.cons ?_ (ih h.2)
      intro y hy
      rcases mem_waitlistInsert e y xs hy with rfl | hy'
      · omega
      · exact h.1 y hy'

/-! ## Article 29 -/

/-- Source: DL 483-D/1988 [corpo] art. 29 n.º 3 (vigor 1991-05-19). Minimum years jobs created must be kept. -/
def jobKeepYears : Nat := 4

/-- Facts for art. 29. -/
structure Beneficiary where
  track : Track
  onSchedule : Bool          -- n.º 1 a)
  objectivesMet : Bool       -- n.º 1 b)
  disposedAssets : Bool      -- n.º 2: locou, alienou ou onerou bens do projecto
  priorAuthorisation : Bool  -- n.º 2: autorização prévia do IAPMEI
  objectivesReachedBeforeDisposal : Bool
  jobComponent : Bool        -- received the art. 3 n.º 3 component
  jobsKeptYears : Nat

/-- Source: DL 483-D/1988 [corpo] art. 29 (vigor 1991-05-19). Breach of the promoter's obligations: n.º 1 except
for one-off equipment (art. 1 n.º 4 d)); n.º 2 for all; n.º 3 for recipients of the job component. -/
def breach29 (b : Beneficiary) : Bool :=
  (b.track != .equipment && (!b.onSchedule || !b.objectivesMet)) ||
  (b.disposedAssets && !b.priorAuthorisation && !b.objectivesReachedBeforeDisposal) ||
  (b.jobComponent && decide (b.jobsKeptYears < jobKeepYears))

/-- One-off equipment beneficiaries are bound by the disposal ban until objectives are reached, though they have no
duty to reach them: missed objectives are no breach, but unauthorised disposal stays one indefinitely. -/
theorem disposalBan_no_end (b : Beneficiary) (h : b.track = .equipment) (hj : b.jobComponent = false) :
    breach29 b = (b.disposedAssets && !b.priorAuthorisation && !b.objectivesReachedBeforeDisposal) := by
  simp [breach29, h, hj]

/-! ## Article 31 -/

/-- Grounds of art. 31 n.º 1. -/
structure TerminationFacts where
  objectivesFailed : Bool
  imputableToPromoter : Bool
  legalTaxDefault : Bool
  falseInformation : Bool
  ministerAuthorised : Bool

/-- Source: DL 483-D/1988 [corpo] art. 31 n.º 1 (vigor 1900-01-01). IAPMEI may terminate, with the Minister's prior
authorisation, on a) imputable failure, b) late legal or tax obligations, c) false information. -/
def mayTerminate (f : TerminationFacts) : Bool :=
  f.ministerAuthorised &&
  ((f.objectivesFailed && f.imputableToPromoter) || f.legalTaxDefault || f.falseInformation)

/-- Source: DL 483-D/1988 [corpo] art. 31 n.º 2 e n.º 4 (vigor 1900-01-01). Days after notification to refund. -/
def refundDays : Nat := 60

/-- Source: DL 483-D/1988 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Refund: received amount plus simple interest at
the reference rate in force at notification, over `days` days (period not stated), in units of 10⁻⁵ cent. -/
def refundAmount (received : Cents) (refRate : Rate) (days : Nat) : Int :=
  received * 100000 + received * refRate * days / 365

/-- Source: DL 483-D/1988 [corpo] art. 31 n.º 5 (vigor 1900-01-01). Years of candidacy bar after false information. -/
def barYears : Nat := 5

/-- Source: DL 483-D/1988 [corpo] art. 31 n.º 5 (vigor 1900-01-01). May the company apply on day `d`? Barred for
five years (5 × 365 days, from `start`) after termination on ground c), unless the Minister expressly authorises on a
justified request with a favourable IAPMEI opinion. -/
def mayApply (terminatedForFalseInfo : Bool) (start d : Nat)
    (ministerAuth justifiedRequest iapmeiFavourable : Bool) : Bool :=
  !terminatedForFalseInfo || decide (start + barYears * 365 ≤ d) ||
  (ministerAuth && justifiedRequest && iapmeiFavourable)

/-- Ground a) requires imputability; grounds b) and c) do not. -/
theorem ground_a_needs_imputability (f : TerminationFacts)
    (hb : f.legalTaxDefault = false) (hc : f.falseInformation = false) (hi : f.imputableToPromoter = false) :
    mayTerminate f = false := by
  simp [mayTerminate, hb, hc, hi]

/-- Without the three-part exception, the bar holds for the whole five years. -/
theorem bar_holds (start d : Nat) (h : d < start + 5 * 365) (j : Bool) :
    mayApply true start d false j true = false ∧ mayApply true start d true false true = false := by
  simp [mayApply, barYears]
  omega

end Law.Acts.DL_483_D_1988.P007
