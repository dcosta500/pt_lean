import Law.Common

/-!
# Lei 67-A/2007 (Orçamento do Estado para 2008), batch 013: arts. 2 to 98

## Articles formalized
art. 2 (cativações: 35 %, 7,5 %, 2,5 %; descativação only for exceptional reasons with the finance minister's
authorization, the AR budget under n.º 6; redistribution within each ministry), 4 (share of the proceeds of sale or
encumbrance of immovables reverting to the service: 25 %, 75 %, 100 %; higher shares by the minister in special cases;
remainder is State revenue), 7 (reorganizations suspended until 2008-12-31 unless indispensable or saving), 11 (retention
of transfers: listed creditors, debts due and payable, 5 % cap for the autonomous regions, Lei 2/2007 for local
authorities, failure to inform), 13 (mobility from regional/local administration to the State suspended until
2008-12-31; ANPC exception and its authorization), 14 (staff-plan changes suspended until 2008-12-31 with four
exceptions), 15 (career and supplement revisions suspended until 2008-12-31 with exceptions; liability; magistrates'
progressions from 2008-01-01), 18 (CGA employer contribution: 11 %, 15 %, 3,75 %; n.º 4 exception), 20 (municipal
participation in State taxes 2008: global amount, FEF, FSM, IRS share, FFF and its reinforcement), 26 (0,2 % retention
of municipal funds: one tenth to DGAL, the rest to the technical-support offices; beneficiary), 37 (transfers between
the social-security functional headings; 2 000 000 € cap), 47 (bounds of the IRS authorization: 90 % income tests),
51 (bounds of the IRC insurance-accounting authorization: a) 5 % / unlisted exclusion, f) at least three equal years,
j) five equal parts from the period starting in 2008), 65 (ISP additional 0,005 €/l and 0,0025 €/l, fund revenue capped
at 30 000 000 € a year), 75 (EBF art. 20 revoked; still applies to interest on emigrant savings deposits made until
2007-12-31), 80 (centenary donations: cost at 140 %, IRS deduction of 30 %; until extinction of the entity), 81
(notional remuneration of share capital: 3 %, conditions, entries 2008-2010, three periods, cumulation cap
200 000 €), 86 (RGIT as amended: competence of art. 52 b) with the 25 000 € threshold, thresholds 15 000 € / 50 000 € of
arts. 75 n.º 2, 92, 93, 95, 96, 100 000 € of art. 97 b), quarter limits of art. 119 n.º 2, coimas of arts. 120 n.º 1 and
125 n.º 2), 91 (90-day authorization; constraints of n.º 2), 98 c) (settlement up to 7 500 000 € of balances existing
until 2007-12-31).

Triaged: arts. 16, 22, 67 (superseded: limited to 2008 by their own text), 95 (superseded: one report due by the end of
February 2008).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000); percentages of money are exact with `Law.scaled`
  (units of 10⁻⁵ cent). Art. 65 per-litre amounts are in 10⁻² cent (0,005 € = 50).
* Entry into force: 2008-01-01 (art. 142, read from the DB). The time-limited suspensions (arts. 7, 13, 14, 15) apply
  from that date to 2008-12-31 inclusive.
* Judgments ("razões excepcionais", "indispensáveis para o cumprimento da lei", "casos especiais devidamente
  fundamentados", "motivo imputável") are `Bool` inputs.
* Art. 2 n.os 4 and 6: n.º 4 makes every descativação subject to the finance minister; n.º 6 gives the descativação of
  the n.º 3 funds of the AR budget to the President of the AR. `descativacaoPermitida` reads n.º 6 as replacing the
  minister's authorization for that case (lex specialis); `descativacaoCumulativa` reads both as required.
  `n2_leituras_diferem` gives the case. Read as lex specialis this is not a finding.
* Art. 4: the n.º 1 to 3 shares apply only to the purposes each number names (otherwise the general 25 %); n.º 5's 100 %
  likewise only for the listed purposes. n.º 4 has no upper bound in the text; we cap at 100 %.
* Art. 18: the entity class (n.º 1, n.º 2 or n.º 3) is an input; n.º 4's special-law contribution, when it exists, is an
  optional rate that prevails.
* Art. 86 / RGIT art. 52 b): the local service head's list (114, 116 to 126) and the director's list (114, 118, 119, 126
  when tax exceeds 25 000 €) overlap literally (`n52_sobreposicao_literal`); we read the director's specific case as
  prevailing. "Valor da prestação tributária em falta" is `some p`; "não havendo lugar a prestação tributária" is `none`.
* Art. 119 n.º 2 ("reduzidos a um quarto"): limits are returned in quarter-cents so nothing is rounded.
* Art. 91 n.º 3: the 90 days run from entry into force, first day included: last day 2008-03-30 (`n91_ultimo_dia`).

## Notes (not findings)
* Art. 20 n.º 2: FEF + FSM + IRS share = 2 406 532 953 €, exactly the n.º 1 global amount (`n20_soma_componentes`).
* Art. 20 n.º 3 states the 25,3 : 2 FEF/FSM proportion for the "repartição final", but the n.º 2 amounts are not in that
  proportion (`n20_proporcao_fef_fsm`): 1 880 879 608 × 2 ≠ 151 493 982 × 25,3. n.º 3 concerns the final split per
  municipality (mapa XIX, governed by Lei 2/2007, not read here), so this is recorded only as a note.
* Art. 15 has no "diminuição da despesa" exception, unlike arts. 7 and 14 (`n14_n15_diferem`).
* Art. 18 n.º 3: 3,75 % is a quarter of the n.º 2 rate of 15 %.
* Art. 65 n.º 2: the additional is included in the art. 64 unit rates (whose ranges are "ver documento original"), not
  added on top.
* Art. 75 n.º 2: the date that matters is the deposit's, not the interest's.
* Art. 86: arts. 75 n.º 2, 92, 93 and 95 use one threshold (15 000 € of tax, or 50 000 € of customs value); art. 96
  measures goods by value net of tax.

## Findings
None.

## Left out
Art. 4 n.os 7 (terms by joint despacho), 9 (savings clauses); art. 7 n.º 2 (authorization without a condition);
art. 11 n.º 3 Lei 2/2007 terms (an input); art. 15 n.º 3 (duty to start proceedings); art. 20 n.os 4, 7 (allocation by
Lei 2/2007 indicators; definition of capitação); art. 26 n.º 2 inscription; art. 51 b) to e), g) to i), l), m) (no
number); art. 86 RGIT art. 67 (place); art. 98 a), b) (authorizations without a condition).
-/

namespace Law.Acts.Lei_67_A_2007.P013

open Law

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 67-A/2007 [decreto] art. 142 (vigor 1900-01-01). Entry into force of the 2008 Budget law. -/
def entradaVigor : Date := ⟨2008, 1, 1⟩

/-- End of the 2008 suspensions ("até 31 de Dezembro de 2008"). -/
def fim2008 : Date := ⟨2008, 12, 31⟩

/-- Within the suspension window [2008-01-01, 2008-12-31]. -/
def em2008 (d : Date) : Bool := decide (entradaVigor ≤ d) && decide (d ≤ fim2008)

/-! ## Art. 2: cativações -/

inductive Verba2 | programacaoMilitar | capitulo50 | funcionamento
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Captive share: 35 % LPM, 7,5 % chapter 50
(national financing), 2,5 % operating funds (n.os 2, 3). -/
def taxaCativo2 : Verba2 → Rate
  | .programacaoMilitar => 35000
  | .capitulo50 => 7500
  | .funcionamento => 2500

/-- Source: Lei 67-A/2007 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Captive amount (10⁻⁵ cent); operating funds of
SNS and higher-education bodies are excepted. -/
def montanteCativo2 (v : Verba2) (snsOuEnsinoSuperior : Bool) (verba : Cents) : Int :=
  match v with
  | .funcionamento => if snsOuEnsinoSuperior then 0 else scaled verba (taxaCativo2 v)
  | _ => scaled verba (taxaCativo2 v)

structure Descativacao2 where
  verba : Verba2
  razoesExcepcionais : Bool
  autorizacaoMinistroFinancas : Bool
  orcamentoAR : Bool
  despachoPresidenteAR : Bool
  propostaConselhoAdministracao : Bool

/-- Source: Lei 67-A/2007 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Descativação: exceptional reasons and the
finance minister's authorization; for the n.º 3 funds of the AR budget, the President of the AR on proposal of the
board (n.º 6, read as replacing the minister). -/
def descativacaoPermitida (d : Descativacao2) : Bool :=
  match d.verba, d.orcamentoAR with
  | .funcionamento, true => d.razoesExcepcionais && d.despachoPresidenteAR && d.propostaConselhoAdministracao
  | _, _ => d.razoesExcepcionais && d.autorizacaoMinistroFinancas

/-- Source: Lei 67-A/2007 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Alternative reading: n.º 4 ("sempre sujeita")
and n.º 6 both required for the AR budget. -/
def descativacaoCumulativa (d : Descativacao2) : Bool :=
  d.razoesExcepcionais && d.autorizacaoMinistroFinancas &&
  (match d.verba, d.orcamentoAR with
   | .funcionamento, true => d.despachoPresidenteAR && d.propostaConselhoAdministracao
   | _, _ => true)

theorem n2_leituras_diferem :
    ∃ d, descativacaoPermitida d = true ∧ descativacaoCumulativa d = false :=
  ⟨⟨.funcionamento, true, false, true, true, true⟩, by decide, by decide⟩

theorem n2_leituras_coincidem_fora_AR (d : Descativacao2) (h : d.orcamentoAR = false) :
    descativacaoPermitida d = descativacaoCumulativa d := by
  cases d with
  | mk v r a ar p c => cases v <;> simp_all [descativacaoPermitida, descativacaoCumulativa]

/-- Source: Lei 67-A/2007 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Redistribution of captive amounts: within the
same ministry, by despacho of its minister. -/
def redistribuicaoPermitida2 (mesmoMinisterio despachoMinistro : Bool) : Bool :=
  mesmoMinisterio && despachoMinistro

/-! ## Art. 4: proceeds of sale and encumbrance of immovables -/

inductive Destino4
  | geral | administracaoInterna | negociosEstrangeiros | defesa | justica | saude | turismo | casaPia
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Maximum share reverting: 25 % in general;
75 % internal administration (n.º 2) and foreign affairs (n.º 3); 100 % for defence, justice, health (n.º 5), Turismo de
Portugal (n.º 6), Casa Pia (n.º 7); each only for the purpose its number names. -/
def teto4 (d : Destino4) (finalidadePrevista : Bool) : Rate :=
  if finalidadePrevista then
    match d with
    | .geral => 25000
    | .administracaoInterna => 75000
    | .negociosEstrangeiros => 75000
    | _ => 100000
  else 25000

/-- Source: Lei 67-A/2007 [decreto] art. 4 n.º 4 (vigor 1900-01-01). A share is valid within the cap, or above it
when the minister so fixes in a reasoned special case for installations of the services. -/
def afectacaoValida4 (d : Destino4) (finalidadePrevista casoEspecialFundamentado despachoMF destinoInstalacoes : Bool)
    (pct : Rate) : Bool :=
  decide (0 ≤ pct) && decide (pct ≤ cem) &&
  (decide (pct ≤ teto4 d finalidadePrevista) || (casoEspecialFundamentado && despachoMF && destinoInstalacoes))

/-- Source: Lei 67-A/2007 [decreto] art. 4 n.º 8 (vigor 1900-01-01). The remainder is State revenue (10⁻⁵ cent). -/
def receitaEstado4 (produto : Cents) (pct : Rate) : Int := produto * cem - scaled produto pct

theorem n4_receita_estado_nao_negativa (d : Destino4) (f c m i : Bool) (produto : Cents) (pct : Rate)
    (hp : 0 ≤ produto) (hv : afectacaoValida4 d f c m i pct = true) : 0 ≤ receitaEstado4 produto pct := by
  simp only [afectacaoValida4, Bool.and_eq_true, decide_eq_true_eq] at hv
  have h : receitaEstado4 produto pct = produto * (cem - pct) := by
    simp only [receitaEstado4, scaled, Int.mul_sub]
  rw [h]
  obtain ⟨⟨_, h2⟩, _⟩ := hv
  exact Int.mul_nonneg hp (Int.sub_nonneg.mpr h2)

/-! ## Art. 7: reorganizations -/

/-- Source: Lei 67-A/2007 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Reorganization of public services suspended
until 2008-12-31, unless indispensable for complying with the law or it reduces expenditure. -/
def reorganizacaoSuspensa7 (d : Date) (indispensavelLei reduzDespesa : Bool) : Bool :=
  em2008 d && !indispensavelLei && !reduzDespesa

/-! ## Art. 11: retention of transfers -/

inductive Destinatario11 | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Retention permitted: debt due and payable to a
listed creditor (n.º 1), not above the debt; for regions at most 5 % of the annual transfer; for local authorities only
on the terms of Lei 2/2007 (n.º 3). -/
def retencaoPermitida11 (dest : Destinatario11) (credorListado vencidaExigivel termosLei2_2007 : Bool)
    (divida transferenciaAnual retido : Cents) : Bool :=
  credorListado && vencidaExigivel && decide (0 ≤ retido) && decide (retido ≤ divida) &&
  match dest with
  | .organismoAutonomo => true
  | .regiaoAutonoma => decide (retido * cem ≤ scaled transferenciaAnual 5000)
  | .autarquia => termosLei2_2007

/-- Source: Lei 67-A/2007 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Transfers may be withheld (and twelfths
refused) while information is not timely given for a reason imputable to the bodies, until remedied. -/
def retencaoPorFaltaInformacao11 (informacaoTempestiva motivoImputavel sanada : Bool) : Bool :=
  !informacaoTempestiva && motivoImputavel && !sanada

/-! ## Art. 13: mobility -/

/-- Source: Lei 67-A/2007 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Secondment, requisition and transfer (and,
n.º 2, the mobility of the new public-employment law) from regional/local administration to the State suspended until
2008-12-31; not for ANPC technical, operational or command posts (n.º 3). -/
def mobilidadeSuspensa13 (d : Date) (origemRegionalOuAutarquica destinoEstado lugarANPC : Bool) : Bool :=
  em2008 d && origemRegionalOuAutarquica && destinoEstado && !lugarANPC

/-- Source: Lei 67-A/2007 [decreto] art. 13 n.º 4 (vigor 1900-01-01). ANPC mobility: joint despacho of the three
ministers, preceded by the origin service's authorization when required. -/
def mobilidadeANPCAutorizada13 (despachoConjunto exigeAutorizacaoOrigem autorizacaoOrigem : Bool) : Bool :=
  despachoConjunto && (!exigeAutorizacaoOrigem || autorizacaoOrigem)

/-! ## Arts. 14, 15: staff plans, careers and supplements -/

/-- Source: Lei 67-A/2007 [decreto] art. 14 (vigor 1900-01-01). Staff-plan changes suspended until 2008-12-31,
except those from the new employment law, indispensable for the law or its regulation, executing judgments, or
reducing expenditure. -/
def alteracaoQuadroSuspensa14 (d : Date) (novaLeiVinculos indispensavelLei sentenca reduzDespesa : Bool) : Bool :=
  em2008 d && !(novaLeiVinculos || indispensavelLei || sentenca || reduzDespesa)

/-- Source: Lei 67-A/2007 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Revisions of careers and supplements suspended
until 2008-12-31, except those from the new employment law, the general pay update, indispensable for the law, or
executing judgments. -/
def revisaoCarreiraSuspensa15 (d : Date) (novaLeiVinculos actualizacaoGeral indispensavelLei sentenca : Bool) : Bool :=
  em2008 d && !(novaLeiVinculos || actualizacaoGeral || indispensavelLei || sentenca)

/-- Source: Lei 67-A/2007 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Updating a supplement in breach of n.º 1 makes
the heads of the State service civilly, disciplinarily and financially liable. -/
def responsabilidadeDirigentes15 (d : Date) (actualizacaoSuplemento servicoEstado novaLei geral indisp sent : Bool) :
    Bool :=
  actualizacaoSuplemento && servicoEstado && revisaoCarreiraSuspensa15 d novaLei geral indisp sent

/-- Source: Lei 67-A/2007 [decreto] art. 15 n.º 4 (vigor 1900-01-01). From 2008-01-01 the progressions of judges
and public prosecutors follow their statutes. -/
def progressaoPorEstatuto15 (d : Date) (juizOuMagistradoMP : Bool) : Bool :=
  juizOuMagistradoMP && decide (entradaVigor ≤ d)

theorem n14_n15_diferem :
    alteracaoQuadroSuspensa14 ⟨2008, 6, 1⟩ false false false true = false ∧
    revisaoCarreiraSuspensa15 ⟨2008, 6, 1⟩ false false false false = true := by decide

theorem n15_fora_de_2008 (d : Date) (a b c e : Bool) (h : fim2008 < d) : revisaoCarreiraSuspensa15 d a b c e = false := by
  have : ¬ d ≤ fim2008 := fun h' => absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [revisaoCarreiraSuspensa15, em2008, this]

/-! ## Art. 18: CGA contributions -/

inductive Entidade18
  /-- n.º 1: sovereign bodies and autonomous entities not contributing on 2006-12-31. -/
  | semObrigacaoEm2006
  /-- n.º 2: the remaining autonomous entities. -/
  | restantes
  /-- n.º 3: CGA liable only for survivors' pensions. -/
  | soSobrevivencia
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Monthly contribution rate: 11 % (n.º 1),
15 % (n.º 2), 3,75 % (n.º 3). -/
def taxaCGA18 : Entidade18 → Rate
  | .semObrigacaoEm2006 => 11000
  | .restantes => 15000
  | .soSobrevivencia => 3750

/-- Source: Lei 67-A/2007 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Contribution on remuneration subject to quota
(10⁻⁵ cent); a special law fixing the general-regime employer rate for entities whose pensions moved to the CGA
prevails. -/
def contribuicaoCGA18 (e : Entidade18) (taxaRegimeGeralEspecial : Option Rate) (remuneracao : Cents) : Int :=
  scaled remuneracao (taxaRegimeGeralEspecial.getD (taxaCGA18 e))

/-! ## Art. 20: municipal participation in State taxes, 2008 -/

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Global municipal participation 2008:
2 406 532 953 €. -/
def participacaoGlobal20 : Cents := 2406532953 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 2 a) (vigor 1900-01-01). FEF: 1 880 879 608 €. -/
def fef20 : Cents := 1880879608 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 2 b) (vigor 1900-01-01). FSM: 151 493 982 €. -/
def fsm20 : Cents := 151493982 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 2 c) (vigor 1900-01-01). 5 % IRS participation: 374 159 363 €. -/
def irs20 : Cents := 374159363 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 3 (vigor 1900-01-01). FEF : FSM proportion 25,3 % : 2 %. -/
def proporcaoFEF20 : Rate := 25300
def proporcaoFSM20 : Rate := 2000

/-- Source: Lei 67-A/2007 [decreto] art. 20 n.º 5 (vigor 1900-01-01). FFF 2008: 198 218 007 €, including the
1 418 565 € reinforcement of n.º 6. -/
def fff20 : Cents := 198218007 * 100
def reforcoFFF20 : Cents := 1418565 * 100

theorem n20_soma_componentes : fef20 + fsm20 + irs20 = participacaoGlobal20 := by decide

theorem n20_proporcao_fef_fsm : fef20 * proporcaoFSM20 ≠ fsm20 * proporcaoFEF20 := by decide

/-! ## Art. 26: retention of municipal funds -/

/-- Source: Lei 67-A/2007 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Retention of 0,2 % of each mainland
municipality's funds (10⁻⁵ cent). -/
def retencao26 (continente : Bool) (fundos : Cents) : Int := if continente then scaled fundos 200 else 0

/-- Source: Lei 67-A/2007 [decreto] art. 26 n.º 1 (vigor 1900-01-01). One tenth of the retention is DGAL revenue. -/
def parteDGAL26 (continente : Bool) (fundos : Cents) : Int := if continente then scaled fundos 20 else 0

/-- Source: Lei 67-A/2007 [decreto] art. 26 n.º 2 (vigor 1900-01-01). The rest funds the technical-support offices. -/
def parteGAT26 (continente : Bool) (fundos : Cents) : Int := retencao26 continente fundos - parteDGAL26 continente fundos

theorem n26_um_decimo (c : Bool) (f : Cents) : 10 * parteDGAL26 c f = retencao26 c f := by
  cases c <;> simp [parteDGAL26, retencao26, scaled] <;> omega

inductive Entidade26 | ccdr | areaMetropolitana | associacaoMunicipios
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Beneficiary: the body the office depends on;
in the Lisbon and Porto metropolitan areas, the metropolitan area. -/
def beneficiario26 (amLisboaOuPorto : Bool) (dependencia : Entidade26) : Entidade26 :=
  if amLisboaOuPorto then .areaMetropolitana else dependencia

/-! ## Art. 37: social-security functional headings -/

/-- Source: Lei 67-A/2007 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Formação profissional → Administração: for
extra costs of the ESF credit line, with the ministers' authorization (n.º 3). -/
def transferencia37n1 (encargosLinhaCredito autorizacaoMinistros : Bool) : Bool :=
  encargosLinhaCredito && autorizacaoMinistros

/-- Source: Lei 67-A/2007 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Administração → Formação profissional: up to
2 000 000 €, if the credit line is not used, with the ministers' authorization. -/
def transferencia37n2 (linhaNaoUtilizada autorizacaoMinistros : Bool) (montante : Cents) : Bool :=
  linhaNaoUtilizada && autorizacaoMinistros && decide (0 ≤ montante) && decide (montante ≤ 2000000 * 100)

/-! ## Art. 47: IRS authorization -/

/-- Source: Lei 67-A/2007 [decreto] art. 47 a) (vigor 1900-01-01). Option open to a non-resident living in another
EU State earning at least 90 % of world income in Portugal. -/
def opcaoEquiparacao47 (residenteOutroEM : Bool) (rendimentoPT rendimentoGlobal : Cents) : Bool :=
  residenteOutroEM && decide (rendimentoGlobal * 9 ≤ rendimentoPT * 10)

/-- Source: Lei 67-A/2007 [decreto] art. 47 c) (vigor 1900-01-01). Extension to the household when at least 90 % of
the whole household's income has its source in Portugal. -/
def opcaoAgregado47 (residenteOutroEM : Bool) (rendimentoPTAgregado rendimentoGlobalAgregado : Cents) : Bool :=
  residenteOutroEM && decide (rendimentoGlobalAgregado * 9 ≤ rendimentoPTAgregado * 10)

/-! ## Art. 51: IRC authorization for insurers -/

/-- Source: Lei 67-A/2007 [decreto] art. 51 n.º 2 a) (vigor 1900-01-01). Fair-value changes of instruments at fair
value through profit or loss count, except holdings above 5 % of share capital or unlisted equity instruments. -/
def justoValorConcorre51 (participacaoCapital : Rate) (capitalProprioNaoCotado : Bool) : Bool :=
  !(decide (participacaoCapital > 5000) || capitalProprioNaoCotado)

/-- Source: Lei 67-A/2007 [decreto] art. 51 n.º 2 f) (vigor 1900-01-01). Multi-year charges spread in equal parts
over at least three years. -/
def reparticaoPlurianualValida51 (anos : Nat) : Bool := decide (3 ≤ anos)

/-- Source: Lei 67-A/2007 [decreto] art. 51 n.º 2 j) (vigor 1900-01-01). First-adoption change counted in equal
fifths in the period starting in 2008 and the four following; returned in fifths of a cent. -/
def parcelaTransicao51 (variacao : Cents) (anoInicioPeriodo : Nat) : Int :=
  if 2008 ≤ anoInicioPeriodo ∧ anoInicioPeriodo ≤ 2012 then variacao else 0

theorem n51j_soma_parcelas (v : Cents) :
    parcelaTransicao51 v 2008 + parcelaTransicao51 v 2009 + parcelaTransicao51 v 2010 +
    parcelaTransicao51 v 2011 + parcelaTransicao51 v 2012 = 5 * v ∧
    ∀ a, (a < 2008 ∨ 2012 < a) → parcelaTransicao51 v a = 0 := by
  refine ⟨by simp [parcelaTransicao51]; omega, fun a h => ?_⟩
  simp only [parcelaTransicao51]
  split <;> omega

/-! ## Art. 65: ISP additional -/

/-- Source: Lei 67-A/2007 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Additional per litre in 2008 (10⁻² cent):
0,005 € petrol, 0,0025 € road and coloured diesel. -/
def adicionalGasolina65 : Int := 50
def adicionalGasoleo65 : Int := 25

/-- Source: Lei 67-A/2007 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Annual revenue of the DL 63/2004 fund
(10⁻² cent), capped at 30 000 000 €. -/
def receitaFundo65 (litrosGasolina litrosGasoleo : Nat) : Int :=
  min (litrosGasolina * adicionalGasolina65 + litrosGasoleo * adicionalGasoleo65) (30000000 * 10000)

theorem n65_receita_limitada (g d : Nat) : receitaFundo65 g d ≤ 30000000 * 10000 := by
  unfold receitaFundo65; omega

/-! ## Art. 75: EBF art. 20 -/

/-- Source: Lei 67-A/2007 [decreto] art. 75 n.º 2 (vigor 1900-01-01). EBF art. 20 (revoked by n.º 1) still applies
to interest on emigrant-savings deposits made until 2007-12-31. -/
def ebf20Aplicavel75 (contaPoupancaEmigrante : Bool) (dataDeposito : Date) : Bool :=
  contaPoupancaEmigrante && decide (dataDeposito ≤ ⟨2007, 12, 31⟩)

/-! ## Art. 80: centenary of the Republic -/

/-- Source: Lei 67-A/2007 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Donations count as cost (IRC and IRS cat. B)
at 140 % (10⁻⁵ cent), while the entity exists (n.º 5). -/
def custoDonativo80 (entidadeExiste : Bool) (donativo : Cents) : Int :=
  if entidadeExiste then scaled donativo 140000 else 0

/-- Source: Lei 67-A/2007 [decreto] art. 80 n.º 2 (vigor 1900-01-01). IRS deduction of 30 % for resident
individuals, if not booked as cost (10⁻⁵ cent). -/
def deducaoColecta80 (entidadeExiste residenteSingular contabilizadoCusto : Bool) (donativo : Cents) : Int :=
  if entidadeExiste && residenteSingular && !contabilizadoCusto then scaled donativo 30000 else 0

/-! ## Art. 81: notional remuneration of share capital -/

structure Entrada81 where
  valor : Cents
  ano : Nat
  emDinheiro : Bool

/-- Source: Lei 67-A/2007 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Deduction of 3 % of cash contributions (SME,
eligible partners, no indirect methods), for entries in 2008-2010 (n.º 2 a)), in the entry's period and the two
following (n.º 2 b)); 10⁻⁵ cent. -/
def deducao81 (pme sociosElegiveis metodosIndirectos : Bool) (e : Entrada81) (periodo : Nat) : Int :=
  if pme && sociosElegiveis && !metodosIndirectos && e.emDinheiro &&
     decide (2008 ≤ e.ano) && decide (e.ano ≤ 2010) && decide (e.ano ≤ periodo) && decide (periodo ≤ e.ano + 2)
  then scaled e.valor 3000 else 0

theorem n81_sem_deducao_apos_2012 (p s m : Bool) (e : Entrada81) (periodo : Nat) (h : 2012 < periodo) :
    deducao81 p s m e periodo = 0 := by
  unfold deducao81
  split
  · rename_i hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    omega
  · rfl

inductive OutroBeneficio81 | nenhum | interioridade | outro
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Cumulation only with the interiority
benefits, together at most 200 000 € per entity over three years. -/
def cumulacaoPermitida81 (b : OutroBeneficio81) (totalTresAnos : Cents) : Bool :=
  match b with
  | .nenhum => true
  | .interioridade => decide (totalTresAnos ≤ 200000 * 100)
  | .outro => false

/-! ## Art. 86: RGIT as amended -/

inductive Autoridade52 | dirigenteLocal | directorFinancas
  deriving DecidableEq, Repr

/-- Literal list of the local service head (art. 52 b), first part). -/
def listaLocal52 (art : Nat) : Bool := art == 114 || (116 ≤ art && art ≤ 126)

/-- Literal list of the director of finance (art. 52 b), second part). -/
def listaDirector52 (art : Nat) (impostoFalta : Cents) : Bool :=
  ((art == 114 || art == 118 || art == 119 || art == 126) && decide (impostoFalta > 25000 * 100)) ||
  art == 113 || art == 115 || art == 127 || art == 128 || art == 129

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 52 b): competence for fiscal coimas; the
director's specific case prevails; autonomous contra-ordenações go to the local head. -/
def competencia52 (art : Nat) (autonoma : Bool) (impostoFalta : Cents) : Option Autoridade52 :=
  if listaDirector52 art impostoFalta then some .directorFinancas
  else if listaLocal52 art || autonoma then some .dirigenteLocal
  else none

theorem n52_sobreposicao_literal :
    listaLocal52 118 = true ∧ listaDirector52 118 (25000 * 100 + 1) = true ∧
    competencia52 118 false (25000 * 100) = some .dirigenteLocal ∧
    competencia52 118 false (25000 * 100 + 1) = some .directorFinancas := by decide

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT arts. 75 n.º 2, 92, 93, 95 (and 96 with value
net of tax): tax due above 15 000 €, or, with no tax due, goods above 50 000 €. -/
def limiarAduaneiro86 (prestacaoEmFalta : Option Cents) (valorMercadoria : Cents) : Bool :=
  match prestacaoEmFalta with
  | some p => decide (p > 15000 * 100)
  | none => decide (valorMercadoria > 50000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 75 n.º 2: early payment of the coima
excluded above the threshold. -/
def pagamentoAntecipadoPermitido75 (prestacaoEmFalta : Option Cents) (valorMercadoria : Cents) : Bool :=
  !limiarAduaneiro86 prestacaoEmFalta valorMercadoria

/-- Penalty frame of RGIT arts. 92, 93, 95, 96: prison up to 3 years or fine up to 360 days. -/
structure Pena86 where
  prisaoMaxMeses : Nat
  multaMaxDias : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT arts. 92 n.º 1, 93 n.º 1, 95 n.º 1, 96 n.º 1:
the crime frame applies only above the threshold. -/
def penaCrime86 (prestacaoEmFalta : Option Cents) (valorMercadoria : Cents) : Option Pena86 :=
  if limiarAduaneiro86 prestacaoEmFalta valorMercadoria then some ⟨36, 360⟩ else none

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 97 b): qualified when goods exceed
100 000 €. -/
def qualificado97b (valorMercadoria : Cents) : Bool := decide (valorMercadoria > 100000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 119 n.º 2: with no tax to assess, the
n.º 1 limits are reduced to a quarter; returned in quarter-cents. -/
def limites119 (minimo maximo : Cents) (semImposto : Bool) : Int × Int :=
  if semImposto then (minimo, maximo) else (4 * minimo, 4 * maximo)

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 120 n.º 1: missing books or export file,
coima 150 € to 15 000 €. -/
def coima120Valida (coima : Cents) : Bool := decide (150 * 100 ≤ coima) && decide (coima ≤ 15000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 86 (vigor 1900-01-01). RGIT art. 125 n.º 2: failure to withhold where
exemption conditions exist but proof was not given in time: coima 250 € to 2 500 €. -/
def coima125n2 (faltaRetencao pressupostosDispensa provaNoPrazo : Bool) (coima : Cents) : Bool :=
  faltaRetencao && pressupostosDispensa && !provaNoPrazo &&
  decide (250 * 100 ≤ coima) && decide (coima ≤ 2500 * 100)

/-! ## Art. 91: republication authorization -/

/-- Source: Lei 67-A/2007 [decreto] art. 91 n.º 3 (vigor 1900-01-01). The authorization lasts 90 days from entry
into force (first day included). -/
def autorizacao91Vigente (d : Date) : Bool :=
  decide (entradaVigor.toDays ≤ d.toDays) && decide (d.toDays < entradaVigor.toDays + 90)

/-- Source: Lei 67-A/2007 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Use within the authorization: one of the
three codes, no change to the substantive meaning, within the 90 days. -/
def usoAutorizacao91 (d : Date) (diplomaAbrangido semAlteracaoSentido : Bool) : Bool :=
  diplomaAbrangido && semAlteracaoSentido && autorizacao91Vigente d

theorem n91_ultimo_dia :
    autorizacao91Vigente ⟨2008, 3, 30⟩ = true ∧ autorizacao91Vigente ⟨2008, 3, 31⟩ = false := by decide

/-! ## Art. 98 c): regional balances -/

/-- Source: Lei 67-A/2007 [decreto] art. 98 c) (vigor 1900-01-01). Settlement of the State-regions balance of debts
and credits existing until 2007-12-31, up to 7 500 000 €. -/
def liquidacaoSaldo98 (dataConstituicao : Date) (saldo : Cents) : Bool :=
  decide (dataConstituicao ≤ ⟨2007, 12, 31⟩) && decide (0 ≤ saldo) && decide (saldo ≤ 7500000 * 100)

end Law.Acts.Lei_67_A_2007.P013
