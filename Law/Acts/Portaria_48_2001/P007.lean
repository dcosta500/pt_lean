import Law.Common

/-!
# Portaria 48/2001 (Regulamento da acção "Desenvolvimento rural" / AGRIS), part 7

## Articles formalized
Anexo: 4 (definitions: small rural settlement ≤ 2000 residents, PI of at most three years), 6 (two-phase access;
PI estimate ≤ € 1 000 000, one PI per territory with no overlaps, private investment ≥ 25 % of programmed expense,
protocol for joint applications), 7 (aid rates 100/100/75/50 % by expense category and promoter, € 25 000 cap per
beneficiary on private investment), 8 (eligible expense list, ineligibility of public-administration running and
staff costs, general and unforeseen expenses ≤ 10 % of the a) expenses for PI promoters, a) expenses ≤ 10 % of the
PI global expense), 13 and 27 (contract within 30 days of the notification of approval), 14 (six-month submission
deadline with rescission, one-year deadline for all applications, transitional start for approved PI, extension of
the PI period), 15 (start of investments within three months of signing, extension), 21 (75 % up to € 37 500, with
the ministerial override of n.º 2), 28 (beneficiary duties, 10-year minimum operation), 29 (execution within the
contract deadlines, extension of at most one more year).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`), rates milli-percent (`Rate`, 1 % = 1000). Aid amounts are kept exact in units of
  10⁻⁵ cent (`scaled`); the statute says nothing about rounding.
* Day deadlines (13, 27) are calendar days from the notification; the notification goes "ao interessado e àquele
  Instituto", read as running from the later of the two notifications. Month/year deadlines (14, 15) use a
  calendar month addition (`addMonths`) that clamps the day to the end of the target month (a modelling choice; the
  text gives no rule).
* 14 n.º 4: "a presente portaria" is the amending portaria; its entry-into-force date is not in the text, so it is a
  parameter (`amendEntry`).
* Judgement inputs ("casos devidamente fundamentados", "excepcionais", compliance with environmental law) are `Bool`.
* 21 n.º 2: other values set "por despacho" are an optional override of the rate and cap.

## Notes (not findings)
* 14 n.º 2 lets the AGRIS coordinator extend the PI period with no ceiling, while 4 b) defines the PI as having
  "uma duração máxima de três anos"; contrast 29 n.º 2, which caps the extension at one year. Read as an extension
  of the planned calendar, the extended PI may exceed three years (`pi_prorrogacao_excede_tres_anos`). The 4 b)
  ceiling is a definitional condition at approval, so this is a note.
* 14 n.º 4 moves only the start of the one-year deadline for already-approved PI; the six-month deadline of n.º 3
  still runs from the approval. A PI approved long before the amendment with no application in its first six months
  gains nothing from the fresh year (`transitorio_inutil_sem_candidatura_em_seis_meses`). The likely intent is to
  grant a new year only to PI not yet rescinded; noted, not a finding.
* 6 n.º 2 a) with 8 n.º 4 bounds the a) expenses of any admissible PI by € 100 000 (`despesasA_max_100000`), and
  8 n.º 2 then bounds general and unforeseen expenses by € 10 000 (`gerais_max_10000`).
* 7 n.º 3 caps the 50 % private-investment aid at € 25 000, reached at € 50 000 of eligible expense
  (`privado_cap_atingido`); 21 n.º 1 caps the 75 % aid at € 37 500, also reached at € 50 000 (`cap21_atingido`).
* 7 n.º 2 says that for b) (public entities, 100 %) the national counterpart is borne by the beneficiary; this is a
  financing split with no computable effect on the aid amount; recorded as a flag only.

## Left out
The content of the PI (4 b) list) and of the protocol (6 n.º 2 d)), the meaning of the III QCA period (6 n.º 2 b) is
modelled on a given set of territories), Regulamento (CE) 1685/2000 limits (8 n.º 2 "sem prejuízo"), the revoked
13 n.º 2 and 27 n.º 2.
-/

namespace Law.Acts.Portaria_48_2001.P007

open Law

/-! ### Dates -/

/-- Add `k` calendar months, clamping the day to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := (t.m - 1) + k
  let y := t.y + i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Later of two dates. -/
def maxDate (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ### Art. 4 — definitions -/

/-- Source: Portaria 48/2001 [anexo] art. 4 a) (vigor 1900-01-01). Small rural settlement: continuous territory strongly
dependent on farming and forestry with a resident population ≤ 2000. -/
def pequenoAglomeradoRural (dependenteAgroFlorestal continuo : Bool) (populacao : Nat) : Bool :=
  dependenteAgroFlorestal && continuo && populacao ≤ 2000

/-- Source: Portaria 48/2001 [anexo] art. 4 b) (vigor 1900-01-01). A PI lasts at most three years (36 months) and
concerns one small rural settlement. -/
def planoIntervencaoValido (duracaoMeses : Nat) (paraPequenoAglomerado : Bool) : Bool :=
  duracaoMeses ≤ 36 && paraPequenoAglomerado

/-- Source: Portaria 48/2001 [anexo] art. 4 c) (vigor 1900-01-01). Promoters, alone or jointly, prepare and submit the
PI and ensure its animation, dissemination, monitoring and evaluation. -/
def entidadePromotora (promoveElaboracao asseguraDinamizacao : Bool) : Bool :=
  promoveElaboracao && asseguraDinamizacao

/-! ### Art. 6 — access conditions -/

/-- Source: Portaria 48/2001 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Two consecutive phases: a project application
(phase 2) is admissible only once the PI (phase 1) is approved. -/
def faseProjetoAdmissivel (piAprovado : Bool) : Bool := piAprovado

/-- Data of a PI application relevant to art. 6 n.º 2. -/
structure CandidaturaPI where
  estimativaGlobal : Cents          -- global expense estimate
  investimentoPrivado : Cents       -- total cost of private investments foreseen
  despesaGlobalProgramada : Cents   -- global programmed expense
  outroPINoEspaco : Bool            -- another PI already covers the same territory in the III QCA
  sobreposicao : Bool               -- territory overlaps a territory of a different PI
  variasEntidades : Bool
  protocoloCelebrado : Bool         -- protocol naming the representative entity

/-- Source: Portaria 48/2001 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Conditions a)–d): estimate ≤ € 1 000 000; one PI
per territory and no overlap; private investment ≥ 25 % of global programmed expense; protocol if several
entities subscribe. -/
def condicoesAcesso (c : CandidaturaPI) : Bool :=
  decide (c.estimativaGlobal ≤ 100000000) &&
  !c.outroPINoEspaco && !c.sobreposicao &&
  decide (4 * c.investimentoPrivado ≥ c.despesaGlobalProgramada) &&
  (!c.variasEntidades || c.protocoloCelebrado)

/-! ### Art. 7 — form and value of the aid -/

/-- Expense/promoter categories of art. 7 n.º 1. -/
inductive CategoriaAjuda
  | dinamizacaoPI          -- a) preparation, dissemination, animation, monitoring and evaluation of the PI
  | colectivoPublico       -- b) collective-interest investment by public entities (and project costs)
  | colectivoPrivadoSFL    -- c) collective-interest investment by private non-profit bodies (and project costs)
  | investimentoPrivado    -- d) private investment, including project costs
  deriving DecidableEq, Repr

/-- Source: Portaria 48/2001 [anexo] art. 7 n.º 1 (vigor 2001-09-20). Non-repayable aid rate on eligible expense:
a) 100 %, b) 100 %, c) 75 %, d) 50 %. -/
def taxaAjuda : CategoriaAjuda → Rate
  | .dinamizacaoPI => 100000
  | .colectivoPublico => 100000
  | .colectivoPrivadoSFL => 75000
  | .investimentoPrivado => 50000

/-- Source: Portaria 48/2001 [anexo] art. 7 n.º 3 (vigor 2001-09-20). Cap of € 25 000 per beneficiary on the d) aid. -/
def capPrivado : Cents := 2500000

/-- Source: Portaria 48/2001 [anexo] art. 7 n.º 1 (vigor 2001-09-20). Aid (units of 10⁻⁵ cent) on eligible expense
`x`; for d) the n.º 3 cap applies, `jaRecebido` being the d) aid the beneficiary already holds. -/
def ajudaCap2 (cat : CategoriaAjuda) (x : Cents) (jaRecebido : Int) : Int :=
  match cat with
  | .investimentoPrivado => max 0 (min (scaled x (taxaAjuda cat)) (capPrivado * 100000 - jaRecebido))
  | _ => scaled x (taxaAjuda cat)

/-- Source: Portaria 48/2001 [anexo] art. 7 n.º 2 (vigor 2001-09-20). For b) (public entities) the national
counterpart of the financing is borne by the beneficiary. -/
def contrapartidaNacionalPeloBeneficiario (cat : CategoriaAjuda) : Bool :=
  cat == .colectivoPublico

/-! ### Art. 8 — eligible expenses -/

/-- Expense types of art. 8. -/
inductive TipoDespesa
  | a_dinamizacaoPI | b_elaboracaoProjetos | c_infraestruturas | d_patrimonio | e_fachadas
  | f_edificacoesCulturais | g_paisagem | h_espacoEnvolvente | i_passagens
  | geraisImprevistas
  | funcionamentoAP        -- running costs of public-administration bodies
  | remuneracoesAP         -- staff pay of public-administration bodies
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 48/2001 [anexo] art. 8 n.º 1 (vigor 2001-09-20). Listed eligible expenses; h) only when linked to
individual applications to group II of the agri-environmental measures. Source: Portaria 48/2001 [anexo] art. 8 n.º 3 (vigor 2001-09-20).
Public-administration running and staff costs are never eligible. Source: Portaria 48/2001 [anexo] art. 8 n.º 2 (vigor 2001-09-20).
General and unforeseen expenses only for applications of PI promoters. -/
def despesaElegivel (t : TipoDespesa) (associadaGrupoII candidaturaPromotorPI : Bool) : Bool :=
  match t with
  | .h_espacoEnvolvente => associadaGrupoII
  | .geraisImprevistas => candidaturaPromotorPI
  | .funcionamentoAP | .remuneracoesAP | .outra => false
  | _ => true

/-- Source: Portaria 48/2001 [anexo] art. 8 n.º 2 (vigor 2001-09-20). Eligible general and unforeseen expenses: up to 10 %
of the a) expenses, for PI promoters only. -/
def geraisElegiveis (gerais despesasA : Cents) (promotorPI : Bool) : Cents :=
  if promotorPI then max 0 (min gerais (despesasA / 10)) else 0

/-- Source: Portaria 48/2001 [anexo] art. 8 n.º 4 (vigor 2001-09-20). Eligible a) expenses: up to 10 % of the PI global
expense. -/
def despesasAElegiveis (despesasA despesaGlobal : Cents) : Cents :=
  max 0 (min despesasA (despesaGlobal / 10))

/-! ### Arts. 13 and 27 — contract deadline -/

/-- Source: Portaria 48/2001 [anexo] art. 13 n.º 1 (vigor 2003-09-27). Last day to sign the aid contract with IFADAP: 30
days from the notification of approval (to the applicant and to IFADAP; the later one counts). -/
def prazoContratoPI (notifInteressado notifIFADAP : Date) : Date :=
  Date.addDays (maxDate notifInteressado notifIFADAP) 30

/-- Source: Portaria 48/2001 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Same 30-day contract deadline for the
chapter III aid. -/
def prazoContratoCapIII (notifInteressado notifIFADAP : Date) : Date :=
  Date.addDays (maxDate notifInteressado notifIFADAP) 30

/-- Contract signed in time. -/
def contratoTempestivo (prazo assinatura : Date) : Bool := decide (assinatura ≤ prazo)

/-! ### Art. 14 — execution of the PI -/

/-- Source: Portaria 48/2001 [anexo] art. 14 n.º 3 (vigor 2006-09-05). Rescission: no project application within six
months of the communication of the PI approval. `primeiraCandidatura = none` means none submitted. -/
def rescisaoPI (comunicacaoAprovacao : Date) (primeiraCandidatura : Option Date) : Bool :=
  match primeiraCandidatura with
  | none => true
  | some d => decide (addMonths comunicacaoAprovacao 6 < d)

/-- Source: Portaria 48/2001 [anexo] art. 14 n.º 4 (vigor 2006-09-05). Start of the one-year deadline of n.º 3: for
PI already approved when the amending portaria entered into force, that entry-into-force date. -/
def inicioPrazoAno (comunicacaoAprovacao amendEntry : Date) : Date :=
  if comunicacaoAprovacao < amendEntry then amendEntry else comunicacaoAprovacao

/-- Source: Portaria 48/2001 [anexo] art. 14 n.º 3 (vigor 2006-09-05). All applications of the PI by one year from the
start of the deadline. -/
def todasCandidaturasNoPrazo (comunicacaoAprovacao amendEntry : Date) (ultimaCandidatura : Date) : Bool :=
  decide (ultimaCandidatura ≤ addMonths (inicioPrazoAno comunicacaoAprovacao amendEntry) 12)

/-- Source: Portaria 48/2001 [anexo] art. 14 n.º 2 (vigor 2006-09-05). End of the PI period: the planned end, or the
extension granted by the AGRIS coordinator in justified cases (no ceiling in the text). -/
def fimPI (fimPrevisto : Date) (fundamentado : Bool) (prorrogacao : Option Date) : Date :=
  match prorrogacao with
  | some d => if fundamentado && fimPrevisto < d then d else fimPrevisto
  | none => fimPrevisto

/-- Source: Portaria 48/2001 [anexo] art. 14 n.º 1 (vigor 2006-09-05). PI carried out according to its objectives,
interventions and calendar (judgement inputs). -/
def piConforme (objetivos calendario : Bool) : Bool := objetivos && calendario

/-! ### Art. 15 — investments -/

/-- Source: Portaria 48/2001 [anexo] art. 15 n.º 1 (vigor 2006-09-05). Investments must start within three months of
signing the aid contract; n.º 2 lets the AGRIS coordinator extend the start in justified cases. -/
def inicioInvestimentoTempestivo (assinatura inicio : Date) (prorrogacao : Option Date) (fundamentado : Bool) : Bool :=
  let limite := match prorrogacao with
    | some d => if fundamentado then maxDate d (addMonths assinatura 3) else addMonths assinatura 3
    | none => addMonths assinatura 3
  decide (inicio ≤ limite)

/-- Source: Portaria 48/2001 [anexo] art. 15 n.º 2 (vigor 2006-09-05). End of execution of the project, possibly
extended in justified cases (no ceiling). -/
def fimInvestimento (fimProjeto : Date) (fundamentado : Bool) (prorrogacao : Option Date) : Date :=
  fimPI fimProjeto fundamentado prorrogacao

/-! ### Art. 21 — chapter III aid -/

/-- Source: Portaria 48/2001 [anexo] art. 21 n.º 1 (vigor 1900-01-01). 75 % of eligible expense up to € 37 500 per
beneficiary (units of 10⁻⁵ cent). Source: Portaria 48/2001 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A ministerial
despacho may set another rate and cap (`despacho = some (rate, cap)`). -/
def ajudaCapIII (x : Cents) (despacho : Option (Rate × Cents)) : Int :=
  let (r, cap) := despacho.getD (75000, 3750000)
  max 0 (min (scaled x r) (cap * 100000))

/-! ### Arts. 28–29 — beneficiary duties and execution -/

/-- Source: Portaria 48/2001 [anexo] art. 28 (vigor 1900-01-01). Duties a)–d): execute on schedule, apply the aid
only to the project, comply with environmental law, and operate and maintain the installations for at least 10
years after completion. -/
def obrigacoesCumpridas (calendario aplicacaoExclusiva legislacao : Bool) (conclusao fimExploracao : Date) : Bool :=
  calendario && aplicacaoExclusiva && legislacao &&
  decide (addMonths conclusao 120 ≤ fimExploracao)

/-- Source: Portaria 48/2001 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Projects start and finish within the contract
deadlines. Source: Portaria 48/2001 [anexo] art. 29 n.º 2 (vigor 1900-01-01). In exceptional, justified cases the
AGRIS coordinator may extend the execution period by at most one more year. -/
def execucaoTempestiva (inicioContr fimContr inicio fim : Date) (excepcional : Bool) (mesesProrrogacao : Nat) : Bool :=
  let fimEfetivo := if excepcional then addMonths fimContr (min mesesProrrogacao 12) else fimContr
  decide (inicio ≤ inicioContr) && decide (fim ≤ fimEfetivo)

/-! ### Theorems -/

/-- 6 n.º 2 a) + 8 n.º 4: in an admissible PI the eligible a) expenses never exceed € 100 000. -/
theorem despesasA_max_100000 (a g : Cents) (hg : g ≤ 100000000) :
    despesasAElegiveis a g ≤ 10000000 := by
  unfold despesasAElegiveis Cents at *
  rw [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- ... and eligible general and unforeseen expenses (8 n.º 2) then never exceed € 10 000. -/
theorem gerais_max_10000 (gerais a g : Cents) (hg : g ≤ 100000000) (p : Bool) :
    geraisElegiveis gerais (despesasAElegiveis a g) p ≤ 1000000 := by
  have h := despesasA_max_100000 a g hg
  unfold geraisElegiveis Cents at *
  cases p
  · simp
  · simp only [if_true]
    rw [Int.max_def, Int.min_def]
    split <;> split <;> omega

/-- 7 n.º 3: the private-investment aid is capped at € 25 000, and the cap binds from € 50 000 of eligible expense. -/
theorem privado_cap_atingido (x : Cents) (hx : 5000000 ≤ x) :
    ajudaCap2 .investimentoPrivado x 0 = capPrivado * 100000 := by
  simp only [ajudaCap2, scaled, taxaAjuda, capPrivado, Cents] at *
  rw [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- The private-investment aid never exceeds the cap, whatever was already received. -/
theorem privado_le_cap (x : Cents) (j : Int) (hj : 0 ≤ j) :
    ajudaCap2 .investimentoPrivado x j ≤ capPrivado * 100000 := by
  simp only [ajudaCap2, scaled, taxaAjuda, capPrivado, Cents] at *
  rw [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- 21 n.º 1: without a despacho, the € 37 500 cap binds from € 50 000 of eligible expense. -/
theorem cap21_atingido (x : Cents) (hx : 5000000 ≤ x) :
    ajudaCapIII x none = 3750000 * 100000 := by
  simp only [ajudaCapIII, Option.getD, scaled, Cents] at *
  rw [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- 7 n.º 1: rates are ordered public ≥ private non-profit ≥ private investment. -/
theorem taxas_ordenadas :
    taxaAjuda .investimentoPrivado < taxaAjuda .colectivoPrivadoSFL ∧
    taxaAjuda .colectivoPrivadoSFL < taxaAjuda .colectivoPublico := by decide

/-- 8 n.º 3 overrides n.º 1: public-administration running and staff costs are ineligible whatever the inputs. -/
theorem custosAP_inelegiveis (g p : Bool) :
    despesaElegivel .funcionamentoAP g p = false ∧ despesaElegivel .remuneracoesAP g p = false := by
  simp [despesaElegivel]

/-- Note: 14 n.º 2 has no ceiling, so an extended PI can exceed the three years of 4 b). -/
theorem pi_prorrogacao_excede_tres_anos :
    let inicio : Date := ⟨2002, 1, 1⟩
    let fimPrev := addMonths inicio 36
    planoIntervencaoValido 36 true = true ∧
    addMonths inicio 36 < fimPI fimPrev true (some ⟨2010, 1, 1⟩) := by decide

/-- Note: 14 n.º 4 does not reset the six-month deadline; a PI approved in 2002 with no application in its first
six months is rescinded even if it files everything within the fresh year after a 2006 amendment. -/
theorem transitorio_inutil_sem_candidatura_em_seis_meses :
    let aprov : Date := ⟨2002, 1, 15⟩
    let amend : Date := ⟨2006, 9, 5⟩
    let cand : Date := ⟨2007, 1, 10⟩
    todasCandidaturasNoPrazo aprov amend cand = true ∧ rescisaoPI aprov (some cand) = true := by decide

/-- 29 n.º 2: the execution extension is capped at one year, even if more is requested. -/
theorem prorrogacao29_max_um_ano :
    execucaoTempestiva ⟨2003, 1, 1⟩ ⟨2004, 1, 1⟩ ⟨2003, 1, 1⟩ ⟨2005, 1, 1⟩ true 24 = true ∧
    execucaoTempestiva ⟨2003, 1, 1⟩ ⟨2004, 1, 1⟩ ⟨2003, 1, 1⟩ ⟨2005, 1, 2⟩ true 24 = false := by decide

/-- 6 n.º 2 c) threshold: exactly 25 % private investment qualifies, one cent less does not. -/
theorem privado_25pct_limiar :
    condicoesAcesso ⟨100000000, 25000000, 100000000, false, false, false, false⟩ = true ∧
    condicoesAcesso ⟨100000000, 24999999, 100000000, false, false, false, false⟩ = false := by decide

end Law.Acts.Portaria_48_2001.P007
