import Law.Common
import Law.SegSocial.Rates

/-!
# Lei n.º 110/2009 and the Código dos Regimes Contributivos in its annex — batch 001

Unqualified articles below are those of the Code (ctx `anexo`).

## Formalized
* decreto art. 3-A (bank workers); anexo arts. 23-B (August), 29 (notice of admission), 36 (other notices),
  40 (monthly declaration), 42 (duty to pay and withhold), 45 (conventional bases), 46, 46-A, 47 (what is in the
  contribution base), 52 (earmarking), 55-A (excessive turnover), 63, 64, 66 (members of corporate bodies),
  76, 77, 78 (professional sportspeople), 82, 83-C (hourly conventional base), 91-A (public employees),
  98 (fishing), 103, 104 (clawback of contribution waivers). No article of the batch is triaged.
  Art. 43 (payment window), which is not in the batch, is encoded because art. 42 needs a due date.

## Modelling choices
* Money is integer cents. A percentage of money is kept exact in units of 10⁻⁵ cent ("scaled"); a value that needs
  another division is a `Frac`. None of these articles gives a rounding rule.
* IAS, the limits of the CIRS, the sector indicator and the scale of art. 55-A n.º 6 are parameters: the first three
  are fixed elsewhere and the scale is left to a decreto regulamentar.
* Judgments of fact or law ("adequada", "razões excepcionais", "importância") are `Bool` inputs.
* Contraordenações are returned as a class (`Gravidade`); the amounts are those of art. 233. "Cumprida = none" means
  never fulfilled, judged after the mitigating window has closed.
* "24 meses" is counted by calendar months, same day number (clamped to the end of the month), end day included.

## Readings
* Art. 36 n.º 5: "nos 10 dias subsequentes" is counted in calendar days, against the "10 dias úteis" of n.º 3.
* Art. 40 n.ºs 8–10: silence is acceptance of the system's values, so "falta de declaração" (n.º 10) is read as: the
  system had no values for the worker and the employer never declared any.
* Art. 40 as worded by DL 127/2025, whose art. 5 phases the model in during 2026 (it binds every employer from 1 January
  2027); the transition itself is not encoded.
* Art. 55-A n.ºs 8–9 ("o disposto no presente artigo não se aplica"): excluded contracts count neither in the base nor in
  the weight of fixed-term hiring.
* Art. 46 n.º 2 t): the passe-social limit and employer-provided transport are read as two alternative exclusions, both
  subject to "carácter geral". Read word for word, "não se traduzam ... ou ... excedam" would bring in every payment
  that is not employer transport, and the passe-social limit would have no use for such payments.
* Art. 46-A n.º 1 c): whether "não se encontre sob o regime de isenção" qualifies only the 24-hour alternative or both
  is a parameter (`uso24_leituras`).
* Art. 46-A n.º 3 exempts "os casos previstos no número anterior"; whether it also helps a car that qualifies under
  n.º 1 is a parameter (`exclusao_leituras`).
* Art. 76 n.º 3: the final proviso on early payment of capital is applied to every kind of insurance listed.
* Art. 104: whether the terminated contract must itself have had a waiver is a parameter.

## Observations (consequences of the rules, not errors in them)
* `um_centimo_de_remuneracao`: an unpaid pensioner-manager of a company is outside the regime, but any remuneration
  below the IAS gives a base of one full IAS when the pension is below the IAS.
* `rendimento_igual_ao_IAS`: art. 64 needs other income above the IAS, art. 66 n.º 2 only a base of at least the IAS;
  at exactly the IAS an unpaid member is inside the regime with base zero.
* `atrasar_despedimento`: dismissal after the 24 months of art. 103 n.º 2 avoids the clawback but not art. 104.

## Findings
None.

## Text note
Art. 46 n.º 4 speaks of alínea p) "do número anterior", which n.º 3 no longer lists. Lei 83-C/2013 [decreto] art. 171
rewrote n.º 4 as "do n.º 2, o limite legal previsto pode ser acrescido", and Lei 82-B/2014 art. 175 left n.º 4 unchanged
("4 - ..."); the consolidated text still shows the older wording. The definitions here are the same under both, because
the limit of each prestação is an input.

## Left out
* Art. 29 n.º 8, art. 55-A n.ºs 11–13 (duties between services, regulation, destination of the revenue); art. 48
  (values excluded from the base), which applies on top of art. 46; the 2011–2013 phasing-in of art. 277.
* Art. 42 n.º 3 applies "sem prejuízo" of the RGIT offences, which are not repeated here.
-/

namespace Law.Acts.Lei_110_2009.P001

open Law.SegSocial.Rates (Row Scope)

/-! ## Shared helpers -/

/-- `omega` after unfolding the money and rate abbreviations, which it does not see through. -/
local macro "comega" : tactic => `(tactic| ((try unfold Cents at *); (try unfold Rate at *); omega))

/-- An exact fraction of cents. -/
structure Frac where
  num : Int
  den : Int
  deriving DecidableEq, Repr

/-- The date `n` calendar months later, same day number, clamped to the end of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Day `dia` of the month after month `m` of year `y`. -/
def mesSeguinte (y m dia : Nat) : Date := if m = 12 then ⟨y + 1, 1, dia⟩ else ⟨y, m + 1, dia⟩

/-- Last day of a period of `n` days that starts the day after `d` and counts only days with `conta`.
The first argument bounds the number of calendar days examined. -/
def nthDia (conta : Date → Bool) : Nat → Nat → Date → Date
  | 0, _, d => d
  | _ + 1, 0, d => d
  | f + 1, n + 1, d =>
    let d' := d.addDays 1
    if conta d' then nthDia conta f n d' else nthDia conta f (n + 1) d'

/-- The classes of contraordenação of the Code. -/
inductive Gravidade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Pattern shared by arts. 36, 40 and 42: no breach up to `termo`; leve if fulfilled within `janela` days after it;
grave otherwise. -/
def porAtraso (termo : Date) (janela : Nat) (cumprida : Option Date) : Option Gravidade :=
  match cumprida with
  | some d => if d ≤ termo then none else if d ≤ termo.addDays janela then some .leve else some .grave
  | none => some .grave

/-! ## Decreto art. 3-A — bank workers -/

/-- Protection of the bank workers: parentalidade and velhice (n.º 1), doença profissional and desemprego (n.º 2). -/
def ambitoBancarios : Scope := ⟨false, true, true, true, false, true, false⟩

/-- Source: Lei 110/2009 [decreto] art. 3-A n.ºs 1–2 (vigor 2011-01-01). Who is integrated: bank workers on active
service, enrolled in the Caixa de Abono de Família dos Empregados Bancários and covered by the substitutive regime of a
collective instrument in force in the sector; the result is the protected scope. -/
def integracaoBancario (noActivo inscritoCAFEB regimeSubstitutivoIRCT : Bool) : Option Scope :=
  if noActivo && inscritoCAFEB && regimeSubstitutivoIRCT then some ambitoBancarios else none

/-- Source: Lei 110/2009 [decreto] art. 3-A n.ºs 3–4 (vigor 2011-01-01). Rate of the integrated bank workers: 26,6 %
(23,6 + 3), or 25,4 % (22,4 + 3) when the employer is a non-profit entity. -/
def taxaBancarios (semFinsLucrativos : Bool) : Row :=
  if semFinsLucrativos then ⟨"3-A.4", ambitoBancarios, 25400, 22400, 3000⟩
  else ⟨"3-A.3", ambitoBancarios, 26600, 23600, 3000⟩

/-- Both rates add up. -/
theorem taxaBancarios_soma (s : Bool) :
    (taxaBancarios s).employer + (taxaBancarios s).worker = (taxaBancarios s).global := by
  cases s <;> decide

open Law.SegSocial.Rates in
/-- The 26,6 % rate is the sum of the costs of its four eventualidades under each of the cost vectors that
`Law.SegSocial.Rates` fitted to the other reduced-scope rates of the Code, with the same rounding reading. -/
theorem taxaBancarios_modelo_de_custo :
    halfUp (ambitoBancarios.cost cHalf) (taxaBancarios false).global = true ∧
    trunc (ambitoBancarios.cost cTrunc) (taxaBancarios false).global = true ∧
    ceil (ambitoBancarios.cost cCeil) (taxaBancarios false).global = true := by decide

/-! ## Art. 23-B — August -/

/-- The kinds of deadline art. 23-B tells apart. -/
inductive Obrigacao
  | comunicacaoAdmissao   -- the deadlines of art. 29 n.º 2
  | confirmacaoDeclaracao -- acceptance or confirmation under art. 40
  | outra                 -- any other contributory obligation, or regularization of debt
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 23-B n.ºs 1–2 (vigor 2026-01-01). Last day to comply without surcharge or penalty
when the deadline falls in August: 31 August (business day or not); 25 August for the confirmation of the monthly
declaration; no extension for the notice of admission. Deadlines in other months are untouched. -/
def prazoAgosto (o : Obrigacao) (termo : Date) : Date :=
  if termo.m = 8 then
    match o with
    | .comunicacaoAdmissao => termo
    | .confirmacaoDeclaracao => ⟨termo.y, 8, 25⟩
    | .outra => ⟨termo.y, 8, 31⟩
  else termo

/-- Source: Lei 110/2009 [anexo] art. 23-B n.º 3 (vigor 2026-01-01). Last day of a period of `dias` days in an
inspection procedure, starting the day after `inicio`: the days of August are not counted. -/
def prazoFiscalizacao (inicio : Date) (dias : Nat) : Date :=
  nthDia (fun d => d.m != 8) (dias + 31 * (dias / 334 + 2)) dias inicio

/-- Ten days from 28 July 2026: three run in July, seven in September. -/
example : prazoFiscalizacao ⟨2026, 7, 28⟩ 10 = ⟨2026, 9, 7⟩ := by decide +kernel

/-- The extension never shortens a deadline (the confirmation deadline being day 20, art. 40 n.º 8). -/
theorem prazoAgosto_nunca_antecipa (o : Obrigacao) (t : Date) (hd : t.d ≤ 31)
    (hc : o = .confirmacaoDeclaracao → t.d ≤ 25) : t ≤ prazoAgosto o t := by
  show t.key ≤ (prazoAgosto o t).key
  unfold prazoAgosto
  by_cases h : t.m = 8
  · cases o <;> simp [h, Date.key] at hc ⊢ <;> omega
  · simp [h]

/-! ## Art. 29 — notice of admission -/

/-- Minutes in "vinte e quatro horas". -/
def h24 : Int := 24 * 60

/-- Source: Lei 110/2009 [anexo] art. 29 n.º 2 (vigor 2026-01-01). Latest moment for the notice, in minutes after the
worker starts: the start itself; or 24 hours later when, for exceptional and duly justified reasons linked to very short
contracts or shift work, the notice could not be given before the start. -/
def limiteAdmissao (muitoCurtaOuTurnos razoesExcepcionaisFundamentadas : Bool) : Int :=
  if muitoCurtaOuTurnos && razoesExcepcionaisFundamentadas then h24 else 0

/-- Source: Lei 110/2009 [anexo] art. 29 n.ºs 1, 3, 7 (vigor 2026-01-01). Class of the breach. `comunicada` is the moment
(minutes after the start) of a notice made through Segurança Social Direta with all the elements of n.º 3 (NISS, type of
contract, permanent remuneration, others needed), `none` if never made: leve within 24 hours after the deadline, muito
grave in every other case. -/
def gravidadeAdmissao (limite : Int) (comunicada : Option Int) : Option Gravidade :=
  match comunicada with
  | some t => if t ≤ limite then none else if t ≤ limite + h24 then some .leve else some .muitoGrave
  | none => some .muitoGrave

/-- First day of the third month before the month of `v`. -/
def primeiroDiaTerceiroMesAnterior (v : Date) : Date :=
  let k := v.y * 12 + (v.m - 1) - 3
  ⟨k / 12, k % 12 + 1, 1⟩

/-- Source: Lei 110/2009 [anexo] art. 29 n.ºs 4–6 (vigor 2026-01-01). Date on which work is taken to have started when the
admission was not communicated: the proven date, if there is proof; else the date the sickness or unemployment benefits
began (`prestacoesDesde`), if the worker is receiving them; else the first day of the third month before the month in
which the failure was verified. -/
def inicioPresumido (verificacao : Date) (prestacoesDesde provado : Option Date) : Date :=
  match provado, prestacoesDesde with
  | some d, _ => d
  | none, some d => d
  | none, none => primeiroDiaTerceiroMesAnterior verificacao

/-- Source: Lei 110/2009 [anexo] art. 29 n.º 5 (vigor 2026-01-01). Amount of undue sickness or unemployment benefits for
whose return the employer is jointly liable: all of it, if it did not communicate the admission of a worker who was
receiving them. -/
def responsabilidadePrestacoes (faltouComunicacao recebiaPrestacoes : Bool) (indevido : Cents) : Cents :=
  if faltouComunicacao && recebiaPrestacoes then indevido else 0

/-- The general presumption always gives the first day of a month, exactly three calendar months before the month of the
verification, across the turn of the year too: the employer owes at least two full months plus the days elapsed. -/
theorem presuncao_geral_recua (v : Date) (hy : 1 ≤ v.y) (hm : 1 ≤ v.m ∧ v.m ≤ 12) :
    let p := primeiroDiaTerceiroMesAnterior v
    p.d = 1 ∧ p.y * 12 + p.m + 3 = v.y * 12 + v.m := by
  simp only [primeiroDiaTerceiroMesAnterior]
  exact ⟨trivial, by omega⟩

/-- For a worker on benefits, the special presumption is the milder one for the employer exactly when the benefits began
after the first day of the third month before. -/
theorem presuncao_especial_mais_curta (v p : Date) :
    inicioPresumido v none none < inicioPresumido v (some p) none ↔ primeiroDiaTerceiroMesAnterior v < p :=
  Iff.rfl

/-- The same notice, between 24 and 48 hours after the start, is muito grave under the ordinary deadline and leve under
the exceptional one; before 24 hours it is leve and no breach. -/
theorem admissao_efeito_da_excepcao (t : Int) (h0 : 0 < t) (h48 : t ≤ 2 * h24) :
    (gravidadeAdmissao (limiteAdmissao false false) (some t),
     gravidadeAdmissao (limiteAdmissao true true) (some t)) =
    if t ≤ h24 then (some .leve, none) else (some .muitoGrave, some .leve) := by
  have a : ¬ t ≤ 0 := by omega
  by_cases h : t ≤ h24
  · simp [gravidadeAdmissao, limiteAdmissao, a, h]
  · have : t ≤ h24 + h24 := by omega
    simp [gravidadeAdmissao, limiteAdmissao, a, h, this]

/-! ## Art. 36 — other mandatory notices -/

/-- Source: Lei 110/2009 [anexo] art. 36 n.ºs 1, 2, 4 (vigor 1900-01-01). Change of the employer's identification or
establishments, or start, suspension or end of activity: the notice counts as given if made to social security or to the
tax administration, or if the data can be obtained ex officio; otherwise the breach is leve. -/
def gravidadeAlteracao (comunicadaSS comunicadaAF obtenivelOficiosamente : Bool) : Option Gravidade :=
  if comunicadaSS || comunicadaAF || obtenivelOficiosamente then none else some .leve

/-- Source: Lei 110/2009 [anexo] art. 36 n.º 3 (vigor 1900-01-01). When the employer is notified to present the elements
(they cannot be obtained ex officio, or raise doubts), the last day to do so: 10 business days after the notification.
`util` is the calendar of business days. -/
def prazoElementos (util : Date → Bool) (obteniveisOficiosamente suscitamDuvidas : Bool) (notificacao : Date) :
    Option Date :=
  if !obteniveisOficiosamente || suscitamDuvidas then some (nthDia util 60 10 notificacao) else none

/-- Source: Lei 110/2009 [anexo] art. 36 n.º 5 (vigor 1900-01-01). Breach of n.º 3: leve if the elements are presented in
the 10 (calendar) days after the deadline, grave otherwise. -/
def gravidadeElementos (termo : Date) (apresentados : Option Date) : Option Gravidade := porAtraso termo 10 apresentados

/-! ## Art. 40 — monthly declaration of remunerations -/

/-- Source: Lei 110/2009 [anexo] art. 40 n.º 8 (vigor 2026-01-01). Last day to confirm the values of month `m` of year `y`:
day 20 of the following month, moved to 25 August by art. 23-B n.º 2 when that month is August. -/
def prazoConfirmacao (y m : Nat) : Date := prazoAgosto .confirmacaoDeclaracao (mesSeguinte y m 20)

/-- One worker-month. `apurado`: value the system computed from the permanent remuneration declared before (`none` if it
has none). `declarado`: value the employer confirmed or substituted, with the date. `devido`: the correct value. -/
structure MesDeclaracao where
  ano : Nat
  mes : Nat
  apurado : Option Cents
  declarado : Option (Cents × Date)
  devido : Cents

/-- Source: Lei 110/2009 [anexo] art. 40 n.ºs 1, 7–9 (vigor 2026-01-01). Value registered for the worker at the end of the
deadline: the one the employer declared in time; otherwise (silence is acceptance) the one computed by the system. -/
def MesDeclaracao.registado (x : MesDeclaracao) : Option Cents :=
  match x.declarado with
  | some (v, d) => if d ≤ prazoConfirmacao x.ano x.mes then some v else x.apurado
  | none => x.apurado

/-- Source: Lei 110/2009 [anexo] art. 40 n.ºs 10–11 (vigor 2026-01-01). Class of the breach. Muito grave: no declaration at
all for the worker (nothing computed by the system, nothing declared). Otherwise, if the value registered at the deadline
differs from the one due: leve when corrected (`corrigido`) in the 60 days after the deadline, grave otherwise. -/
def MesDeclaracao.gravidade (x : MesDeclaracao) (corrigido : Option Date) : Option Gravidade :=
  if x.apurado = none ∧ x.declarado = none then some .muitoGrave
  else if x.registado = some x.devido then none
  else porAtraso (prazoConfirmacao x.ano x.mes) 60 corrigido

/-- Once the system has a value for the worker, silence is never the muito grave breach of n.º 10: it is no breach if the
value is right, and at most grave if it is wrong, however large the difference. -/
theorem silencio_nunca_muito_grave (x : MesDeclaracao) (c : Option Date) (h : x.apurado ≠ none) :
    x.gravidade c ≠ some .muitoGrave := by
  unfold MesDeclaracao.gravidade porAtraso
  simp only [h, false_and, if_false]
  split
  · simp
  · split
    · split
      · simp
      · split <;> simp
    · simp

/-! ## Art. 42 — responsibility for the payment -/

/-- Source: Lei 110/2009 [anexo] art. 43 (vigor 2026-01-01). Payment window for the contributions of month `m` of year `y`:
from day 1 to day 25 of the following month; the end moves to 31 August under art. 23-B n.º 1. -/
def janelaPagamento (y m : Nat) : Date × Date := (mesSeguinte y m 1, prazoAgosto .outra (mesSeguinte y m 25))

/-- What an employer withholds and pays for one worker, scaled (10⁻⁵ cent). -/
structure Entrega where
  contribuicao : Int
  quotizacao : Int
  liquidoTrabalhador : Int
  total : Int
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 42 n.ºs 1–2 (vigor 1900-01-01). The employer withholds the worker's quotização from the
remuneration and delivers it with its own contribution; it is responsible for the whole. `base` is the contribution base,
`remuneracao` the pay it is withheld from, the rates are in milli-percent. -/
def entrega (remuneracao base : Cents) (taxaEmpregador taxaTrabalhador : Rate) : Entrega where
  contribuicao := base * taxaEmpregador
  quotizacao := base * taxaTrabalhador
  liquidoTrabalhador := remuneracao * 100000 - base * taxaTrabalhador
  total := base * taxaEmpregador + base * taxaTrabalhador

/-- Source: Lei 110/2009 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Failure to withhold or pay: leve if done in the 30 days
after the deadline, grave otherwise (without prejudice to the RGIT). -/
def gravidadePagamento (y m : Nat) (pago : Option Date) : Option Gravidade := porAtraso (janelaPagamento y m).2 30 pago

/-- The deadline to confirm the values is always before the deadline to pay on them, in August too. -/
theorem confirmar_antes_de_pagar (y m : Nat) : prazoConfirmacao y m < (janelaPagamento y m).2 := by
  show (prazoConfirmacao y m).key < (janelaPagamento y m).2.key
  unfold prazoConfirmacao janelaPagamento prazoAgosto mesSeguinte
  by_cases h : m = 12
  · simp [h, Date.key]
  · by_cases h8 : m + 1 = 8
    · simp [h, h8, Date.key]
    · simp [h, h8, Date.key]

/-! ## Art. 45 — conventional bases -/

/-- Source: Lei 110/2009 [anexo] art. 45 n.º 1 (vigor 1900-01-01). A conventional base is a multiple `num/den` of the IAS. -/
def baseConvencional (ias : Cents) (num den : Int) : Frac := ⟨ias * num, den⟩

/-- Source: Lei 110/2009 [anexo] art. 45 n.º 2 (vigor 1900-01-01). IAS used for conventional bases on day `d`, after an
update published on `publicacao`: the new value counts from the first day of the following month. -/
def iasParaBases (iasAntigo iasNovo : Cents) (publicacao d : Date) : Cents :=
  if mesSeguinte publicacao.y publicacao.m 1 ≤ d then iasNovo else iasAntigo

/-- The old base still applies on the day of publication, even if that is the first day of a month. -/
theorem ias_antigo_no_dia_da_publicacao (a n : Cents) (p : Date) (hd : p.d ≤ 31) :
    iasParaBases a n p p = a := by
  unfold iasParaBases
  have : ¬ (mesSeguinte p.y p.m 1 ≤ p) := by
    show ¬ ((mesSeguinte p.y p.m 1).key ≤ p.key)
    unfold mesSeguinte
    by_cases h : p.m = 12 <;> simp [h, Date.key] <;> omega
  simp [this]

/-! ## Art. 47 — regularity -/

/-- The elements of the definition of regularity. `intervaloMeses` is the time between two payments. -/
structure Atribuicao where
  direitoDoTrabalhador : Bool
  criteriosObjetivosGerais : Bool
  podeContarComRecebimento : Bool
  intervaloMeses : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 47 (vigor 2014-01-01). A prestação is regular when it is a right of the worker, laid
down beforehand by objective and general criteria (conditional ones included) so that the worker can count on it, and is
granted at intervals of five years or less. -/
def Atribuicao.regular (a : Atribuicao) : Bool :=
  a.direitoDoTrabalhador && a.criteriosObjetivosGerais && a.podeContarComRecebimento && decide (a.intervaloMeses ≤ 60)

/-! ## Art. 46-A — personal use of a car -/

/-- Content of the written agreement between worker and employer about the car. -/
structure AcordoViatura where
  escrito : Bool
  afectacaoPermanenteConcreta : Bool
  encargosIntegraisEmpregador : Bool
  mencaoFinsPessoais : Bool
  mencao24Horas : Bool
  isencaoHorario : Bool
  usoDescansoSemanal : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 46-A n.º 1 (vigor 2011-01-01). Personal use under n.º 1: written agreement with a) a
specific car permanently assigned, b) all costs borne by the employer, c) express mention of personal use or of use 24
hours a day, the worker not being exempt from a fixed schedule. `isencaoSoNas24h`: the last condition qualifies only the
24-hour alternative. -/
def usoPessoalN1 (isencaoSoNas24h : Bool) (a : AcordoViatura) : Bool :=
  a.escrito && a.afectacaoPermanenteConcreta && a.encargosIntegraisEmpregador &&
  (if isencaoSoNas24h then a.mencaoFinsPessoais || (a.mencao24Horas && !a.isencaoHorario)
   else (a.mencaoFinsPessoais || a.mencao24Horas) && !a.isencaoHorario)

/-- Source: Lei 110/2009 [anexo] art. 46-A n.º 2 (vigor 2011-01-01). Personal use under n.º 2: written agreement assigning a
specific car permanently, with express possibility of use on weekly rest days. -/
def usoPessoalN2 (a : AcordoViatura) : Bool := a.escrito && a.afectacaoPermanenteConcreta && a.usoDescansoSemanal

/-- Source: Lei 110/2009 [anexo] art. 46-A n.º 3 (vigor 2011-01-01). Month excluded from the base in the cases of n.º 2:
overtime on at least two mandatory weekly rest days, or on four rest days, mandatory or complementary. -/
def mesExcluido (descansoObrigatorio descansoComplementar : Nat) : Bool :=
  decide (2 ≤ descansoObrigatorio) || decide (4 ≤ descansoObrigatorio + descansoComplementar)

/-- Source: Lei 110/2009 [anexo] art. 46-A n.ºs 3–4 (vigor 2011-01-01). Value of one month that enters the base, scaled:
0,75 % of the acquisition cost of the car when it is for personal use and the month is not excluded.
`n3PrevaleceSobreN1`: the exclusion of n.º 3 also applies to a car that qualifies under n.º 1 as well as n.º 2. -/
def baseViatura (isencaoSoNas24h n3PrevaleceSobreN1 : Bool) (a : AcordoViatura) (custoAquisicao : Cents)
    (descansoObrigatorio descansoComplementar : Nat) : Int :=
  let n1 := usoPessoalN1 isencaoSoNas24h a
  let n2 := usoPessoalN2 a
  let excluida := n2 && mesExcluido descansoObrigatorio descansoComplementar && (n3PrevaleceSobreN1 || !n1)
  if (n1 || n2) && !excluida then custoAquisicao * 750 else 0

/-- The two readings of n.º 1 c) differ exactly for a worker exempt from a fixed schedule whose agreement meets a) and b)
and mentions personal use. -/
theorem uso24_leituras (a : AcordoViatura) :
    usoPessoalN1 true a ≠ usoPessoalN1 false a ↔
      (a.escrito ∧ a.afectacaoPermanenteConcreta ∧ a.encargosIntegraisEmpregador ∧ a.mencaoFinsPessoais ∧
        a.isencaoHorario) := by
  rcases a with ⟨a1, a2, a3, a4, a5, a6, a7⟩
  revert a1 a2 a3 a4 a5 a6 a7; decide

/-- The two readings of n.º 3 differ exactly when the car qualifies under both n.º 1 and n.º 2 in an excluded month. -/
theorem exclusao_leituras (i : Bool) (a : AcordoViatura) (c : Cents) (hc : 0 < c) (o k : Nat) :
    baseViatura i true a c o k ≠ baseViatura i false a c o k ↔
      (usoPessoalN1 i a ∧ usoPessoalN2 a ∧ mesExcluido o k) := by
  have : c * 750 ≠ 0 := by comega
  unfold baseViatura
  cases usoPessoalN1 i a <;> cases usoPessoalN2 a <;> cases mesExcluido o k <;> simp [Ne.symm this]

/-! ## Art. 46 — what is in the contribution base -/

/-- A limit below which a prestação is not in the base. `irctGeral`: an increase of the limit results from a collective
instrument applied generally by the employer (n.º 4); `acrescimo` is that increase in milli-percent. -/
structure Limite where
  valor : Cents
  irctGeral : Bool := false
  acrescimo : Rate := 0
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 46 n.º 4 (vigor 2015-01-01). Limit of alíneas p), q), v) and z), scaled: the legal limit,
which may be raised by up to 50 % when the increase results from the general application of a collective instrument. -/
def Limite.efectivo (l : Limite) : Int :=
  if l.irctGeral then l.valor * (100000 + max 0 (min l.acrescimo 50000)) else l.valor * 100000

/-- Part of `v` cents above a scaled limit, scaled. -/
def excesso (v : Cents) (limiteEscalado : Int) : Int := max 0 (v * 100000 - limiteEscalado)

/-- The prestações of art. 46 n.º 2, one constructor per alínea, with the facts each alínea turns on; `outra` is any
prestação that is not listed. `isentoCIRS` is the part that the CIRS leaves untaxed. -/
inductive Prestacao
  | a_base (v : Cents)
  | b_diuturnidades (v : Cents)
  | c_comissoes (v : Cents)
  | d_premios (v : Cents) (r : Atribuicao)
  | e_suplementar (v : Cents)
  | f_nocturno (v : Cents)
  | g_ferias (v : Cents)
  | h_subsidiosNatalFeriasPascoa (v : Cents)
  | i_penosidade (v : Cents)
  | j_isencaoHorario (v : Cents)
  | l_refeicao (v isentoCIRS : Cents)
  | m_residencia (v : Cents) (r : Atribuicao)
  | n_representacao (v : Cents) (preDeterminadas contasPrestadasNoExercicio : Bool)
  | o_gratificacoes (v : Cents) (devidasPorContratoOuNormas regularesElementoDaRemuneracao : Bool)
  | p_ajudasCusto (v : Cents) (limiteLegal : Limite) (pressupostosEstado : Bool)
  | q_abonoFalhas (v : Cents) (isentoCIRS : Limite)
  | r_lucros (v : Cents) (remuneracaoAdequadaAssegurada : Bool)
  | s_viatura (isencaoSoNas24h n3PrevaleceSobreN1 : Bool) (a : AcordoViatura) (custo : Cents) (obrig compl : Nat)
  | t_transporte (v passeSocial : Cents) (meioDoEmpregador caracterGeral : Bool)
  | u_sancaoDisciplinar (v isentoCIRS : Cents)
  | v_cessacaoPorAcordo (v : Cents) (isentoCIRS : Limite) (direitoADesemprego : Bool)
  | x_segurosPensoes (v : Cents) (antecipadoOuForaDosCondicionalismos : Bool)
  | z_automovelProprio (v : Cents) (isentoCIRS : Limite)
  | aa_desempenhoEmpresa (v : Cents) (caracterEstavel : Bool)
  | bb_valesTransporte (v isentoCIRS : Cents)
  | outra (v : Cents) (devidaPorContratoNormasOuUsos contrapartidaDoTrabalho : Bool) (r : Atribuicao)

/-- Source: Lei 110/2009 [anexo] art. 46 n.ºs 1–5 (vigor 2015-01-01). Part of a prestação that enters the contribution base,
scaled (10⁻⁵ cent). Alíneas a)–c), e)–j) in full; d), m) if regular; l), q), u), v), z), bb) on the CIRS terms (n.º 3);
p) above the legal limit, or in full if the conditions for State employees are not met; the others on the condition each
states. A prestação not listed enters if it is consideration for the work and either due by contract, rules or usage
(n.º 1) or regular (n.º 5). `regulamentadas`: alíneas r), x) and aa) have been regulated; until then they are not in force
(artigo 6.º n.º 3 of the decreto). -/
def Prestacao.base (regulamentadas : Bool) : Prestacao → Int
  | a_base v | b_diuturnidades v | c_comissoes v | e_suplementar v | f_nocturno v | g_ferias v
  | h_subsidiosNatalFeriasPascoa v | i_penosidade v | j_isencaoHorario v => v * 100000
  | d_premios v r | m_residencia v r => if r.regular then v * 100000 else 0
  | l_refeicao v i | u_sancaoDisciplinar v i | bb_valesTransporte v i => excesso v (i * 100000)
  | n_representacao v pre contas => if pre && !contas then v * 100000 else 0
  | o_gratificacoes v devidas reg => if devidas || reg then v * 100000 else 0
  | p_ajudasCusto v l ok => if ok then excesso v l.efectivo else v * 100000
  | q_abonoFalhas v l | z_automovelProprio v l => excesso v l.efectivo
  | r_lucros v adequada => if regulamentadas && !adequada then v * 100000 else 0
  | s_viatura i p a c o k => baseViatura i p a c o k
  | t_transporte v passe meio geral =>
    if !geral then v * 100000 else if meio then 0 else excesso v (passe * 100000)
  | v_cessacaoPorAcordo v l desemprego => if desemprego then excesso v l.efectivo else 0
  | x_segurosPensoes v antecipado => if regulamentadas && antecipado then v * 100000 else 0
  | aa_desempenhoEmpresa v estavel => if regulamentadas && estavel then v * 100000 else 0
  | outra v devida contrapartida r => if contrapartida && (devida || r.regular) then v * 100000 else 0

/-- The contribution base of a month, scaled. -/
def baseTotal (regulamentadas : Bool) (ps : List Prestacao) : Int := (ps.map (·.base regulamentadas)).sum

/-- A collective instrument can only lower the base, and never by more than half the legal limit. -/
theorem acrescimo_irct (v lim : Cents) (hl : 0 ≤ lim) (a : Rate) :
    excesso v (Limite.efectivo ⟨lim, true, a⟩) ≤ excesso v (Limite.efectivo ⟨lim, false, a⟩) ∧
    excesso v (Limite.efectivo ⟨lim, false, a⟩) ≤ excesso v (Limite.efectivo ⟨lim, true, a⟩) + lim * 50000 := by
  have hk0 : 0 ≤ max 0 (min a 50000) := by comega
  have hk1 : max 0 (min a 50000) ≤ 50000 := by comega
  simp only [Limite.efectivo, excesso, if_true, Bool.false_eq_true, if_false]
  generalize max 0 (min a 50000) = k at hk0 hk1
  have h1 : 0 ≤ lim * k := Int.mul_nonneg hl hk0
  have h2 : lim * k ≤ lim * 50000 := Int.mul_le_mul_of_nonneg_left hk1 hl
  rw [Int.mul_add]
  comega

/-! ## Art. 52 — earmarked revenue -/

/-- Where the contributions are budgeted. -/
inductive Territorio | continente | madeira | acores
  deriving DecidableEq, Repr

/-- Who receives the earmarked 5 %. -/
inductive Destino | organismosEmprego | regiaoMadeira | regiaoAcores
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 52 n.ºs 1–3 (vigor 1900-01-01). 5 % of the budgeted contributions goes to active
employment and training policies: on the mainland as own revenue of the competent bodies, in the Azores and Madeira as own
revenue of the Region. Amount scaled. -/
def consignacao (t : Territorio) (contribuicoesOrcamentadas : Cents) : Destino × Int :=
  (match t with | .continente => .organismosEmprego | .madeira => .regiaoMadeira | .acores => .regiaoAcores,
   contribuicoesOrcamentadas * 5000)

/-- Source: Lei 110/2009 [anexo] art. 52 n.º 4 (vigor 1900-01-01). Unspent balance (scaled) that returns to the social security
budget: only that of the revenue attributed under n.º 2, i.e. the mainland bodies. -/
def saldoReverte (t : Territorio) (contribuicoesOrcamentadas : Cents) (gastoEscalado : Int) : Int :=
  match (consignacao t contribuicoesOrcamentadas).1 with
  | .organismosEmprego => max 0 ((consignacao t contribuicoesOrcamentadas).2 - gastoEscalado)
  | _ => 0

/-! ## Art. 55-A — additional contribution for excessive turnover -/

/-- Why a fixed-term contract was made, as far as art. 55-A n.ºs 8–9 care. -/
inductive MotivoTermo
  | substituicaoParentalidade
  | substituicaoDoenca (diasIncapacidade : Nat)
  | muitoCurtaDuracao
  | termoObrigatorio -- fixed term imposed by law, or by the nature of the work or the situation of the worker
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 55-A n.ºs 8–9 (vigor 2020-01-01). Contracts outside the article: replacement of a worker
on parental leave or unfit through illness for 30 days or more, very short contracts, and fixed terms that are mandatory. -/
def MotivoTermo.excluido : MotivoTermo → Bool
  | .substituicaoParentalidade | .muitoCurtaDuracao | .termoObrigatorio => true
  | .substituicaoDoenca d => decide (30 ≤ d)
  | .outro => false

/-- A fixed-term contract with the basic remuneration (cash or kind) due in the calendar year. -/
structure ContratoTermo where
  motivo : MotivoTermo
  remuneracaoBaseAnual : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 55-A n.º 5 (vigor 2020-01-01). Base: total basic remuneration of the fixed-term contracts
due in the year, without the excluded contracts. -/
def baseRotatividade (cs : List ContratoTermo) : Cents :=
  ((cs.filter (fun c => !c.motivo.excluido)).map (·.remuneracaoBaseAnual)).sum

/-- Source: Lei 110/2009 [anexo] art. 55-A n.ºs 1, 5, 6 (vigor 2020-01-01). Additional contribution of the employer for a year,
scaled. It is due by legal persons and by natural persons with business activity whose annual weight of fixed-term hiring
(computed without the excluded contracts) is above the sector indicator; the rate is progressive on the difference
(`escala`, set by decreto regulamentar), up to 2 %. Weight, indicator and rate in milli-percent. `regulamentado`: the
decreto regulamentar exists; until then the article is not in force (artigo 6.º n.º 3 of the decreto). -/
def contribuicaoRotatividade (regulamentado pessoaColetiva singularComAtividadeEmpresarial : Bool) (escala : Rate → Rate)
    (peso indicadorSetorial : Rate) (cs : List ContratoTermo) : Int :=
  if regulamentado && (pessoaColetiva || singularComAtividadeEmpresarial) && decide (indicadorSetorial < peso) then
    baseRotatividade cs * max 0 (min 2000 (escala (peso - indicadorSetorial)))
  else 0

/-- Source: Lei 110/2009 [anexo] art. 55-A n.ºs 2, 3 (vigor 2020-01-01). For year `y`: last day for the publication of the sector
indicator, and the period in which the services assess the contribution (first quarter of the following year). -/
def calendarioRotatividade (y : Nat) : Date × (Date × Date) := (⟨y, 3, 31⟩, (⟨y + 1, 1, 1⟩, ⟨y + 1, 3, 31⟩))

/-- Source: Lei 110/2009 [anexo] art. 55-A n.ºs 4, 7 (vigor 2020-01-01). The obligation arises with the notification of the amount
(`none`: not yet notified, nothing due); it must be paid within 30 days of it, unless a voluntary regularization agreement
is made. -/
def prazoRotatividade (notificacao : Option Date) (acordoRegularizacao : Bool) : Option Date :=
  if acordoRegularizacao then none else notificacao.map (·.addDays 30)

/-- Source: Lei 110/2009 [anexo] art. 55-A n.º 10 (vigor 2020-01-01). False statement on the type of contract, made in order to
exempt the employer from the contribution: muito grave. -/
def gravidadeFalsaDeclaracao (declaracaoFalsaTipoContrato intuitoDeIsentar : Bool) : Option Gravidade :=
  if declaracaoFalsaTipoContrato && intuitoDeIsentar then some .muitoGrave else none

/-- Whatever scale the Government sets, the contribution is between zero and 2 % of the base. -/
theorem rotatividade_limites (rg pc ps : Bool) (escala : Rate → Rate) (p i : Rate) (cs : List ContratoTermo)
    (h : 0 ≤ baseRotatividade cs) :
    0 ≤ contribuicaoRotatividade rg pc ps escala p i cs ∧
    contribuicaoRotatividade rg pc ps escala p i cs ≤ baseRotatividade cs * 2000 := by
  unfold contribuicaoRotatividade
  split
  · have a : 0 ≤ max 0 (min 2000 (escala (p - i))) := by comega
    have b : max 0 (min 2000 (escala (p - i))) ≤ 2000 := by comega
    exact ⟨Int.mul_nonneg h a, Int.mul_le_mul_of_nonneg_left b h⟩
  · comega

/-! ## Arts. 63, 64, 66 — members of corporate bodies -/

/-- Facts for art. 63, about a person in one of the situations of art. 62. -/
structure Membro63 where
  entidadeSemFimLucrativo : Bool
  remunerado : Bool
  socioGerentePorPactoSocial : Bool
  exerceDeFactoGerencia : Bool
  /-- c): employee elected, appointed or designated to a management post in the entity whose staff he belongs to:
  date of the employment contract. -/
  contratoNoMesmoQuadro : Option Date
  inicioGestao : Date
  contratoDeterminouInscricaoObrigatoria : Bool
  /-- d): managing partner of a company made up only of professionals of one heading of the CIRS list, whose object is
  that profession. -/
  socioGerenteSociedadeProfissionais : Bool
  /-- e): appointed by legal requirement to functions with a special official list (judicial managers, ROC). -/
  nomeadoDeListaOficial : Bool
  sociedadeAgriculturaGrupo : Bool
  liquidatarioJudicial : Bool

/-- Source: Lei 110/2009 [anexo] art. 63 (vigor 1900-01-01). Excluded from the subsection on members of corporate bodies: a)
unpaid members in non-profit entities; b) managing partners by the articles who neither manage nor are paid; c) employees
called to manage the entity that employs them, with a contract at least one year old when they started and mandatory
enrolment; d)–g) the other listed cases. -/
def Membro63.excluido (x : Membro63) : Bool :=
  (x.entidadeSemFimLucrativo && !x.remunerado) ||
  (x.socioGerentePorPactoSocial && !x.exerceDeFactoGerencia && !x.remunerado) ||
  (match x.contratoNoMesmoQuadro with
   | some c => decide (addMonths c 12 ≤ x.inicioGestao) && x.contratoDeterminouInscricaoObrigatoria
   | none => false) ||
  x.socioGerenteSociedadeProfissionais || x.nomeadoDeListaOficial || x.sociedadeAgriculturaGrupo || x.liquidatarioJudicial

/-- Social protection regimes, as listed in art. 64 n.º 2. -/
inductive Regime
  | geral                  -- employees, even with reduced scope
  | independentes
  | convergente            -- public functions
  | advogadosSolicitadores
  | estrangeiroCoordenado  -- foreign, relevant for coordination with the Portuguese ones
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Which regimes are "regimes obrigatórios" for n.º 1. -/
def Regime.obrigatorio : Regime → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 110/2009 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Also excluded: the unpaid member of the bodies of a
for-profit entity who a) has another activity covered by a mandatory regime with income above one IAS, or b) is an
invalidity or old-age pensioner of a mandatory regime. -/
def excluido64 (ias : Cents) (fimLucrativo : Bool) (remuneracao : Cents) (outraActividade : Option (Regime × Cents))
    (pensaoInvalidezOuVelhice : Option Regime) : Bool :=
  fimLucrativo && decide (remuneracao = 0) &&
  ((match outraActividade with
    | some (r, rendimento) => r.obrigatorio && decide (ias < rendimento)
    | none => false) ||
   (match pensaoInvalidezOuVelhice with
    | some r => r.obrigatorio
    | none => false))

/-- Source: Lei 110/2009 [anexo] art. 66 n.ºs 1–2 (vigor 2014-01-01). Base in one entity: the remuneration actually received
there, at least one IAS. The minimum does not apply to a member who also has another paid activity with mandatory
enrolment, or is a pensioner, when the base considered for that other regime or for the pension (`outraBase`) is at
least one IAS. -/
def base66 (ias remuneracao : Cents) (outraBase : Option Cents) : Cents :=
  match outraBase with
  | some b => if ias ≤ b then remuneracao else max remuneracao ias
  | none => max remuneracao ias

/-- A pensioner with a pension below the IAS who manages a company: unpaid, he is excluded from the regime; with any
remuneration from one cent up to the IAS, he is in it and the base is one full IAS. -/
theorem um_centimo_de_remuneracao (ias r pensao : Cents) (reg : Regime) (hreg : reg.obrigatorio) (hp : pensao < ias)
    (hr : 0 < r) (hr' : r ≤ ias) :
    excluido64 ias true 0 none (some reg) = true ∧ excluido64 ias true r none (some reg) = false ∧
    base66 ias r (some pensao) = ias := by
  have a : r ≠ 0 := by comega
  have b : ¬ ias ≤ pensao := by comega
  refine ⟨by simp [excluido64, hreg], by simp [excluido64, a], ?_⟩
  simp only [base66, b, if_false]
  comega

/-- For an unpaid member with another activity in a mandatory regime (and base equal to the income there), arts. 64 and 66
leave three cases: above the IAS he is excluded; at exactly the IAS he is in the regime with base zero; below it he is
in the regime with a base of one IAS. -/
theorem rendimento_igual_ao_IAS (ias y : Cents) (hi : 0 < ias) (reg : Regime) (hreg : reg.obrigatorio) :
    (excluido64 ias true 0 (some (reg, y)) none = true ↔ ias < y) ∧
    (y = ias → base66 ias 0 (some y) = 0) ∧ (y < ias → base66 ias 0 (some y) = ias) := by
  refine ⟨by simp [excluido64, hreg], fun h => by simp [base66, h], fun h => ?_⟩
  have : ¬ ias ≤ y := by comega
  simp only [base66, this, if_false]
  comega

/-! ## Arts. 76–78 — professional sportspeople -/

/-- The insurances of art. 76 n.º 3. `vidaVelhice idade`: life insurance guaranteeing only old-age retirement, benefit
guaranteed from that age. `outro`: any other insurance, including life insurance with other cover. -/
inductive TipoSeguro
  | doenca | acidentesPessoais | vidaMorte | vidaInvalidez | vidaVelhice (idadeBeneficio : Nat) | outro
  deriving DecidableEq, Repr

structure Seguro where
  tipo : TipoSeguro
  custoMensal : Cents
  /-- the insurance guarantees payment of capital during life in the first five years (redemption, advance, other) -/
  garanteCapitalEmCincoAnos : Bool
  /-- such a payment was in fact made in the first five years -/
  pagouCapitalEmCincoAnos : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 76 n.º 3 (vigor 1900-01-01). Insurance paid by the employer that is not remuneration: health,
personal accident, and life insurance that covers only death, invalidity or old-age retirement (the last from age 55),
provided no capital is guaranteed or paid during life in the first five years. -/
def Seguro.foraDaRemuneracao (s : Seguro) : Bool :=
  (match s.tipo with
   | .doenca | .acidentesPessoais | .vidaMorte | .vidaInvalidez => true
   | .vidaVelhice idade => decide (55 ≤ idade)
   | .outro => false) &&
  !s.garanteCapitalEmCincoAnos && !s.pagouCapitalEmCincoAnos

/-- What the sports employer provides. -/
structure ContratoDesportivo where
  prestacoesMensais : Cents        -- cash or kind, laid down in the contract
  regulamentoOuContrato : Cents    -- monthly amounts due under club rules or a contract in force
  premioAssinatura : Cents
  duracaoMeses : Nat
  seguros : List Seguro
  deriving Repr

/-- Source: Lei 110/2009 [anexo] art. 76 n.ºs 1–3 (vigor 1900-01-01). Effective monthly remuneration: the contractual prestações,
the amounts due under club rules or contract, and the signing bonus spread over the months of the contract; insurance
counts only when n.º 3 does not exclude it. -/
def ContratoDesportivo.remuneracaoEfectiva (c : ContratoDesportivo) : Frac :=
  let mensal := c.prestacoesMensais + c.regulamentoOuContrato +
    ((c.seguros.filter (fun s => !s.foraDaRemuneracao)).map (·.custoMensal)).sum
  ⟨mensal * c.duracaoMeses + c.premioAssinatura, c.duracaoMeses⟩

/-- Source: Lei 110/2009 [anexo] art. 77 (vigor 1900-01-01). Base: one fifth of the effective remuneration, at least one IAS. -/
def base77 (ias : Cents) (rem : Frac) : Frac :=
  if ias * (5 * rem.den) ≤ rem.num then ⟨rem.num, 5 * rem.den⟩ else ⟨ias, 1⟩

/-- Source: Lei 110/2009 [anexo] art. 78 (vigor 1900-01-01). Base with the option: the whole effective remuneration, by written
agreement made at the start of the contract for its whole duration, if the remuneration is above one IAS; otherwise the
base of art. 77. -/
def base78 (ias : Cents) (rem : Frac) (acordoEscrito noInicioDoContrato porTodaAVigencia : Bool) : Frac :=
  if acordoEscrito && noInicioDoContrato && porTodaAVigencia && decide (ias * rem.den < rem.num) then rem
  else base77 ias rem

/-- Up to five IAS of effective remuneration the base is the same: one IAS. -/
theorem base77_patamar (ias : Cents) (rem : Frac) (h : rem.num < ias * (5 * rem.den)) : base77 ias rem = ⟨ias, 1⟩ := by
  have : ¬ ias * (5 * rem.den) ≤ rem.num := by comega
  simp [base77, this]

/-- Whenever the option is open, it strictly raises the base (compared by cross-multiplication). -/
theorem opcao_aumenta_sempre (ias : Cents) (rem : Frac) (hi : 0 < ias) (hd : 0 < rem.den) (h : ias * rem.den < rem.num) :
    (base77 ias rem).num * rem.den < (base78 ias rem true true true).num * (base77 ias rem).den := by
  have h0 : 0 < ias * rem.den := Int.mul_pos hi hd
  have hn : 0 < rem.num * rem.den := Int.mul_pos (by comega) hd
  simp only [base78, h, decide_true, Bool.and_self, if_true]
  unfold base77
  split
  · show rem.num * rem.den < rem.num * (5 * rem.den)
    rw [Int.mul_left_comm]; comega
  · show ias * rem.den < rem.num * 1
    comega

/-! ## Arts. 82 and 83-C — hourly conventional base -/

/-- Source: Lei 110/2009 [anexo] art. 82 n.ºs 2–3 (vigor 1900-01-01), art. 83-C n.ºs 2–3 (vigor 2018-01-01). Hourly remuneration
Rh = (IAS × 12)/(52 × 40); both articles give the same formula. -/
def remuneracaoHoraria (ias : Cents) : Frac := ⟨ias * 12, 52 * 40⟩

/-- Source: Lei 110/2009 [anexo] art. 82 n.º 1 (vigor 1900-01-01), art. 83-C n.º 1 (vigor 2018-01-01). Conventional base of the
workers with very short contracts (82) and of the young people working in school holidays (83-C): hours worked times Rh,
whatever the actual pay. -/
def baseHoraria (ias : Cents) (horas : Nat) : Frac := ⟨horas * (remuneracaoHoraria ias).num, (remuneracaoHoraria ias).den⟩

/-- It takes 174 hours in a month for this base to reach one IAS, for any value of the IAS. -/
theorem horas_para_um_IAS (ias : Cents) (hi : 0 < ias) (h : Nat) :
    ias * (baseHoraria ias h).den ≤ (baseHoraria ias h).num ↔ 174 ≤ h := by
  show ias * (52 * 40) ≤ (h : Int) * (ias * 12) ↔ _
  rw [show (h : Int) * (ias * 12) = ias * ((h : Int) * 12) by rw [Int.mul_left_comm]]
  constructor
  · intro a
    have := Int.le_of_mul_le_mul_left a hi
    comega
  · intro a
    exact Int.mul_le_mul_of_nonneg_left (by comega) (by comega)

/-! ## Art. 91-A — public employees -/

/-- Source: Lei 110/2009 [anexo] art. 91-A (vigor 2013-01-01). Public employees in the general regime: a) those whose public
employment relationship was constituted from 1 January 2006, whatever its form; b) the others, constituted up to 31
December 2005, only if they were then enrolled in the general regime. -/
def abrangido91A (relacaoEmpregoPublico : Bool) (constituida : Date) (enquadradoRegimeGeralAData : Bool) : Bool :=
  relacaoEmpregoPublico &&
  (decide ((⟨2006, 1, 1⟩ : Date) ≤ constituida) ||
   (decide (constituida ≤ (⟨2005, 12, 31⟩ : Date)) && enquadradoRegimeGeralAData))

/-- The two dates leave no gap: the only public employees outside are those of 2005 or earlier who were not enrolled in the
general regime. -/
theorem fora_do_91A (c : Date) (hc : c.valid) (g : Bool) :
    abrangido91A true c g = false ↔ c.y ≤ 2005 ∧ g = false := by
  have e1 : ((⟨2006, 1, 1⟩ : Date) ≤ c) ↔ 20060101 ≤ c.y * 10000 + c.m * 100 + c.d := Iff.rfl
  have e2 : (c ≤ (⟨2005, 12, 31⟩ : Date)) ↔ c.y * 10000 + c.m * 100 + c.d ≤ 20051231 := Iff.rfl
  have hm : 1 ≤ c.m ∧ c.m ≤ 12 ∧ 1 ≤ c.d ∧ c.d ≤ 31 := by
    have : Date.daysInMonth c.y c.m ≤ 31 := by unfold Date.daysInMonth; split <;> (try split) <;> comega
    simp [Date.valid] at hc
    comega
  cases g <;> simp [abrangido91A, e1, e2] <;> comega

/-! ## Art. 98 — fishing -/

/-- The situations art. 98 tells apart. -/
inductive Pesca
  | local_             -- worker or owner (on the crew list and working aboard) in local fishing
  | costeiraAntiga     -- same, on coastal vessels that were under art. 34 n.º 2 of DL 199/99 when the Code came into force
  | costeira           -- enrolled seafarers on other coastal vessels
  | apanhadorOuApeado  -- gatherers of marine species and fishers on foot
  | outroPrimeiraVenda -- others authorized to make the first sale of fresh fish outside the auctions
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 98 n.ºs 1, 2, 4, 5, 7 (vigor 2012-01-01). Does the 10 % contribution on the fish sold apply
in month `t`? Not to the ordinary coastal vessels, which follow artigos 44.º ff.; and not once the contributor has declared
that it wants the base of artigos 44.º ff., a choice that cannot be withdrawn (`manifestou s`: declaration made in month `s`). -/
def percentagemPescado (p : Pesca) (manifestou : Nat → Bool) (t : Nat) : Bool :=
  p != .costeira && !((List.range (t + 1)).any manifestou)

/-- Source: Lei 110/2009 [anexo] art. 98 n.ºs 1–2 (vigor 2012-01-01). Contribution, scaled: 10 % of the gross value of the fish
sold (in the auction, or according to the sales notes). -/
def contribuicaoPescado (valorBruto : Cents) : Int := valorBruto * 10000

/-- Source: Lei 110/2009 [anexo] art. 98 n.º 1 (vigor 2012-01-01). Share of one member of the crew or owner, who holds `parte` of
`totalPartes`: the contribution is divided according to the shares. Numerator scaled. -/
def quotaParte (valorBruto : Cents) (parte totalPartes : Int) : Frac := ⟨contribuicaoPescado valorBruto * parte, totalPartes⟩

/-- Source: Lei 110/2009 [anexo] art. 98 n.º 3 (vigor 2012-01-01). Remuneration to register: the base to which the rate (29 %,
art. 99 n.º 1) must be applied to give the 10 % contribution. In cents. -/
def remuneracaoRegistada (valorBruto : Cents) : Frac := ⟨contribuicaoPescado valorBruto, Law.SegSocial.Rates.r99.global⟩

/-- When the operator of the auction collects the contribution. -/
inductive MomentoCobranca | vendaEmLota | entregaNotaDeVenda
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 98 n.º 6 (vigor 2012-01-01). The contributions of n.ºs 1 and 2 are collected by the entity
that runs the auction: at the sale (n.º 1), or when the sales note is handed in (n.º 2). -/
def cobranca : Pesca → Option MomentoCobranca
  | .local_ | .costeiraAntiga => some .vendaEmLota
  | .apanhadorOuApeado | .outroPrimeiraVenda => some .entregaNotaDeVenda
  | .costeira => none

/-- The remuneration registered for pensions and benefits is between 34 % and 35 % of the value of the fish sold. -/
theorem registo_cerca_de_um_terco (v : Cents) (hv : 0 ≤ v) :
    let r := remuneracaoRegistada v
    34 * v * r.den ≤ 100 * r.num ∧ 100 * r.num ≤ 35 * v * r.den := by
  simp only [remuneracaoRegistada, contribuicaoPescado, Law.SegSocial.Rates.r99]
  comega

/-- The choice of arts. 44 ff. is irrevocable: once out of the 10 % rule, always out. -/
theorem opcao_irrevogavel (p : Pesca) (m : Nat → Bool) (t u : Nat) (h : t ≤ u)
    (hf : percentagemPescado p m t = false) : percentagemPescado p m u = false := by
  simp only [percentagemPescado, Bool.and_eq_false_iff, Bool.not_eq_false', List.any_eq_true, List.mem_range] at hf ⊢
  rcases hf with hf | ⟨s, hs, hm⟩
  · exact Or.inl hf
  · exact Or.inr ⟨s, by comega, hm⟩

/-! ## Arts. 103 and 104 — clawback and bar on new waivers -/

/-- Ways in which the employment contract ended. -/
inductive Cessacao
  | despedimentoSemJustaCausa
  | despedimentoColetivo
  | extincaoPostoTrabalho
  | inadaptacao
  | outra -- justified dismissal, expiry, agreement, worker's initiative
  deriving DecidableEq, Repr

/-- The grounds of art. 103 n.º 1. -/
def Cessacao.relevante : Cessacao → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 110/2009 [anexo] art. 103 n.ºs 1–2 (vigor 2012-05-15). Contributions that become payable: those of the whole period
in which the waiver was in force (`dispensadas`), if the contract ends by dismissal on one of the listed grounds during
the waiver or in the 24 months after the end of the period for which it was granted (`fimConcessao`). -/
def exigiveis (motivo : Cessacao) (cessacao fimConcessao : Date) (dispensadas : Cents) : Cents :=
  if motivo.relevante && decide (cessacao ≤ addMonths fimConcessao 24) then dispensadas else 0

/-- Source: Lei 110/2009 [anexo] art. 103 n.º 3 (vigor 2012-05-15). Default interest on the contributions claimed: none if they are
paid within 60 days of the end of the contract; otherwise the interest that the general rules give (`juros`). -/
def jurosDevidos (cessacao pagamento : Date) (juros : Cents) : Cents :=
  if pagamento ≤ cessacao.addDays 60 then 0 else juros

/-- A contract that ended: ground, date, and whether a waiver had been granted for it. -/
structure ContratoCessado where
  motivo : Cessacao
  data : Date
  teveDispensa : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 104 (vigor 1900-01-01). May the employer be granted a new waiver on `pedido`? Not in the 24
months after the end of a contract on one of the grounds of art. 103. `soComDispensa`: only contracts that had a waiver
count (narrow reading); otherwise any contract of the employer does. -/
def podeNovaDispensa (soComDispensa : Bool) (cessados : List ContratoCessado) (pedido : Date) : Bool :=
  !cessados.any fun c => c.motivo.relevante && (!soComDispensa || c.teveDispensa) &&
    decide (c.data ≤ pedido) && decide (pedido ≤ addMonths c.data 24)

/-- Dismissing on a listed ground after the 24 months of art. 103 n.º 2 makes nothing payable, but the employer is still
barred from new waivers for 24 months from that dismissal, on both readings of art. 104. -/
theorem atrasar_despedimento (s : Bool) (m : Cessacao) (hm : m.relevante) (c fim pedido : Date) (x : Cents)
    (h : addMonths fim 24 < c) (h1 : c ≤ pedido) (h2 : pedido ≤ addMonths c 24) :
    exigiveis m c fim x = 0 ∧ podeNovaDispensa s [⟨m, c, true⟩] pedido = false := by
  have : ¬ (c ≤ addMonths fim 24) := Nat.not_le_of_lt h
  constructor
  · simp [exigiveis, this]
  · simp [podeNovaDispensa, hm, h1, h2]

end Law.Acts.Lei_110_2009.P001
