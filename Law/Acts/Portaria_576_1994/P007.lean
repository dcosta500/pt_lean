import Law.Common

/-!
# Portaria 576/94 (Regulamento de apoio à construção e modernização de embarcações de pesca), part 7

## Articles formalized
Anexo: 2 (access to construction aid: counterpart vessels at least 10 years old, 75 sea days in each of two
12-month periods or 80 % of authorised sea days, temporary immobilisation counted as fishing; shipwrecked-vessel
owners), 4 (inadmissible construction projects, 7 500 contos minimum investment), 6 (eligible expenses, 12 %
overhead cap), 7 (ineligible construction expenses, 15 % fishing-gear test), 8 (pro-rata deduction of earlier
construction / modernisation aid granted less than 10 / 5 years before), 9 (10-year lock-in from start of activity),
10 (access to modernisation aid, 30-year age limit with its exceptions), 11 (300 / 100 contos minimum for
modernisation projects), 14 (ineligible modernisation expenses, 50 % of a new similar vessel cap), 15 (5-year
lock-in from restart of activity), 16 (State 10 % and IFOP 50 % shares of the eligible amount; construction-aid
modalities), 19 (60-day contract deadline, loss of the right, payment conditioned on regularised situation).
Triaged: none.

## Modelling choices and readings
* Money is in escudos (`Nat`); 1 conto = 1 000 escudos (`contos`). Percentages are kept exact by
  cross-multiplication (`100 * x ≤ 12 * y`) or floored when an amount must be produced.
* Ages are completed years between two dates (`completedYears`). "construídas pelo menos há 10 anos" (2 a)) means
  ≥ 10 completed years at the application date; "não exceder 30 anos de idade" (10 b)) means ≤ 30 completed years.
* The 75-day / 80 % test (2 n.º 1 b), 10 a)) is applied to each of the two 12-month periods; the 80 % route is
  available only where the administration fixed authorised sea days ("se for caso disso"), modelled as `Option Nat`.
* 7 b): «aquelas cujo custo exceda 15% dos restantes custos de construção» is read as excluding the whole fishing
  gear when its total cost exceeds 15 % of the other construction costs (not just the excess). `artes_cliff` shows
  the cliff this creates; `artes_leituras_diferem` the difference with the excess-only reading.
* 8: "diminuídas, na proporção do tempo decorrido" is read as deducting the earlier aid times the fraction of the
  10- or 5-year period that has not yet run (counted in days, floored); aid older than the period is not deducted.
* 14 e): expenses that "excedam 50% do custo elegível de uma embarcação nova congénere" are read as a cap: the part
  above 50 % of that cost is ineligible. The cost of the similar new vessel is an input.
* 16 n.º 1: the maximum eligible amounts of anexo I are a parameter (`maxAnexoI`); n.º 2 shares are applied to the
  eligible amount capped by it. n.º 3 lists the construction-aid modalities of the State share; the article says
  nothing on modalities for modernisation, so only construction is constrained.
* 19: the 60-day period is counted in calendar days from the communication (communication day excluded).
* Judgement facts (conformity with the POP, dispensable equipment, documented investment, attributable cause,
  regularised situation) are `Bool` inputs.

## Notes (not findings)
* 2 n.º 1 b) counts temporarily immobilised periods (supported under the effort-adjustment regime) as fishing;
  10 a) has the same test without that sentence, so an immobilised vessel can meet art. 2 but miss art. 10
  (`imobilizacao_conta_so_construcao`). Possibly intended; recorded as a note.
* 14 b) read literally excludes all "equipamentos de pesca e navegação", while 10 b) admits over-age modernisation
  for "equipamentos de bordo para controlo das operações da pesca"; reading it as excluding only dispensable
  equipment would strain the wording, so the literal text is kept and the tension recorded here.
* 6 c) is revoked.
* Under 16 n.º 2 the public share is 60 % of the capped eligible amount (`apoioPublico_le_60`).

## Findings
None.

## Left out
The anexo I table of maximum amounts (parameter), the content of DL 41579 (shipwreck) and DL 189/94 art. 4 beyond the
three modalities listed in 16 n.º 3, the POP objectives.
-/

namespace Law.Acts.Portaria_576_1994.P007

open Law

/-! ## Helpers -/

/-- 1 conto = 1 000 escudos. -/
def contos (n : Nat) : Nat := n * 1000

/-- Completed years from `a` to `b` (0 if `b` precedes `a`). -/
def completedYears (a b : Date) : Nat :=
  if b.y < a.y then 0
  else if b.m < a.m ∨ (b.m = a.m ∧ b.d < a.d) then b.y - a.y - 1 else b.y - a.y

/-- Activity of a vessel in one 12-month period before the application. -/
structure Periodo where
  diasPesca : Nat                 -- days at sea fishing
  diasImobilizacao : Nat          -- supported temporary immobilisation days
  diasAutorizados : Option Nat    -- authorised sea days, when the administration fixed them

/-- 75 sea days, or 80 % of the authorised sea days (when fixed), for a given count of fishing days. -/
def periodoOK (dias : Nat) (aut : Option Nat) : Bool :=
  decide (75 ≤ dias) ||
    (match aut with | some a => decide (80 * a ≤ 100 * dias) | none => false)

/-! ## Art. 2 — access to construction aid -/

/-- Source: Portaria 576/1994 [anexo] art. 2 n.º 1 b) (vigor 1900-01-01). Activity test for a counterpart vessel:
in each of the two 12-month periods, 75 days fishing or 80 % of authorised days; supported temporary immobilisation
counts as fishing. -/
def atividadeConstrucaoOK (p1 p2 : Periodo) : Bool :=
  periodoOK (p1.diasPesca + p1.diasImobilizacao) p1.diasAutorizados &&
  periodoOK (p2.diasPesca + p2.diasImobilizacao) p2.diasAutorizados

/-- A counterpart vessel offered for construction aid. -/
structure Contrapartida where
  construida : Date
  p1 : Periodo
  p2 : Periodo

/-- Source: Portaria 576/1994 [anexo] art. 2 n.º 1 a) (vigor 1900-01-01). Each counterpart vessel was built at
least 10 years before the application. -/
def contrapartidaIdadeOK (c : Contrapartida) (candidatura : Date) : Bool :=
  decide (10 ≤ completedYears c.construida candidatura)

/-- Source: Portaria 576/1994 [anexo] art. 2 (vigor 1900-01-01). n.º 1: owner of a registered fishing vessel who
offers counterpart vessels (non-empty) all meeting a) and b); n.º 2: alternatively, owner of a vessel shipwrecked
under DL 41579. -/
def acessoConstrucao (proprietarioRegistado naufragioDL41579 : Bool) (cs : List Contrapartida)
    (candidatura : Date) : Bool :=
  (proprietarioRegistado && !cs.isEmpty &&
    cs.all (fun c => contrapartidaIdadeOK c candidatura && atividadeConstrucaoOK c.p1 c.p2)) ||
  naufragioDL41579

/-! ## Art. 4 — inadmissible construction projects -/

/-- Source: Portaria 576/1994 [anexo] art. 4 (vigor 1900-01-01). A construction project is excluded if a) it does
not conform to the POP, b) global investment < 7 500 contos, c) exclusively fishing for meal, d) leasing. -/
def construcaoExcluida (conformePOP : Bool) (investimentoGlobal : Nat) (soFarinha leasing : Bool) : Bool :=
  !conformePOP || decide (investimentoGlobal < contos 7500) || soFarinha || leasing

/-! ## Art. 7 — ineligible construction expenses -/

/-- An expense item of a construction project. -/
structure ItemConstrucao where
  valor : Nat
  segundaMao : Bool             -- a) second-hand material and its assembly
  reinstalacaoRecuperado : Bool -- a) installation/assembly of equipment recovered from the owner's former vessel
  arteSuplementarMesmoTipo : Bool -- b) supplementary gear of the same type
  artePesca : Bool              -- fishing gear (subject to the 15 % test of b))
  dispensavel : Bool            -- c)
  duracaoMesesMedia : Nat       -- d) average service life in months
  imaterial : Bool              -- e)
  ivaRecuperavel : Bool         -- f)
  comprovado : Bool             -- g) documented and verifiable

/-- Source: Portaria 576/1994 [anexo] art. 7 b) (vigor 1900-01-01). Fishing gear is excluded when its cost exceeds
15 % of the remaining construction costs (whole gear excluded). -/
def artesExcedem (custoArtes restantes : Nat) : Bool := decide (100 * custoArtes > 15 * restantes)

/-- Source: Portaria 576/1994 [anexo] art. 7 (vigor 1900-01-01). Item-level exclusions a), b) first part, c)-g).
Installation of recovered equipment is eligible (a), second sentence). -/
def itemExcluido (i : ItemConstrucao) : Bool :=
  (i.segundaMao && !i.reinstalacaoRecuperado) || i.arteSuplementarMesmoTipo || i.dispensavel ||
  decide (i.duracaoMesesMedia < 12) || i.imaterial || i.ivaRecuperavel || !i.comprovado

/-- Source: Portaria 576/1994 [anexo] art. 7 (vigor 1900-01-01). Eligible construction cost: items not excluded,
with the fishing gear dropped altogether when it exceeds 15 % of the other (eligible) construction costs. -/
def custoElegivelConstrucao (is : List ItemConstrucao) : Nat :=
  let ok := is.filter (fun i => !itemExcluido i)
  let artes := ((ok.filter (·.artePesca)).map (·.valor)).foldl (· + ·) 0
  let resto := ((ok.filter (fun i => !i.artePesca)).map (·.valor)).foldl (· + ·) 0
  if artesExcedem artes resto then resto else resto + artes

/-! ## Art. 6 — eligible expenses -/

/-- Source: Portaria 576/1994 [anexo] art. 6 (vigor 1998-07-30). Eligible expenses: a) investment cost net of the
art. 7 exclusions, plus b) overheads and contingencies up to 12 % of the budgeted eligible investment. -/
def despesaElegivel (investimentoElegivel encargosGerais : Nat) : Nat :=
  investimentoElegivel + min encargosGerais (12 * investimentoElegivel / 100)

theorem encargos_le_12 (i e : Nat) : 100 * (despesaElegivel i e - i) ≤ 12 * i := by
  unfold despesaElegivel
  generalize hk : 12 * i / 100 = k
  have : min e k ≤ k := Nat.min_le_right _ _
  omega

/-- Literal 7 b) cliff: with 1 000 000 esc. of other costs, gear of 150 000 is fully eligible, one escudo more makes
the whole gear ineligible, so the project's eligible cost falls by 150 000. -/
theorem artes_cliff :
    (if artesExcedem 150000 1000000 then 1000000 else 1000000 + 150000) = 1150000 ∧
    (if artesExcedem 150001 1000000 then 1000000 else 1000000 + 150001) = 1000000 := by decide

/-- Whole-gear reading (statute) vs excess-only reading differ by the full 15 % allowance. -/
theorem artes_leituras_diferem (r g : Nat) (h : 100 * g > 15 * r) :
    let integral := if artesExcedem g r then r else r + g
    let soExcesso := r + min g (15 * r / 100)
    soExcesso - integral = 15 * r / 100 := by
  simp only [artesExcedem, h, decide_true, if_true]
  have : 15 * r / 100 ≤ g := by
    have := Nat.div_mul_le_self (15 * r) 100
    omega
  omega

/-! ## Art. 8 — deduction of earlier aid -/

/-- Kind of earlier aid granted to a counterpart vessel. -/
inductive TipoAjuda where
  | construcao | modernizacao
  deriving DecidableEq, Repr

/-- Source: Portaria 576/1994 [anexo] art. 8 (vigor 1900-01-01). Reference period: 10 years for construction aid,
5 years for modernisation aid. -/
def periodoAnos : TipoAjuda → Nat
  | .construcao => 10
  | .modernizacao => 5

/-- An earlier aid to a counterpart vessel. -/
structure AjudaAnterior where
  tipo : TipoAjuda
  montante : Nat
  concessao : Date

/-- Source: Portaria 576/1994 [anexo] art. 8 (vigor 1900-01-01). Amount deducted for one earlier aid: the aid times
the fraction of the 10/5-year period still to run at the application date (in days, floored); nothing once the
period has elapsed. -/
def deducao (a : AjudaAnterior) (candidatura : Date) : Nat :=
  let fim := ({ a.concessao with y := a.concessao.y + periodoAnos a.tipo } : Date).toDays
  let ini := a.concessao.toDays
  let c := candidatura.toDays
  if c < fim && ini ≤ c then a.montante * (fim - c) / (fim - ini) else 0

/-- Source: Portaria 576/1994 [anexo] art. 8 (vigor 1900-01-01). Aid after deducting earlier aids to the
counterpart vessels (not below zero). -/
def ajudaLiquida (ajuda : Nat) (anteriores : List AjudaAnterior) (candidatura : Date) : Nat :=
  ajuda - (anteriores.map (deducao · candidatura)).foldl (· + ·) 0

private theorem mul_div_le_of_le (a x y : Nat) (h : x ≤ y) : a * x / y ≤ a :=
  Nat.div_le_of_le_mul (by rw [Nat.mul_comm y a]; exact Nat.mul_le_mul_left a h)

theorem deducao_le_montante (a : AjudaAnterior) (c : Date) : deducao a c ≤ a.montante := by
  unfold deducao
  simp only
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact mul_div_le_of_le _ _ _ (by omega)
  · exact Nat.zero_le _

/-! ## Arts. 9 and 15 — lock-in periods -/

/-- `k` years after `t`, same day and month. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Source: Portaria 576/1994 [anexo] art. 9 (vigor 1900-01-01). A vessel built with this aid may not be sold to a
non-EU country or put to a non-fishing use before 10 years from the start of activity. -/
def violaPermanenciaConstrucao (inicioAtividade evento : Date) (vendaExtraComunitaria outroFim : Bool) : Bool :=
  (vendaExtraComunitaria || outroFim) && decide (evento < addYears inicioAtividade 10)

/-- Source: Portaria 576/1994 [anexo] art. 15 (vigor 1900-01-01). A vessel modernised with this aid may not be
sold to a non-EU country or put to a non-fishing use for 5 years from the restart of activity. -/
def violaPermanenciaModernizacao (reinicioAtividade evento : Date) (vendaExtraComunitaria outroFim : Bool) : Bool :=
  (vendaExtraComunitaria || outroFim) && decide (evento < addYears reinicioAtividade 5)

/-! ## Art. 10 — access to modernisation aid -/

/-- Source: Portaria 576/1994 [anexo] art. 10 a) (vigor 1900-01-01). 75 days fishing or 80 % of authorised days in
each of the two 12-month periods (no immobilisation credit). -/
def atividadeModernizacaoOK (p1 p2 : Periodo) : Bool :=
  periodoOK p1.diasPesca p1.diasAutorizados && periodoOK p2.diasPesca p2.diasAutorizados

/-- Source: Portaria 576/1994 [anexo] art. 10 b) (vigor 1900-01-01). Vessel at most 30 years old, unless the
modernisation concerns working and safety conditions or on-board fishing-control equipment. -/
def idadeModernizacaoOK (construida candidatura : Date) (condicoesTrabalhoSeguranca controloPesca : Bool) : Bool :=
  decide (completedYears construida candidatura ≤ 30) || condicoesTrabalhoSeguranca || controloPesca

/-- Source: Portaria 576/1994 [anexo] art. 10 (vigor 1900-01-01). Both conditions a) and b). -/
def acessoModernizacao (p1 p2 : Periodo) (construida candidatura : Date)
    (condicoesTrabalhoSeguranca controloPesca : Bool) : Bool :=
  atividadeModernizacaoOK p1 p2 && idadeModernizacaoOK construida candidatura condicoesTrabalhoSeguranca controloPesca

/-- A vessel with 60 fishing days and 20 supported immobilisation days in each period (no authorised-days regime)
meets the art. 2 activity test but not the art. 10 one. -/
theorem imobilizacao_conta_so_construcao :
    let p : Periodo := ⟨60, 20, none⟩
    atividadeConstrucaoOK p p = true ∧ atividadeModernizacaoOK p p = false := by decide

/-- Under an authorised-days regime of 80 days, 64 fishing days per period suffice (fewer than 75). -/
theorem regime_autorizado_mais_brando :
    let p : Periodo := ⟨64, 0, some 80⟩
    atividadeModernizacaoOK p p = true ∧ periodoOK 64 none = false := by decide

/-! ## Art. 11 — minimum modernisation project -/

/-- Source: Portaria 576/1994 [anexo] art. 11 (vigor 1900-01-01). Modernisation projects with eligible expenses
below 300 contos are not admitted; for on-board communications and safety equipment the limit is 100 contos. -/
def modernizacaoAdmitida (despesasElegiveis : Nat) (comunicacoesSeguranca : Bool) : Bool :=
  decide (contos (if comunicacoesSeguranca then 100 else 300) ≤ despesasElegiveis)

/-- Between 100 and 300 contos only communications/safety projects are admitted. -/
theorem banda_100_300 (d : Nat) (h1 : contos 100 ≤ d) (h2 : d < contos 300) :
    modernizacaoAdmitida d true = true ∧ modernizacaoAdmitida d false = false := by
  unfold modernizacaoAdmitida contos at *
  simp only [if_true, Bool.false_eq_true, if_false, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-! ## Art. 14 — ineligible modernisation expenses -/

/-- An expense item of a modernisation project. -/
structure ItemModernizacao where
  valor : Nat
  manutencaoCorrente : Bool      -- a) painting, periodic maintenance, repairs
  comModernizacao : Bool         -- a) carried out together with a modernisation
  equipPescaNavegacao : Bool     -- b) fishing and navigation equipment
  dispensavel : Bool             -- b) other equipment dispensable for the vessel's activity
  segundaMao : Bool              -- c)
  amortizavel : Bool             -- d)

/-- Source: Portaria 576/1994 [anexo] art. 14 a)-d) (vigor 1998-07-30). Item-level exclusions. -/
def itemModernizacaoExcluido (i : ItemModernizacao) : Bool :=
  (i.manutencaoCorrente && !i.comModernizacao) || i.equipPescaNavegacao || i.dispensavel ||
  i.segundaMao || !i.amortizavel

/-- Source: Portaria 576/1994 [anexo] art. 14 (vigor 1998-07-30). Eligible modernisation cost: non-excluded items,
capped (e)) at 50 % of the eligible cost of a similar new vessel. -/
def custoElegivelModernizacao (is : List ItemModernizacao) (custoNovaCongenere : Nat) : Nat :=
  min (((is.filter (fun i => !itemModernizacaoExcluido i)).map (·.valor)).foldl (· + ·) 0)
    (custoNovaCongenere / 2)

theorem modernizacao_le_metade (is : List ItemModernizacao) (n : Nat) :
    2 * custoElegivelModernizacao is n ≤ n := by
  unfold custoElegivelModernizacao
  generalize List.foldl _ 0 _ = t
  have := Nat.min_le_right t (n / 2)
  omega

/-! ## Art. 16 — amounts and shares -/

/-- Source: Portaria 576/1994 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Eligible amount capped at the anexo I
maximum (a parameter). -/
def montanteElegivel (maxAnexoI elegivel : Nat) : Nat := min elegivel maxAnexoI

/-- Source: Portaria 576/1994 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Portuguese State share: 10 %. -/
def parteEstado (maxAnexoI elegivel : Nat) : Nat := montanteElegivel maxAnexoI elegivel * 10 / 100

/-- Source: Portaria 576/1994 [anexo] art. 16 n.º 2 (vigor 1900-01-01). IFOP share: 50 %. -/
def parteIFOP (maxAnexoI elegivel : Nat) : Nat := montanteElegivel maxAnexoI elegivel * 50 / 100

theorem apoioPublico_le_60 (m e : Nat) :
    100 * (parteEstado m e + parteIFOP m e) ≤ 60 * min e m := by
  unfold parteEstado parteIFOP montanteElegivel
  generalize min e m = x
  omega

/-- Modalities of the State share for construction aid (DL 189/94 art. 4, as listed in 16 n.º 3). -/
inductive Modalidade where
  | bonificacaoJuros | fundoPerdido | subsidioReembolsavel
  deriving DecidableEq, Repr

/-- Source: Portaria 576/1994 [anexo] art. 16 n.º 3 (vigor 1900-01-01). For construction aid the State share may
take any of the three listed modalities; the article does not regulate modernisation modalities. -/
def modalidadePermitida (tipo : TipoAjuda) (_m : Modalidade) : Option Bool :=
  match tipo with
  | .construcao => some true
  | .modernizacao => none

/-! ## Art. 19 — contract and payment -/

/-- Source: Portaria 576/1994 [anexo] art. 19 n.º 1 (vigor 1998-07-30). Last day to sign the contract with IFADAP:
60 days after the communication of the award. -/
def prazoContrato (comunicacao : Date) : Date := comunicacao.addDays 60

/-- Source: Portaria 576/1994 [anexo] art. 19 n.º 2 (vigor 1998-07-30). The right to the aid is lost when the
contract is not signed within the period for a cause attributable to the candidate. -/
def perdeDireito (comunicacao : Date) (celebracao : Option Date) (causaImputavel : Bool) : Bool :=
  causaImputavel &&
    (match celebracao with
     | some d => decide (prazoContrato comunicacao < d)
     | none => true)

/-- Source: Portaria 576/1994 [anexo] art. 19 n.º 3 (vigor 1998-07-30). Payment only once the candidate's tax and
social-security situation is verified as regularised (and the right has not been lost). -/
def pagamentoPermitido (comunicacao : Date) (celebracao : Option Date) (causaImputavel situacaoRegularizada : Bool) :
    Bool :=
  celebracao.isSome && !perdeDireito comunicacao celebracao causaImputavel && situacaoRegularizada

/-- Late signing for a cause not attributable to the candidate does not forfeit the right. -/
theorem atraso_nao_imputavel (c : Date) (d : Option Date) : perdeDireito c d false = false := rfl

end Law.Acts.Portaria_576_1994.P007
