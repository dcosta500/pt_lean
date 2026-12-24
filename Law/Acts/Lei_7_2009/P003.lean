import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Compensacao
import Law.Trabalho.Contraordenacoes
import Law.Trabalho.Tempo

/-!
# Código do Trabalho (Lei n.º 7/2009, anexo) — batch 003

## Formalized
* Temporary work: arts. 186 (safety and health), 187 (training), 188 (replacement), 190 and 191 (the security bond:
  what it guarantees and how it is called), 192 (accessory sanctions).
* Place of work: arts. 194 (transfer), 196 (notice of transfer).
* Working time: arts. 202 (time records), 206 (group adaptability), 207 (reference period), 210 (exceptions to the
  maximum normal period), 217 (change of schedule), 221 (shifts), 225 (night workers), 226, 229, 230 (overtime).
* Leave and absence: arts. 240, 245, 246 (annual leave), 252-B (endometriosis), 254 (proof of absence).
* Art. 261 (kinds of pay and the average of variable pay).

## Modelling choices
* A `Dia` is a day number (`Date.toDays`). "Dias úteis" are counted with `Law.Prazos.addC` over a calendar `Cal`.
  Periods in months or years use `Law.Prazos.addMonths`.
* The Code has no general rule on how to count, so a period for an act between private parties
  follows the Código Civil (arts. 279 and 296, `ccEnd`): arts. 191 n.ºs 1 and 2 (employer), 202
  n.º 3 and 254 n.º 1. Art. 191 n.º 1 is one period, that of the claim; the notice it asks for to
  the public employment service goes with the claim and has the same end. "15 dias" are then two
  weeks (art. 279 d)), and an end on a Sunday or holiday moves to the next open day (art. 279 e)).
* Periods before the labour inspectorate or the public employment service count in working days
  (CPA art. 87, `cpaEnd`): art. 191 n.ºs 2 (inspectorate), 4 and 5. Reading: the Code does not
  call these steps an administrative procedure. In the other reading they too follow the Código
  Civil; the observations on art. 191 give both counts for n.ºs 2 and 4. In n.º 5 the eight days
  would then be one week (art. 279 d)), with an end that moves (e)).
* Notices in advance and durations (arts. 188, 196, 217) and time in arrears (arts. 190 n.º 1 and
  191 n.º 2, "período superior a") are counted continuously and their end does not move. The "oito
  dias" of notice in art. 196 are taken as eight days, not as the "uma semana" of CC art. 279 d).
* Judgments ("prejuízo sério", "adequada", "motivo atendível", "exigências imperiosas") are `Bool` inputs.
* Severity is `Contraordenacoes.Grav`; `none` means that the article itself attaches no coima to that number.
* Art. 194 n.º 6 (derogation by collective instrument) is applied to n.º 1 in `admissivel194`; the definitions for
  n.ºs 3 to 5 state the legal rule, which holds when no collective instrument sets it aside.
* Amounts that need a division are scaled, as each docstring says: these articles state no rounding rule.

## Readings
* Art. 187 n.º 2: the "duração mais elevada" of art. 131 n.º 2 is 40 h × days of contract in the year ÷ days of the year.
* Art. 191 n.º 6 a): the limit of three RMMG is applied to each worker; the excess stays a "crédito retributivo" and
  falls into b). The article fixes no order inside a), c) and d), so only the total paid to each of those is computed.
* Art. 206 n.º 1 a): members of the signing union and workers who chose the agreement are added together.
  "Entre os três e os seis anos" is read both as under six and as including age six (`inclui6`).
* Art. 221 n.º 5: "em cada período de sete dias" is read as fixed blocks and as any seven consecutive days;
  `art221_blocos_13` and `art221_blocos_12` give the difference.
* Art. 226 n.º 3 d): training beyond two hours a day is overtime as a whole or only in the excess
  (`art226_formacao_leituras`).
* Art. 230 n.º 1 refers to art. 229 n.º 3, whose measure is the daily rest lost. Read literally the rest owed is zero
  whenever the worker has the remainder of the rest day; read as the weekly rest lost it is the time worked
  (`art230_leituras`). Lei 99/2003 [anexo] art. 203 n.º 1 said "de duração igual ao período" worked. Not reported as a
  finding: the second reading gives the provision a sense, and art. 233 n.º 1 (11 more hours next to the weekly rest)
  bears on what rest is missing.
* Art. 240 n.º 3: half of the previous year's leave is what may be taken after 30 April, when n.º 2 stops applying.
* Art. 245 n.º 3: the "cômputo total" includes leave already enjoyed under the contract.
* Art. 252-B n.º 1: one block of at most three days in each month of work; the looser reading (three days in all,
  consecutive or not) is `art252B_total`.

## Observations on arts. 190 and 191
They depend on how the 30 days of art. 191 n.º 4 are counted, so none is claimed as a finding.
* Art. 190 n.º 1 b) guarantees social security contributions "em mora por período superior a 30
  dias", and art. 191 n.º 4 lets the creditor "dos demais encargos previstos no artigo anterior"
  ask for payment "nos 30 dias seguintes à data do seu vencimento". In working days the two rules
  always meet (`art190_191_contribuicoes_com_janela`). By the Código Civil they meet only when the
  30th day is a Sunday or holiday (`art190_191_contribuicoes_279e`). Reading: "seu" refers to the
  credit and mora runs from the due date.
* The declaration that the worker must attach may come as late as the end of three periods in a
  row: arrears over 15 days, five days for the employer, ten for the inspectorate. In working days
  it is always in time for the request (`art191_declaracao_a_tempo`). By the Código Civil it comes
  too late whenever the 30th day is open (`art191_declaracao_tardia_279e`), unless the ten days
  run from the worker's request and not from the refusal, which the article does not settle
  (`art191_declaracao_desde_o_pedido`).

## Findings
None.

## Left out
* Art. 190 n.º 1 and art. 192 n.º 4, "legislação específica" (the amount of the bond is in DL
  260/2009 art. 7); art. 221 n.º 2 (preferences of the workers, "na medida do possível"); art. 225
  n.º 4 (reference to art. 222); art. 230 n.º 4 (pharmacies, specific legislation); art. 207 n.º
  3, final part (reference to art. 205 n.º 3); art. 217 n.º 1 (reference to the rules on drawing
  up the schedule); art. 252-B n.º 3 (reference to art. 254); art. 254 n.º 3, "legislação
  específica" (how a doctor checks the illness).
-/

namespace Law.Acts.Lei_7_2009.P003

open Law.Prazos (Cal addC addMonths ccEnd cpaEnd)
open Law.Trabalho.Contraordenacoes (Grav)

/- A day number, as given by `Date.toDays`. -/
local notation "Dia" => Nat

/-! ## Art. 186 — safety and health of temporary workers -/

/-- The two parties that owe duties in temporary work. -/
inductive Parte | ett | utilizador
  deriving DecidableEq, Repr

/-- The written information of art. 186 n.º 2, alíneas a) to d). -/
structure Info186 where
  porEscrito : Bool
  antesDaCedencia : Bool
  riscos : Bool              -- a) results of the risk assessment
  riscoElevado : Bool        -- high risks of a particularly dangerous post
  qualificacaoEVigilancia : Bool  -- a) need for qualification and special medical surveillance
  perigoGrave : Bool         -- b)
  socorros : Bool            -- c) first aid, fire, evacuation, and those in charge of them
  acessoMedico : Bool        -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 186 n.º 2 (vigor 2023-05-01). Written, before the assignment, and complete; the
second half of a) is owed only for high risks of a particularly dangerous post. -/
def info186Ok (i : Info186) : Bool :=
  i.porEscrito && i.antesDaCedencia && i.riscos && (!i.riscoElevado || i.qualificacaoEVigilancia) &&
    i.perigoGrave && i.socorros && i.acessoMedico

/-- The facts relevant to the other numbers of art. 186. -/
structure Factos186 where
  mesmoNivelProteccao : Bool     -- n.º 1
  info : Info186                 -- n.º 2
  infoAoTrabalhador : Bool       -- n.º 3: passed on in writing and before the assignment
  examesPelaETT : Bool           -- n.º 4
  fichasConservadas : Bool       -- n.º 4
  informouApto : Bool            -- n.º 5
  informouQualificado : Bool     -- n.º 5
  informouTemInfo : Bool         -- n.º 5
  formacaoAdequada : Bool        -- n.º 6, judgment
  expostoRiscoElevado : Bool     -- n.º 7
  vigilanciaEspecial : Bool      -- n.º 7, provided by the user undertaking
  contraIndicacao : Bool         -- n.º 7
  contraIndicacaoComunicada : Bool  -- n.º 7, doctor to doctor
  inicio : Dia                   -- n.º 8: start of the activity
  /-- n.º 8: day of notice to the safety services, safety representatives, workers with specific functions in this
  field and works council (`none`: not notified). -/
  comunicacoes : List (Option Dia)

/-- Source: Lei 7/2009 [anexo] art. 186 n.ºs 1 a 8 (vigor 2023-05-01). Whether number `n` is complied with. The notice
of n.º 8 must reach each addressee within the five working days after the start of the activity. -/
def cumpre186 (C : Cal) (f : Factos186) : Nat → Bool
  | 1 => f.mesmoNivelProteccao
  | 2 => info186Ok f.info
  | 3 => f.infoAoTrabalhador
  | 4 => f.examesPelaETT && f.fichasConservadas
  | 5 => f.informouApto && f.informouQualificado && f.informouTemInfo
  | 6 => f.formacaoAdequada
  | 7 => !f.expostoRiscoElevado ||
      (f.vigilanciaEspecial && (!f.contraIndicacao || f.contraIndicacaoComunicada))
  | 8 => f.comunicacoes.all fun d => match d with
      | some d => decide (d ≤ addC C.biz f.inicio 5)
      | none => false
  | _ => true

/-- Source: Lei 7/2009 [anexo] art. 186 n.ºs 2 a 8 (vigor 2023-05-01). Who owes each duty. -/
def devedor186 : Nat → Option Parte
  | 2 | 6 | 7 | 8 => some .utilizador
  | 3 | 4 | 5 => some .ett
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 186 n.º 9 (vigor 2023-05-01). Severity by number violated; n.º 1 has none here. -/
def grav186 : Nat → Option Grav
  | 7 => some .mg
  | 4 | 5 | 6 => some .grave
  | 2 | 3 | 8 => some .leve
  | _ => none

/-! ## Art. 187 — training of temporary workers -/

/-- A duration in complete months and remaining days. -/
structure Duracao where
  meses : Nat
  dias : Nat
  deriving DecidableEq, Repr

/-- "Superior a `n` meses". -/
def Duracao.superiorA (d : Duracao) (n : Nat) : Bool := decide (n < d.meses) || (d.meses == n && decide (0 < d.dias))

/-- Source: Lei 7/2009 [anexo] art. 187 n.º 1 (vigor 1900-01-01). The agency must train a fixed-term temporary worker
when the contract with its renewals, or the sum of successive contracts in a calendar year, exceeds three months. -/
def formacaoDevida187 (aTermo : Bool) (contratoComRenovacoes somaNoAno : Duracao) : Bool :=
  aTermo && (contratoComRenovacoes.superiorA 3 || somaNoAno.superiorA 3)

/-- Source: Lei 7/2009 [anexo] art. 187 n.º 2 (vigor 1900-01-01). Minimum hours, in units of 1/`A` hour, where `A` is
the number of days in the year and `D` the days of contract in it: eight hours, or the proportional part of the 40 h of
art. 131 n.º 2 when higher. That part is owed to workers hired for three months or more (`tresMesesOuMais`). -/
def horasMin187 (tresMesesOuMais : Bool) (D A : Nat) : Nat :=
  if tresMesesOuMais then max (8 * A) (40 * D) else 8 * A

/-- Source: Lei 7/2009 [anexo] art. 187 n.º 3 (vigor 1900-01-01). At least 1 % of the annual turnover in this activity
goes to training the temporary workers. -/
def afetacao187Ok (volume afetado : Nat) : Bool := decide (volume ≤ 100 * afetado)

/-- Source: Lei 7/2009 [anexo] art. 187 n.º 4 (vigor 1900-01-01). Nothing may be charged to the worker. -/
def cobranca187Ok (quantiaExigida : Nat) : Bool := quantiaExigida == 0

/-- Source: Lei 7/2009 [anexo] art. 187 n.ºs 5 e 6 (vigor 1900-01-01). Any violation is serious; charging the worker
(n.º 4) may add a suspension of activity of up to 24 months, recorded in the national register. The second component is
the maximum suspension in months. -/
def sancao187 (violouN1ou2ou3 violouN4 : Bool) : Option Grav × Nat :=
  (if violouN1ou2ou3 || violouN4 then some .grave else none, if violouN4 then 24 else 0)

/-! ## Art. 188 — replacement of a temporary worker -/

/-- Source: Lei 7/2009 [anexo] art. 188 n.º 2 (vigor 1900-01-01). Initial days in which the user undertaking may refuse
the worker: 15 if the contract of use lasts less than six months, otherwise 30. -/
def diasRecusa188 (contratoUtilizacao : Duracao) : Nat := if contratoUtilizacao.meses < 6 then 15 else 30

/-- The events that make the agency send another worker. `diaDePermanencia` counts from 1. -/
inductive Motivo188
  | cessacaoDoContrato
  | ausencia
  | recusa (diaDePermanencia : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 188 n.ºs 1 e 2 (vigor 1900-01-01). Latest hour by which the agency must send another
worker: 48 hours after the event at `hora`, unless the parties agreed otherwise. `none`: no duty under this article. -/
def limiteSubstituicao188 (acordoEmContrario : Bool) (contratoUtilizacao : Duracao) (m : Motivo188) (hora : Nat) :
    Option Nat :=
  if acordoEmContrario then none else
  match m with
  | .cessacaoDoContrato | .ausencia => some (hora + 48)
  | .recusa d => if 1 ≤ d ∧ d ≤ diasRecusa188 contratoUtilizacao then some (hora + 48) else none

/-! ## Arts. 190 and 191 — the bond of the temporary work agency -/

/-- Credits named in art. 190. `compensacao366` is the compensation for termination calculated under art. 366. -/
inductive Credito190
  | retribuicao
  | indemnizacaoCessacao
  | compensacao366
  | outraCompensacaoCessacao
  | outraPrestacaoPecuniaria
  | contribuicaoSegSocial
  deriving DecidableEq, Repr

/-- Days of arrears that must be exceeded: 30 for social security contributions, 15 for the worker's credits.
Source: Lei 7/2009 [anexo] art. 190 n.º 1 a) e b) (vigor 2013-10-01). -/
def moraMinima190 : Credito190 → Nat
  | .contribuicaoSegSocial => 30
  | _ => 15

/-- Source: Lei 7/2009 [anexo] art. 190 n.ºs 1 e 2 (vigor 2013-10-01). Whether the bond guarantees the credit after
`mora` days of arrears; the art. 366 compensation is excluded for the "novos contratos de trabalho". -/
def garantido190 (novoContrato : Bool) (c : Credito190) (mora : Nat) : Bool :=
  decide (moraMinima190 c < mora) && !(novoContrato && c == .compensacao366)

/-- Source: Lei 7/2009 [anexo] art. 190 n.º 3 (vigor 2013-10-01). The worker's credit in arrears may be verified by a
definitive decision imposing a coima for the non-payment or by a final judgment. -/
def moraVerificada190 (coimaDefinitiva sentencaTransitada : Bool) : Bool := coimaDefinitiva || sentencaTransitada

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 1 (vigor 2023-05-01). To be paid from the bond the
worker claims the credits within 30 days of the end of the contract and tells the public
employment service.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01): the end of the period. -/
def reclamacao191Ok (C : Cal) (termoDoContrato reclamacao : Dia) (comunicouServicoEmprego : Bool) :
    Bool :=
  decide (reclamacao ≤ ccEnd C termoDoContrato 30) && comunicouServicoEmprego

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 2 (vigor 2023-05-01). First day on which the declaration can be asked for:
the failure to pay has lasted more than 15 days. -/
def primeiroDiaPedido191 (vencimento : Dia) : Dia := vencimento + 16

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 2 (vigor 2023-05-01). Last day for the employer to issue the declaration:
five days after the worker's request.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01): the end of the period. -/
def limiteEmpregador191 (C : Cal) (pedido : Dia) : Dia := ccEnd C pedido 5

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 2 (vigor 2023-05-01). Last day for the labour
inspectorate to issue it: ten working days after the employer's refusal.
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count. -/
def limiteInspecao191 (C : Cal) (recusa : Dia) : Dia := cpaEnd C false recusa 10

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 3 (vigor 2023-05-01). Required contents of the declaration. -/
def declaracao191Ok (natureza montante periodo : Bool) : Bool := natureza && montante && periodo

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 4 (vigor 2023-05-01). The worker, or the creditor of the other charges of
art. 190, may ask for payment from the bond in the 30 working days after the credit falls due.
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count. -/
def janela191 (C : Cal) (vencimento pedido : Dia) : Bool :=
  decide (vencimento < pedido) && decide (pedido ≤ cpaEnd C false vencimento 30)

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 4 (vigor 2023-05-01). A request within the window, with the declaration of
n.º 2 already issued on day `declaracao`. -/
def pedido191Ok (C : Cal) (vencimento pedido declaracao : Dia) : Bool :=
  janela191 C vencimento pedido && decide (declaracao ≤ pedido)

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 5 (vigor 2023-05-01). When the declaration came from
the inspectorate, the credit is paid unless the agency proves payment within eight working days of
being notified (`prova`: day of the proof).
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count. -/
def pagaPelaCaucao191 (C : Cal) (declaracaoDaInspecao : Bool) (notificacao : Dia)
    (prova : Option Dia) : Bool :=
  !declaracaoDaInspecao || match prova with
    | some d => decide (cpaEnd C false notificacao 8 < d)
    | none => true

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 8 (vigor 2023-05-01). -/
def grav191 : Nat → Option Grav
  | 2 | 3 => some .leve
  | _ => none

/-- Contributions are guaranteed only after more than 30 days of arrears (art. 190 n.º 1 b)) and
payment is requested in the 30 working days after they fall due (art. 191 n.º 4): day 31 always
satisfies both. -/
theorem art190_191_contribuicoes_com_janela (C : Cal) (novo : Bool) (vencimento : Dia) :
    janela191 C vencimento (vencimento + 31) = true ∧
      garantido190 novo .contribuicaoSegSocial 31 = true := by
  have := Law.Prazos.cpa_weekend_floor C vencimento 30 (by omega)
  refine ⟨?_, by cases novo <;> decide⟩
  simp only [janela191, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The other count of art. 191 n.º 4, by the Código Civil (CC art. 279 e)): some day satisfies
both rules exactly when the 30th day after the due date is a Sunday or holiday. -/
theorem art190_191_contribuicoes_279e (C : Cal) (novo : Bool) (vencimento : Dia) :
    (∃ pedido, vencimento < pedido ∧ pedido ≤ Law.Prazos.ccEnd C vencimento 30 ∧
        garantido190 novo .contribuicaoSegSocial (pedido - vencimento) = true) ↔
      Law.Prazos.ccOpen C (vencimento + 30) = false := by
  have e30 : Law.Prazos.ccEff 30 = 30 := by decide
  unfold Law.Prazos.ccEnd Law.Prazos.roll
  rw [e30]
  constructor
  · rintro ⟨p, h1, h2, h3⟩
    cases ho : Law.Prazos.ccOpen C (vencimento + 30)
    · rfl
    exfalso
    have : Law.Prazos.firstFrom (Law.Prazos.ccOpen C) Law.Prazos.W (vencimento + 30) = vencimento + 30 :=
      Law.Prazos.firstFrom_self _ _ _ ho
    simp only [garantido190, moraMinima190, Bool.and_eq_true, decide_eq_true_eq] at h3
    omega
  · intro ho
    refine ⟨vencimento + 31, by omega, ?_, by cases novo <;> simp [garantido190, moraMinima190]⟩
    have h : Law.Prazos.firstFrom (Law.Prazos.ccOpen C) Law.Prazos.W (vencimento + 30) =
        Law.Prazos.firstFrom (Law.Prazos.ccOpen C) (Law.Prazos.W - 1) (vencimento + 30 + 1) := by
      show Law.Prazos.firstFrom (Law.Prazos.ccOpen C) 64 _ = _
      simp [Law.Prazos.firstFrom, ho, Law.Prazos.W]
    have := Law.Prazos.firstFrom_ge (Law.Prazos.ccOpen C) (Law.Prazos.W - 1) (vencimento + 30 + 1)
    omega

/-- For a worker's wages the same two rules leave the days from day 16 after the due date to
the end of the window. -/
theorem art190_191_janela_retribuicao (C : Cal) (novo : Bool) (vencimento pedido : Dia) :
    (janela191 C vencimento pedido = true ∧
        garantido190 novo .retribuicao (pedido - vencimento) = true) ↔
      vencimento + 16 ≤ pedido ∧ pedido ≤ cpaEnd C false vencimento 30 := by
  have h : (Credito190.retribuicao == Credito190.compensacao366) = false := by decide
  simp only [janela191, garantido190, moraMinima190, h, Bool.and_false, Bool.not_false,
    Bool.and_true, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- A working day is never closed for CC art. 279 e). -/
theorem ccOpen_of_biz (C : Cal) (z : Nat) (h : C.biz z = true) : Law.Prazos.ccOpen C z = true := by
  simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq] at h
  have hs : Law.Prazos.isSun z = false := by
    simp only [Law.Prazos.isSun, beq_eq_false_iff_ne]
    omega
  simpa [Law.Prazos.ccOpen, hs] using h.2

/-- A period of the Código Civil whose nominal end is not after the `k`th working day ends by that
day. -/
theorem ccEnd_le_addC (C : Cal) (hA : Law.Prazos.Adequate C.biz) (s n v k : Nat)
    (h : s + Law.Prazos.ccEff n ≤ v + (k + 1) + 2 * (k / 5)) :
    ccEnd C s n ≤ addC C.biz v (k + 1) := by
  have h1 := (Law.Prazos.bizW_bounds v (k + 1) (by omega)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) v (k + 1)
  rw [Nat.add_sub_cancel] at h1
  exact Law.Prazos.firstFrom_le_of _ _ _ _ (by omega)
    (ccOpen_of_biz C _ (Law.Prazos.addC_hit C.biz hA v k))

/-- Worst case of art. 191 n.º 2: the worker asks on the first possible day, the employer refuses
on its last day and the inspectorate issues the declaration on its last day. A request made that
day is still in the window. -/
theorem art191_declaracao_a_tempo (C : Cal) (hA : Law.Prazos.Adequate C.biz) (vencimento : Dia) :
    let declaracao := limiteInspecao191 C (limiteEmpregador191 C (primeiroDiaPedido191 vencimento))
    pedido191Ok C vencimento declaracao declaracao = true := by
  have h1 : limiteEmpregador191 C (primeiroDiaPedido191 vencimento) ≤ addC C.biz vencimento 20 :=
    ccEnd_le_addC C hA _ 5 vencimento 19 (by
      rw [show Law.Prazos.ccEff 5 = 5 from rfl]
      unfold primeiroDiaPedido191
      omega)
  have h2 := Law.Prazos.addC_mono_s C.biz h1 10
  rw [← Law.Prazos.addC_add] at h2
  have h3 : limiteInspecao191 C (limiteEmpregador191 C (primeiroDiaPedido191 vencimento)) ≤
      cpaEnd C false vencimento 30 := by
    simpa [limiteInspecao191, cpaEnd] using Law.Prazos.roll_mono C.opn h2
  have h4 := Law.Prazos.cpa_ge_cont C (limiteEmpregador191 C (primeiroDiaPedido191 vencimento)) 10
  have h5 := Law.Prazos.ccEnd_ge C (primeiroDiaPedido191 vencimento) 5
  simp only [pedido191Ok, janela191, Bool.and_eq_true, decide_eq_true_eq]
  simp only [limiteInspecao191, limiteEmpregador191, primeiroDiaPedido191] at *
  omega

/-- The same worst case with every period counted by the Código Civil: the declaration comes after
the window whenever the 30th day after the due date is not a Sunday or holiday. -/
theorem art191_declaracao_tardia_279e (C : Cal) (vencimento : Dia)
    (h : Law.Prazos.ccOpen C (vencimento + 30) = true) :
    ccEnd C vencimento 30 <
      ccEnd C (limiteEmpregador191 C (primeiroDiaPedido191 vencimento)) 10 := by
  have e30 : ccEnd C vencimento 30 = vencimento + 30 := Law.Prazos.roll_self _ _ h
  have h1 := Law.Prazos.ccEnd_ge C (primeiroDiaPedido191 vencimento) 5
  have h2 := Law.Prazos.ccEnd_ge C (limiteEmpregador191 C (primeiroDiaPedido191 vencimento)) 10
  rw [show Law.Prazos.ccEff 5 = 5 from rfl] at h1
  rw [show Law.Prazos.ccEff 10 = 10 from rfl] at h2
  simp only [limiteEmpregador191, primeiroDiaPedido191] at *
  omega

/-- The other reading of art. 191 n.º 2: if the ten days of the inspectorate run from the worker's
request and not from the refusal, the declaration is in time also by the Código Civil. -/
theorem art191_declaracao_desde_o_pedido (C : Cal) (vencimento : Dia) :
    ccEnd C (primeiroDiaPedido191 vencimento) 10 ≤ ccEnd C vencimento 30 :=
  Law.Prazos.roll_mono _ (by
    rw [show Law.Prazos.ccEff 10 = 10 from rfl, show Law.Prazos.ccEff 30 = 30 from rfl]
    unfold primeiroDiaPedido191
    omega)

/-- If the employer itself issues the declaration in time, a worker who asked by day 35 still has
the window open. -/
theorem art191_declaracao_do_empregador (C : Cal) (hA : Law.Prazos.Adequate C.biz)
    (vencimento p : Dia) (h1 : primeiroDiaPedido191 vencimento ≤ p) (h2 : p ≤ vencimento + 35) :
    pedido191Ok C vencimento (limiteEmpregador191 C p) (limiteEmpregador191 C p) = true := by
  have h3 := ccEnd_le_addC C hA p 5 vencimento 29 (by
    rw [show Law.Prazos.ccEff 5 = 5 from rfl]
    omega)
  have h4 : addC C.biz vencimento (29 + 1) ≤ cpaEnd C false vencimento 30 := by
    simpa [cpaEnd] using Law.Prazos.roll_ge C.opn (addC C.biz vencimento (29 + 1))
  have h5 := Law.Prazos.ccEnd_ge C p 5
  rw [show Law.Prazos.ccEff 5 = 5 from rfl] at h5
  simp only [pedido191Ok, janela191, limiteEmpregador191, primeiroDiaPedido191, Bool.and_eq_true,
    decide_eq_true_eq] at *
  omega

/-- 2026: a claim on Monday 1 June for a contract that ended on 1 May; the employer's five days
end after Easter Sunday; the inspectorate has until 20 April for a refusal of 6 April; the window
for a credit due on 1 May ends on 16 June; and the proof is in time on 12 March for a notice
of 2 March. -/
example :
    let D := Law.Prazos.D
    reclamacao191Ok Law.Prazos.pt (D 2026 5 1) (D 2026 6 1) true = true ∧
    limiteEmpregador191 Law.Prazos.pt (D 2026 3 31) = D 2026 4 6 ∧
    limiteInspecao191 Law.Prazos.pt (D 2026 4 6) = D 2026 4 20 ∧
    cpaEnd Law.Prazos.pt false (D 2026 5 1) 30 = D 2026 6 16 ∧
    pagaPelaCaucao191 Law.Prazos.pt true (D 2026 3 2) (some (D 2026 3 12)) = false := by
  decide +kernel

/-- What one creditor asks to be paid from the bond, in cents. -/
structure Pedido191 where
  retribUltimos30 : Nat      -- wages of the last 30 days of activity
  outrosRetributivos : Nat
  indemnizacaoCessacao : Nat
  compensacaoCessacao : Nat
  demaisEncargos : Nat
  novoContrato : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 6 a) (vigor 2023-05-01). First rank: wages of the last 30 days, up to three
times the minimum monthly wage `R`. -/
def rankA (R : Nat) (p : Pedido191) : Nat := min p.retribUltimos30 (3 * R)

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 6 b) (vigor 2023-05-01). Second rank: the other wage credits, here with the
part of the last 30 days above the limit of a). -/
def rankB (R : Nat) (p : Pedido191) : Nat := p.outrosRetributivos + (p.retribUltimos30 - 3 * R)

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 6 c) e n.º 7 (vigor 2023-05-01). Third rank: indemnities and compensation for
termination; for the new contracts the compensation has no rank. -/
def rankC (p : Pedido191) : Nat := p.indemnizacaoCessacao + (if p.novoContrato then 0 else p.compensacaoCessacao)

/-- Pay a list of amounts in order out of `C` until it runs out. -/
def reparte (C : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => min C x :: reparte (C - min C x) xs

def soma (l : List Nat) : Nat := l.foldr (· + ·) 0

/-- Totals asked in each rank a) to d). -/
def totais191 (R : Nat) (ps : List Pedido191) : List Nat :=
  [soma (ps.map (rankA R)), soma (ps.map (rankB R)), soma (ps.map rankC), soma (ps.map (·.demaisEncargos))]

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 6 (vigor 2023-05-01). Amount of a bond `C` paid to each rank a) to d). -/
def pagoPorClasse191 (C R : Nat) (ps : List Pedido191) : List Nat := reparte C (totais191 R ps)

/-- Source: Lei 7/2009 [anexo] art. 191 n.º 6 b) (vigor 2023-05-01). Inside the second rank, what is left after the
first is paid "por ordem de pedido"; `ps` is in that order. -/
def pagoB191 (C R : Nat) (ps : List Pedido191) : List Nat :=
  reparte (C - soma (ps.map (rankA R))) (ps.map (rankB R))

theorem reparte_soma (C : Nat) (l : List Nat) : soma (reparte C l) = min C (soma l) := by
  induction l generalizing C with
  | nil => simp [reparte, soma]
  | cons x xs ih =>
    have := ih (C - min C x)
    simp only [reparte, soma, List.foldr_cons] at *; omega

/-- Nothing reaches a later rank unless every earlier one has been paid in full. -/
theorem art191_precedencia (C x : Nat) (xs : List Nat) (h : 0 < soma (reparte (C - min C x) xs)) :
    min C x = x := by
  rw [reparte_soma] at h; omega

/-! ## Art. 192 — accessory sanctions -/

/-- Facts that expose the agency to an accessory sanction. -/
inductive Infracao192
  | menorIdadeOuEscolaridade                 -- n.º 1
  | semSeguroAcidentes                       -- n.º 2 a)
  | atrasoRetribuicao (dias : Nat)           -- n.º 2 b)
  | semContribuicaoFGCT                      -- n.º 2 c)
  | contratoUtilizacaoSemLicenca             -- n.º 3
  deriving DecidableEq, Repr

/-- Possible accessory sanctions: prohibition of activity (maximum, in months) and closure until regularised. -/
inductive Sancao192
  | interdicao (maxMeses : Nat)
  | encerramentoAteRegularizacao
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 192 n.ºs 1 a 3 (vigor 2023-05-01). The sanction that may be added to the coima. The
infractions of n.º 2 need recidivism, and late pay counts only beyond 30 days. -/
def sancao192 (reincidente : Bool) : Infracao192 → Option Sancao192
  | .menorIdadeOuEscolaridade => some (.interdicao 24)
  | .semSeguroAcidentes | .semContribuicaoFGCT => if reincidente then some (.interdicao 24) else none
  | .atrasoRetribuicao d => if reincidente && decide (30 < d) then some (.interdicao 24) else none
  | .contratoUtilizacaoSemLicenca => some .encerramentoAteRegularizacao

/-- Source: Lei 7/2009 [anexo] art. 192 n.º 4 (vigor 2023-05-01). Every one of these sanctions is entered in the
national register of temporary work agencies. -/
def averbada192 (s : Option Sancao192) : Bool := s.isSome

/-! ## Arts. 194 and 196 — transfer to another place of work -/

/-- Grounds of art. 194 n.º 1. -/
inductive Fundamento194
  | mudancaOuExtincao        -- a) total or partial
  | outroInteresseEmpresa    -- b)
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 1 (vigor 2012-08-01). The absence of serious harm is a condition only of b). -/
def admissivelLei194 (f : Fundamento194) (prejuizoSerio : Bool) : Bool :=
  match f with
  | .mudancaOuExtincao => true
  | .outroInteresseEmpresa => !prejuizoSerio

/-- An agreement widening or narrowing n.º 1. `permite`: what it says for the transfer at hand. -/
structure Acordo194 where
  celebrado : Date
  primeiraAplicacao : Option Date
  permite : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 2 (vigor 2012-08-01). The agreement lapses after two years if it has not
been applied by then. -/
def acordoVigente194 (a : Acordo194) (hoje : Date) : Bool :=
  let fim := addMonths a.celebrado 24
  decide (hoje ≤ fim) || match a.primeiraAplicacao with
    | some d => decide (d ≤ fim)
    | none => false

/-- Source: Lei 7/2009 [anexo] art. 194 n.ºs 1, 2 e 6 (vigor 2012-08-01). Whether the employer may transfer the worker:
the collective instrument may set the rule aside (`irct`: its answer, if it has one); then an agreement in force; then
the law. -/
def admissivel194 (irct : Option Bool) (acordo : Option Acordo194) (hoje : Date) (f : Fundamento194)
    (prejuizoSerio : Bool) : Bool :=
  match irct with
  | some r => r
  | none => match acordo with
    | some a => if acordoVigente194 a hoje then a.permite else admissivelLei194 f prejuizoSerio
    | none => admissivelLei194 f prejuizoSerio

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 3 (vigor 2012-08-01). A temporary transfer lasts at most six months, save for
compelling needs of the undertaking. -/
def duracaoTemporaria194Ok (inicio fim : Date) (exigenciasImperiosas : Bool) : Bool :=
  exigenciasImperiosas || decide (fim ≤ addMonths inicio 6)

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 4 (vigor 2012-08-01). Costs borne by the employer: the increase in travel
costs and, for a definitive transfer, moving house or, for a temporary one, lodging. -/
def custos194 (definitiva : Bool) (acrescimoDeslocacao mudancaResidencia alojamento : Nat) : Nat :=
  acrescimoDeslocacao + (if definitiva then mudancaResidencia else alojamento)

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 5 (vigor 2012-08-01). In a definitive transfer with serious harm the worker
may terminate the contract with the compensation of art. 366, here for `s` days of seniority and in the 1/10950-cent
units of `Law.Trabalho.Compensacao`. Art. 366 n.º 1 gives 14 days of pay per year; its n.º 6 sends fixed-term and
temporary contracts (`aTermoOuTemporario`) to the 24 days of arts. 344 and 345. `none`: no right under this article. -/
def resolucao194 (definitiva prejuizoSerio aTermoOuTemporario : Bool) (R base s : Nat) : Option Nat :=
  if definitiva && prejuizoSerio then
    some (if aTermoOuTemporario then Law.Trabalho.Compensacao.compFixedTerm R base s
      else Law.Trabalho.Compensacao.compCollective R base s)
  else none

/-- Source: Lei 7/2009 [anexo] art. 194 n.º 7 (vigor 2012-08-01). Severity by number violated and kind of transfer. -/
def grav194 (definitiva : Bool) : Nat → Option Grav
  | 1 | 4 => if definitiva then some .grave else none
  | 3 => some .leve
  | _ => none

/-- Without an agreement or collective instrument, a worker who may terminate because of a lawful transfer was
transferred under a): a transfer under b) that causes serious harm is not lawful in the first place. -/
theorem art194_resolucao_so_na_alinea_a (hoje : Date) (f : Fundamento194)
    (h : admissivel194 none none hoje f true = true) : f = .mudancaOuExtincao := by
  cases f <;> simp_all [admissivel194, admissivelLei194]

/-- Source: Lei 7/2009 [anexo] art. 196 n.º 1 (vigor 2023-05-01). Days of notice: 30 if definitive, eight if temporary. -/
def antecedencia196 (definitiva : Bool) : Nat := if definitiva then 30 else 8

/-- Source: Lei 7/2009 [anexo] art. 196 n.ºs 1 e 2 (vigor 2023-05-01). The notice is in writing, on time, reasoned, gives
the expected duration and, when the transfer rests on an agreement of art. 194 n.º 2, mentions it. -/
def comunicacao196Ok (definitiva : Bool) (comunicacao transferencia : Dia)
    (escrita fundamentada duracaoPrevisivel baseadaEmAcordo mencionaAcordo : Bool) : Bool :=
  escrita && decide (comunicacao + antecedencia196 definitiva ≤ transferencia) && fundamentada &&
    duracaoPrevisivel && (!baseadaEmAcordo || mencionaAcordo)

/-- Source: Lei 7/2009 [anexo] art. 196 n.º 3 (vigor 2023-05-01). -/
def grav196 (definitiva : Bool) : Grav := if definitiva then .grave else .leve

/-! ## Art. 202 — records of working time -/

/-- One day of the record, in minutes from midnight of the first day. -/
structure RegistoDia where
  inicio : Nat
  termo : Nat
  /-- Breaks that are not working time, as (start, end). -/
  interrupcoes : List (Nat × Nat)
  /-- Extra work done instead of losing pay (art. 257 n.º 1 b)). -/
  minutos257 : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 2 (vigor 1900-01-01). Minutes worked in a day as they follow from the
entries the record must contain: start, end and the breaks not counted as working time. -/
def minutosDia202 (r : RegistoDia) : Nat :=
  (r.termo - r.inicio) - soma (r.interrupcoes.map fun p => p.2 - p.1)

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 2 (vigor 1900-01-01). Minutes per week. -/
def minutosSemana202 (dias : List RegistoDia) : Nat := soma (dias.map minutosDia202)

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 2 (vigor 1900-01-01). The record must also show the work done in the situation
of art. 257 n.º 1 b), here its total in minutes. -/
def minutos257Registados202 (dias : List RegistoDia) : Nat := soma (dias.map (·.minutos257))

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 1 (vigor 1900-01-01). The record covers every worker, also those exempt from a
schedule (`isento` changes nothing), in an accessible place and open to immediate consultation. -/
def registo202Ok (_isento existe acessivel consultaImediata : Bool) : Bool := existe && acessivel && consultaImediata

/-- How the record of work done outside the undertaking gets its "visto". -/
inductive Visto202
  | imediatamenteAposRegresso (disponivel : Dia)
  | enviadoVisado (disponivel : Dia)
  | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 3 (vigor 1900-01-01). By either route the undertaking must have the endorsed
record within 15 days of the work.
Source: DL 47344/1966 [anexo] art. 279 d) and e) (vigor 1900-01-01): two weeks, and the end of the
period. -/
def registoExterno202Ok (C : Cal) (prestacao : Dia) : Visto202 → Bool
  | .imediatamenteAposRegresso d | .enviadoVisado d => decide (d ≤ ccEnd C prestacao 15)
  | .nenhum => false

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 4 (vigor 1900-01-01). Last day on which the record, the declaration of
art. 257 and the agreement of art. 226 n.º 3 f) must still be kept: five years from its date. -/
def conservarAte202 (documento : Date) : Date := addMonths documento 60

/-- Source: Lei 7/2009 [anexo] art. 202 n.º 5 (vigor 1900-01-01). Any violation of the article. -/
def grav202 : Grav := .grave

/-! ## Art. 206 — group adaptability -/

/-- Source: Lei 7/2009 [anexo] art. 206 n.º 1 a) e b) (vigor 2023-05-01). If the collective instrument provides for it,
the scheme may be applied to the whole team, section or economic unit of `n` workers while at least 60 % are covered,
as members of the signing union or by choosing the agreement. -/
def grupal206n1 (irctPreve : Bool) (filiados escolheram n : Nat) : Bool :=
  irctPreve && decide (60 * n ≤ 100 * (filiados + escolheram))

/-- Source: Lei 7/2009 [anexo] art. 206 n.ºs 2 e 3 (vigor 2023-05-01). The individual scheme may be applied to all `n`
workers if at least 75 % accepted the proposal, and after entries or departures while the share is not below that. -/
def grupal206n2 (aceitaram n : Nat) : Bool := decide (75 * n ≤ 100 * aceitaram)

/-- A child of the worker: age in completed years, and disability or chronic illness. -/
structure Filho where
  idade : Nat
  deficienciaOuDoencaCronica : Bool
  deriving DecidableEq, Repr

/-- The two group schemes of art. 206. -/
inductive Regime206 | n1 | n2
  deriving DecidableEq, Repr

/-- Facts about one worker relevant to the exceptions of n.º 4. -/
structure Trabalhador206 where
  convencaoContraria : Bool           -- covered by an agreement that provides otherwise
  sindicatoOposPortaria : Bool        -- the union opposed the extension order
  filhos : List Filho
  concordaPorEscrito : Bool
  declaracaoOutroProgenitor : Bool    -- the other parent works and cannot give assistance
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 206 n.º 4 (vigor 2023-05-01). Workers to whom the group scheme does not apply:
a) contrary agreement or, for n.º 1 only, opposition to the extension order; b) child under three, or of any age with a
disability or chronic illness, unless the worker agrees in writing; c) child between three and six, with a declaration
on the other parent. `inclui6` selects the reading in which age six is still inside c). -/
def excetuado206 (inclui6 : Bool) (r : Regime206) (t : Trabalhador206) : Bool :=
  (t.convencaoContraria || (r == .n1 && t.sindicatoOposPortaria)) ||
  (t.filhos.any (fun f => decide (f.idade < 3) || f.deficienciaOuDoencaCronica) && !t.concordaPorEscrito) ||
  (t.filhos.any (fun f => decide (3 ≤ f.idade) && (if inclui6 then decide (f.idade ≤ 6) else decide (f.idade < 6)))
    && t.declaracaoOutroProgenitor)

/-- Source: Lei 7/2009 [anexo] art. 206 n.º 5 (vigor 2023-05-01). Applying a schedule in violation of the article. -/
def grav206 : Grav := .grave

/-- Silence counts as acceptance in art. 205 n.º 4, so if the proposal of n.º 2 is made under that rule the scheme fails
only when more than a quarter of the workers object in writing. -/
theorem art206_so_falha_com_um_quarto_de_oposicoes (n opostos : Nat) (h : opostos ≤ n) :
    grupal206n2 (n - opostos) n = false ↔ n < 4 * opostos := by
  simp only [grupal206n2, decide_eq_false_iff_not]; omega

/-- A group that accepted unanimously can take in newcomers who do not accept up to one third of its original size. -/
theorem art206_novos_trabalhadores (n k : Nat) : grupal206n2 n (n + k) = true ↔ 3 * k ≤ n := by
  simp only [grupal206n2, decide_eq_true_eq]; omega

/-! ## Art. 207 — reference period -/

/-- Cases of art. 207 n.º 2. Alínea e) is an open list ("nomeadamente"): `eOutra` is any other activity that needs
continuity of service or production. -/
inductive Caso207
  | aFamiliar | bDirecaoOuDecisaoAutonoma | cAfastamento | dSegurancaVigilancia
  | eSaudeResidencialPrisao | ePortoAeroporto | eComunicacaoSocorro | eEnergiaAguaResiduos | eIndustriaContinua
  | eInvestigacao | eAgricultura | eTransporteUrbano | eOutra
  | fAcrescimoPrevisivel | gFerroviario | hForcaMaior | iAcidente
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 207 n.ºs 1 e 2 (vigor 2023-05-01). Longest reference period, in months: 12 if set by
a collective instrument; without one, four, or six in the cases of n.º 2. -/
def maxReferencia207 (fixadoPorIRCT : Bool) (caso : Option Caso207) : Nat :=
  if fixadoPorIRCT then 12 else if caso.isSome then 6 else 4

/-- Source: Lei 7/2009 [anexo] art. 207 n.º 3 (vigor 2023-05-01). Whether the period may be changed while running: as the
collective instrument says, or else only for objective circumstances and if the hours worked so far do not exceed those
that would have been worked without adaptability. -/
def alteracao207Ok (irct : Option Bool) (circunstanciasObjetivas : Bool) (horasPrestadas horasSemRegime : Nat) : Bool :=
  match irct with
  | some r => r
  | none => circunstanciasObjetivas && decide (horasPrestadas ≤ horasSemRegime)

/-- Source: Lei 7/2009 [anexo] art. 207 n.º 4 (vigor 2023-05-01). -/
def grav207 : Nat → Option Grav
  | 1 => some .leve
  | 3 => some .grave
  | _ => none

/-- If no week so far was below the normal period `p` and one was above it, the hours condition of n.º 3 fails: the
period can be changed only after the long weeks have been paid back. -/
theorem art207_alteracao_exige_semana_curta (p : Nat) (semanas : List Nat) (circ : Bool)
    (hmin : ∀ w ∈ semanas, p ≤ w) (hlonga : ∃ w ∈ semanas, p < w) :
    alteracao207Ok none circ (soma semanas) (p * semanas.length) = false := by
  have ge : ∀ l : List Nat, (∀ w ∈ l, p ≤ w) → p * l.length ≤ soma l := by
    intro l
    induction l with
    | nil => intro _; simp [soma]
    | cons x xs ih =>
      intro h
      have h1 := h x (by simp)
      have h2 := ih (fun w hw => h w (by simp [hw]))
      simp only [soma, List.foldr_cons, List.length_cons, Nat.mul_add] at *; omega
  have gt : ∀ l : List Nat, (∀ w ∈ l, p ≤ w) → (∃ w ∈ l, p < w) → p * l.length < soma l := by
    intro l
    induction l with
    | nil => intro _ h; simp at h
    | cons x xs ih =>
      intro h hl
      have h1 := h x (by simp)
      have h2 := ge xs (fun w hw => h w (by simp [hw]))
      rcases hl with ⟨w, hw, hlt⟩
      rcases List.mem_cons.mp hw with rfl | hw
      · simp only [soma, List.foldr_cons, List.length_cons, Nat.mul_add] at *; omega
      · have h3 := ih (fun w hw => h w (by simp [hw])) ⟨w, hw, hlt⟩
        simp only [soma, List.foldr_cons, List.length_cons, Nat.mul_add] at *; omega
  have := gt semanas hmin hlonga
  simp only [alteracao207Ok, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega

/-! ## Art. 210 — exceptions to the limits of art. 203 -/

/-- Facts for art. 210. -/
structure Factos210 where
  previstoNoCodigo : Bool               -- another provision of the Code expressly allows it
  irctPermite : Bool
  semFimLucrativo : Bool
  ligadaInteressePublico : Bool         -- "estreitamente ligada ao interesse público"
  limitesIncomportaveis : Bool
  intermitenteOuPresenca : Bool         -- "acentuadamente intermitente ou de simples presença"
  atividadeIndustrial : Bool
  deriving DecidableEq, Repr

/-- The entities of art. 210 n.º 1 a). -/
def Factos210.entidadeA (f : Factos210) : Bool := f.semFimLucrativo || f.ligadaInteressePublico

/-- Source: Lei 7/2009 [anexo] art. 210 n.º 1 (vigor 1900-01-01). Whether the limits of art. 203 may be exceeded. -/
def podeExceder210 (f : Factos210) : Bool :=
  f.previstoNoCodigo ||
    (f.irctPermite && ((f.entidadeA && f.limitesIncomportaveis) || f.intermitenteOuPresenca))

/-- Source: Lei 7/2009 [anexo] art. 210 n.º 2 (vigor 1900-01-01). For an entity of a) engaged in industrial activity the
normal period averages at most 40 hours a week (here in minutes) over the reference period; otherwise no limit here. -/
def media210Ok (f : Factos210) (minutosNoPeriodo semanas : Nat) : Bool :=
  !(f.entidadeA && f.atividadeIndustrial) || decide (minutosNoPeriodo ≤ Law.Trabalho.Tempo.pntWeek * semanas)

/-! ## Art. 217 — change of working schedule -/

/-- A change of schedule. -/
structure Alteracao217 where
  trabalhadoresConsultados : Bool
  /-- Works council or, without one, the union committee or delegates; also `true` when no such body exists. -/
  estruturaConsultada : Bool
  afixacao : Option Dia           -- day it was posted
  inicio : Dia
  duracaoDias : Option Nat        -- `none`: open-ended
  registadaComMencao : Bool       -- entered in the proper book, stating that the body was consulted
  usosNoAno : Nat                 -- uses of the n.º 3 regime this year, this one included
  horarioAcordadoIndividualmente : Bool
  trabalhadorAceita : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 217 n.º 2 (vigor 1900-01-01). Days of posting: seven, or three in a microempresa. -/
def antecedencia217 (micro : Bool) : Nat := if micro then 3 else 7

/-- Source: Lei 7/2009 [anexo] art. 217 n.º 2 (vigor 1900-01-01). Prior consultation and posting on time,
also when an adaptability scheme is in force. -/
def procedimento217 (micro : Bool) (a : Alteracao217) : Bool :=
  a.trabalhadoresConsultados && a.estruturaConsultada && match a.afixacao with
    | some d => decide (d + antecedencia217 micro ≤ a.inicio)
    | none => false

/-- Source: Lei 7/2009 [anexo] art. 217 n.º 3 (vigor 1900-01-01). Exempt from n.º 2: at most one week, registered with the
mention that the representative body was consulted, and at most three uses a year. -/
def excecao217 (a : Alteracao217) : Bool :=
  (match a.duracaoDias with | some d => decide (d ≤ 7) | none => false) &&
    a.registadaComMencao && a.estruturaConsultada && decide (a.usosNoAno ≤ 3)

/-- Source: Lei 7/2009 [anexo] art. 217 n.ºs 2 a 4 (vigor 1900-01-01). A schedule agreed individually cannot be changed
unilaterally, whichever route is used. -/
def alteracao217Ok (micro : Bool) (a : Alteracao217) : Bool :=
  (procedimento217 micro a || excecao217 a) && (!a.horarioAcordadoIndividualmente || a.trabalhadorAceita)

/-- Source: Lei 7/2009 [anexo] art. 217 n.º 5 (vigor 1900-01-01). A change that raises the worker's expenses gives a right
to financial compensation. The article does not state its amount. -/
def compensacao217Devida (despesasAntes despesasDepois : Nat) : Bool := decide (despesasAntes < despesasDepois)

/-- Source: Lei 7/2009 [anexo] art. 217 n.º 6 (vigor 1900-01-01). Any violation of the article. -/
def grav217 : Grav := .grave

/-! ## Art. 221 — organisation of shifts -/

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 1 (vigor 1900-01-01). Shifts with different staff are needed when the period
of operation exceeds the maximum normal period, daily or weekly (minutes). -/
def turnosExigidos221 (funcionamentoDia funcionamentoSemana maxDia maxSemana : Nat) : Bool :=
  decide (maxDia < funcionamentoDia) || decide (maxSemana < funcionamentoSemana)

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 3 (vigor 1900-01-01). No shift may exceed the maximum normal periods. -/
def turno221Ok (turnoDia turnoSemana maxDia maxSemana : Nat) : Bool :=
  decide (turnoDia ≤ maxDia) && decide (turnoSemana ≤ maxSemana)

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 4 (vigor 1900-01-01). A worker changes shift only after the weekly rest day:
one of the days since the last day on the old shift is that rest day. -/
def mudancaTurno221Ok (ultimoDiaTurnoAntigo primeiroDiaTurnoNovo descansoSemanal : Dia) : Bool :=
  decide (ultimoDiaTurnoAntigo < descansoSemanal) && decide (descansoSemanal < primeiroDiaTurnoNovo)

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 5 (vigor 1900-01-01). In continuous operation, or a service that cannot be
interrupted, each worker has at least one rest day in each period of seven days. `d n`: day `n` is a rest day. Reading
with fixed consecutive blocks of seven days. -/
def descanso221Blocos (d : Nat → Bool) : Prop := ∀ k, ∃ i, i < 7 ∧ d (7 * k + i) = true

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 5 (vigor 1900-01-01). Reading with any seven consecutive days. -/
def descanso221Qualquer (d : Nat → Bool) : Prop := ∀ n, ∃ i, i < 7 ∧ d (n + i) = true

/-- Source: Lei 7/2009 [anexo] art. 221 n.º 5 (vigor 1900-01-01). To whom the rest rule applies: shifts in continuous
operation and shifts of workers in services that cannot be interrupted (among others art. 207 n.º 2 d) and e)). Other
shifts are outside n.º 5. `qualquer` selects the reading of "cada período de sete dias". -/
def descanso221Ok (laboracaoContinua servicoIninterrupto qualquer : Bool) (d : Nat → Bool) : Prop :=
  (laboracaoContinua || servicoIninterrupto) = true →
    if qualquer then descanso221Qualquer d else descanso221Blocos d

/-- Source: Lei 7/2009 [anexo] art. 221 n.ºs 6 e 7 (vigor 1900-01-01). Severity by number violated: n.ºs 3, 4, 5 and 6 (a
separate record of the workers of each shift). N.ºs 1 and 2 have none. -/
def grav221 : Nat → Option Grav
  | 3 | 4 | 5 | 6 => some .grave
  | _ => none

theorem art221_qualquer_implica_blocos (d : Nat → Bool) (h : descanso221Qualquer d) : descanso221Blocos d :=
  fun k => h (7 * k)

/-- With fixed blocks, any 13 consecutive days contain a rest day. -/
theorem art221_blocos_13 (d : Nat → Bool) (h : descanso221Blocos d) (n : Nat) : ∃ i, i < 13 ∧ d (n + i) = true := by
  obtain ⟨i, hi, hd⟩ := h ((n + 6) / 7)
  refine ⟨7 * ((n + 6) / 7) + i - n, by omega, ?_⟩
  rw [show n + (7 * ((n + 6) / 7) + i - n) = 7 * ((n + 6) / 7) + i by omega]; exact hd

/-- And 13 is the best bound: resting on the first day of one block and the last of the next gives 12 working days in a
row, against six under the other reading. -/
theorem art221_blocos_12 : ∃ d : Nat → Bool, descanso221Blocos d ∧ ∀ i, i < 12 → d (1 + i) = false := by
  refine ⟨fun n => n % 14 == 0 || n % 14 == 13, fun k => ?_, by decide⟩
  by_cases hk : k % 2 = 0
  · exact ⟨0, by omega, by simp; omega⟩
  · exact ⟨6, by omega, by simp; omega⟩

/-! ## Art. 225 — night workers -/

/-- Source: Lei 7/2009 [anexo] art. 225 n.º 1 (vigor 1900-01-01). Free and confidential health
examinations: one before the assignment to night work and, at every later date, one in the
preceding year. Reading: the year also counts on the day of the assignment, so an older first
examination has to be repeated by then; the text only says "antes". -/
def exames225Ok (colocacao hoje : Date) (exames : List Date) (gratuitosESigilosos : Bool) : Bool :=
  gratuitosESigilosos && exames.any (fun e => decide (e ≤ colocacao)) &&
    exames.any (fun e => decide (e ≤ hoje) && decide (hoje ≤ addMonths e 12))

/-- Source: Lei 7/2009 [anexo] art. 225 n.ºs 2 e 3 (vigor 1900-01-01). Risk assessment, kept on
record: before the activity starts, every six months after that, and before each change in working
conditions (`alteracoes`: date of the change and whether it was preceded by its own assessment).
Reading: the first assessment is at most six months old at the start; the text only says "antes". -/
def riscos225Ok (inicio hoje : Date) (avaliacoes : List Date) (alteracoes : List (Date × Bool)) (registoConservado : Bool) :
    Bool :=
  avaliacoes.any (fun a => decide (a ≤ inicio)) &&
    avaliacoes.any (fun a => decide (a ≤ hoje) && decide (hoje ≤ addMonths a 6)) &&
    alteracoes.all (fun p => decide (hoje < p.1) || p.2) && registoConservado

/-- Source: Lei 7/2009 [anexo] art. 225 n.º 5 (vigor 1900-01-01). A worker with a health problem linked to night work is
moved to day work that he or she is fit to do, whenever possible. -/
def passagemTrabalhoDiurno225 (problemaLigadoAoTrabalhoNocturno haPostoDiurnoApto possivel : Bool) : Bool :=
  problemaLigadoAoTrabalhoNocturno && haPostoDiurnoApto && possivel

/-- Source: Lei 7/2009 [anexo] art. 225 n.º 6 (vigor 1900-01-01). Who is consulted on night work: the safety
representatives or, without them, the worker. -/
def consulta225Ok (haRepresentantes representantesConsultados trabalhadorConsultado : Bool) : Bool :=
  if haRepresentantes then representantesConsultados else trabalhadorConsultado

/-- Source: Lei 7/2009 [anexo] art. 225 n.º 7 (vigor 1900-01-01). Any violation of the article. -/
def grav225 : Grav := .grave

/-! ## Art. 226 — what counts as overtime -/

/-- Why the work was done; the constructors after `comum` follow n.º 3 b) to g). -/
inductive Causa226
  | comum
  | suspensaoActividade (horas : Nat) (seguidasOuInterpoladasPorDescansoOuFeriado acordo : Bool)
  | tolerancia (minutos : Nat) (tarefaComecadaENaoAcabada : Bool)
  | formacao (minutosNoDia : Nat)
  | substituicaoPerdaRetribuicao (condicoes257 : Bool)
  | compensacaoAusencia (iniciativaTrabalhador acordoAusencia acordoCompensacao : Bool)
  | encerramentoFerias (alineaB242 decisaoEmpregador : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 226 n.º 3 b) a g) (vigor 2012-08-01). Work that is not overtime: b) making up for a
suspension of activity of up to 48 hours, by agreement; c) the 15-minute tolerance; d) training of up to two hours a day;
e) work replacing loss of pay under art. 257 n.º 1 b); f) making up for an absence on the worker's initiative, both
agreed by the employer; g) making up for the closure of art. 242 n.º 2 b), by decision of the employer. -/
def excluida226 : Causa226 → Bool
  | .comum => false
  | .suspensaoActividade h seg ac => decide (h ≤ 48) && seg && ac
  | .tolerancia m t => decide (m ≤ 15) && t
  | .formacao m => decide (m ≤ 2 * 60)
  | .substituicaoPerdaRetribuicao c => c
  | .compensacaoAusencia i a c => i && a && c
  | .encerramentoFerias b d => b && d

/-- A piece of work to be classified. -/
structure Prestacao226 where
  foraDoHorario : Bool
  isento : Bool
  /-- The exemption agreement limits work to a daily or weekly period and this work exceeds it. -/
  excedePeriodoAcordado : Bool
  diaNormal : Bool
  causa : Causa226
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 226 n.ºs 1 a 3 (vigor 2012-08-01). Overtime is work outside the schedule. For a worker
exempt from a schedule it is what exceeds the period agreed, and work on a day that is not a normal working day. The
exclusions of n.º 3 b) to g) apply to both. -/
def suplementar226 (p : Prestacao226) : Bool :=
  (if p.isento then p.excedePeriodoAcordado || !p.diaNormal else p.foraDoHorario) && !excluida226 p.causa

/-- Source: Lei 7/2009 [anexo] art. 226 n.º 4 (vigor 2012-08-01). Work making up for an absence (n.º 3 f)) keeps to the
daily limits of art. 228 n.º 1, for a normal daily period `pnd` in minutes. -/
def compensacaoAusencia226Ok (diaDescansoOuFeriado meioDiaDescanso : Bool) (pnd minutos : Nat) : Bool :=
  decide (minutos ≤ Law.Trabalho.Tempo.dailyOTLimit diaDescansoOuFeriado meioDiaDescanso pnd)

/-- Minutes of training outside the schedule that are overtime, if exceeding two hours makes the whole session overtime.
Source: Lei 7/2009 [anexo] art. 226 n.º 3 d) (vigor 2012-08-01). -/
def formacaoSuplTodo (m : Nat) : Nat := if m ≤ 120 then 0 else m

/-- Same, if only the part beyond two hours is overtime. Source: Lei 7/2009 [anexo] art. 226 n.º 3 d) (vigor 2012-08-01). -/
def formacaoSuplExcesso (m : Nat) : Nat := m - 120

/-- The readings differ for every session above two hours, and always by exactly two hours. -/
theorem art226_formacao_leituras (m : Nat) (h : 120 < m) : formacaoSuplTodo m = formacaoSuplExcesso m + 120 := by
  unfold formacaoSuplTodo formacaoSuplExcesso; rw [if_neg (by omega)]; omega

/-! ## Arts. 229 and 230 — compensatory rest for overtime -/

/-- Paid compensatory rest: a number of minutes, or a whole day. -/
inductive Descanso | minutos (n : Nat) | dia
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 229 n.º 3 (vigor 2012-08-01). Overtime that prevents the daily rest gives paid rest
equal to the hours of rest missing: 11 h (art. 214 n.º 1) less the `intervalo` actually had, in minutes. -/
def descansoEmFalta229 (intervalo : Nat) : Nat := Law.Trabalho.Tempo.dailyRest - intervalo

/-- Source: Lei 7/2009 [anexo] art. 229 n.ºs 3 e 4 (vigor 2012-08-01). The rest is taken on one of the three working days
after the work; `C` is the calendar. -/
def gozo229Ok (C : Cal) (trabalho gozo : Dia) : Bool :=
  decide (trabalho < gozo) && C.biz gozo && decide (gozo ≤ addC C.biz trabalho 3)

/-- Source: Lei 7/2009 [anexo] art. 229 n.º 5 (vigor 2012-08-01). The day is the one agreed or, failing agreement, the
one the employer sets. -/
def marcacao229 (acordo : Option Dia) (empregador : Dia) : Dia := acordo.getD empregador

/-- Source: Lei 7/2009 [anexo] art. 229 n.º 7 (vigor 2012-08-01). -/
def grav229 : Nat → Option Grav
  | 3 | 4 => some .mg
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 230 n.º 1 (vigor 2012-08-01). Work on the mandatory weekly rest day falls under the
special rule if it does not exceed two hours and is due to the unforeseen absence of the worker who was to take over the
post in the next shift. -/
def especial230 (minutos : Nat) (faltaImprevistaTurnoSeguinte : Bool) : Bool :=
  decide (minutos ≤ 120) && faltaImprevistaTurnoSeguinte

/-- How the "horas de descanso em falta" of art. 229 n.º 3 are measured when art. 230 n.º 1 refers to it. -/
inductive Leitura230
  | descansoDiario     -- the daily rest missing, as n.º 3 says for its own case
  | descansoSemanal    -- the weekly rest missing, that is, the time worked on the rest day
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 229 n.º 4 (vigor 2012-08-01); art. 230 n.º 1 (vigor 2012-08-01). Rest owed for
working `minutos` on the mandatory weekly rest day: one day or, in the special case, the rest of art. 229 n.º 3 under
reading `l`. `intervalo`: minutes of rest actually had before the next period of work. -/
def descansoDiaObrigatorio (l : Leitura230) (minutos intervalo : Nat) (faltaImprevistaTurnoSeguinte : Bool) :
    Descanso :=
  if especial230 minutos faltaImprevistaTurnoSeguinte then
    match l with
    | .descansoDiario => .minutos (descansoEmFalta229 intervalo)
    | .descansoSemanal => .minutos minutos
  else .dia

/-- Source: Lei 7/2009 [anexo] art. 230 n.º 5 (vigor 2012-08-01). Not granting the rest of n.º 1 is serious, while the
same failure under art. 229 is very serious. -/
def grav230 : Nat → Option Grav
  | 1 => some .grave
  | _ => none

/-- The two readings of the reference. The worker stays `m ≤ 120` minutes into the 24-hour weekly rest day to cover the
next shift and goes back to work `resto` minutes after that day ends. Measured by the daily rest of art. 214 nothing is
missing and the rest owed is zero; measured by the weekly rest it is the time worked. -/
theorem art230_leituras (m resto : Nat) (h : m ≤ 120) :
    descansoDiaObrigatorio .descansoDiario m (24 * 60 - m + resto) true = .minutos 0 ∧
    descansoDiaObrigatorio .descansoSemanal m (24 * 60 - m + resto) true = .minutos m := by
  have h0 : descansoEmFalta229 (24 * 60 - m + resto) = 0 := by
    simp only [descansoEmFalta229, Law.Trabalho.Tempo.dailyRest]; omega
  simp [descansoDiaObrigatorio, especial230, h, h0]

/-! ## Art. 240 — year in which leave is taken -/

/-- How the leave that fell due on 1 January of one year is spread, in working days. -/
structure Gozo240 where
  periodo : Nat                 -- the whole period due
  noAno : Nat                   -- taken in the year it fell due
  ateAbril : Nat                -- taken in the next year until 30 April
  depoisAbril : Nat             -- taken later in the next year
  acordo : Bool                 -- agreement between employer and worker
  familiarNoEstrangeiro : Bool  -- the worker wants to take it with a relative living abroad
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 240 n.ºs 1 a 3 (vigor 1900-01-01). Leave is taken in the year it falls due. It may be
taken until 30 April of the next year by agreement or to be with a relative living abroad; and by agreement half of it
may be added to the next year's leave. -/
def gozo240Ok (g : Gozo240) : Bool :=
  decide (g.noAno + g.ateAbril + g.depoisAbril = g.periodo) &&
    (g.ateAbril == 0 || g.acordo || g.familiarNoEstrangeiro) &&
    (g.depoisAbril == 0 || (g.acordo && decide (2 * g.depoisAbril ≤ g.periodo)))

/-- Source: Lei 7/2009 [anexo] art. 240 n.º 4 (vigor 1900-01-01). Any violation of the article. -/
def grav240 : Grav := .grave

/-- Whatever is agreed, at least half of the leave has been taken by 30 April of the next year: 11 days of the minimum 22. -/
theorem art240_metade_ate_abril (g : Gozo240) (h : gozo240Ok g = true) : g.periodo ≤ 2 * (g.noAno + g.ateAbril) := by
  simp only [gozo240Ok, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq] at h; omega

/-! ## Art. 245 — leave when the contract ends -/

/-- The end of a contract, for art. 245. Days of leave are working days. -/
structure Cessacao245 where
  admissao : Date
  cessacao : Date
  duracaoDias : Nat        -- length of the contract in days
  servicoNoAno : Nat       -- days of service in the year of termination
  gozadas : Nat            -- days of leave enjoyed under the contract
  vencidasNaoGozadas : Nat
  deriving DecidableEq, Repr

/-- "Cuja duração não seja superior a 12 meses": it ends before the anniversary of the admission. -/
def ate12Meses (c : Cessacao245) : Bool := decide (c.cessacao.key < c.admissao.key + 10000)

/-- Source: Lei 7/2009 [anexo] art. 245 n.º 3 (vigor 1900-01-01). The ceiling applies if the contract ends in the calendar
year after the admission or lasted no more than 12 months. -/
def limite245Aplica (c : Cessacao245) : Bool := c.cessacao.y == c.admissao.y + 1 || ate12Meses c

/-- Source: Lei 7/2009 [anexo] art. 245 n.ºs 1 e 3 (vigor 1900-01-01). Days of leave to be paid at termination, in units of
1/`B` day, with `P` days of annual leave and a year of `B` days: those due and not enjoyed plus the part proportional
to the service in the year. Under n.º 3 all the leave of the contract, enjoyed days included, stays within the part of
`P` proportional to the length of the contract. -/
def dias245 (P B : Nat) (c : Cessacao245) : Nat :=
  let base := c.vencidasNaoGozadas * B + P * c.servicoNoAno
  if limite245Aplica c then min base (P * c.duracaoDias - c.gozadas * B) else base

/-- Source: Lei 7/2009 [anexo] art. 245 n.º 1 (vigor 1900-01-01). Amount owed, in units of 1/`B` cent: leave pay `r` and
leave subsidy `s` for each working day of leave. -/
def valor245 (P B r s : Nat) (c : Cessacao245) : Nat := dias245 P B c * (r + s)

/-- Source: Lei 7/2009 [anexo] art. 245 n.º 2 (vigor 1900-01-01). The leave due and not enjoyed (`periodoFerias` days) counts
towards seniority. -/
def antiguidade245 (antiguidadeDias periodoFerias : Nat) : Nat := antiguidadeDias + periodoFerias

/-- Source: Lei 7/2009 [anexo] art. 245 n.º 4 (vigor 1900-01-01). Contract ended after a prolonged impediment: pay and
subsidy for the service in the year the suspension began, in units of 1/`B` cent. -/
def valorImpedimento245 (P r s servicoAnoSuspensao : Nat) : Nat := P * servicoAnoSuspensao * (r + s)

/-- Source: Lei 7/2009 [anexo] art. 245 n.º 5 (vigor 1900-01-01). Only n.º 1 has a coima. -/
def grav245 : Nat → Option Grav
  | 1 => some .grave
  | _ => none

/-- The two alternatives of n.º 3 together mean one thing: the contract ended no later than 31 December of the year after
the admission. -/
theorem art245_limite_iff (c : Cessacao245) (ha : c.admissao.valid = true) (hc : c.cessacao.valid = true)
    (h : c.admissao.y ≤ c.cessacao.y) : limite245Aplica c = true ↔ c.cessacao.y ≤ c.admissao.y + 1 := by
  have dl : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have h1 := dl c.admissao.y c.admissao.m
  have h2 := dl c.cessacao.y c.cessacao.m
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at ha hc
  simp only [limite245Aplica, ate12Meses, Date.key, Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq]
  omega

/-- The step at that date. Admission on 31 December 2024, with the 22 days of 2025 enjoyed: a contract ending on 31
December 2025 pays 22/365 of a day of leave; ending one day later, 22 days more. -/
theorem art245_degrau :
    dias245 22 365 ⟨⟨2024, 12, 31⟩, ⟨2025, 12, 31⟩, 366, 365, 22, 0⟩ = 22 ∧
    dias245 22 365 ⟨⟨2024, 12, 31⟩, ⟨2026, 1, 1⟩, 367, 1, 22, 22⟩ = 22 * 365 + 22 := by decide

/-! ## Art. 246 — violation of the right to leave -/

/-- Source: Lei 7/2009 [anexo] art. 246 n.º 1 (vigor 1900-01-01). If the employer culpably prevents the leave, the worker is
owed three times the pay of the missing period, which must still be taken by 30 April of the next calendar year.
`retribuicao`: pay for the missing period; `ano`: the year in which it should have been taken. -/
def violacaoFerias246 (obstouCulposamente : Bool) (retribuicao : Nat) (ano : Nat) : Option (Nat × Date) :=
  if obstouCulposamente then some (3 * retribuicao, ⟨ano + 1, 4, 30⟩) else none

/-- Source: Lei 7/2009 [anexo] art. 246 n.º 2 (vigor 1900-01-01). -/
def grav246 : Grav := .grave

/-! ## Art. 252-B — absence for pain caused by endometriosis or adenomyosis -/

/-- Source: Lei 7/2009 [anexo] art. 252-B n.ºs 1 e 2 (vigor 2025-04-26). Justified absence in one month of work, given as
blocks of consecutive days: at most one block, of up to three days. It needs severe and disabling pain in the menstrual
period and a prescription attesting it, delivered once and not renewed each month. -/
def falta252B (dorIncapacitanteMenstrual prescricaoEntregue : Bool) (blocos : List Nat) : Bool :=
  dorIncapacitanteMenstrual && prescricaoEntregue && decide (blocos.length ≤ 1) && blocos.all (fun b => decide (b ≤ 3))

/-- Looser reading: up to three days in the month, consecutive or not.
Source: Lei 7/2009 [anexo] art. 252-B n.º 1 (vigor 2025-04-26). -/
def art252B_total (dorIncapacitanteMenstrual prescricaoEntregue : Bool) (blocos : List Nat) : Bool :=
  dorIncapacitanteMenstrual && prescricaoEntregue && decide (soma blocos ≤ 3)

/-- Source: Lei 7/2009 [anexo] art. 252-B n.º 1 (vigor 2025-04-26). Pay lost for `dias` covered days at daily pay `r`:
none. No other right is lost either. -/
def retribuicaoPerdida252B (coberta : Bool) (r dias : Nat) : Nat := if coberta then 0 else r * dias

/-- Both readings allow a block of three days; they differ when the days are split, as in one day and then another. -/
theorem art252B_leituras (blocos : List Nat) (h : falta252B true true blocos = true) :
    art252B_total true true blocos = true ∧
    falta252B true true [1, 1] = false ∧ art252B_total true true [1, 1] = true := by
  refine ⟨?_, by decide, by decide⟩
  match blocos, h with
  | [], _ => rfl
  | [b], h => simpa [falta252B, art252B_total, soma] using h
  | _ :: _ :: _, h => simp [falta252B] at h

/-! ## Art. 254 — proof of the reason for an absence -/

/-- Means of proving illness (art. 254 n.º 2). -/
inductive ProvaDoenca
  | estabelecimentoHospitalar
  | centroDeSaude
  | servicoDigital (diasConsecutivos usosAnterioresNoAno : Nat) (compromissoDeHonra : Bool)
  | atestadoMedico
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 254 n.ºs 2 e 5 (vigor 1900-01-01). Accepted proof of illness. The declaration of the
digital services is a self-declaration on honour, only for an illness of up to three consecutive days and at most twice
a year. -/
def provaDoenca254Ok : ProvaDoenca → Bool
  | .estabelecimentoHospitalar | .centroDeSaude | .atestadoMedico => true
  | .servicoDigital d u h => decide (d ≤ 3) && decide (u < 2) && h
  | .outra => false

/-- Source: Lei 7/2009 [anexo] art. 254 n.º 1 (vigor 1900-01-01). The employer may demand proof in the 15 days after the
notice of absence.
Source: DL 47344/1966 [anexo] art. 279 d) and e) (vigor 1900-01-01): two weeks, and the end of the
period. -/
def exigencia254Ok (C : Cal) (comunicacao exigencia : Dia) : Bool :=
  decide (comunicacao ≤ exigencia) && decide (exigencia ≤ ccEnd C comunicacao 15)

/-- What happened after the absence was notified. -/
structure Ausencia254 where
  comunicacao : Dia
  exigencia : Option Dia             -- day the employer asked for proof
  /-- `none`: not given within a reasonable time. `some p`: given in time; `p` is the kind of proof if the reason is
  illness, `none` for other reasons (proof then taken as sufficient). -/
  prova : Option (Option ProvaDoenca)
  oposVerificacao : Bool             -- opposed the check by a doctor (n.º 3)
  motivoAtendivel : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 254 n.ºs 1, 2 e 6 (vigor 1900-01-01). The absence is treated as unjustified if proof
demanded in time is not given or, for illness, is not of an accepted kind, or if the worker opposes the medical check
without an acceptable reason. -/
def injustificada254 (C : Cal) (a : Ausencia254) : Bool :=
  ((match a.exigencia with | some e => exigencia254Ok C a.comunicacao e | none => false) &&
    match a.prova with
    | none => true
    | some none => false
    | some (some p) => !provaDoenca254Ok p) ||
  (a.oposVerificacao && !a.motivoAtendivel)

/-- Source: Lei 7/2009 [anexo] art. 254 n.º 4 (vigor 1900-01-01). A medical declaration handed to the employer with
fraudulent intent is a false declaration for the purposes of just cause for dismissal. -/
def falsaDeclaracao254 (declaracaoMedicaEntregue intuitoFraudulento : Bool) : Bool :=
  declaracaoMedicaEntregue && intuitoFraudulento

/-- A demand made after the 15 days has no effect: missing proof does not make the absence unjustified. -/
theorem art254_exigencia_tardia (C : Cal) (a : Ausencia254) (e : Dia) (he : a.exigencia = some e)
    (h : ccEnd C a.comunicacao 15 < e) (hv : a.oposVerificacao = false) :
    injustificada254 C a = false := by
  have h0 : exigencia254Ok C a.comunicacao e = false := by
    simp only [exigencia254Ok, Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  simp [injustificada254, he, h0, hv]

/-! ## Art. 261 — kinds of pay -/

inductive Modalidade261 | certa | variavel | mista
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 261 n.ºs 1 e 2 (vigor 1900-01-01). Pay calculated by working time is fixed; pay with a
fixed and a variable part is mixed. `none`: no pay at all. -/
def modalidade261 (parteEmFuncaoDoTempo outraParte : Bool) : Option Modalidade261 :=
  match parteEmFuncaoDoTempo, outraParte with
  | true, true => some .mista
  | true, false => some .certa
  | false, true => some .variavel
  | false, false => none

/-- How the variable pay is determined: an exact average as (total, months), or an amount set otherwise. -/
inductive Variavel261
  | criterioProprio (valor : Nat)
  | media (total meses : Nat)
  | irct (valor : Nat)
  | arbitrioDoJulgador
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 261 n.ºs 3 e 4 (vigor 1900-01-01). Variable pay: its own criterion if applicable;
otherwise the monthly average of the last 12 months, or of the whole contract if shorter; if that is not practicable,
the collective instrument or, without one, the prudent judgment of the court. `prestacoes`: monthly amounts, most recent
first. -/
def variavel261 (criterio : Option Nat) (prestacoes : List Nat) (mediaPraticavel : Bool) (irct : Option Nat) :
    Variavel261 :=
  match criterio with
  | some v => .criterioProprio v
  | none =>
    if mediaPraticavel && !prestacoes.isEmpty then .media (soma (prestacoes.take 12)) (min 12 prestacoes.length)
    else match irct with
      | some v => .irct v
      | none => .arbitrioDoJulgador

end Law.Acts.Lei_7_2009.P003
