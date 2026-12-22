import Law.Common

/-!
# Lei 55-B/2004 (Orçamento do Estado para 2005): cativações, State property, budget transfers, SNS
# payments, retention of transfers, local finance, municipal borrowing, social-security financing, ISP additional,
# ICi/ICa authorization, IMV update, assumption of liabilities

## Articles formalized
* 2: captive shares (37 % LPM, 450 000 000 € of chapter 50 national financing, 15 % of the other verbas
  except a)-d), 15 % of SFA acquisitions except SNS, 15 % of SFA variable allowances); redistribution within the
  ministry; n.º 7 joint authorization; n.º 8 release only for exceptional reasons with the Finance minister.
  Compared with Lei 32-B/2002 art. 2 (2003) and Lei 53-A/2006 art. 2 (2007), both read from the DB.
* 3: scope and exclusions, prior authorization, onerous definitive cessions, procedures (auction / direct award
  in the despacho cases, to SAGESTAMO subsidiaries, relocation), municipal preference, at most 25 % of defence
  proceeds to the State, all Justice proceeds to the IGFPJ, half-yearly report within 30 days.
* 5: the 32 budget-transfer authorizations as a table of limits (item 2: 0,4 % of execution capped at 1 050 000 €;
  item 10: 10 % of the 2005 amount available, a parameter).
* 7: Azores transfer, at most 25 380 000 €.
* 8: SNS credit assignments, IGIF loan at most 800 000 000 € (300 000 000 € in Lei 32-B/2002 art. 8),
  medicine-spending ceiling with return of the excess by the AIM holder.
* 9: retention of transfers (eligible debts, 5 % cap for the regions, information failures, municipalities only
  under Lei 42/98 art. 8).
* 10: municipal share and FFF for 2005, reinforcements, 2 % rate, the extra 2 400 000 €.
* 11: extension of the Lei 159/99 deadline to 2005-12-31 and the 2005 authorizations.
* 13: 3 000 000 € for metropolitan areas / intermunicipal communities: eligibility, quarterly payment dates,
  proportional distribution.
* 17: 0,2 % retention of the three municipal funds (one tenth DGAL, rest to the GAT's body; none if extinct).
* 19: 2005 municipal debt-service ceiling, borrowing ban, pro-rata access, net-debt freeze, the n.º 6, 7, 8, 9
  exceptions and the n.º 11 communication deadline. Compared with Lei 32-B/2002 art. 19 (2003).
* 22: 75 % State financing of social complements (25 % in Lei 32-B/2002 art. 21).
* 24: up to 2 points of workers' contributions, the subsystem balances and property proceeds to the FEFSS.
* 34 n.os 5-7: additional of 0,005 €/l (petrol) and 0,0025 €/l (diesel), 30 M€ annual cap, 47 % bio-ETBE.
  Same values as Lei 53-A/2006 art. 72 (2007).
* 36: ICi/ICa authorization (average and per-bracket bounds by segment).
* 38: 2 % update of the IMV tables (2,1 % in Lei 53-A/2006 art. 81).
* 52 (with art. 63): acquisition of credits / assumption of liabilities, joint ceiling of 900 000 000 €.

## Modelling choices and readings
* Money in cents, rates in milli-percent; amounts with a rate applied are kept exact (10⁻⁵ cent). Rounding is
  never stated. Ministerial authorizations, "razões excepcionais", "pressupostos" are `Bool` inputs.
* 2 n.º 2: a fixed amount; if chapter 50 national financing were smaller, at most that is captive (`min`).
* 2 n.º 3 vs n.os 4-5: "verbas não referidas nos números anteriores" literally also covers SFA acquisitions and
  variable allowances, which n.os 4-5 then cativate again, and catches the SNS acquisitions that n.º 4 excepts.
  Reading `literal` (n.º 3 cumulates) vs `especial` (n.os 4-5 alone govern SFA items): `leituras_n3_n4`.
  Not reported as a finding: the special-rule reading is the natural one and leaves the n.º 4 exception useful.
* 3 n.º 4: the DGP valuation is a "referência", not a floor: kept as an input, not a condition.
* 3 n.º 7 cites "o despacho normativo referido no n.º 2", but the despacho normativo is in n.º 3: drafting slip
  with an unambiguous target, noted, not a finding.
* 5: "até ao montante/limite" is ≤; items 23 and 25 ("a verba de") are exact; items 26 and 27 are inscriptions,
  not authorizations, although listed under "fica o Governo autorizado a" (noted). Items without an amount are
  authorized subject to their purpose (`Bool`).
* 9 n.º 2: the Lei 13/98 art. 30 annual transfer is a parameter (not read). 9 n.º 4: the Lei 42/98 art. 8 test
  is an input.
* 10 n.º 5: "é ainda acrescido de 2 400 000 €" read as added on top of the n.º 1 amount (reading B: included)
  — `n5_leituras` gives both totals. The n.º 3 reinforcements are included ("incluem").
* 13 n.º 3: the weights of the three criteria are not given: the split of the 3 000 000 € among them is an
  input; each sub-pool is distributed in direct proportion (criterion a) equally per entity).
* 19 n.º 1: ceiling = max(1/8 of the funds, 10 % of last year's investment), compared ×40 in cents.
  n.º 7 d): the 15 working days are an input count (no holiday calendar in the text).
* 36: "aumentadas em média" is any (weighted) average over the brackets; bounds inclusive.

## Findings
* 36 h) has the ICa rates for vehicles of 12 t or more with other suspension «aumentadas, em média,
  2,12%, não podendo a variação em cada escalão ser superior a 10,47% nem inferior a 4,44%». A
  minimum above the average makes no sense, and every other segment for vehicles of 12 t or more
  says «inferior a menos» (b) to e), g), i) and j)): the word «menos» is missing before 4,44 %. Only
  that slip is claimed. That the authorization for this segment cannot be complied with is the
  literal result of it (`conforme_alinea_h_literal_eq_false`), which nobody would defend; with
  «menos» it can (`alinea_h_com_menos_satisfazivel`).

## Notes
* 36: the environmental factor is for vehicles "superior a 12 t", the segments b)-e), g)-j) for "igual ou
  superior a 12 t": a vehicle of exactly 12 t has segment rates but no environmental factor (noted).
* 19 n.º 6 excepts only n.os 2 and 3 (`excecoes_2005_vs_2003`): unlike the 2003 EURO 2004 exception, it
  does not lift the net-debt freeze of n.º 4.

## Left out
2 n.º 8 amounts (decided by the minister), 3 n.os 3 and 9 contents of the despachos, 8 n.os 6-8 (portaria
content), 34 n.os 1-4 (the interval tables are "ver tabela no documento original"), 34 n.º 7 a) (incidence
authorization), 11 n.os 2-3 content of the decrees. Art. 28 triaged (duty to present a bill).
-/

namespace Law.Acts.Lei_55_B_2004.P013

open Law

/-! ## Art. 2 — cativações -/

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 1 (vigor 2005-08-03). Captive share of the LPM verbas: 37 %. -/
def lpmRate : Rate := 37000

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 2 (vigor 2005-08-03). Captive amount of chapter 50 national
financing: 450 000 000 €. -/
def cap50Cativo : Cents := 45000000000

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 3 (vigor 2005-08-03). Captive share of the other verbas, of SFA
acquisitions (n.º 4) and of SFA variable allowances (n.º 5): 15 %. -/
def geralRate : Rate := 15000

/-- Economic heading of a verba, for the n.º 3 exceptions. -/
inductive Rubrica
  | remuneracoesCertas      -- a)
  | jurosEncargos           -- b)
  | transferenciaExcecionada -- c) SNS, higher education, social action, regions/local, social security, EU
  | contribuicaoCGA         -- d)
  | bensServicos
  | abonosVariaveis
  | outra
  deriving DecidableEq, Repr

structure Verba where
  amount : Cents
  lpm : Bool        -- afecta à Lei de Programação Militar
  cap50 : Bool      -- capítulo 50, financiamento nacional
  sfaMapaVII : Bool -- belongs to a service or autonomous fund of mapa VII
  sns : Bool        -- the SFA belongs to the SNS
  rubrica : Rubrica

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 3 (vigor 2005-08-03). The a)-d) exceptions. -/
def excecaoN3 : Rubrica → Bool
  | .remuneracoesCertas | .jurosEncargos | .transferenciaExcecionada | .contribuicaoCGA => true
  | _ => false

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.os 4, 5 (vigor 2005-08-03). Rate from n.os 4-5 on an SFA item. -/
def rateN45 (v : Verba) : Rate :=
  if !v.sfaMapaVII then 0
  else match v.rubrica with
    | .bensServicos => if v.sns then 0 else geralRate
    | .abonosVariaveis => geralRate
    | _ => 0

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 3 (vigor 2005-08-03). Rate of n.º 3 on an item outside n.os 1-2. -/
def rateN3 (v : Verba) : Rate :=
  if v.lpm || v.cap50 || excecaoN3 v.rubrica then 0 else geralRate

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.os 3-5 (vigor 2005-08-03). Reading `literal`: n.º 3 cumulates with
n.os 4-5 on SFA items. -/
def rateLiteral (v : Verba) : Rate := rateN3 v + rateN45 v

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.os 3-5 (vigor 2005-08-03). Reading `especial`: n.os 4-5 alone
govern SFA acquisitions and variable allowances. -/
def rateEspecial (v : Verba) : Rate :=
  if v.sfaMapaVII && (v.rubrica = .bensServicos || v.rubrica = .abonosVariaveis) then rateN45 v else rateN3 v

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.os 1-5 (vigor 2005-08-03). Total captive amount (10⁻⁵ cent): LPM total,
chapter 50 national financing, and the other items under the chosen reading. -/
def totalCativo (rate : Verba → Rate) (lpmTotal cap50Total : Cents) (items : List Verba) : Int :=
  lpmTotal * lpmRate + (min cap50Total cap50Cativo) * 100000 +
    (items.map (fun v => v.amount * rate v)).sum

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 6 (vigor 2005-08-03). Redistribution of captive amounts: within one
ministry, between integrated services or between SFA, by the minister's despacho. -/
def redistribuicaoPermitida (mesmoMinisterio origemSFA destinoSFA despachoMinistro : Bool) : Bool :=
  mesmoMinisterio && (origemSFA == destinoSFA) && despachoMinistro

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 7 (vigor 2005-08-03). A budget change raising expenditure of an
integrated service or a mapa VII SFA needs both the line minister and the Finance minister. -/
def alteracaoPermitida (aumentaDespesa autorizTutela autorizFinancas : Bool) : Bool :=
  !aumentaDespesa || (autorizTutela && autorizFinancas)

/-- Source: Lei 55-B/2004 [decreto] art. 2 n.º 8 (vigor 2005-08-03). Release only for exceptional reasons and with
the Government's authorization through the Finance minister. -/
def descativacaoPermitida (razoesExcecionais autorizFinancas : Bool) : Bool :=
  razoesExcecionais && autorizFinancas

/-- Under the literal reading the SNS exception of n.º 4 is defeated by n.º 3, and other SFA acquisitions are
cativated twice. -/
theorem leituras_n3_n4 (a : Cents) :
    rateLiteral ⟨a, false, false, true, true, .bensServicos⟩ = 15000 ∧
    rateEspecial ⟨a, false, false, true, true, .bensServicos⟩ = 0 ∧
    rateLiteral ⟨a, false, false, true, false, .bensServicos⟩ = 30000 ∧
    rateEspecial ⟨a, false, false, true, false, .bensServicos⟩ = 15000 := by
  simp [rateLiteral, rateEspecial, rateN3, rateN45, excecaoN3, geralRate]

/-- The readings agree outside SFA acquisitions and variable allowances. -/
theorem leituras_coincidem (v : Verba) (h : v.sfaMapaVII = false) : rateLiteral v = rateEspecial v := by
  simp [rateLiteral, rateEspecial, rateN45, h]

/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 2003: "até 20%" of the LPM. -/
def lpmRateMax2003 : Rate := 20000
/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 3 (vigor 1900-01-01). 2003: 5 % of acquisitions and variable
allowances. -/
def aquisicoesRate2003 : Rate := 5000
/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 2007: 40 % of the LPM. -/
def lpmRate2007 : Rate := 40000
/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 3 (vigor 1900-01-01). 2007: 5 % of SFA acquisitions and variable
allowances, except SNS and higher education. -/
def aquisicoesRate2007 : Rate := 5000

/-- LPM cativação rises 2003 → 2005 → 2007; the acquisitions rate of 2005 is three times that of 2003 and 2007. -/
theorem comparacao_anos :
    lpmRateMax2003 < lpmRate ∧ lpmRate < lpmRate2007 ∧
    geralRate = 3 * aquisicoesRate2003 ∧ geralRate = 3 * aquisicoesRate2007 := by decide

/-! ## Art. 3 — State property -/

structure Imovel where
  orgaoPublicoNaoEmpresarial : Bool -- Estado or public body not an empresa, fundação or associação pública
  segSocialArt24n3 : Bool           -- n.º 5 a)
  fefssReinvestido : Bool           -- n.º 5 b): FEFSS portfolio, proceeds reinvested in the Fund
  fgfJustica : Bool                 -- n.º 5 c)

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.os 1, 5 (vigor 2005-08-03). The regime applies to State / non-business
public bodies' property, except the three exclusions. -/
def regimeAplica (i : Imovel) : Bool :=
  i.orgaoPublicoNaoEmpresarial && !i.segSocialArt24n3 && !i.fefssReinvestido && !i.fgfJustica

inductive Procedimento | hastaPublica | ajusteDirecto | permuta
  deriving DecidableEq, Repr

structure Alienacao where
  imovel : Imovel
  autorizacaoFinancas : Bool
  procedimento : Procedimento
  casoDespachoNormativo : Bool  -- n.º 3: direct award in a case provided in the despacho normativo
  subsidiariaSagestamo : Bool   -- n.º 7: buyer is an exclusively public SAGESTAMO subsidiary
  deslocalizacaoAutorizada : Bool -- n.os 8-9: joint despacho in a relocation operation
  cessaoDefinitiva : Bool
  preco : Cents

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.os 1, 3, 4, 7, 8 (vigor 2005-08-03). Lawfulness of a sale or
encumbrance within the regime. -/
def alienacaoLicita (a : Alienacao) : Bool :=
  !regimeAplica a.imovel ||
  (a.autorizacaoFinancas &&
   (!a.cessaoDefinitiva || decide (a.preco > 0)) &&
   (match a.procedimento with
    | .hastaPublica => true
    | .ajusteDirecto => a.casoDespachoNormativo || a.subsidiariaSagestamo || a.deslocalizacaoAutorizada
    | .permuta => a.deslocalizacaoAutorizada))

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.º 6 (vigor 2005-08-03). The municipality of the location may pre-empt
an auction sale of an n.º 1 property, at the auction price and conditions. -/
def preferenciaMunicipal (i : Imovel) (p : Procedimento) : Bool :=
  i.orgaoPublicoNaoEmpresarial && p == .hastaPublica

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.º 11 (vigor 2005-08-03). At most 25 % of defence proceeds are State
revenue; the rest goes to the listed defence purposes. -/
def repartoDefesaValido (total receitaEstado : Cents) : Bool :=
  decide (0 ≤ receitaEstado) && decide (receitaEstado * 100 ≤ 25 * total)

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.º 12 (vigor 2005-08-03). Justice proceeds go wholly to the IGFPJ. -/
def receitaIGFPJ (total : Cents) : Cents := total

/-- Source: Lei 55-B/2004 [decreto] art. 3 n.º 13 (vigor 2005-08-03). Half-yearly report due within the 30 days
after the end of the semester. -/
def prazoRelatorio (fimSemestre : Date) : Date := fimSemestre.addDays 30

theorem relatorio_1_semestre_2005 : prazoRelatorio ⟨2005, 6, 30⟩ = ⟨2005, 7, 30⟩ := by decide

/-- A cessão definitiva at price zero is never lawful within the regime. -/
theorem cessao_gratuita_ilicita (a : Alienacao) (h : regimeAplica a.imovel = true)
    (hc : a.cessaoDefinitiva = true) (hp : a.preco = 0) : alienacaoLicita a = false := by
  simp [alienacaoLicita, h, hc, hp]

/-! ## Art. 5 — transfer authorizations -/

/-- Source: Lei 55-B/2004 [decreto] art. 5 2) (vigor 2005-08-03). Item 2 cap: 0,4 % of the programmes' execution,
at most 1 050 000 € (10⁻⁵ cent). -/
def limiteItem2 (execucao : Cents) : Int := min (execucao * 400) (105000000 * 100000)

/-- Kind of limit an authorization carries. -/
inductive Limite
  | ate (c : Cents)   -- "até ao montante/limite de", "montante máximo"
  | exato (c : Cents) -- "a verba de", "montante global de"
  | semMontante       -- bounded by its purpose only
  deriving Repr

/-- Source: Lei 55-B/2004 [decreto] art. 5 (vigor 2005-08-03). Limits of the items with a fixed amount (items 2 and
10 depend on a base, see `limiteItem2`, `transferenciaItem10Ok`; item 24 has two caps, 24a and 24b = 124). -/
def limite5 : Nat → Limite
  | 3 => .ate 395000000
  | 4 => .ate 50000000
  | 5 => .ate 380500000
  | 6 => .ate 15000000
  | 7 => .ate 575000000
  | 8 => .ate 120966200
  | 11 => .ate 685135300
  | 16 => .ate 296642700
  | 17 => .ate 90000000
  | 18 => .ate 65000000
  | 19 => .ate 49019600
  | 20 => .ate 15000000
  | 21 => .ate 14720000
  | 23 => .exato 428251300
  | 24 => .ate 169000000
  | 124 => .ate 250000000
  | 25 => .exato 26186900
  | 26 => .exato 1000000000
  | 27 => .exato 400000000
  | 30 => .exato 153800000
  | 32 => .ate 31500000000
  | _ => .semMontante

/-- Source: Lei 55-B/2004 [decreto] art. 5 (vigor 2005-08-03). A transfer under a fixed-limit item is within the
authorization (purpose fulfilled and amount within the limit). -/
def transferenciaOk (item : Nat) (montante : Cents) (finalidade : Bool) : Bool :=
  finalidade && match limite5 item with
    | .ate c => decide (0 ≤ montante ∧ montante ≤ c)
    | .exato c => decide (montante = c)
    | .semMontante => true

/-- Source: Lei 55-B/2004 [decreto] art. 5 10) (vigor 2005-08-03). Item 10: at most 10 % of the amount available
in 2005 for the purpose of Lei Orgânica 1/2003 art. 1 (parameter). -/
def transferenciaItem10Ok (disponivel2005 montante : Cents) (despachoConjunto : Bool) : Bool :=
  despachoConjunto && decide (0 ≤ montante ∧ montante * 10 ≤ disponivel2005)

/-- The item 2 cap is the 0,4 % share exactly when execution is at most 262 500 000 €. -/
theorem item2_teto (e : Cents) : limiteItem2 e = e * 400 ↔ e ≤ 26250000000 := by
  unfold limiteItem2; unfold Cents at *; omega

/-- Items 5 and 6 together fund the SNRIPD with at most 3 955 000 €. -/
theorem snripd_total (a b : Cents) (h5 : transferenciaOk 5 a true = true) (h6 : transferenciaOk 6 b true = true) :
    a + b ≤ 395500000 := by
  simp [transferenciaOk, limite5] at h5 h6; unfold Cents at *; omega

/-! ## Art. 7 -/

/-- Source: Lei 55-B/2004 [decreto] art. 7 (vigor 1900-01-01). Transfer to the Azores Regional Government for the
Faial/Pico reconstruction, from INH Programme 18: at most 25 380 000 €. -/
def transferenciaAcoresOk (montante : Cents) : Bool := decide (0 ≤ montante ∧ montante ≤ 2538000000)

/-! ## Art. 8 — SNS -/

/-- Source: Lei 55-B/2004 [decreto] art. 8 n.os 1, 2 (vigor 1900-01-01). A credit assignment may set default
interest below the legal rate only under the joint Finance/Health despacho. -/
def cessaoCreditosOk (taxaConvencionada taxaLegal : Rate) (despachoConjunto : Bool) : Bool :=
  decide (taxaLegal ≤ taxaConvencionada) || despachoConjunto

/-- Source: Lei 55-B/2004 [decreto] art. 8 n.º 4 (vigor 1900-01-01). IGIF loan: the Lei 91/2001 art. 25 n.º 3 and
art. 26 n.º 3 prerequisites met, at most 800 000 000 €. -/
def emprestimoIGIFOk (pressupostos : Bool) (montante : Cents) : Bool :=
  pressupostos && decide (0 ≤ montante ∧ montante ≤ 80000000000)

/-- Source: Lei 32-B/2002 [decreto] art. 8 n.º 4 (vigor 1900-01-01). 2003 IGIF loan ceiling: 300 000 000 €. -/
def tetoIGIF2003 : Cents := 30000000000

/-- Source: Lei 55-B/2004 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Amount above the portaria's ceiling on SNS
medicine spending, to be returned by the marketing-authorization holder. -/
def devolucaoMedicamentos (despesa teto : Cents) : Cents := max 0 (despesa - teto)

theorem igif_2005_vs_2003 (m : Cents) (h : m > tetoIGIF2003) (hm : m ≤ 80000000000) :
    emprestimoIGIFOk true m = true := by
  unfold tetoIGIF2003 at h; simp [emprestimoIGIFOk]; unfold Cents at *; omega

/-! ## Art. 9 — retention of transfers -/

inductive Credor | cga | adse | sns | segSocial | dgt | impostos | fundosComunitarios | outro
  deriving DecidableEq, Repr

inductive Destinatario | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 55-B/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Debts that justify a retention. -/
def credorElegivel : Credor → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 55-B/2004 [decreto] art. 9 n.os 1, 2, 4 (vigor 1900-01-01). A retention for a debt is lawful:
eligible, due and payable; for the regions at most 5 % of the Lei 13/98 art. 30 annual transfer; for
municipalities only as Lei 42/98 art. 8 allows. -/
def retencaoDividaOk (d : Destinatario) (c : Credor) (vencido exigivel : Bool)
    (montante transferenciaAnualLei13_98 : Cents) (lei42art8Permite : Bool) : Bool :=
  credorElegivel c && vencido && exigivel &&
  match d with
  | .organismoAutonomo => true
  | .regiaoAutonoma => decide (montante * 100 ≤ 5 * transferenciaAnualLei13_98)
  | .autarquia => lei42art8Permite

/-- Source: Lei 55-B/2004 [decreto] art. 9 n.os 3, 4 (vigor 1900-01-01). Retention / refusal of advance duodécimos
for a municipality whose bodies did not send the required information in time. -/
def retencaoInformacaoOk (informacaoTempestiva lei42art8Permite : Bool) : Bool :=
  !informacaoTempestiva && lei42art8Permite

/-! ## Art. 10 — municipal share in State taxes, 2005 -/

/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Municipal share in State taxes. -/
def participacaoMunicipios : Cents := 229602171200
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 2 (vigor 1900-01-01). FFF. -/
def fff : Cents := 18948478600
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Reinforcements included above
(municipalities, parishes) for the minimum growth. -/
def reforcoMunicipios : Cents := 2015644000
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Parish reinforcement. -/
def reforcoFreguesias : Cents := 293845200
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 4 (vigor 1900-01-01). 2005 rate of Lei 42/98 arts. 14-A n.º 1 and
15 n.º 4: 2 %. -/
def taxaCrescimento2005 : Rate := 2000
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Extra amount for the 2,5 % minimum growth of
the Lei 42/98 art. 14-A n.º 2 a) municipalities. -/
def acrescimoN5 : Cents := 240000000
/-- Source: Lei 55-B/2004 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Minimum growth for those municipalities. -/
def crescimentoMinimoN5 : Rate := 2500

/-- Source: Lei 55-B/2004 [decreto] art. 10 n.os 1, 5 (vigor 1900-01-01). Global municipal amount: reading A (added),
reading B (already in n.º 1). -/
def totalMunicipios (acrescido : Bool) : Cents :=
  if acrescido then participacaoMunicipios + acrescimoN5 else participacaoMunicipios

theorem n5_leituras : totalMunicipios true = 229842171200 ∧ totalMunicipios false = 229602171200 := by decide

/-- Amounts net of the n.º 3 reinforcements (the base before the minimum-growth top-up). -/
theorem bases_sem_reforco :
    participacaoMunicipios - reforcoMunicipios = 227586527200 ∧ fff - reforcoFreguesias = 18654633400 := by
  decide

/-! ## Art. 11 -/

/-- Source: Lei 55-B/2004 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Extended deadline of Lei 159/99 art. 4 n.º 1. -/
def prazoTransferenciaCompetencias : Date := ⟨2005, 12, 31⟩

/-- Source: Lei 55-B/2004 [decreto] art. 11 n.os 1-4 (vigor 1900-01-01). A transfer of competences / decree under
the n.os 2-3 authorizations / transfer of funds under n.º 4 is in time iff made in 2005 (n.º 1: by 2005-12-31). -/
def atoArt11Tempestivo (d : Date) : Bool :=
  decide (d ≤ prazoTransferenciaCompetencias) && decide (2005 ≤ d.y)

/-! ## Art. 13 — metropolitan areas and intermunicipal communities -/

/-- Source: Lei 55-B/2004 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Global amount: 3 000 000 €. -/
def verbaAreasMetropolitanas : Cents := 300000000

/-- Source: Lei 55-B/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Eligible iff created under Leis 10/2003 or
11/2003 and the creation was communicated to the DGAL by 2004-12-31. -/
def entidadeElegivel (criadaLeis10_11 : Bool) (comunicacao : Date) : Bool :=
  criadaLeis10_11 && decide (comunicacao ≤ ⟨2004, 12, 31⟩)

/-- Source: Lei 55-B/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Quarterly processing until the 15th of the
first month of the quarter (quarter 1..4). -/
def prazoTrimestral (trimestre : Nat) : Date := ⟨2005, 3 * (trimestre - 1) + 1, 15⟩

/-- Source: Lei 55-B/2004 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Direct proportionality of a sub-pool among
the entities: `aloc i * Σ x = pool * x i` for every entity (cross-multiplied). -/
def proporcional (pool : Cents) (xs alocs : List Int) : Bool :=
  xs.length == alocs.length &&
  (List.zip xs alocs).all (fun p => p.2 * xs.sum == pool * p.1)

/-- Source: Lei 55-B/2004 [decreto] art. 13 n.º 3 (vigor 1900-01-01). A distribution: the 3 000 000 € split into the
three criterion sub-pools; a) equally per entity, b) by number of member municipalities, c) by their share in
State taxes. -/
def distribuicaoValida (pa pb pc : Cents) (municipios participacao alocA alocB alocC : List Int) : Bool :=
  pa + pb + pc == verbaAreasMetropolitanas &&
  proporcional pa (municipios.map (fun _ => 1)) alocA &&
  proporcional pb municipios alocB && proporcional pc participacao alocC

theorem prazos_trimestrais :
    prazoTrimestral 1 = ⟨2005, 1, 15⟩ ∧ prazoTrimestral 2 = ⟨2005, 4, 15⟩ ∧
    prazoTrimestral 3 = ⟨2005, 7, 15⟩ ∧ prazoTrimestral 4 = ⟨2005, 10, 15⟩ := by decide

/-! ## Art. 17 — retention of municipal funds -/

/-- Source: Lei 55-B/2004 [decreto] art. 17 n.os 1, 4 (vigor 1900-01-01). Retention of 0,2 % of FBM + FGM + FCM of a
mainland municipality (10⁻⁵ cent), none if the GAT is extinct. -/
def retencaoFundos (continente gatExtinto : Bool) (fbm fgm fcm : Cents) : Int :=
  if continente && !gatExtinto then (fbm + fgm + fcm) * 200 else 0

/-- Source: Lei 55-B/2004 [decreto] art. 17 n.os 1-3 (vigor 1900-01-01). Split: one tenth DGAL own revenue, the rest
to the CCDR, metropolitan area or intermunicipal community on which the GAT depends (in Lisbon and Porto the
metropolitan area). -/
def repartoRetencao (r : Int) : Int × Int := (r / 10, r - r / 10)

theorem reparto_dgal (c g : Bool) (a b d : Cents) :
    (repartoRetencao (retencaoFundos c g a b d)).1 * 10 = retencaoFundos c g a b d := by
  unfold repartoRetencao retencaoFundos; split <;> omega

/-! ## Art. 19 — municipal borrowing in 2005 -/

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 1 (vigor 2005-08-03). Annual MLP debt service (incl. municipal
companies and associations) within the greater of 1/8 of FBM+FGM+FCM and 10 % of last year's investment
(compared ×40). -/
def encargosDentroLimite (encargos fundos investimentoAnterior : Cents) : Bool :=
  decide (40 * encargos ≤ max (5 * fundos) (4 * investimentoAnterior))

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.os 2, 6, 8 (vigor 2005-08-03). New MLP loans: barred to municipalities
already above the ceiling, unless the loan falls under the n.º 6 (EU co-financed) or n.º 8 (relevant public
interest) exceptions. -/
def podeContrairMLP (encargosExistentes fundos investimentoAnterior : Cents) (excecaoN6 excecaoN8 : Bool) : Bool :=
  encargosDentroLimite encargosExistentes fundos investimentoAnterior || excecaoN6 || excecaoN8

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 3 (vigor 2005-08-03). Rateio of the 2003 amortizations among the
eligible municipalities in proportion to FGM + FCM + FBM. -/
def rateioValido (amortizacoes2003 : Cents) (fundos quotas : List Int) : Bool :=
  proporcional amortizacoes2003 fundos quotas

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.os 4, 5 (vigor 2005-08-03). Aggregate net debt (SEC95) on 2005-12-31
not above that of 2004-12-31. -/
def congelamentoOk (endividamento2004 endividamento2005 : Cents) : Bool :=
  decide (endividamento2005 ≤ endividamento2004)

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 6 b) (vigor 2005-08-03). The ten project typologies. -/
inductive Tipologia
  | saneamento | acolhimentoIndustrial | comercio | turismoNatureza | educativo | viasMunicipais
  | reconversaoUrbana | desportivos | culturais | sociedadeInformacao | outra
  deriving DecidableEq, Repr

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 6 b) (vigor 2005-08-03). Typology eligible. -/
def tipologiaElegivel (t : Tipologia) : Bool := t != .outra

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 6 b), 7 b) (vigor 2005-08-03). Homologation/approval between July 2004
and 2005-12-31. -/
def dataElegivel (d : Date) : Bool := decide (⟨2004, 7, 1⟩ ≤ d) && decide (d ≤ ⟨2005, 12, 31⟩)

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 6 (vigor 2005-08-03). EU co-financed loan excepted from n.os 2-3:
FEDER (QCA 2000-2006) or Cohesion Fund project, credit ≤ 75 % of the national public participation, eligible date
and typology. -/
def excecaoN6 (fedrOuCoesao : Bool) (credito participacaoNacional : Cents) (homologacao : Date)
    (t : Tipologia) : Bool :=
  fedrOuCoesao && decide (credito * 100 ≤ 75 * participacaoNacional) && dataElegivel homologacao &&
  tipologiaElegivel t

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 7 (vigor 2005-08-03). INTERREG III short-term loan excepted from
Lei 42/98 art. 24 n.º 1: ≤ 75 % of the public participation, infrastructure/equipment approved in the window with
an n.º 6 typology, intention stated on submission or (applications already filed) communicated within 15 working
days of receiving the approval, and identified in the accounts. -/
def excecaoN7 (credito participacaoPublica : Cents) (aprovacao : Date) (t : Tipologia)
    (candidaturaJaApresentada intencaoNaCandidatura : Bool) (diasUteisAteComunicacao : Nat)
    (identificadoContabilidade : Bool) : Bool :=
  decide (credito * 100 ≤ 75 * participacaoPublica) && dataElegivel aprovacao && tipologiaElegivel t &&
  (if candidaturaJaApresentada then decide (diasUteisAteComunicacao ≤ 15) else intencaoNaCandidatura) &&
  identificadoContabilidade

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 9 (vigor 2005-08-03). Financial-restructuring loan (Lei 42/98
art. 25) regardless of the rateio: no increase of net debt and the DL 258/79 study sent beforehand to the DGO. -/
def saneamentoOk (aumentaEndividamentoLiquido estudoEnviado : Bool) : Bool :=
  !aumentaEndividamentoLiquido && estudoEnviado

/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 11 (vigor 2005-08-03). Communication to the DGAL of the share of the
rateio to be used, by 31 August (2005). -/
def comunicacaoRateioTempestiva (d : Date) : Bool := decide (d ≤ ⟨2005, 8, 31⟩)

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 1 (vigor 1900-01-01). 2003 ceiling: same greater of 1/8 of the
funds and 10 % of the previous year's investment. -/
def encargosDentroLimite2003 (encargos fundos investimentoAnterior : Cents) : Bool :=
  decide (80 * encargos ≤ max (10 * fundos) (8 * investimentoAnterior))

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 6 (vigor 1900-01-01). 2003 EURO 2004 exception: n.os 2, 3 and 4. -/
def excecionados2003 : List Nat := [2, 3, 4]
/-- Source: Lei 55-B/2004 [decreto] art. 19 n.º 6 (vigor 2005-08-03). 2005 EU co-financing exception: n.os 2 and 3. -/
def excecionados2005 : List Nat := [2, 3]

/-- The 2005 exception no longer reaches the net-debt freeze. -/
theorem excecoes_2005_vs_2003 : 4 ∈ excecionados2003 ∧ 4 ∉ excecionados2005 := by decide

/-- The 2003 and 2005 debt-service ceilings coincide (only the rateio base year and the exceptions change). -/
theorem teto_2005_igual_2003 (e f i : Cents) :
    encargosDentroLimite e f i = encargosDentroLimite2003 e f i := by
  unfold encargosDentroLimite encargosDentroLimite2003; unfold Cents at *
  simp only [decide_eq_decide]; omega

/-- The binding ceiling is 10 % of investment exactly when that exceeds 1/8 of the funds. -/
theorem teto_investimento (e f i : Cents) (h : 4 * i ≥ 5 * f) :
    encargosDentroLimite e f i = true ↔ 10 * e ≤ i := by
  unfold encargosDentroLimite; unfold Cents at *
  simp only [decide_eq_true_eq]
  constructor <;> intro h' <;> omega

/-! ## Art. 22 — social complements -/

/-- Source: Lei 55-B/2004 [decreto] art. 22 (vigor 1900-01-01). State-budget share of the social complements that
secure the minimum pensions, when their charges exceed the social pension: 75 % (10⁻⁵ cent). -/
def financiamentoOE (encargos : Cents) (excedePensaoSocial : Bool) : Int :=
  if excedePensaoSocial then encargos * 75000 else 0

/-- Source: Lei 32-B/2002 [decreto] art. 21 (vigor 1900-01-01). 2003 State share: 25 %. -/
def financiamentoOE2003 (encargos : Cents) (excedePensaoSocial : Bool) : Int :=
  if excedePensaoSocial then encargos * 25000 else 0

theorem complementos_triplicam (e : Cents) (b : Bool) :
    financiamentoOE e b = 3 * financiamentoOE2003 e b := by
  unfold financiamentoOE financiamentoOE2003; split <;> omega

/-! ## Art. 24 — FEFSS -/

/-- Source: Lei 55-B/2004 [decreto] art. 24 n.os 1, 3 (vigor 2005-08-03). Amount to the FEFSS (10⁻⁵ cent): the
chosen share (≤ 2 percentage points) of the workers' contribution base, plus all annual balances of the
contributory subsystem and property proceeds. `none` if more than 2 points. -/
def transferenciaFEFSS (baseQuotizacoes : Cents) (pontos : Rate) (saldos receitaPatrimonio : Cents) : Option Int :=
  if 0 ≤ pontos ∧ pontos ≤ 2000 then some (baseQuotizacoes * pontos + (saldos + receitaPatrimonio) * 100000)
  else none

/-! ## Art. 34 — ISP additional -/

/-- Source: Lei 55-B/2004 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Additional in milli-cent per litre: petrol
0,005 €, road / coloured-marked diesel 0,0025 €. -/
def adicionalPorLitro (gasolina : Bool) : Int := if gasolina then 500 else 250

/-- Source: Lei 55-B/2004 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Revenue of the DL 63/2004 fund (milli-cent),
capped at 30 000 000 € a year. -/
def receitaFundo (litrosGasolina litrosGasoleo : Int) : Int :=
  min (litrosGasolina * 500 + litrosGasoleo * 250) (3000000000 * 1000)

/-- Source: Lei 55-B/2004 [decreto] art. 34 n.º 7 b) iv) (vigor 1900-01-01). Volume of bio-ETBE counted as biofuel:
47 % (in units of 1/100 litre). -/
def bioETBEBiocombustivel (volume : Int) : Int := volume * 47

/-- Source: Lei 53-A/2006 [decreto] art. 72 n.º 1 (vigor 1900-01-01). 2007 additional, milli-cent per litre. -/
def adicionalPorLitro2007 (gasolina : Bool) : Int := if gasolina then 500 else 250

theorem adicional_inalterado_2007 (g : Bool) : adicionalPorLitro g = adicionalPorLitro2007 g := rfl

/-- The 30 M€ cap binds from 6 000 000 000 litres of petrol alone. -/
theorem teto_fundo_gasolina (l : Int) (h : l ≥ 6000000000) : receitaFundo l 0 = 3000000000000 := by
  unfold receitaFundo; omega

/-! ## Art. 36 — ICi / ICa authorization -/

/-- Segment bounds: average, max, min variation per bracket (milli-percent). -/
structure Segmento where
  media : Rate
  max : Rate
  min : Rate
  deriving Repr

/-- Source: Lei 55-B/2004 [decreto] art. 36 (vigor 1900-01-01). Segments a)-j) (f) kept at the current level). -/
def segmento : Char → Segmento
  | 'a' => ⟨4250, 4500, 4000⟩
  | 'b' => ⟨3060, 12520, -4060⟩
  | 'c' => ⟨3480, 12730, -3400⟩
  | 'd' => ⟨2920, 12520, -4060⟩
  | 'e' => ⟨3020, 12520, -3780⟩
  | 'f' => ⟨0, 0, 0⟩
  | 'g' => ⟨1600, 7600, -2780⟩
  | 'h' => ⟨2120, 10470, 4440⟩
  | 'i' => ⟨2000, 11230, -4530⟩
  | 'j' => ⟨2150, 11440, -4530⟩
  | _ => ⟨0, 0, 0⟩

/-- Source: Lei 55-B/2004 [decreto] art. 36 (vigor 1900-01-01). A bracket table (weight, variation) complies: every
variation within the bounds and the weighted average equal to the stated average. -/
def conforme (s : Segmento) (escaloes : List (Int × Rate)) : Bool :=
  escaloes.all (fun p => decide (0 ≤ p.1 ∧ s.min ≤ p.2 ∧ p.2 ≤ s.max)) &&
  decide ((escaloes.map (fun p => p.1 * p.2)).sum = s.media * (escaloes.map (·.1)).sum)

theorem soma_ponderada_ge (m : Int) (l : List (Int × Int)) (h : ∀ p ∈ l, 0 ≤ p.1 ∧ m ≤ p.2) :
    m * (l.map (·.1)).sum ≤ (l.map (fun p => p.1 * p.2)).sum := by
  induction l with
  | nil => simp
  | cons q t ih =>
    simp only [List.map_cons, List.sum_cons]
    have hq := h q (List.mem_cons_self ..)
    have ht := ih (fun p hp => h p (List.mem_cons_of_mem _ hp))
    have : m * q.1 ≤ q.1 * q.2 := by
      rw [Int.mul_comm]; exact Int.mul_le_mul_of_nonneg_left hq.2 hq.1
    rw [Int.mul_add]; omega

/-- Finding: 36 h) lacks «menos» before 4,44 %. With the limit as printed no bracket table with
positive total weight complies, which shows the slip. Only the slip is claimed, not that the
authorization cannot be complied with. -/
theorem conforme_alinea_h_literal_eq_false (l : List (Int × Rate)) (hw : 0 < (l.map (·.1)).sum) :
    conforme (segmento 'h') l = false := by
  cases hc : conforme (segmento 'h') l with
  | false => rfl
  | true =>
    exfalso
    simp only [conforme, segmento, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hc
    obtain ⟨hall, hsum⟩ := hc
    have := soma_ponderada_ge 4440 l (fun p hp => ⟨(hall p hp).1, (hall p hp).2.1⟩)
    unfold Rate at *
    omega

/-- With "menos 4,44 %" the segment is satisfiable (single bracket at the average). -/
theorem alinea_h_com_menos_satisfazivel :
    conforme { segmento 'h' with min := -4440 } [(1, 2120)] = true := by decide

/-- Every other segment's average lies within its bounds. -/
theorem medias_dentro_limites :
    ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'i', 'j'].all
      (fun c => decide ((segmento c).min ≤ (segmento c).media ∧ (segmento c).media ≤ (segmento c).max)) = true := by
  decide

/-! ## Art. 38 — IMV -/

/-- Source: Lei 55-B/2004 [decreto] art. 38 (vigor 1900-01-01). Updated IMV table value: +2 % (10⁻⁵ cent). -/
def imvActualizado (valor : Cents) : Int := valor * 102000

/-- Source: Lei 53-A/2006 [decreto] art. 81 (vigor 1900-01-01). 2007 update: +2,1 % (10⁻⁵ cent). -/
def imvActualizado2007 (valor : Cents) : Int := valor * 102100

theorem imv_2005_menor_2007 (v : Cents) (h : 0 < v) : imvActualizado v < imvActualizado2007 v := by
  unfold imvActualizado imvActualizado2007; unfold Cents at *; omega

/-! ## Art. 52 / 63 — assumption of liabilities -/

inductive Operacao52
  | aquisicaoCreditos -- a)
  | assuncaoPassivos  -- b)
  deriving DecidableEq, Repr

/-- Source: Lei 55-B/2004 [decreto] art. 63 (vigor 1900-01-01). Extra net direct borrowing for the art. 52 and
art. 53 operations: at most 900 000 000 €. -/
def tetoArt63 : Cents := 90000000000

/-- Source: Lei 55-B/2004 [decreto] art. 52 (vigor 2005-08-03). An operation is authorized when it is in the stated
context (restructuring / financial-recovery plan, liquidation or extinction; for a) also credits held by public
companies on public companies) and, with the other art. 52 and art. 53 operations, stays within the art. 63
ceiling. -/
def operacao52Ok (_op : Operacao52) (contextoPrevisto : Bool) (montante acumulado52e53 : Cents) : Bool :=
  contextoPrevisto && decide (0 ≤ montante ∧ acumulado52e53 + montante ≤ tetoArt63)

end Law.Acts.Lei_55_B_2004.P013
