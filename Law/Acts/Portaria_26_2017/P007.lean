import Law.Common

/-!
# Portaria 26/2017 (labelling of wine-sector products): arts. 9 to 15 and 20 to 22

## Articles formalized
9 (complementary labelling of wines and musts: bottler code, DO/IG name collisions, foreign bottling, lot prefix,
character heights for the provenance indication, 'desalcoolizado' / 'parcialmente desalcoolizado'), 10 (other
wine-sector beverages: custom bottling, optional volume below 20 ml, ±0,3 % vol tolerance on the declared alcohol),
11 (vinegars: ±0,5 % tolerance on the declared acidity), 12 (complementary designations: Clarete, Palhete, Vinho com
agulha, grape colour), 13 (traditional mentions for still wine, licoroso, espumante, aguardente; n.os 5 and 6 brand
fallback), 14 (Velha / Velhíssima), 15 (vintage year and age indications for licorosos with DO), 20 (vinification
in third-party premises: conditions, 15-day and 48-hour notices, label wording), 21 (cork closure mention),
22 (medals and distinctions).

## Modelling choices and readings
* Alcoholic strength (título alcoométrico volúmico) in hundredths of % vol (`Nat`): 11,5 % vol = `1150`.
  Acidity in tenths of g/l. Volumes in ml (containers) or litres (lots). Ageing in months. Overpressure in mbar.
  Character heights in mm.
* "O limite mínimo legalmente fixado" (minimum alcohol of the category) and the minimum alcohol of the category
  before dealcoholisation are parameters (`catMin`): they are fixed elsewhere.
* Everything the text leaves to judgment ("características organoléticas destacadas / muito destacadas",
  "facilmente visível", "induzam em erro", "incumprimento grave ou reiterado", "produção especialmente baixa")
  is a `Bool` input.
* "Superior, pelo menos, em x % vol ao limite mínimo" is `catMin + x ≤ tav`; "não superior em 2,5 % vol" is
  `tav ≤ catMin + 250`. "Não seja inferior a mais de um ano" (art. 13 n.º 5) is `required ≤ ageing + 12`.
* Art. 20 n.º 3: "com pelo menos 15 dias de antecedência" is `notice + 15 ≤ start` in calendar days
  (`Law.Date.toDays`); n.º 4: 48 hours as `notice + 48 ≤ bottling` in hours.
* Art. 13 n.º 3 b)/c): "entre 12 e 24 meses" / "entre 24 e 36 meses" are encoded under both readings of "entre"
  (inclusive and exclusive), see the finding.

## Notes (not findings)
* Art. 9 n.º 1 j) and k) give the character dimensions as "3 ml", "5 ml", "10 ml": a height cannot be in millilitres;
  read as millimetres (`art9_charHeight_mm`). The capacity bands are the same in j) and k) and are monotone
  (`art9_charHeight_monotone`).
* Art. 9 n.º 2: a dealcoholised product whose alcohol is still at or above the category minimum gets no mention
  (`art9_dealc_none_at_or_above_min`); this is the intended scope, not a gap. If `catMin ≤ 50` the "parcialmente"
  band is empty (`art9_partial_empty_if_low_min`).
* Art. 13 n.º 1 f) «Reserva» and g) «Reserva Especial» have the same alcohol threshold (+0,5 % vol); only the
  organoleptic judgment separates them (`art13_reservaEspecial_same_tav_as_reserva`). «Velho» needs an absolute
  11,5 % vol, «Velha Reserva» only `catMin + 1 % vol`, so with a low category minimum a «Velha Reserva» may carry
  less alcohol than a «Velho» (`art13_velhaReserva_below_velho`). Different mentions, not an error.
* Art. 13 n.º 1 l): "título alcoométrico volúmico adquirido mínimo igual ou inferior a 10,5 % vol" is read as an upper
  bound on the acquired strength.
* Art. 13 n.º 4 and art. 14 overlap for aguardente vínica: «VS/Três Estrelas» and «Velha» both need 2 years, «VSOP/
  Reserva» and «Velhíssima» both 4 years (`art13_art14_aguardente_align`). Under n.º 5, a branded spirit without DO
  may say «XO» with 4 years, the VSOP requirement (`art13_n5_xo_at_vsop_age`) — the intended one-year allowance.
* Art. 11 n.º 1 applies art. 10 to vinegars except n.º 1 j) (alcohol); only n.º 2 adds a rule.

## Findings
* Art. 13 n.º 3 (depends on the reading): b) «Reserva» asks for «entre 12 e 24 meses» of bottle time
  for espumante, c) «Super Reserva»/«Extra Reserva» for «entre 24 e 36 meses», d) for «mais de 36
  meses». If «entre» excludes both ends, an espumante of exactly 24 or exactly 36 months qualifies
  for no mention (`art13_espumante_exclusive_gap_24`, `art13_espumante_exclusive_gap_36`). If it
  includes them, one of 24 months qualifies for two (`art13_espumante_inclusive_overlap_24`) and one
  of 36 for c); since the mentions are optional («podem ser utilizadas»), the producer may choose
  one of the two and the defect disappears. No number says which mention 24 months take, and neither
  reading gives a partition.

## Left out
Art. 9 n.º 1 a), d), e), i), l) and n.º 3 and art. 10 n.º 1 a)-f), i), k) and n.º 2 are wording / presentation rules:
encoded only where they have a decidable condition (the 'L' lot prefix, the bottler code, the alternatives). Art. 12 a),
e), h) (process definitions) and art. 21 n.os 2, 3, 5 (IVV lists; export) are not computed beyond Bool inputs.
-/

namespace Law.Acts.Portaria_26_2017.P007

/-! ## Art. 9 — wines and musts -/

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 b) (vigor 2024-12-05). The bottler may be identified by the IVV code
"Eng. n.º" only if another entity in the commercial chain is named in full with its municipality. -/
def art9_bottlerCodeAllowed (otherEntityInFull otherEntityMunicipality : Bool) : Bool :=
  otherEntityInFull && otherEntityMunicipality

/-- How the bottler is identified on the label. -/
inductive BottlerId | fullName | code | codePlusOtherEntity | initials
  deriving DecidableEq, Repr

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 c) (vigor 2024-12-05). When the bottler's name corresponds to a DO/IG
name and the product is not certified, the code is mandatory, with another entity in the chain (i) or the bottler's
initials (ii). -/
def art9_collisionCompliant (nameIsDoIg certified : Bool) (id : BottlerId) : Bool :=
  if nameIsDoIg && !certified then
    id == .codePlusOtherEntity || id == .initials
  else true

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 f) (vigor 2024-12-05). Wine or licoroso with DO/IG bottled outside
Portugal by an entity not based in Portugal: the national shipper must be identified, with 'produzido por'/'produtor' if
it is the producer, otherwise 'comercializado por', 'comercializador', 'expedido por' or 'expedidor'. Returns the allowed
lead-in expressions ([] when no identification is required). -/
def art9_shipperExpressions (doIg bottledAbroad bottlerForeign shipperIsProducer : Bool) : List String :=
  if doIg && bottledAbroad && bottlerForeign then
    if shipperIsProducer then ["produzido por", "produtor"]
    else ["comercializado por", "comercializador", "expedido por", "expedidor"]
  else []

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 h) (vigor 2024-12-05). The lot reference is preceded by capital 'L'
and must be easily visible, clearly legible and indelible (judgment inputs). -/
def art9_lotOk (lot : String) (visibleLegibleIndelible : Bool) : Bool :=
  lot.startsWith "L" && lot.length > 1 && visibleLegibleIndelible

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 j) (vigor 2024-12-05). Minimum character height (read as mm) of the
provenance indication by container capacity in ml: 3 up to 200 ml, 5 above 200 up to 1000 ml, 10 above 1000 ml. -/
def art9_charHeight_mm (capMl : Nat) : Nat :=
  if capMl ≤ 200 then 3 else if capMl ≤ 1000 then 5 else 10

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 j) (vigor 2024-12-05). The size rule applies except to wines with
DO or IG. -/
def art9_provenanceSizeOk (doIg : Bool) (capMl heightMm : Nat) : Bool :=
  doIg || decide (art9_charHeight_mm capMl ≤ heightMm)

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 1 k) (vigor 2024-12-05). Blend of wines from several Member States:
only the expression 'Mistura de vinhos produzidos em ... e ...', with the same minimum heights as j) (no DO/IG
exception). -/
def art9_blendLabelOk (usesBlendExpression : Bool) (capMl heightMm : Nat) : Bool :=
  usesBlendExpression && decide (art9_charHeight_mm capMl ≤ heightMm)

theorem art9_charHeight_monotone (a b : Nat) (h : a ≤ b) :
    art9_charHeight_mm a ≤ art9_charHeight_mm b := by
  unfold art9_charHeight_mm
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Dealcoholisation mention. -/
inductive DealcMention | desalcoolizado | parcialmenteDesalcoolizado | none
  deriving DecidableEq, Repr

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 2 (vigor 2024-12-05). For a dealcoholised Vinho / Espumante / Frisante
category: 'desalcoolizado' if acquired strength ≤ 0,5 % vol; 'parcialmente desalcoolizado' if above 0,5 % vol and below
the category minimum before dealcoholisation (`catMin`, hundredths of % vol). -/
def art9_dealcMention (tav catMin : Nat) : DealcMention :=
  if tav ≤ 50 then .desalcoolizado
  else if tav < catMin then .parcialmenteDesalcoolizado
  else .none

theorem art9_dealc_none_at_or_above_min (tav catMin : Nat) (h1 : 50 < tav) (h2 : catMin ≤ tav) :
    art9_dealcMention tav catMin = .none := by
  unfold art9_dealcMention; simp [show ¬ tav ≤ 50 by omega, show ¬ tav < catMin by omega]

theorem art9_partial_empty_if_low_min (tav catMin : Nat) (h : catMin ≤ 50) :
    art9_dealcMention tav catMin ≠ .parcialmenteDesalcoolizado := by
  unfold art9_dealcMention
  split
  · simp
  · split <;> first | omega | simp

/-- Source: Portaria 26/2017 [decreto] art. 9 n.º 3 (vigor 2024-12-05). Mandatory mentions other than brand, lot and
allergens must be in the same field of vision, indelible and clearly distinguished (judgment inputs per mention). -/
def art9_sameFieldOk (mentions : List (Bool × Bool)) : Bool :=
  -- each mention: (isBrandLotOrAllergen, inSameFieldAndLegible)
  mentions.all fun (exempt, ok) => exempt || ok

/-! ## Art. 10 — aromatised drinks and spirits of the wine sector -/

/-- Source: Portaria 26/2017 [decreto] art. 10 n.º 1 g) (vigor 2019-09-21). Bottling on order: 'engarrafado para...',
or 'engarrafado para... por...' when the name and address of the bottler for third parties are also given. -/
def art10_customBottlingWording (performerNamed : Bool) : String :=
  if performerNamed then "engarrafado para... por..." else "engarrafado para..."

/-- Source: Portaria 26/2017 [decreto] art. 10 n.º 1 h) (vigor 2019-09-21). The nominal volume indication is mandatory,
except for net quantities below 20 ml, where it is optional. -/
def art10_volumeMandatory (netMl : Nat) : Bool := decide (20 ≤ netMl)

/-- Source: Portaria 26/2017 [decreto] art. 10 n.º 1 j) (vigor 2019-09-21). Declared alcohol (to the tenth of % vol,
i.e. a multiple of 10 hundredths) must not differ by more than 0,3 % vol from the analytical value, plus the tolerance of
the analysis method (`methodTol`). -/
def art10_alcoholDeclOk (declared analytic methodTol : Nat) : Bool :=
  declared % 10 == 0 &&
  decide (declared ≤ analytic + 30 + methodTol) && decide (analytic ≤ declared + 30 + methodTol)

theorem art10_alcohol_symmetric (d a t : Nat) (hd : d % 10 = 0) (ha : a % 10 = 0) :
    art10_alcoholDeclOk d a t = art10_alcoholDeclOk a d t := by
  unfold art10_alcoholDeclOk; simp [hd, ha, Bool.and_comm]

/-! ## Art. 11 — vinegars -/

/-- Source: Portaria 26/2017 [decreto] art. 11 n.º 2 (vigor 2023-01-01). Acetic acid content (total acidity, in
hundredths of %) declared with a tolerance of ±0,5 %. (n.º 1: art. 10 applies except its n.º 1 j), see
`art11_alcoholRuleApplies`.) -/
def art11_acidityDeclOk (declared actual : Nat) : Bool :=
  decide (declared ≤ actual + 50) && decide (actual ≤ declared + 50)

/-- Source: Portaria 26/2017 [decreto] art. 11 n.º 1 (vigor 2023-01-01). The alcohol-declaration rule of art. 10 n.º 1 j)
does not apply to vinegars. -/
def art11_alcoholRuleApplies (isVinegar : Bool) : Bool := !isVinegar

/-! ## Art. 12 — complementary designations -/

/-- Source: Portaria 26/2017 [decreto] art. 12 d) (vigor 2024-12-05). «Clarete»: red wine, lightly coloured, acquired
strength not more than 2,5 % vol above the legal minimum. -/
def art12_clarete (isRed lightColour : Bool) (tav catMin : Nat) : Bool :=
  isRed && lightColour && decide (tav ≤ catMin + 250)

/-- Source: Portaria 26/2017 [decreto] art. 12 f) (vigor 2024-12-05). «Palhete/Palheto»: red wine from partial
maceration of red grapes or joint maceration with white grapes, the white grapes at most 15 % of the total
(masses in any common unit). -/
def art12_palhete (isRed : Bool) (whiteMass totalMass : Nat) : Bool :=
  isRed && decide (whiteMass * 100 ≤ 15 * totalMass)

/-- Source: Portaria 26/2017 [decreto] art. 12 g) (vigor 2024-12-05). «Vinho com agulha»: contains carbon dioxide and has
an overpressure below 1 bar (1000 mbar) at 20 ºC in a closed container. -/
def art12_comAgulha (hasCO2 : Bool) (overpressureMbarAt20C : Nat) : Bool :=
  hasCO2 && decide (overpressureMbarAt20C < 1000)

/-- Source: Portaria 26/2017 [decreto] art. 12 b) (vigor 2024-12-05). «Branco de uvas brancas» / c) «Branco de uvas
tintas»: white wine or sparkling wine made exclusively from white (resp. red) grapes. -/
def art12_brancoDeUvas (whiteOrSparkling : Bool) (whiteMass redMass : Nat) (ofWhite : Bool) : Bool :=
  whiteOrSparkling && (if ofWhite then redMass == 0 && whiteMass > 0 else whiteMass == 0 && redMass > 0)

/-! ## Art. 13 — traditional mentions -/

/-- Wine colour for ageing rules. -/
inductive Colour | tinto | branco | rosado
  deriving DecidableEq, Repr

/-- Facts about a still wine with DO/IG. -/
structure Wine where
  colour : Colour
  tav : Nat            -- acquired, hundredths of % vol
  tavNatural : Nat     -- natural, hundredths of % vol
  catMin : Nat         -- legal minimum of the category
  ageingMonths : Nat
  bottleMonths : Nat   -- of which in glass bottle
  ageMonths : Nat
  vintageShown : Bool
  contaCorrente : Bool
  destacadas : Bool    -- "características organoléticas destacadas"
  muitoDestacadas : Bool
  acidityTenthsGL : Nat
  deriving Repr

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 a) (vigor 2024-12-05). 'Colheita tardia' / 'vindima tardia' /
'late harvest': over-ripened grapes (noble rot or other process), natural strength at least 15 % vol. -/
def art13_colheitaTardia (overRipened : Bool) (w : Wine) : Bool :=
  overRipened && decide (1500 ≤ w.tavNatural)

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 b) (vigor 2024-12-05). «Colheita selecionada»: destacadas, at least
1 % vol above the minimum, conta-corrente, vintage mandatory. -/
def art13_colheitaSelecionada (w : Wine) : Bool :=
  w.destacadas && decide (w.catMin + 100 ≤ w.tav) && w.contaCorrente && w.vintageShown

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 c) (vigor 2024-12-05). «Escolha» (destacadas, conta-corrente);
«Grande Escolha» when also associated with the vintage. -/
def art13_escolha (w : Wine) (grande : Bool) : Bool :=
  w.destacadas && w.contaCorrente && (!grande || w.vintageShown)

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 d) (vigor 2024-12-05). «Garrafeira»: vintage, destacadas,
conta-corrente; red: ageing ≥ 30 months of which ≥ 12 in glass bottle; white or rosé: ≥ 12 of which ≥ 6 in bottle. -/
def art13_garrafeira (w : Wine) : Bool :=
  w.vintageShown && w.destacadas && w.contaCorrente &&
  match w.colour with
  | .tinto => decide (30 ≤ w.ageingMonths) && decide (12 ≤ w.bottleMonths)
  | _ => decide (12 ≤ w.ageingMonths) && decide (6 ≤ w.bottleMonths)

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 e) (vigor 2024-12-05). «Novo»: less than one year old, sold within
the production campaign, vintage mandatory. -/
def art13_novo (w : Wine) (soldWithinCampaign : Bool) : Bool :=
  decide (w.ageMonths < 12) && soldWithinCampaign && w.vintageShown

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 f) (vigor 2024-12-05). «Reserva»: vintage, destacadas, at least
0,5 % vol above the minimum, conta-corrente. -/
def art13_reserva (w : Wine) : Bool :=
  w.vintageShown && w.destacadas && decide (w.catMin + 50 ≤ w.tav) && w.contaCorrente

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 g) (vigor 2024-12-05). «Reserva Especial»: as Reserva but
"muito destacadas". -/
def art13_reservaEspecial (w : Wine) : Bool :=
  w.vintageShown && w.muitoDestacadas && decide (w.catMin + 50 ≤ w.tav) && w.contaCorrente

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 h) (vigor 2024-12-05). «Superior»: destacadas, at least 1 % vol
above the minimum, conta-corrente. -/
def art13_superior (w : Wine) : Bool :=
  w.destacadas && decide (w.catMin + 100 ≤ w.tav) && w.contaCorrente

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 i) (vigor 2024-12-05). «Grande Reserva»: vintage, muito destacadas,
at least 1 % vol above the minimum, conta-corrente. -/
def art13_grandeReserva (w : Wine) : Bool :=
  w.vintageShown && w.muitoDestacadas && decide (w.catMin + 100 ≤ w.tav) && w.contaCorrente

/-- Minimum ageing for «Velho» / «Velha Reserva»: 3 years red, 2 years white or rosé. -/
def art13_velhoAgeing : Colour → Nat
  | .tinto => 36
  | _ => 24

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 j) (vigor 2024-12-05). «Velho»: ageing ≥ 3 years (red) / 2 years
(white, rosé), destacadas, acquired strength ≥ 11,5 % vol, conta-corrente. -/
def art13_velho (w : Wine) : Bool :=
  decide (art13_velhoAgeing w.colour ≤ w.ageingMonths) && w.destacadas && decide (1150 ≤ w.tav) && w.contaCorrente

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 k) (vigor 2024-12-05). «Velha Reserva»: vintage, same ageing as
Velho, muito destacadas, at least 1 % vol above the minimum, conta-corrente. -/
def art13_velhaReserva (w : Wine) : Bool :=
  w.vintageShown && decide (art13_velhoAgeing w.colour ≤ w.ageingMonths) && w.muitoDestacadas &&
  decide (w.catMin + 100 ≤ w.tav) && w.contaCorrente

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 l) (vigor 2024-12-05). «Ligeiro» / «Baixo Grau»: acquired strength
at most 10,5 % vol, total acidity (tartaric) ≥ 4,5 g/l, other parameters as for wines in general (input). -/
def art13_ligeiro (w : Wine) (otherParamsOk : Bool) : Bool :=
  decide (w.tav ≤ 1050) && decide (45 ≤ w.acidityTenthsGL) && otherParamsOk

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 1 m) (vigor 2024-12-05). «Premium»: lot of superior quality with
destacadas characteristics (judgment inputs). -/
def art13_premium (superiorLot : Bool) (w : Wine) : Bool := superiorLot && w.destacadas

theorem art13_grandeReserva_implies_reserva_tav (w : Wine) (h : art13_grandeReserva w = true) :
    w.catMin + 50 ≤ w.tav := by
  unfold art13_grandeReserva at h; simp at h; omega

theorem art13_reservaEspecial_same_tav_as_reserva (w : Wine) :
    (w.vintageShown && decide (w.catMin + 50 ≤ w.tav) && w.contaCorrente) = true →
    (art13_reserva w = w.destacadas ∧ art13_reservaEspecial w = w.muitoDestacadas) := by
  intro h
  unfold art13_reserva art13_reservaEspecial
  cases hv : w.vintageShown <;> cases hc : w.contaCorrente <;> simp_all

/-- With a category minimum of 10 % vol, a «Velha Reserva» at 11 % vol is allowed though «Velho» needs 11,5 % vol. -/
theorem art13_velhaReserva_below_velho :
    let w : Wine := ⟨.tinto, 1100, 1100, 1000, 36, 0, 48, true, true, true, true, 50⟩
    art13_velhaReserva w = true ∧ art13_velho w = false := by decide

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 2 (vigor 2024-12-05). Licoroso with DO/IG: a) «Reserva» (glass
bottle, vintage, not sold before six months, conta-corrente); b) «Superior» (glass bottle, destacadas, not sold
before six months, conta-corrente). -/
def art13_licoroso (reserva glassBottle vintage destacadas contaCorrente : Bool) (ageMonths : Nat) : Bool :=
  glassBottle && decide (6 ≤ ageMonths) && contaCorrente && (if reserva then vintage else destacadas)

/-- Espumante tiers of art. 13 n.º 3 b)-d). -/
inductive SparklingTier | reserva | superReserva | velhaReserva
  deriving DecidableEq, Repr

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 3 b) (vigor 2024-12-05). Espumante tiers by months in bottle before
disgorging, "entre" read inclusively: «Reserva» 12–24, «Super/Extra Reserva» 24–36, «Velha/Grande Reserva» more than 36
(n.º 3 c), d)). -/
def art13_sparklingInclusive (m : Nat) : SparklingTier → Bool
  | .reserva => decide (12 ≤ m ∧ m ≤ 24)
  | .superReserva => decide (24 ≤ m ∧ m ≤ 36)
  | .velhaReserva => decide (36 < m)

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 3 c) (vigor 2024-12-05). Same tiers, "entre" read exclusively. -/
def art13_sparklingExclusive (m : Nat) : SparklingTier → Bool
  | .reserva => decide (12 < m ∧ m < 24)
  | .superReserva => decide (24 < m ∧ m < 36)
  | .velhaReserva => decide (36 < m)

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 3 a) (vigor 2024-12-05). Espumante «Colheita Selecionada»: glass
bottle, destacadas, conta-corrente, vintage mandatory. -/
def art13_sparklingColheitaSelecionada (glass destacadas contaCorrente vintage : Bool) : Bool :=
  glass && destacadas && contaCorrente && vintage

/-- If «entre» includes both ends, 24 months of bottle time qualify for two mentions. Not a defect
in this reading: the mentions are optional, and the producer may choose. -/
theorem art13_espumante_inclusive_overlap_24 :
    art13_sparklingInclusive 24 .reserva = true ∧ art13_sparklingInclusive 24 .superReserva = true := by decide

/-- Finding (depends on the reading): if «entre» excludes both ends, 24 months qualify for no
mention. -/
theorem art13_espumante_exclusive_gap_24 :
    ∀ t, art13_sparklingExclusive 24 t = false := by
  intro t; cases t <;> decide

/-- Finding (depends on the reading): if «entre» excludes both ends, 36 months qualify for no
mention. -/
theorem art13_espumante_exclusive_gap_36 :
    ∀ t, art13_sparklingExclusive 36 t = false := by
  intro t; cases t <;> decide

/-- Inclusive reading: from 12 months on every bottle time has some tier (no gap). -/
theorem art13_espumante_inclusive_covers (m : Nat) (h : 12 ≤ m) :
    ∃ t, art13_sparklingInclusive m t = true := by
  by_cases h1 : m ≤ 24
  · exact ⟨.reserva, by simp [art13_sparklingInclusive]; omega⟩
  · by_cases h2 : m ≤ 36
    · exact ⟨.superReserva, by simp [art13_sparklingInclusive]; omega⟩
    · exact ⟨.velhaReserva, by simp [art13_sparklingInclusive]; omega⟩

/-- Aguardente vínica ageing tiers of art. 13 n.º 4. -/
inductive BrandyTier | vs | vsop | xo
  deriving DecidableEq, Repr

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 4 (vigor 2024-12-05). Minimum ageing in months: «Três Estrelas/VS»
2 years, «VSOP/Reserva» 4 years, «Extra/XO» 5 years. -/
def art13_brandyMinAgeing : BrandyTier → Nat
  | .vs => 24
  | .vsop => 48
  | .xo => 60

/-- Source: Portaria 26/2017 [decreto] art. 13 n.º 5 (vigor 2024-12-05). A spirit without DO/IG may use a n.º 4 mention
contained in a trademark registered before the portaria entered into force (or, n.º 6, used since at least 1996-01-01
with that spirit and registered mark), if its ageing falls short of the n.º 4 rule by at most one year. With DO/IG the
plain n.º 4 rule applies. -/
def art13_brandyMentionOk (doIg markBeforeEntry : Bool) (usedSince : Option Law.Date) (t : BrandyTier)
    (ageingMonths : Nat) : Bool :=
  decide (art13_brandyMinAgeing t ≤ ageingMonths) ||
  (!doIg && (markBeforeEntry || art13_n6_since1996 usedSince) && decide (art13_brandyMinAgeing t ≤ ageingMonths + 12))
where
  /-- Source: Portaria 26/2017 [decreto] art. 13 n.º 6 (vigor 2024-12-05). Proven use of the mention with the spirit and
  registered mark since at least 1 January 1996. -/
  art13_n6_since1996 : Option Law.Date → Bool
    | some d => decide (d ≤ (⟨1996, 1, 1⟩ : Law.Date))
    | none => false

theorem art13_n5_xo_at_vsop_age :
    art13_brandyMentionOk false true none .xo 48 = true ∧
    art13_brandyMentionOk true true none .xo 48 = false ∧
    art13_brandyMentionOk false true none .xo 47 = false := by decide

theorem art13_brandy_monotone : art13_brandyMinAgeing .vs < art13_brandyMinAgeing .vsop ∧
    art13_brandyMinAgeing .vsop < art13_brandyMinAgeing .xo := by decide

/-! ## Art. 14 — quality designations for aguardentes -/

/-- Source: Portaria 26/2017 [decreto] art. 14 (vigor 2019-09-21). Aguardente vínica, bagaceira or brandy: «Velha» needs
ageing ≥ 2 years, «Velhíssima» ≥ 4 years (months). -/
def art14_minAgeing (velhissima : Bool) : Nat := if velhissima then 48 else 24

theorem art13_art14_aguardente_align :
    art14_minAgeing false = art13_brandyMinAgeing .vs ∧ art14_minAgeing true = art13_brandyMinAgeing .vsop := by decide

/-! ## Art. 15 — licorosos with DO -/

/-- Source: Portaria 26/2017 [decreto] art. 15 n.º 1 (vigor 2019-09-21). Licoroso DO Carcavelos, Setúbal, DoTejo, Douro
(Moscatel do Douro): vintage may be shown if all grapes are of that year; n.º 2: if the caderno so provides, if at least
85 % comes from grapes of that year. Shares in percent of the wine. -/
def art15_vintageOk (cadernoAllows85 : Bool) (shareOfYearPct : Nat) : Bool :=
  decide (shareOfYearPct = 100) || (cadernoAllows85 && decide (85 ≤ shareOfYearPct))

/-- Source: Portaria 26/2017 [decreto] art. 15 n.º 3 (vigor 2019-09-21). Age indication: the wine, or each parcel of
the lot, has at least the stated age; for Moscatel do Douro, organoleptic characteristics matching the age instead. -/
def art15_ageIndicationOk (moscatelDouro organolepticMatch : Bool) (statedYears : Nat) (parcelAges : List Nat) : Bool :=
  if moscatelDouro then organolepticMatch else parcelAges.all (statedYears ≤ ·)

theorem art15_full_implies_85 (c : Bool) (s : Nat) (h : s = 100) : art15_vintageOk c s = true := by
  simp [art15_vintageOk, h]

/-! ## Art. 20 — vinification in third-party premises -/

/-- Source: Portaria 26/2017 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Vinification and bottling in third-party
premises are allowed if the vineyard holder takes effective direction and exclusive responsibility; n.º 2: the premises
are registered with the certifying body and, if grapes from more than one holding are vinified there, physical
separation and container marking are proven. -/
def art20_thirdPartyOk (directionAndResponsibility registered multipleHoldings separationProven : Bool) : Bool :=
  directionAndResponsibility && registered && (!multipleHoldings || separationProven)

/-- Source: Portaria 26/2017 [decreto] art. 20 n.º 3 (vigor 1900-01-01). When n.º 1 applies or grapes of more than one
holding are vinified, the holder notifies the certifying body of the harvest start and premises at least 15 days ahead. -/
def art20_harvestNoticeOk (n1Applies multipleHoldings : Bool) (notice harvestStart : Law.Date) : Bool :=
  !(n1Applies || multipleHoldings) || decide (notice.toDays + 15 ≤ harvestStart.toDays)

/-- Source: Portaria 26/2017 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Under n.º 1 the holder notifies date and place of
bottling at least 48 hours ahead (times in hours). -/
def art20_bottlingNoticeOk (n1Applies : Bool) (noticeH bottlingH : Nat) : Bool :=
  !n1Applies || decide (noticeH + 48 ≤ bottlingH)

/-- Source: Portaria 26/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Label wording under n.º 1: 'engarrafado para ...',
or 'engarrafado para... por...' if the service provider's name and address are given. -/
def art20_labelWording (providerNamed : Bool) : String :=
  if providerNamed then "engarrafado para... por..." else "engarrafado para ..."

example : art20_harvestNoticeOk true false ⟨2024, 8, 17⟩ ⟨2024, 9, 1⟩ = true := by decide
example : art20_harvestNoticeOk true false ⟨2024, 8, 18⟩ ⟨2024, 9, 1⟩ = false := by decide

/-! ## Art. 21 — cork closure mention -/

/-- Source: Portaria 26/2017 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The optional cork mention needs: a) cork more
than 50 % of the closure's raw material; b) CIPR compliance and Systecode certification valid in the year of production;
c) traceability document; d) consent to publication in the IVV lists. Masses in any common unit. -/
def art21_corkMentionOk (corkMass totalMass : Nat) (cipr systecodeValidInYear traceDoc consent : Bool) : Bool :=
  decide (2 * corkMass > totalMass) && cipr && systecodeValidInYear && traceDoc && consent

/-- Source: Portaria 26/2017 [decreto] art. 21 n.º 4 (vigor 1900-01-01). IVV removes entries from the lists on serious or
repeated breach, after a prior hearing. -/
def art21_removal (seriousOrRepeated hearingHeld : Bool) : Bool := seriousOrRepeated && hearingHeld

theorem art21_exactly_half_fails (m : Nat) (a b c d : Bool) : art21_corkMentionOk m (2 * m) a b c d = false := by
  simp [art21_corkMentionOk]

/-! ## Art. 22 — competitions -/

/-- Source: Portaria 26/2017 [decreto] art. 22 n.º 1 (vigor 1900-01-01). A medal may be shown on DO/IG, varietal or
vintage wines if: a) judged against comparable wines; b) vintage identified (or authorised exception); c) single
homogeneous lot from one tank; d) at least 1000 l available in containers ≤ 2 l with non-recoverable closure, properly
labelled (with the GI name for DO/IG wines) — or, n.º 2, larger containers if total volume and containers are clearly
indicated and authenticity is guaranteed by the competition rules; e) for especially low production, lots of at least
100 l for certain categories. -/
def art22_medalOk (comparable vintageOrAuthorised singleLot closureAndLabelOk : Bool)
    (litres maxContainerMl : Nat) (lowProductionCategory n2Clear : Bool) : Bool :=
  comparable && vintageOrAuthorised && singleLot && closureAndLabelOk &&
  decide ((if lowProductionCategory then 100 else 1000) ≤ litres) &&
  (decide (maxContainerMl ≤ 2000) || n2Clear)

theorem art22_floor (c v s k : Bool) (l m : Nat) (low n2 : Bool) (h : art22_medalOk c v s k l m low n2 = true) :
    100 ≤ l ∧ (low = false → 1000 ≤ l) := by
  unfold art22_medalOk at h
  cases low with
  | false => simp at h; exact ⟨by omega, fun _ => by omega⟩
  | true => simp at h; exact ⟨by omega, fun h' => nomatch h'⟩

end Law.Acts.Portaria_26_2017.P007
