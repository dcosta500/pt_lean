import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento 1128/2024 (BragaHabit, Braga): RADA, RADE and Regime de Residência Partilhada (arts. 52 to 96)

## Articles formalized
* RADA (arrendamento): 52 (access, other public support, duty to report), 53 (impediments), 55 (allocation:
  budget, order of entry, RMC and asset ceilings), 58 (subsidy formula and its two caps), 59 and 60
  (duration, renewal, 10 % yearly reduction, extraordinary automatic renewal), 64 (suspension and cessation).
* RADE (empréstimo): 66 (when the support is temporary), 67, 68 (impediments a) to h)), 70, 73, 74, 75, 79.
  Arts. 67, 70, 73, 74, 75 and 79 repeat the RADA articles; they are defined as the same functions with a
  citation of their own.
* Residência Partilhada: 81, 82, 85 (15 days to accept), 87 (two years, yearly renewal, 90 days' notice),
  90 (visits, d) and e)), 96 (mobility at BragaHabit's initiative).

## Modelling choices and readings
* Money is `Cents`. IAS, the renda-padrão (art. 56, set yearly by BragaHabit), the "renda máxima" and the
  household income RMC are inputs. Rules in other articles of the Regulamento that these articles invoke
  (Chapter II criteria, art. 6 impediments, art. 12 ranking, art. 18, art. 51 n.º 4, art. 63) are `Bool`
  or `Nat` inputs.
* Art. 58 n.º 3: with A = 0,5 IAS, C = 4 IAS the formula is `W - (B-A)(W-Z)/(C-A)`; the code writes it as
  `(7·IAS·W - (2·RMC - IAS)(W - Z)) / (7·IAS)`, the same rational number, rounded down to the cent
  (the text does not say how to round). `W` is half of the annual "renda máxima anual" and `Z` a tenth of
  the "renda máxima", exactly as written; the text does not say whether the two are in the same unit.
* Art. 58 n.º 2 and n.º 4 are applied as caps on the formula (`subsidioLimitado`).
* Art. 52 n.º 6: the difference is not clamped at zero (the text says nothing about it).
* Art. 59 n.º 3: "reduzidos em cada ano em 10 % em relação ao subsídio que lhe corresponderia no ano
  anterior" is read as compounding (each renewal is 90 % of the previous year's amount, `reducao`); the
  other reading, 10 % of the first amount per renewal, is `reducaoLinear`.
* Art. 59 n.º 4: a technical opinion of exceptional fragility lifts the reduction; the council decides only
  whether the higher amount proposed is granted. If it rejects, the unreduced amount is kept (literal reading
  of "não se aplicará a processos que sejam instruídos com o parecer").
* Art. 64: days are counted with the CPA rules (`Law.Prazos.cpaEnd`) where the Regulamento says "dias" or
  "dias úteis". Suspension lasts through the day two months after it starts; delay longer than that
  ceases the support.
* Art. 68 n.º 2: read as lifting only the ground of al. e) (support ended for breach) for a person whose
  support was ended by BragaHabit to change regime (`Leitura68n2.soAlineaE`); the literal text lifts the whole
  "impedimento previsto no ponto anterior" (`Leitura68n2.todo`); see `leituras_68_n2_diferem`.
  Windows "nos dois / cinco anos anteriores" are measured from the event to the candidatura.
  Art. 53 n.º 4 is applied only to the cessation limb of n.º 3.
* Art. 70 n.º 4 and art. 79 n.º 3 say "RADA" in the RADE chapter; they are read as RADE.
* Judgments ("situações excecionais", "justificação séria", "parecer", "razões de gestão") are `Bool`s.

## Findings
None. Observations: `art60_nao_alarga_art59` (10 years of art. 60 equals one period plus nine renewals of
art. 59); `reducao_composta_vs_linear`; `art81_sem_idade_minima` (art. 81 has no age of 18, unlike 52 and 67);
`degrau_aos_4_IAS` (the support falls from `Z` to nothing at 4 IAS).

## Left out
* Art. 80 (object of the shared residences; triage), art. 90 a) to c) (rights of use, no number),
  art. 52 n.º 1 and 3 beyond the Boolean they feed, art. 55 n.º 1 to 3 beyond "verba disponível".
-/

namespace Law.Acts.Regulamento_1128_2024.P002
open Law Law.Prazos

/-! ## Shared helpers -/

/-- An event on or before `ref`, and `ref` no later than `meses` months after the event. -/
def dentroDeMeses (ev ref : Date) (meses : Nat) : Bool :=
  decide (ev.key ≤ ref.key) && decide (ref.key ≤ (addMonths ev meses).key)

/-- At least 18 full years at `hoje`. -/
def idadeMinima18 (nascimento hoje : Date) : Bool := decide ((addMonths nascimento 216).key ≤ hoje.key)

/-- Resident for more than three years: the third anniversary of the start is before `hoje`. -/
def maisDeTresAnos (desde hoje : Date) : Bool := decide ((addMonths desde 36).key < hoje.key)

/-- Last day of a period of `n` days (CPA counting, national calendar) starting after `s`. -/
def fimDePrazo (s : Date) (n : Nat) : Nat := cpaEnd pt false s.toDays n

/-- Last day to give notice, counting `n` days back from `termo`: the notice is in time iff it is
given at least `n` days before the end. -/
def comAntecedenciaDias (aviso termo : Date) (n : Nat) : Bool := decide (aviso.toDays + n ≤ termo.toDays)

/-! ## Access -/

/-- The facts about the candidate used by arts. 52 n.º 2, 67 n.º 2. -/
structure Candidato where
  recenseadoEmBraga : Bool
  residenteDesde : Date
  nascimento : Date

/-- Common core of art. 52 n.ºs 1 to 3 and art. 67 n.ºs 1 to 3: the criteria of Chapter II and art. 18 (inputs),
registered in Braga, resident for more than three years, aged 18 or more. -/
def acessoApoio (criteriosCapII art18 : Bool) (c : Candidato) (candidatura : Date) : Bool :=
  criteriosCapII && art18 && c.recenseadoEmBraga && maisDeTresAnos c.residenteDesde candidatura
    && idadeMinima18 c.nascimento candidatura

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 2 (vigor 1900-01-01). RADA access: Chapter II criteria,
art. 18, registered in Braga, resident more than three years, aged 18 or more. -/
def acessoRADA (criteriosCapII art18 : Bool) (c : Candidato) (candidatura : Date) : Bool :=
  acessoApoio criteriosCapII art18 c candidatura

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 2 (vigor 1900-01-01). RADE access: same conditions as RADA. -/
def acessoRADE (criteriosCapII art18 : Bool) (c : Candidato) (candidatura : Date) : Bool :=
  acessoApoio criteriosCapII art18 c candidatura

/-- Duty to report other public housing support: at the application, or within 10 working days of
learning of it. -/
def comunicacaoOutroApoioTempestiva (naCandidatura : Bool) (conhecimento comunicacao : Date) : Bool :=
  naCandidatura || decide (comunicacao.toDays ≤ fimDePrazo conhecimento 10)

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 5 (vigor 1900-01-01). Late or missing report of other
support: the household suffers the consequences of art. 63 (input). -/
def consequenciasArt63RADA (naCandidatura : Bool) (conhecimento comunicacao : Date) : Bool :=
  !comunicacaoOutroApoioTempestiva naCandidatura conhecimento comunicacao

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 5 (vigor 1900-01-01). RADE: same duty; consequences of art. 77. -/
def consequenciasArt77RADE (naCandidatura : Bool) (conhecimento comunicacao : Date) : Bool :=
  !comunicacaoOutroApoioTempestiva naCandidatura conhecimento comunicacao

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 4 e 6 (vigor 1900-01-01). With other public housing
support, the RADA subsidy is the formula amount minus the other support. -/
def subsidioComOutroApoioRADA (valorFormula outroApoio : Cents) : Cents := valorFormula - outroApoio

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 4 e 6 (vigor 1900-01-01). Same for RADE (formula of art. 58). -/
def subsidioComOutroApoioRADE (valorFormula outroApoio : Cents) : Cents := valorFormula - outroApoio

/-! ## Impediments, RADA (art. 53) -/

/-- Kind of line of kinship or affinity. -/
inductive Linha | reta | colateral
  deriving DecidableEq, Repr

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Relative or in-law of the landlord in
the direct line, or up to the 3rd degree of the collateral line, is impeded (same test for kin and affines). -/
def parenteDoSenhorioImpedido (l : Linha) (grau : Nat) : Bool :=
  match l with
  | .reta => true
  | .colateral => decide (grau ≤ 3)

/-- The landlord's declaration is compulsory for the check (n.º 2). The text states no consequence of its
absence, so it is a separate fact and does not enter `impedidoRADA`. -/
def declaracaoSenhorioEmFalta (apresentada : Bool) : Bool := !apresentada

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 3 e 4 (vigor 1900-01-01). Impeded if, in the five years before
the application, support from BragaHabit or the Câmara ended for non-compliance (unless BragaHabit ended it
only to change regime) or a support was refused. -/
def impedidoPorApoioAnteriorRADA (pedido : Date) (cessouPorIncumprimento : Option Date)
    (cessouPorMudancaDeRegime : Bool) (recusouApoio : Option Date) : Bool :=
  (match cessouPorIncumprimento with
    | some d => dentroDeMeses d pedido 60 && !cessouPorMudancaDeRegime
    | none => false) ||
  (match recusouApoio with
    | some d => dentroDeMeses d pedido 60
    | none => false)

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 1 (vigor 1900-01-01). RADA impediment: any art. 6 impediment
(input, "com as necessárias adaptações"), the kinship with the landlord, or earlier support (n.º 3). -/
def impedidoRADA (impedidoArt6 : Bool) (parentescoSenhorio : Option (Linha × Nat))
    (impedidoApoioAnterior : Bool) : Bool :=
  impedidoArt6 ||
  (match parentescoSenhorio with
    | some (l, g) => parenteDoSenhorioImpedido l g
    | none => false) ||
  impedidoApoioAnterior

/-! ## Allocation (arts. 55 and 70) -/

/-- Ceiling on RMC: above four IAS there is no support. -/
def semApoioPorRMC (rmc ias : Cents) : Bool := decide (rmc > 4 * ias)

/-- Movable assets above 60 IAS: automatic rejection. -/
def indeferimentoAutomaticoPatrimonio (patrimonioMobiliario ias : Cents) : Bool :=
  decide (patrimonioMobiliario > 60 * ias)

/-- An application and its place in the ranking of art. 12 n.ºs 2 and 3 (Annex II); `posicao` 1 is the best. -/
structure Pedido where
  entrada : Date
  posicao : Nat

/-- `a` is served before `b`: earlier date of entry; on the same date, better ranking. -/
def precede (a b : Pedido) : Bool :=
  decide (a.entrada.key < b.entrada.key) ||
  (decide (a.entrada.key = b.entrada.key) && decide (a.posicao < b.posicao))

/-- Common core of art. 55 n.ºs 3, 4, 6, 7 and art. 70 n.ºs 3, 4, 6, 7: the support may be granted to an
eligible household within the RMC and asset ceilings, and only if funds are available (their absence is a
sufficient ground for refusal). -/
def podeSerAtribuido (elegivel verbaDisponivel : Bool) (rmc patrimonioMobiliario ias : Cents) : Bool :=
  elegivel && !semApoioPorRMC rmc ias && !indeferimentoAutomaticoPatrimonio patrimonioMobiliario ias
    && verbaDisponivel

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 3, 6 e 7 (vigor 1900-01-01). RADA: ceilings of 4 IAS (RMC) and 60 IAS
(movable assets), and the budget as a ground of refusal. -/
def podeSerAtribuidoRADA (elegivel verbaDisponivel : Bool) (rmc patrimonioMobiliario ias : Cents) : Bool :=
  podeSerAtribuido elegivel verbaDisponivel rmc patrimonioMobiliario ias

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 4 e 5 (vigor 1900-01-01). RADA order: date of entry, then the
ranking of art. 12. -/
def precedeRADA (a b : Pedido) : Bool := precede a b

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 3, 6 e 7 (vigor 1900-01-01). RADE: same ceilings and budget rule. -/
def podeSerAtribuidoRADE (elegivel verbaDisponivel : Bool) (rmc patrimonioMobiliario ias : Cents) : Bool :=
  podeSerAtribuido elegivel verbaDisponivel rmc patrimonioMobiliario ias

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 4 e 5 (vigor 1900-01-01). RADE order (the text says RADA in n.º 4). -/
def precedeRADE (a b : Pedido) : Bool := precede a b

/-! ## Subsidy formula (arts. 58 and 73) -/

/-- W: 50 % of the "renda máxima anual". -/
def pesoW (rendaMaximaAnual : Cents) : Cents := rendaMaximaAnual / 2

/-- Z: 10 % of the "renda máxima". -/
def pesoZ (rendaMaxima : Cents) : Cents := rendaMaxima / 10

/-- The formula `W - [(A-B) x (W-Z)/(A-C)]` with A = 0,5 IAS, B = RMC, C = 4 IAS, rewritten over the common
denominator `7 IAS` (see the header); floor division. -/
def formulaSubsidio (ias rmc W Z : Cents) : Cents :=
  (W * (7 * ias) - (2 * rmc - ias) * (W - Z)) / (7 * ias)

/-- Source: Regulamento 1128/2024 [decreto] art. 58 n.º 3 (vigor 1900-01-01). The subsidy formula of RADA. -/
def subsidioFormulaRADA (ias rmc W Z : Cents) : Cents := formulaSubsidio ias rmc W Z

/-- Caps of art. 58 n.º 2 (at most 50 % of the renda-padrão) and n.º 4 (the tenant pays at least 50 % of the
rent, or of the instalment, actually paid). -/
def subsidioLimitado (ias rmc W Z rendaPadrao valorPago : Cents) : Cents :=
  min (min (formulaSubsidio ias rmc W Z) (rendaPadrao / 2)) (valorPago / 2)

/-- Source: Regulamento 1128/2024 [decreto] art. 58 n.º 2 e 4 (vigor 1900-01-01). RADA subsidy: the formula capped at 50 % of
the renda-padrão and at 50 % of the rent paid; nothing above 4 IAS of RMC (art. 55 n.º 6). -/
def subsidioRADA (ias rmc W Z rendaPadrao rendaPaga : Cents) : Cents :=
  if semApoioPorRMC rmc ias then 0 else subsidioLimitado ias rmc W Z rendaPadrao rendaPaga

/-- Source: Regulamento 1128/2024 [decreto] art. 73 n.º 1 a 4 (vigor 1900-01-01). RADE subsidy: the formula of art. 58, at most
50 % of the renda-padrão, and the part of the loan instalment not covered is at least 50 % of the instalment paid. -/
def subsidioRADE (ias rmc W Z rendaPadrao prestacaoPaga : Cents) : Cents :=
  if semApoioPorRMC rmc ias then 0 else subsidioLimitado ias rmc W Z rendaPadrao prestacaoPaga

/-- Source: Regulamento 1128/2024 [decreto] art. 73 n.º 5 (vigor 1900-01-01). The RADE amount is to be revised at any time
when it would leave the borrower paying less than half of the instalment. -/
def revisaoNecessariaRADE (subsidio prestacaoPaga : Cents) : Bool :=
  decide (2 * subsidio > prestacaoPaga)

/-! ## Duration and renewal (arts. 59, 60, 74, 75) -/

/-- Months of one period of support. -/
def mesesPorPeriodo : Nat := 12

/-- Maximum number of renewals. -/
def maxRenovacoes : Nat := 9

/-- Common core of art. 59 n.º 1 and 2: a renewal may be granted if fewer than nine were granted, and the
request is made at least 30 days before the end of the current period. -/
def renovacaoAdmissivel (jaConcedidas : Nat) (termo pedido : Date) : Bool :=
  decide (jaConcedidas < maxRenovacoes) && comAntecedenciaDias pedido termo 30

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 1 e 2 (vigor 1900-01-01). RADA: 12-month periods, at most nine
renewals, request 30 days before the end. -/
def renovacaoAdmissivelRADA (jaConcedidas : Nat) (termo pedido : Date) : Bool :=
  renovacaoAdmissivel jaConcedidas termo pedido

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 1 e 2 (vigor 1900-01-01). RADE: same. -/
def renovacaoAdmissivelRADE (jaConcedidas : Nat) (termo pedido : Date) : Bool :=
  renovacaoAdmissivel jaConcedidas termo pedido

/-- Amount after `k` renewals: 10 % lower each year than the year before (compounding reading). -/
def reducao (base : Cents) : Nat → Cents
  | 0 => base
  | k + 1 => reducao base k * 90 / 100

/-- The other reading: 10 % of the first amount is taken off at each renewal. -/
def reducaoLinear (base : Cents) (k : Nat) : Cents := base * (10 - (k : Int)) / 10

/-- Common core of art. 59 n.ºs 3 and 4: after `k` renewals, the reduced amount; but processes with the
technical opinion of exceptional fragility are not reduced, and get the higher amount proposed (at most 50 %
of the renda-padrão) if the council accepts. -/
def subsidioNaRenovacao (base : Cents) (k : Nat) (parecerExcecional aceite : Bool)
    (proposto rendaPadrao : Cents) : Cents :=
  if parecerExcecional then (if aceite then min proposto (rendaPadrao / 2) else base)
  else reducao base k

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 3 e 4 (vigor 1900-01-01). RADA amount at the `k`-th renewal. -/
def subsidioNaRenovacaoRADA (base : Cents) (k : Nat) (parecerExcecional aceite : Bool)
    (proposto rendaPadrao : Cents) : Cents :=
  subsidioNaRenovacao base k parecerExcecional aceite proposto rendaPadrao

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 3 e 4 (vigor 1900-01-01). RADE amount at the `k`-th renewal. -/
def subsidioNaRenovacaoRADE (base : Cents) (k : Nat) (parecerExcecional aceite : Bool)
    (proposto rendaPadrao : Cents) : Cents :=
  subsidioNaRenovacao base k parecerExcecional aceite proposto rendaPadrao

/-- Total months of support under art. 59 n.º 1: the first period plus nine renewals. -/
def mesesMaximos : Nat := mesesPorPeriodo * (1 + maxRenovacoes)

/-- Common core of arts. 60 and 75: households of art. 51 n.º 4 (input) are renewed automatically while
the renewed period ends no later than 10 years after the first request, with no reduction. -/
def renovacaoAutomatica (art51n4 : Bool) (primeiroPedido fimDoNovoPeriodo : Date) : Bool :=
  art51n4 && decide (fimDoNovoPeriodo.key ≤ (addMonths primeiroPedido 120).key)

/-- Source: Regulamento 1128/2024 [decreto] art. 60 (vigor 1900-01-01). RADA: extraordinary automatic renewal up to 10 years. -/
def renovacaoAutomaticaRADA (art51n4 : Bool) (primeiroPedido fimDoNovoPeriodo : Date) : Bool :=
  renovacaoAutomatica art51n4 primeiroPedido fimDoNovoPeriodo

/-- Source: Regulamento 1128/2024 [decreto] art. 75 (vigor 1900-01-01). RADE: same. -/
def renovacaoAutomaticaRADE (art51n4 : Bool) (primeiroPedido fimDoNovoPeriodo : Date) : Bool :=
  renovacaoAutomatica art51n4 primeiroPedido fimDoNovoPeriodo

/-! ## Suspension and cessation (arts. 64 and 79) -/

/-- State of the support. -/
inductive EstadoApoio | ativo | suspenso | cessado
  deriving DecidableEq, Repr

/-- First day of the suspension: the day after the last day to hand in the proof. -/
def inicioSuspensao (ultimoDiaDoPrazo : Date) : Date := Date.addDays ultimoDiaDoPrazo 1

/-- Last day of the maximum suspension: two months from its start. -/
def fimSuspensao (ultimoDiaDoPrazo : Date) : Date := addMonths (inicioSuspensao ultimoDiaDoPrazo) 2

/-- State on day `hoje` when the proof was (or was not) handed in on `entrega`. Proof handed in on or before
the end of the maximum suspension restores the support (n.º 5); after that the support has ceased. -/
def estadoApoio (ultimoDiaDoPrazo hoje : Date) (entrega : Option Date) : EstadoApoio :=
  let fim := fimSuspensao ultimoDiaDoPrazo
  let resolvido := match entrega with
    | some r => decide (r.key ≤ hoje.key) && decide (r.key ≤ fim.key)
    | none => false
  if resolvido then .ativo
  else if hoje.key ≤ ultimoDiaDoPrazo.key then .ativo
  else if hoje.key ≤ fim.key then .suspenso
  else .cessado

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 1, 2, 4 e 5 (vigor 1900-01-01). RADA: automatic suspension from the day after
the deadline for the rent receipt, at most two months, cessation after that without notice, resumption by
handing in the receipts. -/
def estadoApoioRADA (ultimoDiaDoPrazo hoje : Date) (entrega : Option Date) : EstadoApoio :=
  estadoApoio ultimoDiaDoPrazo hoje entrega

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 1, 2, 3 e 4 (vigor 1900-01-01). RADE: the same, with the proof of payment to the bank
(the text of n.º 3 says RADA). -/
def estadoApoioRADE (ultimoDiaDoPrazo hoje : Date) (entrega : Option Date) : EstadoApoio :=
  estadoApoio ultimoDiaDoPrazo hoje entrega

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Exceptional lifting of the suspension: an
exceptional situation (input), an express request and proof of payment of the second-to-last rent due; until
compliance is restored the support runs one month at a time. -/
def mesesDeApoioPorVezRADA (excecional pedidoExpresso provaPenultimaRenda complianceRestabelecido : Bool)
    (normal : Nat) : Nat :=
  if excecional && pedidoExpresso && provaPenultimaRenda && !complianceRestabelecido then 1 else normal

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 6 (vigor 1900-01-01). A support suspended on the renewal date
loses the benefits not yet received and the renewal is rejected at once. -/
def renovacaoLiminarmenteIndeferidaRADA (estadoNaRenovacao : EstadoApoio) : Bool :=
  decide (estadoNaRenovacao = .suspenso)

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 5 (vigor 1900-01-01). RADE: same rule for the renewal. -/
def renovacaoLiminarmenteIndeferidaRADE (estadoNaRenovacao : EstadoApoio) : Bool :=
  decide (estadoNaRenovacao = .suspenso)

/-! ## RADE: nature and impediments (arts. 66 and 68) -/

/-- A member of the household for art. 66 n.º 4. -/
structure Membro66 where
  reformado : Bool
  incapacidadePercent : Nat
  necessitaCuidadorFamiliar : Bool

/-- Source: Regulamento 1128/2024 [decreto] art. 66 n.º 4 (vigor 1900-01-01). RADE is temporary unless all members are retired, or one
or more has incapacity of at least 60 % and needs a family carer, or it is a single-parent family with minor
children in its care. -/
def rade_temporario (membros : List Membro66) (monoparentalComFilhosMenoresACargo : Bool) : Bool :=
  !((!membros.isEmpty && membros.all (·.reformado)) ||
    membros.any (fun m => decide (60 ≤ m.incapacidadePercent) && m.necessitaCuidadorFamiliar) ||
    monoparentalComFilhosMenoresACargo)

/-- The facts of one member for art. 68 n.º 1; dates are those of the event. -/
structure Membro68 where
  imovelNoConcelhoOuLimitrofe : Bool
  apoioPublicoSemComunicacao : Bool
  indemnizacaoRealojamento : Bool
  declaracaoFalsaOuOmissao : Option Date
  apoioCessadoPorViolacao : Option Date
  cessouPorMudancaDeRegime : Bool
  dividaVencidaNaoPaga : Bool
  acordoDePagamento : Bool
  mesesDeCumprimentoPontual : Nat
  ocupacaoIlicitaOuDespejo : Option Date
  recusaSemJustificacao : Option Date

/-- Whether `o` holds an event within `meses` months before `cand`. -/
def evento (o : Option Date) (cand : Date) (meses : Nat) : Bool :=
  match o with
  | some d => dentroDeMeses d cand meses
  | none => false

/-- The reading of art. 68 n.º 2. -/
inductive Leitura68n2 | soAlineaE | todo
  deriving DecidableEq, Repr

/-- Impediment of one member before the exemption of n.º 2. Grounds a) to h) of n.º 1. -/
def impedimentoBruto (m : Membro68) (cand : Date) : Bool × Bool :=
  -- (ground e), all the other grounds)
  (evento m.apoioCessadoPorViolacao cand 60,
   m.imovelNoConcelhoOuLimitrofe || m.apoioPublicoSemComunicacao || m.indemnizacaoRealojamento ||
   evento m.declaracaoFalsaOuOmissao cand 24 ||
   (m.dividaVencidaNaoPaga && !(m.acordoDePagamento && decide (6 < m.mesesDeCumprimentoPontual))) ||
   evento m.ocupacaoIlicitaOuDespejo cand 60 || evento m.recusaSemJustificacao cand 24)

/-- Source: Regulamento 1128/2024 [decreto] art. 68 n.º 1 e 2 (vigor 1900-01-01). A member is impeded from RADE by any of a) to h);
the exemption of n.º 2 for support ended by BragaHabit to change regime lifts al. e) (or, on the literal
reading, the whole n.º 1). -/
def membroImpedidoRADE (l : Leitura68n2) (m : Membro68) (candidatura : Date) : Bool :=
  let (e, outros) := impedimentoBruto m candidatura
  match l with
  | .soAlineaE => (e && !m.cessouPorMudancaDeRegime) || outros
  | .todo => if m.cessouPorMudancaDeRegime then false else (e || outros)

/-- Source: Regulamento 1128/2024 [decreto] art. 68 n.º 3 (vigor 1900-01-01). The impediment of one member extends to the
whole household. -/
def agregadoImpedidoRADE (l : Leitura68n2) (membros : List Membro68) (candidatura : Date) : Bool :=
  membros.any (fun m => membroImpedidoRADE l m candidatura)

/-! ## Residência Partilhada (arts. 81, 82, 85, 87, 90, 96) -/

/-- Medical declaration of art. 81 n.º 3: a) autonomy, b) physical health and mobility without help, c) no
behavioural pathology such as addictions that makes living with others inadvisable. -/
structure DeclaracaoMedica where
  autonomia : Bool
  saudeFisicaMobilidade : Bool
  saudeMentalSemPatologia : Bool

/-- Source: Regulamento 1128/2024 [decreto] art. 81 n.º 1 a 4 (vigor 1900-01-01). Access to a shared residence: Chapter II criteria and
art. 18 (inputs), registered in Braga and resident more than three years, and a medical declaration
presented with the application attesting a), b) and c). No minimum age is stated in this article. -/
def acessoResidenciaPartilhada (criteriosCapII art18 recenseadoEmBraga : Bool) (residenteDesde candidatura : Date)
    (declaracao : Option DeclaracaoMedica) : Bool :=
  criteriosCapII && art18 && recenseadoEmBraga && maisDeTresAnos residenteDesde candidatura &&
  (match declaracao with
    | some d => d.autonomia && d.saudeFisicaMobilidade && d.saudeMentalSemPatologia
    | none => false)

/-- Source: Regulamento 1128/2024 [decreto] art. 82 n.º 1 a 3 (vigor 1900-01-01). Impeded: any art. 6 impediment (input), missing
medical declaration, or refusal of any BragaHabit or Câmara support in the two years before the request. -/
def impedidoResidenciaPartilhada (impedidoArt6 declaracaoApresentada : Bool) (pedido : Date)
    (recusouApoio : Option Date) : Bool :=
  impedidoArt6 || !declaracaoApresentada || evento recusouApoio pedido 24

/-- Source: Regulamento 1128/2024 [decreto] art. 85 n.º 1 (vigor 1900-01-01). The applicant admitted must go to the head office
and accept within 15 days of the notification. -/
def aceitacaoTempestiva (notificacao aceitacao : Date) : Bool :=
  decide (aceitacao.toDays ≤ fimDePrazo notificacao 15)

/-- End of the term in force: two years, then one year for each renewal. -/
def fimDoPeriodoResidencia (inicio : Date) (renovacoes : Nat) : Date :=
  addMonths inicio (24 + 12 * renovacoes)

/-- Source: Regulamento 1128/2024 [decreto] art. 87 (vigor 1900-01-01). The support lasts two years and renews by one year unless a party
objects at least 90 days before the end. -/
def renovaAutomaticamente (inicio : Date) (renovacoes : Nat) (oposicao : Option Date) : Bool :=
  match oposicao with
  | some o => !comAntecedenciaDias o (fimDoPeriodoResidencia inicio renovacoes) 90
  | none => true

/-- Source: Regulamento 1128/2024 [decreto] art. 90 d) e e) (vigor 1900-01-01). Visits are allowed until 22:00 (the visit ends at or before
`fimDaVisitaMinutos` = minutes since midnight); later only in a justified situation authorised in writing in
advance by BragaHabit. -/
def visitaPermitida (fimDaVisitaMinutos : Nat) (situacaoJustificada autorizadaPorEscrito : Bool) : Bool :=
  decide (fimDaVisitaMinutos ≤ 22 * 60) || (situacaoJustificada && autorizadaPorEscrito)

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 1 (vigor 1900-01-01). BragaHabit may terminate the contract and offer other
housing in the same concelho, after hearing the interested parties, for management reasons, if the housing
stock allows. -/
def resolucaoAdmissivel (razaoDeGestao audicaoFeita outroApoioNoMesmoConcelho : Bool) : Bool :=
  razaoDeGestao && audicaoFeita && outroApoioNoMesmoConcelho

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 2 (vigor 1900-01-01). The notice is by registered letter with
acknowledgment of receipt, names the new address, the duty to vacate, a period of at least 60 days, and the
consequence of non-compliance. -/
def comunicacaoValida (cartaRegistadaComAR indicaMorada indicaDeverDeDesocupar indicaConsequencia : Bool)
    (prazoDias : Nat) : Bool :=
  cartaRegistadaComAR && indicaMorada && indicaDeverDeDesocupar && indicaConsequencia && decide (60 ≤ prazoDias)

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 3 (vigor 1900-01-01). Refusal or silence within the period makes the
vacating due, and the notice is enough ground for coercive enforcement. -/
def execucaoCoerciva (comunicacaoValida recusouOuSemResposta : Bool) : Bool :=
  comunicacaoValida && recusouOuSemResposta

/-! ## Theorems -/

/-- The formula gives `W` at RMC = 0,5 IAS. -/
theorem formula_em_A (ias W Z : Int) (h : 0 < ias) : formulaSubsidio ias (ias / 2) W Z = W ∨ ias % 2 = 1 := by
  by_cases hp : ias % 2 = 0
  · left
    unfold formulaSubsidio
    have : 2 * (ias / 2) - ias = 0 := by omega
    rw [this, Int.zero_mul, Int.sub_zero]
    exact Int.mul_ediv_cancel W (by omega)
  · right; omega

/-- The formula gives `Z` at RMC = 4 IAS. -/
theorem formula_em_C (ias W Z : Int) (h : 0 < ias) : formulaSubsidio ias (4 * ias) W Z = Z := by
  unfold formulaSubsidio
  have : W * (7 * ias) - (2 * (4 * ias) - ias) * (W - Z) = Z * (7 * ias) := by
    rw [show 2 * (4 * ias) - ias = 7 * ias by omega]
    rw [Int.mul_sub, Int.mul_comm (7 * ias) W, Int.mul_comm (7 * ias) Z]
    omega
  rw [this]
  exact Int.mul_ediv_cancel Z (by omega)

/-- The formula never increases with income when `W ≥ Z`. -/
theorem formula_antitona (ias W Z r1 r2 : Int) (h : 0 < ias) (hWZ : Z ≤ W) (hr : r1 ≤ r2) :
    formulaSubsidio ias r2 W Z ≤ formulaSubsidio ias r1 W Z := by
  unfold formulaSubsidio
  apply Int.ediv_le_ediv (by omega : 0 < 7 * ias)
  have : (2 * r1 - ias) * (W - Z) ≤ (2 * r2 - ias) * (W - Z) :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  omega

/-- Between 0,5 IAS and 4 IAS the formula gives at least `Z`. -/
theorem formula_pelo_menos_Z (ias W Z rmc : Int) (h : 0 < ias) (hWZ : Z ≤ W) (hr : rmc ≤ 4 * ias) :
    Z ≤ formulaSubsidio ias rmc W Z := by
  have := formula_antitona ias W Z rmc (4 * ias) h hWZ hr
  rw [formula_em_C ias W Z h] at this
  exact this

/-- Below 0,5 IAS the formula exceeds `W` (RMC = 0 and `W - Z ≥ 7`): the cap of art. 58 n.º 2 is what
holds the subsidy back for the poorest households. -/
theorem formula_excede_W_sem_rendimento (ias W Z : Int) (h : 0 < ias) (hWZ : Z + 7 ≤ W) :
    W < formulaSubsidio ias 0 W Z := by
  unfold formulaSubsidio
  rw [← Int.add_one_le_iff, Int.le_ediv_iff_mul_le (by omega)]
  have h1 : 7 * ias * 1 ≤ ias * (W - Z) := by
    have := Int.mul_le_mul_of_nonneg_left (show (7 : Int) ≤ W - Z by omega) (by omega : 0 ≤ ias)
    omega
  have : (W + 1) * (7 * ias) = W * (7 * ias) + 7 * ias := by rw [Int.add_mul]; omega
  rw [this]
  rw [show (2 * 0 - ias) = -ias by omega, Int.neg_mul]
  omega

/-- The limited subsidy is never above the formula, half the renda-padrão or half the rent paid, so the
tenant always pays at least half of the rent (art. 58 n.º 4). -/
theorem subsidio_limitado_paga_metade (ias rmc W Z rendaPadrao paga : Int) (hp : 0 ≤ paga) :
    2 * subsidioLimitado ias rmc W Z rendaPadrao paga ≤ paga ∧
    2 * subsidioLimitado ias rmc W Z rendaPadrao paga ≤ rendaPadrao ∧
    subsidioLimitado ias rmc W Z rendaPadrao paga ≤ formulaSubsidio ias rmc W Z := by
  unfold subsidioLimitado
  generalize formulaSubsidio ias rmc W Z = f
  have key : ∀ f r p : Int,
      2 * min (min f (r / 2)) (p / 2) ≤ p ∧ 2 * min (min f (r / 2)) (p / 2) ≤ r ∧
      min (min f (r / 2)) (p / 2) ≤ f := by intros; omega
  exact key f rendaPadrao paga

/-- Cliff: at exactly 4 IAS a household still gets a positive subsidy of `Z` (before the caps);
one cent above, nothing. -/
theorem degrau_aos_4_IAS (ias W Z rendaPadrao paga : Int) (h : 0 < ias) (hZ : 0 < Z) (hWZ : Z ≤ W)
    (hr : 2 * Z ≤ rendaPadrao) (hp : 2 * Z ≤ paga) :
    subsidioRADA ias (4 * ias) W Z rendaPadrao paga = Z ∧
    subsidioRADA ias (4 * ias + 1) W Z rendaPadrao paga = 0 := by
  constructor
  · unfold subsidioRADA semApoioPorRMC
    rw [if_neg (by simp)]
    unfold subsidioLimitado
    rw [formula_em_C ias W Z h]
    have key : ∀ z r p : Int, 2 * z ≤ r → 2 * z ≤ p → min (min z (r / 2)) (p / 2) = z := by intros; omega
    exact key Z rendaPadrao paga hr hp
  · unfold subsidioRADA semApoioPorRMC
    have key : ∀ i : Int, 4 * i + 1 > 4 * i := by intro i; omega
    rw [if_pos (decide_eq_true (key ias))]

/-- The same function applies to RADE with the instalment in place of the rent. -/
theorem rade_igual_rada (ias rmc W Z rendaPadrao x : Int) :
    subsidioRADE ias rmc W Z rendaPadrao x = subsidioRADA ias rmc W Z rendaPadrao x := rfl

/-- Art. 52 n.º 6: when the other support exceeds the formula amount, the literal difference is negative. -/
theorem outro_apoio_maior_da_negativo : subsidioComOutroApoioRADA 10000 15000 < 0 := by decide

/-- Art. 59 n.º 1: the first period and nine renewals make ten years. -/
theorem mesesMaximos_dez_anos : mesesMaximos = 120 := by decide

/-- Art. 60: the ten years of the extraordinary renewal coincide with the maximum of art. 59 n.º 1, so the
extraordinary renewal does not lengthen the support; it only removes the reduction. -/
theorem art60_nao_alarga_art59 : mesesMaximos = 12 * 10 := by decide

/-- Art. 59 n.º 3: the two readings agree up to the first renewal and differ at the second. -/
theorem reducao_composta_vs_linear :
    (∀ k, k ≤ 1 → reducao 100000 k = reducaoLinear 100000 k) ∧
    reducao 100000 2 = 81000 ∧ reducaoLinear 100000 2 = 80000 := by decide

/-- Art. 59 n.º 4: with the opinion, an accepted proposal never exceeds half the renda-padrão. -/
theorem parecer_aceite_limitado (base : Int) (k : Nat) (proposto rendaPadrao : Int) :
    subsidioNaRenovacao base k true true proposto rendaPadrao ≤ rendaPadrao / 2 := by
  unfold subsidioNaRenovacao; simp
  exact Int.min_le_right _ _

/-- Without the opinion the amount falls at each renewal. -/
theorem sem_parecer_reduz (base : Int) (k : Nat) (hb : 0 ≤ base) (proposto rp : Int) :
    subsidioNaRenovacao base (k + 1) false false proposto rp ≤ subsidioNaRenovacao base k false false proposto rp := by
  unfold subsidioNaRenovacao
  simp only [Bool.false_eq_true, if_false]
  show reducao base k * 90 / 100 ≤ reducao base k
  have step : ∀ x : Int, 0 ≤ x → 0 ≤ x * 90 / 100 ∧ x * 90 / 100 ≤ x := by intros; omega
  have : 0 ≤ reducao base k := by
    induction k with
    | zero => exact hb
    | succ n ih => exact (step _ ih).1
  exact (step _ this).2

/-- A tenth renewal is never admissible. -/
theorem decima_renovacao_inadmissivel (termo pedido : Date) :
    renovacaoAdmissivel 9 termo pedido = false := by
  simp [renovacaoAdmissivel, maxRenovacoes]

/-- Once the support has ceased, handing in the proof later does not revive it. -/
theorem entrega_tardia_nao_reativa (u hoje r : Date) (hf : (fimSuspensao u).key < r.key)
    (hh : (fimSuspensao u).key < hoje.key) (hu : u.key < hoje.key) :
    estadoApoio u hoje (some r) = .cessado := by
  have h1 : ¬ (r.key ≤ hoje.key ∧ r.key ≤ (fimSuspensao u).key) := by omega
  unfold estadoApoio
  simp only [h1, and_false, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, if_false]
  have h2 : ¬ hoje.key ≤ u.key := by omega
  have h3 : ¬ hoje.key ≤ (fimSuspensao u).key := by omega
  simp [h2, h3]

/-- During the suspension, handing in the proof restores the support (n.º 5). -/
theorem entrega_na_suspensao_reativa (u hoje r : Date) (h1 : r.key ≤ hoje.key)
    (h2 : r.key ≤ (fimSuspensao u).key) : estadoApoio u hoje (some r) = .ativo := by
  unfold estadoApoio
  simp [h1, h2]

/-- A suspended support has not yet reached the end of the maximum suspension. -/
theorem suspenso_dentro_do_limite (u hoje : Date) (e : Option Date)
    (h : estadoApoio u hoje e = .suspenso) : u.key < hoje.key ∧ hoje.key ≤ (fimSuspensao u).key := by
  have key : ∀ (resolvido : Bool),
      (if resolvido = true then EstadoApoio.ativo
        else if hoje.key ≤ u.key then EstadoApoio.ativo
        else if hoje.key ≤ (fimSuspensao u).key then EstadoApoio.suspenso
        else EstadoApoio.cessado) = .suspenso →
      u.key < hoje.key ∧ hoje.key ≤ (fimSuspensao u).key := by
    intro resolvido hr
    by_cases h1 : resolvido = true
    · rw [if_pos h1] at hr; cases hr
    rw [if_neg h1] at hr
    by_cases h2 : hoje.key ≤ u.key
    · rw [if_pos h2] at hr; cases hr
    rw [if_neg h2] at hr
    by_cases h3 : hoje.key ≤ (fimSuspensao u).key
    · exact ⟨Nat.lt_of_not_le h2, h3⟩
    · rw [if_neg h3] at hr; cases hr
  exact key _ h

/-- Art. 68 n.º 3: one impeded member impedes the household. -/
theorem membro_impedido_impede_agregado (l : Leitura68n2) (ms : List Membro68) (m : Membro68) (cand : Date)
    (hm : m ∈ ms) (hi : membroImpedidoRADE l m cand = true) : agregadoImpedidoRADE l ms cand = true := by
  unfold agregadoImpedidoRADE
  exact List.any_eq_true.mpr ⟨m, hm, hi⟩

/-- Art. 68 n.º 2: the two readings agree unless the support was ended by BragaHabit to change regime. -/
theorem leituras_68_concordam_sem_mudanca (m : Membro68) (cand : Date) (h : m.cessouPorMudancaDeRegime = false) :
    membroImpedidoRADE .soAlineaE m cand = membroImpedidoRADE .todo m cand := by
  unfold membroImpedidoRADE
  simp [h]

/-- Art. 68 n.º 2: for a person whose support was ended to change regime and who owns another dwelling in
the concelho (al. a)), the literal reading lifts the impediment and the narrow reading keeps it. -/
theorem leituras_68_n2_diferem :
    ∃ m cand, membroImpedidoRADE .soAlineaE m cand = true ∧ membroImpedidoRADE .todo m cand = false :=
  ⟨⟨true, false, false, none, none, true, false, false, 0, none, none⟩, ⟨2025, 1, 1⟩, by decide, by decide⟩

/-- Art. 81 has no minimum age: the access test of art. 52 n.º 2 (age 18) is stricter than art. 81. -/
theorem art81_sem_idade_minima :
    acessoRADA true true ⟨true, ⟨2010, 1, 1⟩, ⟨2015, 1, 1⟩⟩ ⟨2025, 1, 1⟩ = false ∧
    acessoResidenciaPartilhada true true true ⟨2010, 1, 1⟩ ⟨2025, 1, 1⟩ (some ⟨true, true, true⟩) = true := by decide

/-- Art. 81 n.º 3 and art. 82 n.º 2 overlap: without the declaration there is no access, whatever art. 82 says. -/
theorem sem_declaracao_sem_acesso (a b c : Bool) (r cand : Date) :
    acessoResidenciaPartilhada a b c r cand none = false := by
  simp [acessoResidenciaPartilhada]

/-- The order of art. 55 n.º 4 and 5 is total except for equal date and equal ranking, and asymmetric. -/
theorem precede_total (a b : Pedido) :
    precede a b = true ∨ precede b a = true ∨ (a.entrada.key = b.entrada.key ∧ a.posicao = b.posicao) := by
  unfold precede
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  omega

theorem precede_assimetrica (a b : Pedido) (h : precede a b = true) : precede b a = false := by
  unfold precede at *
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- A shared-residence visit ending after 22:00 needs both a justification and written authorisation. -/
theorem visita_tardia_exige_autorizacao (fim : Nat) (h : 22 * 60 < fim) (j a : Bool) :
    visitaPermitida fim j a = (j && a) := by
  simp [visitaPermitida]; omega

/-- A notice giving 59 days is invalid. -/
theorem comunicacao_com_59_dias_invalida (a b c d : Bool) : comunicacaoValida a b c d 59 = false := by
  simp [comunicacaoValida]

end Law.Acts.Regulamento_1128_2024.P002
