import Law.Common
import Law.Prazos.Counting

/-!
# DL 53-B/2021 (regime excecional de execução orçamental do PRR), articles 5, 8, 11–16

## Articles formalized
* 5 (competência para autorização de despesa): three tiers for PRR-only contracted projects — a) services up to the
  ceiling of DL 197/99 art. 17 n.º 1 c); b) sectoral ministers up to 10 000 000 €; c) sectoral ministers without limit,
  with confirmation by «Recuperar Portugal» and by the DGO; n.º 2 delegation (and subdelegation) of tier b) only.
* 8 (execução orçamental): n.º 1 conversion of unspent PRR revenue in the first 10 working days of January of the
  following year, counting for the previous year; n.º 4 exclusion from the balance rule; n.º 5 window of the first five
  working days of each month for PRR credit-release requests.
* 11: tacit favourable opinion after three working days.
* 12: AMA prior opinion period reduced to five consecutive days.
* 13: dispensation of the finance minister's authorization for PRR health investments (inscription in the plan
  required) and communication to the DGTF within 30 days.
* 14: dispensation for electric, fire-fighting and mobile-health vehicles; communication to ESPAP within 30 days;
  applies to pending processes (n.º 4).
* 15: exceptional fixed-term hiring: dispatch with a contingent, requirements a)–d), duration capped by the project,
  communication within 30 days, nullity on violation.
* 16: IVA-equivalent transfers: correction by discount on later transfers and demand of the remainder (n.º 3),
  six-year archive (n.º 4), payment conditions (n.º 7), recovery by execução fiscal (n.º 9).

## Modelling choices and readings
* Days are `Date.toDays` numbers; working days are counted with `Law.Prazos.addC` over a holiday calendar `Cal`
  (`Law.Prazos.pt` is the national calendar). Art. 13, 14 and 15 "no prazo de 30 dias" and art. 12 "cinco dias
  seguidos" are counted as calendar days from the day after the trigger; any transfer of an end falling on a closed
  day is not modelled.
* Art. 5 a): the DB text of DL 197/99 art. 17 n.º 1 c) gives the ceiling in contos (750 000 contos). The euro
  conversion rate is not in the DB text, so it is a parameter (`escPerEuroMilli`, escudos per euro × 1000).
  `serviceCeiling_lt_tierB` holds for every rate above 75 escudos per euro.
* Art. 5: amounts outside the PRR-only-and-contracted scope are not governed by art. 5 (`art5Competent` is `false`).
  Tier c) is not covered by the delegation of n.º 2, so a service never reaches above 10 M€ (`service_capped`).
* Art. 15 n.º 3 d) "preferencialmente financiada ... e, quando devidamente justificado, por outras fontes" is read as
  PRR funding, or another previously identified source with justification (`Bool` inputs).
* Art. 15 n.º 5/6: two readings of whether late communication is a "violação do disposto no presente artigo".
* Art. 16 n.º 4 "sem prejuízo dos prazos de conservação ... para efeitos fiscais": the longer of the two periods.

## Findings
* `late_communication_voids_literal`, `communication_readings_differ`: depends on the reading. Art.
  15 n.º 5 says that the contracts are communicated «no prazo de 30 dias, o que não prejudica o
  início da respetiva vigência»; n.º 6 says that «A violação do disposto no presente artigo
  determina a nulidade do contrato celebrado». No provision says whether n.º 6 includes n.º 5.
  - n.º 6 covers the whole article: a contract that meets every substantive requirement is null if
    it is communicated late, or not at all;
  - n.º 6 covers only the requirements of n.ºs 1 to 3, since n.º 5 safeguards the contract: it stays
    valid. No defect.

## Notes (not findings)
* Art. 5 a) gives directors-general, services with administrative autonomy and AAF bodies alike the ceiling that
  DL 197/99 art. 17 n.º 1 c) gives to ministers; the general regime distinguishes them (art. 17 n.º 1 a)–b)).
* Art. 16 n.º 2 obliges "beneficiários diretos ou finais" to communicate, while n.º 1 also lets intermediaries receive
  the amount; intermediaries are the channel ("através dos beneficiários intermediários"), so read as a drafting
  choice, not a gap.
* Art. 5 n.º 3 is revoked.

## Left out
Art. 8 n.ºs 2–3 (conversion back into budget operations, competence of the head of service, DGO procedures),
art. 15 n.ºs 2 and 4 (simplified procedure by portaria; addition and extinction of posts), art. 16 n.ºs 1–2, 5, 6, 8
(eligibility to receive, portaria, conta-corrente, regional adaptation, inscription in the budget) are organisational.
-/

namespace Law.Acts.DL_53_B_2021.P007

open Law Law.Prazos

/-! ## Article 5 -/

/-- Source: DL 197/1999 [decreto] art. 17 n.º 1 c) (vigor 2011-04-16). Ministers' ceiling under the general regime:
"Até 750000 contos" (1 conto = 1000 escudos). -/
def dl197MinisterCeilingContos : Nat := 750000

/-- Ceiling of art. 5 n.º 1 a) in euro cents, given the conversion rate in escudos per euro × 1000 (parameter). -/
def serviceCeiling (escPerEuroMilli : Nat) : Cents :=
  Int.ofNat (dl197MinisterCeilingContos * 1000 * 100 * 1000 / escPerEuroMilli)

/-- Source: DL 53-B/2021 [corpo] art. 5 n.º 1 b) (vigor 2023-02-09). Sectoral ministers: "Até (euro) 10 000 000,00". -/
def tierB : Cents := 1000000000

inductive Authority
  | directorGeneral   -- diretores-gerais ou equiparados
  | serviceAA         -- órgãos máximos dos serviços com autonomia administrativa
  | bodyAAF           -- órgãos máximos dos organismos com autonomia administrativa e financeira
  | sectoralMinister  -- membros do Governo responsáveis pelas áreas setoriais
  deriving DecidableEq, Repr

structure Expense where
  amount : Cents
  /-- exclusively PRR-financed, with contracts Recuperar Portugal → direct/intermediate → final beneficiaries -/
  prrContracted : Bool
  /-- «Recuperar Portugal» confirms the expense matches the contracted terms (n.º 1 c)) -/
  rpConfirms : Bool
  /-- DGO confirms adequate inscription in the budget systems (n.º 1 c)) -/
  dgoConfirms : Bool
  /-- the authority holds a delegation or subdelegation of the tier-b) competence (n.º 2) -/
  delegated : Bool

/-- Source: DL 53-B/2021 [corpo] art. 5 n.º 1 a)–c), n.º 2 (vigor 2023-02-09). Competence to authorize an expense of
a PRR-only contracted project: services up to the DL 197/99 art. 17 n.º 1 c) ceiling, or up to 10 M€ under a
delegation of tier b); sectoral ministers up to 10 M€, or without limit with both confirmations. -/
def art5Competent (rate : Nat) (who : Authority) (e : Expense) : Bool :=
  e.prrContracted && decide (0 ≤ e.amount) &&
  match who with
  | .sectoralMinister => decide (e.amount ≤ tierB) || (e.rpConfirms && e.dgoConfirms)
  | _ => decide (e.amount ≤ serviceCeiling rate) || (e.delegated && decide (e.amount ≤ tierB))

theorem serviceCeiling_lt_tierB (rate : Nat) (hr : 75001 ≤ rate) : serviceCeiling rate < tierB := by
  unfold serviceCeiling tierB dl197MinisterCeilingContos
  have h : 750000 * 1000 * 100 * 1000 / rate < 1000000000 :=
    (Nat.div_lt_iff_lt_mul (by omega)).2 (by omega)
  show Int.ofNat _ < Int.ofNat 1000000000
  exact Int.ofNat_lt.mpr h

/-- Above 10 M€ a minister needs both confirmations of n.º 1 c). -/
theorem minister_above_tierB (rate : Nat) (e : Expense) (hc : e.prrContracted = true) (ha : tierB < e.amount) :
    art5Competent rate .sectoralMinister e = (e.rpConfirms && e.dgoConfirms) := by
  obtain ⟨a, p, r, d, g⟩ := e
  simp only at hc ha
  unfold tierB Cents at *
  have h0 : decide ((0 : Int) ≤ a) = true := by simp; omega
  have h1 : decide (a ≤ (1000000000 : Int)) = false := by simp; omega
  simp only [art5Competent, hc, tierB, h0, h1]; simp

/-- Tier c) is not delegable (n.º 2 names only tier b)): no service ever authorizes above 10 M€. -/
theorem service_capped (rate : Nat) (hr : 75001 ≤ rate) (who : Authority) (hw : who ≠ .sectoralMinister)
    (e : Expense) (ha : tierB < e.amount) : art5Competent rate who e = false := by
  have hc := serviceCeiling_lt_tierB rate hr
  obtain ⟨a, p, r, d, g⟩ := e
  simp only at ha
  unfold tierB Cents at *
  have h1 : decide (a ≤ serviceCeiling rate) = false := by simp; omega
  have h2 : decide (a ≤ (1000000000 : Int)) = false := by simp; omega
  cases who with
  | sectoralMinister => exact absurd rfl hw
  | _ => simp only [art5Competent, tierB, h1, h2]; simp

/-- Delegation only widens a service's competence, from the tier-a) ceiling to 10 M€. -/
theorem delegation_widens (rate : Nat) (who : Authority) (e : Expense)
    (h : art5Competent rate who { e with delegated := false } = true) :
    art5Competent rate who { e with delegated := true } = true := by
  cases who <;> simp_all [art5Competent]

/-! ## Article 8 -/

/-- Source: DL 53-B/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Last day (day number) for converting the PRR revenue
of year `y` not turned into expense into extra-budgetary operations: the 10th working day of January of `y + 1`
(the conversion counts for the execution of year `y`). -/
def conversionDeadline (C : Cal) (y : Nat) : Nat := addC C.biz (Date.toDays ⟨y, 12, 31⟩) 10

/-- Source: DL 53-B/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). A conversion on day `d` is timely: a working day
from 1 January of `y + 1` up to the 10th working day. -/
def conversionTimely (C : Cal) (y d : Nat) : Bool :=
  decide (Date.toDays ⟨y + 1, 1, 1⟩ ≤ d) && decide (d ≤ conversionDeadline C y) && C.biz d

/-- For the 2026 revenue, the window closes on Friday 15 January 2027 (1 January is a holiday). -/
theorem conversionDeadline_2026 : conversionDeadline pt 2026 = Date.toDays ⟨2027, 1, 15⟩ := by decide

/-- Source: DL 53-B/2021 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Execution of PRR-only contracted projects does not
count for the balance rule of art. 27 LEO: the balance is tested on the other revenue and expense only. -/
def balanceTestBase (otherRevenue otherExpense prrRevenue prrExpense : Cents) : Cents :=
  let _ := prrRevenue; let _ := prrExpense
  otherRevenue - otherExpense

theorem balance_ignores_prr (r e pr pe pr' pe' : Cents) :
    balanceTestBase r e pr pe = balanceTestBase r e pr' pe' := rfl

/-- Source: DL 53-B/2021 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Integrated services may file a separate PRR
credit-release request on day `d` of the month starting on day number `first`: one of the first five working days. -/
def releaseWindow (C : Cal) (first d : Nat) : Bool :=
  decide (first ≤ d) && decide (d ≤ addC C.biz (first - 1) 5) && C.biz d

/-- Without holidays the monthly window never spans more than 7 calendar days. -/
theorem releaseWindow_weekdays (first d : Nat) (h1 : 1 ≤ first) (h : releaseWindow ⟨fun _ => false, fun _ => false,
    fun _ => false⟩ first d = true) : d ≤ first + 6 := by
  have hb := (bizW_bounds (first - 1) 5 (by decide)).2
  have heq : (⟨fun _ => false, fun _ => false, fun _ => false⟩ : Cal).biz = bizW := by
    funext n; simp [Cal.biz, bizW]
  simp only [releaseWindow, heq, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Articles 11 and 12 -/

/-- Source: DL 53-B/2021 [corpo] art. 11 (vigor 1900-01-01). The last of the three working days after the request. -/
def tacitDay (C : Cal) (req : Nat) : Nat := addC C.biz req 3

/-- Source: DL 53-B/2021 [corpo] art. 11 (vigor 1900-01-01). A prior opinion or consultation on electronic
certification, administrative modernization/simplification or e-government, in a PRR-only contracted project, is
deemed favourable on day `today` if not issued and three working days have elapsed since the request. -/
def deemedFavourable (C : Cal) (prrContracted inMatter issued : Bool) (req today : Nat) : Bool :=
  prrContracted && inMatter && !issued && decide (tacitDay C req < today)

/-- Source: DL 53-B/2021 [corpo] art. 12 (vigor 1900-01-01). Last day for the AMA prior opinion on PRR-only contracted
ICT acquisitions (DL 107/2012 art. 6 n.º 2): five consecutive days after the request. -/
def amaDeadline (req : Nat) : Nat := req + 5

/-- Without holidays the art. 11 tacit approval never comes after the art. 12 five-day deadline. -/
theorem tacit_before_ama_weekdays (req : Nat) : addC bizW req 3 ≤ amaDeadline req := by
  have : addC bizW req 3 ≤ req + 2 + 3 := bizW_small req 2 (by decide)
  unfold amaDeadline; omega

/-- With holidays it may not: a request on Thursday 24 December 2026 is tacitly approved only after Wednesday
30 December, one day past the five consecutive days. -/
theorem tacit_after_ama_christmas :
    tacitDay pt (Date.toDays ⟨2026, 12, 24⟩) = amaDeadline (Date.toDays ⟨2026, 12, 24⟩) + 1 := by decide

/-! ## Articles 13 and 14 -/

/-- Source: DL 53-B/2021 [corpo] art. 13 n.º 1 (vigor 1900-01-01). A PRR-only contracted health investment needs no
finance-minister authorization (DL 18/2017 art. 20 n.º 2 d)), provided it is inscribed in the plan of activities and
budget. -/
def healthNeedsFinanceAuth (prrContracted inscribedInPlan : Bool) : Bool :=
  !(prrContracted && inscribedInPlan)

/-- Source: DL 53-B/2021 [corpo] art. 13 n.º 2 (vigor 1900-01-01); art. 14 n.º 3; art. 15 n.º 5. Last day to
communicate (to the DGTF, ESPAP or DGAEP): 30 days after the trigger (authorization, acquisition, contract). -/
def communicationDeadline (trigger : Nat) : Nat := trigger + 30

inductive Vehicle
  | electric | fireFighting | mobileHealth | other
  deriving DecidableEq, Repr

/-- Source: DL 53-B/2021 [corpo] art. 14 n.ºs 1, 2 and 4 (vigor 1900-01-01). A vehicle acquisition is dispensed from
the finance minister's prior authorization and from DL 170/2008 art. 9 n.º 2 when it is of an eligible kind and
PRR-only contracted; pending processes are covered too (n.º 4), so there is no date condition. -/
def vehicleDispensed (k : Vehicle) (prrContracted : Bool) : Bool :=
  prrContracted && k != .other

/-- Source: DL 53-B/2021 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Entities of DL 170/2008 art. 2 communicate every
vehicle acquisition to ESPAP within 30 days, dispensed or not. -/
def vehicleCommunicationDue (dl170Entity : Bool) (acquired : Nat) : Option Nat :=
  if dl170Entity then some (communicationDeadline acquired) else none

/-! ## Article 15 -/

structure Hiring where
  /-- joint dispatch (finance, public administration, planning) fixing the contingent (n.º 1) -/
  dispatch : Bool
  contingent : Nat
  /-- positions filled under the contingent, this one included -/
  filled : Nat
  /-- contract term in days and remaining execution period of the PRR project (n.º 1) -/
  termDays : Nat
  projectDays : Nat
  inContract : Bool            -- n.º 3 a)
  permanentNeed : Bool         -- n.º 3 b)
  exclusivelyPrr : Bool        -- n.º 3 c)
  prrFunded : Bool             -- n.º 3 d)
  otherSourceIdentified : Bool -- n.º 3 d)
  justified : Bool             -- n.º 3 d)
  /-- day of the contract and day of its communication (n.º 5), if any -/
  signed : Nat
  communicated : Option Nat

/-- Source: DL 53-B/2021 [corpo] art. 15 n.ºs 1 and 3 (vigor 1900-01-01). Substantive conditions: authorizing
dispatch, within the contingent, term not beyond the project's execution, and requirements a)–d). -/
def hiringSubstantiveOk (h : Hiring) : Bool :=
  h.dispatch && decide (h.filled ≤ h.contingent) && decide (h.termDays ≤ h.projectDays) &&
  h.inContract && !h.permanentNeed && h.exclusivelyPrr &&
  (h.prrFunded || (h.justified && h.otherSourceIdentified))

/-- Source: DL 53-B/2021 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Communication within 30 days of the contract. -/
def communicatedInTime (h : Hiring) : Bool :=
  match h.communicated with
  | some c => decide (c ≤ communicationDeadline h.signed)
  | none => false

/-- Source: DL 53-B/2021 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Nullity for "violação do disposto no presente
artigo". `literal = true`: every paragraph counts, n.º 5 included; `false`: only the substantive conditions. -/
def hiringNull (literal : Bool) (h : Hiring) : Bool :=
  !hiringSubstantiveOk h || (literal && !communicatedInTime h)

/-- Finding that depends on the reading: if art. 15 n.º 6 covers the whole article, a substantively
valid contract is null if communicated late. No defect if it covers only n.ºs 1 to 3. -/
theorem late_communication_voids_literal (h : Hiring) (_hs : hiringSubstantiveOk h = true)
    (hl : communicatedInTime h = false) : hiringNull true h = true := by
  simp [hiringNull, hl]

/-- The two readings of n.º 6 differ exactly on substantively valid contracts communicated late. -/
theorem communication_readings_differ (h : Hiring) :
    hiringNull true h ≠ hiringNull false h ↔ (hiringSubstantiveOk h = true ∧ communicatedInTime h = false) := by
  cases hs : hiringSubstantiveOk h <;> cases hc : communicatedInTime h <;> simp [hiringNull, hs, hc]

/-! ## Article 16 -/

/-- Source: DL 53-B/2021 [corpo] art. 16 n.º 3 (vigor 2024-01-30). An IVA-equivalent amount found deducted or unused
(`due`) is discounted from the next transfer (`next`); the remainder, if any, is demanded. Returns (discount,
demanded). -/
def ivaCorrection (due next : Cents) : Cents × Cents :=
  let disc := min due next
  (disc, due - disc)

theorem ivaCorrection_sum (due next : Cents) (hd : 0 ≤ due) (hn : 0 ≤ next) :
    (ivaCorrection due next).1 + (ivaCorrection due next).2 = due ∧
    0 ≤ (ivaCorrection due next).1 ∧ 0 ≤ (ivaCorrection due next).2 ∧
    (ivaCorrection due next).1 ≤ next := by
  unfold Cents at *
  simp only [ivaCorrection, Int.min_def]
  split <;> omega

/-- Source: DL 53-B/2021 [corpo] art. 16 n.º 4 (vigor 2024-01-30). Years the supporting documents must be archived:
six, or longer if a tax retention period requires it. -/
def archiveYears (taxRetentionYears : Nat) : Nat := max 6 taxRetentionYears

/-- Source: DL 53-B/2021 [corpo] art. 16 n.º 7 a)–d) (vigor 2024-01-30). Payment to beneficiaries requires treasury
availability, regular tax and contributory status, regular status before European funds, and no suspension. -/
def paymentAllowed (treasury taxContribOk euFundsOk suspended : Bool) : Bool :=
  treasury && taxContribOk && euFundsOk && !suspended

/-- Source: DL 53-B/2021 [corpo] art. 16 n.º 9 (vigor 2024-01-30). «Recuperar Portugal» promotes recovery through
execução fiscal when the amount was unduly received or not justified and not restituted by the stipulated day. -/
def recoveryByExecution (unduly unjustified restituted : Bool) (stipulated today : Nat) : Bool :=
  (unduly || unjustified) && !restituted && decide (stipulated < today)

end Law.Acts.DL_53_B_2021.P007
