import Law.Common

/-!
# Lei 24-D/2022 (Orçamento do Estado para 2023), batch 035: arts. 234 to 283

## Articles formalized
art. 234 (Camões: 20 000 000 € of IRC revenue; ministries identify their 2023 cooperation spending by 2023-01-31),
244 (soft-drink tax consigned to health by circumscription, 3 % AT retention), 245 (ISP / CO2-addition percentages
by product, place, year, CELE and renewable exclusions, natural-gas carve-out of n.º 14, 50/50 revenue split),
256 (decree-law on the forest-conservation contribution within 90 days of entry into force, 2023-01-01, art. 284),
265 (JMJ Lisboa 2023 donations: 140 % cost for IRC / IRS cat. B, 30 % IRS tax credit for resident individuals not
counted as costs, until the event ends), 283 (DL 137/2014 art. 86 effects deferred to 2024-01-01; Lei 10-A/2022 in
force until 2023-12-31).

Nothing triaged.

## Comparison with the 2024 Budget (Lei 82/2023, read from the DB in this session, defined locally)
* Art. 245 here (2023) fixes the trajectory for 2024 and 2025; Lei 82/2023 art. 255 restates it. For 2024 the
  percentages agree for the regions (75 %, `regioes_2024_coincide`), NC 2711 outside the regions (50 %,
  `gas_2024_coincide`) and installations under an ARCE (65 %, `arce_2024_coincide`); they also agree for 2025 in the
  regions and ARCE (100 %). The only change of scope is NC 2707 99 99, added to the regional paragraph in 2024
  (`regioes_2024_codigo_novo`).
* Art. 245 n.º 5 raises NC 2711 to 50 % "a partir de 1 de janeiro de 2024" with no end and no later step, whereas
  n.os 3 and 7 reach 100 % in 2025 (`gas_fica_50_em_2025`).
* Art. 234 vs Lei 82/2023 art. 242: same 20 000 000 €, deadline exactly one year later (`camoes_2024_mesmo_valor`).
* Art. 244 vs Lei 82/2023 art. 254: the 2023 text consigns only the soft-drink tax; the tobacco-tax consignment above
  1 466 000 000 € is new in 2024. Both keep the 3 % AT retention.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are exact (`Law.scaled`,
  units of 10⁻⁵ cent); the statute does not say how to round.
* Art. 245 n.º 1 "ou de gás de cidade no continente": main reading (as in the Lei 82/2023 module) = "no continente"
  qualifies all three uses, so n.º 1 and n.º 2 never overlap (`n1_n2_disjuntos_leitura_ampla`). Under the narrow
  reading fuel oil burnt for electricity in the regions in 2023 would be under both n.º 1 (100 %) and n.º 2 (50 %)
  (`n1_n2_leitura_estrita`). Ordinary ambiguity, not a finding.
* Art. 245 n.º 14: in 2023 n.º 4 does not apply to NC 2711 11 00 and 2711 21 00 (natural gas); the article then says
  nothing about them (`gas_natural_2023_fora`); the general IEC regime is outside this module.
* "Em 2023" / "em 2024" / "em 2025" are read as the calendar year of release for consumption, an input.
* ISP and CO2-addition rates (IEC arts. 92.º, 92.º-A) are outside: the module yields percentages of them.
* Art. 256: 90 days counted from the day after entry into force (CC art. 279 b) style), giving 2023-04-01.
* Art. 265: the end of the event is an input date; "não tenham sido contabilizados como gastos" is a `Bool` input.
  The EBF arts. 61.º to 66.º that apply subsidiarily (n.º 4) were not read and are not modelled (no caps applied).

## Notes (not findings)
* Art. 245 n.os 4 and 6, both "Em 2023": propane NC 2711 12 11 used for electricity by a main-activity producer on
  the mainland in an ARCE installation is under n.º 4 (ISP and CO2 at 40 %) and n.º 6 (CO2 at 30 %)
  (`n4_n6_sobreposicao`). N.º 14 removes only natural gas from n.º 4. The article gives no priority and the IEC code
  was not checked, so this is a note; the same overlap recurs in Lei 82/2023 art. 255 n.os 4 and 5.
* Art. 245 n.º 8 lists n.os 1, 2, 4 and 6 only; n.os 3, 5, 7 merely change the percentages of those paragraphs, so the
  CELE exclusion follows them. Harmless.
* Art. 245 n.º 10 splits all continental revenue 50/50 while n.º 12 consigns the n.º 6 revenue to the Fundo Ambiental:
  both shares go through the Fundo, harmless.
* Art. 244 n.º 1 says the revenue "reverte integralmente para o Orçamento do Estado" while n.º 2 consigns it: the
  consignment operates within the State Budget (LEO arts. 10.º, 12.º, not read). Harmless.

## Findings
None.

## Left out
Art. 244 n.º 3 (capitação by portaria: a parameter); art. 245 n.os 11, 13 (despacho, use of funds); art. 265 n.º 3
second half (accessory obligations of EBF art. 66.º).
-/

namespace Law.Acts.Lei_24_D_2022.P035

open Law

def cem : Rate := 100000

/-! ## Art. 284 — entry into force -/

/-- Source: Lei 24-D/2022 [decreto] art. 284 (vigor 1900-01-01). The law enters into force on 2023-01-01. -/
def entradaEmVigor : Date := ⟨2023, 1, 1⟩

/-! ## Art. 234 — Camões -/

/-- Source: Lei 24-D/2022 [decreto] art. 234 n.º 1 (vigor 1900-01-01). Transfer to Camões, I. P., of 20 000 000 € of
IRC revenue borne by taxpayers with foreign investment. -/
def transferenciaCamoes : Cents := 2000000000

/-- Source: Lei 24-D/2022 [decreto] art. 234 n.º 2 (vigor 1900-01-01). Each ministry identifies its estimated 2023
cooperation spending to the cooperation ministry by 2023-01-31. -/
def identificacaoTempestiva (dataComunicacao : Date) : Bool := decide (dataComunicacao ≤ ⟨2023, 1, 31⟩)

/-- Source: Lei 82/2023 [decreto] art. 242 n.os 1, 2 (vigor 1900-01-01). 2024 version: 20 000 000 €, identification
by 2024-01-31. -/
def camoes2024 : Cents × Date := (2000000000, ⟨2024, 1, 31⟩)

theorem camoes_2024_mesmo_valor :
    camoes2024.1 = transferenciaCamoes ∧
    camoes2024.2 = { y := 2024, m := 1, d := 31 } ∧ identificacaoTempestiva ⟨2023, 2, 1⟩ = false := by decide

/-! ## Art. 244 — soft-drink tax to health -/

/-- Where the drinks are released for consumption. -/
inductive Circunscricao where
  | continente | madeira | acores
  deriving DecidableEq, Repr

/-- Beneficiaries of the consigned revenue. -/
inductive Beneficiario where
  | acss | srsMadeira | srsAcores
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 244 n.º 2 (vigor 1900-01-01). Soft-drink tax (IEC art. 87.º-A) consigned to
ACSS or the regional health services, by the circumscription of release for consumption. -/
def beneficiario : Circunscricao → Beneficiario
  | .continente => .acss
  | .madeira => .srsMadeira
  | .acores => .srsAcores

/-- Source: Lei 24-D/2022 [decreto] art. 244 n.º 4 (vigor 1900-01-01). AT retains 3 % of the tax product as own revenue
(10⁻⁵ cent). -/
def retencaoAT (produto : Cents) : Int := scaled produto 3000

/-- Source: Lei 24-D/2022 [decreto] art. 244 n.os 2, 4 (vigor 1900-01-01). Amount consigned to health after the AT
retention (10⁻⁵ cent). -/
def consignadoSaude (produto : Cents) : Int := scaled produto cem - retencaoAT produto

theorem retencao_mais_consignado (p : Cents) :
    retencaoAT p + consignadoSaude p = scaled p cem ∧ consignadoSaude p = scaled p 97000 := by
  unfold consignadoSaude retencaoAT scaled cem; constructor <;> simp only [Cents, Rate] at * <;> omega

/-! ## Art. 245 — ISP and CO2 addition on energy products -/

/-- Product groups of art. 245 (NC codes); 2707 99 99 appears only in the 2024 text. -/
inductive Codigo where
  | c2707_99_99
  | c2710_19_43a48
  | c2710_20_11a19
  | c2710_19_62ou66      -- fuel oil 2710 19 62 / 66
  | c2710_19_63_64_65_67
  | c2710_20_32e38
  | c2711_11_00           -- liquefied natural gas
  | c2711_21_00           -- natural gas
  | c2711_12_11           -- propane
  | c2711_outro
  | c2701 | c2702 | c2704 | c2713
  | outro
  deriving DecidableEq, Repr

inductive Uso where
  | eletricidade | cogeracao | gasCidade | outro
  deriving DecidableEq, Repr

structure Consumo where
  codigo : Codigo
  uso : Uso
  regiaoAutonoma : Bool
  atividadePrincipal : Bool
  acordoRacionalizacao : Bool   -- ARCE installation
  enxofreAte05 : Bool           -- fuel oil with ≤ 0,5 % sulphur
  cele : Bool                   -- installation under the EU ETS (incl. optional exclusion)
  renovavel : Bool              -- biofuel, biomethane, green hydrogen, other renewable gas
  deriving DecidableEq, Repr

def codN1 : Codigo → Bool
  | .c2710_19_62ou66 | .c2710_19_63_64_65_67 | .c2710_20_32e38 => true
  | _ => false

def codN2 (c : Codigo) : Bool :=
  codN1 c || c == .c2710_19_43a48 || c == .c2710_20_11a19

def codN4 : Codigo → Bool
  | .c2711_11_00 | .c2711_21_00 | .c2711_12_11 | .c2711_outro => true
  | _ => false

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.º 6 (vigor 1900-01-01). Codes of the ARCE paragraph (fuel oil only
with ≤ 0,5 % sulphur). -/
def codN6 (c : Codigo) (enxofreAte05 : Bool) : Bool :=
  c == .c2701 || c == .c2702 || c == .c2704 || c == .c2713 || c == .c2711_12_11 ||
  (c == .c2710_19_62ou66 && enxofreAte05)

def usoEnergetico (u : Uso) : Bool := u != .outro

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 1, 9 (vigor 1900-01-01). Scope of n.º 1 (100 % ISP and CO2, no time
limit); with `leituraAmpla` "no continente" qualifies all uses, otherwise only city gas. -/
def aplicaN1 (leituraAmpla : Bool) (x : Consumo) : Bool :=
  !x.renovavel && codN1 x.codigo && usoEnergetico x.uso &&
  (if leituraAmpla then !x.regiaoAutonoma else (x.uso != .gasCidade || !x.regiaoAutonoma))

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 2, 3, 9 (vigor 1900-01-01). Scope of n.os 2 / 3: consumption in the
Azores and Madeira by main-activity producers, 2023 to 2025. -/
def aplicaN2 (ano : Nat) (x : Consumo) : Bool :=
  (2023 ≤ ano && ano ≤ 2025) && !x.renovavel && codN2 x.codigo && usoEnergetico x.uso &&
  x.regiaoAutonoma && x.atividadePrincipal

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 4, 5, 9, 14 (vigor 1900-01-01). Scope of n.os 4 / 5: NC 2711 used by
main-activity producers outside the regions, from 2023; in 2023 not NC 2711 11 00 / 2711 21 00 (n.º 14). -/
def aplicaN4 (ano : Nat) (x : Consumo) : Bool :=
  2023 ≤ ano && !x.renovavel && codN4 x.codigo && usoEnergetico x.uso && x.atividadePrincipal &&
  !x.regiaoAutonoma &&
  !(ano == 2023 && (x.codigo == .c2711_11_00 || x.codigo == .c2711_21_00))

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 6, 7, 9 (vigor 1900-01-01). Scope of n.os 6 / 7: ARCE installations,
listed codes, 2023 to 2025. -/
def aplicaN6 (ano : Nat) (x : Consumo) : Bool :=
  (2023 ≤ ano && ano ≤ 2025) && !x.renovavel && x.acordoRacionalizacao && codN6 x.codigo x.enxofreAte05

/-- Percentages (milli-percent) of the full ISP and CO2-addition rates; `isp = none` when the paragraph sets only
the CO2 percentage. -/
structure Pct where
  isp : Option Rate
  co2 : Rate
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.º 8 (vigor 1900-01-01). CO2 addition not applicable in CELE
installations (products of n.os 1, 2, 4, 6). -/
def co2Efetivo (cele : Bool) (p : Rate) : Rate := if cele then 0 else p

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.º 1 (vigor 1900-01-01). 100 % of ISP and CO2. -/
def pctN1 (x : Consumo) : Pct := ⟨some cem, co2Efetivo x.cele cem⟩

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 2, 3 (vigor 1900-01-01). Regions: 50 % in 2023, 75 % in 2024,
100 % in 2025. -/
def pctN2 (ano : Nat) (x : Consumo) : Pct :=
  let p : Rate := if ano == 2023 then 50000 else if ano == 2024 then 75000 else cem
  ⟨some p, co2Efetivo x.cele p⟩

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 4, 5 (vigor 1900-01-01). NC 2711: 40 % in 2023, 50 % from
2024-01-01 (no later step). -/
def pctN4 (ano : Nat) (x : Consumo) : Pct :=
  let p : Rate := if ano == 2023 then 40000 else 50000
  ⟨some p, co2Efetivo x.cele p⟩

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 6, 7 (vigor 1900-01-01). ARCE: CO2 only, 30 % in 2023, 65 % in 2024,
100 % in 2025. -/
def pctN6 (ano : Nat) (x : Consumo) : Pct :=
  ⟨none, co2Efetivo x.cele (if ano == 2023 then 30000 else if ano == 2024 then 65000 else cem)⟩

/-- Source: Lei 24-D/2022 [decreto] art. 245 n.os 10, 12 (vigor 1900-01-01). Continental revenue to the Fundo
Ambiental: 50 % for the SEN / tariff deficit, 50 % for its other purposes (10⁻⁵ cent each); the n.º 6 revenue
goes to the Fundo in any case. -/
def repartirReceita (receitaContinente : Cents) : Int × Int :=
  (scaled receitaContinente 50000, scaled receitaContinente 50000)

theorem repartir_soma (r : Cents) : (repartirReceita r).1 + (repartirReceita r).2 = scaled r cem := by
  unfold repartirReceita scaled cem; simp only [Cents, Rate] at *; omega

/-- Under the main reading n.º 1 and n.os 2 / 3 never overlap. -/
theorem n1_n2_disjuntos_leitura_ampla (ano : Nat) (x : Consumo) :
    ¬ (aplicaN1 true x = true ∧ aplicaN2 ano x = true) := by
  intro ⟨h1, h2⟩
  simp [aplicaN1, aplicaN2] at h1 h2
  cases hr : x.regiaoAutonoma <;> simp_all

/-- Fuel oil burnt for electricity by a main-activity producer in the Azores. -/
def exFuelAcores : Consumo := ⟨.c2710_19_63_64_65_67, .eletricidade, true, true, false, false, false, false⟩

/-- Under the narrow reading of "no continente", n.º 1 (100 %) and n.º 2 (50 % in 2023) both cover it. -/
theorem n1_n2_leitura_estrita :
    aplicaN1 false exFuelAcores = true ∧ aplicaN2 2023 exFuelAcores = true ∧
    pctN1 exFuelAcores ≠ pctN2 2023 exFuelAcores := by decide

/-- Propane for electricity, main-activity producer on the mainland, ARCE installation. -/
def exPropano : Consumo := ⟨.c2711_12_11, .eletricidade, false, true, true, false, false, false⟩

/-- In 2023 n.º 4 (CO2 at 40 %) and n.º 6 (CO2 at 30 %) both cover it; n.º 14 does not remove propane. -/
theorem n4_n6_sobreposicao :
    aplicaN4 2023 exPropano = true ∧ aplicaN6 2023 exPropano = true ∧
    (pctN4 2023 exPropano).co2 = 40000 ∧ (pctN6 2023 exPropano).co2 = 30000 := by decide

/-- N.º 14: in 2023 natural gas (NC 2711 11 00, 2711 21 00) falls outside every paragraph of art. 245; from 2024 it is
under n.º 4 / 5 at 50 %. -/
theorem gas_natural_2023_fora (x : Consumo) (h : x.codigo = .c2711_11_00 ∨ x.codigo = .c2711_21_00) :
    aplicaN1 true x = false ∧ aplicaN1 false x = false ∧ aplicaN2 2023 x = false ∧
    aplicaN4 2023 x = false ∧ aplicaN6 2023 x = false := by
  rcases h with h | h <;> simp [aplicaN1, aplicaN2, aplicaN4, aplicaN6, codN1, codN2, codN6, h]

/-- N.º 5 has no later step: NC 2711 stays at 50 % in 2025 and after, while the regional (n.º 3) and ARCE (n.º 7)
percentages reach 100 % in 2025. -/
theorem gas_fica_50_em_2025 (x : Consumo) (ano : Nat) (h : 2024 ≤ ano) (hc : x.cele = false) :
    pctN4 ano x = ⟨some 50000, 50000⟩ ∧ pctN2 2025 x = ⟨some cem, cem⟩ ∧ (pctN6 2025 x).co2 = cem := by
  have : (ano == 2023) = false := by simp; omega
  simp [pctN4, pctN2, pctN6, co2Efetivo, hc, this]

/-! ### Lei 82/2023 art. 255 (2024 Budget), for comparison -/

def codN2_2024 (c : Codigo) : Bool := codN2 c || c == .c2707_99_99

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 2, 3, 8 (vigor 1900-01-01). Regions, main-activity producers, 2024
and 2025 (adds NC 2707 99 99). -/
def aplicaN2_2024 (ano : Nat) (x : Consumo) : Bool :=
  (ano == 2024 || ano == 2025) && !x.renovavel && codN2_2024 x.codigo && usoEnergetico x.uso &&
  x.regiaoAutonoma && x.atividadePrincipal

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 2, 3, 7 (vigor 1900-01-01). 75 % in 2024, 100 % in 2025. -/
def pctN2_2024 (ano : Nat) (x : Consumo) : Pct :=
  let p : Rate := if ano == 2024 then 75000 else cem
  ⟨some p, co2Efetivo x.cele p⟩

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 4, 8 (vigor 1900-01-01). All NC 2711, main-activity producers outside
the regions, 2024 only. -/
def aplicaN4_2024 (ano : Nat) (x : Consumo) : Bool :=
  ano == 2024 && !x.renovavel && codN4 x.codigo && usoEnergetico x.uso && x.atividadePrincipal && !x.regiaoAutonoma

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 4, 7 (vigor 1900-01-01). 50 % of ISP and CO2 in 2024. -/
def pctN4_2024 (x : Consumo) : Pct := ⟨some 50000, co2Efetivo x.cele 50000⟩

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 5, 6, 8 (vigor 1900-01-01). ARCE installations, same codes, 2024 and
2025. -/
def aplicaN5_2024 (ano : Nat) (x : Consumo) : Bool :=
  (ano == 2024 || ano == 2025) && !x.renovavel && x.acordoRacionalizacao && codN6 x.codigo x.enxofreAte05

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 5, 6, 7 (vigor 1900-01-01). CO2 only: 65 % in 2024, 100 % in 2025. -/
def pctN5_2024 (ano : Nat) (x : Consumo) : Pct :=
  ⟨none, co2Efetivo x.cele (if ano == 2024 then 65000 else cem)⟩

/-- Regions: for 2024 and 2025 the 2023 trajectory and the 2024 text agree in scope (except NC 2707 99 99) and
percentage. -/
theorem regioes_2024_coincide (x : Consumo) (ano : Nat) (ha : ano = 2024 ∨ ano = 2025)
    (hc : x.codigo ≠ .c2707_99_99) :
    aplicaN2 ano x = aplicaN2_2024 ano x ∧ pctN2 ano x = pctN2_2024 ano x := by
  have hb : (x.codigo == .c2707_99_99) = false := by simp [hc]
  rcases ha with rfl | rfl <;>
    simp [aplicaN2, aplicaN2_2024, codN2_2024, pctN2, pctN2_2024, hb]

/-- The one change of scope: NC 2707 99 99 in the regions is caught by the 2024 text, not by the 2023 trajectory. -/
theorem regioes_2024_codigo_novo :
    let x : Consumo := ⟨.c2707_99_99, .eletricidade, true, true, false, false, false, false⟩
    aplicaN2 2024 x = false ∧ aplicaN2_2024 2024 x = true := by decide

/-- NC 2711 outside the regions in 2024: same scope (n.º 14 was 2023 only) and same 50 %. -/
theorem gas_2024_coincide (x : Consumo) :
    aplicaN4 2024 x = aplicaN4_2024 2024 x ∧ pctN4 2024 x = pctN4_2024 x := by
  simp [aplicaN4, aplicaN4_2024, pctN4, pctN4_2024]

/-- ARCE installations, 2024 and 2025: same scope and same CO2 percentage. -/
theorem arce_2024_coincide (x : Consumo) (ano : Nat) (ha : ano = 2024 ∨ ano = 2025) :
    aplicaN6 ano x = aplicaN5_2024 ano x ∧ pctN6 ano x = pctN5_2024 ano x := by
  rcases ha with rfl | rfl <;> simp [aplicaN6, aplicaN5_2024, pctN6, pctN5_2024]

/-! ## Art. 256 — forest-conservation contribution -/

/-- Source: Lei 24-D/2022 [decreto] art. 256 (vigor 1900-01-01). The Government regulates the contribution by
decree-law within 90 days of the entry into force (counted from the following day). -/
def prazoRegulamentacao : Date := entradaEmVigor.addDays 90

/-- Source: Lei 24-D/2022 [decreto] art. 256 (vigor 1900-01-01). Regulation approved on time. -/
def regulamentacaoTempestiva (d : Date) : Bool := decide (d ≤ prazoRegulamentacao)

theorem prazo_regulamentacao_valor : prazoRegulamentacao = ⟨2023, 4, 1⟩ := by decide +kernel

/-! ## Art. 265 — Jornada Mundial da Juventude -/

/-- A donation to the Fundação JMJ - Lisboa 2023. -/
structure Donativo where
  valor : Cents
  data : Date
  /-- donor is a company (IRC) or an individual with category B income who books it as a cost -/
  contabilizadoComoGasto : Bool
  pessoaSingularResidente : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 265 n.º 5 (vigor 1900-01-01). The regime lasts until the event ends
(`fimEvento` is an input). -/
def regimeVigente (fimEvento : Date) (d : Date) : Bool := decide (d ≤ fimEvento)

/-- Source: Lei 24-D/2022 [decreto] art. 265 n.os 1, 3, 5 (vigor 1900-01-01). Cost for IRC / IRS cat. B: 140 % of the
donation, no prior recognition needed (10⁻⁵ cent). -/
def gastoFiscal (fimEvento : Date) (x : Donativo) : Int :=
  if regimeVigente fimEvento x.data && x.contabilizadoComoGasto then scaled x.valor 140000 else 0

/-- Source: Lei 24-D/2022 [decreto] art. 265 n.os 2, 3, 5 (vigor 1900-01-01). IRS tax credit: 30 % of donations by
resident individuals not booked as costs (10⁻⁵ cent). -/
def deducaoColetaIRS (fimEvento : Date) (x : Donativo) : Int :=
  if regimeVigente fimEvento x.data && x.pessoaSingularResidente && !x.contabilizadoComoGasto
  then scaled x.valor 30000 else 0

/-- No donation gets both the 140 % cost and the 30 % credit. -/
theorem jmj_sem_cumulacao (f : Date) (x : Donativo) : gastoFiscal f x = 0 ∨ deducaoColetaIRS f x = 0 := by
  unfold gastoFiscal deducaoColetaIRS
  cases x.contabilizadoComoGasto <;> simp

/-! ## Art. 283 — extensions -/

/-- Source: Lei 24-D/2022 [decreto] art. 283 n.º 1 (vigor 1900-01-01). DL 137/2014 art. 86 (art. 13 n.º 2 produces
effects from 2016-01-01) is deferred to 2024-01-01. -/
def art13n2DL137ProduzEfeitos (d : Date) : Bool := decide ((⟨2024, 1, 1⟩ : Date) ≤ d)

/-- Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). Original start of effects of its art. 13 n.º 2. -/
def inicioOriginalArt13n2 : Date := ⟨2016, 1, 1⟩

/-- Source: Lei 24-D/2022 [decreto] art. 283 n.º 2 (vigor 1900-01-01). Lei 10-A/2022 (fuel-price measures) remains in
force until 2023-12-31. -/
def lei10A2022Vigora (d : Date) : Bool := decide (d ≤ ⟨2023, 12, 31⟩)

theorem art283_datas :
    art13n2DL137ProduzEfeitos inicioOriginalArt13n2 = false ∧
    art13n2DL137ProduzEfeitos ⟨2023, 12, 31⟩ = false ∧ lei10A2022Vigora ⟨2024, 1, 1⟩ = false := by decide

end Law.Acts.Lei_24_D_2022.P035
