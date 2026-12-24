import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 114/2017 (Orçamento do Estado para 2018), batch 030: arts. 123 to 162

## Articles formalized
art. 123 (10 % increase of unemployment / cessation-of-activity benefit), 124 (35 % contribution reduction for raw-milk
producers), 125 (extension of the long-term unemployed measure in 2018), 131 (asset acquisition, Vila Velha de Ródão
transfer cap), 133 (leasing ceiling), 134 (advances of European funds), 135 (treasury unity: sanctions), 136 (guarantee
ceilings), 137 and 138 (use of chapter 60 / 70 balances), 141 (net borrowing limit), 142 (IHRU borrowing), 143 (gross
issuance and 50-year term), 144 (currency exposure 15 %), 145 (floating debt), 147 (debt management, extra 1 000 M€),
149 (IAPMEI balances), 150 (Portugal 2020 calls), 153 (fuel-management strips in 2018), 154 (FAM loans for non-permanent
homes), 155 (forest-fire programme), 157 (fire brigades financing), 162 (victim rooms).
Triaged: art. 127 (organisational).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (`Rate`). Where the statute gives no rounding, products are kept exact in
  10⁻⁵ cent (`scaled`) or compared by cross-multiplication.
* Facts left to judgment or to an administrative act (portarias, authorizations, "planos estratégicos", proof) are
  `Bool` inputs. Values computed under other laws (the art. 4 Lei 94/2015 formula, the DL 124/2006 art. 38 coima
  frame, the sovereign borrowing cost, the base contribution rate) are inputs, never filled in.
* Art. 123 n.º 3: "deixe de ser titular do subsídio por cessação de atividade ou do subsídio de desemprego e, neste
  último caso, lhe seja atribuído subsídio social de desemprego subsequente ou, permanecendo em situação de desemprego,
  não aufira qualquer prestação". `mantemN3` reads both alternatives as governed by "neste último caso" (a partner who
  leaves the cessation-of-activity benefit keeps the increase for the other unconditionally); `mantemN3Alt` reads
  "neste último caso" as governing only the subsequent social benefit, so the "permanecendo em situação de desemprego"
  branch applies to both benefits. `mantem_leituras_diferem` gives the case where they part (cessation benefit ended,
  partner back at work). Children a cargo are still required for maintenance (the increase "mantém-se" only for the
  alínea a) family). The 10 % is applied with floor rounding to the cent (no rounding rule in the text).
  N.º 3 keeps an increase that the couple already had: `majoradaAntes` says so.
* Art. 125 n.º 1: "durante o ano de 2018" is read as covering only requests filed in 2018
  (`tempestivo125`). The other reading, where only the window of 90 days counts, is `janela125`.
* The 90 days of art. 125 are consecutive: art. 80 n.º 11 of Lei 7-A/2016 applies DL 220/2006, whose
  art. 72 n.º 1 says "90 dias consecutivos". Their end, and 31 May 2018 in art. 153 n.º 3, passes
  from a Sunday or holiday to the next working day (Código Civil, art. 279 e), `passaFim`).
* The other fixed dates of the module (arts. 134, 137, 138 and 153 n.os 1, 6), in 2018 and 2019, are
  working days or a Saturday, which does not pass.
* Art. 125 n.º 3 gives "no prazo máximo de 90 dias" without saying from when. `prazoN3` counts it from the January 2018
  notification; `prazoN3Alt` from the art. 80 n.º 4 Lei 7-A/2016 start (day after the end of the period, now 180 days).
  Under the second reading a beneficiary who had already completed more than 270 days is out of time before being
  notified (`n3_alt_esvazia`), which would empty the special notification for those with 271 to 360
  days; the first reading is the coherent one. Recorded as a note, not a finding.
* Art. 134 n.º 3: with authorization, the a) and b) ceilings are pooled (2 600 M€ + 550 M€); without it each applies
  separately. Pooling never makes a compliant position non-compliant (`compensacao_alarga`).
* Art. 136: n.º 4 places the n.º 3 (EIB) guarantees inside the n.º 1 ceiling; n.os 8 and 9 are silent, and are modelled
  as separate ceilings of their own.
* Arts. 141, 142 n.º 2 and 147 n.º 4: the net borrowing to execute the Budget, IHRU included, has
  10 200 M€ (plus any legal advance of financing); the 1 000 M€ are only for the operations of art.
  147 n.º 3. Art. 143 n.º 1 a) adds the limits of the two articles, that advance included.
* Art. 153 n.º 3: the municipality substitutes an owner in breach who did not answer in five days.
  The other reading: it substitutes every owner in breach, and the lack of an answer only adds the
  notice (`substituicaoPermitida153Alt`). The five days are working days (Código do Procedimento
  Administrativo, art. 87); the other reading: consecutive days.
* Art. 153 n.º 7: "nos números anteriores" is read as the duties of the municipality, n.os 3 and 6.
  The other reading adds the works of the owners by 15 March (n.º 1).
* Art. 155: the n.º 4 centralised appropriation is the sum of the quantified measures for 2018 (alínea a) vi) and c) have
  no value and are excluded); for a) i) and b) iii) the 2018 instalment is used, for the others the stated value.
* Art. 157 n.º 4: "na exata medida da respetiva diminuição, até ao montante total de 560 582,59 €": if the decreases
  sum to more than the total, both cannot hold; the text gives no apportionment. `suplementarCabe157` states when they
  can; the sum of 2017 decreases is not in the DB, so this is not claimed as a defect.
* Month arithmetic ("no mês seguinte", "no segundo mês seguinte") uses `mesSeguinte`.

## Findings
None.

## Left out
Art. 131 n.º 1 a) to c) (authorizations without an amount), n.º 2 and n.º 3 (funding source,
PARPÚBLICA authorization), 134 n.os 5, 8, 9 (FEAGA regularization upon reimbursement, reporting),
135 n.os 2, 5 to 7, 8 c), 9, 10 (obligations and competences, no numeric rule), 136 n.º 7
(quarterly list), 141 n.º 2 definition beyond the consolidation rule, 147 n.os 1 to 3 (types of operation), 153 n.os 4,
5, 8 to 11 (access, police cooperation, direct award, credit line, prior audit dispensation), 154
n.os 2, 4 (the loans do not count for the limits of Lei 73/2013), 6, 8, 155 n.os 1, 2, 6, 157 n.º 1
and n.º 5.
-/

namespace Law.Acts.Lei_114_2017.P030

open Law
open Law.Prazos (calendario cpaEnd emFalta passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- A (year, month) pair advanced by one month. -/
def mesSeguinte : Nat × Nat → Nat × Nat
  | (y, m) => if m ≥ 12 then (y + 1, 1) else (y, m + 1)

/-! ## Art. 123 -/

/-- Situation of the household for art. 123. -/
structure Agregado123 where
  /-- Couple (married or de facto union) in the same household. -/
  casal : Bool
  /-- Single-parent household in the sense of DL 176/2003 art. 8.º-A (n.º 4). -/
  monoparental : Bool
  /-- The beneficiary holds unemployment or cessation-of-activity benefit. -/
  titular : Bool
  /-- The other member of the couple holds one of those benefits. -/
  outroTitular : Bool
  /-- Children or equivalents a cargo. -/
  filhosACargo : Bool
  deriving Repr

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 1 a), b), n.º 2 (vigor 1900-01-01). The situations that give the 10 %
increase: both members of the couple are holders and have children a cargo (each is increased, n.º 2), or the sole parent
of a single-parent household is a holder. -/
def situacaoN1 (a : Agregado123) : Bool :=
  (a.casal && a.titular && a.outroTitular && a.filhosACargo) || (a.monoparental && a.titular)

/-- What happened to the partner who ceased to hold the benefit (n.º 3). -/
inductive Cessou123 where
  /-- Left the unemployment benefit and got the subsequent social unemployment benefit. -/
  | sdComSSDSubsequente
  /-- Left the unemployment benefit, still unemployed, receiving no benefit for that contingency. -/
  | sdDesempregadoSemPrestacao
  /-- Left the unemployment benefit in any other situation. -/
  | sdOutro
  /-- Left the cessation-of-activity benefit, still unemployed, receiving no benefit. -/
  | scaDesempregadoSemPrestacao
  /-- Left the cessation-of-activity benefit in any other situation (e.g. back at work). -/
  | scaOutro
  deriving DecidableEq, Repr

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 3 (vigor 1900-01-01). Reading 1: "neste último caso" governs both
alternatives, which apply only when the unemployment benefit ended; ending the cessation-of-activity benefit keeps the
increase for the other beneficiary in any case. -/
def mantemN3 : Cessou123 → Bool
  | .sdComSSDSubsequente => true
  | .sdDesempregadoSemPrestacao => true
  | .sdOutro => false
  | .scaDesempregadoSemPrestacao => true
  | .scaOutro => true

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 3 (vigor 1900-01-01). Reading 2: "neste último caso" governs only the
subsequent social benefit; "permanecendo em situação de desemprego, não aufira qualquer prestação" applies to both. -/
def mantemN3Alt : Cessou123 → Bool
  | .sdComSSDSubsequente => true
  | .sdDesempregadoSemPrestacao => true
  | .sdOutro => false
  | .scaDesempregadoSemPrestacao => true
  | .scaOutro => false

/-- Reading 2 is stricter than reading 1. -/
theorem mantemAlt_implica (c : Cessou123) : mantemN3Alt c = true → mantemN3 c = true := by
  cases c <;> decide

/-- The two readings of n.º 3 differ exactly when the partner left the cessation-of-activity benefit and is not
unemployed-without-benefit. -/
theorem mantem_leituras_diferem (c : Cessou123) : mantemN3 c ≠ mantemN3Alt c ↔ c = .scaOutro := by
  cases c <;> decide

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 6 a), b), c) (vigor 1900-01-01). Personal scope: already receiving at
entry into force, request pending, or request filed while the law is in force. -/
def abrangido123 (aReceber pendente requeridoNaVigencia : Bool) : Bool :=
  aReceber || pendente || requeridoNaVigencia

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 1, n.º 3, n.º 5, n.º 6 (vigor 1900-01-01). The increase is due when the
person is in scope, has applied and proved the conditions, and either n.º 1 holds or, in a couple with children a cargo
whose other member ceased to hold the benefit, n.º 3 keeps the increase they had (reading 1). -/
def majoracaoDevida (a : Agregado123) (cessou : Option Cessou123)
    (majoradaAntes requerido provado abrangido : Bool) : Bool :=
  abrangido && requerido && provado &&
    (situacaoN1 a ||
      (majoradaAntes && a.casal && a.titular && a.filhosACargo && !a.outroTitular &&
        match cessou with
        | some c => mantemN3 c
        | none => false))

/-- Source: Lei 114/2017 [corpo] art. 123 n.º 1, n.º 2 (vigor 1900-01-01). Daily amount after the 10 % increase (floor to
the cent; the text gives no rounding). -/
def montanteDiario123 (diario : Cents) (devida : Bool) : Cents :=
  if devida then diario + diario * 10 / 100 else diario

/-- Without request (n.º 5) there is never an increase. -/
theorem sem_requerimento_sem_majoracao (a : Agregado123) (c : Option Cessou123)
    (antes p ab : Bool) : majoracaoDevida a c antes false p ab = false := by
  simp [majoracaoDevida]

/-- The other member left the benefit: the increase stays only if there was one. -/
example : [true, false].map (majoracaoDevida ⟨true, false, true, false, true⟩
    (some .sdComSSDSubsequente) · true true true) = [true, false] := by decide

/-- The increase is at most 10 % and less than one cent short of it. -/
theorem montante123_limites (d : Cents) :
    10 * (montanteDiario123 d true - d) ≤ d ∧ d < 10 * (montanteDiario123 d true - d) + 10 := by
  simp [montanteDiario123]; simp only [Cents] at *; omega

/-! ## Art. 124 -/

/-- Source: Lei 114/2017 [corpo] art. 124 (vigor 1900-01-01). Contribution rate for raw-milk producers (as self-employed
and as employers) once the portaria is issued: the applicable rate reduced by 35 %, exact in milli-percent ×100. -/
def taxa124 (taxaAplicavel : Rate) (produtorLeiteCru portariaEmitida : Bool) : Int :=
  if produtorLeiteCru && portariaEmitida then taxaAplicavel * 65 else taxaAplicavel * 100

/-! ## Art. 125 -/

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 3 a) (vigor 1900-01-01). Original waiting period after the end of the
social unemployment benefit: 360 days. -/
def periodoOriginal80 : Nat := 360

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 4, n.º 6 (vigor 1900-01-01). Filing window: 90 days from the day after the end
of the n.º 3 a) period; a late request loses the right. -/
def janela80 : Nat := 90

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 2 (vigor 1900-01-01). In 2018 the art. 80 n.º 3 a) period is reduced to
180 days. -/
def periodo125 : Nat := 180

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 2 (vigor 1900-01-01); Lei 7-A/2016 [corpo] art. 80
n.º 3 a), n.º 4 (vigor 1900-01-01). At least 180 days after the cessation, and no later than 90 days
after the end of that period. -/
def janela125 (cessacao requerimento : Date) : Bool :=
  decide (cessacao.addDays periodo125 ≤ requerimento) &&
    decide (requerimento ≤ passaFim (cessacao.addDays (periodo125 + janela80)))

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 1, n.º 2 (vigor 1900-01-01). Request in 2018 under the
general rule. -/
def tempestivo125 (cessacao requerimento : Date) : Bool :=
  requerimento.y == 2018 && janela125 cessacao requerimento

/-- Cessation on 2 August 2017: the window ends on 29 April 2018, a Sunday. -/
example : [⟨2018, 4, 30⟩, ⟨2018, 5, 2⟩].map (tempestivo125 ⟨2017, 8, 2⟩) = [true, false] := by
  decide +kernel

/-- Cessation on 18 May 2018: a request of 10 January 2019 is in the window, but not in 2018. -/
example : janela125 ⟨2018, 5, 18⟩ ⟨2019, 1, 10⟩ = true ∧
    tempestivo125 ⟨2018, 5, 18⟩ ⟨2019, 1, 10⟩ = false := by
  decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 3 (vigor 1900-01-01). Those notified in January 2018: beneficiaries who had
completed between 180 and 360 days since the end of the social unemployment benefit (counted at the notification). -/
def notificadoN3 (cessacao notificacao : Date) : Bool :=
  notificacao.y == 2018 && notificacao.m == 1 &&
    decide (cessacao.addDays 180 ≤ notificacao) && decide (notificacao ≤ cessacao.addDays periodoOriginal80)

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 3 (vigor 1900-01-01). Reading 1: the 90 days run from the notification. -/
def prazoN3 (notificacao requerimento : Date) : Bool :=
  decide (notificacao ≤ requerimento) &&
    decide (requerimento ≤ passaFim (notificacao.addDays 90))

/-- Notified on 31 January 2018: the last day, 1 May, is a holiday. -/
example : [⟨2018, 5, 2⟩, ⟨2018, 5, 3⟩].map (prazoN3 ⟨2018, 1, 31⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 125 n.º 3 (vigor 1900-01-01); Lei 7-A/2016 [corpo] art. 80 n.º 4 (vigor
1900-01-01). Reading 2: the 90 days run as in art. 80 n.º 4, from the end of the (180-day) period. -/
def prazoN3Alt (cessacao requerimento : Date) : Bool :=
  decide (requerimento ≤ passaFim (cessacao.addDays (periodo125 + janela80)))

/-- Under reading 2 a beneficiary notified on 2018-01-31 who had completed 300 days (cessation 2017-04-06) is already out
of time on the day of the notification, although n.º 3 requires that he be notified. -/
theorem n3_alt_esvazia :
    notificadoN3 ⟨2017, 4, 6⟩ ⟨2018, 1, 31⟩ = true ∧
    prazoN3Alt ⟨2017, 4, 6⟩ ⟨2018, 1, 31⟩ = false ∧
    prazoN3 ⟨2018, 1, 31⟩ ⟨2018, 1, 31⟩ = true := by decide +kernel

/-! ## Art. 127: triaged (organisational). -/

/-! ## Art. 131 -/

/-- Source: Lei 114/2017 [corpo] art. 131 n.º 1 d) (vigor 1900-01-01). Regularization of EU conformity corrections is
authorized only for campaigns before 2016. -/
def regularizacaoAutorizada131 (anoCampanha : Nat) : Bool := decide (anoCampanha < 2016)

/-- Source: Lei 114/2017 [corpo] art. 131 n.º 1 e) (vigor 1900-01-01). Ceiling of the transfer to Vila Velha de Ródão:
58 883 €. -/
def teto131 : Cents := 58883 * euro

/-- Source: Lei 114/2017 [corpo] art. 131 n.º 1 e) (vigor 1900-01-01). Transfer: the difference between the variable IRS
share at the deliberated 5 % and at the 0,5 % considered in the 2012 Budget, up to 58 883 €. -/
def transferencia131 (participacao5 participacao05 : Cents) : Cents :=
  min (max (participacao5 - participacao05) 0) teto131

theorem transferencia131_limites (a b : Cents) :
    0 ≤ transferencia131 a b ∧ transferencia131 a b ≤ teto131 := by
  simp only [transferencia131, teto131, euro, Cents] at *; omega

/-! ## Art. 133 -/

/-- Source: Lei 114/2017 [corpo] art. 133 (vigor 1900-01-01). Charges on military leasing contracts are authorized up to
60 915 000 €. -/
def encargosLocacaoAutorizados (encargos : Cents) : Bool := decide (encargos ≤ 60915000 * euro)

/-! ## Art. 134 -/

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 2 a) (vigor 1900-01-01). FEDER/FSE/FC ceiling: 2 600 000 000 €. -/
def tetoA134 : Cents := 2600000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 2 b) (vigor 1900-01-01). FEOGA/FEADER/IFOP/FEAMP/FEP ceiling: 550 000 000 €. -/
def tetoB134 : Cents := 550000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Outstanding advances (including those
made and not regularized up to 2017) respect the ceilings at a given moment: separately, or pooled when the member of
Government has authorized compensation between them. -/
def antecipacoes134 (emDividaA emDividaB : Cents) (compensacaoAutorizada : Bool) : Bool :=
  if compensacaoAutorizada then decide (emDividaA + emDividaB ≤ tetoA134 + tetoB134)
  else decide (emDividaA ≤ tetoA134) && decide (emDividaB ≤ tetoB134)

/-- Compensation only widens what is allowed. -/
theorem compensacao_alarga (a b : Cents) :
    antecipacoes134 a b false = true → antecipacoes134 a b true = true := by
  simp [antecipacoes134, tetoA134, tetoB134, euro]; simp only [Cents] at *; omega

/-- With compensation the a) programmes may exceed their own ceiling. -/
theorem compensacao_excede_a :
    antecipacoes134 (3000000000 * euro) 0 true = true ∧ antecipacoes134 (3000000000 * euro) 0 false = false := by
  decide

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 6 (vigor 1900-01-01). FSE advances from social-security funds, counting
those made since 2007: at most 371 000 000 € at each moment. -/
def antecipacoesFSE134 (desde2007EmDivida : Cents) : Bool := decide (desde2007EmDivida ≤ 371000000 * euro)

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 10 (vigor 1900-01-01). IFAP may use Treasury operations for public storage
up to 15 000 000 €. -/
def armazenagemIFAP134 (montante : Cents) : Bool := decide (montante ≤ 15000000 * euro)

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 1, n.º 7 (vigor 1900-01-01). The Treasury operations of n.º 1 and the
active operations of n.º 6 must be regularized by the end of the 2019 budget year. -/
def regularizacao134 (data : Date) : Bool := decide (data ≤ ⟨2019, 12, 31⟩)

/-- Source: Lei 114/2017 [corpo] art. 134 n.º 11 (vigor 1900-01-01). Deadline for regularizing the n.º 10 operations:
end of the year they refer to if made under the State Budget, end of 2019 if on account of European funds. -/
def prazoRegularizacaoIFAP (anoOperacao : Nat) (fundosEuropeus : Bool) : Date :=
  if fundosEuropeus then ⟨2019, 12, 31⟩ else ⟨anoOperacao, 12, 31⟩

/-! ## Art. 135 -/

/-- Source: Lei 114/2017 [corpo] art. 135 n.º 1, n.º 3 a), b), n.º 4 (vigor 1900-01-01). Bound by treasury unity:
integrated services and autonomous funds (except IGFSS for n.º 4 of art. 48 LEO and legally excepted bodies), higher
education institutions, and non-financial public enterprises. -/
def sujeitoUnidade135 (servicoOuFundo igfss excecionado ensinoSuperior empresaNaoFinanceira : Bool) : Bool :=
  (servicoOuFundo && !igfss && !excecionado) || ensinoSuperior || empresaNaoFinanceira

/-- Source: Lei 114/2017 [corpo] art. 135 n.º 8 a) (vigor 1900-01-01). Additional cativação: up to 5 % of the appropriation
for goods and services (exact, 10⁻⁵ cent). -/
def cativacaoMaxima135 (dotacaoBensServicos : Cents) : Int := scaled dotacaoBensServicos 5000

/-- Source: Lei 114/2017 [corpo] art. 135 n.º 8 b) (vigor 1900-01-01). Retention: up to one twelfth of the appropriation
or transfer, excluding staff expenses; a proposed retention `r` is within the limit when `12 r ≤ base`. -/
def retencaoDentroLimite135 (dotacao despesasPessoal r : Cents) : Bool :=
  decide (0 ≤ r) && decide (12 * r ≤ dotacao - despesasPessoal)

/-- Source: Lei 114/2017 [corpo] art. 135 n.º 8 b) (vigor 1900-01-01). The retention applies from the second month after
DGO verifies the breach, and while it lasts. -/
def mesRetencao135 (verificacao : Nat × Nat) : Nat × Nat := mesSeguinte (mesSeguinte verificacao)

theorem mesRetencao135_dezembro : mesRetencao135 (2018, 12) = (2019, 2) ∧ mesRetencao135 (2018, 11) = (2019, 1) := by
  decide

/-! ## Art. 136 -/

/-- State guarantees by heading: net annual flows in n.º 1; the other numbers give only an amount.
-/
structure Garantias136 where
  geral : Cents          -- n.º 1, other than EIB
  bei : Cents            -- n.º 3 (EIB), counted within n.º 1 (n.º 4)
  seguroCredito : Cents  -- n.º 2 a)
  contragarantia : Cents -- n.º 2 b)
  sistemaFinanceiro : Cents -- n.º 2 c)
  sofid : Cents          -- n.º 8
  madeira : Cents        -- n.º 9
  deriving Repr

/-- Source: Lei 114/2017 [corpo] art. 136 n.º 1, n.º 2 a), b), c), n.º 3, n.º 4, n.º 8, n.º 9 (vigor 1900-01-01). State
guarantees within the ceilings: 6 000 M€ (including EIB), plus 1 500 M€ credit insurance, 200 M€ mutual
counter-guarantee fund, 20 000 M€ financial system, 20 M€ SOFID, 455 M€ Madeira refinancing. -/
def garantiasEstado136 (g : Garantias136) : Bool :=
  decide (g.geral + g.bei ≤ 6000000000 * euro) && decide (g.seguroCredito ≤ 1500000000 * euro) &&
  decide (g.contragarantia ≤ 200000000 * euro) && decide (g.sistemaFinanceiro ≤ 20000000000 * euro) &&
  decide (g.sofid ≤ 20000000 * euro) && decide (g.madeira ≤ 455000000 * euro)

/-- Source: Lei 114/2017 [corpo] art. 136 n.º 5 (vigor 1900-01-01). Guarantees by other public-law legal persons: net
annual flows up to 500 000 000 €. -/
def garantiasOutrasPessoas136 (fluxo : Cents) : Bool := decide (fluxo ≤ 500000000 * euro)

/-- Source: Lei 114/2017 [corpo] art. 136 n.º 6 (vigor 1900-01-01). IGFSS guarantees for IPSS cooperation: up to
49 000 000 €. -/
def garantiasIGFSS136 (montante : Cents) : Bool := decide (montante ≤ 49000000 * euro)

/-- EIB guarantees eat into the general ceiling (n.º 4): with 6 000 M€ of general guarantees no EIB guarantee fits. -/
theorem bei_dentro_do_n1 (g : Garantias136) (h : g.geral = 6000000000 * euro) (hb : 0 < g.bei) :
    garantiasEstado136 g = false := by
  simp [garantiasEstado136, h, euro]; simp only [Cents] at *; omega

/-! ## Arts. 137 and 138 -/

/-- Budget headings of art. 137 n.º 1. -/
inductive Rubrica where
  | transferenciasCorrentes | transferenciasCapital | subsidios | ativosFinanceiros | outrasDespesasCorrentes | outra
  deriving DecidableEq, Repr

/-- Source: Lei 114/2017 [corpo] art. 137 n.º 1, art. 138 n.º 1 (vigor 1900-01-01). Common conditions: payment by
2019-02-15, obligation constituted by 2018-12-31 and the amount known or estimable on that date. -/
def condicoesSaldo (pagamento obrigacao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ ⟨2019, 2, 15⟩) && decide (obrigacao ≤ ⟨2018, 12, 31⟩) && quantiaConhecida

/-- Source: Lei 114/2017 [corpo] art. 137 n.º 1 (vigor 1900-01-01). Chapter 60 balances usable for the five listed
headings under the common conditions. -/
def saldoCap60Utilizavel (r : Rubrica) (pagamento obrigacao : Date) (quantiaConhecida : Bool) : Bool :=
  r != .outra && condicoesSaldo pagamento obrigacao quantiaConhecida

/-- Source: Lei 114/2017 [corpo] art. 138 n.º 1 (vigor 1900-01-01). Chapter 70 balances: only current transfers inscribed
in the 2018 Budget. -/
def saldoCap70Utilizavel (r : Rubrica) (inscritaOE2018 : Bool) (pagamento obrigacao : Date) (quantiaConhecida : Bool) :
    Bool :=
  r == .transferenciasCorrentes && inscritaOE2018 && condicoesSaldo pagamento obrigacao quantiaConhecida

/-- Source: Lei 114/2017 [corpo] art. 137 n.º 2, art. 138 n.º 2 (vigor 1900-01-01). The special account must be closed by
2019-02-22. -/
def contaEncerradaAtempo (encerramento : Date) : Bool := decide (encerramento ≤ ⟨2019, 2, 22⟩)

/-- Chapter 70 use implies chapter 60 conditions on the same heading (art. 138 is the narrower rule). -/
theorem cap70_mais_estrito (r : Rubrica) (i : Bool) (p o : Date) (q : Bool) :
    saldoCap70Utilizavel r i p o q = true → saldoCap60Utilizavel r p o q = true := by
  cases r <;> simp [saldoCap70Utilizavel, saldoCap60Utilizavel] <;> intros <;> simp_all

/-- The account may stay open seven days after the last admissible payment. -/
theorem conta_sete_dias : Date.addDays ⟨2019, 2, 15⟩ 7 = ⟨2019, 2, 22⟩ := by decide

/-! ## Arts. 141, 142, 143, 144, 145, 147 -/

/-- Source: Lei 114/2017 [corpo] art. 141 n.º 1 (vigor 1900-01-01). Increase in direct global net borrowing: 10 200 000 000 €. -/
def limite141 : Cents := 10200000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 147 n.º 4 (vigor 1900-01-01). Extra net borrowing for secondary-market and
derivatives operations: 1 000 000 000 €, added to the art. 141 n.º 1 limit. -/
def limite147 : Cents := 1000000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 141 n.º 2, n.º 3 (vigor 1900-01-01). Net borrowing: State loans through IGCP plus the
debt of the entities of a) and b), counted only for debt owed to institutions outside central administration. -/
def endividamento141 (emprestimosEstado dividaEntidadesExterna : Cents) : Cents :=
  emprestimosEstado + dividaEntidadesExterna

/-- Source: Lei 114/2017 [corpo] art. 141 n.os 1, 4, 142 n.os 1 a), 2 and 147 n.os 3, 4 (vigor
1900-01-01). The borrowing for the Budget, with that of the IHRU (at most 50 000 000 €), is within
10 200 M€ plus the legal advance, and the one for the operations of art. 147 n.º 3 (`gestao147`)
within 1 000 M€.

`aumentoSemIHRU` and `gestao147` do not overlap, and neither includes `ihru`. -/
def endividamentoAutorizado (aumentoSemIHRU ihru gestao147 antecipacaoLegal : Cents) : Bool :=
  decide (ihru ≤ 50000000 * euro) &&
    decide (aumentoSemIHRU + ihru ≤ limite141 + antecipacaoLegal) && decide (gestao147 ≤ limite147)

/-- 10 700 M€ to execute the Budget are above the limit; 10 200 M€ and 500 M€ for art. 147 are not.
-/
example : endividamentoAutorizado (10700000000 * euro) 0 0 0 = false ∧
    endividamentoAutorizado (10200000000 * euro) 0 (500000000 * euro) 0 = true := by decide

/-- Source: Lei 114/2017 [corpo] art. 142 n.º 3 (vigor 1900-01-01). Urban-rehabilitation loans under n.º 1 b): maximum
maturity 30 years. -/
def prazoReabilitacao142 (anos : Nat) : Bool := decide (anos ≤ 30)

/-- Source: Lei 114/2017 [corpo] art. 143 n.º 1 a), b), c), n.º 2 (vigor 1900-01-01). Net issuance proceeds may not exceed
the art. 141 + 147 limits (with the advance of art. 141 n.º 4), plus amortizations in the year
(excluding those made by the FRDP with privatisation receipts), plus other debt-reducing operations.

The amounts come valued as b) and c) say: contract value at maturity, else expected market cost. -/
def tetoEmissao143 (antecipacaoLegal amortizacoes amortizacoesFRDPPrivatizacoes
    outrasReducoes : Cents) : Cents :=
  limite141 + antecipacaoLegal + limite147 +
    (amortizacoes - amortizacoesFRDPPrivatizacoes) + outrasReducoes

/-- Source: Lei 114/2017 [corpo] art. 143 n.º 1, n.º 3 (vigor 1900-01-01). An issuance is authorized when within the
ceiling and with a term of at most 50 years. -/
def emissaoAutorizada143 (produtoLiquido antecipacaoLegal amortizacoes frdp outras : Cents)
    (prazoAnos : Nat) : Bool :=
  decide (produtoLiquido ≤ tetoEmissao143 antecipacaoLegal amortizacoes frdp outras) &&
    decide (prazoAnos ≤ 50)

/-- Source: Lei 114/2017 [corpo] art. 144 n.º 1, n.º 2 (vigor 1900-01-01). Unhedged exposure in non-euro currencies at
most 15 % of total direct State debt. -/
def exposicaoCambial144 (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (100 * exposicaoNaoCoberta ≤ 15 * dividaDireta)

/-- Source: Lei 114/2017 [corpo] art. 145 (vigor 1900-01-01). Outstanding floating debt at most 20 000 000 000 € at each
moment. -/
def dividaFlutuante145 (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ 20000000000 * euro)

/-- The art. 143 issuance ceiling with no advance, amortizations or reductions is the combined 141 +
147 limit, 11 200 M€. -/
theorem teto143_minimo : tetoEmissao143 0 0 0 0 = 11200000000 * euro := by decide

/-- A legal advance of 500 M€ raises it to 11 700 M€. -/
example : tetoEmissao143 (500000000 * euro) 0 0 0 = 11700000000 * euro := by decide

/-- Amortizations funded by privatisations through the FRDP add nothing to the ceiling. -/
theorem frdp_nao_conta (antecipacao a o : Cents) :
    tetoEmissao143 antecipacao a a o = tetoEmissao143 antecipacao 0 0 o := by
  simp [tetoEmissao143]

/-! ## Arts. 149 and 150 -/

/-- Source: Lei 114/2017 [corpo] art. 149 (vigor 1900-01-01). IAPMEI balances carried to 2018 for the fire support
system: at most 100 000 000 € and at most the balance itself. -/
def afetacaoIAPMEI149 (afetado saldo : Cents) : Bool :=
  decide (0 ≤ afetado) && decide (afetado ≤ saldo) && decide (afetado ≤ 100000000 * euro)

/-- Source: Lei 114/2017 [corpo] art. 150 (vigor 1900-01-01). Portugal 2020 calls for fire-affected regions: total
allocation up to 80 000 000 €. -/
def dotacaoConcursos150 (dotacao : Cents) : Bool := decide (dotacao ≤ 80000000 * euro)

/-! ## Art. 153 -/

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 1 (vigor 1900-01-01). In 2018 the DL 124/2006 art. 15 n.º 2 works run until
15 March, whether or not a PMDFCI is approved. -/
def trabalhosAtempo153 (conclusao : Date) : Bool := decide (conclusao ≤ ⟨2018, 3, 15⟩)

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 2 (vigor 1900-01-01). In 2018 the DL 124/2006 art. 38 coimas are doubled:
the frame `(minimo, maximo)` of that article (an input) becomes `(2·minimo, 2·maximo)` for infractions in 2018. -/
def molduraCoima153 (minimo maximo : Cents) (ano : Nat) : Cents × Cents :=
  if ano = 2018 then (2 * minimo, 2 * maximo) else (minimo, maximo)

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 3 (vigor 1900-01-01). Last day of the owner to answer:
five working days after the communication. -/
def fimResposta153 (comunicacao : Date) : Date :=
  Date.ofDays (cpaEnd calendario false comunicacao.toDays 5)

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 3 (vigor 1900-01-01). The municipality may substitute
an owner in breach after communication and, when there is no answer within five days, a notice
posted on site. -/
def substituicaoPermitida153 (emIncumprimento : Bool) (comunicacao atuacao : Date)
    (respondeu avisoAfixado : Bool) : Bool :=
  emIncumprimento && !respondeu && avisoAfixado && decide (fimResposta153 comunicacao < atuacao)

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 3 (vigor 1900-01-01). The other reading: an owner in
breach who answered is substituted too, without the notice. -/
def substituicaoPermitida153Alt (emIncumprimento : Bool) (comunicacao atuacao : Date)
    (respondeu avisoAfixado : Bool) : Bool :=
  emIncumprimento && decide (comunicacao ≤ atuacao) &&
    (respondeu || (avisoAfixado && decide (fimResposta153 comunicacao < atuacao)))

/-- Communication on Monday, 16 April 2018: the last day to answer is the 23rd. -/
example : [⟨2018, 4, 23⟩, ⟨2018, 4, 24⟩].map
      (substituicaoPermitida153 true ⟨2018, 4, 16⟩ · false true) = [false, true] ∧
    substituicaoPermitida153 true ⟨2018, 4, 16⟩ ⟨2018, 4, 24⟩ true false = false ∧
    substituicaoPermitida153Alt true ⟨2018, 4, 16⟩ ⟨2018, 4, 24⟩ true false = true := by
  decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 3, n.º 6, n.º 7 (vigor 1900-01-01). On the day `hoje`,
a municipality is in breach when the fuel management works were not all done by 31 May 2018, or its
PMDFCI was not approved or updated by 31 March 2018, and that day has passed. -/
def incumprimento153 (hoje : Date) (trabalhosConcluidos pmdfci : Option Date) : Bool :=
  emFalta (passaFim ⟨2018, 5, 31⟩) hoje trabalhosConcluidos ||
    emFalta (passaFim ⟨2018, 3, 31⟩) hoje pmdfci

/-- 31 May 2018 was Corpo de Deus: works finished on 1 June are in time. Nothing is missing on 1
March. -/
example : incumprimento153 ⟨2018, 6, 4⟩ (some ⟨2018, 6, 1⟩) (some ⟨2018, 3, 30⟩) = false ∧
    incumprimento153 ⟨2018, 3, 1⟩ none none = false ∧
    incumprimento153 ⟨2018, 6, 2⟩ none (some ⟨2018, 3, 30⟩) = true := by
  decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 7 (vigor 1900-01-01). On breach, 20 % of the monthly twelfth of FEF current
transfers is retained in the following month (exact, 10⁻⁵ cent). -/
def retencaoFEF153 (duodecimoFEF : Cents) (incumpriu : Bool) : Int :=
  if incumpriu then scaled duodecimoFEF 20000 else 0

/-- Source: Lei 114/2017 [corpo] art. 153 n.º 7 (vigor 1900-01-01). Month of the retention: the month after the breach. -/
def mesRetencao153 (mesIncumprimento : Nat × Nat) : Nat × Nat := mesSeguinte mesIncumprimento

/-- The coima frame is doubled only for 2018; elsewhere it is unchanged. -/
theorem coima_so_2018 (a b : Cents) (y : Nat) (h : y ≠ 2018) : molduraCoima153 a b y = (a, b) := by
  simp [molduraCoima153, h]

/-- A municipality that misses the PMDFCI deadline (31 March) is in breach in April, retained in May 2018. -/
theorem pmdfci_tardio :
    incumprimento153 ⟨2018, 4, 2⟩ none (some ⟨2018, 4, 2⟩) = true ∧
      mesRetencao153 (2018, 4) = (2018, 5) := by
  decide +kernel

/-! ## Art. 154 -/

/-- Source: Lei 114/2017 [corpo] art. 154 n.º 1, n.º 5 (vigor 1900-01-01). A FAM loan may be granted in 2018 to a
municipality covered by RCM 101-B/2017 or 148/2017, exclusively for support to non-permanent homes damaged by the fires,
after approval of the municipal regulation and a favourable CCDR opinion. -/
def emprestimoElegivel154 (ano : Nat) (abrangidoRCM exclusivoHabitacaoNaoPermanente regulamentoAprovado
    parecerCCDRFavoravel : Bool) : Bool :=
  ano == 2018 && abrangidoRCM && exclusivoHabitacaoNaoPermanente && regulamentoAprovado && parecerCCDRFavoravel

/-- Source: Lei 114/2017 [corpo] art. 154 n.º 3 (vigor 1900-01-01). Loan terms: at most 20 years, a two-year grace period,
half-yearly amortizations, and a rate not above the Republic's borrowing cost for an equivalent term plus 0,15 %. -/
def condicoesEmprestimo154 (prazoAnos carenciaAnos amortizacoesPorAno : Nat) (taxa custoRepublica : Rate) : Bool :=
  decide (prazoAnos ≤ 20) && carenciaAnos == 2 && amortizacoesPorAno == 2 && decide (taxa ≤ custoRepublica + 150)

/-- Number of half-yearly amortizations of a loan with the given term, the two-year grace period
being read as part of that term. -/
def numeroAmortizacoes154 (prazoAnos : Nat) : Nat := 2 * (prazoAnos - 2)

/-- A loan at the maximum term has 36 half-yearly amortizations, and at most 36 in any admissible loan. -/
theorem amortizacoes154_max (p c a : Nat) (t r : Rate) (h : condicoesEmprestimo154 p c a t r = true) :
    numeroAmortizacoes154 p ≤ 36 := by
  simp [condicoesEmprestimo154] at h
  simp [numeroAmortizacoes154]; omega

/-- Source: Lei 114/2017 [corpo] art. 154 n.º 7 (vigor 1900-01-01). DGTF loans to the FAM for this purpose: at most
10 000 000 €. -/
def dotacaoFAM154 (montante : Cents) : Bool := decide (montante ≤ 10000000 * euro)

/-! ## Art. 155 -/

/-- Source: Lei 114/2017 [corpo] art. 155 n.º 3 a) i) to v), b) i) to iii) (vigor 2018-01-01).
Values for 2018 of the
quantified measures: equipment 10 M€ (of 20 M€ over two years), PPE 10 M€, GIPS 5 M€, GAUF 1 M€, communications 10 M€,
100 sapper teams 10 M€, sapper equipment 2,5 M€, pastoralism 2 M€ (of 5 M€ over three years). -/
def medidas2018_155 : List Cents :=
  [10000000 * euro, 10000000 * euro, 5000000 * euro, 1000000 * euro, 10000000 * euro,
   10000000 * euro, 2500000 * euro, 2000000 * euro]

/-- Source: Lei 114/2017 [corpo] art. 155 n.º 3 a) i), b) iii) (vigor 2018-01-01). Multi-year totals
and their 2018
instalments: (20 M€, 10 M€) and (5 M€, 2 M€). -/
def plurianuais155 : List (Cents × Cents) := [(20000000 * euro, 10000000 * euro), (5000000 * euro, 2000000 * euro)]

/-- Source: Lei 114/2017 [corpo] art. 155 n.º 4 (vigor 2018-01-01). Centralised appropriation: the
sum of the quantified
measures for 2018. -/
def dotacaoCentralizada155 : Cents := medidas2018_155.foldl (· + ·) 0

/-- Source: Lei 114/2017 [corpo] art. 155 n.º 5 (vigor 2018-01-01). When a measure is already funded
in the executing
service's budget or by EU funds, the centralised appropriation covers only the difference. -/
def recursoDotacao155 (valorMedida outroFinanciamento : Cents) : Cents := max (valorMedida - outroFinanciamento) 0

/-- The 2018 quantified measures add up to 50 500 000 €. -/
theorem dotacao155_total : dotacaoCentralizada155 = 50500000 * euro := by decide

/-- Each 2018 instalment is at most half the multi-year total. -/
theorem plurianuais155_metade : plurianuais155.all (fun p => decide (2 * p.2 ≤ p.1)) = true := by decide

/-! ## Art. 157 -/

/-- Source: Lei 114/2017 [corpo] art. 157 n.º 2 (vigor 1900-01-01). Reference budget of art. 4 n.º 2 Lei 94/2015 for
2018: 26 151 049,08 €. -/
def orcamentoReferencia157 : Cents := 2615104908

/-- Source: Lei 114/2017 [corpo] art. 157 n.º 3 (vigor 1900-01-01). The 2018 funding of each fire-brigade association is
the art. 4 Lei 94/2015 formula result (an input) clamped between the 2017 amount and the 2017 amount plus 2,07 % (floor to
the cent for the upper bound). -/
def financiamento157 (formula f2017 : Cents) : Cents :=
  max f2017 (min formula (f2017 + f2017 * 2070 / 100000))

/-- Source: Lei 114/2017 [corpo] art. 157 n.º 4 (vigor 1900-01-01). Supplementary transfer to an association whose
funding fell in 2017: exactly the decrease. -/
def suplementar157 (f2016 f2017 : Cents) : Cents := max (f2016 - f2017) 0

/-- Source: Lei 114/2017 [corpo] art. 157 n.º 4 (vigor 1900-01-01). The "exact measure" rule and the 560 582,59 € total
can both hold only when the decreases sum to at most that total. -/
def suplementarCabe157 (diminuicoes : List Cents) : Bool :=
  decide (diminuicoes.foldl (· + ·) 0 ≤ 56058259)

/-- The 2018 funding never falls below 2017 and never rises by more than 2,07 %. -/
theorem financiamento157_banda (x f : Cents) (h : 0 ≤ f) :
    f ≤ financiamento157 x f ∧ 100000 * (financiamento157 x f - f) ≤ 2070 * f := by
  simp only [financiamento157, Cents] at *; omega

/-- The clamp is monotone in the formula result. -/
theorem financiamento157_monotono (x y f : Cents) (h : x ≤ y) : financiamento157 x f ≤ financiamento157 y f := by
  simp only [financiamento157, Cents] at *; omega

/-! ## Art. 162 -/

/-- Source: Lei 114/2017 [corpo] art. 162 (vigor 1900-01-01). In 2018 a major intervention in a GNR post or PSP station
under Lei 10/2017 complies when its functional programme includes a victim-support room if the facility still lacks one. -/
def intervencaoConforme162 (ano : Nat) (intervencaoDeFundo salaEmFalta programaIncluiSala : Bool) : Bool :=
  !(ano == 2018 && intervencaoDeFundo && salaEmFalta) || programaIncluiSala

/-- Source: Lei 114/2017 [corpo] art. 162 (vigor 1900-01-01). Target: 49 new victim-support rooms by 2021. -/
def metaSalas162 (novasSalasAte2021 : Nat) : Bool := decide (49 ≤ novasSalasAte2021)

end Law.Acts.Lei_114_2017.P030
