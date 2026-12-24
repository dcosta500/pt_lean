import Law.Common
import Law.Prazos.Counting

/-!
# Orçamento do Estado para 2009 (Lei 64-A/2008): cativações, imóveis, autarquias, regimes transitórios, FIIAH

## Articles formalized (source: `Lei 64-A/2008`, ctx `[decreto]`, consolidated text in `data/dre.sqlite3`)
* art. 2 (cativações and their exceptions, descativação, redistribution), art. 4 (percentage ceilings on the use of the
  proceeds of real-estate sales), art. 5 (deadlines of the public real-estate programme), art. 8 (suspension of
  reorganisations, creation of services, joint dispatch), art. 12 (retention of transfers), art. 16 (ADSE enrolment),
  art. 20 (opinion on admissions), art. 42 (municipal and parish funds for 2009), art. 43 and 45 (time limits of the
  authorisations), art. 47, art. 50 (0,1 % of the FEF), art. 56 (FEFSS), art. 69 (IRS: disabled taxpayers in 2009),
  art. 71 (IRC: waste-treatment provisions), art. 87 (petroleum surcharge), art. 103 and 104 (FIIAH regime: all nine
  items of the quoted regime and n.º 2). Art. 174 (entry into force), from outside the batch, gives
  `inicioVigencia`.
* Triaged (`results/triage/Lei_64_A_2008_001.jsonl`): art. 21, 74, 106.

## Modelling choices and readings
* Money is in cents, rates in milli-percent (`Law.Common`). Where a rule is "x % of y" and the statute says nothing on
  rounding, the test is exact (`withinPct`: `x * 100000 ≤ y * r`) and amounts are in units of 10⁻⁵ cent (`scaled`); the
  few places that divide (`/`) round down and say so.
* Art. 2: each of n.ºs 1-5 is a separate function of a `Verba`; a verba that falls under several paragraphs is frozen
  under each (the amounts are summed in `cativoTotal`; this is a reading, the text never says whether the paragraphs
  cumulate). "Serviços e fundos autónomos pertencentes ao SNS e ao ensino superior" (n.º 6) is read as "autonomous
  services and funds belonging to the SNS or to higher education", so an integrated SNS service is *not* exempt from
  n.º 5 (it is exempt from n.º 3, which exempts everything of the SNS and higher education).
* Art. 4 n.º 4: "percentagens superiores" is read as an override that can only raise the ceiling, capped at 100 %.
  Facts of judgment (that the purpose is one of those listed, that the case is "especial e devidamente fundamentado")
  are `Bool` inputs.
* Art. 5 n.º 1 c): "no final de cada semestre" is read as the date by which the service informs, so
  a semester that ends on a Sunday or holiday gives until the next working day (`fimParaAto`, CC
  art. 279 e); a Saturday does not move the date). In the other reading the words only say to which
  moment the information refers, and the text sets no date for the delivery. Regime §9 n.º 2 ("no
  termo daquele prazo") is read in the same way.
* Art. 5 n.º 4 also covers n.º 1 d) (information for the inventory). `sujeitoADisciplinar` does not
  test it, because its dates come from a programme still to be approved.
* Arts. 8 n.ºs 1 and 2, 20 and 43 n.º 3 only state their end, 31 December 2009. They start with the
  Lei, on 1 January 2009 (art. 174), so they say nothing about an act of 2008.
* Art. 12: the 5 % ceiling of n.º 2 is a ceiling on the retention for debts (n.º 1); the retention for late information
  (n.º 4) is left to the budget-execution decree-law and has no ceiling in this text. The 5 % is
  tested against each retention, while the text limits what is retained from the annual transfer:
  with several retentions in a year, `retido` has to be their sum, and `divida` the total of the
  debts that they satisfy.
* Art. 16 n.º 2: "seis meses a contar de 1 de Janeiro de 2009" is `addMonths 2009-01-01 6` (CC art. 279: the start day is
  excluded), so the last day is 2009-07-01.
* Art. 42 n.º 3: the tax deduction (to the "colecta") is read as the amount by which the municipality's variable share is
  below column (5): `col5 - col7` when positive.
* Art. 42 n.º 4 cites the Local Finance Law as «Lei n.º 2/2007, de 15 de Fevereiro», and n.ºs 2, 3,
  5, 7 and 11 as «de 15 de Janeiro», which is its date in the DB. The number identifies the act, so
  the slip has no effect.
* Art. 69 n.º 1-2: the excluded 10 % is `bruto / 10`, rounded down in the taxpayer's disfavour by less than one cent.
* Art. 71 n.º 1: the four fiscal years are the four years *before* the year of the balance, as written
  ("quatro exercícios anteriores"); the balance is divided by four with the remainder, < 4 cents, unassigned.
* Art. 69 n.º 3 and art. 71 n.º 2 take the date of entry into force as a parameter; it is
  `inicioVigencia` (art. 174).
* Art. 103: the Lei is in force from the start of 1 January 2009, so that day already counts and the
  five years end with 31 December 2013. Regime §8 n.º 1 has that window in words: «entre 1 de
  Janeiro de 2009 e 31 de Dezembro de 2013». In the other reading, the first day is not counted (CC
  art. 279 b) and c), as in art. 16 n.º 2 above) and the five years end with 1 January 2014. That
  is a holiday, but the end stays there: the five years are the time during which the regime lasts,
  and not a period for an act, which is what CC art. 279 e) moves (to 2 January).
* Arts. 103 and 104, later amendments: the DB still has the original text of both articles, and this
  module formalizes that text. It is no longer the current one:
  - art. 103 says «durante os cinco anos subsequentes à entrada em vigor da presente lei»; Lei
    83-C/2013 art. 234 says «É prorrogado até 31 de dezembro de 2015 o prazo para constituição» and
    also the period for the funds to acquire properties;
  - regime §8 n.º 1 says «constituídos entre 1 de Janeiro de 2009 e 31 de Dezembro de 2013»; in Lei
    83-C/2013 art. 235 it says «entre 1 de janeiro de 2009 e 31 de dezembro de 2015». The new n.ºs
    14 to 16 withdraw the exemptions of n.ºs 6 to 8 from buildings without a lease within three
    years, and art. 236 applies them to buildings acquired before 2014, counted from 1 January 2014;
  - art. 104 n.º 2 says «vigora até 31 de Dezembro de 2020»; Lei 75-B/2020 art. 398 extends regime
    §8 to 31 December 2025, «Para efeitos de aplicação do n.º 6 do artigo 71.º do EBF».
* Art. 104 (FIIAH regime, items quoted inside n.º 1, cited below as "regime §k"): the 20 % limit on one participant is read as
  attached to the public-subscription clause (it follows "cuja"); the "média dos valores ... dos últimos seis meses" of
  §4 n.º 2 is read as the ratio of the six-month averages (average housing assets over average total assets).
  In the year after a capital increase, §4 n.º 2 is read as leaving the whole amount of the increase
  out of the total assets, even if part of it was already spent on housing. The other reading would
  also leave out the housing bought with that money, which the text gives no way to identify.
  The «primeiro ano de actividade» of §3 n.º 1 is counted from the constitution of the fund, the
  date that §4 n.º 2 also uses; the text could also mean the first operation, which would end later.
  Arrears of more than three months (§5 n.º 5) end the option for good: «cessa», and nothing in the
  text brings it back when the tenant pays later.
  Portarias to be issued (§5 n.ºs 6-7, §7 n.º 6) and the criteria of competence of the commission members are left out.
* Art. 20 n.º 2, 43 n.º 2, 45 n.ºs 3 and 6, art. 8 n.º 3 (the budget-alteration authorisation is modelled only by its purpose
  condition) are descriptive or open-textured and not modelled beyond what is said above.

## Findings
None.

## Left out
* art. 4 n.º 9 and art. 12 n.º 3 salvaguardas (references), art. 16 n.º 3, art. 42 n.ºs 7-8 (what the FFF includes),
  the condition of art. 42 n.º 9 that the charges respect art. 27 of Lei 169/99,
  regime §5 n.ºs 1-2 (the lease with the seller and the information given before the sale), regime
  §7 n.ºs 3 and 5 (tasks and working rules of the committee), regime §5 n.ºs 6-7 and §7 n.º 6
  (portarias), regime §8 n.º 11 (who files returns).
-/

namespace Law.Acts.Lei_64_A_2008.P001

open Law
open Law.Prazos (Cal addMonths ccOpen pt roll)

/-- `x` does not exceed `r` milli-percent of `base`, exactly. -/
abbrev withinPct (x base : Int) (r : Int) : Prop := x * 100000 ≤ base * r

/-! ## Dates common to several articles -/

/-- Source: Lei 64-A/2008 [decreto] art. 174 (vigor 1900-01-01), «A presente lei entra em vigor no
dia 1 de Janeiro de 2009». -/
def inicioVigencia : Date := ⟨2009, 1, 1⟩

/-- The rules that end on 31 December 2009 cover the acts of 2009, not those of 2008.

Source: Lei 64-A/2008 [decreto] arts. 8 n.ºs 1 and 2, 20, 43 n.º 3 and 174 (vigor 1900-01-01). -/
def noPeriodoDe2009 (data : Date) : Bool :=
  decide (inicioVigencia ≤ data) && decide (data ≤ ⟨2009, 12, 31⟩)

/-- Last day for an act due on the date `fim`: a Sunday or holiday passes to the next working day.

Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01), «O prazo que termine em domingo ou dia
feriado transfere-se para o primeiro dia útil». -/
def fimParaAto (C : Cal) (fim : Date) : Nat := roll (ccOpen C) fim.toDays

/-! ## Art. 2 — cativações -/

/-- Whether a budget item belongs to an integrated service or to an autonomous service or fund. -/
inductive Orcamento
  | integrado
  | autonomo
  deriving DecidableEq, Repr

/-- A budget item, described by the paragraphs of art. 2 it falls under and by the exemption facts. `base` is the
amount to which the paragraph's percentage applies (total of the verbas, or initial allocation in n.º 5). -/
structure Verba where
  base : Int
  orcamento : Orcamento
  /-- afecta à Lei de Programação Militar (n.º 1) -/
  lpm : Bool
  /-- afecta à Lei de Programação de Instalações e Equipamentos das Forças de Segurança (n.º 6) -/
  lpifs : Bool
  /-- capítulo 50 do Orçamento do Estado, financiamento nacional (n.º 2) -/
  cap50Nacional : Bool
  /-- verbas de funcionamento de serviços e organismos da administração central (n.º 3) -/
  funcionamentoCentral : Bool
  /-- alíneas C0 or D0 of «Remunerações certas e permanentes» (n.º 4) -/
  remunC0D0 : Bool
  /-- rubricas 020213, 020214, 020220, 020225 in the funcionamento budgets (n.º 5) -/
  rubricaN5 : Bool
  sns : Bool
  ensinoSuperior : Bool
  /-- orçamentado no âmbito da Assembleia da República or da Presidência da República (n.º 7) -/
  arOuPR : Bool

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 35 % of the verbas afectas à LPM are frozen. -/
def cativoN1 (v : Verba) : Int := if v.lpm then scaled v.base 35000 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 2 (vigor 1900-01-01). 7,5 % of the capítulo 50 expenditure in national
financing is frozen. -/
def cativoN2 (v : Verba) : Int := if v.cap50Nacional then scaled v.base 7500 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 3 (vigor 1900-01-01). 2,5 % of the running budgets of central-administration
services, except those of the SNS and of higher education, is frozen (n.º 7: not in the AR or PR). -/
def cativoN3 (v : Verba) : Int :=
  if v.funcionamentoCentral && !(v.sns || v.ensinoSuperior) && !v.arOuPR then scaled v.base 2500 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 4 (vigor 1900-01-01). 25 % of the verbas C0 and D0 of integrated services
and of autonomous services and funds is frozen (n.º 7: not in the AR or PR). -/
def cativoN4 (v : Verba) : Int := if v.remunC0D0 && !v.arOuPR then scaled v.base 25000 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 6 (vigor 1900-01-01). The n.º 5 exceptions: LPM, LPIEFS, and the budgets of
autonomous services and funds of the SNS or of higher education. -/
def excetuadoN5 (v : Verba) : Bool :=
  v.lpm || v.lpifs || (decide (v.orcamento = Orcamento.autonomo) && (v.sns || v.ensinoSuperior))

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 5 (vigor 1900-01-01). 20 % of the initial allocations of the four rubricas is
frozen, unless excepted by n.º 6 or (n.º 7) belonging to the AR or PR. -/
def cativoN5 (v : Verba) : Int :=
  if v.rubricaN5 && !excetuadoN5 v && !v.arOuPR then scaled v.base 20000 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Total frozen amount of a verba, the paragraphs summed
(units of 10⁻⁵ cent). -/
def cativoTotal (v : Verba) : Int := cativoN1 v + cativoN2 v + cativoN3 v + cativoN4 v + cativoN5 v

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 8 (vigor 1900-01-01). Unfreezing needs exceptional reasons and the authorisation
of the finance minister, who decides the amounts. -/
def descativacaoPermitida (razoesExcecionais autorizacaoMinistroFinancas : Bool) : Bool :=
  razoesExcecionais && autorizacaoMinistroFinancas

/-- Source: Lei 64-A/2008 [decreto] art. 2 n.º 9 (vigor 1900-01-01). The freeze of n.ºs 1 to 3 and 5 (not 4) may be
redistributed among services within the same ministry by dispatch of the minister. -/
def redistribuicaoPermitida (n : Nat) (mesmoMinisterio despachoDoMinistro : Bool) : Bool :=
  (n == 1 || n == 2 || n == 3 || n == 5) && mesmoMinisterio && despachoDoMinistro

theorem cativoN5_lpm (v : Verba) (h : v.lpm = true) : cativoN5 v = 0 := by
  simp [cativoN5, excetuadoN5, h]

/-- AR and PR items are subject only to n.ºs 1 and 2. -/
theorem arPR_so_n1_n2 (v : Verba) (h : v.arOuPR = true) :
    cativoN3 v = 0 ∧ cativoN4 v = 0 ∧ cativoN5 v = 0 := by
  simp [cativoN3, cativoN4, cativoN5, h]

/-- The exception in n.º 6 covers only autonomous SNS/higher-education services: an integrated SNS service with one of the
rubricas is frozen at 20 %, although the same service is exempt from n.º 3. -/
theorem sns_integrado_sujeito_n5 (b : Int) :
    cativoN5 { base := b, orcamento := .integrado, lpm := false, lpifs := false, cap50Nacional := false,
               funcionamentoCentral := true, remunC0D0 := false, rubricaN5 := true, sns := true,
               ensinoSuperior := false, arOuPR := false } = scaled b 20000 ∧
    cativoN3 { base := b, orcamento := .integrado, lpm := false, lpifs := false, cap50Nacional := false,
               funcionamentoCentral := true, remunC0D0 := false, rubricaN5 := true, sns := true,
               ensinoSuperior := false, arOuPR := false } = 0 := by
  simp [cativoN5, cativoN3, excetuadoN5, scaled]

theorem cativoN5_le (v : Verba) (h : 0 ≤ v.base) : cativoN5 v ≤ v.base * 20000 := by
  unfold cativoN5 scaled
  split <;> omega

/-- At most 70 % is frozen (35 + 7,5 + 2,5 + 25): a verba of the LPM is outside n.º 5 (n.º 6), and
without the 35 % of the LPM the other four paragraphs add up to 55 %. -/
theorem cativoTotal_le (v : Verba) (h : 0 ≤ v.base) : cativoTotal v ≤ scaled v.base 70000 := by
  have h2 : cativoN2 v ≤ v.base * 7500 := by
    unfold cativoN2 scaled
    split <;> omega
  have h3 : cativoN3 v ≤ v.base * 2500 := by
    unfold cativoN3 scaled
    split <;> omega
  have h4 : cativoN4 v ≤ v.base * 25000 := by
    unfold cativoN4 scaled
    split <;> omega
  unfold cativoTotal scaled
  cases hl : v.lpm with
  | true =>
    have h1 : cativoN1 v = v.base * 35000 := by simp [cativoN1, scaled, hl]
    have h5 := cativoN5_lpm v hl
    omega
  | false =>
    have h1 : cativoN1 v = 0 := by simp [cativoN1, hl]
    have h5 := cativoN5_le v h
    omega

/-- The freeze of n.º 4 can be unfrozen (n.º 8 covers n.ºs 1-5) but never redistributed (n.º 9). -/
theorem n4_nao_redistribuivel (a b : Bool) : redistribuicaoPermitida 4 a b = false := by
  simp [redistribuicaoPermitida]

/-! ## Art. 4 — proceeds of real-estate sales -/

/-- Destinations of the proceeds of sale or encumbrance of State real estate (n.ºs 1 to 7). -/
inductive Destino
  | servicoProprietario   -- n.º 1
  | segurancaInterna      -- n.º 2
  | negociosEstrangeiros  -- n.º 3
  | defesaNacional        -- n.º 5 a)
  | justica               -- n.º 5 b)
  | saude                 -- n.º 5 c)
  | turismoDePortugal     -- n.º 6
  | casaPia               -- n.º 7
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Ceilings, in milli-percent, on the share of the proceeds that
may go to each destination: up to 50 % to the service or owner (n.º 1), 75 % for internal administration (n.º 2) and foreign
affairs (n.º 3), 100 % for defence, justice, health (n.º 5), Turismo de Portugal (n.º 6) and Casa Pia (n.º 7). -/
def tetoPct : Destino → Int
  | .servicoProprietario => 50000
  | .segurancaInterna => 75000
  | .negociosEstrangeiros => 75000
  | .defesaNacional => 100000
  | .justica => 100000
  | .saude => 100000
  | .turismoDePortugal => 100000
  | .casaPia => 100000

/-- Source: Lei 64-A/2008 [decreto] art. 4 n.º 4 (vigor 1900-01-01). In special, duly grounded cases the finance minister may fix
a higher percentage if the proceeds go to investment, acquisition, rehabilitation or construction of the services' premises;
read as an override that can only raise the ceiling, never above 100 %. -/
def tetoEfetivo (d : Destino) (percentagemDoMinistro : Option Int) (casoEspecialFundamentado destinadoInvestimento : Bool) : Int :=
  match percentagemDoMinistro with
  | some r => if casoEspecialFundamentado && destinadoInvestimento && tetoPct d < r then min r 100000 else tetoPct d
  | none => tetoPct d

/-- Source: Lei 64-A/2008 [decreto] art. 4 n.º 5 (vigor 1900-01-01). An allocation of `afetado` out of `produto` is lawful when it
is non-negative, within the effective ceiling, and the purpose required for the destination (listed purposes of n.º 5, of n.º 6
and n.º 7, which are `Bool` inputs of judgment) is met. -/
def afetacaoValida (d : Destino) (pct : Option Int) (casoEspecial investimento finalidadeOk : Bool)
    (produto afetado : Int) : Prop :=
  0 ≤ afetado ∧ withinPct afetado produto (tetoEfetivo d pct casoEspecial investimento) ∧ finalidadeOk = true

/-- Source: Lei 64-A/2008 [decreto] art. 4 n.º 8 (vigor 1900-01-01). What is not allocated is State revenue. -/
def remanescente (produto afetado : Int) : Int := produto - afetado

theorem tetoPct_le (d : Destino) : tetoPct d ≤ 100000 := by cases d <;> decide

theorem tetoEfetivo_le_100 (d : Destino) (p : Option Int) (a b : Bool) : tetoEfetivo d p a b ≤ 100000 := by
  have := tetoPct_le d
  unfold tetoEfetivo
  cases p with
  | none => exact this
  | some r => dsimp only; split <;> omega

theorem tetoEfetivo_ge_base (d : Destino) (p : Option Int) (a b : Bool) : tetoPct d ≤ tetoEfetivo d p a b := by
  unfold tetoEfetivo
  cases p with
  | none => exact Int.le_refl _
  | some r =>
    have := tetoPct_le d
    dsimp only
    split
    · rename_i hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      omega
    · exact Int.le_refl _

/-- A lawful allocation never exceeds the proceeds, so the remainder (State revenue) is never negative. -/
theorem remanescente_nao_negativo (d : Destino) (p : Option Int) (a b c : Bool) (produto afetado : Int)
    (hp : 0 ≤ produto) (h : afetacaoValida d p a b c produto afetado) : 0 ≤ remanescente produto afetado := by
  obtain ⟨_, h2, _⟩ := h
  have ht := tetoEfetivo_le_100 d p a b
  have : produto * tetoEfetivo d p a b ≤ produto * 100000 := Int.mul_le_mul_of_nonneg_left ht hp
  unfold remanescente
  unfold withinPct at h2
  omega

/-- The minister's override works only with the grounded case and the investment purpose. -/
theorem ministro_eleva_so_com_condicoes :
    tetoEfetivo .servicoProprietario (some 90000) true true = 90000 ∧
    tetoEfetivo .servicoProprietario (some 90000) false true = 50000 ∧
    tetoEfetivo .servicoProprietario (some 90000) true false = 50000 ∧
    tetoEfetivo .saude (some 40000) true true = 100000 := by decide

/-! ## Art. 5 — deadlines of the public real-estate programme -/

/-- Source: Lei 64-A/2008 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Deadline of the programme of valuations and of the
registry information: 2009-03-31 (n.º 1 a) and b)); the same date binds the ministries' plans (n.º 2). -/
def prazoProgramaImoveis : Date := ⟨2009, 3, 31⟩

/-- A delivery is on time when it exists and is made by the deadline. -/
def entregueATempo (entrega : Option Date) : Bool :=
  match entrega with
  | some d => decide (d ≤ prazoProgramaImoveis)
  | none => false

/-- Source: Lei 64-A/2008 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). Half-yearly report of properties still to regularise:
read as due on the last day of the semester (`semestre` 1 or 2). -/
def fimDoSemestre (ano semestre : Nat) : Date := if semestre = 1 then ⟨ano, 6, 30⟩ else ⟨ano, 12, 31⟩

/-- A half-yearly report is on time when delivered by the end of the semester it concerns, or by the
next working day if that end is a Sunday or holiday (`fimParaAto`).

Source: Lei 64-A/2008 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01), «no final de cada semestre de
cada ano civil»; DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def relatorioSemestralATempo (C : Cal) (ano semestre : Nat) (entrega : Option Date) : Bool :=
  match entrega with
  | some d => decide (d.toDays ≤ fimParaAto C (fimDoSemestre ano semestre))
  | none => false

/-- Source: Lei 64-A/2008 [decreto] art. 5 n.º 2 (vigor 1900-01-01). A ministry must send its occupation and conservation plans
by 2009-03-31. -/
def planoMinisterioEmFalta (plano : Option Date) : Bool := !entregueATempo plano

/-- Source: Lei 64-A/2008 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Violation of n.ºs 1 and 2 attracts the penalties of the
disciplinary statute: a covered service that failed the valuation programme, the registry information or any half-yearly
report, or a ministry that failed its plan. The information of n.º 1 d) is not tested here. -/
def sujeitoADisciplinar (abrangido : Bool) (programa registral : Option Date) (relatoriosEmFalta : Bool)
    (plano : Option Date) : Bool :=
  (abrangido && (!entregueATempo programa || !entregueATempo registral || relatoriosEmFalta)) || planoMinisterioEmFalta plano

theorem entrega_no_ultimo_dia : entregueATempo (some ⟨2009, 3, 31⟩) = true ∧ entregueATempo (some ⟨2009, 4, 1⟩) = false := by
  decide

/-- 30 June 2013 is a Sunday, so Monday, 1 July, is still in time. -/
theorem relatorio_semestre_que_acaba_ao_domingo :
    relatorioSemestralATempo pt 2013 1 (some ⟨2013, 7, 1⟩) = true ∧
    relatorioSemestralATempo pt 2013 1 (some ⟨2013, 7, 2⟩) = false := by
  decide +kernel

/-! ## Art. 8 — reorganisations and creation of services -/

/-- Source: Lei 64-A/2008 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Reorganisations are suspended until 2009-12-31, except those
indispensable for compliance with the law or from which a reduction of expenditure results. -/
def reorganizacaoPermitida (data : Date) (indispensavelPelaLei resultaDiminuicaoDespesa : Bool) : Bool :=
  !noPeriodoDe2009 data || indispensavelPelaLei || resultaDiminuicaoDespesa

/-- Source: Lei 64-A/2008 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Until 2009-12-31 a service or structure may be created only
if compensated by the extinction or rationalisation of existing ones within the same ministry, with a reduction of expenditure. -/
def criacaoPermitida (data : Date) (compensadaNoMesmoMinisterio resultaDiminuicaoDespesa : Bool) : Bool :=
  !noPeriodoDe2009 data || (compensadaNoMesmoMinisterio && resultaDiminuicaoDespesa)

/-- Source: Lei 64-A/2008 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The Government may change the budget, whatever the
organic and functional classifications, to apply n.ºs 1-2 (including 2008 reorganisations) or the special mobility regime. -/
def alteracaoOrcamentalAutorizada (paraN1N2 reorganizacaoDe2008 mobilidadeEspecial : Bool) : Bool :=
  paraN1N2 || reorganizacaoDe2008 || mobilidadeEspecial

/-- Source: Lei 64-A/2008 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Budget changes between the CCDR and the other services of the
Ministry of Environment need a joint dispatch of the members of the Government for finance, environment, spatial planning and
regional development (read: all four signing). -/
def despachoConjuntoCCDR (financas ambiente ordenamento desenvolvimentoRegional : Bool) : Bool :=
  financas && ambiente && ordenamento && desenvolvimentoRegional

theorem criacao_2009_exige_compensacao_e_diminuicao (d : Date) (hd : noPeriodoDe2009 d = true)
    (a b : Bool) (h : criacaoPermitida d a b = true) : a = true ∧ b = true := by
  simpa [criacaoPermitida, hd] using h

/-- The suspension of n.º 1 is of 2009: it reaches neither an act of 2008 nor one of 2010. -/
theorem suspensao_so_em_2009 :
    reorganizacaoPermitida ⟨2008, 12, 31⟩ false false = true ∧
    reorganizacaoPermitida ⟨2009, 1, 1⟩ false false = false ∧
    reorganizacaoPermitida ⟨2009, 12, 31⟩ false false = false ∧
    reorganizacaoPermitida ⟨2010, 1, 1⟩ false false = true := by decide

/-! ## Art. 12 — retention of transfers -/

/-- The recipients of State transfers named in n.º 1. -/
inductive Beneficiario
  | organismoAutonomo
  | regiaoAutonoma
  | autarquiaLocal
  deriving DecidableEq, Repr

/-- The creditors / matters named in n.º 1; `outro` is any other. -/
inductive Credor
  | cga | adse | sns | segurancaSocial | dgtf | contribuicoesEImpostos | fundosComunitarios | outro
  deriving DecidableEq, Repr

def credorAdmitido : Credor → Bool
  | .outro => false
  | _ => true

/-- The amount retained cannot exceed the debt: `divida` is the total of the debts that the
retentions in `retido` satisfy. For the autonomous regions `retido` is the sum of
the year's retentions, against 5 % of the annual transfer; for the local authorities the rule is in
the Local Finance Law (`nosTermosDaLei`).

Source: Lei 64-A/2008 [decreto] art. 12 n.ºs 1 to 3 (vigor 1900-01-01), «não pode ultrapassar 5 % do
montante de transferência anual». -/
def retencaoPorDividaPermitida (b : Beneficiario) (credor : Credor) (vencida exigivel : Bool)
    (divida transferenciaAnual retido : Int) (nosTermosDaLei : Bool) : Prop :=
  credorAdmitido credor = true ∧ vencida = true ∧ exigivel = true ∧ 0 ≤ retido ∧ retido ≤ divida ∧
  (match b with
   | .organismoAutonomo => True
   | .regiaoAutonoma => withinPct retido transferenciaAnual 5000
   | .autarquiaLocal => nosTermosDaLei = true)

/-- Source: Lei 64-A/2008 [decreto] art. 12 n.º 4 (vigor 1900-01-01). When the information required by budget law is not given on
time for a reason attributable to the competent bodies, transfers may be retained and advances of duodécimos refused until the
situation is cured. -/
def retencaoPorInformacaoPermitida (prestadaATempo imputavelAosOrgaos sanada : Bool) : Bool :=
  !prestadaATempo && imputavelAosOrgaos && !sanada

theorem regiao_retencao_teto_5pc (c : Credor) (v e : Bool) (d t r : Int) (n : Bool)
    (h : retencaoPorDividaPermitida .regiaoAutonoma c v e d t r n) : r * 20 ≤ t := by
  obtain ⟨_, _, _, _, _, h5⟩ := h
  unfold withinPct at h5
  omega

theorem credor_outro_nao_retem (b : Beneficiario) (v e : Bool) (d t r : Int) (n : Bool) :
    ¬ retencaoPorDividaPermitida b .outro v e d t r n := by
  intro h; exact absurd h.1 (by decide)

/-! ## Art. 16 — ADSE -/

/-- Source: Lei 64-A/2008 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Any worker exercising public functions may enrol in ADSE,
whatever the form of the employment relationship, except (n.º 4) those who definitively renounced enrolment. -/
def podeInscreverNaADSE (exerceFuncoesPublicas renunciouDefinitivamente : Bool) : Bool :=
  exerceFuncoesPublicas && !renunciouDefinitivamente

/-- Source: Lei 64-A/2008 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The right of workers whose relationship did not previously
give access is exercised within six months from 2009-01-01 (read as ending on the corresponding day, 2009-07-01). -/
def fimPrazoInscricaoADSE : Date := Law.Prazos.addMonths ⟨2009, 1, 1⟩ 6

/-- Late-enrolment right of n.º 2: not renounced and within the six months. -/
def inscricaoNoPrazoPermitida (data : Date) (renunciouDefinitivamente : Bool) : Bool :=
  !renunciouDefinitivamente && decide (data ≤ fimPrazoInscricaoADSE)

/-- Source: Lei 64-A/2008 [decreto] art. 16 n.º 5 (vigor 1900-01-01). For beneficiaries enrolled after the law entered into force,
the contribution to ADSE and other health subsystems is levied on the base remuneration; `none` for the others (the text
sets no base for them). -/
def baseDescontoSubsistemas (inscritoAposEntradaEmVigor : Bool) (remuneracaoBase : Int) : Option Int :=
  if inscritoAposEntradaEmVigor then some remuneracaoBase else none

theorem fimPrazoADSE_valor : fimPrazoInscricaoADSE = ⟨2009, 7, 1⟩ := by decide

/-! ## Art. 20 — admissions -/

/-- Source: Lei 64-A/2008 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Until 2009-12-31, the dispatch for admission to the permanent
cadres of the Armed Forces and decisions on admission of militarised or equivalent staff with police and security functions need
the favourable opinion of the finance and public-administration minister. -/
def admissaoPermitida (data : Date) (abrangidaPorN1 parecerFavoravel : Bool) : Bool :=
  !noPeriodoDe2009 data || !abrangidaPorN1 || parecerFavoravel

/-! ## Art. 42 — funds of the local authorities in 2009 -/

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Overall municipal share in State taxes for 2009:
2 521 351 422 euros. -/
def participacaoMunicipios : Int := 252135142200

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 2 a) (vigor 1900-01-01). General subvention to the FEF: 1 955 308 873 euros. -/
def fef2009 : Int := 195530887300

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 2 b) (vigor 1900-01-01). Specific subvention to the FSM: 166 633 738 euros. -/
def fsm2009 : Int := 16663373800

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 2 c) (vigor 1900-01-01). 5 % share of IRS, calculated at 399 408 811 euros. -/
def irsMunicipal2009 : Int := 39940881100

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 6 (vigor 1900-01-01). Overall Fundo de Financiamento das Freguesias in 2009:
208 128 907 euros. -/
def fff2009 : Int := 20812890700

/-- The three components of n.º 2 add up to the total of n.º 1. -/
theorem participacao_componentes_somam : fef2009 + fsm2009 + irsMunicipal2009 = participacaoMunicipios := by decide

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 5 (vigor 1900-01-01). In 2009 the FSM is used exclusively to finance municipal
competences in pre-school and 1st-cycle basic education. -/
inductive Competencia
  | preEscolar
  | primeiroCicloBasico
  | outra
  deriving DecidableEq, Repr

def usoFSMPermitido : Competencia → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 3 (vigor 1900-01-01). The difference between column (5) of the map and the
variable IRS share (column (7), from the municipality's chosen percentage) is the tax deduction to the colecta: `col5 - col7`
when the municipality takes less than column (5), else zero. -/
def deducaoColectaIRS (coluna5 coluna7 : Int) : Int := if coluna7 ≤ coluna5 then coluna5 - coluna7 else 0

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 9 (vigor 1900-01-01). A parish whose charges (n.º 8) exceed its total revenue may
ask the DGAL to finance the excess, if the charges respect art. 27 of Lei 169/99 (not modelled). -/
def excessoAFinanciar (encargos receitasTotais : Int) : Int := if receitasTotais < encargos then encargos - receitasTotais else 0

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 10 (vigor 1900-01-01). The amount needed for the excess is withheld from the FFF
in proportion to each parish's allocation in map xx (rounded down to the cent). -/
def retencaoFreguesia (necessidade dotacao : Int) : Int := necessidade * dotacao / fff2009

/-- Source: Lei 64-A/2008 [decreto] art. 42 n.º 11 (vigor 1900-01-01). Per-capita base: IMI + IMT + IMV + the municipal part of
IUC + the municipal IRS share of column (5). -/
def baseCapitacao (imi imt imv iucMunicipal irsColuna5 : Int) : Int := imi + imt + imv + iucMunicipal + irsColuna5

theorem retencao_freguesia_limitada (nec dot : Int) (hn : 0 ≤ nec) (hle : dot ≤ fff2009) :
    retencaoFreguesia nec dot ≤ nec := by
  unfold retencaoFreguesia
  apply Int.ediv_le_of_le_mul (by decide)
  have : nec * dot ≤ nec * fff2009 := Int.mul_le_mul_of_nonneg_left hle hn
  exact this

theorem retencao_freguesia_monotona (nec d1 d2 : Int) (hn : 0 ≤ nec) (h : d1 ≤ d2) :
    retencaoFreguesia nec d1 ≤ retencaoFreguesia nec d2 := by
  unfold retencaoFreguesia
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_left h hn)

/-! ## Art. 43 and 45 — time limits of the authorisations -/

/-- Source: Lei 64-A/2008 [decreto] art. 43 n.º 3 (vigor 1900-01-01). The legislative authorisation on the municipal variable IRS
share may be used until 2009-12-31, from the entry into force. -/
def autorizacaoFinancasLocaisUsavel (data : Date) : Bool := noPeriodoDe2009 data

/-- Source: Lei 64-A/2008 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Only during 2009 may the Government transfer to the
municipalities the funds for decentralised competences (n.ºs 1, 2, 3 and 5 all say "no ano de 2009"). -/
def transferenciaParaMunicipiosAutorizada (data : Date) : Bool := data.y == 2009

/-- Source: Lei 64-A/2008 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The deadline for transferring competences to the
municipalities is extended to 2009-12-31. -/
def prazoTransferenciaCompetencias : Date := ⟨2009, 12, 31⟩

theorem prazo_competencias_igual_autorizacao_usavel :
    autorizacaoFinancasLocaisUsavel prazoTransferenciaCompetencias = true := by decide

/-! ## Art. 47 and 50 -/

/-- Source: Lei 64-A/2008 [decreto] art. 47 (vigor 1900-01-01). Personnel costs of staff covered by the transfer of competences to
the municipalities do not count towards the personnel-cost limit. -/
def encargosContabilizadosNoLimite (abrangidoPelaTransferencia : Bool) (encargos : Int) : Int :=
  if abrangidoPelaTransferencia then 0 else encargos

/-- Source: Lei 64-A/2008 [decreto] art. 50 (vigor 1900-01-01). 0,1 % of the FEF of each mainland municipality is retained, as
own revenue of the DGAL (rounded down to the cent; the text is silent). -/
def retencaoFEF (municipioDoContinente : Bool) (fef : Int) : Int :=
  if municipioDoContinente then fef * 100 / 100000 else 0

theorem retencaoFEF_limitada (fef : Int) (h : 0 ≤ fef) (c : Bool) : retencaoFEF c fef ≤ fef := by
  unfold retencaoFEF; split <;> omega

theorem retencaoFEF_monotona (a b : Int) (h : a ≤ b) (c : Bool) : retencaoFEF c a ≤ retencaoFEF c b := by
  unfold retencaoFEF; split <;> omega

/-! ## Art. 56 — FEFSS -/

/-- Source: Lei 64-A/2008 [decreto] art. 56 n.º 1 (vigor 2009-03-11). A parcel of up to 2 percentage points of the employees'
contribution rate reverts to the FEFSS; the parcel is in milli-percentage-points. -/
def parcelaFEFSSValida (parcela : Int) : Prop := 0 ≤ parcela ∧ parcela ≤ 2000

/-- Source: Lei 64-A/2008 [decreto] art. 56 n.º 1 (vigor 2009-03-11). Amount reverting for a contributory base (units of 10⁻⁵ cent). -/
def revertidoParaFEFSS (baseContributiva : Int) (parcela : Int) : Int := scaled baseContributiva parcela

/-- Source: Lei 64-A/2008 [decreto] art. 56 n.º 2 (vigor 2009-03-11). The annual balances of the social-security contributory
system (only a positive balance can be transferred, a reading) and the proceeds of asset sales are also transferred to the FEFSS. -/
def transferidoParaFEFSS (saldoAnual receitasAlienacao : Int) : Int := max 0 saldoAnual + receitasAlienacao

theorem revertido_limitado (b : Int) (p : Int) (hb : 0 ≤ b) (hp : parcelaFEFSSValida p) :
    revertidoParaFEFSS b p ≤ scaled b 2000 := by
  unfold revertidoParaFEFSS scaled
  exact Int.mul_le_mul_of_nonneg_left hp.2 hb

/-! ## Art. 69 — IRS 2009, taxpayers with disability -/

/-- IRS income categories. -/
inductive CategoriaIRS
  | A | B | E | F | G | H
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 69 n.º 1 (vigor 1900-01-01). The regime applies in 2009, to disabled taxpayers, to the
gross income of categories A, B and H. -/
def regime69Aplica (ano : Nat) (comDeficiencia : Bool) (c : CategoriaIRS) : Bool :=
  ano == 2009 && comDeficiencia && (c == .A || c == .B || c == .H)

/-- Source: Lei 64-A/2008 [decreto] art. 69 n.º 2 (vigor 1900-01-01). The income left out of tax (10 % of the gross) cannot
exceed 2 500 euros per category (the 10 % is rounded down to the cent). -/
def parteExcluida (bruto : Int) : Int := min (bruto / 10) 250000

/-- Source: Lei 64-A/2008 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Income taken into account for IRS. -/
def rendimentoConsiderado (ano : Nat) (comDeficiencia : Bool) (c : CategoriaIRS) (bruto : Int) : Int :=
  if regime69Aplica ano comDeficiencia c then bruto - parteExcluida bruto else bruto

/-- Source: Lei 64-A/2008 [decreto] art. 69 n.º 3 (vigor 1900-01-01). The new reinvestment period applies where the 24 or 12 month
period is still running at the entry into force (`entradaEmVigor ≤ fim`) or ends in 2009. -/
def novoPeriodoReinvestimentoAplica (entradaEmVigor fimDoPeriodo : Date) : Bool :=
  decide (entradaEmVigor ≤ fimDoPeriodo) || fimDoPeriodo.y == 2009

theorem considerado_monotono (a b : Int) (h : a ≤ b) (ano : Nat) (d : Bool) (c : CategoriaIRS) :
    rendimentoConsiderado ano d c a ≤ rendimentoConsiderado ano d c b := by
  unfold rendimentoConsiderado parteExcluida
  split <;> omega

/-- Up to 25 000 euros of gross income, exactly 90 % is taken into account (up to the rounding of the cent); above, the
exclusion is stuck at 2 500 euros. -/
theorem excluido_teto (b : Int) : parteExcluida b ≤ 250000 := by
  unfold parteExcluida; omega

theorem excluido_exato_ate_25000 (b : Int) (h : 0 ≤ b) (h2 : b ≤ 2500000) : parteExcluida b = b / 10 := by
  unfold parteExcluida; omega

theorem excluido_fixo_acima_de_25000 (b : Int) (h : 2500000 ≤ b) : parteExcluida b = 250000 := by
  unfold parteExcluida; omega

/-- With three categories, a taxpayer excludes at most 7 500 euros. -/
theorem exclusao_maxima_total (a b h : Int) : parteExcluida a + parteExcluida b + parteExcluida h ≤ 750000 := by
  unfold parteExcluida; omega

/-! ## Art. 71 — IRC, waste-treatment provisions -/

/-- Source: Lei 64-A/2008 [decreto] art. 71 n.º 1 (vigor 1900-01-01). The part of the balance of the provision at 2008-12-31 that
is accepted under the IRC code may be treated as cost in equal parts in each of the four fiscal years before the year of the
balance. Each part, rounded down. -/
def parteAnualProvisao (saldoAceite : Int) : Int := saldoAceite / 4

/-- The four fiscal years of n.º 1 (the years before `anoDoSaldo`). -/
def exerciciosAbrangidos (anoDoSaldo : Nat) : List Nat := [anoDoSaldo - 4, anoDoSaldo - 3, anoDoSaldo - 2, anoDoSaldo - 1]

/-- Source: Lei 64-A/2008 [decreto] art. 71 n.º 2 (vigor 1900-01-01). The application for authorisation is made within 180 days
from the entry into force. -/
def requerimentoTempestivo (entradaEmVigor pedido : Date) : Bool :=
  decide (entradaEmVigor ≤ pedido) && decide (pedido ≤ Date.addDays entradaEmVigor 180)

theorem partes_quase_somam (s : Int) : 4 * parteAnualProvisao s ≤ s ∧ s - 4 * parteAnualProvisao s < 4 := by
  unfold parteAnualProvisao; omega

theorem exercicios_do_saldo_2008 : exerciciosAbrangidos 2008 = [2004, 2005, 2006, 2007] := by decide

/-! ## Art. 87 — petroleum surcharge -/

/-- Products of art. 87. -/
inductive Produto
  | gasolina
  | gasoleoRodoviario
  | gasoleoColoridoEMarcado
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 87 n.º 1 (vigor 1900-01-01). The surcharge stays in force in 2009: 0,005 euro per litre
for gasoline and 0,0025 euro for road diesel and coloured and marked diesel (unit: 10⁻⁴ euro per litre). -/
def adicionalPorLitro : Produto → Int
  | .gasolina => 50
  | .gasoleoRodoviario => 25
  | .gasoleoColoridoEMarcado => 25
  | .outro => 0

/-- Source: Lei 64-A/2008 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Annual ceiling of what is own revenue of the fund: 30 million
euros (unit: 10⁻⁴ euro). -/
def limiteAnualFundo : Int := 300000000000

/-- Source: Lei 64-A/2008 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Yield of the surcharge on `litros` litres of a product, in
10⁻⁴ euro. -/
def rendimentoAdicional (p : Produto) (litros : Nat) : Int := adicionalPorLitro p * litros

/-- Source: Lei 64-A/2008 [decreto] art. 87 n.º 2 (vigor 1900-01-01). The surcharge is part of the unit rates already set (it is
not charged on top of them); the part that is the fund's revenue is the total yield capped at the annual limit. -/
def receitaDoFundo (rendimentoTotal : Int) : Int := min rendimentoTotal limiteAnualFundo

theorem receita_fundo_limitada (r : Int) : receitaDoFundo r ≤ limiteAnualFundo := by
  unfold receitaDoFundo; omega

theorem gasolina_o_dobro_do_gasoleo (l : Nat) :
    rendimentoAdicional .gasolina l = 2 * rendimentoAdicional .gasoleoRodoviario l := by
  simp [rendimentoAdicional, adicionalPorLitro]; omega

/-! ## Art. 103 and 104 — FIIAH -/

/-- Original text: Lei 83-C/2013 art. 234 later extended both periods to 31 December 2015 (header).
The regime applies to funds constituted, and to properties acquired, in these five years.

Source: Lei 64-A/2008 [decreto] art. 103 (vigor 1900-01-01), «durante os cinco anos subsequentes à
entrada em vigor da presente lei»; art. 174 (vigor 1900-01-01). -/
def abrangidoPeloRegimeFIIAH (data : Date) : Bool :=
  decide (inicioVigencia ≤ data) && decide (data < addMonths inicioVigencia 60)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §1: only a fund constituted with the characteristics
of §§2 to 6 that adopts the denomination may carry the expression FIIAH; and no one else may. -/
def denominacaoFIIAHPermitida (usaExpressao cumpreCaracteristicas adotaDenominacao : Bool) : Bool :=
  !usaExpressao || (cumpreCaracteristicas && adotaDenominacao)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §2: FIIAH are closed funds, by public or private
subscription. -/
def tipoFIIAHValido (fechado : Bool) : Bool := fechado

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §3 n.º 1: after the
first year of activity, counted here from the constitution of the fund, the total assets must reach
10 million euros. -/
def primeiroAnoCompleto (constituicao hoje : Date) : Bool := decide (Law.Prazos.addMonths constituicao 12 < hoje)

def ativoMinimoFIIAH : Int := 1000000000

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §3 n.º 1: a fund raised by public subscription must have
at least 100 participants, none holding more than 20 % of total assets (read as a limit on public funds). -/
def dispersaoOk (publica : Bool) (ativoTotal : Int) (participacoes : List Int) : Bool :=
  !publica || (decide (100 ≤ participacoes.length) && participacoes.all fun p => decide (withinPct p ativoTotal 20000))

/-- The part of a holding above 20 % (units of 10⁻⁵ cent) loses at once the right to distributions.
The limit is only of funds raised by public subscription, and only after the first year (§3 n.º 1).

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §3 n.º 2, «suspensão
imediata e automática do direito à distribuição de rendimentos». -/
def excessoSuspenso (constituicao hoje : Date) (publica : Bool)
    (participacao ativoTotal : Int) : Int :=
  if publica && primeiroAnoCompleto constituicao hoje then
    max 0 (participacao * 100000 - ativoTotal * 20000)
  else 0

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §3 n.º 3: on breach of n.º 1 the CMVM may revoke
the authorisation. -/
def cmvmPodeRevogar (constituicao hoje : Date) (publica : Bool) (ativoTotal : Int) (participacoes : List Int) : Bool :=
  primeiroAnoCompleto constituicao hoje && !(decide (ativoMinimoFIIAH ≤ ativoTotal) && dispersaoOk publica ativoTotal participacoes)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §4 n.º 1: at least 75 % of total assets are properties in
Portugal for permanent-housing rental (the housing assets in Portugal, `imoveis`, against `total`). -/
def composicaoMinima (imoveis total : Int) : Prop := 75 * total ≤ 100 * imoveis

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §4 n.º 2: the 75 % is measured on the average of the
values at the end of each of the last six months (list of `(imoveis, total)`; read as the ratio of the sums). -/
def composicaoMediaSeisMeses (meses : List (Int × Int)) : Prop :=
  meses.length = 6 ∧ composicaoMinima (meses.map Prod.fst).sum (meses.map Prod.snd).sum

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §4 n.º 2: the limit must be respected within two years
of constitution, and within one year of a capital increase, as to the amount of the increase. -/
def prazoComposicao (constituicao : Date) : Date := Law.Prazos.addMonths constituicao 24

def prazoComposicaoAumento (aumento : Date) : Date := Law.Prazos.addMonths aumento 12

structure AumentoCapital where
  data : Date
  montante : Int

/-- Values at the end of a month: housing assets in Portugal and total assets. -/
structure ValorMensal where
  fimDoMes : Date
  imoveis : Int
  total : Int

/-- Money of capital increases that was already in the fund on the date `mes` and whose year is
still running on the day `hoje`. -/
def montanteEmPrazo (aumentos : List AumentoCapital) (hoje mes : Date) : Int :=
  ((aumentos.filter fun a =>
    decide (a.data ≤ mes) && decide (hoje ≤ prazoComposicaoAumento a.data)).map (·.montante)).sum

/-- Values of a month without the increases whose year is still running. -/
def valorSemAumentos (aumentos : List AumentoCapital) (hoje : Date) (v : ValorMensal) : Int × Int :=
  (v.imoveis, v.total - montanteEmPrazo aumentos hoje v.fimDoMes)

/-- The composition rule is breached once the two years have passed and the six-month average is
below 75 %. During the year after a capital increase, the average leaves out the amount of the
increase.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §4 n.º 2, «e de um ano a
contar da data do aumento de capital, relativamente ao montante do aumento». -/
def composicaoViolada (constituicao hoje : Date) (aumentos : List AumentoCapital)
    (meses : List ValorMensal) : Prop :=
  prazoComposicao constituicao < hoje ∧
    ¬ composicaoMediaSeisMeses (meses.map (valorSemAumentos aumentos hoje))

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §5 n.º 3: the tenant's option to buy may be exercised
until 2020-12-31. -/
def fimOpcaoDeCompra : Date := ⟨2020, 12, 31⟩

/-- Arrears with the rent: the day they began and the day they were paid, if they were. -/
structure Mora where
  inicio : Date
  pagamento : Option Date

/-- Whether, on the day `hoje`, the arrears had already lasted more than three months. A payment
counts only from its own date.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §5 n.º 5, «por um período
superior a três meses». -/
def moraExcedeTresMeses (hoje : Date) (mora : Mora) : Bool :=
  match mora.pagamento with
  | some pago => decide (addMonths mora.inicio 3 < pago) && decide (addMonths mora.inicio 3 < hoje)
  | none => decide (addMonths mora.inicio 3 < hoje)

/-- The option lasts until its final date, unless some arrears passed three months: it then ends for
good, even if the tenant pays later. `moras` has all the arrears of the lease.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §5 n.º 5, «cessa se o
arrendatário incumprir a obrigação de pagamento da renda ao FIIAH por um período superior a três
meses»; §5 n.º 3. -/
def opcaoDeCompraSubsiste (hoje : Date) (moras : List Mora) : Bool :=
  decide (hoje ≤ fimOpcaoDeCompra) && moras.all fun mora => !moraExcedeTresMeses hoje mora

/-- Causes of transmission of the option.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §5 n.º 4, «só é
transmissível por morte do titular». -/
inductive CausaTransmissao
  | morte
  | outra
  deriving DecidableEq, Repr

def opcaoTransmissivel : CausaTransmissao → Bool
  | .morte => true
  | .outra => false

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §6: income is distributed at least annually, and not
less than 85 % of the fund's net result. -/
def distribuicaoOk (periodicidadeEmMeses : Nat) (distribuido resultadoLiquido : Int) : Prop :=
  periodicidadeEmMeses ≤ 12 ∧ 85 * resultadoLiquido ≤ 100 * distribuido

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §7 n.ºs 1 and 2: the monitoring committee has three
independent members appointed by the finance minister (independence and competence are judgment inputs). -/
def comissaoAcompanhamentoValida (membros : Nat) (designadosPeloMinistroDasFinancas todosIndependentes : Bool) : Bool :=
  membros == 3 && designadosPeloMinistroDasFinancas && todosIndependentes

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §7 n.º 4: the committee's resolutions are minuted and
sent to the CMVM. -/
def deliberacaoRegularizada (registadaEmAta enviadaAaCMVM : Bool) : Bool := registadaEmAta && enviadaAaCMVM

/-- A FIIAH, for the tax regime of §8. -/
structure FundoFiscal where
  constituicao : Date
  operaSegundoLegislacaoNacional : Bool
  cumpreCondicoesDosArtigosAnteriores : Bool

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 1: the regime is open to funds constituted between
2009-01-01 and 2013-12-31 that operate under national law and meet the conditions of the earlier
items. Original text: Lei 83-C/2013 art. 235 later moved the end to 2015-12-31 (header). -/
def regimeFiscalAplica (f : FundoFiscal) : Bool :=
  decide ((⟨2009, 1, 1⟩ : Date) ≤ f.constituicao) && decide (f.constituicao ≤ ⟨2013, 12, 31⟩) &&
  f.operaSegundoLegislacaoNacional && f.cumpreCondicoesDosArtigosAnteriores

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 10: entities resident in a country, territory
or region with a clearly more favourable tax regime are excluded from all exemptions. -/
def isencaoDisponivel (f : FundoFiscal) (beneficiarioEmParaisoFiscal : Bool) : Bool :=
  regimeFiscalAplica f && !beneficiarioEmParaisoFiscal

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 1: the fund's income of any kind is exempt from
IRC. -/
def fundoIsentoIRC (f : FundoFiscal) (paraiso : Bool) : Bool := isencaoDisponivel f paraiso

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 2: income of the units, paid or made available,
by distribution or redemption, is exempt from IRS and IRC; the positive balance of gains less losses on sale of units is
excluded from the exemption. -/
def rendimentoUPIsento (f : FundoFiscal) (paraiso : Bool) (distribuidoOuReembolsado : Int) : Int :=
  if isencaoDisponivel f paraiso then distribuidoOuReembolsado else 0

def saldoMaisValiasUPTributavel (maisValias menosValias : Int) : Int := max 0 (maisValias - menosValias)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.ºs 3 and 4: gains from transferring own-housing
property to the fund, by conversion of ownership into a lease, are exempt from IRS; they become taxable under the general
rules if the lease ends or the purchase option (§5 n.º 3) is not exercised, with limitation periods suspended until the end of the
contractual relationship. -/
def maisValiaConversaoIsenta (f : FundoFiscal) (paraiso : Bool) (habitacaoPropria porConversaoEmArrendamento arrendamentoCessou opcaoNaoExercida : Bool) : Bool :=
  isencaoDisponivel f paraiso && habitacaoPropria && porConversaoEmArrendamento && !arrendamentoCessou && !opcaoNaoExercida

def prazosSuspensos (maisValiaFoiIsenta relacaoContratualEmCurso : Bool) : Bool := maisValiaFoiIsenta && relacaoContratualEmCurso

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 5: the tenants' costs from the conversion are
deductible from the colecta within the IRS-code limits (the limits are in the other act). -/
def deducaoColectaArrendatarioPermitida (f : FundoFiscal) (paraiso : Bool) (imovelDoFundo custoDaConversao : Bool) : Bool :=
  isencaoDisponivel f paraiso && imovelDoFundo && custoDaConversao

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 6: urban buildings for permanent-housing
rental are exempt from IMI while in the fund's portfolio. Original text, without the later n.ºs 14
to 16 (header). -/
def isentoIMI (f : FundoFiscal) (paraiso urbano arrendamentoHabitacaoPermanente naCarteira : Bool) : Bool :=
  isencaoDisponivel f paraiso && urbano && arrendamentoHabitacaoPermanente && naCarteira

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 7: IMT exemption on a) the fund's acquisitions of
buildings destined exclusively to permanent-housing rental and b) the tenants' acquisitions, for own permanent housing, by
exercising the option. Original text, without the later n.ºs 14 to 16 (header). -/
def isentoIMT (f : FundoFiscal) (paraiso aquisicaoPeloFundoParaArrendamentoExclusivo aquisicaoPeloArrendatarioPorOpcao : Bool) : Bool :=
  isencaoDisponivel f paraiso && (aquisicaoPeloFundoParaArrendamentoExclusivo || aquisicaoPeloArrendatarioPorOpcao)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 8: stamp duty is waived on all acts connected with
the conversion or with the exercise of the option. Original text, without the later n.ºs 14 to 16
(header). -/
def isentoImpostoDoSelo (f : FundoFiscal) (paraiso conexoComConversao conexoComOpcao : Bool) : Bool :=
  isencaoDisponivel f paraiso && (conexoComConversao || conexoComOpcao)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 9: managers are exempt from supervision fees only
as to the management of such funds. -/
def isentaTaxasSupervisao (f : FundoFiscal) (paraiso apenasGestaoDeFIIAH : Bool) : Bool :=
  isencaoDisponivel f paraiso && apenasGestaoDeFIIAH

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 12: if the requirements of n.º 1 cease, the regime
ends and the general fund regime applies; income not yet paid is taxed autonomously at the rates of that regime (a parameter),
plus compensatory interest (a parameter). -/
def tributacaoAutonomaRendimentosPendentes (requisitosVerificados : Bool) (rendimentoPendente : Int) (taxa : Int)
    (jurosCompensatorios : Int) : Int :=
  if requisitosVerificados then 0 else scaled rendimentoPendente taxa + jurosCompensatorios

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regime §8 n.º 13: the managing entity is jointly liable for the
fund's tax debts (the whole debt). -/
def gestoraResponde (gereOFundo : Bool) (dividaDoFundo : Int) : Int := if gereOFundo then dividaDoFundo else 0

/-- Last day of the transitional regime: six months after the authorisation of the FIIAH, and at
most 31 December 2009. An end on a Sunday or holiday passes to the next working day
(`fimParaAto`).

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §9 n.º 1, «Nos seis meses
seguintes à data de autorização»; DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def fimRegimeTransitorio (C : Cal) (autorizacao : Date) : Nat :=
  min (fimParaAto C (Law.Prazos.addMonths autorizacao 6)) (fimParaAto C ⟨2009, 12, 31⟩)

/-- Whether a trade between funds is in time. It tests the dates only. The other conditions of n.º 1
are left out: both funds are run by the same manager, the trade has the «finalidade exclusiva» of
bringing housing into the FIIAH, and the «garantias legais» are respected.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §9 n.º 1. -/
def transacaoTempestiva (C : Cal) (autorizacao transacao : Date) : Bool :=
  decide (autorizacao ≤ transacao) &&
    decide (transacao.toDays ≤ fimRegimeTransitorio C autorizacao)

/-- The transactions are reported at the end of that period.

Source: Lei 64-A/2008 [decreto] art. 104 n.º 1 (vigor 1900-01-01), regime §9 n.º 2, «são comunicadas
à CMVM no termo daquele prazo». -/
def comunicacaoTempestiva (C : Cal) (autorizacao comunicacao : Date) : Bool :=
  decide (comunicacao.toDays ≤ fimRegimeTransitorio C autorizacao)

/-- Source: Lei 64-A/2008 [decreto] art. 104 n.º 2 (vigor 1900-01-01). The FIIAH regime lasts until 2020-12-31, when the funds convert
into ordinary real-estate funds. Original text: Lei 75-B/2020 art. 398 later extended regime §8 to
2025-12-31 (header). -/
def regimeFIIAHVigora (hoje : Date) : Bool := decide (hoje ≤ ⟨2020, 12, 31⟩)

/-- The purchase option is exercisable on the day the regime ends, the day of the conversion. -/
theorem opcao_no_ultimo_dia_do_regime :
    opcaoDeCompraSubsiste ⟨2020, 12, 31⟩ [] = true ∧ regimeFIIAHVigora ⟨2020, 12, 31⟩ = true ∧
    opcaoDeCompraSubsiste ⟨2021, 1, 1⟩ [] = false := by decide

theorem opcao_so_por_morte (c : CausaTransmissao) : opcaoTransmissivel c = true ↔ c = .morte := by
  cases c <;> simp [opcaoTransmissivel]

/-- Arrears that began on 1 January: the option still exists on 1 April and has ended on 2 April. -/
theorem opcao_mora_tres_meses :
    opcaoDeCompraSubsiste ⟨2015, 4, 1⟩ [⟨⟨2015, 1, 1⟩, none⟩] = true ∧
    opcaoDeCompraSubsiste ⟨2015, 4, 2⟩ [⟨⟨2015, 1, 1⟩, none⟩] = false := by decide

/-- Paying on the last day of the three months keeps the option; paying later does not restore it.
-/
theorem pagamento_tardio_nao_repoe_a_opcao :
    opcaoDeCompraSubsiste ⟨2016, 1, 1⟩ [⟨⟨2015, 1, 1⟩, some ⟨2015, 4, 1⟩⟩] = true ∧
    opcaoDeCompraSubsiste ⟨2016, 1, 1⟩ [⟨⟨2015, 1, 1⟩, some ⟨2015, 5, 4⟩⟩] = false := by decide

/-- A public fund with a holder above 20 % in the second year (and nothing else wrong) can be revoked, and that holder's excess
loses income rights. -/
theorem excesso_individual_permite_revogacao (c h : Date) (ativo : Int) (ps : List Int) (p : Int)
    (hp : p ∈ ps) (hexc : ¬ withinPct p ativo 20000) (hano : primeiroAnoCompleto c h = true)
    (hmin : ativoMinimoFIIAH ≤ ativo) :
    cmvmPodeRevogar c h true ativo ps = true ∧ 0 < excessoSuspenso c h true p ativo := by
  constructor
  · unfold cmvmPodeRevogar dispersaoOk
    have : (ps.all fun q => decide (withinPct q ativo 20000)) = false := by
      rw [List.all_eq_false]
      exact ⟨p, hp, by simpa using hexc⟩
    simp [hano, hmin, this]
  · unfold withinPct at hexc
    simp only [excessoSuspenso, hano, Bool.and_self, if_true]
    omega

/-- Without public subscription there is no limit per participant, and nothing is suspended. -/
theorem subscricao_particular_sem_suspensao (c h : Date) (p ativo : Int) :
    excessoSuspenso c h false p ativo = 0 := by
  simp [excessoSuspenso]

/-- Below the 75 % in some months, a fund can still comply on the six-month average. -/
theorem media_tolera_meses_abaixo :
    composicaoMediaSeisMeses [(70, 100), (70, 100), (80, 100), (80, 100), (80, 100), (80, 100)] := by
  unfold composicaoMediaSeisMeses composicaoMinima
  decide

/-- A fund of 2 March 2009 with 75 of housing in 100, which gets 100 more on 10 January 2012: the
new money lowers the average, and there is no breach until the year of the increase ends. -/
theorem aumento_de_capital_da_um_ano :
    let aumentos : List AumentoCapital := [⟨⟨2012, 1, 10⟩, 100⟩]
    let ateMarco : List ValorMensal :=
      [⟨⟨2011, 10, 31⟩, 75, 100⟩, ⟨⟨2011, 11, 30⟩, 75, 100⟩, ⟨⟨2011, 12, 31⟩, 75, 100⟩,
       ⟨⟨2012, 1, 31⟩, 75, 200⟩, ⟨⟨2012, 2, 29⟩, 75, 200⟩, ⟨⟨2012, 3, 31⟩, 75, 200⟩]
    let ateDezembro : List ValorMensal :=
      [⟨⟨2012, 7, 31⟩, 75, 200⟩, ⟨⟨2012, 8, 31⟩, 75, 200⟩, ⟨⟨2012, 9, 30⟩, 75, 200⟩,
       ⟨⟨2012, 10, 31⟩, 75, 200⟩, ⟨⟨2012, 11, 30⟩, 75, 200⟩, ⟨⟨2012, 12, 31⟩, 75, 200⟩]
    ¬ composicaoViolada ⟨2009, 3, 2⟩ ⟨2012, 4, 2⟩ aumentos ateMarco ∧
    ¬ composicaoViolada ⟨2009, 3, 2⟩ ⟨2013, 1, 10⟩ aumentos ateDezembro ∧
    composicaoViolada ⟨2009, 3, 2⟩ ⟨2013, 1, 11⟩ aumentos ateDezembro := by
  unfold composicaoViolada composicaoMediaSeisMeses composicaoMinima
  decide

/-- The exemption of §8 n.º 1 covers the first and last day of the window and nothing outside it. -/
theorem janela_isencao (op cu : Bool) :
    regimeFiscalAplica ⟨⟨2009, 1, 1⟩, true, true⟩ = true ∧ regimeFiscalAplica ⟨⟨2013, 12, 31⟩, true, true⟩ = true ∧
    regimeFiscalAplica ⟨⟨2008, 12, 31⟩, op, cu⟩ = false ∧ regimeFiscalAplica ⟨⟨2014, 1, 1⟩, op, cu⟩ = false := by
  cases op <;> cases cu <;> decide

/-- The five years of art. 103 end with 2013, on the same day as the window of §8 n.º 1. -/
theorem cinco_anos_acabam_com_2013 :
    abrangidoPeloRegimeFIIAH ⟨2009, 1, 1⟩ = true ∧ abrangidoPeloRegimeFIIAH ⟨2013, 12, 31⟩ = true ∧
    abrangidoPeloRegimeFIIAH ⟨2014, 1, 1⟩ = false := by decide

/-- 5 July 2009, six months after an authorisation of 5 January, is a Sunday: the transactions and
their report are still in time on Monday. -/
theorem transitorio_no_dia_util_seguinte :
    transacaoTempestiva pt ⟨2009, 1, 5⟩ ⟨2009, 7, 6⟩ = true ∧
    transacaoTempestiva pt ⟨2009, 1, 5⟩ ⟨2009, 7, 7⟩ = false ∧
    comunicacaoTempestiva pt ⟨2009, 1, 5⟩ ⟨2009, 7, 6⟩ = true ∧
    comunicacaoTempestiva pt ⟨2009, 1, 5⟩ ⟨2009, 7, 7⟩ = false := by
  decide +kernel

/-- Transitional deadline of §9: it is shorter than six months for authorisations after 2009-06-30. -/
theorem transitorio_corte :
    fimRegimeTransitorio pt ⟨2009, 3, 1⟩ = Date.toDays ⟨2009, 9, 1⟩ ∧
    fimRegimeTransitorio pt ⟨2009, 9, 1⟩ = Date.toDays ⟨2009, 12, 31⟩ := by decide +kernel

theorem transitorio_nunca_depois_de_2009 (a : Date) :
    fimRegimeTransitorio pt a ≤ Date.toDays ⟨2009, 12, 31⟩ :=
  Nat.le_trans (Nat.min_le_right _ _) (by decide +kernel)

end Law.Acts.Lei_64_A_2008.P001
