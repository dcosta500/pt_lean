import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 039: arts. 79 to 128

## Articles formalized
art. 79 (advances of European funds: caps at each moment per fund group, compensation among a) to d), the 801 000 000 €
sub-cap for beneficiary debts, regularisation by the end of 2026, IFAP public storage up to 15 000 000 €),
80 (State guarantee ceilings 4 500 000 000 € + 2 600 000 000 € + 250 000 000 €, other public bodies 2 000 000 000 €,
IGFSS 48 500 000 €, regions 10 % of their 2023 debt, BAD 400 000 000 €, SOFID 15 000 000 €),
82 (net direct borrowing up to 20 000 000 000 € plus anticipated financing), 83 (IHRU 1 468 000 000 € inside the
art. 82 ceiling; five-year drawdown), 84 (gross issuance ceiling; FRDP amortisations excluded; 50-year term),
85 (foreign-currency exposure at most 15 % of direct debt), 86 (floating debt 25 000 000 000 €), 88 (extra
1 000 000 000 € for the n.º 3 operations), 98 (ISP / CO2-addition fractions for electricity, cogeneration and town gas,
ARCE installations, CELE and renewable carve-outs; 50/50 revenue split), 102 (FEFSS consignation of 2 p.p. of IRC up
to 472 754 575 €, net of the 2024 advance), 103 (16 403 270 € of VAT to regional tourism), 104 (tobacco revenue above
1 466 000 000 € to the SNS; 3 % collection retention), 106 (ISP consignations 10 000 000 € cap, 30 000 000 € a year,
3 % retention), 114 (inventory-valuation waiver, SAF-T from 2026 periods, PDF invoices until 2025-12-31), 116 (PEPP
reinvestment period start, IRS Jovem year index, new IRC rates from 2025 periods, art. 88 n.º 14 IRC waiver in 2025,
ICE deduction +50 % capped), 120 (municipal and parish shares, 6,8 % and 5 % minimum growth, surplus split 80/20 and
70/30), 121 (557 989 134 € variable IRS share, duodécimos by the 15th), 123 (41 020 363 € for parish presidents, net
of the compensation; option by the end of the first semester), 124 (Lisbon parishes 85 088 086 €, sequential
deduction FEF → IRS → IVA → derrama → IMI; extra 11 505 219 € outside it), 125 (intermunicipal transfers by
duodécimos by the 15th), 126 (decentralisation loans: 20-year term, present-value test and its exception),
128 (available funds: 85 % ceiling for entities in arrears; exclusion from the LCPA regime and when it takes effect).

Triaged (`results/triage/Lei_45_A_2024_039.jsonl`): arts. 115 and 118 (superseded: the text limits each to 2025).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent; percentages are cross-multiplied, never rounded.
* Ministerial authorisations, analyses, "imprescindíveis", reporting duties and the content of other acts' rules
  (Lei 73/2013 art. 51, EBF art. 43.º-D n.º 4 limit, IRC art. 88 n.º 14, ISP/CO2 base rates) are inputs.
* Art. 79 n.º 3: with authorisation, the a) to d) caps are pooled (only their sum binds); e) is never pooled.
  N.º 4: the stock tested includes advances not regularised up to 2024; the beneficiary-debt advances count inside a).
* Art. 80: n.os 9 and 10 are modelled as separate ceilings; unlike n.os 2, 3 and 8 they do not say whether they add
  to n.º 1 or count inside it (the 2024 text of n.º 9, read from the DB, sent BAD guarantees to the Lei 12/2022
  ceiling; the 2025 text drops that clause).
* Art. 98: "não é aplicável" (n.º 5) is a CO2 fraction of 0; n.º 6 leaves the article silent (`none`).
  In n.º 1 the location "no continente" is read as applying to all three uses (n.º 2 covers the regions).
* Art. 102: the 2 p.p. share is computed on the taxable base subject to the art. 87 n.os 1 and 2 IRC rates (input).
  Two readings of where the 2024 advance is deducted (after or before the cap) are both defined and compared.
* Art. 116 n.º 1: "entre … e …" is read inclusively.
* Art. 128 n.º 2: the extraordinary receipts are deducted from the average before applying 85 %.
* Arts. 121 n.º 2 and 125: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
  The other fixed dates of the module are still nominal.

## Year-on-year comparison with Lei 82/2023 (OE 2024), read from the DB in this session
* Guarantees n.º 1: 3 500 000 000 € → 4 500 000 000 € (`garantiaGeral_subiu_mil_milhoes`); regions: 7 % of 2022 debt →
  10 % of 2023 debt (`garantiaRegiao_monotona`); n.os 2, 3, 4, 6, 10 unchanged.
* Net borrowing ceiling: 12 000 000 000 € → 20 000 000 000 € (`endividamento_subiu`); floating debt unchanged at
  25 000 000 000 € (`flutuante_igual_2024`).
* Art. 79 caps a) to e) and IFAP 15 000 000 € are unchanged (`tetos79_iguais_2024`); every deadline moves one year,
  2025 → 2026 (`prazo79_mais_um_ano`).

## Notes (not findings)
* Art. 114 n.º 1: alínea a) covers every period starting on or after 2024-01-01, so alínea b) (periods from
  2025-01-01, taxpayers without permanent inventory) adds nothing (`alinea114b_redundante`).
* Art. 120 n.º 11 cites "Lei n.º 73/2023, de 3 de setembro"; the DB's Lei 73/2023 is dated 2023-12-12, so the date
  identifies Lei 73/2013 (cited everywhere else in the article). Drafting slip; no rule changes.
* Art. 79 n.º 1 says "sem prejuízo do disposto nos n.os 4 e 5 … consoante o que ocorra primeiro"; n.º 4 sets no
  deadline. Only n.º 5 (immediate regularisation on reimbursement) can occur first; modelled that way.
* Art. 98 n.os 7 and 9 both consign the n.º 4 revenue to the Fundo Ambiental (n.º 7 with a 50/50 split, continent
  only); n.º 9 is read as covering the n.º 4 revenue not covered by n.º 7.
* Art. 98 n.os 1 and 4 overlap on fuel oil NC 2710 19 62 / 66; both give a 100 % CO2 fraction (`n1_n4_concordam`).
* Art. 104 n.º 5 "3 % do produto do imposto" does not say which of the two taxes; the retention is on an input base.
* Art. 121: the monthly duodécimo is a whole number of cents (`duodecimo121_inteiro`).
* Art. 126 n.º 2: the exception applies when b) fails (new PV ≥ old PV), so the "reduction" is ≤ 0; the exception
  is reachable only when the municipality's debt service falls by more than that (`excecao126_exige_servico_desce`).
* Art. 116 n.º 5: once the base reaches the EBF limit the 50 % uplift gives nothing (`majoracao_inutil_no_limite`).

## Findings
* Art. 98 n.os 3 and 4 (`conflito_n3_n4`): depends on the reading. They overlap on NC 2711 12 11
  (inside NC 2711): in 2025, n.º 3 taxes the products used by an electricity producer (main
  activity, mainland) «com uma taxa correspondente a 50 % da taxa do adicionamento», and n.º 4 those
  used in installations under an ARCE «com uma taxa correspondente a 100 %». An ARCE can cover such
  an installation (DL 71/2008 art. 2 n.º 1, read from the DB, excludes only cogeneration legally
  autonomous from its consumers).
  - Both paragraphs apply to that installation: it gets two CO2 fractions, and the article gives no
    priority.
  - One of them is the special rule and displaces the other: n.º 4 by the installation, or n.º 3 by
    the activity and the year. Only one fraction applies. No defect. No theorem encodes this
    reading.

## Left out
Art. 79 n.os 6 to 8; art. 80 n.os 5, 7 (procedure and reporting); art. 82 n.os 2, 3 (definition of the aggregate,
kept as one input); art. 88 n.os 1 to 3 (authorisations without a decidable condition); art. 98 n.os 8, 10;
art. 103 n.º 3, art. 120 n.os 2 to 4, 6, 12 (distribution under Lei 73/2013 and the maps, not in the text);
art. 114 n.º 4; art. 126 n.os 5, 6 (non-impediments); art. 128 n.os 1, 3, 4, 8.
-/

namespace Law.Acts.Lei_45_A_2024.P039

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-! ## Art. 79 — advances of European funds -/

/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2 (vigor 1900-01-01). Caps at each moment on non-reimbursable
advances: a) FEDER/FSE/FC/FEAC/NGEU 3 000 000 000 €. -/
def tetoA79 : Cents := 3000000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2 b) (vigor 1900-01-01). FEADER/FEAGA/FEAMP/FEAMPA/cooperation
cap: 1 350 000 000 €. -/
def tetoB79 : Cents := 1350000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2 c) (vigor 1900-01-01). FSI and border-management cap: 35 000 000 €. -/
def tetoC79 : Cents := 35000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2 d) (vigor 1900-01-01). FAMI 2030 cap: 15 000 000 €. -/
def tetoD79 : Cents := 15000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2 e) (vigor 1900-01-01). Portugal 2020 incentive systems, reimbursable
component: 300 000 000 €. -/
def tetoE79 : Cents := 300000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 4 (vigor 1900-01-01). Sub-cap, inside a), for advancing beneficiary
debts under viable recovery: 801 000 000 €. -/
def tetoDividas79 : Cents := 801000000 * euro

/-- Outstanding advances at a given moment (n.º 4: including those not regularised up to 2024). -/
structure Antecipacoes79 where
  a : Cents
  b : Cents
  c : Cents
  d : Cents
  e : Cents
  /-- part of `a` advancing beneficiary debts (n.º 4) -/
  dividasBenef : Cents
  /-- the e) advances concern applications approved under the CIC deliberations -/
  eCandidaturasCIC : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). The advances respect the caps:
each of a) to d) within its cap, or, with the compensation authorisation of n.º 3, their sum within the sum of the
caps; e) within its cap and only for CIC-approved applications; beneficiary debts within 801 000 000 € and inside a). -/
def dentroLimites79 (x : Antecipacoes79) (compensacao : Bool) : Bool :=
  decide (x.e ≤ tetoE79) && (x.e == 0 || x.eCandidaturasCIC) &&
  decide (0 ≤ x.dividasBenef ∧ x.dividasBenef ≤ tetoDividas79 ∧ x.dividasBenef ≤ x.a) &&
  (if compensacao then decide (x.a + x.b + x.c + x.d ≤ tetoA79 + tetoB79 + tetoC79 + tetoD79)
   else decide (x.a ≤ tetoA79 ∧ x.b ≤ tetoB79 ∧ x.c ≤ tetoC79 ∧ x.d ≤ tetoD79))

/-- Compensation only widens what is allowed. -/
theorem compensacao_alarga (x : Antecipacoes79) (h : dentroLimites79 x false = true) :
    dentroLimites79 x true = true := by
  unfold dentroLimites79 at *
  simp only [Bool.and_eq_true, decide_eq_true_eq, if_false, if_true, Bool.false_eq_true] at *
  refine ⟨h.1, ?_⟩
  unfold Cents at *
  omega

/-- With compensation, one fund group (say a) can use up to the pooled 4 400 000 000 € if the others use nothing. -/
theorem compensacao_pool (x : Antecipacoes79) (hb : x.b = 0) (hc : x.c = 0) (hd : x.d = 0)
    (ha : x.a = 4400000000 * euro) (he : x.e = 0) (hdb : x.dividasBenef = 0) :
    dentroLimites79 x true = true ∧ dentroLimites79 x false = false := by
  unfold dentroLimites79 tetoA79 tetoB79 tetoC79 tetoD79 tetoE79 tetoDividas79 euro
  simp [ha, hb, hc, hd, he, hdb, euro]

/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 1, n.º 5 (vigor 1900-01-01). Deadline for regularising the Treasury
operations: on EU reimbursement (or recovery), if that comes first, and at the latest at the end of the 2026
budget year. -/
def prazoRegularizacao79 (reembolsoUE : Option Date) : Date :=
  match reembolsoUE with
  | some r => if r ≤ (⟨2026, 12, 31⟩ : Date) then r else ⟨2026, 12, 31⟩
  | none => ⟨2026, 12, 31⟩

/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 9 (vigor 1900-01-01). IFAP may use Treasury operations for public
storage purchases up to 15 000 000 €. -/
def tetoIFAP79 : Cents := 15000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 79 n.º 10 (vigor 1900-01-01). IFAP operations are regularised by the end of
their economic year if advanced under this law, or by the end of 2026 if chargeable to European funds. -/
def prazoIFAP79 (anoEconomico : Nat) (porContaFundosEuropeus : Bool) : Date :=
  if porContaFundosEuropeus then ⟨2026, 12, 31⟩ else ⟨anoEconomico, 12, 31⟩

/-- Source: Lei 82/2023 [decreto] art. 104 n.º 2 (vigor 1900-01-01). 2024 caps a) to e): 3 000 000 000, 1 350 000 000,
35 000 000, 15 000 000 and 300 000 000 €. -/
def tetos79_2024 : List Cents :=
  [3000000000 * euro, 1350000000 * euro, 35000000 * euro, 15000000 * euro, 300000000 * euro]

/-- Source: Lei 82/2023 [decreto] art. 104 n.º 1, n.º 9 (vigor 1900-01-01). 2024 regularisation deadline: end of the
2025 budget year (also for IFAP operations chargeable to European funds). -/
def prazo79_2024 : Date := ⟨2025, 12, 31⟩

/-- The caps are unchanged from 2024. -/
theorem tetos79_iguais_2024 : [tetoA79, tetoB79, tetoC79, tetoD79, tetoE79] = tetos79_2024 := rfl

/-- The outer deadline moves exactly one year. -/
theorem prazo79_mais_um_ano : prazoRegularizacao79 none = ⟨prazo79_2024.y + 1, 12, 31⟩ ∧
    prazoIFAP79 2025 true = prazoRegularizacao79 none := ⟨rfl, rfl⟩

/-! ## Art. 80 — guarantees -/

/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 1 (vigor 1900-01-01). State guarantees, net annual flows:
4 500 000 000 €. -/
def garantiaGeral80 : Cents := 4500000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 2 (vigor 1900-01-01). Export / internationalisation guarantees, in
addition to n.º 1: 2 600 000 000 €. -/
def garantiaExport80 : Cents := 2600000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Fundo de Contragarantia Mútuo, in addition to
n.º 1: 250 000 000 €. -/
def garantiaFCGM80 : Cents := 250000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 4 (vigor 1900-01-01). Other public legal persons, net annual flows:
2 000 000 000 €. -/
def garantiaOutras80 : Cents := 2000000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 6 (vigor 1900-01-01). IGFSS guarantees for social-economy entities:
48 500 000 €. -/
def garantiaIGFSS80 : Cents := 48500000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 9 (vigor 1900-01-01). African Development Bank guarantees:
400 000 000 €. -/
def garantiaBAD80 : Cents := 400000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 10 (vigor 1900-01-01). SOFID guarantees: 15 000 000 €. -/
def garantiaSOFID80 : Cents := 15000000 * euro

/-- Guarantees granted in the year, per heading. -/
structure Garantias80 where
  geral : Cents
  exportacao : Cents
  fcgm : Cents
  outras : Cents
  igfss : Cents
  bad : Cents
  sofid : Cents

/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 1, n.º 2, n.º 3, n.º 4, n.º 6, n.º 9, n.º 10 (vigor 1900-01-01). Every
heading is within its own ceiling (n.os 2 and 3 in addition to n.º 1); FCGM guarantees need the finance minister's
authorisation and a prior risk analysis (n.º 5); IGFSS guarantees need manifest national-economy interest (n.º 6). -/
def garantiasValidas80 (g : Garantias80) (autorizacaoFCGM analiseRisco interesseNacional : Bool) : Bool :=
  decide (g.geral ≤ garantiaGeral80 ∧ g.exportacao ≤ garantiaExport80 ∧ g.fcgm ≤ garantiaFCGM80 ∧
    g.outras ≤ garantiaOutras80 ∧ g.igfss ≤ garantiaIGFSS80 ∧ g.bad ≤ garantiaBAD80 ∧ g.sofid ≤ garantiaSOFID80) &&
  (g.fcgm == 0 || (autorizacaoFCGM && analiseRisco)) && (g.igfss == 0 || interesseNacional)

/-- Source: Lei 45-A/2024 [decreto] art. 80 n.º 8 (vigor 1900-01-01). Guarantee to an autonomous region's refinancing,
in addition to n.º 1: at most 10 % of that region's total 2023 debt (cross-multiplied). -/
def garantiaRegiao80 (garantia divida2023 : Cents) : Bool :=
  decide (0 ≤ garantia ∧ 100 * garantia ≤ 10 * divida2023)

/-- State guarantees under n.os 1 to 3 together never exceed 7 350 000 000 €. -/
theorem garantias_estado_total (g : Garantias80) (a r i : Bool) (h : garantiasValidas80 g a r i = true) :
    g.geral + g.exportacao + g.fcgm ≤ 7350000000 * euro := by
  unfold garantiasValidas80 garantiaGeral80 garantiaExport80 garantiaFCGM80 garantiaOutras80 garantiaIGFSS80
    garantiaBAD80 garantiaSOFID80 euro at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [euro]
  try unfold Cents at *
  omega

/-- Source: Lei 82/2023 [decreto] art. 106 n.º 1 (vigor 1900-01-01). 2024 ceiling on State guarantees: 3 500 000 000 €. -/
def garantiaGeral80_2024 : Cents := 3500000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 106 n.º 8 (vigor 1900-01-01). 2024 regional guarantee: at most 7 % of the
region's total 2022 debt. -/
def garantiaRegiao80_2024 (garantia divida2022 : Cents) : Bool :=
  decide (0 ≤ garantia ∧ 100 * garantia ≤ 7 * divida2022)

/-- The general ceiling rose by exactly 1 000 000 000 €. -/
theorem garantiaGeral_subiu_mil_milhoes : garantiaGeral80 - garantiaGeral80_2024 = 1000000000 * euro := by decide

/-- On the same debt base, any guarantee allowed by the 2024 rule is allowed by the 2025 one. -/
theorem garantiaRegiao_monotona (g d : Cents) (h : garantiaRegiao80_2024 g d = true) :
    garantiaRegiao80 g d = true := by
  unfold garantiaRegiao80_2024 garantiaRegiao80 at *
  simp only [decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-! ## Arts. 82, 83, 84, 85, 86, 88 — borrowing -/

/-- Source: Lei 45-A/2024 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Ceiling on the increase of net direct global
borrowing: 20 000 000 000 €. -/
def limite82 : Cents := 20000000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 88 n.º 4 (vigor 1900-01-01). Net borrowing for the n.º 3 operations
(secondary-market liquidity, derivatives): 1 000 000 000 €, on top of art. 82 n.º 1. -/
def limite88 : Cents := 1000000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 83 n.º 1 (vigor 1900-01-01). IHRU State-guaranteed loans for 2025 to 2030:
1 468 000 000 €. -/
def limiteIHRU83 : Cents := 1468000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 83 n.º 3 (vigor 1900-01-01). Maximum drawdown period of the IHRU loans: five
years. -/
def prazoUtilizacaoIHRU83 : Nat := 5

/-- Source: Lei 45-A/2024 [decreto] art. 82 n.º 1, n.º 4; art. 83 n.º 1, n.º 2; art. 88 n.º 4 (vigor 1900-01-01).
Borrowing is authorised when IHRU borrowing stays within its ceiling, IHRU plus other net borrowing within the
art. 82 ceiling plus anticipated financing (`antecipacao`, admitted by law), and the art. 88 n.º 3 operations within
their own 1 000 000 000 €. -/
def endividamentoAutorizado (outro ihru op88 antecipacao : Cents) : Bool :=
  decide (0 ≤ ihru ∧ ihru ≤ limiteIHRU83 ∧ outro + ihru ≤ limite82 + antecipacao ∧ op88 ≤ limite88)

/-- Full use of the IHRU line leaves at most 18 532 000 000 € (plus anticipation) for the rest. -/
theorem ihru_consome_limite (o o88 a : Cents) (h : endividamentoAutorizado o limiteIHRU83 o88 a = true) :
    o ≤ 18532000000 * euro + a := by
  unfold endividamentoAutorizado limiteIHRU83 limite82 limite88 euro at *
  simp only [decide_eq_true_eq] at h
  try unfold Cents at *
  omega

/-- Source: Lei 45-A/2024 [decreto] art. 84 n.º 1, n.º 2 (vigor 1900-01-01). Ceiling on the net issuance proceeds:
the art. 82 and 88 ceilings (with anticipation), plus amortisations of the year other than those made by the FRDP,
plus other debt-reducing operations at market cost. -/
def tetoEmissao84 (antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) : Cents :=
  limite82 + antecipacao + limite88 + (amortizacoes - amortizacoesFRDP) + outrasReducoes

/-- Source: Lei 45-A/2024 [decreto] art. 84 n.º 1, n.º 3 (vigor 1900-01-01). An issuance is authorised when its net
proceeds fit the ceiling and its term is at most 50 years. -/
def emissaoAutorizada84 (produto : Cents) (prazoAnos : Nat)
    (antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) : Bool :=
  decide (produto ≤ tetoEmissao84 antecipacao amortizacoes amortizacoesFRDP outrasReducoes) && decide (prazoAnos ≤ 50)

/-- Amortisations by the FRDP do not open issuance room. -/
theorem frdp_nao_conta (a x o : Cents) : tetoEmissao84 a x x o = limite82 + a + limite88 + o := by
  unfold tetoEmissao84; unfold Cents at *; omega

/-- Source: Lei 45-A/2024 [decreto] art. 85 n.º 1, n.º 2 (vigor 1900-01-01). Uncovered foreign-currency exposure is at
most 15 % of total direct State debt, at every moment. -/
def exposicaoCambialOk (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (100 * exposicaoNaoCoberta ≤ 15 * dividaDireta)

/-- Source: Lei 45-A/2024 [decreto] art. 86 (vigor 1900-01-01). Floating debt: live issues at every moment at most
25 000 000 000 €. -/
def limite86 : Cents := 25000000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 86 (vigor 1900-01-01). The stock of live floating-debt issues is within the
ceiling. -/
def flutuanteOk (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ limite86)

/-- Source: Lei 82/2023 [decreto] art. 111 n.º 1 (vigor 1900-01-01). 2024 net borrowing ceiling: 12 000 000 000 €. -/
def limite82_2024 : Cents := 12000000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 115 (vigor 1900-01-01). 2024 floating-debt ceiling: 25 000 000 000 €. -/
def limite86_2024 : Cents := 25000000000 * euro

/-- The borrowing ceiling rose by 8 000 000 000 € (two thirds). -/
theorem endividamento_subiu : limite82 - limite82_2024 = 8000000000 * euro ∧ 3 * limite82 = 5 * limite82_2024 := by
  decide

/-- The floating-debt ceiling is unchanged. -/
theorem flutuante_igual_2024 : limite86 = limite86_2024 := rfl

/-! ## Art. 98 — ISP and CO2 addition for energy products -/

/-- Facts about a use of an energy product relevant to art. 98. -/
structure Uso98 where
  /-- NC 2710 19 62 to 67, 2710 20 32, 2710 20 38 (n.º 1) -/
  ncN1 : Bool
  /-- the NC codes listed in n.º 2 -/
  ncN2 : Bool
  /-- NC 2711 (n.º 3) -/
  nc2711 : Bool
  /-- NC 2701, 2702, 2704, 2713, 2711 12 11, or fuel oil ≤ 0,5 % S NC 2710 19 62 / 66 (n.º 4) -/
  ncN4 : Bool
  /-- used to produce electricity, electricity and heat (cogeneration) or town gas -/
  producaoEletricidade : Bool
  regiaoAutonoma : Bool
  /-- the entity carries on that activity as its main activity -/
  atividadePrincipal : Bool
  /-- installation under an energy-consumption rationalisation agreement (ARCE) -/
  acordoRacionalizacao : Bool
  /-- installation under the EU ETS (CELE), including the optional exclusion -/
  cele : Bool
  /-- biofuel, biomethane, green hydrogen or other renewable gas benefiting from the exemption -/
  renovavelIsento : Bool
  ano : Nat

/-- Result: fraction of the ISP rate and of the CO2-addition rate (milli-percent), `none` when art. 98 is silent. -/
structure Taxas98 where
  isp : Option Rate
  co2 : Option Rate
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 1 (vigor 1900-01-01). Mainland electricity/cogeneration/town gas with
the n.º 1 codes: 100 % ISP and 100 % CO2 addition. -/
def aplicaN1 (u : Uso98) : Bool := u.ncN1 && u.producaoEletricidade && !u.regiaoAutonoma

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Same uses in the Azores and Madeira, by
main-activity entities, with the n.º 2 codes: 100 % ISP and 100 % CO2 addition. -/
def aplicaN2 (u : Uso98) : Bool := u.ncN2 && u.producaoEletricidade && u.regiaoAutonoma && u.atividadePrincipal

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 3 (vigor 1900-01-01). In 2025, NC 2711 for the same uses by
main-activity entities outside the regions: 50 % ISP and 50 % CO2 addition. -/
def aplicaN3 (u : Uso98) : Bool :=
  u.ano == 2025 && u.nc2711 && u.producaoEletricidade && u.atividadePrincipal && !u.regiaoAutonoma

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 4 (vigor 1900-01-01). ARCE installations with the n.º 4 products:
100 % CO2 addition. -/
def aplicaN4 (u : Uso98) : Bool := u.ncN4 && u.acordoRacionalizacao

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 5 (vigor 1900-01-01). CO2 fraction after the CELE carve-out. -/
def co2Cele (u : Uso98) (r : Rate) : Rate := if u.cele then 0 else r

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Rate fractions
imposed by each paragraph that applies (a list: more than one may apply). Exempt renewables: none (n.º 6). -/
def regras98 (u : Uso98) : List Taxas98 :=
  if u.renovavelIsento then [] else
    (if aplicaN1 u then [⟨some cem, some (co2Cele u cem)⟩] else []) ++
    (if aplicaN2 u then [⟨some cem, some (co2Cele u cem)⟩] else []) ++
    (if aplicaN3 u then [⟨some 50000, some (co2Cele u 50000)⟩] else []) ++
    (if aplicaN4 u then [⟨none, some (co2Cele u cem)⟩] else [])

/-- The CO2 fractions imposed on a use. -/
def co2Fracoes (u : Uso98) : List Rate := (regras98 u).filterMap Taxas98.co2

/-- Fuel oil under n.os 1 and 4 at once: both paragraphs agree (100 % CO2). -/
theorem n1_n4_concordam (u : Uso98) (h1 : aplicaN1 u = true) (h4 : aplicaN4 u = true)
    (h2 : aplicaN2 u = false) (h3 : aplicaN3 u = false) (hr : u.renovavelIsento = false) (hc : u.cele = false) :
    co2Fracoes u = [cem, cem] := by
  simp [co2Fracoes, regras98, h1, h2, h3, h4, hr, co2Cele, hc]

/-- Finding that depends on the reading: if art. 98 n.os 3 and 4 both apply, NC 2711 12 11 used in
2025 by a mainland main-activity electricity producer whose installation is under an ARCE (and
outside CELE) receives two different CO2 fractions, 50 % (n.º 3) and 100 % (n.º 4). If one of them
is the special rule, there is no defect. -/
def usoConflito : Uso98 where
  ncN1 := false
  ncN2 := false
  nc2711 := true
  ncN4 := true
  producaoEletricidade := true
  regiaoAutonoma := false
  atividadePrincipal := true
  acordoRacionalizacao := true
  cele := false
  renovavelIsento := false
  ano := 2025

theorem conflito_n3_n4 : co2Fracoes usoConflito = [50000, cem] := by decide

/-- Under CELE the CO2 fraction is always 0, whatever paragraph applies. -/
theorem cele_zera (u : Uso98) (hc : u.cele = true) : ∀ r ∈ co2Fracoes u, r = 0 := by
  intro r hr
  unfold co2Fracoes regras98 at hr
  cases h0 : u.renovavelIsento <;> cases h1 : aplicaN1 u <;> cases h2 : aplicaN2 u <;>
    cases h3 : aplicaN3 u <;> cases h4 : aplicaN4 u <;> simp_all [co2Cele]

/-- Source: Lei 45-A/2024 [decreto] art. 98 n.º 7 (vigor 1900-01-01). Mainland revenue to the Fundo Ambiental:
50 % for the SEN / tariff deficit (a), 50 % for the other purposes (b); in units of 10⁻⁵ cent. -/
def reparticao98 (receitaContinente : Cents) : Int × Int :=
  (scaled receitaContinente 50000, scaled receitaContinente 50000)

/-- The two halves exhaust the revenue. -/
theorem reparticao98_exaustiva (r : Cents) :
    (reparticao98 r).1 + (reparticao98 r).2 = scaled r cem := by
  unfold reparticao98 scaled cem; unfold Cents Rate at *; omega

/-! ## Art. 102 — FEFSS consignation of IRC -/

/-- Source: Lei 45-A/2024 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Ceiling of the FEFSS consignation:
472 754 575 €. -/
def tetoFEFSS102 : Cents := 472754575 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 102 n.º 1 (vigor 1900-01-01). 2 percentage points of the art. 87 n.os 1 and 2
IRC rates applied to the 2024 base taxed at those rates (input), in 10⁻⁵ cent. -/
def parte2pp (base2024 : Cents) : Int := scaled base2024 2000

/-- Source: Lei 45-A/2024 [decreto] art. 102 n.º 1, n.º 2 (vigor 1900-01-01). Reading A: cap the 2 p.p. share, then
deduct the advance already paid in 2024 (10⁻⁵ cent). -/
def consignacaoA (base2024 adiantamento : Cents) : Int :=
  min (parte2pp base2024) (tetoFEFSS102 * 100000) - adiantamento * 100000

/-- Source: Lei 45-A/2024 [decreto] art. 102 n.º 1, n.º 2 (vigor 1900-01-01). Reading B: deduct the advance from the
2 p.p. share, then cap (10⁻⁵ cent). -/
def consignacaoB (base2024 adiantamento : Cents) : Int :=
  min (parte2pp base2024 - adiantamento * 100000) (tetoFEFSS102 * 100000)

/-- The readings differ whenever the share net of the advance still reaches the cap and the advance is positive:
reading A pays less by exactly the advance. -/
theorem leituras102_diferem (b a : Cents) (ha : 0 < a)
    (hb : tetoFEFSS102 * 100000 ≤ parte2pp b - a * 100000) :
    consignacaoB b a - consignacaoA b a = a * 100000 := by
  unfold consignacaoA consignacaoB at *
  simp only [Int.min_def]
  try unfold Cents at *
  split <;> split <;> omega

/-- Below the cap the two readings coincide. -/
theorem leituras102_coincidem (b a : Cents) (ha : 0 ≤ a) (hb : parte2pp b ≤ tetoFEFSS102 * 100000) :
    consignacaoA b a = consignacaoB b a := by
  unfold consignacaoA consignacaoB at *
  simp only [Int.min_def]
  try unfold Cents at *
  split <;> split <;> omega

/-! ## Arts. 103, 104, 106 — consignations -/

/-- Source: Lei 45-A/2024 [decreto] art. 103 n.º 1, n.º 2 (vigor 1900-01-01). VAT transfer for the regional tourism
entities, paid from the State subsector to Turismo de Portugal: 16 403 270 €. -/
def ivaTurismo103 : Cents := 16403270 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 104 n.º 3 (vigor 1900-01-01). Tobacco-tax revenue consigned to health: the
part exceeding 1 466 000 000 €. -/
def tabacoSaude104 (receitaTabaco : Cents) : Cents := max 0 (receitaTabaco - 1466000000 * euro)

/-- Source: Lei 45-A/2024 [decreto] art. 104 n.º 5 (vigor 1900-01-01). AT retention for collection costs: 3 % of the
tax proceeds (10⁻⁵ cent). -/
def retencaoAT104 (produto : Cents) : Int := scaled produto 3000

/-- Source: Lei 45-A/2024 [decreto] art. 106 n.º 1 (vigor 1900-01-01). ISP on coloured diesel consigned to the national
counterpart of PDR 2020 / PEPAC / MAR: up to 10 000 000 €. -/
def ispColorido106 (receita : Cents) : Cents := max 0 (min receita (10000000 * euro))

/-- Source: Lei 45-A/2024 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Partial ISP revenue to the Fundo Ambiental:
30 000 000 € a year. -/
def ispFundoAmbiental106 : Cents := 30000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 106 n.º 3 (vigor 1900-01-01). Amount reaching the Fundo Ambiental after the
3 % AT retention (10⁻⁵ cent). -/
def ispFundoAmbientalLiquido106 : Int := scaled ispFundoAmbiental106 cem - scaled ispFundoAmbiental106 3000

/-- The Fundo Ambiental receives 29 100 000 € net. -/
theorem fundo106_liquido : ispFundoAmbientalLiquido106 = 29100000 * euro * 100000 := by decide

/-! ## Art. 114 — transitional tax obligations -/

/-- Source: Lei 45-A/2024 [decreto] art. 114 n.º 1 (vigor 1900-01-01). Waiver of inventory valuation in the DL 198/2012
art. 3.º-A communication: a) every taxpayer, periods starting on or after 2024-01-01; b) taxpayers without permanent
inventory, periods starting on or after 2025-01-01. -/
def dispensaValorizacao114 (inicioPeriodo : Date) (inventarioPermanente : Bool) : Bool :=
  decide ((⟨2024, 1, 1⟩ : Date) ≤ inicioPeriodo) ||
  (!inventarioPermanente && decide ((⟨2025, 1, 1⟩ : Date) ≤ inicioPeriodo))

/-- Alínea b) never adds a case not already covered by alínea a). -/
theorem alinea114b_redundante (t : Date) (p : Bool) :
    dispensaValorizacao114 t p = decide ((⟨2024, 1, 1⟩ : Date) ≤ t) := by
  unfold dispensaValorizacao114
  by_cases h : (⟨2024, 1, 1⟩ : Date) ≤ t
  · simp [h]
  · have h2 : ¬ (⟨2025, 1, 1⟩ : Date) ≤ t := by
      intro h'
      apply h
      have : Date.key ⟨2025, 1, 1⟩ ≤ t.key := h'
      show Date.key ⟨2024, 1, 1⟩ ≤ t.key
      simp [Date.key] at *
      omega
    simp [h, h2]

/-- Source: Lei 45-A/2024 [decreto] art. 114 n.º 2 (vigor 1900-01-01). The accounting SAF-T (PT) file is due for
periods of 2026 onwards (filed in 2027 or later). -/
def saftContabilidade114 (anoPeriodo : Nat) : Bool := decide (2026 ≤ anoPeriodo)

/-- Source: Lei 45-A/2024 [decreto] art. 114 n.º 3 (vigor 1900-01-01). PDF invoices count as electronic invoices up to
2025-12-31. -/
def pdfAceite114 (dataFatura : Date) : Bool := decide (dataFatura ≤ (⟨2025, 12, 31⟩ : Date))

/-! ## Art. 116 — transitional IRS / IRC -/

/-- Source: Lei 45-A/2024 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Start of the CIRS art. 10 n.º 7 c) period for a
PEPP reinvestment: the entry into force of this law if the reinvestment fell between the entry into force of
Lei 31/2024 and that of this law; otherwise the reinvestment date. -/
def inicioPrazoPEPP116 (reinvestimento vigorLei31 vigorEstaLei : Date) : Date :=
  if vigorLei31 ≤ reinvestimento ∧ reinvestimento ≤ vigorEstaLei then vigorEstaLei else reinvestimento

/-- The period never starts before the reinvestment. -/
theorem inicioPEPP_nao_antes (r a b : Date) : r ≤ inicioPrazoPEPP116 r a b := by
  unfold inicioPrazoPEPP116
  split
  · next h => exact h.2
  · show r.key ≤ r.key; exact Nat.le_refl _

/-- Source: Lei 45-A/2024 [decreto] art. 116 n.º 2 (vigor 1900-01-01). Alínea of CIRS art. 12.º-B n.º 5 that applies:
the year following the years already elapsed with category A or B income, not counting years as a dependant. -/
def alineaIRSJovem116 (anosRendimentoAB anosComoDependente : Nat) : Nat :=
  anosRendimentoAB - anosComoDependente + 1

/-- Source: Lei 45-A/2024 [decreto] art. 116 n.º 3 (vigor 1900-01-01). The new wording of CIRC art. 87 applies to
periods starting on or after 2025-01-01. -/
def novoArt87IRC116 (inicioPeriodo : Date) : Bool := decide ((⟨2025, 1, 1⟩ : Date) ≤ inicioPeriodo)

/-- Source: Lei 45-A/2024 [decreto] art. 116 n.º 4 (vigor 1900-01-01). CIRC art. 88 n.º 14 does not apply in the 2025
period when a) there was taxable profit in one of the three previous periods and the arts. 120/121 returns of the two
previous periods were filed as required, or b) 2025 is the start-up period or one of the two following. -/
def afasta88n14_116 (periodo2025 lucroUmDosTres declaracoesCumpridas inicioOuDoisSeguintes : Bool) : Bool :=
  periodo2025 && ((lucroUmDosTres && declaracoesCumpridas) || inicioOuDoisSeguintes)

/-- Source: Lei 45-A/2024 [decreto] art. 116 n.º 5 (vigor 1900-01-01). ICE deduction in 2025: the EBF art. 43.º-D
amount raised by 50 %, subject to the art. 43.º-D n.º 4 limit (input); returned ×2 to stay exact. -/
def deducaoICE116x2 (deducaoBase limite : Cents) : Int := min (3 * deducaoBase) (2 * limite)

/-- Once the base deduction reaches the limit, the uplift gives nothing beyond the limit. -/
theorem majoracao_inutil_no_limite (d l : Cents) (h0 : 0 ≤ l) (h : l ≤ d) :
    deducaoICE116x2 d l = 2 * min d l := by
  unfold deducaoICE116x2; simp only [Int.min_def]; unfold Cents at *; split <;> split <;> omega

/-- The uplift is fully effective only while the base is at most two thirds of the limit. -/
theorem majoracao_plena (d l : Cents) (h : 3 * d ≤ 2 * l) : deducaoICE116x2 d l = 3 * d := by
  unfold deducaoICE116x2; simp only [Int.min_def]; unfold Cents at *; split <;> omega

/-! ## Art. 120 — local authorities' share in State taxes -/

/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 1 a) (vigor 1900-01-01). FEF general grant: 3 157 318 922 €. -/
def fef120 : Cents := 3157318922 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 1 b), n.º 4 (vigor 1900-01-01). FSM, only for education competences:
286 795 782 €. -/
def fsm120 : Cents := 286795782 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 1 c) (vigor 1900-01-01). 5 % IRS participation: 761 912 496 €. -/
def irs120 : Cents := 761912496 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 1 d) (vigor 1900-01-01). 7,5 % VAT participation: 86 547 397 €. -/
def iva120 : Cents := 86547397 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 5 (vigor 1900-01-01). General grant to parishes: 396 604 751 €. -/
def freguesias120 : Cents := 396604751 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 7 (vigor 1900-01-01). Each municipality's share (columns 3, 4, 5, 9 of
map 12) grows at least 6,8 % nominal over the previous year. -/
def crescimentoMinimoMunicipio (atual anterior : Cents) : Bool := decide (1000 * atual ≥ 1068 * anterior)

/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 9 (vigor 1900-01-01). Each parish's share (columns 1, 2 of map 13)
grows at least 5 % nominal. -/
def crescimentoMinimoFreguesia (atual anterior : Cents) : Bool := decide (100 * atual ≥ 105 * anterior)

/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 8 (vigor 1900-01-01). Split of the municipal surplus: 80 % to those
below 6,8 % growth (remainder to contributors), 20 % to those not above the national average per capita for three
consecutive years; 10⁻⁵ cent. -/
def excedenteMunicipios120 (excedente : Cents) : Int × Int := (scaled excedente 80000, scaled excedente 20000)

/-- Source: Lei 45-A/2024 [decreto] art. 120 n.º 10 b) (vigor 1900-01-01). Split of the parish remainder (after
topping all parishes up to 5 %): 70 % equally among low-density and regional parishes, 30 % equally among the rest;
per parish, in 10⁻⁵ cent, given the counts. -/
def remanescentePorFreguesia (remanescente : Cents) (baixaDensidade : Bool) (nBaixa nOutras : Nat) : Int :=
  if baixaDensidade then scaled remanescente 70000 / nBaixa else scaled remanescente 30000 / nOutras

/-! ## Arts. 121, 123, 124, 125 — transfers -/

/-- Source: Lei 45-A/2024 [decreto] art. 121 n.º 1 a) (vigor 1900-01-01). Variable IRS share to municipalities:
557 989 134 €. -/
def irsVariavel121 : Cents := 557989134 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 121 n.º 2 (vigor 1900-01-01). Transfers in duodécimos, by the 15th of each
month. -/
def prazoDuodecimo121 (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- The monthly duodécimo of the variable IRS share is a whole number of cents. -/
theorem duodecimo121_inteiro : irsVariavel121 % 12 = 0 ∧ irsVariavel121 / 12 = 4649909450 := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Amount for the parish presidents in permanence
regime: 41 020 363 €. -/
def presidentesJunta123 : Cents := 41020363 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Amount due for one president: pay and charges
of the permanence regime minus the monthly compensation due in non-permanence. -/
def montantePresidente123 (remuneracaoEncargos compensacaoNaoPermanencia : Cents) : Cents :=
  remuneracaoEncargos - compensacaoNaoPermanencia

/-- Source: Lei 45-A/2024 [decreto] art. 123 n.º 2 (vigor 1900-01-01). The option is communicated to the DGAL by the
end of the first semester. -/
def prazoOpcao123 (ano : Nat) : Date := ⟨ano, 6, 30⟩

/-- Source: Lei 45-A/2024 [decreto] art. 124 n.º 1 (vigor 1900-01-01). Transfers to the parishes of Lisbon:
85 088 086 €. -/
def lisboa124 : Cents := 85088086 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 124 n.º 4, n.º 5 (vigor 1900-01-01). Additional transfer under Lei 56/2012
art. 17 n.º 2, outside the deduction mechanism: 11 505 219 €. -/
def lisboaAdicional124 : Cents := 11505219 * euro

/-- Sequential deduction: take from each source in order until the need is met. -/
def deducaoSequencial : List Cents → Cents → List Cents
  | [], _ => []
  | r :: rs, need =>
    let t := max 0 (min r need)
    t :: deducaoSequencial rs (need - t)

/-- Source: Lei 45-A/2024 [decreto] art. 124 n.º 2, n.º 3 (vigor 1900-01-01). Monthly transfer to Lisbon's parishes
financed by deduction, in order, from the municipality's FEF, variable IRS, VAT share, IRC derrama and IMI. -/
def deducaoLisboa124 (necessidade fef irs iva derrama imi : Cents) : List Cents :=
  deducaoSequencial [fef, irs, iva, derrama, imi] necessidade

/-- The deductions never exceed the need. -/
theorem deducaoSequencial_le (rs : List Cents) (n : Cents) (h : 0 ≤ n) :
    (deducaoSequencial rs n).sum ≤ n := by
  induction rs generalizing n with
  | nil => simp [deducaoSequencial]; exact h
  | cons r rs ih =>
    simp only [deducaoSequencial, List.sum_cons]
    have := ih (n - max 0 (min r n)) (by unfold Cents at *; omega)
    unfold Cents at *
    omega

/-- A later source is touched only when the earlier ones are exhausted: if the FEF covers the need, nothing else is
deducted. -/
theorem fef_basta (n f i v d m : Cents) (h0 : 0 ≤ n) (h : n ≤ f) :
    deducaoLisboa124 n f i v d m = [n, 0, 0, 0, 0] := by
  simp [deducaoLisboa124, deducaoSequencial]
  unfold Cents at *
  omega

/-- Source: Lei 45-A/2024 [decreto] art. 125 (vigor 1900-01-01). Intermunicipal transfers are paid in duodécimos by
the 15th of each month: deadline of the month's duodécimo. -/
def prazoDuodecimo125 (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- 15 June 2025 is a Sunday. -/
example : prazoDuodecimo121 2025 6 = ⟨2025, 6, 16⟩ ∧ prazoDuodecimo125 2025 6 = ⟨2025, 6, 16⟩ := by
  decide +kernel

/-- Source: Lei 45-A/2024 [decreto] art. 125 (vigor 1900-01-01). Amount paid after `meses` duodécimos of the annual
annex II amount (input; the annex is not in the DB text), ×12 to stay exact. -/
def pagoAposDuodecimos125x12 (anexoII : Cents) (meses : Nat) : Int := anexoII * (min meses 12 : Nat)

/-! ## Art. 126 — decentralisation loans -/

/-- Source: Lei 45-A/2024 [decreto] art. 126 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A new loan to pay decentralised
debt is allowed when its term is at most 20 years from the start of effects, it meets Lei 73/2013 art. 51 n.º 3 b)
(input) and, when it refinances loans or leases, the present value of the new charges (penalty included) is below
that of the old ones (residual value included) — or, exceptionally, the PV reduction exceeds the variation of the
municipality's debt service. -/
def emprestimo126Ok (prazoAnos : Nat) (cumpre51n3b refinancia : Bool)
    (vaNovo vaAntigo variacaoServicoDivida : Cents) : Bool :=
  decide (prazoAnos ≤ 20) && cumpre51n3b &&
  (!refinancia || decide (vaNovo < vaAntigo) || decide (vaAntigo - vaNovo > variacaoServicoDivida))

/-- The n.º 2 exception, used when the PV test fails, requires the debt service to fall. -/
theorem excecao126_exige_servico_desce (p : Nat) (vn va s : Cents)
    (h : emprestimo126Ok p true true vn va s = true) (hpv : ¬ vn < va) : s < 0 := by
  unfold emprestimo126Ok at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, Bool.not_true, Bool.false_eq_true,
    false_or] at h
  unfold Cents at *
  omega

/-! ## Art. 128 — available funds and LCPA exclusion -/

/-- Source: Lei 45-A/2024 [decreto] art. 128 n.º 2 (vigor 1900-01-01). For entities with arrears on 2024-12-31, the
six-month own-revenue forecast is at most 85 % of the average of the last two years' homologous receipts, net of
one-off receipts (cross-multiplied). -/
def previsaoReceitaOk (previsao r1 r2 extra1 extra2 : Cents) (pagamentosAtraso : Bool) : Bool :=
  !pagamentosAtraso || decide (200 * previsao ≤ 85 * (r1 + r2 - extra1 - extra2))

/-- Source: Lei 45-A/2024 [decreto] art. 128 n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). A local authority is excluded
from Lei 8/2012 and DL 127/2012 when, on 2024-12-31, it meets the debt limits and either was excluded in 2024 (n.º 5)
or met the reporting duties (n.º 6) — unless its arrears over 90 days rose from September 2023 (n.º 7). -/
def excluidaLCPA (excluida2024 cumpreLimites cumpreReporte aumentouAtrasos90 : Bool) : Bool :=
  ((excluida2024 && cumpreLimites) || (cumpreReporte && cumpreLimites)) && !aumentouAtrasos90

/-- Source: Lei 45-A/2024 [decreto] art. 128 n.º 9, n.º 10 (vigor 1900-01-01). Whether the exclusion is effective on
date `d`: under n.º 5 it holds until the accounts are approved and resumes from the reasoned communication to the
DGAL; under n.º 6 it starts at that communication. -/
def exclusaoEfetiva (viaN5 : Bool) (aprovacaoContas comunicacao : Option Date) (d : Date) : Bool :=
  let comunicada := match comunicacao with | some c => decide (c ≤ d) | none => false
  if viaN5 then
    (match aprovacaoContas with | some a => decide (d < a) | none => true) || comunicada
  else comunicada

/-- Reporting alone never excludes an authority that breaches the debt limits. -/
theorem limites_necessarios (e r a : Bool) : excluidaLCPA e false r a = false := by
  cases e <;> cases r <;> cases a <;> rfl

end Law.Acts.Lei_45_A_2024.P039
