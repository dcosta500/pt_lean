import Law.Common

/-!
# DLR 18/2020/M (Madeira regional budget for 2021), batch 013

## Validity
DLR 40/2023/M art. 6 n.º 4 revoked art. 58, from 2023-08-04 (art. 8 n.º 1). N.ºs 1 to 3 put
another payment for the work of 2021 in its place. The DB still prints art. 58 as in force. For
that article this module formalizes the text before the revocation.

## Articles formalized
All `[decreto]`: 3, 7, 8, 10, 11, 24, 25, 28, 29, 30, 33, 43, 48, 51, 52, 54, 56,
58, 59, 62, 65, 68, 70, 72. Triaged: none (every article carries a decidable rule).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`); `scaled x r = x * r` is in 10⁻⁵ cent and is
  never rounded (the statute does not say how to round).
* Amounts the text leaves to another act (the net-debt increase "resultante da lei que aprova o Orçamento
  do Estado para 2021", the ajudas de custo of art. 54 n.º 5, the points needed for a mandatory change of
  remuneratory position in art. 68) are parameters.
* Judgment calls ("devidamente fundamentados", "de forma continuada e relevante", "devido à pandemia")
  are `Bool` inputs.
* Art. 7 n.º 4 ("Acrescem ao valor previsto nos números anteriores os montantes dos saldos ...") is read
  as adding the unused 2020 balances to the general ceiling of n.º 1, the hospital ceiling of n.º 3
  staying at € 158 700 000. The text does not say how the balances are split between the two.
* Art. 56: "31 de dezembro do ano letivo seguinte" is read as 31 December of the calendar year in
  which the following school year begins; the payment date "1 de janeiro do ano letivo seguinte" is then
  the next day (`art56_payment_after_deadline`).
* Art. 72 is read with DLR 42-A/2016/M art. 59 n.º 7 (read from the DB): the rate applies to the annual
  base remuneration including holiday and Christmas subsidies (14 monthly payments for a full year),
  while the brackets (750, 920, ... €) are monthly remuneration.

## Theorems worth reading
* `insularity_raise_lowers_total_pay`: at each of the five bracket limits of art. 72 n.º 1, a 1-cent
  monthly raise lowers the subsidy by € 49 to € 98, so total annual pay (14 × monthly + subsidy) falls.
  Non-marginal brackets create a notch.
* `insularity_minimum_never_binds_in_b`: the € 140 minimum of n.º 2 is idle in bracket b) for a full year.
* `insularity_table_same_as_2017`: the 2021 table is identical to the 2017 table of DLR 42-A/2016/M
  art. 59 n.º 9-10.
* `art29_no_competent_entity_above_300k`: art. 29 n.º 3 sends an increase that exceeds the 10 % margin
  to the entity competent "nos termos do n.º 1" for the total, but n.º 1 names no entity above
  € 300 000. Note only: art. 28 n.º 1 f) (Conselho do Governo, "sem limite") covers it.
* `sesaram_exempt_band`: SESARAM may commit between € 300 000 and € 500 000 without the finance
  authorisation every other public entity needs (art. 33).
* `art25_request_before_delivery`, `art59_despacho_deadline`, `art48_deadlines`.

## Findings
None. The notch of art. 72 is described with its theorem above.

## Notes (not findings)
* Art. 52 n.º 1 says "à data de entrada em vigor da presente lei" in a regional decree (wording copied
  from the State budget law); n.º 1 says "podem ser ... prorrogadas" while n.º 3 makes the extension
  automatic unless objected to: modelled as automatic.
* Art. 30 n.º 2 c) names the President and the regional secretaries but not the Vice-President, who
  appears in art. 28 n.º 1 d).
* Art. 24 n.º 1 g) already excludes cofinanced projects from the capital-transfer freeze, which
  overlaps with the automatic unfreezing of cofinanced appropriations in n.º 4.
* Art. 54 n.º 3 points to "n.º 3 do artigo 23.º" (not in this batch, not checked); modelled as a Bool.
* The whole act is the 2021 budget; several articles are expressly limited to 2021 (48, 54, 58, 59, 72)
  but carry real rules, so they are formalized rather than triaged as superseded.

## Left out
Purely organisational clauses (art. 3 n.º 1 and 3, art. 7 n.º 2, art. 62 n.º 3, art. 70 n.º 5-6).
-/

namespace Law.Acts.DLR_18_2020_M.P013

open Law

/-- Whole euros to cents. -/
def euro (e : Int) : Cents := e * 100

/-! ## Art. 3: OPRAM 2019 -/

/-- Source: DLR 18/2020/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Date to which unexecuted OPRAM-2019 contratos-programa are extended. -/
def opramExtensionDate : Date := ⟨2021, 12, 31⟩

structure OpramContract where
  opram2019 : Bool
  /-- not executed in 2020, wholly or partly -/
  unexecutedIn2020 : Bool
  /-- judgment: the non-execution was due to the COVID-19 pandemic -/
  dueToCovid : Bool
  originalEnd : Date

/-- Source: DLR 18/2020/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Automatic extension to 31-12-2021 of OPRAM-2019 contratos-programa not executed in 2020 because of COVID-19. -/
def opramContractEnd (c : OpramContract) : Date :=
  if c.opram2019 && c.unexecutedIn2020 && c.dueToCovid && decide (c.originalEnd < opramExtensionDate)
  then opramExtensionDate else c.originalEnd

theorem opram_extension_never_shortens (c : OpramContract) : c.originalEnd ≤ opramContractEnd c := by
  unfold opramContractEnd
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact Nat.le_of_lt h.2
  · exact Nat.le_refl _

/-! ## Art. 7 and 8: borrowing -/

/-- Source: DLR 18/2020/M [decreto] art. 7 n.º 3 (vigor 1900-01-01). Ceiling on the net-debt increase from new loans for the new Hospital Central da Madeira. -/
def hospitalNetDebtCap : Cents := euro 158700000

/-- Source: DLR 18/2020/M [decreto] art. 7 n.º 1 e n.º 4 (vigor 1900-01-01). Net-debt increase allowed: general part up to the amount set by the OE 2021 law (`oeCeiling`, a parameter) plus unused 2020 balances; hospital part up to € 158 700 000. -/
def art7Allowed (oeCeiling unused2020 generalIncrease hospitalIncrease : Cents) : Prop :=
  generalIncrease ≤ oeCeiling + unused2020 ∧ hospitalIncrease ≤ hospitalNetDebtCap

instance (a b c d : Cents) : Decidable (art7Allowed a b c d) := by unfold art7Allowed; infer_instance

/-- Source: DLR 18/2020/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). Maximum total net-debt increase. -/
def art7MaxIncrease (oeCeiling unused2020 : Cents) : Cents := oeCeiling + unused2020 + hospitalNetDebtCap

/-- Source: DLR 18/2020/M [decreto] art. 8 (vigor 1900-01-01). Maximum term of the loans, in years. -/
def art8MaxTermYears : Nat := 50

/-- Source: DLR 18/2020/M [decreto] art. 8 a) a d) (vigor 1900-01-01). Borrowing ceiling: net-debt increase of art. 7 + regularisation of overdue debts + amortisations of the year + other debt-reducing operations at market cost. -/
def art8Ceiling (netDebtIncrease regularisation amortisations otherReductions : Cents) : Cents :=
  netDebtIncrease + regularisation + amortisations + otherReductions

/-- Source: DLR 18/2020/M [decreto] art. 8 (vigor 1900-01-01). A loan operation is authorised when its amount fits the ceiling and its term is at most 50 years. -/
def art8Allowed (amount : Cents) (termYears : Nat) (a b c d : Cents) : Prop :=
  amount ≤ art8Ceiling a b c d ∧ termYears ≤ art8MaxTermYears

theorem art8_ceiling_covers_art7 (a b c d : Cents) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    a ≤ art8Ceiling a b c d := by
  unfold art8Ceiling; unfold Cents at *; omega

/-! ## Art. 10: borrowing by public entities -/

structure Entity10 where
  /-- in the general-government universe in national accounts -/
  inAP : Bool
  /-- company of the regional public business sector -/
  regionalSEE : Bool
  /-- negative equity on an annual basis -/
  negativeEquity : Bool

inductive Op10 where
  | financing (withCreditInstitution : Bool) (termOverOneYear : Bool)
  | derivative

/-- Source: DLR 18/2020/M [decreto] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Prior authorisation of the finance member is needed. -/
def needsAuth10 (e : Entity10) : Op10 → Bool
  | .financing ci _ => e.inAP || (e.regionalSEE && e.negativeEquity && ci)
  | .derivative => e.inAP

/-- Source: DLR 18/2020/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion of the finance member is needed (public entities outside the AP universe, financing over one year or derivatives). -/
def needsOpinion10 (e : Entity10) : Op10 → Bool
  | .financing _ long => !e.inAP && long
  | .derivative => !e.inAP

/-- Source: DLR 18/2020/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required authorisation / opinion was obtained. -/
def effective10 (e : Entity10) (op : Op10) (hasAuth hasOpinion : Bool) : Bool :=
  (!needsAuth10 e op || hasAuth) && (!needsOpinion10 e op || hasOpinion)

/-- A loss-making SEE company outside the AP taking a long bank loan needs both controls. -/
theorem art10_double_control :
    needsAuth10 ⟨false, true, true⟩ (.financing true true) = true ∧
    needsOpinion10 ⟨false, true, true⟩ (.financing true true) = true := ⟨rfl, rfl⟩

/-! ## Art. 11: active operations -/

/-- Source: DLR 18/2020/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ceiling on active operations, € 200 million. -/
def activeOpsCap : Cents := euro 200000000

/-- Source: DLR 18/2020/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Active operations count principal plus capitalised interest; treasury applications and restructurings/consolidations of credits do not count. -/
def activeOpsAllowed (principal capitalisedInterest _treasuryApplications _restructurings : Cents) : Prop :=
  principal + capitalisedInterest ≤ activeOpsCap

/-! ## Art. 24: cativações -/

inductive Rubrica where
  | horasExtra | outrosAbonos | bensServicos | transfCorrentes | subsidios | bensCapital | transfCapital
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 18/2020/M [decreto] art. 24 n.º 1 a) a g) (vigor 1900-01-01). Freeze rate per economic classification. -/
def cativacaoRate : Rubrica → Rate
  | .horasExtra => 45000
  | .outrosAbonos => 25000
  | .bensServicos => 25000
  | .transfCorrentes => 25000
  | .subsidios => 35000
  | .bensCapital => 25000
  | .transfCapital => 25000
  | .other => 0

structure Dotacao where
  rubrica : Rubrica
  amount : Cents
  /-- service/fund/AP-company of n.º 1, appropriation for running costs or Plan investments -/
  inScope : Bool
  /-- carve-out inside the alínea (subsídio de insularidade; SFA staff / health transfers; concessions; cofinanced projects) -/
  alineaException : Bool
  /-- one of the purposes of n.º 2 a) to l) -/
  excludedPurpose : Bool
  /-- Serviço de Saúde da RAM, EPERAM -/
  sesaram : Bool
  /-- EU-cofinanced with an approved application (n.º 4) -/
  cofinancedApproved : Bool
  deriving Repr

/-- Source: DLR 18/2020/M [decreto] art. 24 n.º 1 a n.º 4 (vigor 1900-01-01). Frozen amount (10⁻⁵ cent): rate of n.º 1 unless out of scope, excepted in the alínea, excluded by n.º 2, SESARAM for b)/c) goods and services (n.º 3), or cofinanced with approved application (n.º 4). -/
def cativo (d : Dotacao) : Int :=
  if !d.inScope || d.alineaException || d.excludedPurpose || d.cofinancedApproved
     || (d.sesaram && d.rubrica == .bensServicos) then 0
  else scaled d.amount (cativacaoRate d.rubrica)

theorem cativo_at_most_45pct (d : Dotacao) (h : 0 ≤ d.amount) :
    cativo d ≤ scaled d.amount 45000 := by
  unfold cativo scaled
  split
  · unfold Cents at h; have : (0:Int) ≤ d.amount * 45000 := Int.mul_nonneg h (by decide)
    omega
  · cases hr : d.rubrica <;> simp only [cativacaoRate] <;> unfold Cents at h <;> omega

/-! ## Art. 25: saldos de gerência -/

/-- Source: DLR 18/2020/M [decreto] art. 25 n.º 1 (vigor 1900-01-01). Deadline to deliver SFA own-revenue balances to the regional treasury. -/
def saldosDeliveryDeadline : Date := ⟨2022, 4, 29⟩

/-- Source: DLR 18/2020/M [decreto] art. 25 n.º 2 (vigor 1900-01-01). Deadline for the request to be dispensed from delivering the balances. -/
def dispensaRequestDeadline : Date := ⟨2022, 2, 28⟩

structure Saldo25 where
  sfa : Bool
  /-- in the AP universe: n.º 4 applies instead (balances go first to past-year debts) -/
  inAP : Bool
  dispensaRequest : Option Date
  justified : Bool
  dispensaGranted : Bool

/-- Source: DLR 18/2020/M [decreto] art. 25 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). Must the balance be delivered by 29-04-2022? -/
def mustDeliver25 (s : Saldo25) : Bool :=
  let dispensed := match s.dispensaRequest with
    | some r => decide (r ≤ dispensaRequestDeadline) && s.justified && s.dispensaGranted
    | none => false
  s.sfa && !s.inAP && !dispensed

theorem art25_request_before_delivery : dispensaRequestDeadline < saldosDeliveryDeadline := by decide

/-- A late dispensation request cannot exempt the service. -/
theorem art25_late_request_useless (r : Date) (h : dispensaRequestDeadline < r) (j g : Bool) :
    mustDeliver25 ⟨true, false, some r, j, g⟩ = true := by
  have : ¬ (r ≤ dispensaRequestDeadline) := fun h' => absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [mustDeliver25, this]

/-! ## Art. 28 / 29 / 30: competence to authorise expenses -/

inductive Authority where
  | diretorRegional | orgaoSFA | secretario | vicePresidente | presidente | conselho
  deriving DecidableEq, Repr

/-- Source: DLR 18/2020/M [decreto] art. 28 n.º 1 a) a f) (vigor 1900-01-01). Expense ceilings in public-procurement procedures (`none` = no limit). -/
def limit28 : Authority → Option Cents
  | .diretorRegional => some (euro 100000)
  | .orgaoSFA => some (euro 200000)
  | .secretario => some (euro 3750000)
  | .vicePresidente => some (euro 5000000)
  | .presidente => some (euro 7500000)
  | .conselho => none

/-- Source: DLR 18/2020/M [decreto] art. 28 n.º 1 e n.º 2 (vigor 1900-01-01). Competence to authorise a procurement expense; the article does not apply to public companies in the AP universe. -/
def competent28 (a : Authority) (amount : Cents) (apCompany : Bool) : Option Bool :=
  if apCompany then none
  else some (match limit28 a with | some l => decide (amount ≤ l) | none => true)

theorem art28_conselho_always (x : Cents) : competent28 .conselho x false = some true := rfl

/-- Source: DLR 18/2020/M [decreto] art. 29 n.º 1 a) e b) (vigor 1900-01-01). Ceilings for itemised expenses in approved activity plans. -/
def limit29 : Authority → Option Cents
  | .diretorRegional => some (euro 150000)
  | .orgaoSFA => some (euro 300000)
  | _ => none

/-- Source: DLR 18/2020/M [decreto] art. 29 n.º 1 (vigor 1900-01-01). Entities competent under art. 29 n.º 1 for a total amount. -/
def competent29 (a : Authority) (total : Cents) : Bool :=
  match limit29 a with | some l => decide (total ≤ l) | none => false

/-- Source: DLR 18/2020/M [decreto] art. 29 n.º 2 e n.º 3 (vigor 1900-01-01). Competence is kept for changes, variants, price revisions and additional contracts whose total cost is at most 10 % of the initial competence limit; above that the increase goes to whoever is competent for the total. -/
def keepsCompetence29 (a : Authority) (changesCost : Cents) : Bool :=
  match limit29 a with | some l => decide (changesCost * 10 ≤ l) | none => false

theorem art29_no_competent_entity_above_300k (a : Authority) (t : Cents) (h : euro 300000 < t) :
    competent29 a t = false := by
  unfold euro Cents at *
  cases a <;> simp [competent29, limit29, euro] <;> omega

/-- Plans raise the director's and SFA limits by half relative to art. 28. -/
theorem art29_vs_art28 :
    limit29 .diretorRegional = (limit28 .diretorRegional).map (· * 3 / 2) ∧
    limit29 .orgaoSFA = (limit28 .orgaoSFA).map (· * 3 / 2) := by decide

/-- Source: DLR 18/2020/M [decreto] art. 30 n.º 2 a) a c) (vigor 1900-01-01). Ceilings for expenses executing approved multi-year plans (President and secretaries without limit). -/
def limit30 : Authority → Option (Option Cents)
  | .diretorRegional => some (some (euro 500000))
  | .orgaoSFA => some (some (euro 1000000))
  | .secretario => some none
  | .presidente => some none
  | _ => none   -- not named in n.º 2

/-- Source: DLR 18/2020/M [decreto] art. 30 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). Multi-year commitment: needs prior finance authorisation (n.º 1), unless the entity has no arrears and only own revenue or EU cofinancing is involved, in which case its own direction organ decides (n.º 4). -/
def needsFinanceAuth30 (noArrears onlyOwnOrEURevenue : Bool) : Bool :=
  !(noArrears && onlyOwnOrEURevenue)

/-- Source: DLR 18/2020/M [decreto] art. 30 n.º 2 (vigor 1900-01-01). May authority `a` authorise multi-year plan expense `x` (given the n.º 1 authorisation)? -/
def competent30 (a : Authority) (x : Cents) : Bool :=
  match limit30 a with
  | some (some l) => decide (x ≤ l)
  | some none => true
  | none => false

/-! ## Art. 33: prior finance authorisation for commitments -/

inductive Entity33 where
  | sesaram | issm | other
  deriving DecidableEq

/-- Source: DLR 18/2020/M [decreto] art. 33 n.º 1 a n.º 3 (vigor 1900-01-01). Commitments over € 300 000 need prior finance authorisation; SESARAM is dispensed up to € 500 000; ISSM is outside n.º 1. -/
def needsAuth33 (e : Entity33) (x : Cents) : Bool :=
  match e with
  | .issm => false
  | .sesaram => decide (euro 500000 < x)
  | .other => decide (euro 300000 < x)

theorem sesaram_exempt_band (x : Int) (h1 : euro 300000 < x) (h2 : x ≤ euro 500000) :
    needsAuth33 .other x = true ∧ needsAuth33 .sesaram x = false := by
  unfold euro at h1 h2
  simp only [needsAuth33, euro, decide_eq_true_eq, decide_eq_false_iff_not, Int.not_lt]
  exact ⟨by omega, by omega⟩

/-! ## Art. 43: health contratos-programa -/

/-- Source: DLR 18/2020/M [decreto] art. 43 n.º 2 (vigor 1900-01-01). Maximum duration, in years, of multi-year charges of Rede Regional de Cuidados Continuados contratos-programa. -/
def art43MaxYears : Nat := 3

/-- Source: DLR 18/2020/M [decreto] art. 43 n.º 1 e n.º 2 (vigor 1900-01-01). A contrato-programa is valid with a prior favourable finance opinion and multi-year charges of at most 3 years; it is effective from signature. -/
def valid43 (financeOpinionFavourable : Bool) (years : Nat) : Bool :=
  financeOpinionFavourable && decide (years ≤ art43MaxYears)

/-! ## Art. 48: recruitment map -/

/-- Source: DLR 18/2020/M [decreto] art. 48 n.º 1 (vigor 1900-01-01). In 2021 the consolidated recruitment map is approved per semester, by day 15 of the 2nd month of the semester. -/
def recruitmentMapDeadline (semester : Fin 2) : Date :=
  ⟨2021, 6 * semester.val + 2, 15⟩

theorem art48_deadlines :
    recruitmentMapDeadline 0 = ⟨2021, 2, 15⟩ ∧ recruitmentMapDeadline 1 = ⟨2021, 8, 15⟩ := by decide

/-! ## Art. 51: accumulated holidays -/

/-- Source: DLR 18/2020/M [decreto] art. 51 n.º 1 e n.º 2 (vigor 1900-01-01). Last day to take holidays that fell due in a given year (2019 if not taken in 2020; 2020 and 2021); other years follow the general regime (`none`). -/
def holidayDeadline (dueYear : Nat) (takenIn2020 : Bool) : Option Date :=
  if (dueYear = 2019 && !takenIn2020) || dueYear = 2020 || dueYear = 2021 then some ⟨2022, 12, 31⟩
  else none

/-- Source: DLR 18/2020/M [decreto] art. 51 n.º 2 e n.º 3 (vigor 1900-01-01). An accumulation plan is admissible if agreed by the head of service and the worker and if it keeps one block of at least 10 consecutive working days. -/
def holidayPlanOk (agreed : Bool) (blocksWorkingDays : List Nat) : Bool :=
  agreed && blocksWorkingDays.any (fun b => decide (10 ≤ b))

/-! ## Art. 52: extension of mobility -/

structure Mobility52 where
  existingAtEntry : Bool
  maxEnd : Date
  /-- express objection by an organism, or by the worker where his consent was needed -/
  objection : Bool

/-- Source: DLR 18/2020/M [decreto] art. 52 n.º 1 a n.º 3 (vigor 1900-01-01). Mobility / public-interest assignments whose maximum term falls in 2021 (or ends on 31-12-2020) run until 31-12-2021 unless expressly objected to. -/
def mobilityEnd (m : Mobility52) : Date :=
  let eligible := (m.existingAtEntry && m.maxEnd.y == 2021) || m.maxEnd == ⟨2020, 12, 31⟩
  if eligible && !m.objection then ⟨2021, 12, 31⟩ else m.maxEnd

/-! ## Art. 54: budget-balance measures -/

inductive Act54 where
  | nomeacaoDirigente
  | diplomaOrganico
  | equipaMultidisciplinar
  | estruturaMissao (raisesSpending : Bool)
  | cedenciaIP (raisesHeadcount : Bool) (gestorOrDirigente : Bool)
  | mobilidadeExterna (originPays : Bool)
  | regressoLicenca (rightToPost : Bool)
  | recrutamentoInterno (raisesHeadcount : Bool)
  | mobilidadeInterna (raisesHeadcount : Bool)
  | mobilidadeDocenteNaoLetiva
  | cedenciaSEE (gestorOrDirigente : Bool)
  | other

/-- Source: DLR 18/2020/M [decreto] art. 54 n.º 1 a) a g) (vigor 1900-01-01). Acts needing the prior opinion of the finance member during 2021. -/
def needsOpinion54 (year : Nat) : Act54 → Bool
  | .nomeacaoDirigente | .diplomaOrganico | .equipaMultidisciplinar => year == 2021
  | .estruturaMissao s => year == 2021 && s
  | .cedenciaIP h g => year == 2021 && h && !g
  | .mobilidadeExterna o => year == 2021 && o
  | .regressoLicenca r => year == 2021 && !r
  | _ => false

/-- Source: DLR 18/2020/M [decreto] art. 54 n.º 2 a) a d) (vigor 1900-01-01). Acts to be communicated to the finance member. -/
def needsCommunication54 : Act54 → Bool
  | .recrutamentoInterno h => h
  | .mobilidadeInterna h => h
  | .mobilidadeDocenteNaoLetiva => true
  | .cedenciaSEE g => !g
  | _ => false

/-- Source: DLR 18/2020/M [decreto] art. 54 n.º 6 (vigor 1900-01-01). Acts done without the opinion of n.º 1 or the communication of n.º 2 are null. -/
def valid54 (year : Nat) (a : Act54) (opinion communicated : Bool) : Bool :=
  (!needsOpinion54 year a || opinion) && (!needsCommunication54 a || communicated)

/-- Source: DLR 18/2020/M [decreto] art. 54 n.º 3 (vigor 1900-01-01). In 2021, mobility between direct (and indirect) administration services requires the transfer of the appropriation of art. 23 n.º 3 (`transferred`). -/
def mobilityLawful54 (year : Nat) (betweenRegionalServices transferred : Bool) : Bool :=
  !(year == 2021 && betweenRegionalServices) || transferred

/-- Source: DLR 18/2020/M [decreto] art. 54 n.º 4 (vigor 1900-01-01). In 2021 the pay of técnicos especialistas set by Conselho de Governo resolution must respect the maximum pay limit of DL 11/2012 (parameter `cap`). -/
def specialistPayOk (pay cap : Cents) : Bool := decide (pay ≤ cap)

/-! ## Art. 56: fixed-term teachers -/

/-- Source: DLR 18/2020/M [decreto] art. 56 n.º 1 (vigor 1900-01-01). Expiry compensation is not due if a new contract is signed by 31 December of the following school year (`nextSchoolYear` = calendar year in which it starts). -/
def art56Deadline (nextSchoolYear : Nat) : Date := ⟨nextSchoolYear, 12, 31⟩

/-- Source: DLR 18/2020/M [decreto] art. 56 n.º 2 (vigor 1900-01-01). The compensation is only paid from 1 January of the following school year. -/
def art56PayableFrom (nextSchoolYear : Nat) : Date := ⟨nextSchoolYear + 1, 1, 1⟩

/-- Source: DLR 18/2020/M [decreto] art. 56 n.º 1 (vigor 1900-01-01). Is the expiry compensation due? -/
def art56CompensationDue (nextSchoolYear : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some d => !decide (d ≤ art56Deadline nextSchoolYear)
  | none => true

theorem art56_payment_after_deadline (n : Nat) : art56Deadline n < art56PayableFrom n := by
  show Date.key _ < Date.key _
  simp only [Date.key, art56Deadline, art56PayableFrom]; omega

/-! ## Art. 58: COVID-19 compensation for SESARAM staff -/

/-- Source: DLR 18/2020/M [decreto] art. 58 a) e b) (vigor 1900-01-01). Extra holiday days: one per 80 h of normal work and one per 48 h of overtime worked during the emergency. -/
def covidHolidayDays (eligible : Bool) (normalHours overtimeHours : Nat) : Nat :=
  if eligible then normalHours / 80 + overtimeHours / 48 else 0

/-- Source: DLR 18/2020/M [decreto] art. 58 c) (vigor 1900-01-01). One-off performance bonus of 55 % of monthly base pay (10⁻⁵ cent). -/
def covidBonus (eligible : Bool) (monthlyBase : Cents) : Int :=
  if eligible then scaled monthlyBase 55000 else 0

/-! ## Art. 59: shortage medical specialties -/

/-- Source: DLR 18/2020/M [decreto] art. 59 n.º 3 (vigor 1900-01-01). The joint despacho is due within 30 days of publication (DR of 2020-12-31). -/
def art59DespachoDeadline : Date := Date.addDays ⟨2020, 12, 31⟩ 30

theorem art59_despacho_deadline : art59DespachoDeadline = ⟨2021, 1, 30⟩ := by decide

structure Medico59 where
  inMedicalCareer : Bool
  shortageSpecialty : Bool
  sesaram : Bool
  /-- judgment: exceptional and duly reasoned -/
  exceptionalReasoned : Bool
  beyondNormalHours : Bool
  weeklyRestKept : Bool
  otherShortageIncentive : Bool

/-- Source: DLR 18/2020/M [decreto] art. 59 n.º 1, n.º 4 e n.º 6 (vigor 1900-01-01). Eligibility for the extra pay for production beyond normal hours, until 31-12-2021; not cumulable with other shortage incentives. -/
def eligible59 (m : Medico59) (when : Date) : Bool :=
  decide (when ≤ ⟨2021, 12, 31⟩) && m.inMedicalCareer && m.shortageSpecialty && m.sesaram
    && m.exceptionalReasoned && m.beyondNormalHours && m.weeklyRestKept && !m.otherShortageIncentive

/-! ## Art. 62: QUAR -/

/-- Source: DLR 18/2020/M [decreto] art. 62 n.º 2 (vigor 1900-01-01). The common objectives of n.º 1 must weigh at least 40 % in the 2021 QUAR. -/
def quarOk (commonObjectivesWeight : Rate) : Bool := decide (40000 ≤ commonObjectivesWeight)

/-! ## Art. 65: service-acquisition contracts -/

inductive Exemption65 where
  /-- n.º 7: outside n.º 1 to 5 -/
  | full
  /-- n.º 8: outside n.º 2 and 4 -/
  | outside2and4
  | none
  deriving DecidableEq

structure Contract65 where
  exemption : Exemption65
  /-- n.º 3 dispensation by the member responsible -/
  dispensed : Bool
  /-- renewal or new contract with the same object and/or counterparty as one in force in 2020 -/
  sameAs2020 : Bool
  value : Cents
  paid2020 : Cents
  unitPrice : Option (Cents × Cents)  -- (2021, 2020), when arithmetically determinable
  /-- new contract with a different object that exceeds the n.º 1 ceiling -/
  newObjectOverCeiling : Bool
  /-- n.º 4 authorisation (with compensation or dispensed from it) -/
  authorisedN4 : Bool
  /-- working day of the following month on which it was communicated -/
  communicatedOnWorkingDay : Nat

/-- Source: DLR 18/2020/M [decreto] art. 65 n.º 1 (vigor 2021-07-01). Global non-cofinanced charges may not exceed those paid in 2020. -/
def globalOk65 (total2021 total2020 : Cents) (dispensed : Bool) : Bool :=
  dispensed || decide (total2021 ≤ total2020)

/-- Source: DLR 18/2020/M [decreto] art. 65 n.º 2 a n.º 5, n.º 7, n.º 8 e n.º 12 (vigor 2021-07-01). A contract is lawful (otherwise null) if it respects the 2020 value and unit price (n.º 2), has the n.º 4 authorisation when needed, and is communicated within the first 10 working days of the following month (n.º 5), with the exemptions of n.º 3, 7 and 8. -/
def lawful65 (c : Contract65) : Bool :=
  if c.exemption == .full then true
  else
    let n2 := c.exemption == .outside2and4 || c.dispensed || !c.sameAs2020 ||
      (decide (c.value ≤ c.paid2020) &&
        match c.unitPrice with | some (u, u0) => decide (u ≤ u0) | none => true)
    let n4 := c.exemption == .outside2and4 || !c.newObjectOverCeiling || c.authorisedN4
    let n5 := decide (1 ≤ c.communicatedOnWorkingDay) && decide (c.communicatedOnWorkingDay ≤ 10)
    n2 && n4 && n5

/-! ## Art. 68: integration of workers of restructured entities -/

/-- Source: DLR 18/2020/M [decreto] art. 68 n.º 1 e n.º 2 (vigor 1900-01-01). Eligibility: already in the regional public administration universe on 31-12-2011 and express acceptance. -/
def eligible68 (inUniverseOn20111231 accepts : Bool) : Bool := inUniverseOn20111231 && accepts

/-- Source: DLR 18/2020/M [decreto] art. 68 n.º 5 (vigor 1900-01-01). One point per full year of seniority; the positions gained from them are capped at 2 (`pointsPerPosition` comes from the general regime, a parameter). -/
def positionsGained68 (fullYears pointsPerPosition : Nat) : Nat :=
  min 2 (fullYears / pointsPerPosition)

theorem positions68_le_two (y p : Nat) : positionsGained68 y p ≤ 2 := Nat.min_le_left _ _

/-! ## Art. 70: personnel information -/

/-- Source: DLR 18/2020/M [decreto] art. 70 n.º 3 (vigor 1900-01-01). Data are loaded in SITEPR quarterly (periods per year). -/
def sitepriLoadsPerYear : Nat := 4

/-- Source: DLR 18/2020/M [decreto] art. 70 n.º 4 a) (vigor 1900-01-01). For each month following a breach, 10 % of the appropriations are frozen or 10 % of the transfers withheld (10⁻⁵ cent). -/
def art70Sanction (breach : Bool) (monthlyAppropriationOrTransfer : Cents) : Int :=
  if breach then scaled monthlyAppropriationOrTransfer 10000 else 0

/-! ## Art. 72: subsídio de insularidade 2021 -/

/-- Source: DLR 18/2020/M [decreto] art. 72 n.º 1 a) a f) (vigor 1900-01-01). Rate by monthly remuneration bracket. -/
def insularityRate (monthly : Cents) : Rate :=
  if monthly ≤ euro 750 then 2000
  else if monthly ≤ euro 920 then 1500
  else if monthly ≤ euro 1400 then 1000
  else if monthly ≤ euro 1900 then 750
  else if monthly ≤ euro 2800 then 500
  else 250

/-- Source: DLR 18/2020/M [decreto] art. 72 n.º 1 e n.º 2 (vigor 1900-01-01). Subsidy (10⁻⁵ cent) = rate × annual base, with a € 140 floor in brackets a) to c). -/
def insularitySubsidy (monthly annualBase : Cents) : Int :=
  let v := scaled annualBase (insularityRate monthly)
  if monthly ≤ euro 1400 then max v (euro 140 * 100000) else v

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 7 (vigor 2016-12-30). Annual base remuneration of the previous year including holiday and Christmas subsidies: 14 monthly payments for a full year. -/
def fullYearBase (monthly : Cents) : Cents := 14 * monthly

/-- Total annual pay for a full year: base plus subsidy (10⁻⁵ cent). -/
def totalPay (monthly : Cents) : Int := fullYearBase monthly * 100000 + insularitySubsidy monthly (fullYearBase monthly)

/-- At each bracket limit a 1-cent monthly raise lowers total annual pay. -/
theorem insularity_raise_lowers_total_pay :
    [euro 750, euro 920, euro 1400, euro 1900, euro 2800].all
      (fun t => decide (totalPay (t + 1) < totalPay t)) = true := by decide

/-- Size of the drops (in cents of subsidy): € 52.50, € 53.20, € 49.00, € 66.50, € 98.00. -/
theorem insularity_subsidy_drops :
    [euro 750, euro 920, euro 1400, euro 1900, euro 2800].map
      (fun t => (insularitySubsidy t (fullYearBase t) - insularitySubsidy (t+1) (fullYearBase (t+1))) / 100000)
      = [5249, 5320, 4899, 6649, 9799] := by decide

theorem insularity_minimum_never_binds_in_b (m : Int) (h1 : euro 750 < m) (h2 : m ≤ euro 920) :
    euro 140 * 100000 ≤ scaled (fullYearBase m) (insularityRate m) := by
  have a1 : (75000 : Int) < m := h1
  have a2 : m ≤ (92000 : Int) := h2
  have b1 : ¬ (m ≤ euro 750) := fun h => by
    have : m ≤ (75000 : Int) := h
    omega
  have hr : insularityRate m = 1500 := by
    rw [insularityRate, if_neg b1, if_pos h2]
  rw [hr]
  show (1400000000 : Int) ≤ 14 * m * 1500
  omega

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 9 a) a f) (vigor 2016-12-30). The 2017 insularity-subsidy rate table. -/
def insularityRate2017 (monthly : Cents) : Rate :=
  if monthly ≤ euro 750 then 2000
  else if monthly ≤ euro 920 then 1500
  else if monthly ≤ euro 1400 then 1000
  else if monthly ≤ euro 1900 then 750
  else if monthly ≤ euro 2800 then 500
  else 250

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 10 (vigor 2016-12-30). Minimum of € 140 for brackets a) to c), 2017. -/
def insularitySubsidy2017 (monthly annualBase : Cents) : Int :=
  let v := scaled annualBase (insularityRate2017 monthly)
  if monthly ≤ euro 1400 then max v (euro 140 * 100000) else v

/-- The 2021 brackets, rates and floor are unchanged since 2017. -/
theorem insularity_table_same_as_2017 (m b : Cents) :
    insularitySubsidy m b = insularitySubsidy2017 m b := rfl

end Law.Acts.DLR_18_2020_M.P013
