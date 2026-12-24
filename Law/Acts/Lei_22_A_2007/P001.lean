import Law.Common

/-!
# Lei n.º 22-A/2007 — decreto arts. 3, 13 and Código do ISV (vehicle tax), arts. 2 to 28 — batch 001

## Formalized
* decreto art. 3 (who receives the IUC revenue), art. 13 (revocations, extinguished and surviving benefits);
* Código do ISV (ctx `anexo`): 2 (scope), 7 (tables A and B), 8 (intermediate rates), 9 (reduced rates),
  10 (table C), 11 (used vehicles), 12 to 15 (registered and recognised operators), 18 to 20 (customs vehicle
  declaration, DAV), 21 (registration and annulment of the DAV), 22 (circulation), 23 (abandonment and sale),
  24 (vehicles not to be registered), 25 to 28 (assessment, payment, refund).

## Modelling choices
* Money is integer cents. The Code gives no rounding rule, so a percentage of an amount is kept exact, in 1/100 cent
  (`Centi`), and the results of article 11 are exact fractions (`Frac`).
* Engine capacity and CO2 are natural numbers (cm³, g/km), as the brackets "Até 99 / De 100 a 115" presuppose.
* Deadlines in days use day numbers (`Date.toDays`). `w : Nat → Bool` says which day numbers are working days;
  `workdays` builds it from a list of holidays, which the Code does not give. The day of the event is not counted.
  Shifting a deadline that ends on a non-working day is general law and is not modelled.
* A period in months or years ends on the corresponding day, or on the last day of the month when there is none.
* Matters of judgment or proof are `Bool` inputs.

## Readings
* Article 7 n.º 1: the DB text stops at "a) Aos automóveis de passageiros;". Alínea b) (mixed-use and goods vehicles
  "que não sejam tributados pelas taxas reduzidas nem pela taxa intermédia") is taken from the DB text of
  Lei 64-B/2011 article 137; article 4 n.º 1 a) of the Code still speaks of such vehicles "tributados pela tabela A".
* Article 7 n.º 3: the 500 € or 250 € is added after the percentages of articles 8 and 9 ("no total do montante do
  imposto a pagar") and before the 100 € minimum, which is on "o total do imposto a pagar". The particle exception
  covers both amounts. The surcharge is for "veículos ligeiros", so not for passenger cars above 3500 kg.
* Article 7 n.º 4: the 100 € minimum is tied to tables A and B, so it does not apply to table C.
* Article 11 n.º 1 and 3: for cars the 100 € minimum is applied to the final amount, after the table D reduction or the
  formula.
* Article 11 n.º 3: C is the whole environmental component of table A, as written, with no article 8 percentage, and is
  zero for table B vehicles. A request makes the formula the final assessment whether or not it is lower.
* Article 13 n.º 2 (half requirements in the autonomous regions) covers alíneas b) and c) of n.º 1. "Mais de" also
  governs the 20 vehicles of alínea c). "Nos últimos 5 anos" governs both kinds of conviction of alínea e).
* Article 8 is modelled with its wording in force from 2026-01-01 and articles 7 and 9 with that of 2024-01-01; earlier
  wordings are not modelled (only the motorhome percentages of article 9 n.º 3 are dated).
* Article 11 n.º 1 applies only to a vehicle with a definitive registration of another Member State: that is a `Bool`
  input of `liquidacaoProvisoria`.
* Article 23 n.º 5: "e possua antiguidade superior a 10 anos ou quando [a ANCP] o tenha avaliado em valor inferior a
  1000 €" is read as two independent grounds; only the first needs that the vehicle does not meet the conditions for the
  State's fleet.
* Article 24 n.º 2 does not say when the 30 days start; the start is an input. The same holds for the five days of
  article 23 n.º 3.

## Findings
* `mixed_overlap` (with `mixed_overlap_proper`): a mixed-use vehicle can meet both article 8 n.º 1 b) (40 % of table A)
  and article 9 n.º 1 a) (15 % of table B). Neither rule contains the other, and no article of the Code says which
  prevails; article 7 n.º 1 b), as worded in Lei 64-B/2011, sends to table A only mixed-use vehicles "que não sejam
  tributados pelas taxas reduzidas nem pela taxa intermédia", which does not choose between the two. It depends on
  reading the two alíneas as independent rules, each applying whenever its own conditions are met.

## Observations (not counted as findings)
* `art8_hybrid_overlap`, `art8_a_rarely_alone`: a plug-in hybrid with more than 50 km of range and less than 50 g/km
  meets both article 8 n.º 1 a) (60 %) and d) (25 %). Reading d) as the special rule for plug-ins resolves this and
  leaves a) only for hybrids that cannot be charged from the grid.
* `art22_window_empty`: article 22 n.º 3 allows circulation "Decorrido o prazo para apresentação da DAV e até ao termo
  do prazo para pagamento". A private person who files by the 10th working day and is notified at once has a payment
  deadline that ends before the 20 working days for the DAV do, so the window is empty for them. Circulation before
  the DAV deadline is only implied, by n.º 1.

## Left out
* Triaged: decreto art. 4 (revenue floor for 2007 only).
* Article 12: filing rights (n.º 2 a) and d)), keeping invoices for the period set by customs law (n.º 3 b)), presenting
  vehicles and accepting inspections on demand (n.º 3 c) and d)).
* Article 23 n.º 2 (courts and authorities send customs a certificate of final forfeiture decisions).
* Duties with no decidable condition: the content of notices, transmission
  between services (article 27 n.º 7), the references to customs law, DL 289/88 (global security) and the "morada única
  digital", and article 25 n.º 7.
-/

namespace Law.Acts.Lei_22_A_2007.P001

/-! ## Shared helpers -/

/-- Exact amount in 1/100 of a cent: a whole percentage times cents. -/
abbrev Centi := Int

/-- Exact fraction of `Centi`. -/
structure Frac where
  num : Int
  den : Int
  deriving DecidableEq, Repr

/-- Same day `n` months later, clamped to the end of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- Working days: Monday to Friday, not in the list of holidays. -/
def workdays (holidays : List Date) (n : Nat) : Bool :=
  let d := Date.ofDays n
  decide (Date.weekday d < 5) && !holidays.contains d

/-- Number of working days among the `n` days after day `a`. -/
def wdCount (w : Nat → Bool) (a : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => wdCount w a n + (if w (a + n + 1) then 1 else 0)

/-- `x` is on or after `start` and not later than the `n`-th working day after `start`:
fewer than `n` working days lie strictly between the two. -/
def withinWD (w : Nat → Bool) (start n x : Nat) : Prop := start ≤ x ∧ wdCount w start (x - start - 1) < n

instance (w : Nat → Bool) (s n x : Nat) : Decidable (withinWD w s n x) := inferInstanceAs (Decidable (_ ∧ _))

/-- `x` is on or after `start` and at most `n` calendar days after it. -/
def withinDays (start n x : Nat) : Prop := start ≤ x ∧ x ≤ start + n

instance (s n x : Nat) : Decidable (withinDays s n x) := inferInstanceAs (Decidable (_ ∧ _))

theorem wdCount_add (w : Nat → Bool) (a m n : Nat) :
    wdCount w a (m + n) = wdCount w a m + wdCount w (a + m) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have e : a + (m + n) + 1 = a + m + n + 1 := by omega
    rw [show m + (n + 1) = (m + n) + 1 from rfl]
    simp only [wdCount]
    rw [ih, e]; omega

-- Friday 2026-12-04 to Monday 2026-12-07 is one working day; 8 December is a holiday.
example : withinWD (workdays [⟨2026, 12, 8⟩]) (Date.toDays ⟨2026, 12, 4⟩) 2 (Date.toDays ⟨2026, 12, 9⟩) := by
  decide +kernel
example : ¬ withinWD (workdays [⟨2026, 12, 8⟩]) (Date.toDays ⟨2026, 12, 4⟩) 2 (Date.toDays ⟨2026, 12, 10⟩) := by
  decide +kernel

/-! ## Decreto art. 3 — who receives the IUC revenue -/

/-- IUC collected on one vehicle, in cents, by group of categories of the Código do IUC. -/
inductive ReceitaIUC
  | aefg (total : Cents)
  | b (cilindrada co2 : Cents)
  | cd (total : Cents)
  deriving DecidableEq, Repr

inductive Territorio
  | continente | acores | madeira
  deriving DecidableEq, Repr

/-- Whose municipality counts. -/
inductive Utilizacao
  /-- no long-term rental or operational lease -/
  | propria
  /-- long-term rental or operational lease, user's municipality of residence known -/
  | aluguerConhecido
  /-- long-term rental or operational lease, user's municipality cannot be identified -/
  | aluguerDesconhecido
  deriving DecidableEq, Repr

inductive Beneficiario
  | municipioSujeitoPassivo
  | municipioUtilizador
  /-- n.º 2: shared by all municipalities, see `rateio` -/
  | todosMunicipios
  | estado
  | regiaoAcores
  | regiaoMadeira
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [decreto] art. 3 n.º 1 (vigor 2024-01-01). Municipal share of the IUC of one vehicle, in 1/100 cent:
all of categories A, E, F and G, 70 % of the engine-capacity component of category B, nothing of C and D. -/
def quotaMunicipal : ReceitaIUC → Centi
  | .aefg t => 100 * t
  | .b cc _ => 70 * cc
  | .cd _ => 0

/-- Source: Lei 22-A/2007 [decreto] art. 3 n.º 3 e 4 (vigor 2024-01-01). Share of the State or of the autonomous region, in 1/100 cent:
the CO2 component and 30 % of the engine-capacity component of category B, and all of categories C and D. -/
def quotaCentral : ReceitaIUC → Centi
  | .aefg _ => 0
  | .b cc co2 => 30 * cc + 100 * co2
  | .cd t => 100 * t

/-- Source: Lei 22-A/2007 [decreto] art. 3 n.º 1 e 2 (vigor 2024-01-01). Who receives the municipal share: the municipality of residence
of the taxpayer, or that of the user under long-term rental or operational lease, or all municipalities if the latter is unknown. -/
def titularMunicipal : Utilizacao → Beneficiario
  | .propria => .municipioSujeitoPassivo
  | .aluguerConhecido => .municipioUtilizador
  | .aluguerDesconhecido => .todosMunicipios

/-- Source: Lei 22-A/2007 [decreto] art. 3 n.º 3 e 4 (vigor 2024-01-01). Who receives the other share, by the territory where the vehicle circulates. -/
def titularCentral : Territorio → Beneficiario
  | .continente => .estado
  | .acores => .regiaoAcores
  | .madeira => .regiaoMadeira

/-- Source: Lei 22-A/2007 [decreto] art. 3 n.º 2 (vigor 2024-01-01). Part of an unattributed amount that goes to a municipality which
received `doMunicipio` out of the total revenue `totalMunicipios`. -/
def rateio (montante : Centi) (doMunicipio totalMunicipios : Cents) : Frac := ⟨montante * doMunicipio, totalMunicipios⟩

def totalIUC : ReceitaIUC → Cents
  | .aefg t => t
  | .b cc co2 => cc + co2
  | .cd t => t

/-- The two shares exhaust the tax: no revenue is left without an owner or given twice. -/
theorem quotas_exhaust (r : ReceitaIUC) : quotaMunicipal r + quotaCentral r = 100 * totalIUC r := by
  cases r <;> simp only [quotaMunicipal, quotaCentral, totalIUC, Cents, Centi] at * <;> omega

/-! ## Decreto art. 13 — revocations -/

inductive ActoRevogado
  | lei36_91 | dl371_85 | dl471_88 | dl103A_90 | dl27_93 | dl35_93 | dl40_93 | dl56_93 | dl264_93 | dl143_78 | dl116_94
  deriving DecidableEq, Repr

/-- The provisions that n.º 1 keeps for some months, and any other provision of the same acts. -/
inductive Preceito
  | dl471_88_art2_c | dl35_93_art3_n1_b | dl56_93_art2_n4 | dl264_93_art13_n1_b | dl264_93_art14
  | outro (a : ActoRevogado)
  deriving DecidableEq, Repr

def Preceito.acto : Preceito → ActoRevogado
  | .dl471_88_art2_c => .dl471_88
  | .dl35_93_art3_n1_b => .dl35_93
  | .dl56_93_art2_n4 => .dl56_93
  | .dl264_93_art13_n1_b | .dl264_93_art14 => .dl264_93
  | .outro a => a

/-- Source: Lei 22-A/2007 [decreto] art. 13 n.º 1 e 2 (vigor 1900-01-01). First day on which the provision is no longer in force. Entry into force of the law (1 July 2007) for the acts of n.º 1,
with five provisions kept until 31 December 2007; 1 January 2008 for the two acts of n.º 2. -/
def primeiroDiaSemVigencia : Preceito → Date
  | .outro .dl143_78 | .outro .dl116_94 => ⟨2008, 1, 1⟩
  | .outro _ => ⟨2007, 7, 1⟩
  | _ => ⟨2008, 1, 1⟩

/-- Where a tax benefit relating to the abolished taxes comes from. -/
inductive OrigemBeneficio
  | mantidoNosCodigos
  | dl43_76
  | lei36_91_art3
  | dl292A_2000
  | lei19_2003_art10_n1_f
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Benefits of the abolished taxes are extinguished and do not apply to ISV or IUC,
unless the new codes keep them or they are in one of the four provisions listed. -/
def beneficioExtinto : OrigemBeneficio → Bool
  | .outra => true
  | _ => false

/-- Source: Lei 22-A/2007 [decreto] art. 13 n.º 4 (vigor 1900-01-01). A lasting benefit of the old car tax ("imposto automóvel"), already recognised
under the revoked legislation, stays in force until its own term, on the terms and with the burdens under which it was recognised. -/
def beneficioReconhecidoEmVigor (duradouro impostoAutomovel reconhecidoAoAbrigoDaLeiRevogada : Bool) (termo hoje : Date) : Bool :=
  duradouro && impostoAutomovel && reconhecidoAoAbrigoDaLeiRevogada && decide (hoje ≤ termo)

/-! ## Código do ISV art. 2 — vehicles in scope -/

inductive Destino
  | pessoas | mista | carga
  deriving DecidableEq, Repr

inductive Excluido
  | naoMotorizado
  | exclusivamenteEletrico
  | renovavelNaoCombustivel
  /-- carries sick or injured people and has special equipment for it -/
  | ambulancia
  /-- dedicated to the transport of patients, under the applicable regulations -/
  | transporteDoentes
  deriving DecidableEq, Repr

inductive Categoria
  | ligeiroPassageiros | ligeiroMisto | ligeiroMercadorias | passageirosPesado | autocaravana | motociclo
  deriving DecidableEq, Repr

/-- What article 2 looks at. `lotacao` includes the driver. -/
inductive TipoVeiculo
  | automovel (destino : Destino) (pesoBrutoKg lotacao : Nat)
  /-- built with a living space: at least seats and table, sleeping space, kitchen and food storage -/
  | autocaravana
  /-- motorcycle, tricycle or quadricycle as defined by the Código da Estrada -/
  | motociclo
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 2 n.º 1 (vigor 2021-04-21). Category of a vehicle subject to the tax, or `none` outside it: cars up to 3500 kg
and nine seats for people, people and goods, or goods; passenger cars above 3500 kg with up to nine seats; motorhomes; motorcycles. -/
def incidencia : TipoVeiculo → Option Categoria
  | .automovel d peso lot =>
    if 9 < lot then none
    else if peso ≤ 3500 then
      some (match d with | .pessoas => .ligeiroPassageiros | .mista => .ligeiroMisto | .carga => .ligeiroMercadorias)
    else if d = .pessoas then some .passageirosPesado
    else none
  | .autocaravana => some .autocaravana
  | .motociclo => some .motociclo

/-- Source: Lei 22-A/2007 [anexo] art. 2 n.º 1 e 2 (vigor 2021-04-21). Taxed when in a category of n.º 1 and in none of the exclusions of n.º 2. -/
def sujeito (v : TipoVeiculo) (exclusao : Option Excluido) : Bool := (incidencia v).isSome && exclusao.isNone

/-- Above 3500 kg only vehicles for people stay in scope: one kilogram takes a goods or mixed-use vehicle out of the tax. -/
theorem above_3500_only_passengers (d : Destino) (peso lot : Nat) (h : 3500 < peso) :
    (incidencia (.automovel d peso lot)).isSome = true ↔ d = .pessoas ∧ lot ≤ 9 := by
  unfold incidencia
  by_cases h9 : 9 < lot
  · simp [h9]
  · have : ¬ peso ≤ 3500 := by omega
    cases d <;> simp [h9, this] <;> omega

/-! ## Art. 7 — tables A and B -/

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 (vigor 2024-01-01). Table A, engine-capacity component, in cents: rate per cm³ times capacity, less the deduction. -/
def ccA (cc : Nat) : Int :=
  if cc ≤ 1000 then 109 * cc - 84903
  else if cc ≤ 1250 then 118 * cc - 85069
  else 561 * cc - 619488

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 (vigor 2024-01-01). Table A, environmental component, petrol, NEDC test, in cents. -/
def co2GasolinaNEDC (g : Nat) : Int :=
  if g ≤ 99 then 462 * g - 42700
  else if g ≤ 115 then 809 * g - 75099
  else if g ≤ 145 then 5256 * g - 590394
  else if g ≤ 175 then 6124 * g - 714017
  else if g ≤ 195 then 15597 * g - 2362727
  else 20565 * g - 3339012

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 (vigor 2024-01-01). Table A, environmental component, diesel, NEDC test, in cents. -/
def co2GasoleoNEDC (g : Nat) : Int :=
  if g ≤ 79 then 578 * g - 43904
  else if g ≤ 95 then 2345 * g - 184858
  else if g ≤ 120 then 7922 * g - 719563
  else if g ≤ 140 then 17573 * g - 1892492
  else if g ≤ 160 then 19543 * g - 2172092
  else 26842 * g - 3344790

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 (vigor 2024-01-01). Table A, environmental component, petrol, WLTP test, in cents. -/
def co2GasolinaWLTP (g : Nat) : Int :=
  if g ≤ 110 then 44 * g - 4302
  else if g ≤ 115 then 110 * g - 11580
  else if g ≤ 120 then 138 * g - 14779
  else if g ≤ 130 then 527 * g - 61917
  else if g ≤ 145 then 638 * g - 76273
  else if g ≤ 175 then 4154 * g - 581956
  else if g ≤ 195 then 5138 * g - 724739
  else if g ≤ 235 then 19301 * g - 3419052
  else 23381 * g - 4191096

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 (vigor 2024-01-01). Table A, environmental component, diesel, WLTP test, in cents. -/
def co2GasoleoWLTP (g : Nat) : Int :=
  if g ≤ 110 then 172 * g - 1150
  else if g ≤ 120 then 1896 * g - 190619
  else if g ≤ 140 then 6504 * g - 736085
  else if g ≤ 150 then 12740 * g - 1608057
  else if g ≤ 160 then 16081 * g - 2117606
  else if g ≤ 170 then 22169 * g - 2922738
  else if g ≤ 190 then 27408 * g - 3698798
  else 28235 * g - 3827132

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 2 (vigor 2024-01-01). Table B, engine capacity only, in cents. -/
def ccB (cc : Nat) : Int :=
  if cc ≤ 1250 then 530 * cc - 333168 else 1258 * cc - 1213847

inductive Ensaio
  | nedc | wltp
  deriving DecidableEq, Repr

inductive GasOuEtanol
  | gpl | gasNatural | bioetanol
  deriving DecidableEq, Repr

/-- Propulsion with its CO2 figure(s) in g/km; for a hybrid, that of its combustion engine as officially approved. -/
inductive Propulsao
  | gasolina (g : Nat)
  | gasoleo (g : Nat)
  /-- exclusively LPG, natural gas or bioethanol -/
  | soGas (f : GasOuEtanol) (g : Nat)
  /-- prepared for biodiesel; `sistemaGasoleo` says whether it is also a diesel propulsion system -/
  | biodiesel (g : Nat) (sistemaGasoleo : Bool)
  /-- LPG or natural gas, and petrol: emissions on gas and on petrol -/
  | gasEGasolina (gGas gGasolina : Nat)
  /-- LPG or natural gas, and diesel: emissions on gas and on diesel -/
  | gasEGasoleo (gGas gGasoleo : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1, 8, 9 e 10 (vigor 2024-01-01). Environmental component of table A in cents: gas-only and bioethanol vehicles
use the petrol rates, biodiesel the diesel rates, dual-fuel vehicles the rates and the emissions of their petrol or diesel system. -/
def componenteAmbiental (e : Ensaio) : Propulsao → Cents
  | .gasolina g | .soGas _ g | .gasEGasolina _ g =>
    match e with | .nedc => co2GasolinaNEDC g | .wltp => co2GasolinaWLTP g
  | .gasoleo g | .biodiesel g _ | .gasEGasoleo _ g =>
    match e with | .nedc => co2GasoleoNEDC g | .wltp => co2GasoleoWLTP g

/-- Emissions that count for the tax (n.º 10: those of the petrol or diesel system). -/
def Propulsao.emissoes : Propulsao → Nat
  | .gasolina g | .gasoleo g | .soGas _ g | .biodiesel g _ | .gasEGasolina _ g | .gasEGasoleo _ g => g

def Propulsao.sistemaGasoleo : Propulsao → Bool
  | .gasoleo _ | .gasEGasoleo _ _ => true
  | .biodiesel _ s => s
  | _ => false

def Propulsao.usaGasolinaOuGasoleo : Propulsao → Bool
  | .gasolina _ | .gasoleo _ | .gasEGasolina _ _ | .gasEGasoleo _ _ => true
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 5 (vigor 2024-01-01). The capacity of a Wankel engine counts double. -/
def cilindradaFiscal (wankel : Bool) (nominal : Nat) : Nat := if wankel then 2 * nominal else nominal

theorem mono_of_step (f : Nat → Int) (hs : ∀ n, f n ≤ f (n + 1)) {x y : Nat} (h : x ≤ y) : f x ≤ f y := by
  induction h with
  | refl => exact Int.le_refl _
  | step _ ih => exact Int.le_trans ih (hs _)

/-- One step of a bracket table: enough to compare within each bracket and at its limit. -/
theorem ite_step {n k : Nat} {a b u v : Int} (hab : a ≤ b) (hk : n = k → a ≤ v) (huv : u ≤ v) :
    (if n ≤ k then a else u) ≤ (if n + 1 ≤ k then b else v) := by
  split <;> split
  · exact hab
  · exact hk (by omega)
  · omega
  · exact huv

/-- No component ever falls when capacity or emissions rise, also across bracket limits. -/
theorem components_mono {x y : Nat} (h : x ≤ y) :
    ccA x ≤ ccA y ∧ ccB x ≤ ccB y ∧ co2GasolinaNEDC x ≤ co2GasolinaNEDC y ∧ co2GasoleoNEDC x ≤ co2GasoleoNEDC y ∧
    co2GasolinaWLTP x ≤ co2GasolinaWLTP y ∧ co2GasoleoWLTP x ≤ co2GasoleoWLTP y := by
  refine ⟨mono_of_step _ ?_ h, mono_of_step _ ?_ h, mono_of_step _ ?_ h, mono_of_step _ ?_ h, mono_of_step _ ?_ h,
    mono_of_step _ ?_ h⟩ <;> intro n
  · unfold ccA
    iterate 2 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega
  · unfold ccB
    iterate 1 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega
  · unfold co2GasolinaNEDC
    iterate 5 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega
  · unfold co2GasoleoNEDC
    iterate 5 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega
  · unfold co2GasolinaWLTP
    iterate 8 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega
  · unfold co2GasoleoWLTP
    iterate 7 refine ite_step (by omega) (by intro e; subst e; decide) ?_
    omega

/-- Exactly when the environmental component is the "resultado negativo" that n.º 4 deducts from the capacity component. -/
theorem environmental_negative_iff (g : Nat) :
    (co2GasolinaNEDC g < 0 ↔ g ≤ 92) ∧ (co2GasoleoNEDC g < 0 ↔ g ≤ 75) ∧
    (co2GasolinaWLTP g < 0 ↔ g ≤ 97) ∧ (co2GasoleoWLTP g < 0 ↔ g ≤ 6) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold co2GasolinaNEDC; repeat' split
    all_goals omega
  · unfold co2GasoleoNEDC; repeat' split
    all_goals omega
  · unfold co2GasolinaWLTP; repeat' split
    all_goals omega
  · unfold co2GasoleoWLTP; repeat' split
    all_goals omega

/-- The capacity components are also negative for small engines, a case n.º 4 does not mention; its 100 € minimum covers it. -/
theorem capacity_negative_iff (cc : Nat) : (ccA cc < 0 ↔ cc ≤ 778) ∧ (ccB cc < 0 ↔ cc ≤ 628) := by
  refine ⟨?_, ?_⟩
  · unfold ccA; repeat' split
    all_goals omega
  · unfold ccB; split <;> omega

/-- The brackets do not join up. One more cm³ after 1250 costs 198,92 € in table A, where the rate is 5,61 €; one more gram
after 235 g/km (petrol, WLTP) costs 2101,37 €, where the rate is 233,81 €. -/
theorem bracket_cliffs :
    ccA 1251 - ccA 1250 = 19892 ∧ co2GasolinaWLTP 236 - co2GasolinaWLTP 235 = 210137 ∧
    co2GasoleoWLTP 161 - co2GasoleoWLTP 160 = 191117 := by decide

/-! ## Arts. 7 to 9 — which table and which percentage -/

inductive Tabela
  | A | B
  deriving DecidableEq, Repr

/-- A table and the percentage of it that is due. -/
structure Regra where
  tabela : Tabela
  pct : Nat
  deriving DecidableEq, Repr

/-- Electric side of a hybrid. -/
structure Hibrido where
  /-- battery can be charged from the electricity grid -/
  plugIn : Bool
  autonomiaKm : Nat
  /-- approved under the "Euro 6e-bis" emission standard, Regulation (EU) 2023/443 -/
  euro6eBis : Bool
  deriving DecidableEq, Repr

inductive Caixa
  | fechada | aberta | semCaixa
  deriving DecidableEq, Repr

/-- The load area, for the vehicles that have one. -/
structure Carga where
  caixa : Caixa
  alturaInteriorCm : Nat
  comprimentoCm : Nat
  /-- inner height measured from a floor that is continuous -/
  estradoContinuo : Bool
  /-- fixed partition, parallel to the last row of seats, fully separating people from goods -/
  anteparaInamovivel : Bool
  cabinaIntegradaNaCarrocaria : Bool
  deriving DecidableEq, Repr

inductive Especie
  | passageiros
  | misto (c : Carga)
  | mercadorias (c : Carga)
  | autocaravana
  deriving DecidableEq, Repr

/-- A car subject to the tax (article 2). `lotacao` includes the driver. -/
structure Veiculo where
  especie : Especie
  pesoBrutoKg : Nat
  lotacao : Nat
  /-- four-wheel drive, permanent or adaptable -/
  quatroRodas : Bool
  cilindradaNominal : Nat
  wankel : Bool
  ensaio : Ensaio
  propulsao : Propulsao
  hibrido : Option Hibrido
  /-- particles in the certificate of conformity or, failing that, the technical approval, in millionths of g/km -/
  particulas : Option Nat
  /-- registered in another Member State, and when -/
  matriculaOutroEstado : Option Date
  deriving DecidableEq, Repr

def Veiculo.cilindrada (v : Veiculo) : Nat := cilindradaFiscal v.wankel v.cilindradaNominal

/-- "Ligeiro": up to 3500 kg and nine seats, as in article 2. -/
def Veiculo.ligeiro (v : Veiculo) : Bool := decide (v.pesoBrutoKg ≤ 3500) && decide (v.lotacao ≤ 9)

def Veiculo.ligeiroPassageiros (v : Veiculo) : Bool := decide (v.especie = .passageiros) && v.ligeiro

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 1 a) (vigor 2026-01-01). 60 %: light passenger hybrid (electric or solar, and petrol or diesel) with electric range
above 50 km and official emissions below 50 g/km. -/
def art8_1a (v : Veiculo) : Bool :=
  v.ligeiroPassageiros && v.propulsao.usaGasolinaOuGasoleo &&
  match v.hibrido with
  | some h => decide (50 < h.autonomiaKm) && decide (v.propulsao.emissoes < 50)
  | none => false

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 1 b) (vigor 2026-01-01). 40 %: light mixed-use vehicle above 2500 kg, at least seven seats, not four-wheel drive. -/
def art8_1b (v : Veiculo) : Bool :=
  match v.especie with
  | .misto _ => v.ligeiro && decide (2500 < v.pesoBrutoKg) && decide (7 ≤ v.lotacao) && !v.quatroRodas
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 1 c) (vigor 2026-01-01). 40 %: light passenger car that uses only natural gas as fuel. -/
def art8_1c (v : Veiculo) : Bool :=
  v.ligeiroPassageiros &&
  match v.propulsao with
  | .soGas .gasNatural _ => true
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 1 d) (vigor 2026-01-01). 25 %: light passenger plug-in hybrid with at least 50 km of electric range and official emissions
below 50 g/km, or below 80 g/km if approved under "Euro 6e-bis". -/
def art8_1d (v : Veiculo) : Bool :=
  v.ligeiroPassageiros &&
  match v.hibrido with
  | some h => h.plugIn && decide (50 ≤ h.autonomiaKm) && decide (v.propulsao.emissoes < if h.euro6eBis then 80 else 50)
  | none => false

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 1 e) (vigor 2026-01-01). 25 %: light passenger plug-in hybrid registered in another Member State from 1 January 2015 to
31 December 2020, with at least 25 km of electric range and no emission limit. -/
def art8_1e (v : Veiculo) : Bool :=
  v.ligeiroPassageiros &&
  match v.hibrido, v.matriculaOutroEstado with
  | some h, some d => h.plugIn && decide (25 ≤ h.autonomiaKm) && decide ((⟨2015, 1, 1⟩ : Date) ≤ d) && decide (d ≤ ⟨2020, 12, 31⟩)
  | _, _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 8 n.º 3 (vigor 2026-01-01). 50 % of table B: light goods vehicle with open or no box, more than three seats, four-wheel drive. -/
def art8_3 (v : Veiculo) : Bool :=
  match v.especie with
  | .mercadorias c => v.ligeiro && decide (c.caixa ≠ .fechada) && decide (3 < v.lotacao) && v.quatroRodas
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 2 a) e b) (vigor 2024-01-01). 100 % of table B: light goods vehicle with closed box and up to three seats whose box is
lower than 120 cm inside, or which has four-wheel drive. -/
def art7_2ab (v : Veiculo) : Bool :=
  match v.especie with
  | .mercadorias c => v.ligeiro && decide (c.caixa = .fechada) && decide (v.lotacao ≤ 3) && (decide (c.alturaInteriorCm < 120) || v.quatroRodas)
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 9 n.º 1 a) (vigor 2024-01-01). 15 % of table B: light mixed-use vehicle above 2300 kg, load box at least 145 cm long and 130 cm high
from a continuous floor, fixed partition behind the last seats, not four-wheel drive. -/
def art9_1a (v : Veiculo) : Bool :=
  match v.especie with
  | .misto c => v.ligeiro && decide (2300 < v.pesoBrutoKg) && decide (145 ≤ c.comprimentoCm) && decide (130 ≤ c.alturaInteriorCm) &&
      c.estradoContinuo && c.anteparaInamovivel && !v.quatroRodas
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 9 n.º 1 b) (vigor 2024-01-01). 15 % of table B: light goods vehicle with open or no box, more than three seats, not four-wheel drive. -/
def art9_1b (v : Veiculo) : Bool :=
  match v.especie with
  | .mercadorias c => v.ligeiro && decide (c.caixa ≠ .fechada) && decide (3 < v.lotacao) && !v.quatroRodas
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 9 n.º 1 d) (vigor 2024-01-01). 15 % of table B: light goods vehicle with closed box, cab not integrated in the body, gross weight of
exactly 3500 kg, more than three seats, not four-wheel drive. -/
def art9_1d (v : Veiculo) : Bool :=
  match v.especie with
  | .mercadorias c => v.ligeiro && decide (c.caixa = .fechada) && !c.cabinaIntegradaNaCarrocaria && decide (v.pesoBrutoKg = 3500) &&
      decide (3 < v.lotacao) && !v.quatroRodas
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 9 n.º 2 (vigor 2024-01-01). 10 % of table B: any other light goods vehicle with up to three seats, that is, one not covered by article 7 n.º 2. -/
def art9_2 (v : Veiculo) : Bool :=
  match v.especie with
  | .mercadorias _ => v.ligeiro && decide (v.lotacao ≤ 3) && !art7_2ab v
  | _ => false

/-- Source: Lei 22-A/2007 [anexo] art. 9 n.º 3 (vigor 2024-01-01); art. 7 n.º 2 e) (vigor 2024-01-01). Percentage of table B for a motorhome, by the date on which the tax falls due:
40 % from 2024, 60 % from 2025, 80 % from 2026, 100 % from 2027. `none` before 2024, when an earlier wording applied. -/
def pctAutocaravana (d : Date) : Option Nat :=
  if d < ⟨2024, 1, 1⟩ then none
  else if d < ⟨2025, 1, 1⟩ then some 40
  else if d < ⟨2026, 1, 1⟩ then some 60
  else if d < ⟨2027, 1, 1⟩ then some 80
  else some 100

/-- Reduced, intermediate and full-table-B rules whose conditions a car meets (motorhomes apart). -/
def regrasEspeciais (v : Veiculo) : List Regra :=
  (if art8_1a v then [⟨.A, 60⟩] else []) ++ (if art8_1b v then [⟨.A, 40⟩] else []) ++
  (if art8_1c v then [⟨.A, 40⟩] else []) ++ (if art8_1d v then [⟨.A, 25⟩] else []) ++
  (if art8_1e v then [⟨.A, 25⟩] else []) ++ (if art8_3 v then [⟨.B, 50⟩] else []) ++
  (if art7_2ab v then [⟨.B, 100⟩] else []) ++ (if art9_1a v then [⟨.B, 15⟩] else []) ++
  (if art9_1b v then [⟨.B, 15⟩] else []) ++ (if art9_1d v then [⟨.B, 15⟩] else []) ++
  (if art9_2 v then [⟨.B, 10⟩] else [])

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1 e 2 (vigor 2024-01-01); art. 8 (vigor 2026-01-01); art. 9 (vigor 2024-01-01). All the rates a car qualifies for on the date the tax falls due.
Table A in full when no other rule applies: n.º 1 a) for passenger cars, and for mixed-use and goods vehicles the alínea b) missing from the DB
text (see the header). More than one entry means that the Code does not say which to use. -/
def regras (v : Veiculo) (d : Date) : List Regra :=
  if v.especie = .autocaravana then (pctAutocaravana d).toList.map (⟨.B, ·⟩)
  else if regrasEspeciais v = [] then [⟨.A, 100⟩]
  else regrasEspeciais v

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 3 (vigor 2024-01-01). Surcharge in cents for light vehicles with a diesel propulsion system: 500 €, or 250 € for the goods vehicles of
article 9 n.º 2; none if the certificate or approval shows particle emissions below 0,001 g/km. -/
def agravamento (v : Veiculo) : Cents :=
  if !v.ligeiro || !v.propulsao.sistemaGasoleo then 0
  else if (match v.particulas with | some p => decide (p < 1000) | none => false) then 0
  else if art9_2 v then 25000 else 50000

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 1, 2 e 4 (vigor 2024-01-01). Tax of the table in cents. In table A a negative environmental component is deducted from the capacity component. -/
def impostoTabela (v : Veiculo) : Tabela → Cents
  | .A => ccA v.cilindrada + componenteAmbiental v.ensaio v.propulsao
  | .B => ccB v.cilindrada

/-- Tax under one rule, with the surcharge and before the 100 € minimum. -/
def impostoBruto (v : Veiculo) (r : Regra) : Centi := r.pct * impostoTabela v r.tabela + 100 * agravamento v

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 3 e 4 (vigor 2024-01-01). Tax to pay on a new car under one rule: percentage of the table plus surcharge, never below 100 €. -/
def impostoNovo (v : Veiculo) (r : Regra) : Centi := max 1000000 (impostoBruto v r)

/-- Source: Lei 22-A/2007 [anexo] art. 7 n.º 6 (vigor 2024-01-01). Tax on a transformation, engine change or chassis change of article 5 n.º 2 b): the tax on the vehicle after the
operation, given its time of use, less the tax first paid; the whole tax for a change of chassis. -/
def impostoTransformacao (mudancaChassis : Bool) (impostoDepois impostoOriginario : Centi) : Centi :=
  if mudancaChassis then impostoDepois else impostoDepois - impostoOriginario

/-- A goods vehicle always qualifies for exactly one rate: the alíneas of articles 7, 8 and 9 neither overlap nor leave a gap for it
(once the residual alínea b) of article 7 n.º 1 is put back). -/
theorem goods_exactly_one_rule (v : Veiculo) (c : Carga) (d : Date) (h : v.especie = .mercadorias c) :
    (regras v d).length = 1 := by
  have hl : v.lotacao ≤ 3 ∨ 3 < v.lotacao := by omega
  rcases hl with hl | hl
  · have h1 : ¬ 3 < v.lotacao := by omega
    cases hc : c.caixa <;> cases hq : v.quatroRodas <;> cases hg : v.ligeiro <;>
      by_cases ha : c.alturaInteriorCm < 120 <;>
      simp [regras, regrasEspeciais, art8_1a, art8_1b, art8_1c, art8_1d, art8_1e, art8_3, art7_2ab, art9_1a, art9_1b, art9_1d, art9_2,
        Veiculo.ligeiroPassageiros, h, hc, hq, hg, hl, h1, ha]
  · have h1 : ¬ v.lotacao ≤ 3 := by omega
    cases hc : c.caixa <;> cases hq : v.quatroRodas <;> cases hg : v.ligeiro <;> cases hi : c.cabinaIntegradaNaCarrocaria <;>
      by_cases ha : v.pesoBrutoKg = 3500 <;>
      simp [regras, regrasEspeciais, art8_1a, art8_1b, art8_1c, art8_1d, art8_1e, art8_3, art7_2ab, art9_1a, art9_1b, art9_1d, art9_2,
        Veiculo.ligeiroPassageiros, h, hc, hq, hg, hl, h1, ha, hi]

/-- Every plug-in hybrid that meets article 8 n.º 1 a) (60 %) also meets d) (25 %). -/
theorem art8_hybrid_overlap (v : Veiculo) (h : Hibrido) (hv : v.hibrido = some h) (hp : h.plugIn = true)
    (ha : art8_1a v = true) : art8_1d v = true := by
  simp only [art8_1a, art8_1d, hv, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨h1, _⟩, h3, h4⟩ := ha
  refine ⟨h1, ⟨hp, by omega⟩, ?_⟩
  split <;> omega

/-- So alínea a) is the only hybrid rule met exactly when the battery cannot be charged from the grid. -/
theorem art8_a_rarely_alone (v : Veiculo) (h : Hibrido) (hv : v.hibrido = some h) (ha : art8_1a v = true) :
    (art8_1d v = false ∧ art8_1e v = false) ↔ h.plugIn = false := by
  constructor
  · intro ⟨hd, _⟩
    cases hp : h.plugIn
    · rfl
    · rw [art8_hybrid_overlap v h hv hp ha] at hd; cases hd
  · intro hp
    constructor
    · simp [art8_1d, hv, hp]
    · cases hm : v.matriculaOutroEstado <;> simp [art8_1e, hv, hp, hm]

/-- A van-like mixed-use vehicle: 3000 kg, eight seats, 2000 cm³ diesel, 180 g/km (WLTP), high and long load box. -/
def carrinhaMista : Veiculo where
  especie := .misto ⟨.fechada, 135, 150, true, true, true⟩
  pesoBrutoKg := 3000
  lotacao := 8
  quatroRodas := false
  cilindradaNominal := 2000
  wankel := false
  ensaio := .wltp
  propulsao := .gasoleo 180
  hibrido := none
  particulas := some 500
  matriculaOutroEstado := none

/-- Finding (depends on reading the alíneas as independent rules): a mixed-use vehicle can meet articles 8 n.º 1 b) and
9 n.º 1 a) at once. Here the choice is between 6948,62 € and 1953,23 € (amounts in 1/100 cent). -/
theorem mixed_overlap :
    regras carrinhaMista ⟨2026, 6, 1⟩ = [⟨.A, 40⟩, ⟨.B, 15⟩] ∧
    impostoNovo carrinhaMista ⟨.A, 40⟩ = 69486160 ∧ impostoNovo carrinhaMista ⟨.B, 15⟩ = 19532295 := by decide +kernel

/-- Neither rule contains the other: dropping the partition meets only article 8 n.º 1 b); a lighter two-seat vehicle meets only
article 9 n.º 1 a). -/
theorem mixed_overlap_proper :
    let semAntepara : Veiculo := { carrinhaMista with especie := .misto ⟨.fechada, 135, 150, true, false, true⟩ }
    let leve : Veiculo := { carrinhaMista with pesoBrutoKg := 2400, lotacao := 2 }
    art8_1b semAntepara = true ∧ art9_1a semAntepara = false ∧ art8_1b leve = false ∧ art9_1a leve = true := by
  decide

/-- For a goods vehicle at 10 % of table B with no surcharge, the 100 € minimum replaces the table up to 817 cm³. -/
theorem minimum_binds_10pct_iff (cc : Nat) : 10 * ccB cc < 1000000 ↔ cc ≤ 817 := by
  unfold ccB; split <;> omega

/-! ## Art. 10 — motorcycles, tricycles and quadricycles -/

/-- Source: Lei 22-A/2007 [anexo] art. 10 (vigor 2024-01-01). Table C, fixed amount in cents by engine capacity; the table starts at 120 cm³, so it gives no amount (`none`) below it. -/
def tabelaC (cc : Nat) : Option Cents :=
  if cc < 120 then none
  else if cc ≤ 250 then some 7378
  else if cc ≤ 350 then some 9163
  else if cc ≤ 500 then some 12257
  else if cc ≤ 750 then some 18445
  else some 24514

/-! ## Art. 11 — used vehicles with a registration of another Member State -/

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 1 e 2 (vigor 2025-01-01). Table D, reduction in per cent. Time of use runs from the first registration (`primeira`) to the end of the
period for filing the DAV (`fimPrazoDAV`). -/
def reducaoTabelaD (primeira fimPrazoDAV : Date) : Nat :=
  if fimPrazoDAV ≤ addYears primeira 1 then 10
  else if fimPrazoDAV ≤ addYears primeira 2 then 20
  else if fimPrazoDAV ≤ addYears primeira 3 then 28
  else if fimPrazoDAV ≤ addYears primeira 4 then 35
  else if fimPrazoDAV ≤ addYears primeira 5 then 43
  else if fimPrazoDAV ≤ addYears primeira 6 then 52
  else if fimPrazoDAV ≤ addYears primeira 7 then 60
  else if fimPrazoDAV ≤ addYears primeira 8 then 65
  else if fimPrazoDAV ≤ addYears primeira 9 then 70
  else if fimPrazoDAV ≤ addYears primeira 10 then 75
  else 80

/-- The 100 € minimum of article 7 n.º 4 on a fraction with positive denominator. -/
def comMinimo (x : Frac) : Frac := ⟨max (1000000 * x.den) x.num, x.den⟩

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 1 (vigor 2025-01-01). Provisional assessment of a used car, only for a vehicle with a definitive registration of another Member State (`none` otherwise): the tax of its
table with the diesel surcharge, less the table D reduction, never below 100 €. -/
def liquidacaoProvisoria (matriculaDefinitivaOutroEstado : Bool) (v : Veiculo) (r : Regra) (primeira fimPrazoDAV : Date) : Option Frac :=
  if matriculaDefinitivaOutroEstado then
    some (comMinimo ⟨(100 - (reducaoTabelaD primeira fimPrazoDAV : Int)) * impostoBruto v r, 100⟩)
  else none

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 1 (vigor 2025-01-01). Provisional assessment of a used motorcycle, in 1/100 cent: table C less the table D reduction. -/
def liquidacaoProvisoriaMoto (cc : Nat) (primeira fimPrazoDAV : Date) : Option Centi :=
  (tabelaC cc).map fun t => (100 - (reducaoTabelaD primeira fimPrazoDAV : Int)) * t

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 3 (vigor 2025-01-01). Y of the formula: the tax on the capacity component, with the table and rate that apply to the vehicle. -/
def parcelaY (v : Veiculo) (r : Regra) : Centi :=
  match r.tabela with
  | .A => r.pct * ccA v.cilindrada
  | .B => r.pct * ccB v.cilindrada

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 3 (vigor 2025-01-01). C of the formula, "custo de impacte ambiental", for vehicles subject to table A: the environmental component of that
table and the diesel surcharge. -/
def parcelaC (v : Veiculo) (r : Regra) : Centi :=
  match r.tabela with
  | .A => 100 * (componenteAmbiental v.ensaio v.propulsao + agravamento v)
  | .B => 0

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 3 (vigor 2025-01-01). ISV = (V/VR) × Y + (1 − U/UR) × C over the common denominator VR × UR. `V` commercial value, `VR` retail price in the year
of first registration, `U` days of use, `UR` average days of use of the end-of-life vehicles scrapped in the three calendar years before the DAV.
For a motorcycle, Y is the table C amount and C is zero. -/
def formulaUsados (V VR U UR Y C : Int) : Frac := ⟨V * UR * Y + (UR - U) * VR * C, VR * UR⟩

/-- Source: Lei 22-A/2007 [anexo] art. 11 n.º 3 e 4 (vigor 2025-01-01). Final assessment. The formula is used if the taxpayer asked for it by the end of the period for payment (10 working days from
the notice, article 27 n.º 1); otherwise the taxpayer is presumed to accept the table D assessment as final. The 100 € minimum holds for tables A and B, not for
table C (`motociclo`). -/
def liquidacaoDefinitiva (w : Nat → Bool) (motociclo : Bool) (notificacao : Nat) (pedido : Option Nat) (provisoria formula : Frac) : Frac :=
  match pedido with
  | some p => if withinWD w notificacao 10 p then (if motociclo then formula else comMinimo formula) else provisoria
  | none => provisoria

theorem ite_mono_const {x y k c u v : Nat} (h : x ≤ y) (hv : c ≤ v) (huv : u ≤ v) :
    (if x ≤ k then c else u) ≤ (if y ≤ k then c else v) := by
  split <;> split <;> omega

theorem le_ite {p : Prop} [Decidable p] {c a v : Nat} (ha : c ≤ a) (hv : c ≤ v) : c ≤ if p then a else v := by
  split <;> assumption

theorem brackets_mono (k1 k2 k3 k4 k5 k6 k7 k8 k9 k10 x y : Nat) (h : x ≤ y) :
    (if x ≤ k1 then 10 else if x ≤ k2 then 20 else if x ≤ k3 then 28 else if x ≤ k4 then 35 else if x ≤ k5 then 43 else if x ≤ k6 then 52 else if x ≤ k7 then 60 else if x ≤ k8 then 65 else if x ≤ k9 then 70 else if x ≤ k10 then 75 else 80 : Nat) ≤
    (if y ≤ k1 then 10 else if y ≤ k2 then 20 else if y ≤ k3 then 28 else if y ≤ k4 then 35 else if y ≤ k5 then 43 else if y ≤ k6 then 52 else if y ≤ k7 then 60 else if y ≤ k8 then 65 else if y ≤ k9 then 70 else if y ≤ k10 then 75 else 80 : Nat) := by
  iterate 10 (refine ite_mono_const h ?_ ?_; · repeat' (first | decide | refine le_ite (by decide) ?_))
  exact Nat.le_refl _

/-- Table D has no step back: a vehicle declared later never gets a smaller reduction. -/
theorem reducaoTabelaD_mono (p : Date) {a b : Date} (h : a ≤ b) : reducaoTabelaD p a ≤ reducaoTabelaD p b :=
  brackets_mono (addYears p 1).key (addYears p 2).key (addYears p 3).key (addYears p 4).key (addYears p 5).key (addYears p 6).key (addYears p 7).key (addYears p 8).key (addYears p 9).key (addYears p 10).key a.key b.key h

/-- Without a lower limit on (1 − U/UR), a vehicle used for longer than the average UR gets its environmental cost subtracted: the
formula falls below its capacity part alone. The 100 € minimum is the only limit. -/
theorem formula_negative_environmental_part (V VR U UR Y C : Int) (hu : UR < U) (hv : 0 < VR) (hc : 0 < C) :
    (formulaUsados V VR U UR Y C).num < V * UR * Y := by
  have : 0 < (U - UR) * VR * C := Int.mul_pos (Int.mul_pos (by omega) hv) hc
  have e : (UR - U) * VR * C = -((U - UR) * VR * C) := by
    rw [← Int.neg_mul, ← Int.neg_mul, Int.neg_sub]
  simp only [formulaUsados, e]; omega

/-! ## Arts. 12 to 15 — registered and recognised operators -/

inductive Operador
  | registado | reconhecido
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 12 n.º 2 b) (vigor 2014-01-01); art. 15 n.º 3 (vigor 2014-01-01). Last day on which a vehicle may be held under suspension of the tax: at most three years after the DAV was filed, for registered and for recognised operators. -/
def fimSuspensao (dav : Date) : Date := addYears dav 3

/-- Source: Lei 22-A/2007 [anexo] art. 12 n.º 2 c) (vigor 2014-01-01). A registered operator may sell a vehicle still under suspension only if it is new and the buyer is a registered operator. -/
def podeAlienarEmSuspensao (veiculoNovo : Bool) (comprador : Option Operador) : Bool :=
  veiculoNovo && decide (comprador = some .registado)

/-- Source: Lei 22-A/2007 [anexo] art. 12 n.º 3 a) (vigor 2014-01-01); art. 15 n.º 3 (vigor 2014-01-01). A change of managers or directors, or of any condition for the status, must be reported within 30 days. -/
def comunicacaoTempestiva (alteracao comunicacao : Nat) : Prop := withinDays alteracao 30 comunicacao

inductive TipoCondenacao
  | crimeTributario
  /-- tax offence, with the coima by which it is punishable, in cents -/
  | contraOrdenacao (coimaAplicavel : Cents)
  deriving DecidableEq, Repr

structure Condenacao where
  tipo : TipoCondenacao
  data : Date
  deriving DecidableEq, Repr

/-- Application for the status of registered operator. -/
structure Requerente where
  /-- trade in taxable vehicles is the main activity -/
  comercioAtividadePrincipal : Bool
  /-- trades only in motorcycles -/
  soMotociclos : Bool
  /-- domiciled and active in an autonomous region -/
  regiaoAutonoma : Bool
  capitalSocial : Cents
  /-- taxable vehicles, new and unregistered, brought in per calendar year -/
  veiculosAno : Nat
  /-- yearly sales in this sector -/
  vendasAno : Cents
  /-- tax debts to the State under coercive collection -/
  dividaCoerciva : Bool
  /-- pending objection, court challenge, appeal, opposition, or payment in instalments with security -/
  dividaContestadaOuGarantida : Bool
  condenacoes : List Condenacao
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 13 n.º 1 b) e n.º 2 (vigor 1900-01-01). Minimum share capital in cents: 50 000 €, or 25 000 € for motorcycle-only traders; half in the autonomous regions. -/
def capitalMinimo (soMotociclos regiaoAutonoma : Bool) : Cents :=
  (if soMotociclos then 2500000 else 5000000) / (if regiaoAutonoma then 2 else 1)

/-- Source: Lei 22-A/2007 [anexo] art. 13 n.º 1 c) e n.º 2 (vigor 1900-01-01). More than 50 vehicles a year or yearly sales of at least 2 000 000 €; 20 vehicles or 1 000 000 € for motorcycle-only traders;
half in the autonomous regions. -/
def volumeSuficiente (r : Requerente) : Bool :=
  let f : Nat := if r.regiaoAutonoma then 2 else 1
  decide ((if r.soMotociclos then 20 else 50) < f * r.veiculosAno) ||
  decide ((if r.soMotociclos then 100000000 else 200000000) ≤ (f : Int) * r.vendasAno)

/-- Source: Lei 22-A/2007 [anexo] art. 13 n.º 1 a), d) e e) (vigor 1900-01-01). Conditions on activity and conduct: main activity in the trade; no tax debt under coercive collection unless contested or
guaranteed; no conviction in the last five years for a tax crime or for a tax offence punishable with a coima of 5000 € or more. -/
def requisitosIdoneidade (r : Requerente) (pedido : Date) : Bool :=
  r.comercioAtividadePrincipal && (!r.dividaCoerciva || r.dividaContestadaOuGarantida) &&
  r.condenacoes.all fun c =>
    decide (addYears c.data 5 < pedido) ||
    (match c.tipo with | .crimeTributario => false | .contraOrdenacao x => decide (x < 500000))

/-- Source: Lei 22-A/2007 [anexo] art. 13 n.º 1 (vigor 1900-01-01). All conditions for the authorisation of a registered operator. -/
def podeSerRegistado (r : Requerente) (pedido : Date) : Bool :=
  requisitosIdoneidade r pedido && decide (capitalMinimo r.soMotociclos r.regiaoAutonoma ≤ r.capitalSocial) && volumeSuficiente r

/-- Source: Lei 22-A/2007 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Documents of the application; the articles of association only for a commercial company. -/
def pedidoInstruido (certidaoRegisto sociedadeComercial pactoSocial localArmazenagem : Bool) : Bool :=
  certidaoRegisto && (!sociedadeComercial || pactoSocial) && localArmazenagem

/-- Source: Lei 22-A/2007 [anexo] art. 15 n.º 1 e 2 (vigor 2014-01-01). Recognised operator: regular trade in and admission or import of taxable vehicles, the conditions of article 13 except capital and volume,
and not meeting the conditions for a registered operator. -/
def podeSerReconhecido (r : Requerente) (comercioEAdmissaoHabituais : Bool) (pedido : Date) : Bool :=
  comercioEAdmissaoHabituais && requisitosIdoneidade r pedido && !podeSerRegistado r pedido

/-- Source: Lei 22-A/2007 [anexo] art. 14 n.º 1 (vigor 1900-01-01); art. 15 n.º 3 (vigor 2014-01-01). The status may be withdrawn at the holder's reasoned request, or by the director-general on proof of a serious
breach of the duties of the Code or its complementary rules, after a prior hearing (n.º 2). -/
def podeSerRevogada (pedidoFundamentado incumprimentoGraveComprovado audicaoPrevia : Bool) : Bool :=
  pedidoFundamentado || (incumprimentoGraveComprovado && audicaoPrevia)

/-- Source: Lei 22-A/2007 [anexo] art. 14 n.º 2 e 3 (vigor 1900-01-01). Day number on which the withdrawal takes effect: 30 days after the registered letter is received, or at once when the vehicles are seized and the
withdrawal is due to a tax offence. -/
def efeitoRevogacao (rececao : Nat) (apreensaoPorInfracao : Bool) : Nat := if apreensaoPorInfracao then rececao else rececao + 30

/-- Source: Lei 22-A/2007 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Within the 30 days the vehicles held under suspension must be given a fiscal destination, unless their seizure was ordered. -/
def destinoFiscalCumprido (rececao : Nat) (apreensaoDeterminada : Bool) (destino : Option Nat) : Prop :=
  apreensaoDeterminada = true ∨ ∃ d, destino = some d ∧ withinDays rececao 30 d

/-! ## Arts. 18 to 20 — the customs vehicle declaration (DAV) -/

/-- Source: Lei 22-A/2007 [anexo] art. 18 n.º 1 (vigor 2017-07-01); art. 19 n.º 1 (vigor 2017-07-01). Registered and recognised operators file the DAV within 20 working days after the taxable event. -/
def davOperadorTempestiva (w : Nat → Bool) (factoGerador dav : Nat) : Prop := withinWD w factoGerador 20 dav

/-- What may end the suspension. -/
inductive Apuramento
  | pedidoIntroducaoConsumo | expedicao | exportacao | outroRegimeFiscal
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 18 n.º 2 (vigor 2017-07-01); art. 19 n.º 2 (vigor 2017-07-01). Illegal introduction into consumption as of `hoje`: the three years after the DAV are over and by their end there was
no request for introduction, expedition, export or other fiscal regime. -/
def introducaoIlegalPorCaducidade (dav hoje : Date) (apuramento : Option (Apuramento × Date)) : Bool :=
  decide (fimSuspensao dav < hoje) &&
  match apuramento with
  | some (_, d) => decide (fimSuspensao dav < d)
  | none => true

/-- Source: Lei 22-A/2007 [anexo] art. 18 n.º 3 (vigor 2017-07-01); art. 19 n.º 3 (vigor 2017-07-01). While the suspension lasts, taking a used vehicle out of the storage place without express customs authorisation is
illegal introduction into consumption. -/
def saidaIlegal (usado emSuspensao saiuDoArmazem autorizacaoExpressa : Bool) : Bool :=
  usado && emSuspensao && saiuDoArmazem && !autorizacaoExpressa

/-- Why a private person, or anyone who is not an operator, must file a DAV. -/
inductive MotivoDAV
  /-- entry of the vehicle into national territory -/
  | entrada
  /-- transformation, change of chassis or of engine (article 5 n.º 2 b)) -/
  | transformacao
  /-- end of temporary admission or import, with a choice to introduce the vehicle into consumption -/
  | fimRegimeTemporario
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 20 n.º 1 (vigor 2024-01-01). Working days a private person has to file the DAV: 20 after entry or transformation, 10 after the end of a temporary regime. -/
def prazoDAVParticular : MotivoDAV → Nat
  | .entrada | .transformacao => 20
  | .fimRegimeTemporario => 10

/-- Source: Lei 22-A/2007 [anexo] art. 20 n.º 1 (vigor 2024-01-01). The DAV of a private person is filed in time. -/
def davParticularTempestiva (w : Nat → Bool) (m : MotivoDAV) (inicio dav : Nat) : Prop := withinWD w inicio (prazoDAVParticular m) dav

inductive Documento
  | certificadoMatriculaEstrangeiro | faturaComercial | declaracaoVenda | certificadoConformidade | documentoTransporte
  | reciboTransporte | medicaoCO2
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 20 n.º 2 e 3 (vigor 2024-01-01); art. 18 n.º 5 (vigor 2017-07-01); art. 19 n.º 4 (vigor 2017-07-01). Documents that go with the DAV, also for used vehicles introduced by operators. A declaration of sale
stands for the invoice when the seller is a private person; transport papers if the vehicle did not come under its own power; a CO2 measurement if the
certificate of conformity lacks the figure; no certificate if a national approval number (`numeroHomologacaoIMT`) with the tax elements is given. -/
def documentosDAV (compraAParticular peloProprioMeio co2NoCertificado numeroHomologacaoIMT : Bool) : List Documento :=
  [.certificadoMatriculaEstrangeiro] ++
  [if compraAParticular then .declaracaoVenda else .faturaComercial] ++
  (if numeroHomologacaoIMT then [] else [.certificadoConformidade]) ++
  (if peloProprioMeio then [] else [.documentoTransporte, .reciboTransporte]) ++
  (if co2NoCertificado then [] else [.medicaoCO2])

/-- Source: Lei 22-A/2007 [anexo] art. 20 n.º 4 (vigor 2024-01-01). Last day for which the originals must be kept: four years, counted here from the submission of the DAV. -/
def fimConservacaoOriginais (dav : Date) : Date := addYears dav 4

/-- Source: Lei 22-A/2007 [anexo] art. 20 n.º 5 (vigor 2024-01-01). The original registration certificate is deposited with the IMT (or the regional transport services) within 10 days of the DAV. -/
def depositoCertificadoTempestivo (dav deposito : Nat) : Prop := withinDays dav 10 deposito

/-! ## Art. 21 — registration and annulment of the DAV -/

/-- Source: Lei 22-A/2007 [anexo] art. 21 n.º 1 (vigor 2017-07-01). Customs register the DAV on the day it is filed or, if that is impossible, on the next working day. -/
def registoDAVRegular (w : Nat → Bool) (dav : Nat) (impossivelNoDia : Bool) (registo : Nat) : Prop :=
  registo = dav ∨ (impossivelNoDia = true ∧ dav < registo ∧ w registo = true ∧ wdCount w dav (registo - dav - 1) = 0)

/-- Grounds for annulment. -/
inductive FundamentoAnulacao
  /-- n.º 2: vehicle declared by mistake for a regime; needs a request by the person concerned and proof -/
  | regimeErrado (pedidoDoInteressado comprovado : Bool)
  /-- n.º 2: special circumstances no longer justify the regime; needs a request by the person concerned and proof -/
  | circunstanciasEspeciais (pedidoDoInteressado comprovado : Bool)
  /-- n.º 3 a): export proved by stamped single administrative document, or expedition proved by declaration -/
  | exportacaoOuExpedicao (comprovada : Bool)
  /-- n.º 3 b): temporary admission by sale to accredited missions or their staff -/
  | vendaMissaoDiplomatica
  /-- n.º 3 c): sale to a person moving residence abroad, with an expedition or export plate -/
  | vendaTransferenciaResidencia (matriculaExpedicaoOuExportacao : Bool)
  /-- n.º 3 d): total destruction by accident or force majeure, or scrapping under customs control, free of cost to the State -/
  | destruicaoOuSucata (semEncargosParaOErario : Bool)
  /-- n.º 3 e), first part: abandonment to the treasury, free of cost to the State -/
  | abandono (semEncargosParaOErario : Bool)
  /-- n.º 3 e), second part: loss declared by a court or administrative authority -/
  | perdaDeclarada
  /-- n.º 3 f): theft reported to the police, with the date the vehicle was returned, if it was -/
  | furtoOuRoubo (participado : Bool) (data : Date) (restituido : Option Date) (matriculaCancelada : Bool)
  /-- n.º 3 g): DAV filed twice -/
  | duplicacao
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 21 n.º 3 f) (vigor 2017-07-01). Theft or robbery as a ground: reported to the police, vehicle not found and returned within six months, and plate cancelled. The six months are
counted here from the theft, since the text names no start. -/
def furtoRelevante (participado : Bool) (data : Date) (restituido : Option Date) (matriculaCancelada : Bool) (hoje : Date) : Bool :=
  participado && matriculaCancelada && decide (addMonths data 6 < hoje) &&
  match restituido with
  | some r => decide (addMonths data 6 < r)
  | none => true

/-- Source: Lei 22-A/2007 [anexo] art. 21 n.º 2 e 3 (vigor 2017-07-01). Whether a ground is made out; those of n.º 3 are only for the DAV of registered or recognised operators. -/
def fundamentoProcede (operador : Option Operador) (hoje : Date) : FundamentoAnulacao → Bool
  | .regimeErrado p c | .circunstanciasEspeciais p c => p && c
  | .exportacaoOuExpedicao c => operador.isSome && c
  | .vendaMissaoDiplomatica | .perdaDeclarada | .duplicacao => operador.isSome
  | .vendaTransferenciaResidencia m => operador.isSome && m
  | .destruicaoOuSucata s | .abandono s => operador.isSome && s
  | .furtoOuRoubo p d r m => operador.isSome && furtoRelevante p d r m hoje

/-- Source: Lei 22-A/2007 [anexo] art. 21 n.º 2, 3 e 4 (vigor 2017-07-01). The DAV may be annulled before the tax is paid or guaranteed, on a valid ground, unless customs had already announced an inspection of the vehicle or
papers, or a national plate has been assigned. Annulment does not remove liability for tax crimes or offences (n.º 5). -/
def anulavel (operador : Option Operador) (hoje : Date) (f : FundamentoAnulacao)
    (pagoOuGarantido inspecaoAnunciada matriculaNacional : Bool) : Bool :=
  !pagoOuGarantido && !inspecaoAnunciada && !matriculaNacional && fundamentoProcede operador hoje f

/-- Source: Lei 22-A/2007 [anexo] art. 21 n.º 6 (vigor 2017-07-01). After a tax benefit is refused, the person has 30 days from the notice to ask for annulment of the DAV and state the destination of the vehicle;
otherwise there is illegal introduction into consumption. -/
def introducaoIlegalAposIndeferimento (notificacao hoje : Nat) (pedidoAnulacaoEDestino : Option Nat) : Bool :=
  decide (notificacao + 30 < hoje) &&
  match pedidoAnulacaoEDestino with
  | some p => decide (notificacao + 30 < p)
  | none => true

/-! ## Art. 22 — circulation -/

/-- Source: Lei 22-A/2007 [anexo] art. 22 n.º 1 (vigor 2009-01-01). The owner or holder of a vehicle found in circulation with a valid foreign plate and no timely DAV is notified to file it within two working days;
this is independent of the offence procedure. -/
def davAposFiscalizacaoTempestiva (w : Nat → Bool) (notificacao dav : Nat) : Prop := withinWD w notificacao 2 dav

/-- Source: Lei 22-A/2007 [anexo] art. 22 n.º 2 (vigor 2009-01-01). Presumed day of entry of a vehicle whose transit, provisional or temporary plate is no longer valid: the day the validity ended.
`none`: no presumption. -/
def entradaPresumida (matriculaTransitoProvisoriaOuTemporaria : Bool) (fimValidade hoje : Nat) : Option Nat :=
  if matriculaTransitoProvisoriaOuTemporaria ∧ fimValidade < hoje then some fimValidade else none

inductive Condutor
  | proprietario | conjuge | unidoDeFacto | outro
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 22 n.º 3 (vigor 2009-01-01). Circulation with a valid foreign plate after the period for the DAV (`prazoDAV` working days from `inicio`) and until the end of the period for payment
(10 working days from the notice, article 27 n.º 1; days before the notice are not after that end), with a copy of the DAV and driven by the owner, spouse or de facto partner. -/
def circulacaoPermitida (w : Nat → Bool) (inicio prazoDAV notificacao hoje : Nat) (matriculaEstrangeiraValida exemplarDAV : Bool)
    (c : Condutor) : Prop :=
  inicio ≤ hoje ∧ ¬ withinWD w inicio prazoDAV hoje ∧ (hoje < notificacao ∨ withinWD w notificacao 10 hoje) ∧
  matriculaEstrangeiraValida = true ∧ exemplarDAV = true ∧ c ≠ .outro

/-- Source: Lei 22-A/2007 [anexo] art. 22 n.º 4 (vigor 2009-01-01). Proof of payment that shows the national plate allows unrestricted use for 60 days from the assignment of the plate. -/
def circulacaoComComprovativo (atribuicaoMatricula hoje : Nat) (impostoPago matriculaAnotada : Bool) : Prop :=
  impostoPago = true ∧ matriculaAnotada = true ∧ withinDays atribuicaoMatricula 60 hoje

/-- Source: Lei 22-A/2007 [anexo] art. 22 n.º 5 (vigor 2009-01-01). The registration certificate is issued and delivered only once the fees due are shown to be paid. -/
def certificadoMatriculaPodeSerEmitido (taxasPagas : Bool) : Bool := taxasPagas

/-- A private person who files the DAV by the 10th working day after entry and is notified the same day (article 25 n.º 2 a)) never has a
day covered by article 22 n.º 3: the payment period ends before the 20 working days for the DAV do. -/
theorem art22_window_empty (w : Nat → Bool) (entrada dav hoje : Nat) (m e : Bool) (c : Condutor)
    (h : withinWD w entrada 10 dav) : ¬ circulacaoPermitida w entrada (prazoDAVParticular .entrada) dav hoje m e c := by
  intro ⟨h1, h2, h3, _⟩
  apply h2
  refine ⟨h1, ?_⟩
  obtain ⟨a1, a2⟩ := h
  show wdCount w entrada (hoje - entrada - 1) < 20
  rcases h3 with hb | ⟨b1, b2⟩
  · by_cases h0 : hoje = entrada
    · subst h0; simp [wdCount]
    have e : dav - entrada - 1 = (hoje - entrada - 1) + (dav - hoje) := by omega
    rw [e, wdCount_add] at a2; omega
  by_cases he : entrada = dav
  · subst he; omega
  by_cases hd : dav = hoje
  · subst hd; omega
  have s1 : hoje - entrada - 1 = (dav - entrada - 1 + 1) + (hoje - dav - 1) := by omega
  have s2 : entrada + (dav - entrada - 1 + 1) = dav := by omega
  rw [s1, wdCount_add, s2]
  have s3 : wdCount w entrada (dav - entrada - 1 + 1) ≤ wdCount w entrada (dav - entrada - 1) + 1 := by
    simp only [wdCount]; split <;> omega
  omega

/-! ## Art. 23 — abandonment and sale -/

/-- Source: Lei 22-A/2007 [anexo] art. 23 n.º 1 (vigor 2008-01-01). After a declaration of abandonment to the State, the tax is waived on proof of delivery: the slip of the receiving body, for a delivery at the time and place
customs set. -/
def dispensaPorAbandono (declaracaoAbandono entregueNoPrazoELocal guiaEmitida : Bool) : Bool :=
  declaracaoAbandono && entregueNoPrazoELocal && guiaEmitida

/-- Source: Lei 22-A/2007 [anexo] art. 23 n.º 3 (vigor 2008-01-01). Customs inform the public purchasing agency (ANCP) of the situation of the vehicles within five days; the start of the period is not stated. -/
def informacaoANCPTempestiva (inicio informacao : Nat) : Prop := withinDays inicio 5 informacao

/-- Source: Lei 22-A/2007 [anexo] art. 23 n.º 3 (vigor 2008-01-01). The vehicle goes to sale when the agency answers that the State's fleet has no interest in it. `none`: no answer yet. -/
def segueParaVenda (interesseDoParque : Option Bool) : Bool := decide (interesseDoParque = some false)

inductive DestinoVenda
  | consumoComMatricula | desmantelamento
  deriving DecidableEq, Repr

inductive TributacaoVenda
  /-- ISV, customs duties and other taxes, on the general terms for used vehicles -/
  | comoUsado
  /-- customs duties as scrap -/
  | direitosComoSucata
  /-- the article says nothing: dismantling of a vehicle already in free circulation -/
  | semRegraNoArtigo
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 23 n.º 4 (vigor 2008-01-01). Taxes on the sale: as a used vehicle if it is for consumption and national registration; customs duties as scrap if it is for dismantling and the vehicle is not
in free circulation; for dismantling in free circulation the article gives no tax rule. -/
def tributacaoVenda (d : DestinoVenda) (livrePratica : Bool) : TributacaoVenda :=
  match d with
  | .consumoComMatricula => .comoUsado
  | .desmantelamento => if livrePratica then .semRegraNoArtigo else .direitosComoSucata

/-- Source: Lei 22-A/2007 [anexo] art. 23 n.º 5 (vigor 2008-01-01). Customs may have the vehicle destroyed when it is unfit for the State's fleet and more than 10 years old, or when the agency valued it below 1000 €;
always by a registered operator licensed for end-of-life vehicles (VFV) and at no cost to the State. -/
def destruicaoPermitida (semCondicoesParaOEstado : Bool) (primeiraMatricula hoje : Date) (avaliacaoANCP : Option Cents)
    (operadorVFVHabilitado semEncargosParaOErario : Bool) : Bool :=
  operadorVFVHabilitado && semEncargosParaOErario &&
  ((semCondicoesParaOEstado && decide (addYears primeiraMatricula 10 < hoje)) ||
   (match avaliacaoANCP with | some x => decide (x < 100000) | none => false))

/-! ## Art. 24 — vehicles not meant to be registered -/

/-- Source: Lei 22-A/2007 [anexo] art. 24 n.º 1 (vigor 2018-01-01). A vehicle that will not be registered (dismantling, private grounds, collection, other) needs a DAV within 10 working days of entry, and its original papers go to
the IMT or the regional services within 10 days of the DAV. -/
def semMatriculaRegular (w : Nat → Bool) (entrada dav entregaDocumentos : Nat) : Prop :=
  withinWD w entrada 10 dav ∧ withinDays dav 10 entregaDocumentos

/-- Source: Lei 22-A/2007 [anexo] art. 24 n.º 2 (vigor 2018-01-01). For dismantling: taken directly to an accredited centre, and certificate of destruction sent within 30 days. -/
def desmantelamentoRegular (diretoAoCentroCredenciado : Bool) (inicio envioCertificado : Nat) : Prop :=
  diretoAoCentroCredenciado = true ∧ withinDays inicio 30 envioCertificado

/-- Source: Lei 22-A/2007 [anexo] art. 24 n.º 3 (vigor 2018-01-01). To send the vehicle out again, the owner asks customs for authorisation 10 days before it leaves. -/
def pedidoSaidaTempestivo (pedido saida : Nat) : Prop := pedido + 10 ≤ saida

/-- Source: Lei 22-A/2007 [anexo] art. 24 n.º 4 (vigor 2018-01-01). If such a vehicle is later introduced into consumption, both the rates and the time of use are those of the date of the DAV: the table D reduction stops
growing on that date, whenever the introduction takes place. The rule `r` must be one in force on that date.
For a motorcycle the same holds with `liquidacaoProvisoriaMoto`. -/
def impostoIntroducaoPosterior (matriculaDefinitivaOutroEstado : Bool) (v : Veiculo) (r : Regra) (primeiraMatricula dav : Date) : Option Frac :=
  liquidacaoProvisoria matriculaDefinitivaOutroEstado v r primeiraMatricula dav

/-! ## Arts. 25 to 28 — assessment, payment and refund -/

/-- Source: Lei 22-A/2007 [anexo] art. 25 n.º 1 a) e b) (vigor 2018-01-01). Day of the assessment: the request for introduction into consumption for operators, the DAV for private persons. -/
def dataLiquidacao (operador : Option Operador) (pedidoIntroducao dav : Nat) : Nat :=
  if operador.isSome then pedidoIntroducao else dav

/-- Source: Lei 22-A/2007 [anexo] art. 25 n.º 1 c) (vigor 2018-01-01). After a valuation under article 11 n.º 3 the assessment is made within the next two working days. -/
def liquidacaoAposAvaliacaoTempestiva (w : Nat → Bool) (avaliacao liquidacao : Nat) : Prop := withinWD w avaliacao 2 liquidacao

inductive SituacaoLiquidacao
  | normal
  | isencaoParcial
  /-- valuation formula of article 11 n.º 3 -/
  | avaliacao
  /-- transformation, change of chassis number or capacity, or other event after the national plate was assigned -/
  | posteriorAMatricula
  deriving DecidableEq, Repr

inductive Canal
  /-- deemed notified, with no separate notice -/
  | consideraSeNotificado
  /-- automatic, in the taxpayer's area of the Portal of the tax authority -/
  | portal
  | presencial
  | cartaRegistada
  deriving DecidableEq, Repr

/-- The event from which the notification is counted as made. -/
inductive MomentoNotificacao
  | submissaoDAV | pedidoIntroducao | apuramentoImposto | fimDoisDiasUteisAvaliacao
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 25 n.º 2, 3 e 4 (vigor 2018-01-01). When the taxpayer is notified: at the DAV (private persons) or at the request for introduction (operators); after the computation of the tax for partial
exemptions and for events after registration; after the two working days of n.º 1 c) when the valuation formula is used. -/
def momentoNotificacao (operador : Option Operador) : SituacaoLiquidacao → MomentoNotificacao
  | .normal => if operador.isSome then .pedidoIntroducao else .submissaoDAV
  | .isencaoParcial | .posteriorAMatricula => .apuramentoImposto
  | .avaliacao => .fimDoisDiasUteisAvaliacao

/-- Source: Lei 22-A/2007 [anexo] art. 25 n.º 2 a 5 (vigor 2018-01-01). How the taxpayer is notified. Events after registration: in person or, failing that, by registered letter. Operators in the normal case are deemed notified.
Otherwise through the Portal or, if that is not possible, by registered letter to the tax domicile. -/
def canalNotificacao (operador : Option Operador) (s : SituacaoLiquidacao) (portalPossivel presencialPossivel : Bool) : Canal :=
  match s with
  | .posteriorAMatricula => if presencialPossivel then .presencial else .cartaRegistada
  | .normal => if operador.isSome then .consideraSeNotificado else if portalPossivel then .portal else .cartaRegistada
  | _ => if portalPossivel then .portal else .cartaRegistada

/-- The two amounts that article 25 n.º 6 lets one subtract. -/
inductive Subtraendo
  /-- "aquele que já tenha sido pago" -/
  | jaPago (x : Centi)
  /-- "ou que o deveria ser, caso não houvesse lugar à isenção ou taxa reduzida" -/
  | devidoSemBeneficio (x : Centi)
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 25 n.º 6 (vigor 2018-01-01). Assessment on a vehicle that had an exemption or a reduced rate: the tax to pay less the tax already paid or, as written, less the tax that should have been paid
without the benefit. -/
def liquidacaoAposBeneficio (aPagar : Centi) : Subtraendo → Centi
  | .jaPago x | .devidoSemBeneficio x => aPagar - x

/-- Source: Lei 22-A/2007 [anexo] art. 26 (vigor 1900-01-01). Customs assess the tax of their own motion, on the data they have, when the assessment is missing or late through the taxpayer's fault, or when an error, omission or
other irregularity harms collection. -/
def liquidacaoOficiosa (faltaOuAtrasoImputavel irregularidadePrejudicaCobranca : Bool) : Bool :=
  faltaOuAtrasoImputavel || irregularidadePrejudicaCobranca

/-- Source: Lei 22-A/2007 [anexo] art. 26 (vigor 1900-01-01); art. 27 n.º 1 (vigor 2018-01-01). Payment is in time up to the 10th working day after the notice of the assessment, ordinary or of the authority's own motion
(global security under DL 289/88 aside). -/
def pagamentoTempestivo (w : Nat → Bool) (notificacao pagamento : Nat) : Prop := withinWD w notificacao 10 pagamento

/-- Source: Lei 22-A/2007 [anexo] art. 27 n.º 2 (vigor 2018-01-01). Once 30 days have passed since the tax fell due (`vencimento`) with neither payment nor abandonment to the State, customs at once seize the vehicle, start offence
proceedings for irregular introduction into consumption and issue a debt certificate for coercive collection. -/
def apreensaoEExecucao (vencimento hoje : Nat) (pago abandonoDeclarado : Bool) : Bool :=
  decide (vencimento + 30 < hoje) && !pago && !abandonoDeclarado

/-- Situation of one tax, as reported to the transport authority. -/
inductive SituacaoImposto
  | pago | garantido | isentoOuNaoSujeito | emDivida
  deriving DecidableEq, Repr

/-- Source: Lei 22-A/2007 [anexo] art. 27 n.º 3, 4 e 6 (vigor 2018-01-01). A taxable vehicle gets a plate, gets one again after cancellation with a refund, or has a taxable transformation regularised, only after customs report that the
vehicle tax and, where due, customs duties and VAT are paid or guaranteed, or that it is exempt from or not subject to the vehicle tax. -/
def podeSerMatriculado (informacaoRecebida : Bool) (isv : SituacaoImposto) (direitosAduaneiros iva : Option SituacaoImposto) : Bool :=
  let liquidado : Option SituacaoImposto → Bool := fun s => decide (s = none ∨ s = some .pago ∨ s = some .garantido)
  informacaoRecebida && (decide (isv = .isentoOuNaoSujeito) || (liquidado (some isv) && liquidado direitosAduaneiros && liquidado iva))

/-- Source: Lei 22-A/2007 [anexo] art. 28 n.º 1 e 2 (vigor 1900-01-01). Amount refunded, in cents, for a proven error in the assessment or double collection: nothing below 30 €. -/
def reembolso (erroOuDuplicacaoComprovado : Bool) (aRestituir : Cents) : Cents :=
  if erroOuDuplicacaoComprovado ∧ 3000 ≤ aRestituir then aRestituir else 0

end Law.Acts.Lei_22_A_2007.P001
