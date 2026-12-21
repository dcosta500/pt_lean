import Law.Common

/-!
# Decreto-Lei n.º 18/2016 (execution of the 2016 State Budget), batch 014

Published in DR n.º 72/2016, Série I, of 2016-04-13; art. 103 (read): "entra em vigor no dia seguinte ao da sua
publicação" (`entradaEmVigor` = 2016-04-14). Art. 102 (read): effects from the entry into force of the Budget law
(not used for any computation here).

## Articles formalized
* 66: reporting deadlines of the autonomous regions to DGO (a) art. 63 data, day 10; b) monthly execution, day 15 of
  the next month; d) reclassified entities, end of the month after the quarter; e) debt-limit data, end of the next
  month; c) and n.º 2 have no date).
* 68: local subsector (n.º 4 monthly arrears data by day 10; n.os 5-6 quarterly within 10 days of the quarter's end;
  n.º 1 a) art. 63 data; n.os 2, 3, 7 without a date in the text).
* 69: social security (n.º 1 day 7; n.º 2 b) day 18, c) day 18 after the quarter, d) and f) end of the month after
  the quarter, e) 31 January and 31 July).
* 72, 73: information on disability / domestic-violence budget lines: 60 days after entry into force (budgeted
  amounts), 2017-02-28 (execution).
* 74: transfers to foundations (IGF prior parecer within 20 days, exceptions for regions and municipalities, effect
  of silence via CPA art. 92 n.º 5, municipal communication within 30 days).
* 77: IFAP specific Treasury operations, ceiling 15 000 000 €, regularization on sale or EU reimbursement.
* 80: who must report real-estate revenue to DGTF, deadline 2016-06-30.
* 81: onerosity counterparts (2016 collection of 2014-2015 unpaid amounts, suspension of financing contracts,
  MNE exemption).
* 82: DGTF parecer for renewal of 1990-2005 leases; contracts sent 90 days before the opposition period opens.
* 84: AMA favourable parecer and DGTF communication for leases of service counters; nullity.
* 90: control of recruitment in 2016 (cumulative requirements, six-month re-authorization, researcher exception,
  nullity, transitional n.º 7).
* 96: operating expenses of public companies in 2016 (15 % reduction vs 2010 for loss-making companies, falling
  cost/turnover weight for EBITDA-positive ones, rescission indemnities excluded, per-rubric cap at the lower of
  2014/2015, fleet reduction, despacho exception) and comparison with the 2017 rule (DL 25/2017 art. 124 n.º 4 b)).
* 100: multi-year commitment files to reach MF by 2016-11-15.

## Modelling choices and readings
* Money in cents (`Law.Common`). Judgment facts, despachos and list memberships are `Bool` inputs.
* "Até ao dia k do mês seguinte" = day k of the month after the reporting month; "até ao final do mês seguinte ao
  trimestre" = last day of the month after the quarter's last month; "nos 10 dias subsequentes ao período" = the
  quarter's last day + 10 calendar days. Day counts are calendar days: the text gives no counting rule.
* 72/73: "no prazo de 60 dias após a entrada em vigor" = 2016-04-14 + 60 days = 2016-06-13 (`prazoVerbas_valor`).
* 74 n.º 2 refers to CPA art. 92 n.º 5. Only the DB version of the CPA of vigor 2023-02-11 was read ("deve o
  procedimento prosseguir e ser decidido"); the 2016 wording may differ. Modelled as: after day 20 without parecer
  the transfer procedure may go on. The parecer is not required to be favourable (n.º 1 says only "parecer prévio").
* 74: autonomous regions are outside both n.º 1 (parecer) and n.º 3 (communication), municipalities only outside
  n.º 1 (`regiao74_sem_controlo`). A deliberate carve-out, note only.
* 77: "até ao montante de 15 000 000" read as a cap on the amount outstanding (`autorizado77`, regularized
  operations free headroom) or on the cumulative amount (`autorizado77Alt`); `teto77_leituras_diferem`. Ordinary
  ambiguity, note.
* 82: "entre 1990 e 2005" read inclusively by year.
* 84: unlike art. 74, there is no silence rule: without a favourable AMA parecer the act is null even after the
  20 days (`silencio84_bloqueia`). A design choice, note only.
* 90 n.º 5 "exclusivamente": the whole charge must come from the union of sources a)-c).
* 96 n.º 1: the measures are listed "designadamente" (illustrative). "Empresas deficitárias" is taken as an input
  (the text does not say whether it means negative EBITDA or a net loss); b) gives no base date for the "redução do
  peso", so the base values are parameters. N.º 3 b) "redução do número de veículos" = strictly fewer than on
  2015-12-31; the electric-vehicle carve-out (DL 170/2008 art. 9 n.º 2, not read) is an input.
* 96 vs 2017: the 2016 rule caps each rubric separately at min(2014, 2015); DL 25/2017 art. 124 n.º 4 b) (read)
  caps the sum at the 2016 level. `rubricas96_implica_agregado` / `agregado2017_nao_implica_rubricas`.

## Findings
* 90 n.º 4: «a contar da data da emissão da autorização prevista no número anterior», with the new
  request to the «membros do Governo a que se refere a mesma disposição legal». Only the wrong
  reference is claimed: n.º 3 has no authorization, only the content of the parecer of n.º 1 e).
  That the six months run from the parecer, or that the new request goes to the sector minister, is
  not claimed: the only authorization of the article is that of n.º 1, given by the finance and
  Public Administration ministers (`prazo90n4`). `prazo90n4_leituras_diferem` and
  `autoridade90n4_leituras_diferem` only measure what the reference to the letter would change.

## Left out
66 n.º 1 c) and n.º 2, 68 n.os 1 b)-c), 2, 3, 7, 8 (content defined elsewhere or by DGAL, no date); 74 n.º 1 regulation
by portaria; 80 n.os 2-3, 81 n.º 2 (portaria 278/2012 not read), 84 n.º 3 (illustrative list), 90 n.º 6 reference to
Lei 82-B/2014 art. 38 n.º 19 (not read); 96 n.º 1 b) adjustments other than as inputs.
-/

namespace Law.Acts.DL_18_2016.P014

open Law

/-! ## Calendar helpers -/

/-- Month after `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if 12 ≤ m then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date := ⟨(nextMonth y m).1, (nextMonth y m).2, d⟩

/-- Last day of the month after `(y, m)`. -/
def endOfNextMonth (y m : Nat) : Date :=
  ⟨(nextMonth y m).1, (nextMonth y m).2, Date.daysInMonth (nextMonth y m).1 (nextMonth y m).2⟩

/-- Last day of quarter `q` (1..4) of year `y`. -/
def quarterEnd (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- `k` calendar days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Same day `k` months later, clamped to the month's last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem daysInMonth_ge_28 (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-! ## Entry into force and art. 63 (read, outside the batch) -/

/-- Source: DL 18/2016 [decreto] art. 103 (vigor 2016-04-14). In force the day after publication (2016-04-13). -/
def entradaEmVigor : Date := ⟨2016, 4, 14⟩

/-- Source: DL 18/2016 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Monthly art. 63 data: by day 10 of the next month. -/
def prazo63 (y m : Nat) : Date := dayOfNextMonth y m 10

/-! ## Art. 66 — autonomous regions -/

/-- Source: DL 18/2016 [decreto] art. 66 n.º 1 b) (vigor 1900-01-01). Monthly budget execution: by day 15 of the next month. -/
def prazo66b (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Source: DL 18/2016 [decreto] art. 66 n.º 1 d) (vigor 1900-01-01). Reclassified entities: by the end of the month after quarter `q`. -/
def prazo66d (y q : Nat) : Date := endOfNextMonth y (3 * q)

/-- Source: DL 18/2016 [decreto] art. 66 n.º 1 e) (vigor 1900-01-01). Debt-limit data: by the end of the month after the reporting month. -/
def prazo66e (y m : Nat) : Date := endOfNextMonth y m

/-- Items of art. 66; `none` = no date in the text (set by DGO, by the cited act, or on request). -/
inductive Info66 | art63 | execucaoMensal | lo2_2013 | reclassificadas | limiteDivida | pedidoDGO
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 66 n.os 1-2 (vigor 1900-01-01). Deadline of each item for period `(y, p)` (`p` = month, or quarter for d)). -/
def prazo66 : Info66 → Nat → Nat → Option Date
  | .art63, y, m => some (prazo63 y m)
  | .execucaoMensal, y, m => some (prazo66b y m)
  | .lo2_2013, _, _ => none
  | .reclassificadas, y, q => some (prazo66d y q)
  | .limiteDivida, y, m => some (prazo66e y m)
  | .pedidoDGO, _, _ => none

/-- The art. 63 data (day 10) always precede the regions' monthly execution report (day 15), and that report
always precedes the debt-limit data (end of the same month). -/
theorem ordem66 (y m : Nat) : prazo63 y m < prazo66b y m ∧ prazo66b y m < prazo66e y m := by
  have h := daysInMonth_ge_28 (nextMonth y m).1 (nextMonth y m).2
  constructor
  · show Date.key _ < Date.key _
    simp only [prazo63, prazo66b, dayOfNextMonth, Date.key]; omega
  · show Date.key _ < Date.key _
    simp only [prazo66b, prazo66e, dayOfNextMonth, endOfNextMonth, Date.key]; omega

/-! ## Art. 68 — local subsector -/

/-- Source: DL 18/2016 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Commitments and arrears: monthly, by day 10 of the next month. -/
def prazo68n4 (y m : Nat) : Date := dayOfNextMonth y m 10

/-- Source: DL 18/2016 [decreto] art. 68 n.º 5 (vigor 1900-01-01). Freguesias' cash-flow maps: within 10 days after the quarter. -/
def prazo68n5 (y q : Nat) : Date := (quarterEnd y q).addDays 10

/-- Source: DL 18/2016 [decreto] art. 68 n.º 6 (vigor 1900-01-01). Intermunicipal loans and total debt: within 10 days after the quarter. -/
def prazo68n6 (y q : Nat) : Date := (quarterEnd y q).addDays 10

/-- Source: DL 18/2016 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Entities bound by the monthly arrears report. -/
def obrigado68n4 (autarquia entidadeIntermunicipal associativaMunicipal empresaLocal participada
    subsetorLocalContasNacionais : Bool) : Bool :=
  autarquia || entidadeIntermunicipal || associativaMunicipal || empresaLocal || participada ||
    subsetorLocalContasNacionais

/-- The n.º 4 arrears deadline coincides with the art. 63 deadline for the same month: no conflict. -/
theorem prazo68n4_eq_prazo63 (y m : Nat) : prazo68n4 y m = prazo63 y m := rfl

example : prazo68n5 2016 1 = ⟨2016, 4, 10⟩ := by decide +kernel
example : prazo68n6 2016 4 = ⟨2017, 1, 10⟩ := by decide +kernel

/-! ## Art. 69 — social security -/

/-- Source: DL 18/2016 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Institutions to IGFSS: by the 7th day of the next month. -/
def prazo69n1 (y m : Nat) : Date := dayOfNextMonth y m 7

/-- Source: DL 18/2016 [decreto] art. 69 n.º 2 b) (vigor 1900-01-01). IGFSS monthly execution: by day 18 of the next month. -/
def prazo69b (y m : Nat) : Date := dayOfNextMonth y m 18

/-- Source: DL 18/2016 [decreto] art. 69 n.º 2 c) (vigor 1900-01-01). Quarterly execution: by day 18 of the month after the quarter. -/
def prazo69c (y q : Nat) : Date := dayOfNextMonth y (3 * q) 18

/-- Source: DL 18/2016 [decreto] art. 69 n.º 2 d) (vigor 1900-01-01). Annual execution forecast: end of the month after the quarter. -/
def prazo69d (y q : Nat) : Date := endOfNextMonth y (3 * q)

/-- Source: DL 18/2016 [decreto] art. 69 n.º 2 e) (vigor 1900-01-01). Debt and debt-security assets (Reg. 3605/93): 31 January and 31 July. -/
def prazos69e (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

/-- Source: DL 18/2016 [decreto] art. 69 n.º 2 f) (vigor 1900-01-01). Debt and assets (Reg. 1222/2004): end of the month after the quarter. -/
def prazo69f (y q : Nat) : Date := endOfNextMonth y (3 * q)

/-- IGFSS receives the institutions' data 11 days before its own monthly deadline, and the data it must record
under art. 63 (day 10) also come after day 7. -/
theorem ordem69 (y m : Nat) : prazo69n1 y m < prazo63 y m ∧ prazo63 y m < prazo69b y m := by
  constructor <;> (show Date.key _ < Date.key _; simp only [prazo69n1, prazo63, prazo69b, dayOfNextMonth, Date.key]; omega)

/-- In the last month of a quarter the monthly (b) and quarterly (c) deadlines fall on the same day. -/
theorem prazo69_b_c_coincidem (y q : Nat) : prazo69b y (3 * q) = prazo69c y q := rfl

/-! ## Arts. 72 and 73 — disability and domestic-violence budget information -/

/-- Source: DL 18/2016 [decreto] art. 72 (vigor 1900-01-01). Budgeted amounts: 60 days after entry into force. -/
def prazoVerbas72 : Date := entradaEmVigor.addDays 60

/-- Source: DL 18/2016 [decreto] art. 72 (vigor 1900-01-01). Execution: by 2017-02-28. -/
def prazoExecucao72 : Date := ⟨2017, 2, 28⟩

/-- Source: DL 18/2016 [decreto] art. 73 (vigor 1900-01-01). Budgeted amounts: 60 days after entry into force. -/
def prazoVerbas73 : Date := entradaEmVigor.addDays 60

/-- Source: DL 18/2016 [decreto] art. 73 (vigor 1900-01-01). Execution: by 2017-02-28. -/
def prazoExecucao73 : Date := ⟨2017, 2, 28⟩

/-- Which deadline applies: budgeted amounts or their execution. -/
inductive Objeto7273 | verbas | execucao
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 72 (vigor 1900-01-01). Report to INR and DGO on time. -/
def tempestivo72 : Objeto7273 → Date → Bool
  | .verbas, d => decide (d ≤ prazoVerbas72)
  | .execucao, d => decide (d ≤ prazoExecucao72)

/-- Source: DL 18/2016 [decreto] art. 73 (vigor 1900-01-01). Report to CIG and DGO on time. -/
def tempestivo73 : Objeto7273 → Date → Bool
  | .verbas, d => decide (d ≤ prazoVerbas73)
  | .execucao, d => decide (d ≤ prazoExecucao73)

/-- 60 days after 2016-04-14 is 2016-06-13. -/
theorem prazoVerbas_valor : prazoVerbas72 = ⟨2016, 6, 13⟩ ∧ prazoVerbas73 = ⟨2016, 6, 13⟩ := by decide +kernel

/-! ## Art. 74 — transfers to foundations -/

/-- Transferring entity and transfer. -/
structure Transfer74 where
  /-- entity of Lei 75/2014 art. 2 n.º 9 -/
  entidadeAbrangida : Bool
  regiaoAutonoma : Bool
  autarquia : Bool
  deriving Repr

/-- Source: DL 18/2016 [decreto] art. 74 n.º 1 (vigor 1900-01-01). IGF prior parecer needed, except regions and municipalities. -/
def exigeParecer74 (t : Transfer74) : Bool := t.entidadeAbrangida && !t.regiaoAutonoma && !t.autarquia

/-- Source: DL 18/2016 [decreto] art. 74 n.º 1 (vigor 1900-01-01). IGF must issue within 20 days of the request. -/
def prazoParecer74 (pedido : Date) : Date := pedido.addDays 20

/-- Source: DL 18/2016 [decreto] art. 74 n.º 2 (vigor 1900-01-01). The transfer may go ahead: no parecer needed, parecer issued, or 20 days elapsed (CPA art. 92 n.º 5). -/
def podeProsseguir74 (t : Transfer74) (pedido hoje : Date) (parecerEmitido : Bool) : Bool :=
  !exigeParecer74 t || parecerEmitido || decide (prazoParecer74 pedido < hoje)

/-- Source: DL 18/2016 [decreto] art. 74 n.º 3 (vigor 1900-01-01). Municipal transfers communicated to IGF within 30 days. -/
def prazoComunicacao74 (t : Transfer74) (transferencia : Date) : Option Date :=
  if t.autarquia then some (transferencia.addDays 30) else none

/-- Autonomous regions are outside both the parecer and the communication duty. -/
theorem regiao74_sem_controlo (t : Transfer74) (d : Date) (h : t.regiaoAutonoma = true) (h2 : t.autarquia = false) :
    exigeParecer74 t = false ∧ prazoComunicacao74 t d = none := by
  simp [exigeParecer74, prazoComunicacao74, h, h2]

/-- Silence of IGF never blocks the transfer for more than 20 days. -/
theorem silencio74_nao_bloqueia (t : Transfer74) (pedido hoje : Date) (h : prazoParecer74 pedido < hoje) :
    podeProsseguir74 t pedido hoje false = true := by
  simp [podeProsseguir74, h]

/-! ## Art. 77 — market intervention -/

/-- Source: DL 18/2016 [decreto] art. 77 n.º 1 (vigor 1900-01-01). Ceiling of IFAP specific Treasury operations: 15 000 000 €. -/
def teto77 : Cents := 1500000000

/-- Source: DL 18/2016 [decreto] art. 77 n.º 1 (vigor 1900-01-01). New operation allowed if the outstanding amount stays within the ceiling (purpose: public storage purchases). -/
def autorizado77 (armazenagemPublica : Bool) (emDivida nova : Cents) : Bool :=
  armazenagemPublica && decide (emDivida + nova ≤ teto77)

/-- Source: DL 18/2016 [decreto] art. 77 n.º 1 (vigor 1900-01-01). Alternative reading: cap on the cumulative amount of operations in the year. -/
def autorizado77Alt (armazenagemPublica : Bool) (acumulado nova : Cents) : Bool :=
  armazenagemPublica && decide (acumulado + nova ≤ teto77)

/-- Source: DL 18/2016 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Regularize on sale of the goods or on EU reimbursement, where applicable. -/
def deveRegularizar77 (aplicavel venda reembolsoEuropeu : Bool) : Bool := aplicavel && (venda || reembolsoEuropeu)

/-- After 10 M€ drawn and fully regularized, a new 10 M€ operation passes on the outstanding reading only. -/
theorem teto77_leituras_diferem :
    autorizado77 true 0 1000000000 = true ∧ autorizado77Alt true 1000000000 1000000000 = false := by decide

/-! ## Art. 80 — real-estate revenue -/

/-- Source: DL 18/2016 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Reporting duty: State services and public bodies with legal personality that are not companies, foundations or public associations. -/
def obrigado80 (servicoEstado organismoComPersonalidade empresa fundacao associacaoPublica : Bool) : Bool :=
  (servicoEstado || organismoComPersonalidade) && !(empresa || fundacao || associacaoPublica)

/-- Source: DL 18/2016 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Deadline: 2016-06-30. -/
def prazo80 : Date := ⟨2016, 6, 30⟩

/-! ## Art. 81 — onerosity principle -/

/-- Source: DL 18/2016 [decreto] art. 81 n.º 1 (vigor 1900-01-01). DGTF may collect in 2016 counterparts liquidated, communicated and due in 2014-2015 and unpaid at 2015-12-31. -/
def cobravel81 (anoDevido : Nat) (liquidada comunicada pagaAte2015 : Bool) (dataCobranca : Date) : Bool :=
  (anoDevido == 2014 || anoDevido == 2015) && liquidada && comunicada && !pagaAte2015 && dataCobranca.y == 2016

/-- Scope of a suspension under n.º 3. -/
inductive Suspensao81 | nenhuma | servico | ministerio
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Widest suspension of FRCP-funded contracts a finance despacho may order. -/
def suspensaoMaxima81 (incumprimento despacho especialGravidade : Bool) : Suspensao81 :=
  if incumprimento && despacho then (if especialGravidade then .ministerio else .servico) else .nenhuma

/-- Source: DL 18/2016 [decreto] art. 81 n.º 4 (vigor 1900-01-01). MNE exempt from onerosity for the CPLP / Centro Norte-Sul rent. -/
def isento81 (mne rendaSedeCPLP : Bool) : Bool := mne && rendaSedeCPLP

/-! ## Art. 82 — renewal of leases -/

/-- Source: DL 18/2016 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Renewal of leases made by the State or public institutes in 1990-2005 needs DGTF parecer. -/
def exigeParecer82 (estadoOuInstituto : Bool) (anoCelebracao : Nat) : Bool :=
  estadoOuInstituto && 1990 ≤ anoCelebracao && anoCelebracao ≤ 2005

/-- Source: DL 18/2016 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Contract sent to DGTF 90 days before the opposition period opens. -/
def prazoEnvio82 (inicioOposicao : Date) : Date := subDays inicioOposicao 90

example : prazoEnvio82 ⟨2016, 9, 30⟩ = ⟨2016, 7, 2⟩ := by decide +kernel

/-! ## Art. 84 — leases of service counters -/

/-- Source: DL 18/2016 [decreto] art. 84 n.º 1 (vigor 1900-01-01). AMA parecer due within 20 days. -/
def prazoParecer84 (pedido : Date) : Date := pedido.addDays 20

/-- Source: DL 18/2016 [decreto] art. 84 n.os 1, 2, 4 (vigor 1900-01-01). Conclusion, renewal or termination valid only with prior DGTF communication and favourable AMA parecer; otherwise null. -/
def valido84 (comunicacaoDGTF parecerFavoravel : Bool) : Bool := comunicacaoDGTF && parecerFavoravel

/-- No silence rule: without a favourable parecer the act is null whatever the delay. -/
theorem silencio84_bloqueia (comunicacao : Bool) : valido84 comunicacao false = false := by
  simp [valido84]

/-! ## Art. 90 — recruitment control -/

/-- Request to open a recruitment procedure for candidates without a prior permanent public-employment bond. -/
structure Recrutamento90 where
  anoAutorizacao : Nat
  situacaoExcecional : Bool
  fundamentada : Bool
  interessePublico : Bool        -- a)
  semAlternativaInterna : Bool   -- b)
  cabimento : Bool               -- c)
  deveresInformacao : Bool       -- d)
  parecerTutela : Bool           -- e)
  despachoFinancasAP : Bool
  deriving Repr

/-- Source: DL 18/2016 [decreto] art. 90 n.os 1-2 (vigor 1900-01-01). Opening allowed in 2016 only with the finance/AP authorization and all cumulative requirements a)-e). -/
def autorizado90 (r : Recrutamento90) : Bool :=
  r.anoAutorizacao == 2016 && r.situacaoExcecional && r.fundamentada && r.despachoFinancasAP &&
    r.interessePublico && r.semAlternativaInterna && r.cabimento && r.deveresInformacao && r.parecerTutela

/-- Who must be asked under n.º 4. -/
inductive Autoridade90 | financasAP | tutela
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 90 n.os 4, 7 (vigor 1900-01-01). Intended reading: six months from the n.º 1 authorization without homologated final list, after the selection phase, a new request to the finance/AP ministers. -/
def exigeNovaAutorizacao90 (autorizacao hoje : Date) (listaHomologada faseSelecaoConcluida : Bool) : Bool :=
  !listaHomologada && faseSelecaoConcluida && decide (addMonths autorizacao 6 ≤ hoje)

/-- Source: DL 18/2016 [decreto] art. 90 n.º 4 (vigor 1900-01-01). Six-month mark, intended reading (from the n.º 1 authorization). -/
def prazo90n4 (autorizacao : Date) : Date := addMonths autorizacao 6

/-- Source: DL 18/2016 [decreto] art. 90 n.º 4 (vigor 1900-01-01). The reference to the letter: from
the only act in n.º 3, the n.º 1 e) parecer. Not claimed as the law; the deadline is `prazo90n4`. -/
def prazo90n4Literal (parecer : Date) : Date := addMonths parecer 6

/-- Source: DL 18/2016 [decreto] art. 90 n.º 4 (vigor 1900-01-01). Authority for the renewed
request: finance/AP, as in n.º 1; `true` takes the reference to n.º 3 to the letter, which is not
claimed as the law. -/
def autoridade90n4 (literal : Bool) : Autoridade90 := if literal then .tutela else .financasAP

/-- Finding (wrong reference only): the parecer precedes the authorization (it is requirement e)),
so the reference to n.º 3 to the letter would give an earlier deadline. -/
theorem prazo90n4_leituras_diferem :
    prazo90n4Literal ⟨2016, 5, 2⟩ = ⟨2016, 11, 2⟩ ∧ prazo90n4 ⟨2016, 6, 1⟩ = ⟨2016, 12, 1⟩ ∧
    exigeNovaAutorizacao90 ⟨2016, 6, 1⟩ ⟨2016, 11, 15⟩ false true = false ∧
    decide (prazo90n4Literal ⟨2016, 5, 2⟩ ≤ ⟨2016, 11, 15⟩) = true := by decide

/-- The same wrong reference, for the authority that receives the new request. -/
theorem autoridade90n4_leituras_diferem : autoridade90n4 true ≠ autoridade90n4 false := by decide

/-- Charges of a research hire, by source. -/
structure Encargos90 where
  fct : Cents
  receitasProprias : Cents
  fundosEuropeus : Cents
  outras : Cents
  deriving Repr

/-- Source: DL 18/2016 [decreto] art. 90 n.º 5 (vigor 1900-01-01). Fixed-term researchers beyond the LOE art. 27 limit, without finance/AP parecer, if needed and charged exclusively to sources a)-c). -/
def excecaoInvestigadores90 (instituicaoID termoResolutivo necessario : Bool) (e : Encargos90) : Bool :=
  instituicaoID && termoResolutivo && necessario && decide (e.outras = 0)

/-- Source: DL 18/2016 [decreto] art. 90 n.º 6 (vigor 1900-01-01). Hires following a procedure in breach of the article are null. -/
def contratacaoNula90 (procedimentoConforme : Bool) : Bool := !procedimentoConforme

/-- Any amount from another source defeats the n.º 5 exception. -/
theorem investigadores90_exclusivo (i t n : Bool) (e : Encargos90) (h : e.outras ≠ 0) :
    excecaoInvestigadores90 i t n e = false := by
  simp [excecaoInvestigadores90, h]

/-! ## Art. 96 — operating expenses of public companies (2016) -/

/-- Source: DL 18/2016 [decreto] art. 96 n.º 1 (vigor 2016-07-01). SNS EPEs and SPMS are outside the article; it applies in 2016. -/
def abrangida96 (empresaPublica epeSNS spms : Bool) (ano : Nat) : Bool :=
  empresaPublica && !epeSNS && !spms && ano == 2016

/-- Cost aggregate of n.º 1 a). -/
structure Gastos96 where
  cmvmc : Cents
  fse : Cents
  pessoal : Cents
  efeitoReversoes : Cents   -- salary effects of reversing pay cuts (expurgated)
  indemnizacoesRescisao : Cents  -- excluded by n.º 2
  deriving Repr

/-- Source: DL 18/2016 [decreto] art. 96 n.os 1 a), 2 (vigor 2016-07-01). Adjusted cost base: CMVMC + FSE + personnel, net of pay-reversal effects and rescission indemnities. -/
def baseAjustada96 (g : Gastos96) : Cents :=
  g.cmvmc + g.fse + (g.pessoal - g.efeitoReversoes - g.indemnizacoesRescisao)

/-- Source: DL 18/2016 [decreto] art. 96 n.º 1 a) (vigor 2016-07-01). Loss-making company: EBITDA at least nil ("EBITDA nulo") and 2016 costs at most 85 % of 2010. -/
def cumpre96a (ebitda2016 : Cents) (g2016 g2010 : Gastos96) : Bool :=
  decide (0 ≤ ebitda2016) && decide (baseAjustada96 g2016 * 100 ≤ baseAjustada96 g2010 * 85)

/-- Source: DL 18/2016 [decreto] art. 96 n.º 1 b) (vigor 2016-07-01). EBITDA-positive company: weight of operating costs in adjusted turnover falls against the base values. -/
def cumpre96b (gastos turnover gastosBase turnoverBase : Cents) : Bool :=
  decide (0 < turnover) && decide (0 < turnoverBase) && decide (gastos * turnoverBase < gastosBase * turnover)

/-- Expense rubrics of n.º 3 a). -/
structure Rubricas96 where
  comunicacoes : Cents
  deslocacoes : Cents
  ajudasCusto : Cents
  alojamento : Cents
  frota : Cents
  deriving Repr

def Rubricas96.total (r : Rubricas96) : Cents :=
  r.comunicacoes + r.deslocacoes + r.ajudasCusto + r.alojamento + r.frota

/-- Source: DL 18/2016 [decreto] art. 96 n.º 3 a) (vigor 2016-07-01). Each rubric at most the lower of its 2014 and 2015 values. -/
def cumpre96n3a (r r2014 r2015 : Rubricas96) : Bool :=
  decide (r.comunicacoes ≤ min r2014.comunicacoes r2015.comunicacoes) &&
  decide (r.deslocacoes ≤ min r2014.deslocacoes r2015.deslocacoes) &&
  decide (r.ajudasCusto ≤ min r2014.ajudasCusto r2015.ajudasCusto) &&
  decide (r.alojamento ≤ min r2014.alojamento r2015.alojamento) &&
  decide (r.frota ≤ min r2014.frota r2015.frota)

/-- Source: DL 18/2016 [decreto] art. 96 n.º 3 b) (vigor 2016-07-01). Fewer vehicles than on 2015-12-31, save the electric-vehicle carve-out. -/
def cumpre96n3b (veiculos veiculos2015 : Nat) (aquisicaoEletrica : Bool) : Bool :=
  aquisicaoEletrica || decide (veiculos < veiculos2015)

/-- Source: DL 18/2016 [decreto] art. 96 n.º 4 (vigor 2016-07-01). N.º 3 waived by sector + finance despacho for justified restructuring, internationalisation or activity growth. -/
def excecionado96n4 (despacho reestruturacaoOuCrescimentoJustificado : Bool) : Bool :=
  despacho && reestruturacaoOuCrescimentoJustificado

/-- Source: DL 18/2016 [decreto] art. 96 n.os 3-4 (vigor 2016-07-01). N.º 3 satisfied or waived. -/
def cumpre96n3 (r r2014 r2015 : Rubricas96) (v v2015 : Nat) (eletrica despacho justificado : Bool) : Bool :=
  excecionado96n4 despacho justificado || (cumpre96n3a r r2014 r2015 && cumpre96n3b v v2015 eletrica)

/-- Rescission indemnities never count against a company under n.º 1 a). -/
theorem indemnizacoes96_neutras (g : Gastos96) (x : Cents) :
    baseAjustada96 { g with pessoal := g.pessoal + x, indemnizacoesRescisao := g.indemnizacoesRescisao + x } =
      baseAjustada96 g := by
  simp only [baseAjustada96]; unfold Cents at *; omega

/-- Source: DL 25/2017 [decreto] art. 124 n.º 4 b) (vigor 2017-06-06). 2017 rule: the sum of the same rubrics at most its 2016 level. -/
def cumpre2017agregado (r r2016 : Rubricas96) : Bool := decide (r.total ≤ r2016.total)

/-- The 2016 per-rubric rule implies the aggregate stays below each base year. -/
theorem rubricas96_implica_agregado (r a b : Rubricas96) (h : cumpre96n3a r a b = true) :
    r.total ≤ a.total ∧ r.total ≤ b.total := by
  simp only [cumpre96n3a, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  unfold Rubricas96.total
  have := Int.le_min.mp h1; have := Int.le_min.mp h2; have := Int.le_min.mp h3
  have := Int.le_min.mp h4; have := Int.le_min.mp h5
  unfold Cents at *; constructor <;> omega

/-- The 2017 aggregate cap allows shifting between rubrics; the 2016 per-rubric cap does not. -/
theorem agregado2017_nao_implica_rubricas :
    let base : Rubricas96 := ⟨100, 100, 100, 100, 100⟩
    let r : Rubricas96 := ⟨150, 50, 100, 100, 100⟩
    cumpre2017agregado r base = true ∧ cumpre96n3a r base base = false := by decide

/-! ## Art. 100 — multi-year commitments -/

/-- Source: DL 18/2016 [decreto] art. 100 (vigor 1900-01-01). Files needing finance authorization (DL 127/2012 art. 11 n.os 1-2) with 2016 spending reach MF by 2016-11-15. -/
def tempestivo100 (exigeAutorizacaoMF despesa2016 : Bool) (entrega : Date) : Bool :=
  !(exigeAutorizacaoMF && despesa2016) || decide (entrega ≤ (⟨2016, 11, 15⟩ : Date))

end Law.Acts.DL_18_2016.P014
