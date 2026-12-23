import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# Lei 73/2020 (Lei Orgânica do Banco de Portugal, republished annex): reserves, coimas, State-credit
# exceptions, board appointment and functioning, audit and consultative councils, accounts

## Articles formalized (text from `data/dre.sqlite3`, all `Lei 73/2020 [anexo]`)
* art. 5: legal reserve fed by 10 % of each year's result (n.º 1); other reserves at the board's
  discretion (n.º 2, Bool input).
* art. 10: three coima frames (n.º 1 a)-c)) by kind of agent; cumulative liability of the employer /
  legal person (n.º 2); attempt and negligence punishable (n.º 3).
* art. 19: exceptions to the art. 18 ban on credit to the State: a) credit institutions and financial
  companies, b) IMF obligations, c) coins held up to 10 % of coins in circulation ("na parte em que").
* art. 27: blackout window for designation (n.º 5), 40 % gender floor rounded to nearest unit (n.º 6),
  three-year / 2 % incompatibilities (n.º 8), cooling-off before re-designation (n.º 9), mid-mandate
  promotion (n.º 10).
* art. 30: the governor's own competence when the board cannot meet (n.º 1) and the presumption (n.º 2).
* art. 33: board composition 1 + (1..2) + (3..5); five-year mandate renewable once (n.º 2); dismissal only
  on the ESCB-statute grounds (n.º 3, Bool input); other causes of termination (n.º 6).
* art. 36: weekly ordinary meetings unless waived unanimously on the governor's proposal (n.º 1 a));
  quorum of an absolute majority of members in office, excluding those away on service or ill
  (n.ºs 2-3); simple majority of those present, no abstentions (n.º 4).
* art. 42: audit council three-year mandate renewable once.
* art. 44: audit council monthly meeting, quorum, majority, remuneration with no variable component.
* art. 47: consultative council composition and the three-year mandate of the al. c) members.
* art. 52: operating budget communicated by 30 November of the previous year.
* art. 53: computation of the result (n.º 1) and its 10 % / 10 % / remainder distribution (n.º 2).
* art. 54: accounts by 31 March, tacit approval 30 days after receipt, publication within 30 days.

## Triaged
* art. 65: transitional rule spent on 2002-02-28 (`superseded`).

## Modelling choices and readings
* Money in cents; 10 % = 10000 milli-percent; shares of the result kept exact (units of 10⁻⁵ cent).
* Art. 53: the distribution is applied to a positive result; for a zero or negative result the text
  states no rule and nothing is distributed (an assumption, recorded in `art53Distribution`).
* Art. 54 "30 dias" are counted as calendar days with `Date.addDays` (the article states no counting rule).
* Art. 27 n.º 5 "seis meses anteriores ao fim da legislatura" uses Código Civil art. 279 c),
  counted back from that end (`Law.Prazos.mesesAntes`), the corresponding day included; the second
  window (convocation of elections or dismissal of the Government until the investiture) is given
  as two dates.
* Art. 27 n.º 6 "arredondada ... à unidade mais próxima": half-units round up (never reached for board
  sizes 5-8, see `art27_6_floor_table`).
* Mandates are counted in whole months (art. 33 n.º 2: 60 months).
* Art. 44 uses the audit council's size and the president's casting vote from art. 41 (outside the
  batch), defined locally with their own `Source:` lines.
* Judgment facts ("interesses sérios", "motivo justificado", "incompatíveis", "idoneidade") are Bool inputs.

## Findings
* Art. 27 n.º 10: depends on the reading. «No decurso dos respetivos mandatos», members may be
  designated governor «pelo período remanescente do mandato inicial, não podendo, no caso da
  designação para as funções de governador, este período ser inferior a cinco anos». A mandate lasts
  five years (art. 33 n.º 2), so the remaining period is always under five years
  (`art27_10_remaining_lt_five`).
  - The period («este período») is the remaining period of the initial five-year mandate
    (`art27_10Literal`): the governor branch can never be satisfied
    (`art27_10_literal_governor_impossible`), and the rule for promotion to governor is void.
  - The period as governor is extended to at least five years (`art27_10Extended`): every
    mid-mandate promotion is possible (`art27_10_readings_differ`). No defect.

## Notes (not findings)
* Art. 5 n.º 1 and art. 53 n.º 2 a) both set the legal reserve at 10 % of the result; they agree
  (`art5_agrees_art53`).
* Art. 10 a) and c): the individual's maximum (3500 €) exceeds the legal person's minimum (3000 €);
  the frames overlap (`art10_frames_overlap_ac`), which is ordinary drafting.
* Art. 36: since members away on service or ill are not "em exercício", the quorum can fall to a
  single member (`art36_quorum_can_be_one`); deliberate by n.º 3. With no casting vote for the governor,
  a tie among those present means no deliberation (`art36_tie_fails`), unlike the audit council
  (art. 41 n.º 2).
* Art. 9 n.º 2 still refers to escudo notes; harmless.
* Art. 44 n.º 4 points to art. 38 (minutes); not modelled.

## Left out
Competence of the Bank to process coimas and subsidiary RGCO (art. 10 n.ºs 4-5), the content of the
reserves of art. 5 n.º 2, art. 54 n.ºs 4-7 (information to Parliament, exemptions from Tribunal de
Contas control), art. 27 n.ºs 1-4 and 7 (qualities and procedure), art. 47 n.º 4 (invitees without vote).
-/

namespace Law.Acts.Lei_73_2020.P007
open Law Law.Civil.GeralObrigacoes
open Law.Prazos (mesesAntes)

/-! ## Art. 53 and art. 5 — result and reserves -/

/-- Source: Lei 73/2020 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Result of the year: income and other
gains minus a) operating costs, b) provisions and the special gold reserve, c) pension-fund endowments,
d) extraordinary losses. -/
def art53Result (income opCosts provisions pensionFund extraordinary : Cents) : Cents :=
  income - opCosts - provisions - pensionFund - extraordinary

/-- 10 % in milli-percent. -/
def tenPercent : Rate := 10000

/-- Source: Lei 73/2020 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Distribution of a positive result
(units of 10⁻⁵ cent): a) 10 % legal reserve, b) 10 % other reserves decided by the board, c) the
remainder to the State as dividends or to other reserves (approval of the Finance Minister on the
board's proposal). Nothing is distributed for a non-positive result (the text is silent). -/
def art53Distribution (result : Cents) : Int × Int × Int :=
  if result > 0 then
    (scaled result tenPercent, scaled result tenPercent, scaled result 100000 - 2 * scaled result tenPercent)
  else (0, 0, 0)

/-- Source: Lei 73/2020 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Transfer to the legal reserve
(no upper limit): 10 % of the year's result computed under art. 53. -/
def art5LegalReserveTransfer (result : Cents) : Int :=
  if result > 0 then scaled result tenPercent else 0

/-- Source: Lei 73/2020 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Other reserves and provisions are
at the board's discretion: they exist iff the board creates them. -/
def art5OtherReserve (boardCreates : Bool) : Bool := boardCreates

theorem art5_agrees_art53 (r : Cents) : art5LegalReserveTransfer r = (art53Distribution r).1 := by
  unfold art5LegalReserveTransfer art53Distribution; split <;> rfl

/-- The three shares exhaust the (positive) result, and the State/other share is 80 %. -/
theorem art53_shares_sum (r : Cents) (h : r > 0) :
    let d := art53Distribution r
    d.1 + d.2.1 + d.2.2 = scaled r 100000 ∧ d.2.2 = scaled r 80000 := by
  simp only [art53Distribution, if_pos h, scaled, tenPercent]
  constructor <;> omega

/-! ## Art. 10 — coimas -/

inductive Agent | singular | coletiva
  deriving DecidableEq, Repr

inductive Art10Offence
  | a  -- art. 8 n.º 1 (retention of counterfeit notes by credit institutions)
  | b  -- art. 8 n.º 2 (other currency-exchange entities)
  | c  -- art. 9 n.ºs 1-3 (reproduction of notes)
  deriving DecidableEq, Repr

/-- Source: Lei 73/2020 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents
by offence and kind of agent; applies only when the act is not a criminal offence. -/
def art10Frame : Art10Offence → Agent → Cents × Cents
  | .a, .singular => (150000, 350000)
  | .a, .coletiva => (300000, 3500000)
  | .b, .singular => (100000, 300000)
  | .b, .coletiva => (250000, 2500000)
  | .c, .singular => (200000, 350000)
  | .c, .coletiva => (300000, 3000000)

/-- Source: Lei 73/2020 [anexo] art. 10 n.ºs 1 e 3 (vigor 1900-01-01). A contraordenação exists when
the act is not a crime; attempt and negligence are punishable as well as completed intentional acts. -/
def art10Punishable (isCrime completed attempt negligent : Bool) : Bool :=
  !isCrime && (completed || attempt || negligent)

/-- Source: Lei 73/2020 [anexo] art. 10 n.º 2 (vigor 1900-01-01). When an individual commits the
offence as employee, organ member or representative, the employer / legal person / principal may be
held liable cumulatively. -/
def art10CumulativeLiabilityPossible (agent : Agent) (actsForAnother : Bool) : Bool :=
  agent == .singular && actsForAnother

theorem art10_frames_wellformed (o : Art10Offence) (g : Agent) :
    (art10Frame o g).1 < (art10Frame o g).2 := by
  cases o <;> cases g <;> decide

theorem art10_coletiva_dominates (o : Art10Offence) :
    (art10Frame o .singular).1 < (art10Frame o .coletiva).1 ∧
    (art10Frame o .singular).2 < (art10Frame o .coletiva).2 := by
  cases o <;> decide

/-- In a) and c) the individual's maximum exceeds the legal person's minimum. -/
theorem art10_frames_overlap_ac :
    (art10Frame .a .coletiva).1 < (art10Frame .a .singular).2 ∧
    (art10Frame .c .coletiva).1 < (art10Frame .c .singular).2 ∧
    (art10Frame .b .singular).2 ≥ (art10Frame .b .coletiva).1 := by decide

/-! ## Arts. 18-19 — credit to the State and its exceptions -/

inductive StateFinancing
  | creditInstitution   -- a) credit institutions / financial companies, even publicly owned
  | imfObligations      -- b) financing State obligations to the IMF
  | coinHolding         -- c) holding State-issued coins credited to the State
  | other               -- anything else caught by art. 18
  deriving DecidableEq, Repr

/-- Source: Lei 73/2020 [anexo] art. 18 n.ºs 1-2 (vigor 1900-01-01). The ban that art. 19 qualifies:
overdrafts or other credit to, guarantees of, or direct purchase of debt of the State and the public
entities listed. -/
def art18Banned (toPublicEntity creditGuaranteeOrDirectPurchase : Bool) : Bool :=
  toPublicEntity && creditGuaranteeOrDirectPurchase

/-- Source: Lei 73/2020 [anexo] art. 19 (vigor 1900-01-01). Part of an operation still caught by the
art. 18 ban, in tenths of a cent (exact): a) and b) are fully exempt; c) coins are exempt only «na parte
em que o seu montante não exceda 10 %» of the coins in circulation, the excess stays banned; anything
else is banned in full. -/
def art19BannedTenths (kind : StateFinancing) (amount coinsInCirculation : Cents) : Int :=
  match kind with
  | .creditInstitution => 0
  | .imfObligations => 0
  | .coinHolding => max 0 (amount * 10 - coinsInCirculation)
  | .other => amount * 10

/-- Coin holdings are wholly exempt exactly up to 10 % of circulation. -/
theorem art19_coins_exempt_iff (amount circ : Cents) :
    art19BannedTenths .coinHolding amount circ = 0 ↔ amount * 10 ≤ circ := by
  unfold Cents at *
  simp only [art19BannedTenths, Int.max_def]
  split <;> constructor <;> intro h <;> omega

/-- The banned part of a coin holding never exceeds the holding, and grows with it. -/
theorem art19_coins_mono (a b circ : Cents) (h : a ≤ b) (ha : 0 ≤ a) (hc : 0 ≤ circ) :
    art19BannedTenths .coinHolding a circ ≤ art19BannedTenths .coinHolding b circ ∧
    art19BannedTenths .coinHolding a circ ≤ a * 10 := by
  unfold Cents at *
  simp only [art19BannedTenths, Int.max_def]
  split <;> split <;> constructor <;> omega

/-! ## Art. 33 — board composition and mandate -/

/-- Source: Lei 73/2020 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Valid composition: the governor,
one or two vice-governors and three to five administrators. -/
def art33ValidBoard (vices admins : Nat) : Bool :=
  1 ≤ vices && vices ≤ 2 && 3 ≤ admins && admins ≤ 5

def boardSize (vices admins : Nat) : Nat := 1 + vices + admins

/-- Source: Lei 73/2020 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Mandate of five years (in months). -/
def art33MandateMonths : Nat := 60

/-- Source: Lei 73/2020 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Renewable once, for an equal period,
by Council of Ministers resolution: allowed only for a first mandate. -/
def art33MayRenew (mandatesServed : Nat) (resolution : Bool) : Bool :=
  mandatesServed == 1 && resolution

/-- Source: Lei 73/2020 [anexo] art. 33 n.ºs 3 e 6 (vigor 1900-01-01). Office ends by dismissal (only on
the grounds of art. 14 n.º 2 of the ESCB/ECB Statute, by resolution), end of mandate, permanent incapacity,
resignation or incompatibility. -/
def art33OfficeEnds (escbGround dismissalResolution mandateEnded incapacity resignation
    incompatibility : Bool) : Bool :=
  (escbGround && dismissalResolution) || mandateEnded || incapacity || resignation || incompatibility

theorem art33_size_bounds (v a : Nat) (h : art33ValidBoard v a = true) :
    5 ≤ boardSize v a ∧ boardSize v a ≤ 8 := by
  simp [art33ValidBoard] at h; unfold boardSize; omega

theorem art33_no_dismissal_without_ground (r : Bool) :
    art33OfficeEnds false r false false false false = false := by cases r <;> rfl

/-! ## Art. 27 — designation of board members -/

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 5 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Designation (or proposal) is barred in the six months before
the end of the legislature, and between the convocation of elections or the Government's dismissal
(`windowStart`) and the investiture of the new Government (`investiture`). -/
def art27n5Barred (d legislatureEnd : Date) (windowStart investiture : Option Date) : Bool :=
  (decide (mesesAntes legislatureEnd 6 ≤ d) && decide (d ≤ legislatureEnd)) ||
  (match windowStart, investiture with
   | some s, some i => decide (s ≤ d) && decide (d < i)
   | some s, none => decide (s ≤ d)
   | _, _ => false)

/-- Legislature ending on 31 August: the bar starts on 28 February. For one ending on 15 September,
it starts on 15 March. -/
example :
    art27n5Barred ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ none none = true ∧
    art27n5Barred ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ none none = false ∧
    art27n5Barred ⟨2026, 3, 15⟩ ⟨2026, 9, 15⟩ none none = true := by decide

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 6 (vigor 1900-01-01). Minimum number of board members of
each sex: 40 % of the board, rounded to the nearest unit. -/
def art27_6MinPerSex (n : Nat) : Nat := (4 * n + 5) / 10

def art27_6Complies (n women : Nat) : Bool :=
  decide (art27_6MinPerSex n ≤ women) && decide (art27_6MinPerSex n ≤ n - women) && decide (women ≤ n)

theorem art27_6_floor_table :
    art27_6MinPerSex 5 = 2 ∧ art27_6MinPerSex 6 = 2 ∧ art27_6MinPerSex 7 = 3 ∧ art27_6MinPerSex 8 = 3 := by
  decide

/-- The gender floor can always be met by a board of valid size. -/
theorem art27_6_feasible (v a : Nat) (h : art33ValidBoard v a = true) :
    art27_6Complies (boardSize v a) (art27_6MinPerSex (boardSize v a)) = true := by
  have hs := art33_size_bounds v a h
  have : boardSize v a = 5 ∨ boardSize v a = 6 ∨ boardSize v a = 7 ∨ boardSize v a = 8 := by omega
  rcases this with h5 | h6 | h7 | h8
  · rw [h5]; decide
  · rw [h6]; decide
  · rw [h7]; decide
  · rw [h8]; decide

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 8 a) e b) (vigor 1900-01-01). Barred: in the three years
before designation (or at designation) a member of the corporate bodies, provider of activities or
services (paid or not), or holder of ≥ 2 % of the capital (`stakeMilliPct` in milli-percent) of a
supervised entity (or SSM-supervised, or its controlling/controlled group) or an audit/consultancy firm. -/
def art27_8Barred (monthsSinceLink : Option Nat) (organOrActivity : Bool) (stakeMilliPct : Rate)
    (supervisedOrAuditConsultancy : Bool) : Bool :=
  supervisedOrAuditConsultancy &&
  (organOrActivity || decide (stakeMilliPct ≥ 2000)) &&
  (match monthsSinceLink with
   | none => false
   | some m => decide (m ≤ 36))

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 9 (vigor 1900-01-01). Re-designation to the board needs a
gap between cessation and designation at least equal to the period of effective exercise (months). -/
def art27_9MayRedesignate (monthsServed gapMonths : Nat) : Bool := decide (monthsServed ≤ gapMonths)

inductive Promotion | toGovernor | toViceGovernor
  deriving DecidableEq, Repr

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 10 (vigor 1900-01-01). Literal reading: a member designated
during the mandate serves the remaining period of the initial mandate; for governor that period may not
be under five years (60 months). `elapsed` months of the mandate have run. -/
def art27_10Literal (p : Promotion) (elapsed : Nat) : Option Nat :=
  let remaining := art33MandateMonths - elapsed
  match p with
  | .toGovernor => if remaining ≥ 60 then some remaining else none
  | .toViceGovernor => some remaining

/-- Source: Lei 73/2020 [anexo] art. 27 n.º 10 (vigor 1900-01-01). Alternative reading: the period as
governor is the remaining period, extended to at least five years. -/
def art27_10Extended (p : Promotion) (elapsed : Nat) : Option Nat :=
  let remaining := art33MandateMonths - elapsed
  match p with
  | .toGovernor => some (max remaining 60)
  | .toViceGovernor => some remaining

/-- "No decurso dos respetivos mandatos": `0 < elapsed < 60`. The remaining period is always under
five years. Finding that depends on the reading: if art. 27 n.º 10 requires that very period to be
of at least five years, no member can be designated governor
(`art27_10_literal_governor_impossible`). If the period is extended to five years
(`art27_10Extended`), there is no defect: see `art27_10_readings_differ`. -/
theorem art27_10_remaining_lt_five (elapsed : Nat) (h : 0 < elapsed) :
    art33MandateMonths - elapsed < 60 := by unfold art33MandateMonths; omega

theorem art27_10_literal_governor_impossible (elapsed : Nat) (h : 0 < elapsed) :
    art27_10Literal .toGovernor elapsed = none := by
  simp only [art27_10Literal, art33MandateMonths]
  rw [if_neg (by omega)]

theorem art27_10_readings_differ (elapsed : Nat) (h : 0 < elapsed) :
    art27_10Literal .toGovernor elapsed = none ∧ art27_10Extended .toGovernor elapsed = some 60 := by
  refine ⟨art27_10_literal_governor_impossible elapsed h, ?_⟩
  simp only [art27_10Extended, art33MandateMonths]
  congr 1; omega

/-! ## Art. 30 — governor's own competence -/

/-- Source: Lei 73/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). The governor may perform board acts
alone if serious interests of the country or the Bank are at risk and the board cannot meet (urgency,
lack of quorum or another justified reason). -/
def art30GovernorMayAct (seriousRisk urgency noQuorum otherJustified : Bool) : Bool :=
  seriousRisk && (urgency || noQuorum || otherJustified)

/-- Source: Lei 73/2020 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Towards third parties, the governor's
signature invoking n.º 1 creates a presumption that the board could not meet. -/
def art30PresumedImpossible (signatureInvokingN1 : Bool) : Bool := signatureInvokingN1

/-! ## Art. 36 — board meetings and deliberations -/

/-- Source: Lei 73/2020 [anexo] art. 36 n.º 3 (vigor 1900-01-01). Members in office: those not away
on service outside the seat nor ill. -/
def art36InOffice (members awayOnService ill : Nat) : Nat := members - awayOnService - ill

/-- Source: Lei 73/2020 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Quorum: absolute majority of the
members in office. -/
def art36Quorum (inOffice present : Nat) : Bool := decide (2 * present > inOffice)

/-- Source: Lei 73/2020 [anexo] art. 36 n.º 4 (vigor 1900-01-01). Adopted by a majority of the votes of
those present; no abstentions (every present member votes for or against). -/
def art36Adopted (inOffice votesFor votesAgainst : Nat) : Bool :=
  art36Quorum inOffice (votesFor + votesAgainst) && decide (votesFor > votesAgainst)

/-- Source: Lei 73/2020 [anexo] art. 36 n.º 1 a) (vigor 1900-01-01). Weekly ordinary meeting required
unless the governor proposes otherwise and all members in office accept. -/
def art36WeeklyRequired (governorProposesWaiver : Bool) (inOffice accepting : Nat) : Bool :=
  !(governorProposesWaiver && accepting == inOffice)

theorem art36_tie_fails (inOffice k : Nat) : art36Adopted inOffice k k = false := by
  simp [art36Adopted]

theorem art36_quorum_can_be_one :
    art36InOffice 8 4 3 = 1 ∧ art36Adopted (art36InOffice 8 4 3) 1 0 = true := by decide

/-! ## Arts. 41, 42, 44 — audit council -/

/-- Source: Lei 73/2020 [anexo] art. 41 n.º 1 (vigor 1900-01-01). The audit council has three members
appointed by the Finance Minister. -/
def art41AuditCouncilSize : Nat := 3

/-- Source: Lei 73/2020 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Three-year mandate (months),
renewable once for an equal period by decision of the Finance Minister. -/
def art42MandateMonths : Nat := 36

def art42MayRenew (mandatesServed : Nat) (ministerDecision : Bool) : Bool :=
  mandatesServed == 1 && ministerDecision

/-- Source: Lei 73/2020 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Other professional functions may be
held unless incompatible. -/
def art42MayAccumulate (incompatible : Bool) : Bool := !incompatible

/-- Source: Lei 73/2020 [anexo] art. 44 n.ºs 2-3 (vigor 1900-01-01), with the president's casting vote
of art. 41 n.º 2 (vigor 1900-01-01). Quorum of an absolute majority of members in office; majority of
votes of those present, no abstentions; a tie is broken by the president's vote. -/
def art44Adopted (inOffice votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  decide (2 * (votesFor + votesAgainst) > inOffice) &&
  (decide (votesFor > votesAgainst) || (votesFor == votesAgainst && presidentFor))

/-- Source: Lei 73/2020 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Ordinary meetings: once a month. -/
def art44OrdinaryMeetingsPerYear : Nat := 12

/-- Source: Lei 73/2020 [anexo] art. 44 n.º 5 (vigor 1900-01-01). Monthly remuneration fixed by the
Finance Minister, with no variable component. -/
def art44RemunerationValid (variableComponent : Cents) : Bool := variableComponent == 0

/-- With all three in office, two present make a quorum and a tie is decided by the president. -/
theorem art44_two_present_tie :
    art44Adopted art41AuditCouncilSize 1 1 true = true ∧
    art44Adopted art41AuditCouncilSize 1 1 false = false ∧
    art44Adopted art41AuditCouncilSize 1 0 true = false := by decide

/-! ## Art. 47 — consultative council -/

/-- Source: Lei 73/2020 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Size: governor, vice-governors,
former governors, four personalities, the APB and IGCP presidents, one representative per Autonomous
Region (two), the audit council president. -/
def art47Size (vices formerGovernors : Nat) : Nat :=
  1 + vices + formerGovernors + 4 + 1 + 1 + 2 + 1

/-- Source: Lei 73/2020 [anexo] art. 47 n.ºs 2-3 (vigor 1900-01-01). Al. c) members: three-year
mandate, renewable once; the office is unpaid (only allowances and attendance fees). -/
def art47cMandateMonths : Nat := 36

def art47Remunerated : Bool := false

theorem art47_size_bounds (v a f : Nat) (h : art33ValidBoard v a = true) :
    11 + f ≤ art47Size v f ∧ art47Size v f ≤ 12 + f := by
  simp [art33ValidBoard] at h; unfold art47Size; omega

/-! ## Arts. 52, 54 — budget and accounts -/

/-- Source: Lei 73/2020 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The budget for year `y` must reach
the Finance Minister by 30 November of year `y - 1`. -/
def art52Deadline (y : Nat) : Date := ⟨y - 1, 11, 30⟩

def art52OnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ art52Deadline y)

/-- Source: Lei 73/2020 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Report, balance sheet and accounts
for year `y` (reference 31 December) sent for approval by 31 March of `y + 1`. -/
def art54SubmissionDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Lei 73/2020 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Without a ministerial order, the
accounts are deemed approved 30 days after receipt. Returns the approval date. -/
def art54ApprovalDate (received : Date) (express : Option Date) : Date :=
  match express with
  | some e => if e ≤ received.addDays 30 then e else received.addDays 30
  | none => received.addDays 30

/-- Source: Lei 73/2020 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Publication in the Diário da
República within 30 days after approval. -/
def art54PublicationDeadline (approval : Date) : Date := approval.addDays 30

theorem art54_tacit_then_publish (received : Date) :
    art54PublicationDeadline (art54ApprovalDate received none) = (received.addDays 30).addDays 30 := rfl

example : art54PublicationDeadline (art54ApprovalDate (art54SubmissionDeadline 2025) none) =
    ⟨2026, 5, 30⟩ := by decide +kernel

end Law.Acts.Lei_73_2020.P007
