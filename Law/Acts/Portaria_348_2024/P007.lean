import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 348/2024 (PEPAC: investment in agri-food and forest processing and marketing), part 7

## Articles formalized
[decreto] 3 (definitions: g) "not materially concluded" = execution ≤ 50 %; k) PME thresholds),
6 (beneficiary eligibility: n.º 1 and n.º 2 conditions, AF ≥ 20 %, firms in difficulty excluded for the forest
and support-services areas, timing of each condition, start-up exemption with 25 % / 12,5 % equity schedule),
7 (operation eligibility: areas, € 10 000 ≤ investment < € 2 000 000, ≤ 50 % executed, TIR/VAL test and its
exemptions, technical coherence dispensable by aviso, C.3.1.2 environmental conditions, > € 250 000 in EDL
territories), 8 (temporal eligibility: not before 2023-01-01; pre-application expenses only in a first payment
request within 60 days of acceptance; forest and support services only after the application),
10 (non-repayable grant, reimbursement or unit costs, € 300 000 de minimis ceiling over three years for support
services), 13 (45 working-day opinion, 60 working-day decision, 5 working-day notification),
14 (30 working-day acceptance with lapse), 15 (beneficiary obligations: AF post-project ≥ 20 %, five-year
lock on co-financed assets, 90-day non-interruption, document retention, grounds for revocation),
16 (6 / 24 months to start / conclude), 18 (payment requests: advance ≤ 50 % against a 100 % guarantee, each
request ≥ 10 %, 90-day cadence, last request within 90 days of conclusion, closing-year rule, unit-cost
exemptions), 19 (45 working-day opinion on payment requests), 22 (reduction when declared exceeds validated by more
than 10 %, floor at total recovery).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`); percentage tests are done by exact cross-multiplication (no rounding).
* Days are `Date.toDays` numbers. "dias úteis" are counted with `Law.Prazos.addC` over an input calendar
  `C : Cal` (`C.biz`), start day excluded. Plain "dias" (8 n.º 3) and "dias seguidos" (15 n.º 2 g), 18 n.ºs 7-8)
  are read as continuous calendar days. Months/years use `Law.Prazos.addMonths` (CC 279 c)).
* 3 g): «execução física e financeira igual ou inferior a 50 %» is read conjunctively (both ≤ 50 %).
* 3 k): «menos de 250 pessoas» and (turnover ≤ € 50 M or balance ≤ € 43 M).
* 6 n.º 2 a): AF = equity / total assets of the last closed fiscal year (inputs).
* 8 n.º 4: «realizadas após a data de apresentação» is read strictly (an expense on the application day is not
  eligible). 8 n.º 3 «data de assinatura do termo de aceitação» is taken to be the submission/authentication date
  of art. 14.
* 22 n.º 3: the support is paid on the validated amount ("reduzido na mesma proporção") and the difference is
  deducted again; «diferença ... superior a 10 %» is read as 10 % of the validated amount (`excessValidated`),
  the alternative reading (10 % of the declared amount, `excessDeclared`) is also defined; n.º 4 floors the result at
  zero. Amounts are support amounts.
* Judgement calls ("coerência técnica e económica", "motivo justificado", "casos excecionais", RCBE status,
  criminal record, licences, aviso dispensations) are `Bool` inputs. Firm-in-difficulty status (EU Reg. 651/2014)
  is an input.

## Notes (not findings)
* 6 n.º 4 and n.º 5 time every condition except 6 n.º 2 e) (organised accounts), whose moment is not stated;
  modelled as checked at submission together with the others.
* 18 n.º 6 with 18 n.º 7 / 15 n.º 2 g): each request must be ≥ 10 % of the approved public expenditure, so at most
  ten requests fit (`request_count_le_ten`), while one is required at least every 90 days; an operation extended
  under 16 n.º 2 well beyond 24 months could not satisfy both. Avoidable by the beneficiary's pacing, so a note.
* 18 n.º 14: in the PEPAC closing year an operation concluding less than six months before closure has no date on
  which its last request is admissible (`closing_year_no_window`); this follows from the design, not a slip.
* 22 n.º 3 has a cliff at the 10 % threshold (`reduction_cliff`) and the two percentage bases differ
  (`reduction_readings_differ`); both are ordinary features of the EU-style penalty, noted only.
* Art. 13, 14, 16, 19 have vigor 1900-01-01 in the DB.

## Findings
None.

## Left out
Annexes i-vi (CAE codes, eligible expense lists, support levels, reduction grid), which are not in this batch;
the content of the selection criteria (VGO); the Termo de Aceitação procedure; the definitions in 3 other than g)
and k), which are classificatory.
-/

namespace Law.Acts.Portaria_348_2024.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 348/2024 [decreto] art. 3 g) (vigor 2026-09-09). An operation is "not materially concluded nor
fully executed" when physical and financial execution are both ≤ 50 % (inputs in milli-percent). -/
def naoConcluida (execFisica execFinanceira : Rate) : Bool :=
  decide (execFisica ≤ 50000) && decide (execFinanceira ≤ 50000)

/-- Source: Portaria 348/2024 [decreto] art. 3 k) (vigor 2026-09-09). PME: fewer than 250 employees and annual
turnover ≤ € 50 000 000 or annual balance sheet ≤ € 43 000 000. -/
def isPME (employees : Nat) (turnover balance : Cents) : Bool :=
  decide (employees < 250) && (decide (turnover ≤ 5000000000) || decide (balance ≤ 4300000000))

/-! ## Art. 7 n.º 1 — areas of support (used by 6, 8, 10) -/

/-- Source: Portaria 348/2024 [decreto] art. 7 n.º 1 (vigor 2026-09-09). The three areas of operations. -/
inductive Area
  | agricola     -- a) transformação ou comercialização de produtos agrícolas
  | florestal    -- b) exploração florestal e primeira transformação ou comercialização de produtos florestais
  | servicos     -- c) serviços de suporte relacionados com agricultura e floresta
  deriving DecidableEq, Repr

/-! ## Art. 6 — beneficiary eligibility -/

/-- AF ≥ 20 % : equity / total assets ≥ 20 %. -/
def afOk (equity assets : Cents) : Bool := decide (20 * assets ≤ 100 * equity)

/-- Inputs for art. 6. -/
structure Candidate where
  pessoaColetiva     : Bool
  legalmenteConst    : Bool   -- 1 a)
  tribContribOk      : Bool   -- 1 b)
  condicoesLegais    : Bool   -- 1 c)
  reposicoesOuGarantia : Bool -- 1 d)
  equity             : Cents  -- 2 a), last closed fiscal year (or the n.º 6 updated figures)
  assets             : Cents
  caeAnexoI          : Bool   -- 2 b)
  semCondenacao      : Bool   -- 2 c)
  sujeitoRCBE        : Bool
  rcbeOk             : Bool   -- 2 d)
  contabOrganizada   : Bool   -- 2 e)
  emDificuldade      : Bool   -- n.º 3 (Reg. 651/2014 test, input)
  semAtividade       : Bool   -- n.º 7: no activity up to the application
  capProprioProjeto  : Cents  -- n.º 7: own capital supporting the investment
  investElegivel     : Cents

/-- Source: Portaria 348/2024 [decreto] art. 6 n.º 2 a), n.º 7 (vigor 2026-09-09). Balanced financial situation:
AF ≥ 20 %, or (no activity up to the application and own capital ≥ 25 % of the eligible investment). -/
def financialOk (c : Candidate) : Bool :=
  afOk c.equity c.assets ||
  (c.semAtividade && decide (25 * c.investElegivel ≤ 100 * c.capProprioProjeto))

/-- Source: Portaria 348/2024 [decreto] art. 6 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2026-09-09). Conditions that
must hold at submission (1 a), c), d); 2 a), b), c); 2 e) by default), plus the exclusion of firms in difficulty
for the forest and support-services areas. -/
def eligibleAtSubmission (c : Candidate) (a : Area) : Bool :=
  (!c.pessoaColetiva || c.legalmenteConst) && c.condicoesLegais && c.reposicoesOuGarantia &&
  financialOk c && c.caeAnexoI && c.semCondenacao && c.contabOrganizada &&
  !((a == .florestal || a == .servicos) && c.emDificuldade)

/-- Source: Portaria 348/2024 [decreto] art. 6 n.º 5 (vigor 2026-09-09). 1 b) (tax / social security) may be checked
up to the first payment request; 2 d) (RCBE) up to the decision. -/
def eligibleAtDecision (c : Candidate) (a : Area) : Bool :=
  eligibleAtSubmission c a && (!c.sujeitoRCBE || c.rcbeOk)

/-- Source: Portaria 348/2024 [decreto] art. 6 n.º 5 (vigor 2026-09-09). Full test at the first payment request. -/
def eligibleAtFirstPayment (c : Candidate) (a : Area) : Bool :=
  eligibleAtDecision c a && c.tribContribOk

/-- Source: Portaria 348/2024 [decreto] art. 6 n.º 8 (vigor 2026-09-09). Start-up equity schedule: at least 12,5 %
of the eligible investment proven at the first payment request, the full 25 % by the last one. -/
def startupEquityOk (investElegivel atFirst atLast : Cents) : Bool :=
  decide (125 * investElegivel ≤ 1000 * atFirst) && decide (25 * investElegivel ≤ 100 * atLast)

/-- A firm in difficulty can still be eligible in the agri-food area but never in the other two. -/
theorem difficulty_only_bars_forest_services (c : Candidate) (h : c.emDificuldade = true) :
    eligibleAtSubmission c .florestal = false ∧ eligibleAtSubmission c .servicos = false := by
  simp [eligibleAtSubmission, h]

/-! ## Art. 7 — operation eligibility -/

inductive Tipologia
  | modernizacao      -- C.3.1.1
  | ambiental         -- C.3.1.2
  | outra
  deriving DecidableEq, Repr

structure Operation where
  area            : Area
  tipologia       : Tipologia
  investTotal     : Cents
  execFisica      : Rate
  execFinanceira  : Rate
  viavel          : Bool   -- 2 c): TIR / VAL at the ECB REFI rate
  coerente        : Bool   -- 2 d)
  coerenciaDispensada : Bool -- n.º 5 (aviso)
  licenciamento   : Bool   -- 2 e)
  semDuploFinanc  : Bool   -- 2 f) (or withdrawal filed)
  ambientalOk     : Bool   -- n.º 3 (C.3.1.2 conditions "quando aplicável")
  emEDL           : Bool   -- n.º 6

/-- Source: Portaria 348/2024 [decreto] art. 7 n.º 2, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 2026-09-09). Eligibility of an
operation: € 10 000 ≤ total investment < € 2 000 000; ≤ 50 % executed at submission (3 g)); viability (not required
for C.3.1.2); coherence (dispensable by aviso); licensing; no double funding; C.3.1.2 environmental conditions;
in EDL territories agri-food operations only above € 250 000. The n.º 4 exemption for the complementary
environmental investments of C.3.1.1 applications concerns part of an application and is not modelled. -/
def operationEligible (o : Operation) : Bool :=
  decide (1000000 ≤ o.investTotal) && decide (o.investTotal < 200000000) &&
  naoConcluida o.execFisica o.execFinanceira &&
  (o.tipologia == .ambiental || o.viavel) &&
  (o.coerenciaDispensada || o.coerente) &&
  o.licenciamento && o.semDuploFinanc &&
  (o.tipologia != .ambiental || o.ambientalOk) &&
  !(o.emEDL && o.area == .agricola && decide (o.investTotal ≤ 25000000))

/-- In EDL territories the admissible investment of an agri-food operation is exactly the open interval
(€ 250 000, € 2 000 000); outside, it is [€ 10 000, € 2 000 000). -/
theorem edl_agri_window (o : Operation) (hA : o.area = .agricola) (hE : o.emEDL = true)
    (hrest : naoConcluida o.execFisica o.execFinanceira = true ∧ o.viavel = true ∧ o.coerente = true ∧
      o.licenciamento = true ∧ o.semDuploFinanc = true ∧ o.ambientalOk = true) :
    operationEligible o = true ↔ (25000000 < o.investTotal ∧ o.investTotal < 200000000) := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := hrest
  simp only [operationEligible, hA, hE, h1, h2, h3, h4, h5, h6]
  cases o.tipologia <;> simp <;>
    exact ⟨fun ⟨⟨_, b⟩, c⟩ => ⟨c, b⟩, fun ⟨c, b⟩ => ⟨⟨Int.le_trans (by decide) (Int.le_of_lt c), b⟩, c⟩⟩

/-! ## Art. 8 — temporal eligibility of expenses -/

/-- Source: Portaria 348/2024 [decreto] art. 8 n.º 2 (vigor 2026-09-09). The aviso's start of temporal eligibility
may not be earlier than 1 January 2023. -/
def avisoStartOk (avisoStart : Nat) : Bool := decide (Date.toDays ⟨2023, 1, 1⟩ ≤ avisoStart)

/-- Source: Portaria 348/2024 [decreto] art. 8 n.º 2, n.º 3, n.º 4 (vigor 2026-09-09). Whether an expense paid on day
`e` is temporally eligible. Agri-food: from the aviso's start (≥ 2023-01-01); an expense before the application
counts only if claimed in the first payment request, submitted within 60 days of the acceptance (`firstReq`).
Forest and support services: only expenses after the application day. (The operation's own ≤ 50 % test is
`naoConcluida`.) -/
def expenseEligible (a : Area) (avisoStart application acceptance e : Nat)
    (inFirstRequest : Bool) (firstReq : Nat) : Bool :=
  match a with
  | .agricola =>
      avisoStartOk avisoStart && decide (avisoStart ≤ e) &&
      (decide (application ≤ e) || (inFirstRequest && decide (firstReq ≤ acceptance + 60)))
  | _ => decide (application < e)

/-! ## Art. 10 — form, level and limits -/

/-- Source: Portaria 348/2024 [decreto] art. 10 n.º 1, n.º 2, n.º 3 (vigor 2026-09-09). Non-repayable grant, paid as
reimbursement of costs incurred or as unit costs (chosen by the aviso). -/
inductive FormaApoio
  | reembolso
  | custosUnitarios
  deriving DecidableEq, Repr

/-- Source: Portaria 348/2024 [decreto] art. 10 n.º 6 (vigor 2026-09-09). Support services: aid to one beneficiary
over three years may not exceed € 300 000 (de minimis). `prior` is the aid already granted in the three-year window.
Other areas are bounded only by annex v (not in this batch). -/
def withinCeiling (a : Area) (prior new : Cents) : Bool :=
  a != .servicos || decide (prior + new ≤ 30000000)

/-! ## Art. 13, 14, 19 — administrative deadlines (working days) -/

/-- Source: Portaria 348/2024 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Last day for the opinion: 45 working days
after the application deadline `d`. -/
def parecerDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 45

/-- Source: Portaria 348/2024 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the
application deadline, communicated within 5 working days of the decision day `dec`. -/
def decisaoDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 60

/-- Source: Portaria 348/2024 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Communication deadline. -/
def comunicacaoDeadline (C : Cal) (dec : Nat) : Nat := addC C.biz dec 5

/-- For every calendar the opinion is due strictly before the decision, and a decision taken on its last day must be
communicated within 65 working days of the application deadline. -/
theorem parecer_before_decisao (C : Cal) (d : Nat) :
    parecerDeadline C d < decisaoDeadline C d ∧
    comunicacaoDeadline C (decisaoDeadline C d) = addC C.biz d 65 := by
  refine ⟨addC_strict _ _ (by decide), ?_⟩
  simp only [comunicacaoDeadline, decisaoDeadline]
  rw [← addC_add]

/-- Source: Portaria 348/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance
is submitted within 30 working days of the notification `n`, save a justified reason not attributable to the
beneficiary and accepted by the managing authority. -/
def approvalLapses (C : Cal) (n : Nat) (submitted : Option Nat) (justified : Bool) : Bool :=
  !justified &&
  match submitted with
  | some s => decide (addC C.biz n 30 < s)
  | none => true

/-- Source: Portaria 348/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Opinion on a payment request within 45
working days of its submission. -/
def pedidoParecerDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 45

/-! ## Art. 16 — execution periods -/

/-- Source: Portaria 348/2024 [decreto] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). Start within 6 months and conclude
within 24 months of the authenticated submission of the acceptance (`acc`), unless the aviso provides otherwise or
an extension is authorised (`extStart`, `extEnd` in months). -/
def startDeadline (acc : Date) (extStart : Nat) : Nat := (addMonths acc (6 + extStart)).toDays
/-- Source: Portaria 348/2024 [decreto] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). Conclusion deadline. -/
def endDeadline (acc : Date) (extEnd : Nat) : Nat := (addMonths acc (24 + extEnd)).toDays

/-! ## Art. 15 — beneficiary obligations -/

structure Conduct where
  afPostEquity     : Cents   -- 2 d), at the last payment
  afPostAssets     : Cents
  tribOkEachReq    : Bool    -- 2 e)
  assetDisposal    : Option Nat  -- 2 f): day of lease / sale of co-financed assets
  disposalAuthorised : Bool
  maxGapDays       : Nat     -- 2 g): longest stretch without a (non-advance) payment request
  gapExtended      : Bool    -- n.º 4
  firstRequestDay  : Option Nat -- 2 a): first non-advance request (or photo, n.º 6)
  startExtended    : Bool    -- n.º 4
  otherDuties      : Bool    -- n.º 1 a)-j), 2 b), c), n.º 3 (judgement inputs)

/-- Source: Portaria 348/2024 [decreto] art. 15 n.º 2 f) (vigor 2026-09-09). A lease or sale of co-financed assets
breaches the lock if made, without prior authorisation, within five years of the last payment `lastPay`. -/
def lockBreached (lastPay : Date) (disposal : Option Nat) (authorised : Bool) : Bool :=
  match disposal with
  | some t => !authorised && decide (t < (addMonths lastPay 60).toDays)
  | none => false

/-- Source: Portaria 348/2024 [decreto] art. 15 n.º 1 d) (vigor 2026-09-09). Documents are kept for three years from
closure (of the operation or of PEPAC, as the case may be), or longer if other law says so (`otherEnd`). -/
def retentionEnd (closure : Date) (otherEnd : Nat) : Nat := max (addMonths closure 36).toDays otherEnd

/-- Source: Portaria 348/2024 [decreto] art. 15 n.º 2 a), d), e), g), n.º 4, n.º 5 (vigor 2026-09-09). Compliance:
AF post-project ≥ 20 % at the last payment; tax/social security in each request; asset lock; physical start proven
by a request by the start deadline (art. 16) and no interruption over 90 consecutive days, both extendable. -/
def compliant (k : Conduct) (lastPay : Date) (startDl : Nat) : Bool :=
  afOk k.afPostEquity k.afPostAssets && k.tribOkEachReq &&
  !lockBreached lastPay k.assetDisposal k.disposalAuthorised &&
  (k.gapExtended || decide (k.maxGapDays ≤ 90)) &&
  (k.startExtended || match k.firstRequestDay with | some t => decide (t ≤ startDl) | none => false) &&
  k.otherDuties

/-- Source: Portaria 348/2024 [decreto] art. 15 n.º 5, n.º 7, n.º 8 (vigor 2026-09-09). Grounds that may lead to
revocation of the approval: breach of 2 a) or g), of art. 18 n.º 8 (last request), or of the art. 16 deadlines. The
revocation itself is discretionary ("suscetível de determinar"). -/
def revocationGround (startOrGapBreach lastRequestLate executionLate : Bool) : Bool :=
  startOrGapBreach || lastRequestLate || executionLate

/-! ## Art. 18 — payment requests -/

/-- Source: Portaria 348/2024 [decreto] art. 18 n.º 4 (vigor 2026-09-09). An advance of at most 50 % of the approved
public expenditure `P`, against a guarantee of 100 % of the advance. -/
def advanceOk (P advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ P) && decide (advance ≤ guarantee)

/-- Source: Portaria 348/2024 [decreto] art. 18 n.º 6, n.º 10 (vigor 2026-09-09). Each request at least 10 % of `P`,
except for projects approved exclusively with unit costs. -/
def requestSizeOk (unitOnly : Bool) (P amount : Cents) : Bool :=
  unitOnly || decide (P ≤ 10 * amount)

/-- Source: Portaria 348/2024 [decreto] art. 18 n.º 7, n.º 10 (vigor 2026-09-09). The next intermediate request is due
within 90 consecutive days of the settlement of the previous one (not for unit-cost-only projects). -/
def nextRequestDue (prevSettled : Nat) : Nat := prevSettled + 90

/-- Source: Portaria 348/2024 [decreto] art. 18 n.º 8, n.º 9, n.º 14 (vigor 2026-09-09). Last request: within 90
consecutive days of conclusion (extendable by IFAP, `ext`), and in PEPAC's closing year no later than six months
before the closing date. -/
def lastRequestDeadline (conclusion ext : Nat) (closingYear : Option Date) : Nat :=
  match closingYear with
  | some close => min (conclusion + 90 + ext) (addMonths' close)
  | none => conclusion + 90 + ext
where
  /-- six months before `close` (same day, clamped to month end). -/
  addMonths' (close : Date) : Nat :=
    let m0 := close.y * 12 + (close.m - 1) - 6
    let y := m0 / 12
    let m := m0 % 12 + 1
    (Date.mk y m (min close.d (Date.daysInMonth y m))).toDays

/-- Each request ≥ 10 % of `P`: `n` requests total at least `n·P/10`. -/
theorem request_sum_lower (P : Int) : ∀ ys : List Int, (∀ x ∈ ys, P ≤ 10 * x) →
    (ys.length : Int) * P ≤ 10 * ys.foldr (· + ·) 0
  | [], _ => by simp
  | a :: t, h => by
    have ha := h a (List.mem_cons_self ..)
    have ih := request_sum_lower P t (fun x hx => h x (List.mem_cons_of_mem _ hx))
    rw [List.length_cons, List.foldr_cons, Int.natCast_add, Int.add_mul, Int.natCast_one, Int.one_mul]
    omega

/-- With every request ≥ 10 % of `P > 0` and their total within `P`, at most ten requests are possible. -/
theorem request_count_le_ten (P : Int) (hP : 0 < P) (xs : List Int)
    (hsize : ∀ x ∈ xs, P ≤ 10 * x) (hsum : xs.foldr (· + ·) 0 ≤ P) : xs.length ≤ 10 := by
  have h1 := request_sum_lower P xs hsize
  have h2 : (xs.length : Int) * P ≤ 10 * P := by omega
  rcases Int.lt_or_le 10 (xs.length : Int) with hc | hc
  · have : (11 : Int) * P ≤ (xs.length : Int) * P := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
    omega
  · omega

/-- 18 n.º 14: in the closing year (closing 31 Dec 2029, used as an example), an operation concluded on 1 Aug 2029
has a last-request deadline before its own conclusion, so no admissible last request exists. -/
theorem closing_year_no_window :
    lastRequestDeadline (Date.toDays ⟨2029, 8, 1⟩) 0 (some ⟨2029, 12, 31⟩) < Date.toDays ⟨2029, 8, 1⟩ := by
  decide

/-! ## Art. 22 — reductions -/

/-- Source: Portaria 348/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Difference above 10 % of the validated
amount (reading adopted). -/
def excessValidated (declared validated : Cents) : Bool := decide (10 * validated < 100 * (declared - validated))

/-- Source: Portaria 348/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Alternative reading: above 10 % of the
declared amount. -/
def excessDeclared (declared validated : Cents) : Bool := decide (10 * declared < 100 * (declared - validated))

/-- Source: Portaria 348/2024 [decreto] art. 22 n.º 3, n.º 4 (vigor 1900-01-01). Amount paid: the validated amount;
if the difference exceeds the threshold, minus the difference again, never below zero (total recovery). -/
def paid (excess : Cents → Cents → Bool) (declared validated : Cents) : Cents :=
  if excess declared validated then max 0 (validated - (declared - validated)) else validated

theorem paid_bounds (declared validated : Cents) (hv : 0 ≤ validated) :
    0 ≤ paid excessValidated declared validated ∧ paid excessValidated declared validated ≤ validated := by
  unfold paid excessValidated
  by_cases h : 10 * validated < 100 * (declared - validated) <;> simp [h] <;> unfold Cents at * <;> omega

/-- Cliff: with € 1 000 validated, declaring € 1 100 is paid € 1 000, declaring € 1 100,01 is paid € 899,99. -/
theorem reduction_cliff :
    paid excessValidated 110000 100000 = 100000 ∧ paid excessValidated 110001 100000 = 89999 := by decide

/-- The two percentage bases differ: € 1 105 declared against € 1 000 validated is penalised under the
validated-base reading (10,5 %) but not under the declared-base one (9,5 %). -/
theorem reduction_readings_differ :
    paid excessValidated 110500 100000 = 89500 ∧ paid excessDeclared 110500 100000 = 100000 := by decide

end Law.Acts.Portaria_348_2024.P007
