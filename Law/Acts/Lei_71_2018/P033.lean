import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 71/2018 (Orçamento do Estado para 2019), batch 033: arts. 124 to 176

## Articles formalized
art. 124 (transfers to the FEFSS; 50 000 000 € global ceiling for FNRE + affordable housing; onerosity of IGFSS
property occupied without a lease), 127 (data exchanges SS/CGA -> AT by end of February; AT -> SS/CGA 60 days after
the IRS deadline and by the end of the second month after a change), 131 (10 % increase of unemployment benefit and
of the self-employed cessation benefit: couples with children, single-parent households, maintenance of n.º 3,
request, temporal scope), 139 (60 915 000 € lease ceiling), 140 (EU fund advances: 2 600 000 000 € / 550 000 000 €
ceilings with compensation, 43 200 000 € FSE ceiling, 15 000 000 € IFAP ceiling, regularisation deadlines),
141 (treasury unity: who is bound, exclusions, sanctions of n.º 8: 5 % cativação, one-twelfth retention from the
second month), 142 (State guarantee ceilings), 143 and 144 (use of chapter 60/70 balances: payment by 2020-02-14,
obligation by 2019-12-31, account closed by 2020-02-21), 147 (10 000 000 000 € net direct borrowing), 148 (IHRU
50 000 000 €, counted in the art. 147 limit, five-year capital use), 149 (gross issuance ceiling, 50-year maximum
term), 150 (15 % FX exposure), 151 (25 000 000 000 € floating debt), 153 n.º 4 (1 000 000 000 € add-on), 161
(65 000 000 € for SIRCCP), 163 (2019 fuel-management deadlines, doubled coimas in 2019, five-day notice, 20 %
retention of the FEF twelfth, 50 000 000 € credit line), 167 (2019 reference budget 27 011 350 €, AHB funding kept
between 0 % and +2,07 % of 2018), 170 (report by end of 2019, regulation 60 days after entry into force).

Triaged: arts. 132, 166, 173, 176 (superseded, limited to 2019), 159 (organisational).

## Year-on-year comparison (Lei 114/2017, OE 2018, read from the DB in this session)
* Net direct borrowing (art. 147 vs Lei 114/2017 art. 141): 10 200 000 000 € -> 10 000 000 000 € (`endividamento_desce`).
* Floating debt (art. 151 vs art. 145): 20 000 000 000 € -> 25 000 000 000 € (`flutuante_sobe`).
* FX exposure (art. 150 vs art. 144): 15 % both years.
* Guarantees (art. 142 vs art. 136): n.º 1 6 000 000 000 € -> 4 000 000 000 €, n.º 2 a) 1 500 000 000 € ->
  2 000 000 000 €, b) and c) unchanged; total of n.os 1-2 falls from 27 700 000 000 € to 26 200 000 000 €
  (`garantias_total_2018_2019`); n.º 1 falls while n.º 2 a) rises, so neither year's ceilings dominate the
  other's (`garantias_nao_comparaveis`).

## Modelling choices and readings
* Money in `Cents`; percentages compared by cross-multiplication (no rounding stated anywhere in these articles).
* Art. 124 n.º 1: a negative annual balance transfers nothing (`max 0`). N.º 2 "ambos com um investimento global
  máximo": one combined ceiling for the FNRE participation and the housing acquisition.
* Art. 127 n.º 3: the IRS filing deadline is a parameter; "até 60 dias após" = deadline + 60 days.
  The end of these periods, and of the date of art. 163 n.º 7, passes from a Sunday or holiday to
  the next working day (Código Civil, art. 279 e), `passaFim`).
* Art. 131: "calculado de acordo com as normas em vigor" -> the base daily amount is an input;
  result kept ×100 (hundredths of a cent). N.º 3 "e, neste último caso" is read as attaching the
  SSD / no-benefit condition only to the spouse who stops receiving unemployment benefit; a spouse
  who stops receiving the cessation benefit keeps the increase for the other unconditionally
  (`n3_assimetria`; note below). "Mantém-se a majoração": it supposes that the increase already
  existed. `casoCasal` does not ask for it, so whoever requests the increase only after the other
  lost the benefit also gets it. The other reading: that person does not.
* Art. 140 n.º 3: with compensation authorised, the two ceilings of n.º 2 are read as one pooled ceiling; n.º 4: the
  inputs include advances not regularised up to 2018.
* Art. 141 n.º 8 b): retention runs from the second month after the DGO verification (`mesInicioRetencao141`).
* Art. 149 n.º 1 a): "montante dos limites ... dos artigos 147.º e 153.º" includes the art. 147 n.º 4 anticipation,
  a parameter. N.º 2: FRDP amortisations from privatisation receipts are subtracted from b).
* Art. 153 n.º 4: the 1 000 000 000 € add-on is usable only for n.º 3 needs, so it is tracked separately.
* Art. 163 n.º 2: "Durante o ano de 2019" read as the date of the infraction; the coima frame of
  DL 124/2006 art. 38 is a parameter (not read). N.º 3: the notice may be posted once five days
  passed without reply, and a later reply does not prevent it. They are part of the municipality's
  procedure: working days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`). The
  other reading: consecutive days.
* Art. 167 n.º 3: the art. 4 Lei 94/2015 result is clamped to [2018 amount, 2018 amount × 102,07 %].
* Art. 170 n.º 3: entry into force 2019-01-01 (art. 351, read from the DB), so the 60 days end on
  Saturday, 2019-03-02 (`fimDoPrazo`: a Saturday does not move the end).

## Notes (not findings)
* Art. 131 n.º 3 asymmetry: literally, if one spouse stops receiving the subsídio por cessação de atividade for
  any reason (e.g. returns to work), the other keeps the increase, while for subsídio de desemprego the increase is
  kept only if the spouse gets SSD or stays unemployed without benefit. Grammar supports this; whether intended
  is unclear (there is no SSD analogue for the cessation benefit), so recorded here, not as a finding.
* Arts. 143 and 144 state the same date rule for different chapters; the account closes seven days after the last
  allowed payment (`fecho_sete_dias`).
* Art. 148 n.º 2 makes the IHRU borrowing count inside art. 147's 10 000 000 000 €; harmless.

## Findings
None.

## Left out
Art. 124 n.º 3 (procurement principles); art. 127 n.os 1, 4 to 7 (references and competences); art. 140 n.os 5, 8,
9; art. 141 n.os 2, 6, 7, 9, 10; art. 142 n.º 7; art. 147 n.os 2, 3 (definitions of the aggregate, kept as input);
art. 153 n.os 1 to 3 (authorisations); art. 163 n.os 4 to 6, 9 to 12, 14, 15; art. 167 n.º 1; art. 170 n.os 1, 2 a)-c)
contents.
-/

namespace Law.Acts.Lei_71_2018.P033

open Law
open Law.Prazos (emFalta fimDoPrazo fimDiasUteis passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-! ## Art. 124 -/

/-- Source: Lei 71/2018 [corpo] art. 124 n.º 1 (vigor 1900-01-01). Amount to transfer to the FEFSS: the annual
surplus of the previdential system (nothing if negative) plus receipts from sale of property. -/
def transferenciaFEFSS (saldoPrevidencial receitasAlienacao : Cents) : Cents :=
  max 0 saldoPrevidencial + receitasAlienacao

/-- Source: Lei 71/2018 [corpo] art. 124 n.º 2 (vigor 1900-01-01). Global ceiling of 50 000 000 € on the FNRE
participation plus the acquisition/rehabilitation of affordable-rent housing. -/
def tetoInvestimento124 : Cents := 50000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 124 n.º 2 (vigor 1900-01-01). Combined FEFSS investment is within the ceiling. -/
def investimentoFEFSSPermitido (fnre habitacao : Cents) : Bool :=
  0 ≤ fnre && 0 ≤ habitacao && fnre + habitacao ≤ tetoInvestimento124

/-- Source: Lei 71/2018 [corpo] art. 124 n.º 4 (vigor 1900-01-01). The State-property onerosity rules apply to an
IGFSS building occupied by another public entity without a lease, until a lease is signed. -/
def onerosidadeAplica (propriedadeIGFSS ocupadoPorEntidadePublica contratoArrendamento : Bool) : Bool :=
  propriedadeIGFSS && ocupadoPorEntidadePublica && !contratoArrendamento

/-! ## Art. 127 -/

/-- Last day of a month. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Lei 71/2018 [corpo] art. 127 n.º 2 (vigor 1900-01-01). SS and CGA send the benefits paid in year `ano`
to the AT by the end of February of the following year. -/
def prazoEnvioPrestacoes (ano : Nat) : Date := passaFim (fimDoMes (ano + 1) 2)

/-- Source: Lei 71/2018 [corpo] art. 127 n.º 3 (vigor 1900-01-01). AT sends the IRS income data up to 60 days after
the IRS filing deadline (parameter). -/
def prazoEnvioRendimentos (prazoEntregaIRS : Date) : Date :=
  passaFim (Date.addDays prazoEntregaIRS 60)

/-- Source: Lei 71/2018 [corpo] art. 127 n.º 3 (vigor 1900-01-01). After any change, AT sends it by the end of the
second month following the change. -/
def prazoEnvioAlteracao (alteracao : Date) : Date :=
  passaFim (if alteracao.m ≤ 10 then fimDoMes alteracao.y (alteracao.m + 2)
    else fimDoMes (alteracao.y + 1) (alteracao.m - 10))

/-- Leap years move the February deadline, and 28 February 2021 is a Sunday. -/
example : prazoEnvioPrestacoes 2019 = ⟨2020, 2, 29⟩ ∧ prazoEnvioPrestacoes 2020 = ⟨2021, 3, 1⟩ := by
  decide +kernel

/-- A change in November is due by the end of January. -/
example : prazoEnvioAlteracao ⟨2019, 11, 5⟩ = ⟨2020, 1, 31⟩ := by decide +kernel

/-! ## Art. 131 -/

/-- Situation of a claimant of subsídio de desemprego (SD) or subsídio por cessação de atividade (SCA). -/
structure Beneficiario131 where
  /-- holds SD or SCA -/
  titular : Bool
  /-- married or in união de facto -/
  emCasal : Bool
  /-- the partner currently holds SD or SCA -/
  parceiroTitular : Bool
  /-- the partner stopped holding SCA (n.º 3) -/
  parceiroCessouSCA : Bool
  /-- the partner stopped holding SD and got SSD subsequente, or stays unemployed with no benefit (n.º 3) -/
  parceiroCessouSDComSSDOuSemPrestacao : Bool
  /-- children or equivalent dependants -/
  filhosACargo : Bool
  /-- single-parent household (DL 176/2003 art. 8.º-A, input) and sole parent -/
  monoparental : Bool
  /-- n.º 5: request filed and conditions proved -/
  requereuEProvou : Bool
  /-- n.º 6: receiving at entry into force, pending request, or request during the law's validity -/
  abrangidoN6 : Bool

/-- Source: Lei 71/2018 [corpo] art. 131 n.º 1 a) (vigor 1900-01-01). Couple case, with the maintenance of n.º 3. -/
def casoCasal (b : Beneficiario131) : Bool :=
  b.emCasal && b.filhosACargo &&
    (b.parceiroTitular || b.parceiroCessouSCA || b.parceiroCessouSDComSSDOuSemPrestacao)

/-- Source: Lei 71/2018 [corpo] art. 131 n.º 1 (vigor 1900-01-01). Entitlement to the 10 % increase (n.os 1, 3, 5, 6). -/
def temMajoracao (b : Beneficiario131) : Bool :=
  b.titular && b.requereuEProvou && b.abrangidoN6 && (casoCasal b || b.monoparental)

/-- Source: Lei 71/2018 [corpo] art. 131 n.º 2 (vigor 1900-01-01). Daily amount ×100 (hundredths of a cent):
+10 % for each beneficiary entitled. -/
def montanteDiarioX100 (b : Beneficiario131) (base : Cents) : Int :=
  if temMajoracao b then base * 110 else base * 100

/-- N.º 3 asymmetry: same facts except whether the partner's lost benefit was SCA or SD (and the partner did not
get SSD nor stay unemployed without benefit): only the SCA case keeps the increase. -/
theorem n3_assimetria :
    let b : Beneficiario131 := ⟨true, true, false, true, false, true, false, true, true⟩
    temMajoracao b = true ∧ temMajoracao { b with parceiroCessouSCA := false } = false := by decide

/-- Without request and proof (n.º 5) there is never an increase. -/
theorem sem_requerimento (b : Beneficiario131) (h : b.requereuEProvou = false) (base : Cents) :
    montanteDiarioX100 b base = base * 100 := by
  simp [montanteDiarioX100, temMajoracao, h]

/-! ## Art. 139 -/

/-- Source: Lei 71/2018 [corpo] art. 139 (vigor 1900-01-01). Lease instalments under LPM contracts: at most
60 915 000 €. -/
def locacaoPermitida (encargos : Cents) : Bool := encargos ≤ 60915000 * euro

/-! ## Art. 140 -/

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 2 a) (vigor 1900-01-01). FEDER/FSE/FC/initiatives: 2 600 000 000 €. -/
def tetoFEDER : Cents := 2600000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 2 b) (vigor 1900-01-01). FEOGA/FEADER/IFOP/FEAMP/FEP: 550 000 000 €. -/
def tetoFEOGA : Cents := 550000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 3 (vigor 1900-01-01). Advances outstanding at a moment (including
those not regularised up to 2018, n.º 4) are within the ceilings; with authorised compensation they pool. -/
def antecipacoesPermitidas (feder feoga : Cents) (compensacaoAutorizada : Bool) : Bool :=
  0 ≤ feder && 0 ≤ feoga &&
    (if compensacaoAutorizada then feder + feoga ≤ tetoFEDER + tetoFEOGA
     else feder ≤ tetoFEDER && feoga ≤ tetoFEOGA)

/-- Compensation never forbids what is allowed without it, and does allow exceeding one ceiling. -/
theorem compensacao_alarga (a b : Cents) (h : antecipacoesPermitidas a b false = true) :
    antecipacoesPermitidas a b true = true := by
  unfold Cents at *
  simp only [antecipacoesPermitidas, tetoFEDER, tetoFEOGA, euro, if_true, if_false, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true] at *
  obtain ⟨⟨h1, h2⟩, h3, h4⟩ := h
  exact ⟨⟨h1, h2⟩, Int.add_le_add h3 h4⟩

example : antecipacoesPermitidas (2700000000 * euro) 0 true = true ∧
    antecipacoesPermitidas (2700000000 * euro) 0 false = false := by decide

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 6 (vigor 1900-01-01). FSE advances backed by SS funds, counted
since 2007: at most 43 200 000 € at each moment. -/
def antecipacaoFSEPermitida (acumuladoDesde2007 : Cents) : Bool := acumuladoDesde2007 ≤ 43200000 * euro

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 10 (vigor 1900-01-01). IFAP public storage: at most 15 000 000 €. -/
def ifapPermitido (montante : Cents) : Bool := montante ≤ 15000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 1 (vigor 1900-01-01). Regularisation deadline (also n.º 7): end of the
2020 budget year. -/
def prazoRegularizacao140 : Date := ⟨2020, 12, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 140 n.º 11 (vigor 1900-01-01). IFAP operations: end of their own year if
under the State Budget, end of 2020 if on account of EU funds. -/
def prazoRegularizacaoIFAP (anoOperacao : Nat) (fundosEuropeus : Bool) : Date :=
  if fundosEuropeus then ⟨2020, 12, 31⟩ else ⟨anoOperacao, 12, 31⟩

/-! ## Art. 141 -/

/-- Kinds of entity relevant to treasury unity. -/
inductive Entidade141
  | servicoIntegrado | servicoFundoAutonomo | igfss | ensinoSuperior | empresaPublicaNaoFinanceira | outra
  deriving DecidableEq, Repr

/-- Source: Lei 71/2018 [corpo] art. 141 n.º 1 (vigor 1900-01-01). Bound to keep all funds at the State treasury
(n.º 1, n.º 4), unless excluded (n.º 3: IGFSS for LEO art. 48 n.º 4 purposes, entities excepted by separate law) or
dispensed under the budget-execution decree-law (n.º 5). -/
def obrigadoUnidadeTesouraria (e : Entidade141) (igfssAbrigoArt48n4 excecionadoLeiAvulsa dispensadoDLEO : Bool) :
    Bool :=
  let abrangido := match e with
    | .servicoIntegrado | .servicoFundoAutonomo | .ensinoSuperior | .empresaPublicaNaoFinanceira => true
    | .igfss => !igfssAbrigoArt48n4
    | .outra => false
  abrangido && !excecionadoLeiAvulsa && !dispensadoDLEO

/-- Source: Lei 71/2018 [corpo] art. 141 n.º 8 a) (vigor 1900-01-01). Additional cativação of up to 5 % of the
goods-and-services appropriation. -/
def cativacaoAdicionalValida (cativacao dotacaoAquisicoes : Cents) : Bool :=
  0 ≤ cativacao && cativacao * 100 ≤ dotacaoAquisicoes * 5

/-- Source: Lei 71/2018 [corpo] art. 141 n.º 8 b) (vigor 1900-01-01). Retention of up to one twelfth of the
appropriation or transfer (personnel expenses excluded from the base). -/
def retencaoValida (retencao baseSemPessoal : Cents) : Bool :=
  0 ≤ retencao && retencao * 12 ≤ baseSemPessoal

/-- Source: Lei 71/2018 [corpo] art. 141 n.º 8 b) (vigor 1900-01-01). (year, month) in which the retention starts:
the second month after the month the DGO verifies the non-compliance. -/
def mesInicioRetencao141 (ano mes : Nat) : Nat × Nat :=
  if mes ≤ 10 then (ano, mes + 2) else (ano + 1, mes - 10)

/-! ## Art. 142 -/

/-- Guarantees granted in the year, by heading (net annual flows where the statute says so). -/
structure Garantias142 where
  n1 : Cents
  /-- n.º 3 EIB guarantees, which count inside the n.º 1 limit (n.º 4) -/
  bei : Cents
  n2a : Cents
  n2b : Cents
  n2c : Cents
  /-- n.º 5: other public-law legal persons -/
  n5 : Cents
  /-- n.º 6: IGFSS for IPSS -/
  n6 : Cents
  /-- n.º 8: Hospital Central da Madeira -/
  n8hospital : Cents
  /-- n.º 8: refinancing of Madeira's debt -/
  n8refin : Cents
  /-- n.º 9: African Development Bank group -/
  n9 : Cents
  /-- n.º 10: SOFID -/
  n10 : Cents

/-- Source: Lei 71/2018 [corpo] art. 142 n.º 1 (vigor 1900-01-01). Main ceiling, 4 000 000 000 €. -/
def limiteN1_2019 : Cents := 4000000000 * euro
/-- Source: Lei 71/2018 [corpo] art. 142 n.º 2 a) (vigor 1900-01-01). Credit insurance etc., 2 000 000 000 €. -/
def limiteN2a_2019 : Cents := 2000000000 * euro
/-- Source: Lei 71/2018 [corpo] art. 142 n.º 2 b) (vigor 1900-01-01). Fundo de Contragarantia Mútuo, 200 000 000 €. -/
def limiteN2b_2019 : Cents := 200000000 * euro
/-- Source: Lei 71/2018 [corpo] art. 142 n.º 2 c) (vigor 1900-01-01). Lei 60-A/2008, 20 000 000 000 €. -/
def limiteN2c_2019 : Cents := 20000000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 142 n.º 4 (vigor 1900-01-01). All ceilings of the article (n.os 1 to 10). -/
def garantiasPermitidas2019 (g : Garantias142) : Bool :=
  g.n1 + g.bei ≤ limiteN1_2019 && g.n2a ≤ limiteN2a_2019 && g.n2b ≤ limiteN2b_2019 &&
  g.n2c ≤ limiteN2c_2019 && g.n5 ≤ 500000000 * euro && g.n6 ≤ 48500000 * euro &&
  g.n8hospital ≤ 128700000 * euro && g.n8refin ≤ 355000000 * euro && g.n9 ≤ 400000000 * euro &&
  g.n10 ≤ 20000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 136 n.º 1 (vigor 1900-01-01). OE 2018 main ceiling, 6 000 000 000 €. -/
def limiteN1_2018 : Cents := 6000000000 * euro
/-- Source: Lei 114/2017 [corpo] art. 136 n.º 2 a) (vigor 1900-01-01). OE 2018 credit insurance, 1 500 000 000 €. -/
def limiteN2a_2018 : Cents := 1500000000 * euro
/-- Source: Lei 114/2017 [corpo] art. 136 n.º 2 b) (vigor 1900-01-01). OE 2018 Fundo de Contragarantia, 200 000 000 €. -/
def limiteN2b_2018 : Cents := 200000000 * euro
/-- Source: Lei 114/2017 [corpo] art. 136 n.º 2 c) (vigor 1900-01-01). OE 2018 Lei 60-A/2008, 20 000 000 000 €. -/
def limiteN2c_2018 : Cents := 20000000000 * euro

/-- Total of n.os 1-2: 27 700 000 000 € in 2018, 26 200 000 000 € in 2019. -/
theorem garantias_total_2018_2019 :
    limiteN1_2018 + limiteN2a_2018 + limiteN2b_2018 + limiteN2c_2018 = 27700000000 * euro ∧
    limiteN1_2019 + limiteN2a_2019 + limiteN2b_2019 + limiteN2c_2019 = 26200000000 * euro := by decide

/-- The n.º 1 + n.º 2 a) limits of the two years are incomparable: 2019 allows more credit insurance, 2018 more
general guarantees. -/
theorem garantias_nao_comparaveis :
    (limiteN2a_2019 > limiteN2a_2018) ∧ (limiteN1_2019 < limiteN1_2018) := by decide

/-! ## Arts. 143 and 144 -/

/-- Source: Lei 71/2018 [corpo] art. 143 n.º 1 (vigor 1900-01-01). Chapter 60 balances of the
headings «Transferências correntes», «Transferências de capital», «Subsídios», «Ativos
financeiros» and «Outras despesas correntes» (the heading is not checked) may pay an expense
payable by 2020-02-14 for an obligation constituted by 2019-12-31 whose amount was then known or
estimable. -/
def despesaElegivel143 (pagamento obrigacao : Date) (quantiaConhecidaOuEstimavel : Bool) : Bool :=
  decide (pagamento ≤ ⟨2020, 2, 14⟩) && decide (obrigacao ≤ ⟨2019, 12, 31⟩) && quantiaConhecidaOuEstimavel

/-- Source: Lei 71/2018 [corpo] art. 143 n.º 2 (vigor 1900-01-01). Special account closed by 2020-02-21. -/
def fechoConta143 : Date := ⟨2020, 2, 21⟩

/-- Source: Lei 71/2018 [corpo] art. 144 n.º 1 (vigor 1900-01-01). Same rule for chapter 70
balances, of the heading «Transferências correntes» only (the heading is not checked). -/
def despesaElegivel144 (pagamento obrigacao : Date) (quantiaConhecidaOuEstimavel : Bool) : Bool :=
  decide (pagamento ≤ ⟨2020, 2, 14⟩) && decide (obrigacao ≤ ⟨2019, 12, 31⟩) && quantiaConhecidaOuEstimavel

/-- Source: Lei 71/2018 [corpo] art. 144 n.º 2 (vigor 1900-01-01). Special account closed by 2020-02-21. -/
def fechoConta144 : Date := ⟨2020, 2, 21⟩

/-- The account closes exactly seven days after the last payment date. -/
theorem fecho_sete_dias : Date.addDays ⟨2020, 2, 14⟩ 7 = fechoConta143 ∧ fechoConta143 = fechoConta144 := by decide

/-! ## Arts. 147, 148, 149, 153 -/

/-- Source: Lei 71/2018 [corpo] art. 147 n.º 1 (vigor 1900-01-01). Increase of net global direct debt: at most
10 000 000 000 €. -/
def limiteEndividamento2019 : Cents := 10000000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 141 n.º 1 (vigor 1900-01-01). OE 2018 limit: 10 200 000 000 €. -/
def limiteEndividamento2018 : Cents := 10200000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 153 n.º 4 (vigor 1900-01-01). Add-on of 1 000 000 000 € for the n.º 3
(secondary-market / derivatives) operations. -/
def acrescimo153 : Cents := 1000000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 148 n.º 1 (vigor 1900-01-01). IHRU borrowing: at most 50 000 000 €. -/
def limiteIHRU : Cents := 50000000 * euro

/-- Within the limits: general increase (which includes IHRU borrowing, itself capped) up to
10 000 000 000 € plus the lawful anticipation; art. 153 n.º 3 needs up to the separate add-on.
Source: Lei 71/2018 [corpo] art. 147 n.º 1 e 4 (vigor 1900-01-01); Lei 71/2018 [corpo] art. 148
n.º 1 e 2 (vigor 1900-01-01); Lei 71/2018 [corpo] art. 153 n.º 4 (vigor 1900-01-01). -/
def endividamentoDentroLimites (geralSemIHRU ihru gestao153 antecipacao : Cents) : Bool :=
  0 ≤ ihru && ihru ≤ limiteIHRU && geralSemIHRU + ihru ≤ limiteEndividamento2019 + antecipacao &&
  gestao153 ≤ acrescimo153

/-- Source: Lei 71/2018 [corpo] art. 148 n.º 3 (vigor 1900-01-01). Maximum capital-use period of IHRU loans: 5 years. -/
def prazoUtilizacaoIHRUAnos : Nat := 5

/-- Source: Lei 71/2018 [corpo] art. 149 n.º 1 (vigor 1900-01-01). Ceiling on net issuance proceeds: the art. 147
and 153 limits plus amortisations of the year (minus FRDP amortisations from privatisation receipts, n.º 2) plus
other debt-reducing operations. -/
def tetoEmissao149 (antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) : Cents :=
  limiteEndividamento2019 + antecipacao + acrescimo153 + (amortizacoes - amortizacoesFRDP) + outrasReducoes

/-- Source: Lei 71/2018 [corpo] art. 149 n.º 3 (vigor 1900-01-01). Issuance is lawful if within the ceiling and of a
term not above 50 years. -/
def emissaoPermitida (produtoLiquido antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents)
    (prazoAnos : Nat) : Bool :=
  produtoLiquido ≤ tetoEmissao149 antecipacao amortizacoes amortizacoesFRDP outrasReducoes && prazoAnos ≤ 50

/-- FRDP privatisation amortisations reduce the issuance room one-for-one. -/
theorem frdp_reduz (a am f o : Cents) : tetoEmissao149 a am f o = tetoEmissao149 a am 0 o - f := by
  unfold Cents at *
  simp only [tetoEmissao149]; omega

/-- OE 2019 lowers the net borrowing ceiling by 200 000 000 €. -/
theorem endividamento_desce : limiteEndividamento2018 - limiteEndividamento2019 = 200000000 * euro := by decide

/-! ## Arts. 150, 151 -/

/-- Source: Lei 71/2018 [corpo] art. 150 n.º 1 (vigor 1900-01-01). Uncovered FX exposure at most 15 % of total
direct public debt (same 15 % as Lei 114/2017 art. 144 n.º 1). -/
def exposicaoCambialPermitida (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  exposicaoNaoCoberta * 100 ≤ dividaDireta * 15

/-- Source: Lei 71/2018 [corpo] art. 151 (vigor 1900-01-01). Outstanding floating debt at most 25 000 000 000 €. -/
def limiteFlutuante2019 : Cents := 25000000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 145 (vigor 1900-01-01). OE 2018 floating-debt ceiling: 20 000 000 000 €. -/
def limiteFlutuante2018 : Cents := 20000000000 * euro

/-- Source: Lei 71/2018 [corpo] art. 151 (vigor 1900-01-01). Floating debt within the ceiling. -/
def flutuantePermitida (emissoesVivas : Cents) : Bool := emissoesVivas ≤ limiteFlutuante2019

/-- Floating debt ceiling rises by 5 000 000 000 € (+25 %) while the net borrowing ceiling falls. -/
theorem flutuante_sobe : limiteFlutuante2019 - limiteFlutuante2018 = 5000000000 * euro ∧
    limiteFlutuante2019 * 100 = limiteFlutuante2018 * 125 := by decide

/-! ## Art. 161 -/

/-- Source: Lei 71/2018 [corpo] art. 161 (vigor 1900-01-01). IAPMEI balances carried to 2019 applied to SIRCCP up
to 65 000 000 €. -/
def aplicacaoSIRCCPPermitida (valor : Cents) : Bool := 0 ≤ valor && valor ≤ 65000000 * euro

/-! ## Art. 163 -/

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 1 a) (vigor 1900-01-01). 2019 deadline for the works of DL 124/2006
art. 15 n.os 2, 10, 13. -/
def prazoTrabalhosN2_10_13 : Date := ⟨2019, 3, 15⟩

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 1 b) (vigor 1900-01-01). 2019 deadline for the works of DL 124/2006
art. 15 n.º 1 (also the n.º 3 deadline for municipalities). -/
def prazoTrabalhosN1 : Date := ⟨2019, 5, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 7 (vigor 1900-01-01). PMDFCI approved or updated by 2019-03-31. -/
def prazoPMDFCI : Date := passaFim ⟨2019, 3, 31⟩

/-- 31 March 2019 is a Sunday. -/
example : prazoPMDFCI = ⟨2019, 4, 1⟩ := by decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 2 (vigor 1900-01-01). Coima frame of DL 124/2006 art. 38 (parameter),
doubled for infractions during 2019. -/
def coimaFrame163 (minimo maximo : Cents) (infracao : Date) : Cents × Cents :=
  if infracao.y = 2019 then (2 * minimo, 2 * maximo) else (minimo, maximo)

/-- The doubling is a cliff: one day apart, the frame halves. -/
theorem coima_cliff (mn mx : Cents) :
    coimaFrame163 mn mx ⟨2019, 12, 31⟩ = (2 * mn, 2 * mx) ∧ coimaFrame163 mn mx ⟨2020, 1, 1⟩ = (mn, mx) := by
  simp [coimaFrame163]

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 3 (vigor 1900-01-01). The municipality may post the notice on site
once five working days passed after the communication without a reply given in them. -/
def podeAfixarAviso (comunicacao hoje : Date) (resposta : Option Date) : Bool :=
  emFalta (fimDiasUteis comunicacao 5) hoje resposta

/-- Communication of Thursday, 2 May 2019: the five days end on Thursday, the 9th. A reply on the
14th does not prevent the notice, and one on the 9th does. -/
example : [⟨2019, 5, 9⟩, ⟨2019, 5, 10⟩].map (podeAfixarAviso ⟨2019, 5, 2⟩ · none) = [false, true] ∧
    [some ⟨2019, 5, 9⟩, some ⟨2019, 5, 14⟩].map
      (podeAfixarAviso ⟨2019, 5, 2⟩ ⟨2019, 5, 15⟩) = [false, true] := by
  decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 8 (vigor 1900-01-01). Retention, in the following month, of 20 % of
the FEF current-transfer twelfth, ×100 (hundredths of a cent). -/
def retencaoFEFx100 (duodecimo : Cents) (incumprimento : Bool) : Int :=
  if incumprimento then duodecimo * 20 else 0

/-- Source: Lei 71/2018 [corpo] art. 163 n.º 13 (vigor 1900-01-01). Credit line for municipalities: 50 000 000 €. -/
def linhaCredito163 : Cents := 50000000 * euro

/-! ## Art. 167 -/

/-- Source: Lei 71/2018 [corpo] art. 167 n.º 2 (vigor 1900-01-01). 2019 reference budget (Lei 94/2015 art. 4
n.º 2): 27 011 350 €. -/
def orcamentoReferencia2019 : Cents := 27011350 * euro

/-- Source: Lei 71/2018 [corpo] art. 167 n.º 3 (vigor 1900-01-01). Maximum positive variation: 2,07 %. -/
def variacaoMaxima : Rate := 2070

/-- Source: Lei 71/2018 [corpo] art. 167 n.º 3 (vigor 1900-01-01). 2019 funding of an AHB, in units of 10⁻⁵ cent:
the art. 4 result clamped to [2018 amount, 2018 amount × (100 % + 2,07 %)]. -/
def financiamentoAHB2019 (resultadoArt4 montante2018 : Cents) : Int :=
  let lo := montante2018 * 100000
  let hi := montante2018 * (100000 + variacaoMaxima)
  max lo (min hi (resultadoArt4 * 100000))

/-- Bounds: never below 2018, never above +2,07 % (for a non-negative 2018 amount). -/
theorem ahb_limites (r m : Cents) (hm : 0 ≤ m) :
    m * 100000 ≤ financiamentoAHB2019 r m ∧ financiamentoAHB2019 r m ≤ m * 102070 := by
  unfold Cents at *
  simp only [financiamentoAHB2019, variacaoMaxima, Rate]
  constructor <;> omega

/-- Monotone in the art. 4 result. -/
theorem ahb_monotono (r r' m : Cents) (h : r ≤ r') : financiamentoAHB2019 r m ≤ financiamentoAHB2019 r' m := by
  unfold Cents at *
  simp only [financiamentoAHB2019, variacaoMaxima, Rate]
  omega

/-! ## Art. 170 -/

/-- Source: Lei 71/2018 [corpo] art. 351 (vigor 1900-01-01). The law enters into force on 2019-01-01. -/
def entradaEmVigor : Date := ⟨2019, 1, 1⟩

/-- Source: Lei 71/2018 [corpo] art. 170 n.º 3 (vigor 1900-01-01). Regulation due 60 days after entry into force. -/
def prazoRegulamentacao170 : Date := fimDoPrazo entradaEmVigor 60

/-- Source: Lei 71/2018 [corpo] art. 170 n.º 2 (vigor 1900-01-01). ICNF report published by the end of 2019. -/
def prazoRelatorio170 : Date := ⟨2019, 12, 31⟩

example : prazoRegulamentacao170 = ⟨2019, 3, 2⟩ := by decide +kernel

end Law.Acts.Lei_71_2018.P033
