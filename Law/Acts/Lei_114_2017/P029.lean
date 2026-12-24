import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 114/2017 (Orçamento do Estado para 2018), batch 029: arts. 3 to 122

## Articles formalized
art. 3 (OPP / OPJP: 5 000 000 €, 10 % OPJP, eight groups of 625 000 €), 4 (conditioned use of appropriations:
cativações of n.º 1 b) to d), the 2 % excess cativação of n.º 2, the exceptions of n.º 4, the additional cativação of
n.º 8, the exclusion of n.º 11, the 90 % ceiling of n.º 14), 6 (allocation of the proceeds of State property: 85/10/5,
95/5, remainder to the State, short-term use of at most 15 days, 50/20/10/10/10), 9 (Polis: 6 000 000 € ceiling), 10
(budget alterations: no reduction of the Portugal 2020 national counterpart without prior authorization, the two
amounts of n.º 6 e), procedures started in 2017 concluded in 2018), 12 (retention of transfers: eligible debts, 5 %
ceiling for the regions, local authorities only under Lei 73/2013, retention until the information is supplied,
reduction plan), 18 (pay valorisations: effects from 2018-01-01, one point per year, five working days, excess points,
phased payment 25/50/75/100 %, prior despacho and who issues it, nullity), 26 (extension of mobility to 2018-12-31),
29 (annual forecast by 31 May for the next four years), 32 (registries and notaries: publication deadlines,
retroactivity, two-year licence extension), 37 (higher-education hiring: five-year maximum payroll, added charges,
fixed-term hiring on own revenue, exceptional parecer, exclusion, nullity), 42 (SNS EPE pay capped at the public
counterpart, 20 % increase of the LTFP limit for INEM), 46 (retired doctors: pension plus 75 % of pay, proportional to
hours, monthly average, effects), 54 (Timor-Leste: one year and 30 days after publication), 56 (2 % debt growth of
public companies), 122 (end of the 10 % reduction of unemployment benefit after 180 days).

Triaged: art. 17 (superseded: all its deadlines fall in 2018).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent) or compared after cross-multiplying; the statute never says how to round.
* Approvals, despachos, pareceres, "situações excecionais", "relevante interesse público" are `Bool` inputs.
* Values from other acts (the limit of LTFP art. 120 n.º 3, the "pontos legalmente exigidos", the maximum duration of a
  mobility or of a notary's licence, the entry into force of this law, holidays) are parameters.
* Art. 4 n.º 2: "os valores que, após a aplicação ... das alíneas b) a d) ..., excedam em 2 % a execução do agrupamento
  02 de 2016" is read as: the appropriation still available after the n.º 1 cativações, minus 102 % of the 2016
  execution, when positive (`excessoN2x100`, in hundredths of a cent).
* Art. 4 n.º 11: "entidades públicas reclassificadas que não recebam transferências ..., cujas receitas próprias não
  provenham de um direito atribuído pelo Estado, ou que apresentem ... custos médios inferiores a 1 500 000 €": the
  first two conditions are read cumulatively, the third as an alternative (`excluidaN11`); `excluidaN11Alt` reads all
  three as alternatives. `n11_leituras_diferem` gives the case. Not a finding: the punctuation supports the first
  reading.
* Art. 6 n.º 1 a) and n.º 3 a) give "até" 85 % / 95 %; the remainder (n.º 4) goes to the State (`remanescente6`); with
  the maximum share the three alíneas exhaust 100 % (`n1_maximo_exaure`). N.º 7 always exhausts 100 %.
* Art. 18 n.º 8: the phased payment is a step function of the date (`faseamento18`), monotone
  (`faseamento18_monotono`). N.º 5 counts working days as Monday to Friday minus a holiday list (parameter).
  N.º 8 phases only the increases of n.º 7, those of n.º 1 a); promotions (n.º 1 b)) are not phased.
* Art. 18 n.º 10: the despacho comes before the day on which the competition opens or goes on. For
  the promotion itself, a despacho of the same day is accepted: a date has no hour.
* Arts. 29 n.º 1 and 54: a last day on a Sunday or holiday passes to the next working day (Código
  Civil, art. 279 e), `passaFim`). The two dates of art. 32 n.os 1, 2 fall on neither.
* Art. 42 n.º 5: "aumentado em 20 %" is read as 120 % of the limit (`dentroLimite42`). The other
  reading adds 20 points to the 60 % of the base pay of LTFP art. 120 n.º 3
  (`dentroLimite42EmPontos`).
* Art. 37 n.º 1: "o maior valor anual dos últimos cinco anos": the five annual totals are inputs; the cap is their
  maximum plus the n.º 2 charges. N.º 3 hiring is outside the cap; the n.º 4 parecer fixes number and amount.
* Art. 46 n.º 2: the 75 % supplement is scaled by contracted hours / hours of the regime at retirement, floored to the
  cent (rounding not stated). N.º 3: when weekly hours vary, the hours of the month are compared
  with those of the regime in as many weeks, so the average is not rounded (`acrescimo46Medio`).
* Art. 54: "um ano após a publicação": publication date 2017-12-29 (DB header of the act), deadline 2018-12-29; the
  30 days of n.º 2 end on 2018-01-28, a Sunday, and pass to 2018-01-29.
* Art. 122: the old rule is taken only from this article's own words ("redução de 10 % no montante diário ... após 180
  dias da sua concessão"); after the revocation the daily amount is never reduced.

## Notes (not findings)
* Art. 3: the eight groups of n.º 3 (1 + 5 + 2 × 625 000 €) exhaust the 5 000 000 € exactly (`grupos_somam_verba`),
  so the 10 % OPJP share of n.º 2 must be found inside the groups; the text does not say how.
* Art. 4 n.º 4 c) iii) and iv) both list measure M-055 (rail transport), under two programmes; harmless.
* Art. 6 n.º 7 e) sends 10 % to the State's general revenue, so n.º 4 adds nothing for short-term use.

## Findings
None.

## Left out
Art. 3 n.os 1, 4, 5; art. 4 n.º 1 a) (the whole «Reserva» heading needs authorization: no share to
compute); art. 4 n.os 3, 5, 7, 9, 10, 12, 13, 15 (competences and redistribution); art. 6 n.os 2, 5;
art. 9 n.º 2; art. 10 n.os 1 to 4, 6 a) to d), f), g), 7 to 13 (authorizations without a decidable
condition); art. 18 n.os 4, 12, 14; art. 26 n.º 5; art. 29 n.os 2, 3; art. 32 n.º 3; art. 37 n.os 5
to 7; art. 42 n.os 4, 6; art. 46 n.os 5 to 9; art. 54 n.os 3, 4; art. 56 n.º 2.
-/

namespace Law.Acts.Lei_114_2017.P029

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-! ## Art. 3 -/

/-- Source: Lei 114/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The OPP appropriation for 2018: 5 000 000 €. -/
def verbaOPP : Cents := 5000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Share of the OPP that must go to OPJP projects: 10 %. -/
def taxaOPJP : Rate := 10000

/-- Source: Lei 114/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Minimum amount for OPJP projects, exact (10⁻⁵ cent). -/
def verbaOPJP : Int := scaled verbaOPP taxaOPJP

/-- Project groups of n.º 3. -/
inductive GrupoOPP where
  | nacional
  | nutII (i : Fin 5)
  | regiaoAutonoma (i : Fin 2)

/-- Source: Lei 114/2017 [corpo] art. 3 n.º 3 a), b), c) (vigor 1900-01-01). Each group (national, each of the five NUT II,
each of the two autonomous regions) receives 625 000 €. -/
def verbaGrupo : GrupoOPP → Cents
  | _ => 625000 * euro

/-- Source: Lei 114/2017 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Total over the eight groups. -/
def totalGrupos : Cents :=
  verbaGrupo .nacional + (List.finRange 5).foldl (fun s i => s + verbaGrupo (.nutII i)) 0 +
    (List.finRange 2).foldl (fun s i => s + verbaGrupo (.regiaoAutonoma i)) 0

/-- The eight groups exhaust the 5 000 000 € exactly. -/
theorem grupos_somam_verba : totalGrupos = verbaOPP := by decide

/-- The OPJP share is 500 000 € (in 10⁻⁵ cent: amount in cents times 100000). -/
theorem verbaOPJP_valor : verbaOPJP = 500000 * euro * cem := by decide

/-! ## Art. 4 -/

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). 12,5 % of non-co-financed projects. -/
def taxaB : Rate := 12500
/-- Source: Lei 114/2017 [corpo] art. 4 n.º 1 c) (vigor 1900-01-01). 15 % of the initial agrupamento 02 appropriations. -/
def taxaC : Rate := 15000
/-- Source: Lei 114/2017 [corpo] art. 4 n.º 1 d) (vigor 1900-01-01). 25 % of rubricas Papel, Deslocações, Estudos, Outros trabalhos. -/
def taxaD : Rate := 25000

/-- Bases of the n.º 1 cativações (national financing). -/
structure Bases4 where
  /-- total of non-co-financed projects (n.º 6: the total of the projects) -/
  projetosNaoCofinanciados : Cents
  /-- initial agrupamento 02 appropriations, excluding the d) rubricas (n.º 6) -/
  agrupamento02SemD : Cents
  /-- initial appropriations of the four d) rubricas -/
  rubricasD : Cents

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 1 b), c), d), n.º 6 (vigor 1900-01-01). Total cativado under n.º 1 b) to d), exact
(10⁻⁵ cent): b) on the total of the projects, c) on agrupamento 02 without the d) rubricas, d) on the d) rubricas. -/
def cativoN1 (b : Bases4) : Int :=
  scaled b.projetosNaoCofinanciados taxaB + scaled b.agrupamento02SemD taxaC + scaled b.rubricasD taxaD

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Additional cativação: the amount still available after
n.º 1 b) to d) that exceeds by 2 % the 2016 execution of agrupamento 02, in hundredths of a cent (exact). -/
def excessoN2x100 (disponivelAposN1 execucao2016 : Cents) : Int :=
  max 0 (100 * disponivelAposN1 - 102 * execucao2016)

theorem excessoN2_zero_iff (d e : Cents) : excessoN2x100 d e = 0 ↔ 100 * d ≤ 102 * e := by
  unfold excessoN2x100; simp only [Cents] at *; omega

/-- The exceptions of n.º 4, one flag per alínea. -/
structure Excecoes4 where
  a : Bool := false
  b : Bool := false
  c : Bool := false
  d : Bool := false
  e : Bool := false
  f : Bool := false
  g : Bool := false
  h : Bool := false
  i : Bool := false
  j : Bool := false
  k : Bool := false
  l : Bool := false
  m : Bool := false

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 4 a) to m) (vigor 1900-01-01). The cativações of n.os 1 and 2 do not apply to an
appropriation covered by any alínea of n.º 4. -/
def excecionada (x : Excecoes4) : Bool :=
  x.a || x.b || x.c || x.d || x.e || x.f || x.g || x.h || x.i || x.j || x.k || x.l || x.m

/-- Kinds of entity of n.º 11. -/
inductive Entidade4 where
  | conselhoFinancasPublicas
  | ensinoSuperior
  /-- reclassified public entity: receives transfers, own revenue from a State-granted right, 3-year average cost -/
  | reclassificada (recebeTransferencias receitasDeDireitoDoEstado : Bool) (custoMedio3Anos : Cents)
  | outra

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 11 (vigor 1900-01-01). Excluded from the article: the CFP, higher-education
institutions, and reclassified entities that (receive no transfers and have no own revenue from a State-granted right)
or have average costs over the last three years below 1 500 000 €. -/
def excluidaN11 : Entidade4 → Bool
  | .conselhoFinancasPublicas => true
  | .ensinoSuperior => true
  | .reclassificada t r c => (!t && !r) || decide (c < 1500000 * euro)
  | .outra => false

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 11 (vigor 1900-01-01). Alternative reading: each of the three conditions alone
excludes a reclassified entity. -/
def excluidaN11Alt : Entidade4 → Bool
  | .conselhoFinancasPublicas => true
  | .ensinoSuperior => true
  | .reclassificada t r c => !t || !r || decide (c < 1500000 * euro)
  | .outra => false

theorem n11_leitura_implica_alt (x : Entidade4) : excluidaN11 x = true → excluidaN11Alt x = true := by
  cases x with
  | reclassificada t r c => cases t <;> cases r <;> simp [excluidaN11, excluidaN11Alt]
  | _ => simp [excluidaN11, excluidaN11Alt]

/-- An entity receiving State transfers, with own revenue not from a State right, and costs of 2 000 000 €, is excluded
only under the alternative reading. -/
theorem n11_leituras_diferem :
    excluidaN11 (.reclassificada true false (2000000 * euro)) = false ∧
    excluidaN11Alt (.reclassificada true false (2000000 * euro)) = true := by decide

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 1, n.º 2, n.º 4, n.º 11 (vigor 1900-01-01). Whether the cativações apply to an
appropriation of an entity. -/
def sujeitaCativacao (ent : Entidade4) (x : Excecoes4) : Bool := !excluidaN11 ent && !excecionada x

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 8 (vigor 1900-01-01). An exceptional reinforcement of agrupamento 02 from other
agrupamentos, going to rubricas subject to cativação, needs the sector member's authorization and an additional cativação
of the n.º 1 c) rate (15 %) on the reinforcement (exact, 10⁻⁵ cent). -/
def cativacaoAdicionalN8 (reforco : Cents) (destinoSujeitoCativacao : Bool) : Int :=
  if destinoSujeitoCativacao then scaled reforco taxaC else 0

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 8 (vigor 1900-01-01). The reinforcement is allowed with the sector member's
authorization and, when the destination is subject to cativação, the additional cativação having been made. -/
def reforcoN8Valido (autorizacao destinoSujeito cativacaoFeita : Bool) : Bool :=
  autorizacao && (!destinoSujeito || cativacaoFeita)

/-- Source: Lei 114/2017 [corpo] art. 4 n.º 14 (vigor 1900-01-01). Initial 2018 cativações (this law plus the execution
decree-law) must be strictly below 90 % of the corresponding initial 2017 cativos. -/
def respeitaN14 (cativos2018 cativos2017 : Cents) : Bool := decide (100 * cativos2018 < 90 * cativos2017)

/-! ## Art. 6 -/

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 1 b) (vigor 2018-01-01). 10 % to the Fundo de
Reabilitação e Conservação
Patrimonial, or to the Fundo de Salvaguarda do Património Cultural when the property serves the culture area. -/
def taxaFundo6 : Rate := 10000

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 1 c), n.º 3 b) (vigor 2018-01-01). 5 % to the DGTF. -/
def taxaDGTF6 : Rate := 5000

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 1 a) (vigor 2018-01-01). The share of the service may go up to 85 % (fixed by
despacho), and only for acquisition of property or the expenses of the cited alíneas. -/
def tetoServicoN1 : Rate := 85000

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 3 a) (vigor 2018-01-01). The share of the owning body may go up to 95 %. -/
def tetoOrganismoN3 : Rate := 95000

/-- Which regime of art. 6 applies. -/
inductive Regime6 where
  /-- State property (n.º 1) -/
  | estado
  /-- property of public bodies with legal personality that are not companies, foundations or associations (n.º 3) -/
  | organismo

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 1 a), n.º 3 a) (vigor 2018-01-01). Effective share of the service or body: the
share fixed by despacho, capped at 85 % / 95 %, and zero if the money is not for the permitted expenses. -/
def quotaServico6 (r : Regime6) (fixada : Rate) (despesaPermitida : Bool) : Rate :=
  if !despesaPermitida then 0
  else match r with
    | .estado => max 0 (min fixada tetoServicoN1)
    | .organismo => max 0 (min fixada tetoOrganismoN3)

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 1 b), c), n.º 3 b), n.º 4 (vigor 2018-01-01). Remainder that constitutes State
revenue: 100 % minus the service share, the fund share (n.º 1 only) and the DGTF 5 %. -/
def remanescente6 (r : Regime6) (fixada : Rate) (despesaPermitida : Bool) : Rate :=
  match r with
  | .estado => cem - quotaServico6 r fixada despesaPermitida - taxaFundo6 - taxaDGTF6
  | .organismo => cem - quotaServico6 r fixada despesaPermitida - taxaDGTF6

theorem remanescente6_nao_negativo (r : Regime6) (f : Rate) (p : Bool) : 0 ≤ remanescente6 r f p := by
  cases r <;> cases p <;>
    simp [remanescente6, quotaServico6, cem, taxaFundo6, taxaDGTF6, tetoServicoN1, tetoOrganismoN3] <;> omega

/-- With the maximum share, nothing remains for the State under n.º 1 and n.º 3. -/
theorem n1_maximo_exaure :
    remanescente6 .estado 85000 true = 0 ∧ remanescente6 .organismo 95000 true = 0 := by decide

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 6 (vigor 2018-01-01). Short-term use by third parties: at most 15 days, not
renewable, for tourist-cultural or sports events. -/
def utilizacaoCurtaValida (dias : Nat) (renovacao eventoTuristicoCulturalOuDesportivo : Bool) : Bool :=
  decide (dias ≤ 15) && !renovacao && eventoTuristicoCulturalOuDesportivo

/-- Source: Lei 114/2017 [corpo] art. 6 n.º 7 a) to e) (vigor 2018-01-01). Distribution of the proceeds of short-term use:
service 50 %, ministry programme 20 %, fund 10 %, DGTF 10 %, general State revenue 10 %. -/
def distribuicaoCurta : List Rate := [50000, 20000, 10000, 10000, 10000]

theorem distribuicaoCurta_soma : distribuicaoCurta.foldl (· + ·) 0 = cem := by decide

/-! ## Art. 9 -/

/-- Source: Lei 114/2017 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The environment member may allocate funds from the share
capital of the Polis companies, with the Finance member's authorization, up to 6 000 000 €. -/
def alocacaoPolisValida (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (0 ≤ montante) && decide (montante ≤ 6000000 * euro)

/-! ## Art. 10 -/

/-- Source: Lei 114/2017 [corpo] art. 10 n.º 5 (vigor 1900-01-01). An alteration that reduces the national counterpart
of Portugal 2020 projects needs prior authorization of the Finance and cohesion members and, for PDR 2020 or Mar 2020,
also of the agriculture or sea member. -/
def alteracaoN5Permitida (reducao : Bool) (autFinancas autCoesao : Bool) (pdrOuMar autAgriculturaOuMar : Bool) : Bool :=
  !reducao || (autFinancas && autCoesao && (!pdrOuMar || autAgriculturaOuMar))

/-- Source: Lei 114/2017 [corpo] art. 10 n.º 6 e) (vigor 1900-01-01). Transfers from the Economy budget: 150 000 € to
Justice and 246 800 € to AMA. -/
def transferenciasN6e : Cents × Cents := (150000 * euro, 246800 * euro)

/-- Source: Lei 114/2017 [corpo] art. 10 n.º 14 (vigor 1900-01-01). A procedure started in 2017 under the cited acts may be
concluded in 2018 under those acts, using the 2018 appropriation. -/
def podeConcluirEm2018 (anoInicio anoConclusao : Nat) (abrigoDiplomasCitados : Bool) : Bool :=
  abrigoDiplomasCitados && anoInicio == 2017 && anoConclusao == 2018

/-! ## Art. 12 -/

/-- Creditors of n.º 1. -/
inductive Credor12 where
  | cga | adse | sns | segurancaSocial | dgtf | contribuicoesImpostos | feei | outro

/-- Debtor of the transfer. -/
inductive Devedor12 where
  | organismoAutonomoAC | regiaoAutonoma | autarquiaLocal

/-- Source: Lei 114/2017 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A transfer may be retained only for debts due and
enforceable in favour of the listed creditors. -/
def debitoElegivel (c : Credor12) (vencido exigivel : Bool) : Bool :=
  vencido && exigivel && (match c with | .outro => false | _ => true)

/-- Source: Lei 114/2017 [corpo] art. 12 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Maximum retention (cents, exact 2-decimal
comparison done by `retencaoPermitida`): the eligible debt (`debito`); for the regions also 5 % of
the annual transfer; for local authorities only what Lei 73/2013 allows (`permitidoLei73`, a flag).

The special regime of the Código das Expropriações, saved by n.º 3, is not modelled. -/
def retencaoPermitida (dev : Devedor12) (c : Credor12) (vencido exigivel : Bool)
    (debito retencao transferenciaAnual : Cents)
    (permitidoLei73 : Bool) : Bool :=
  debitoElegivel c vencido exigivel && decide (0 ≤ retencao) && decide (retencao ≤ debito) &&
    (match dev with
     | .organismoAutonomoAC => true
     | .regiaoAutonoma => decide (100 * retencao ≤ 5 * transferenciaAnual)
     | .autarquiaLocal => permitidoLei73)

/-- Whatever the debt, a retention allowed from a region never exceeds 5 % of the annual transfer. -/
theorem regiao_teto_5 (c : Credor12) (v e : Bool) (debito r t : Cents) (p : Bool) :
    retencaoPermitida .regiaoAutonoma c v e debito r t p = true → 100 * r ≤ 5 * t := by
  simp [retencaoPermitida]

/-- A debt of 100 € does not allow a retention of 1 000 000 €. -/
example : retencaoPermitida .organismoAutonomoAC .cga true true (100 * euro) (1000000 * euro) 0
    false = false := by decide

/-- Source: Lei 114/2017 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Transfers may be retained (and fund advances refused)
while the required information is not supplied on time for a reason attributable to the bodies, until it is remedied. -/
def retencaoN4 (informacaoEmFalta motivoImputavel sanada : Bool) : Bool :=
  informacaoEmFalta && motivoImputavel && !sanada

/-- Source: Lei 114/2017 [corpo] art. 12 n.º 5 (vigor 1900-01-01). A reinforcement request caused by new commitments or a
fall in own revenue must come with a plan to reduce the corresponding expenditure. -/
def pedidoReforcoInstruido (novosCompromissos quebraReceitasProprias planoReducao : Bool) : Bool :=
  !(novosCompromissos || quebraReceitasProprias) || planoReducao

/-! ## Art. 18 -/

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 1, n.º 7 (vigor 1900-01-01). Valorisations take effect from 1 January 2018 and
never earlier: effective date of a valorisation. -/
def efeitos18 (dataAto : Date) : Date := if dataAto < ⟨2018, 1, 1⟩ then ⟨2018, 1, 1⟩ else dataAto

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 2, n.º 3 (vigor 1900-01-01). One point per year not evaluated, or evaluated
under a system without merit differentiation (the latter only where differentiation is guaranteed).

Not modelled: «outro regime legal vigente à data» and art. 42 of Lei 66-B/2007, which n.os 2 and 3
save. -/
def pontosAtribuidos (anosNaoAvaliados anosSemDiferenciacao : Nat) (diferenciacaoGarantida : Bool) : Nat :=
  anosNaoAvaliados + (if diferenciacaoGarantida then anosSemDiferenciacao else 0)

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 6 (vigor 1900-01-01). Points accumulated until 2017-12-31 above those required
for the mandatory change carry over to the next change. -/
def pontosExcedentes (acumulados exigidos : Nat) : Nat := acumulados - exigidos

/-- Monday to Friday and not a holiday. -/
def diaUtil (feriados : List Date) (t : Date) : Bool := decide (t.weekday < 5) && !feriados.contains t

/-- Next working day after `t` (looks at most `fuel` days ahead). -/
def proximoDiaUtil (feriados : List Date) (t : Date) : Nat → Date
  | 0 => Date.addDays t 1
  | f + 1 => let t' := Date.addDays t 1; if diaUtil feriados t' then t' else proximoDiaUtil feriados t' f

/-- `k` working days after `t`. -/
def somaDiasUteis (feriados : List Date) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => somaDiasUteis feriados (proximoDiaUtil feriados t 60) k

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 5 (vigor 1900-01-01). Last day for the worker to request evaluation by
curricular weighting: five working days after the communication of n.º 4. -/
def prazoPonderacao18 (feriados : List Date) (comunicacao : Date) : Date := somaDiasUteis feriados comunicacao 5

-- A communication on Friday 2018-03-02 gives a deadline on Friday 2018-03-09 (no holidays).
example : prazoPonderacao18 [] ⟨2018, 3, 2⟩ = ⟨2018, 3, 9⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 8 a), b) (vigor 1900-01-01). Share of the pay increase
of n.º 1 a) paid on a date (given by
its key `y*10000+m*100+d`): 25 % from 2018-01-01, 50 % from 2018-09-01, 75 % from 2019-05-01, 100 % from 2019-12-01. -/
def faseamento18 (k : Nat) : Int :=
  if k < 20180101 then 0
  else if k < 20180901 then 25000
  else if k < 20190501 then 50000
  else if k < 20191201 then 75000
  else 100000

theorem faseamento18_monotono (a b : Nat) (h : a ≤ b) : faseamento18 a ≤ faseamento18 b := by
  unfold faseamento18
  repeat' split
  all_goals omega

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 8 (vigor 1900-01-01). Amount due on a date for a
monthly increase of n.º 1 a) (exact,
10⁻⁵ cent). -/
def acrescimoDevido18 (acrescimoMensal : Cents) (data : Date) : Int := scaled acrescimoMensal (faseamento18 data.key)

/-- Administration of the body. -/
inductive Administracao where
  | central | regional | local

/-- Who issues the prior despacho of n.º 9. -/
inductive Emissor18 where
  | membrosSetorEFinancasAP
  | presidenteOrgaoExecutivo
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 9 (vigor 1900-01-01). The prior favourable despacho for promotions comes from
the sector and Finance/Public Administration members, except in regional and local administration, where the president
of the executive organ issues it. -/
def emissorDespacho18 : Administracao → Emissor18
  | .central => .membrosSetorEFinancasAP
  | _ => .presidenteOrgaoExecutivo

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 1 b), n.º 9, n.º 10, n.º 11, n.º 13 (vigor 1900-01-01). A promotion (including
change of category or post, graduation, competition for a higher category, internal selection for level or step) is
valid only with a favourable prior despacho of the competent issuer; otherwise it is null.

`procedimento` is the day on which the competition opens or goes on, if there is one (n.º 10). -/
def promocaoValida (adm : Administracao) (emissor : Emissor18) (favoravel : Bool)
    (despacho : Date) (procedimento : Option Date) (promocao : Date) : Bool :=
  decide (emissor = emissorDespacho18 adm) && favoravel && decide (despacho ≤ promocao) &&
    procedimento.all (fun p => decide (despacho < p)) && decide (⟨2018, 1, 1⟩ ≤ promocao)

/-- Despacho of 1 June and promotion of 1 September 2018: null if the competition opened in March.
-/
example : [some ⟨2018, 3, 1⟩, some ⟨2018, 7, 2⟩, none].map (fun procedimento =>
    promocaoValida .local .presidenteOrgaoExecutivo true ⟨2018, 6, 1⟩ procedimento ⟨2018, 9, 1⟩) =
    [false, true, true] := by decide

/-! ## Art. 26 -/

/-- Source: Lei 114/2017 [corpo] art. 26 n.º 1, n.º 2 (vigor 1900-01-01). A mobility may be extended
to 2018-12-31 if it exists at the entry into force of the law and its maximum duration ends during
2018 (n.º 1), or if it ended on 2017-12-31 (n.º 2). -/
def mobilidadeProrrogavel (existiaEntradaVigor : Bool) (termo : Date) : Bool :=
  (existiaEntradaVigor && termo.y == 2018) || termo == ⟨2017, 12, 31⟩

/-- A mobility that ended on 2017-12-31 no longer exists on 2018-01-01 and may still be extended.
One whose limit is in 2018 has to exist on that day. -/
example : mobilidadeProrrogavel false ⟨2017, 12, 31⟩ = true ∧
    mobilidadeProrrogavel false ⟨2018, 6, 30⟩ = false := by decide

/-- Source: Lei 114/2017 [corpo] art. 26 n.º 3, n.º 4 (vigor 1900-01-01). For an assignment of public interest (LTFP art.
243) the extension also needs a favourable parecer: of the Finance and Public Administration members, or in local
authorities of the president of the executive organ. -/
def prorrogacao26 (existiaEntradaVigor : Bool) (termo : Date) (acordo cedencia autarquia : Bool)
    (parecerMembros parecerPresidente : Bool) : Option Date :=
  if mobilidadeProrrogavel existiaEntradaVigor termo && acordo &&
      (!cedencia || (if autarquia then parecerPresidente else parecerMembros))
  then some ⟨2018, 12, 31⟩ else none

/-! ## Art. 29 -/

/-- Source: Lei 114/2017 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Each year, by 31 May, the Government publishes the
multi-year forecast of entries and exits for the following four years: deadline and years covered. -/
def previsao29 (ano : Nat) : Date × List Nat :=
  (passaFim ⟨ano, 5, 31⟩, [ano + 1, ano + 2, ano + 3, ano + 4])

/-- 31 May 2018 was Corpo de Deus. -/
example : (previsao29 2018).1 = ⟨2018, 6, 1⟩ := by decide +kernel

/-! ## Art. 32 -/

/-- Source: Lei 114/2017 [corpo] art. 32 n.º 1, n.º 2 (vigor 1900-01-01). Publication deadlines: organic law and career
statute by end of January 2018, pay system by end of June 2018; both with effects retroactive to 2018-01-01. -/
def prazosPublicacao32 : Date × Date × Date := (⟨2018, 1, 31⟩, ⟨2018, 6, 30⟩, ⟨2018, 1, 1⟩)

/-- Source: Lei 114/2017 [corpo] art. 32 n.º 4 (vigor 1900-01-01). A notary or notary official whose licence lapses in 2018
may request a two-year extension of its maximum duration: new lapse date. -/
def licencaProrrogada32 (caducidade : Date) (requer : Bool) : Date :=
  if requer && caducidade.y == 2018 then { caducidade with y := caducidade.y + 2 } else caducidade

/-! ## Art. 37 -/

/-- Source: Lei 114/2017 [corpo] art. 37 n.º 1, n.º 2 (vigor 2018-01-01). Payroll cap: the largest annual total of the last
five years plus the charges of n.º 2 (PREVPAP, minimum wage and meal allowance, aggregation, career unfreezing, the
cited decree-laws and articles). -/
def teto37 (a b c d e : Cents) (encargosN2 : Cents) : Cents :=
  max a (max b (max c (max d e))) + encargosN2

theorem teto37_cobre_cada_ano (a b c d e x : Cents) (hx : 0 ≤ x) :
    a ≤ teto37 a b c d e x ∧ b ≤ teto37 a b c d e x ∧ c ≤ teto37 a b c d e x ∧
      d ≤ teto37 a b c d e x ∧ e ≤ teto37 a b c d e x := by
  simp only [teto37, Cents] at *
  omega

/-- Ways a hire can be lawful under art. 37. -/
structure Contratacao37 where
  totalRemuneracoes : Cents
  /-- n.º 3: fixed-term teacher/researcher for programmes, projects, services, paid only from FCT, own or EU revenue -/
  termoFinanciamentoProprio : Bool := false
  /-- n.º 4: favourable parecer, relevant public interest a), impossibility b) -/
  parecer : Bool := false
  interessePublico : Bool := false
  impossibilidadeOcupacao : Bool := false
  /-- number of contracts and amount, against the parecer's caps -/
  contratos : Nat := 0
  maxContratos : Nat := 0
  despesa : Cents := 0
  maxDespesa : Cents := 0

/-- Source: Lei 114/2017 [corpo] art. 37 n.º 1, n.º 3, n.º 4, n.º 8, n.º 9 (vigor 2018-01-01). A hire by a public
higher-education institution is valid (not null) if the payroll stays within the cap, or it is an n.º 3 fixed-term hire,
or it has the exceptional parecer with both conditions and within the fixed number and amount. Military and police
institutions are outside the article. -/
def contratacao37Valida (militarOuPolicial : Bool) (teto : Cents) (c : Contratacao37) : Bool :=
  militarOuPolicial || decide (c.totalRemuneracoes ≤ teto) || c.termoFinanciamentoProprio ||
    (c.parecer && c.interessePublico && c.impossibilidadeOcupacao && decide (c.contratos ≤ c.maxContratos) &&
      decide (c.despesa ≤ c.maxDespesa))

/-! ## Art. 42 -/

/-- Source: Lei 114/2017 [corpo] art. 42 n.º 1, n.º 2, n.º 3 (vigor 2018-01-01). Pay levels (supplements, night, rest-day
and holiday work included) of SNS EPE contracts signed after entry into force may not exceed those of the public-function
counterpart, unless the Finance and Health members authorize. -/
def remuneracao42Valida (celebradoAposEntradaVigor : Bool) (nivel nivelFuncaoPublica : Cents) (autorizacao : Bool) : Bool :=
  !celebradoAposEntradaVigor || decide (nivel ≤ nivelFuncaoPublica) || autorizacao

/-- Source: Lei 114/2017 [corpo] art. 42 n.º 5 (vigor 2018-01-01). For INEM workers, in exceptional and time-limited
situations recognized by Council of Ministers resolution, the limit of LTFP art. 120 n.º 3 is raised by 20 %. Whether a
value is within the limit. -/
def dentroLimite42 (valor limiteLTFP : Int) (inem situacaoExcecionalRCM : Bool) : Bool :=
  if inem && situacaoExcecionalRCM then decide (100 * valor ≤ 120 * limiteLTFP) else decide (valor ≤ limiteLTFP)

/-- Source: Lei 114/2017 [corpo] art. 42 n.º 5 (vigor 2018-01-01). The other reading: 20 points of
the base pay more, the limit being a percentage of it. -/
def dentroLimite42EmPontos (valor limiteLTFP remuneracaoBase : Int)
    (inem situacaoExcecionalRCM : Bool) : Bool :=
  if inem && situacaoExcecionalRCM then
    decide (100 * valor ≤ 100 * limiteLTFP + 20 * remuneracaoBase)
  else decide (valor ≤ limiteLTFP)

/-- Base pay 1000, limit 600: 720 in one reading, 800 in the other. -/
example : dentroLimite42 800 600 true true = false ∧
    dentroLimite42EmPontos 800 600 1000 true true = true := by decide

/-! ## Art. 46 -/

/-- Source: Lei 114/2017 [corpo] art. 46 n.º 1, n.º 2 (vigor 1900-01-01). Supplement on top of the pension: 75 % of the pay
of the category/step held at retirement, in proportion to contracted weekly hours when below the regime held at
retirement (floor to the cent). -/
def acrescimo46 (remuneracao : Cents) (horasContratadas horasRegime : Nat) : Cents :=
  if horasRegime = 0 then 0
  else remuneracao * 75 * (min horasContratadas horasRegime : Nat) / (100 * (horasRegime : Int))

/-- Source: Lei 114/2017 [corpo] art. 46 n.º 3 (vigor 1900-01-01). When the weeks differ, the
average of the month counts: the hours of `semanas`, against those of the regime in as many weeks.
-/
def acrescimo46Medio (remuneracao : Cents) (semanas : List Nat) (horasRegime : Nat) : Cents :=
  acrescimo46 remuneracao semanas.sum (semanas.length * horasRegime)

/-- Weeks of 10, 11, 11 and 11 hours in a regime of 40 are 10,75 hours a week, not 10. -/
example : acrescimo46Medio (4000 * euro) [10, 11, 11, 11] 40 = 80625 ∧
    acrescimo46 (4000 * euro) 10 40 = 75000 := by decide

/-- Source: Lei 114/2017 [corpo] art. 46 n.º 1 (vigor 1900-01-01). Monthly income: pension kept in full plus the supplement. -/
def rendimento46 (pensao remuneracao : Cents) (horasContratadas horasRegime : Nat) : Cents :=
  pensao + acrescimo46 remuneracao horasContratadas horasRegime

theorem acrescimo46_tempo_inteiro (r : Cents) (h : Nat) (hh : 0 < h) :
    acrescimo46 r h h = r * 75 * h / (100 * h) := by
  simp [acrescimo46, Nat.ne_of_gt hh]

theorem acrescimo46_le (r : Int) (hr : 0 ≤ r) (c h : Nat) :
    acrescimo46 r c h ≤ r * 75 / 100 := by
  unfold acrescimo46
  try simp only [Cents] at *
  split
  · exact Int.ediv_nonneg (by omega) (by omega)
  · rename_i hh
    have hm : ((min c h : Nat) : Int) ≤ h := by have := Nat.min_le_right c h; omega
    have hpos : (0 : Int) < h := by omega
    have h1 : r * 75 * ((min c h : Nat) : Int) ≤ (r * 75) * h :=
      Int.mul_le_mul_of_nonneg_left hm (by omega)
    have h2 : r * 75 * ((min c h : Nat) : Int) / (100 * h) ≤ (r * 75) * h / (100 * h) :=
      Int.ediv_le_ediv (by omega) h1
    have h3 : (r * 75) * (h : Int) / (100 * h) = r * 75 / 100 := by
      rw [Int.mul_comm (r * 75) h, Int.mul_comm 100 (h : Int), Int.mul_ediv_mul_of_pos _ _ hpos]
    omega

/-- Source: Lei 114/2017 [corpo] art. 46 n.º 4 (vigor 1900-01-01). The regime applies to ongoing situations on the
interested party's declaration, from the first day of the month after the law's entry into force. -/
def inicioEfeitos46 (entradaVigor : Date) : Date :=
  if entradaVigor.m = 12 then ⟨entradaVigor.y + 1, 1, 1⟩ else ⟨entradaVigor.y, entradaVigor.m + 1, 1⟩

/-! ## Art. 54 -/

/-- Publication date of Lei 114/2017 (DB header: Diário da República n.º 249/2017, Série I de 2017-12-29). -/
def publicacao : Date := ⟨2017, 12, 29⟩

/-- Source: Lei 114/2017 [corpo] art. 54 n.º 1, n.º 2 (vigor 1900-01-01). Exceptional period of one year after publication
for the regularisation (Timor-Leste), and 30 days for the Government to adopt the mechanisms. -/
def prazos54 : Date × Date :=
  (passaFim { publicacao with y := publicacao.y + 1 }, passaFim (publicacao.addDays 30))

/-- 29 December 2018 is a Saturday and does not pass; 28 January 2018 is a Sunday. -/
theorem prazos54_valor : prazos54 = (⟨2018, 12, 29⟩, ⟨2018, 1, 29⟩) := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 54 n.º 1 (vigor 1900-01-01). A person who served in Timor-Leste, not covered by DL
416/99, is regularised if the request falls within the period. -/
def regularizacao54 (exerceuTimor abrangidoDL416 : Bool) (pedido : Date) : Bool :=
  exerceuTimor && !abrangidoDL416 && decide (pedido ≤ prazos54.1)

/-! ## Art. 56 -/

/-- Source: Lei 114/2017 [corpo] art. 56 n.º 1 (vigor 1900-01-01). Global growth of public companies' debt (remunerated
financing corrected by paid-up capital, excluding investments, as computed under the execution decree-law) is limited to
2 %. -/
def endividamento56Respeitado (endividamentoAnterior endividamentoNovo : Cents) : Bool :=
  decide (100 * endividamentoNovo ≤ 102 * endividamentoAnterior)

/-! ## Art. 122 -/

/-- Source: Lei 114/2017 [corpo] art. 122 n.º 2 (vigor 1900-01-01). The regime this article eliminates, as described in it:
a 10 % reduction of the daily amount after 180 days of the grant (exact, 10⁻⁵ cent). -/
def montanteDiarioAntigo (base : Cents) (diasConcessao : Nat) : Int :=
  if diasConcessao > 180 then scaled base 90000 else scaled base cem

/-- Source: Lei 114/2017 [corpo] art. 122 n.º 1, n.º 2 (vigor 1900-01-01). After the revocation the daily amount is never
reduced, including for benefits in payment and pending claims (exact, 10⁻⁵ cent). -/
def montanteDiario122 (base : Cents) (_diasConcessao : Nat) (_emCursoOuPendente : Bool) : Int := scaled base cem

theorem ganho122 (base : Int) (d : Nat) (p : Bool) (h : 180 < d) :
    montanteDiario122 base d p - montanteDiarioAntigo base d = scaled base 10000 := by
  simp only [montanteDiario122, montanteDiarioAntigo, h, if_true, scaled, cem]
  try simp only [Cents, Rate] at *
  omega

end Law.Acts.Lei_114_2017.P029
