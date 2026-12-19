import Law.Common

/-!
# Portaria 325-A/2019 (Programa Apícola Nacional 2020-2022), batch 013

## Articles formalized
art. 2 (triennium 2020-2022, beekeeping year 1 Aug to 31 Jul, 2022 extended to 31 Dec 2022), 3 (d) declaration of
stocks 1 to 30 September; j) controlled zone: 60 % of beekeepers or of hives), 5 (general obligations: five-year
retention after the end of each beekeeping year, five-year non-alienation after payment, no double funding, full
execution and payment before the payment request), 10 (action 1.1 access: 40 % of full time, qualifications or
specific training, 4000 hives / 200 in the autonomous regions), 12 (action 1.1 obligations: 8 hours and 50 % of the
beekeepers, one apiary per beekeeper, one establishment visit per year; unions: two training actions of 4 hours),
13 (action 1.1: 80 %, Anexo II ceiling, full-time ceiling 36 838 € / 52 626 €), 13-F (75 %, 5 000 €), 19 (action 2.1:
90 % / 67,5 % of the Anexo III amounts), 26 (action 2.2: 50 % up to 5 000 €, 100 % up to 10 000 €, 3 000 € per
application), 26-F (75 %, 15 € per beekeeper), 32 (50 %, 10 000 €), 32-F (60 %, 30 000 €), 38 (queens: 50 %, 7,50 €
per queen, one queen per hive up to 50 % of the hives, 3 000 €), 48 (50 % of the national stock, programme), 50
(type 1: 240 000 €/year at 80 %, joint applications > 60 % of the beekeepers, n.º 4 exclusion; type 2: 30 000 €/year
at 30 %), 55 (three quotes above 5 000 €, lowest chosen and executed), 56 (50 % / 40 000 €, 40 % / 32 000 €), 62
(50 % / 5 000 €, 40 % / 4 000 €), 63 (application periods, extra June 2021 periods, which declaration of stocks
counts, five working days to forward), 64 (evaluating entity per action, five working days for the DGAV opinion), 65
(eight working days, at most five working days for documents, suspension), 66 (five / ten working days, hearing of
five working days, five more working days), 67 (priority actions, rate ceilings 90 % / 75 %, reallocation order,
proportional reduction), 67-A (2022 reallocation to action 2.1 up to 85 %).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (`Law.Rate`). Aid amounts are kept exact in 10⁻⁵ cent
  (`Law.scaled`), capped with `aidCapped` (ceilings multiplied by 100000); the text never says how to round.
* Actions are the twelve action numbers named in arts. 63, 64 and 67 (`Acao`). Arts. 13 and 10 belong to action 1.1
  and art. 19 to action 2.1 (same section as arts. 14 and 17, "Plano de Luta contra a Varroose"); the other per-action
  articles are kept as separate functions without asserting their action number.
* Art. 2: a beekeeping year `y` runs from `y-1`-08-01 to `y`-07-31; for 2022 to 2022-12-31 (n.º 2). The reference to
  art. 78 is not modelled here.
* Art. 3 j): "que representem 60 %" (hives) is read as "60 % or more", like the beekeepers' limb.
* Art. 5 c) and h): "cinco anos" is the same calendar date five years later (`plusYears`; 29 February is not
  special-cased). The "lei especial" exception of c) is a parameter.
* Art. 13 n.º 4: the ceiling is stated "relativo a um técnico a tempo completo"; a part-time technician's ceiling is
  read as proportional to the contracted share (`tetoTecnico`). The Anexo II amount is a parameter. N.º 4 gives no
  figure for 2020, so the function returns `none` there (the text in the DB lists only 2021 and 2022).
* Art. 26 n.º 2, 56, 62: "até ao montante máximo" is read as a ceiling on the aid, not on the expense.
* Art. 38: per queen, min(50 % of the price, 7,50 €); the supported number of queens is at most one per hive and at
  most 50 % of the hives (2 q ≤ hives); total capped at 3 000 €.
* Arts. 63 n.º 8, 64-66: deadlines in working days are kept as working-day offsets from the trigger (receipt,
  notification); converting them to calendar dates (holidays) is left out.
* Art. 63 n.º 7: the declaration period "que precede" an application period starting on `s` is that of the last
  September ended before `s` (`anoDeclaracaoRelevante`).
* Art. 67 n.º 2 "aumento proporcional da taxa de apoio, até aos limites máximos": the new rate is
  r · (A + R) / A (A the eligible aid, R the remainder), capped. Two readings of the cap: `taxaReafetadaMin` caps the
  result (min), `taxaReafetada` caps only the increase (never below the base rate).

## Notes (not findings)
* Art. 19 n.º 2 a) puts action 2.1 at 90 % in 2021, above the 75 % ceiling of art. 67 n.º 2 for that action
  (`taxa_2021_acima_teto_67`). Read as a ceiling on the increase, art. 67 simply gives no increase for 2.1 in 2021;
  only a "min" reading would lower the rate (`leituras_67_diferem_2021`). The literal word "aumento" excludes that, so
  this is not a finding. Art. 67-A (85 %, 2022) is expressly exceptional.
* Art. 67: the two priority actions plus the ten of n.º 5 list every one of the twelve actions exactly once
  (`ordem67_cobre_todas`); art. 64 likewise assigns exactly one evaluating entity to each action (total by
  construction of `entidadeAvaliadora`).
* Art. 2 n.º 2 makes beekeeping year 2022 last 518 days (`ano2022_dias`); art. 5 c) retention for that year then runs
  to 2027-12-31 instead of 2027-07-31 (`conservacao_2022`).
* Art. 50: a joint application with 60 % or less of the beekeepers is not type 1 and type 2 covers only individual
  applications of federations and unions, so it has no art. 50 frame (`conjunta60_sem_apoio`); its members can
  still apply individually, and the 60 % threshold is a deliberate condition. Not a finding.
* Art. 63 n.º 5 opens a June 2021 period for beekeeping year 2021, which ends on 2021-07-31; the execution deadline
  is in art. 69 (not in this batch), so nothing is concluded here.
* Art. 63: for beekeeping year 2022, the regular period (January/February 2021) and the extra June 2021 period of
  n.º 6 both count the September 2020 declaration of stocks (`declaracao_2022`).

## Findings
None.

## Left out
Art. 3 a) to c), e) to i) (pure definitions); art. 5 n.º 2; art. 12 n.º 1 f), g), n.º 2 a), c), d), n.º 3 (qualitative
duties, kept as `Bool` inputs only where they bear on compliance); art. 48 b) contents of the programme; art. 63
n.os 1 to 3 (form and nature of applications); art. 65 n.º 3, art. 66 n.º 5 (competences); calendar conversion of
working days.
-/

namespace Law.Acts.Portaria_325_A_2019.P013

open Law

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Aid at rate `r` of expense `x`, capped at `cap` cents; result in 10⁻⁵ cent. -/
def aidCapped (x : Cents) (r : Rate) (cap : Cents) : Int := min (scaled x r) (cap * 100000)

theorem aidCapped_le_cap (x : Cents) (r : Rate) (cap : Cents) : aidCapped x r cap ≤ cap * 100000 := by
  unfold aidCapped; omega

theorem aidCapped_mono (x y : Cents) (r : Rate) (cap : Cents) (hr : 0 ≤ r) (h : x ≤ y) :
    aidCapped x r cap ≤ aidCapped y r cap := by
  unfold aidCapped scaled
  unfold Cents Rate at *
  have : x * r ≤ y * r := Int.mul_le_mul_of_nonneg_right h hr
  omega

/-- Same calendar date `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 2 — temporal scope -/

/-- Source: Portaria 325-A/2019 [decreto] art. 2 n.º 1 (vigor 2021-06-18). The portaria covers beekeeping years
2020, 2021 and 2022. -/
def abrangido (y : Nat) : Bool := 2020 ≤ y && y ≤ 2022

/-- Source: Portaria 325-A/2019 [decreto] art. 2 n.º 1 (vigor 2021-06-18). A beekeeping year starts on 1 August of
the previous year. -/
def inicioAno (y : Nat) : Date := ⟨y - 1, 8, 1⟩

/-- Source: Portaria 325-A/2019 [decreto] art. 2 n.º 1 e n.º 2 (vigor 2021-06-18). A beekeeping year ends on 31 July;
2022 is extended to 31 December 2022. -/
def fimAno (y : Nat) : Date := if y = 2022 then ⟨2022, 12, 31⟩ else ⟨y, 7, 31⟩

/-- Source: Portaria 325-A/2019 [decreto] art. 2 n.º 1 e n.º 2 (vigor 2021-06-18). Date `d` falls in beekeeping
year `y` of the triennium. -/
def noAno (y : Nat) (d : Date) : Prop := abrangido y = true ∧ inicioAno y ≤ d ∧ d ≤ fimAno y

/-- Even with the 2022 extension, no date falls in two beekeeping years of the triennium. -/
theorem anos_disjuntos (y y' : Nat) (d : Date) (h : noAno y d) (h' : noAno y' d) : y = y' := by
  have k : ∀ y, (fimAno y).key = if y = 2022 then 20221231 else y * 10000 + 731 := by
    intro y; unfold fimAno; split <;> simp [Date.key]
  have i : ∀ y, (inicioAno y).key = (y - 1) * 10000 + 801 := by intro y; simp [inicioAno, Date.key]
  obtain ⟨a, b, c⟩ := h
  obtain ⟨a', b', c'⟩ := h'
  simp only [abrangido, Bool.and_eq_true, decide_eq_true_eq] at a a'
  change (inicioAno y).key ≤ d.key at b
  change (inicioAno y').key ≤ d.key at b'
  change d.key ≤ (fimAno y).key at c
  change d.key ≤ (fimAno y').key at c'
  rw [i] at b b'
  rw [k] at c c'
  split at c <;> split at c' <;> omega

/-- The three years are contiguous: the day after the end of 2020 (2021) is the start of 2021 (2022). -/
theorem anos_contiguos :
    (fimAno 2020).addDays 1 = inicioAno 2021 ∧ (fimAno 2021).addDays 1 = inicioAno 2022 := by decide +kernel

/-- With the extension, beekeeping year 2022 lasts 518 days (2021-08-01 to 2022-12-31). -/
theorem ano2022_dias : (fimAno 2022).toDays + 1 - (inicioAno 2022).toDays = 518 := by decide +kernel

/-! ## Art. 3 — definitions with a decidable content -/

/-- Source: Portaria 325-A/2019 [decreto] art. 3 d) (vigor 1900-01-01). The declaration of stocks is made from 1 to
30 September of each year. -/
def periodoDeclaracao (y : Nat) (d : Date) : Bool := d.y == y && d.m == 9 && 1 ≤ d.d && d.d ≤ 30

/-- Source: Portaria 325-A/2019 [decreto] art. 3 j) (vigor 1900-01-01). Controlled zone: recognised area whose
participating beekeepers are at least 60 % of those registered there, or hold 60 % of the hives there, and which
meets the requirements of DL 203/2005 (input). -/
def zonaControlada (reconhecida cumpreRequisitos : Bool)
    (apicultoresZona apicultoresRegistados colmeiasZona colmeiasTotal : Nat) : Bool :=
  reconhecida && cumpreRequisitos &&
    (100 * apicultoresZona ≥ 60 * apicultoresRegistados || 100 * colmeiasZona ≥ 60 * colmeiasTotal)

/-! ## Art. 5 — general obligations -/

/-- Source: Portaria 325-A/2019 [decreto] art. 5 n.º 1 c) (vigor 2021-06-18). Documents are kept for five years
after the end of the beekeeping year, unless a special law fixes another period (`prazoEspecial`). -/
def conservarAte (y : Nat) (prazoEspecial : Option Date) : Date :=
  prazoEspecial.getD (plusYears (fimAno y) 5)

theorem conservacao_2022 : conservarAte 2022 none = ⟨2027, 12, 31⟩ ∧ conservarAte 2021 none = ⟨2026, 7, 31⟩ := by
  decide +kernel

/-- Source: Portaria 325-A/2019 [decreto] art. 5 n.º 1 h) (vigor 2021-06-18). Supported equipment must be kept and
functional for five years from the payment date. -/
def manterAte (pagamento : Date) : Date := plusYears pagamento 5

/-- Facts relevant to art. 5 n.º 1. -/
structure Factos5 where
  executouNosPrazos : Bool       -- a) (deadlines of art. 69)
  contaEspecifica : Bool         -- b)
  documentosAte : Date           -- c) date until which the documents are kept
  aceitaControlo : Bool          -- d)
  outrosApoiosPublicos : Bool    -- e)
  dataExecucaoPagamento : Date   -- f) date by which every action was carried out and paid
  dataPedidoPagamento : Date     -- f)
  apicultoresPermanecem : Bool   -- g)
  equipamentoMantidoAte : Date   -- h)

/-- Source: Portaria 325-A/2019 [decreto] art. 5 n.º 1 (vigor 2021-06-18). The beneficiary meets the general
obligations a) to h) for beekeeping year `y`, with payment on `pagamento`. -/
def cumpre5 (y : Nat) (prazoEspecial : Option Date) (pagamento : Date) (f : Factos5) : Prop :=
  f.executouNosPrazos = true ∧ f.contaEspecifica = true ∧ conservarAte y prazoEspecial ≤ f.documentosAte ∧
  f.aceitaControlo = true ∧ f.outrosApoiosPublicos = false ∧ f.dataExecucaoPagamento < f.dataPedidoPagamento ∧
  f.apicultoresPermanecem = true ∧ manterAte pagamento ≤ f.equipamentoMantidoAte

/-! ## Art. 10 — access to action 1.1 -/

/-- Source: Portaria 325-A/2019 [decreto] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Access conditions of action 1.1:
contract with at least 40 % of full time, a higher-education degree in the listed fields with a beekeeping component
or, failing it, specific training completed by the approval date (`formacaoAteAprovacao`), and at least 4000 hives
(200 in the autonomous regions) registered in SNIRA. -/
def acesso10 (tempoAfetacao : Rate) (grauSuperiorArea componenteApicola formacaoAteAprovacao : Bool)
    (regiaoAutonoma : Bool) (colmeias : Nat) : Bool :=
  decide (tempoAfetacao ≥ 40000) && grauSuperiorArea && (componenteApicola || formacaoAteAprovacao) &&
    decide (colmeias ≥ (if regiaoAutonoma then 200 else 4000))

/-! ## Art. 12 — specific obligations of action 1.1 -/

/-- Source: Portaria 325-A/2019 [decreto] art. 12 n.º 1 a) c) d) (vigor 1900-01-01). OP, associations and cooperatives:
dissemination actions of at least 8 hours in total with at least 50 % of the enrolled beekeepers taking part; at
least one apiary visited per enrolled beekeeper; at least one visit per beekeeping year to the establishments. -/
def cumpre12n1 (horasDivulgacao participantes inscritos : Nat) (visitasApiario : List Nat)
    (visitasEstabelecimentos : Nat) : Bool :=
  decide (horasDivulgacao ≥ 8) && decide (2 * participantes ≥ inscritos) &&
    decide (visitasApiario.length = inscritos) && visitasApiario.all (· ≥ 1) && decide (visitasEstabelecimentos ≥ 1)

/-- Source: Portaria 325-A/2019 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). Unions and federations: at least two
training actions for technicians, each of at least four hours (durations in hours). -/
def cumpre12n2 (acoesFormacao : List Nat) : Bool :=
  decide ((acoesFormacao.filter (· ≥ 4)).length ≥ 2)

/-! ## Art. 13 — action 1.1 support -/

/-- Source: Portaria 325-A/2019 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Ceiling of eligible expense for a
full-time technician: 36 838 € (2021), 52 626 € (2022); no figure given for other years. -/
def tetoTempoCompleto (y : Nat) : Option Cents :=
  if y = 2021 then some 3683800 else if y = 2022 then some 5262600 else none

/-- Source: Portaria 325-A/2019 [decreto] art. 13 n.º 3 e n.º 4 (vigor 1900-01-01). Eligible expense: the
technician's cost for the contracted time, at most the Anexo II amount for the hives in the application (parameter)
and the full-time ceiling scaled by the contracted share (reading). -/
def despesaElegivel13 (y : Nat) (custoTecnico anexoII : Cents) (tempoAfetacao : Rate) : Option Cents :=
  (tetoTempoCompleto y).map fun t => min custoTecnico (min anexoII (t * tempoAfetacao / cem))

/-- Source: Portaria 325-A/2019 [decreto] art. 13 n.º 1 e n.º 2 (vigor 1900-01-01). Support: 80 % of the eligible
expense (10⁻⁵ cent). -/
def apoio13 (y : Nat) (custoTecnico anexoII : Cents) (tempoAfetacao : Rate) : Option Int :=
  (despesaElegivel13 y custoTecnico anexoII tempoAfetacao).map (scaled · 80000)

/-- Whatever the technician's cost, the 2022 eligible expense never exceeds the full-time ceiling scaled by the
contracted share. -/
theorem despesa13_teto_2022 (c a : Cents) (s : Rate) :
    ∀ v, despesaElegivel13 2022 c a s = some v → v ≤ 5262600 * s / 100000 := by
  intro v h
  simp only [despesaElegivel13, tetoTempoCompleto, cem] at h
  simp at h
  subst h
  unfold Cents Rate at *
  omega

/-! ## Arts. 13-F, 26, 26-F, 32, 32-F — rate and ceiling of other actions -/

/-- Source: Portaria 325-A/2019 [decreto] art. 13-F n.º 2 e n.º 3 (vigor 2021-06-18). 75 % of the eligible expense,
at most 5 000 € per beneficiary. -/
def apoio13F (x : Cents) : Int := aidCapped x 75000 500000

/-- Source: Portaria 325-A/2019 [decreto] art. 26 n.º 2 a) (vigor 1900-01-01). Vespa velutina material (art. 24 a)):
50 % of the expense, at most 5 000 € per beneficiary. -/
def apoio26a (x : Cents) : Int := aidCapped x 50000 500000

/-- Source: Portaria 325-A/2019 [decreto] art. 26 n.º 2 b) (vigor 1900-01-01). Sentinel-apiary equipment (art. 24 b)):
100 % of the expense, at most 10 000 € per beneficiary. -/
def apoio26b (x : Cents) : Int := aidCapped x 100000 1000000

/-- Source: Portaria 325-A/2019 [decreto] art. 26 n.º 1 e n.º 3 (vigor 1900-01-01). Dissemination actions (art. 21 b)):
simplified cost of 3 000 € per application (10⁻⁵ cent). -/
def apoio26divulgacao : Int := 300000 * 100000

/-- Source: Portaria 325-A/2019 [decreto] art. 26-F n.º 2 (vigor 2021-06-18). 75 % of the eligible expense, at most
15 € per beekeeper in the application. -/
def apoio26F (x : Cents) (apicultores : Nat) : Int := aidCapped x 75000 (1500 * apicultores)

/-- Source: Portaria 325-A/2019 [decreto] art. 32 n.º 2 e n.º 3 (vigor 1900-01-01). 50 % of the cost of the services
of art. 30, at most 10 000 € per beneficiary. -/
def apoio32 (x : Cents) : Int := aidCapped x 50000 1000000

/-- Source: Portaria 325-A/2019 [decreto] art. 32-F n.º 2 e n.º 3 (vigor 2021-06-18). 60 % of the expense, at most
30 000 € per beneficiary. -/
def apoio32F (x : Cents) : Int := aidCapped x 60000 3000000

/-- Art. 26: the 5 000 € ceiling of a) binds from 10 000 € of expense, the 10 000 € ceiling of b) also from
10 000 €. -/
theorem tetos26_ativos (x : Cents) (h : x ≥ 1000000) :
    apoio26a x = 500000 * 100000 ∧ apoio26b x = 1000000 * 100000 := by
  unfold apoio26a apoio26b aidCapped scaled; unfold Cents Rate at *; omega

/-! ## Art. 19 — action 2.1 (simplified costs) -/

/-- Source: Portaria 325-A/2019 [decreto] art. 19 n.º 2 (vigor 2021-06-18). Support rate on the Anexo III amounts:
90 % for applications already approved for 2021, 67,5 % for 2022. -/
def taxa19 (y : Nat) (jaAprovada : Bool) : Option Rate :=
  if y = 2021 ∧ jaAprovada then some 90000 else if y = 2022 then some 67500 else none

/-- Source: Portaria 325-A/2019 [decreto] art. 19 n.º 1 e n.º 2 (vigor 2021-06-18). Support: rate × Anexo III amount
(parameter), in 10⁻⁵ cent. -/
def apoio19 (y : Nat) (jaAprovada : Bool) (montanteAnexoIII : Cents) : Option Int :=
  (taxa19 y jaAprovada).map (scaled montanteAnexoIII)

/-! ## Art. 38 — autochthonous queens -/

/-- Source: Portaria 325-A/2019 [decreto] art. 38 n.º 2 e n.º 3 (vigor 1900-01-01). `q` fertilised queens bought at
`preco` each: per queen min(50 % of the price, 7,50 €); at most one queen per hive and 50 % of the hives
(2·q ≤ hives); at most 3 000 € per beneficiary (10⁻⁵ cent). -/
def apoio38 (q colmeias : Nat) (preco : Cents) : Int :=
  min (Int.ofNat (min q (colmeias / 2)) * min (scaled preco 50000) (750 * 100000)) (300000 * 100000)

/-- With fewer than 800 hives the 3 000 € ceiling can never be reached (at most 399 queens × 7,50 €). -/
theorem apoio38_teto_inatingivel (q colmeias : Nat) (preco : Cents) (h : colmeias < 800) :
    apoio38 q colmeias preco < 300000 * 100000 := by
  unfold apoio38
  have h1 : min q (colmeias / 2) ≤ 399 := by omega
  have h2 : min (scaled preco 50000) (750 * 100000) ≤ 750 * 100000 := Int.min_le_right _ _
  have h3 : (Int.ofNat (min q (colmeias / 2))) ≤ 399 := by simp; omega
  have h0 : (0 : Int) ≤ Int.ofNat (min q (colmeias / 2)) := Int.natCast_nonneg _
  have : Int.ofNat (min q (colmeias / 2)) * min (scaled preco 50000) (750 * 100000) ≤ 399 * (750 * 100000) := by
    by_cases hm : min (scaled preco 50000) (750 * 100000) ≤ 0
    · have := Int.mul_le_mul_of_nonneg_left hm h0; omega
    · have := Int.mul_le_mul h3 h2 (by omega) (by omega); omega
  omega

/-- With at least 800 hives, 400 queens and a price of at least 15 €, the ceiling binds exactly. -/
theorem apoio38_teto_atingido (q colmeias : Nat) (preco : Cents) (hc : colmeias ≥ 800) (hq : q ≥ 400)
    (hp : preco ≥ 1500) : apoio38 q colmeias preco = 300000 * 100000 := by
  unfold apoio38 scaled
  unfold Cents Rate at *
  have e : min (preco * 50000) (750 * 100000) = 750 * 100000 := by omega
  rw [e]
  have h3 : (400 : Int) ≤ Int.ofNat (min q (colmeias / 2)) := by simp; omega
  omega

/-! ## Arts. 48 and 50 — marketing (action 6.1) -/

/-- Source: Portaria 325-A/2019 [decreto] art. 48 (vigor 1900-01-01). Applicants represent, alone or jointly, at least
50 % of the national stock registered in SNIRA, and present the marketing programme. -/
def acesso48 (efetivoRepresentado efetivoNacional : Nat) (programa : Bool) : Bool :=
  decide (2 * efetivoRepresentado ≥ efetivoNacional) && programa

/-- Kind of applicant under art. 50. -/
inductive Candidato50 where
  | oiNacional
  /-- Joint application of confederations, federations or unions. -/
  | conjunta (apicultoresRepresentados apicultoresSNIRA : Nat) (soNivelSuperiorEFiliadas : Bool)
  | federacaoUniaoIndividual
  | outro

/-- Source: Portaria 325-A/2019 [decreto] art. 50 n.º 2 a) e n.º 4 (vigor 1900-01-01). Type 1 applies to national OI
and to joint applications representing more than 60 % of the beekeepers registered in SNIRA; an application of a
higher-level entity with only its affiliates is not joint. -/
def tipo1 : Candidato50 → Bool
  | .oiNacional => true
  | .conjunta a t soSup => !soSup && decide (100 * a > 60 * t)
  | _ => false

/-- Source: Portaria 325-A/2019 [decreto] art. 50 n.º 2 e n.º 3 (vigor 1900-01-01). Annual support: type 1 80 % up to
240 000 €/year; type 2 (individual federations and unions) 30 % up to 30 000 €/year. -/
def apoio50 (c : Candidato50) (despesaAnual : Cents) : Option Int :=
  if tipo1 c then some (aidCapped despesaAnual 80000 24000000)
  else match c with
    | .federacaoUniaoIndividual => some (aidCapped despesaAnual 30000 3000000)
    | _ => none

/-- A joint application of exactly 60 % of the beekeepers is not type 1 ("mais de 60 %"), and then gets no aid under
art. 50 at all (type 2 covers only individual applications). -/
theorem conjunta60_sem_apoio : apoio50 (.conjunta 60 100 false) 1000000 = none := by decide

/-! ## Art. 55 — three quotes -/

/-- Source: Portaria 325-A/2019 [decreto] art. 55 (vigor 1900-01-01). For an investment above 5 000 €, at least three
quotes, the cheapest chosen and the expense executed with that supplier. -/
def cumpre55 (investimento : Cents) (orcamentos : List Cents) (escolhido : Cents) (executadoComEscolhido : Bool) :
    Prop :=
  investimento ≤ 500000 ∨
    (orcamentos.length ≥ 3 ∧ escolhido ∈ orcamentos ∧ (∀ o ∈ orcamentos, escolhido ≤ o) ∧
      executadoComEscolhido = true)

/-! ## Arts. 56 and 62 — honey processing and analyses -/

/-- Beneficiary kind for arts. 56 and 62. -/
inductive Benef where
  | op            -- OP recognised for honey
  | assocCoop     -- associations and cooperatives
  | outro

/-- Source: Portaria 325-A/2019 [decreto] art. 56 n.º 2 (vigor 1900-01-01). OP: 50 % up to 40 000 €/year; associations
and cooperatives: 40 % up to 32 000 €/year. -/
def apoio56 : Benef → Cents → Option Int
  | .op, x => some (aidCapped x 50000 4000000)
  | .assocCoop, x => some (aidCapped x 40000 3200000)
  | .outro, _ => none

/-- Source: Portaria 325-A/2019 [decreto] art. 62 n.º 2 (vigor 1900-01-01). OP: 50 % of the analyses up to 5 000 €;
associations and cooperatives: 40 % up to 4 000 €. -/
def apoio62 : Benef → Cents → Option Int
  | .op, x => some (aidCapped x 50000 500000)
  | .assocCoop, x => some (aidCapped x 40000 400000)
  | .outro, _ => none

/-- For the same expense an OP never gets less than an association (both art. 56 and art. 62). -/
theorem op_ge_assoc (x : Cents) (hx : 0 ≤ x) :
    (∀ a b, apoio56 .op x = some a → apoio56 .assocCoop x = some b → b ≤ a) ∧
    (∀ a b, apoio62 .op x = some a → apoio62 .assocCoop x = some b → b ≤ a) := by
  refine ⟨?_, ?_⟩ <;> intro a b ha hb <;> simp only [apoio56, apoio62, Option.some.injEq] at ha hb <;>
    subst ha hb <;> unfold aidCapped scaled <;> unfold Cents Rate at * <;> omega

/-! ## Actions -/

/-- The twelve actions of the programme named in arts. 63, 64 and 67. -/
inductive Acao where
  | a11 | a12 | a21 | a22 | a23 | a31 | a32 | a41 | a51 | a61 | a71 | a72
  deriving DecidableEq, Repr

def todasAcoes : List Acao := [.a11, .a12, .a21, .a22, .a23, .a31, .a32, .a41, .a51, .a61, .a71, .a72]

/-! ## Art. 63 — applications -/

/-- Source: Portaria 325-A/2019 [decreto] art. 63 n.º 2 (vigor 2021-06-18). Actions 5.1, 6.1 and 7.1 may be
multi-annual; all others are annual. -/
def podePlurianual (a : Acao) : Bool := a == .a51 || a == .a61 || a == .a71

/-- Source: Portaria 325-A/2019 [decreto] art. 63 n.º 4, n.º 5 e n.º 6 (vigor 2021-06-18). An application for action
`a` and beekeeping year `y` may be submitted on `d`: from 15 January to 15 February before the start of the year
(i.e. of year `y-1`); for 2021 also 21-30 June 2021 for actions 1.2, 2.3, 3.2 and 7.1; for 2022 also 21-30 June 2021
for action 7.1. Beekeeping year 2020 (art. 78 n.º 1) is not modelled here. -/
def podeCandidatar (a : Acao) (y : Nat) (d : Date) : Bool :=
  let regular := decide (y ≥ 2021) && decide ((⟨y - 1, 1, 15⟩ : Date) ≤ d) && decide (d ≤ ⟨y - 1, 2, 15⟩)
  let junho2021 := decide ((⟨2021, 6, 21⟩ : Date) ≤ d) && decide (d ≤ ⟨2021, 6, 30⟩)
  regular ||
    (y == 2021 && junho2021 && (a == .a12 || a == .a23 || a == .a32 || a == .a71)) ||
    (y == 2022 && junho2021 && a == .a71)

/-- Source: Portaria 325-A/2019 [decreto] art. 63 n.º 7 (vigor 2021-06-18). The declaration of stocks that counts is
that of the annual declaration period (1-30 September, art. 3 d)) preceding the application period starting on `s`. -/
def anoDeclaracaoRelevante (s : Date) : Nat := if s.m ≥ 10 then s.y else s.y - 1

theorem declaracao_2022 :
    anoDeclaracaoRelevante ⟨2021, 1, 15⟩ = 2020 ∧ anoDeclaracaoRelevante ⟨2021, 6, 21⟩ = 2020 := by decide

/-- Source: Portaria 325-A/2019 [decreto] art. 63 n.º 8 (vigor 2021-06-18). IFAP forwards admitted applications to
the evaluating entities within five working days after the end of the period (working-day offset). -/
def prazoEnvioEA : Nat := 5

/-! ## Art. 64 — evaluating entities -/

inductive EA where
  | drap | dgav | iniav | gpp
  deriving DecidableEq, Repr

/-- Source: Portaria 325-A/2019 [decreto] art. 64 n.º 1 (vigor 2021-06-18). Evaluating entity of each action (DRAP and
DGAV, or the competent services of the autonomous regions). -/
def entidadeAvaliadora : Acao → EA
  | .a11 | .a12 | .a31 | .a32 | .a71 => .drap
  | .a21 | .a23 | .a41 | .a72 => .dgav
  | .a22 | .a51 => .iniav
  | .a61 => .gpp

/-- Source: Portaria 325-A/2019 [decreto] art. 64 n.º 2 (vigor 2021-06-18). For dissemination of the Vespa velutina
manual (action 2.2), INIAV asks DGAV for an opinion, due within five working days of the request. -/
def precisaParecerDGAV (a : Acao) (divulgacaoManual : Bool) : Bool := a == .a22 && divulgacaoManual

/-- Source: Portaria 325-A/2019 [decreto] art. 64 n.º 2 (vigor 2021-06-18). Working days for the DGAV opinion. -/
def prazoParecerDGAV : Nat := 5

/-! ## Art. 65 — evaluation -/

/-- Source: Portaria 325-A/2019 [decreto] art. 65 n.º 1 e n.º 2 (vigor 2021-06-18). Working days, from receipt of the
request, for the evaluating entity's binding opinion: eight, plus the suspension while the applicant's period for
documents runs (`pedidoDocs = some p`, p working days fixed in the notification). -/
def prazoParecerEA (pedidoDocs : Option Nat) : Nat := 8 + pedidoDocs.getD 0

/-- Source: Portaria 325-A/2019 [decreto] art. 65 n.º 2 (vigor 2021-06-18). The period given to the applicant is at
most five working days; failing to answer within it means rejection. -/
def notificacaoValida (p : Nat) : Bool := p ≤ 5

/-- Source: Portaria 325-A/2019 [decreto] art. 65 n.º 2 (vigor 2021-06-18). Outcome of a documents request: the
application survives only if the applicant answered within the period. -/
def sobrevive65 (prazo diaResposta : Nat) : Bool := diaResposta ≤ prazo

/-- With a valid notification the binding opinion is due at most 13 working days after the request. -/
theorem prazoParecerEA_max (p : Option Nat) (h : ∀ k, p = some k → notificacaoValida k = true) :
    prazoParecerEA p ≤ 13 := by
  cases p with
  | none => decide
  | some k => have := h k rfl; simp [notificacaoValida] at this; simp [prazoParecerEA]; omega

/-! ## Art. 66 — approval -/

/-- Source: Portaria 325-A/2019 [decreto] art. 66 n.º 1 (vigor 2021-06-18). After an unfavourable opinion, IFAP
notifies non-approval within five working days of receiving the applications from the evaluating entities. -/
def prazoNaoAprovacao : Nat := 5

/-- Source: Portaria 325-A/2019 [decreto] art. 66 n.º 3 e n.º 4 (vigor 2021-06-18). Deadline (working days after
IFAP receives the applications from the evaluating entities) for the decision: ten working days; when a proportional
reduction under art. 67 n.º 6 requires a hearing notified on working day `h`, five working days for the applicant
and five more for the decision (h + 10). -/
def prazoDecisao (audiencia : Option Nat) : Nat :=
  match audiencia with
  | none => 10
  | some h => h + 5 + 5

/-- A hearing notified after the first working day pushes the decision past the ordinary ten working days. -/
theorem audiencia_alarga (h : Nat) (hh : h ≥ 1) : prazoDecisao (some h) > prazoDecisao none := by
  simp [prazoDecisao]; omega

/-! ## Art. 67 — budget management -/

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 1 (vigor 2021-06-18). Actions 1.1 and 2.1 are priority. -/
def prioritaria (a : Acao) : Bool := a == .a11 || a == .a21

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 2 (vigor 2021-06-18). Ceilings of the reallocated rate: 90 %
for action 1.1, 75 % for action 2.1. -/
def tetoTaxa67 : Acao → Option Rate
  | .a11 => some 90000
  | .a21 => some 75000
  | _ => none

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 3 e n.º 4 (vigor 2021-06-18). Reallocation of non-priority
remainders to the priority actions: action 2.1 first. -/
def ordemPrioritarias : List Acao := [.a21, .a11]

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 5 (vigor 2021-06-18). Order in which remainders go to deficient
non-priority actions once the priority actions are satisfied. -/
def ordemNaoPrioritarias : List Acao := [.a41, .a22, .a12, .a23, .a32, .a71, .a72, .a31, .a51, .a61]

/-- The priority and non-priority orders together list every action exactly once. -/
theorem ordem67_cobre_todas :
    (ordemPrioritarias ++ ordemNaoPrioritarias).length = todasAcoes.length ∧
    todasAcoes.all (fun a => (ordemPrioritarias ++ ordemNaoPrioritarias).contains a) ∧
    ordemNaoPrioritarias.all (fun a => !prioritaria a) := by decide

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 2 (vigor 2021-06-18). Proportional increase of the rate `r`
when a remainder `R` is redistributed over eligible aid `A`, capped at `teto` — reading where only the increase is
capped (never below the base rate). -/
def taxaReafetada (r teto : Rate) (A R : Nat) : Rate :=
  if A = 0 then r else max r (min teto (r * (A + R) / A))

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 2 (vigor 2021-06-18). Alternative reading: the resulting rate
itself is capped (min). -/
def taxaReafetadaMin (r teto : Rate) (A R : Nat) : Rate :=
  if A = 0 then r else min teto (r * (A + R) / A)

/-- Source: Portaria 325-A/2019 [decreto] art. 67 n.º 6 (vigor 2021-06-18). Proportional reduction of each
application's aid when the action's total eligible aid exceeds its budget (floor; rounding not stated). -/
def reducaoProporcional (apoio total orcamento : Nat) : Nat :=
  if total > orcamento then apoio * orcamento / total else apoio

theorem reducao_nao_aumenta (apoio total orcamento : Nat) : reducaoProporcional apoio total orcamento ≤ apoio := by
  unfold reducaoProporcional
  split
  · rename_i h
    exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm total]; exact Nat.mul_le_mul_left apoio (Nat.le_of_lt h))
  · exact Nat.le_refl _

theorem taxaReafetada_ge (r teto : Rate) (A R : Nat) : r ≤ taxaReafetada r teto A R := by
  unfold taxaReafetada; unfold Rate at *; split <;> omega

/-- Action 2.1 in 2021 (art. 19: 90 %) already exceeds its art. 67 n.º 2 ceiling (75 %). -/
theorem taxa_2021_acima_teto_67 : ∃ r t, taxa19 2021 true = some r ∧ tetoTaxa67 .a21 = some t ∧ r > t := by
  exact ⟨90000, 75000, by decide, rfl, by decide⟩

/-- The two readings of the art. 67 n.º 2 ceiling differ for action 2.1 in 2021: capping the result would lower the
90 % rate to 75 %, capping the increase leaves it at 90 %. -/
theorem leituras_67_diferem_2021 :
    taxaReafetada 90000 75000 100 10 = 90000 ∧ taxaReafetadaMin 90000 75000 100 10 = 75000 := by decide

/-! ## Art. 67-A — exceptional 2022 reallocation -/

/-- Source: Portaria 325-A/2019 [decreto] art. 67-A n.º 1 e n.º 2 (vigor 2022-06-16). After art. 67, any remaining
budget goes to action 2.1 by a proportional increase of the rate up to 85 %, for approved (including amended)
applications and payment requests of beekeeping year 2022. -/
def taxa67A (y : Nat) (r : Rate) (A R : Nat) : Rate :=
  if y = 2022 then taxaReafetada r 85000 A R else r

/-- In 2022 the art. 19 rate of 67,5 % can be raised to at most 85 %, ten points above the ordinary art. 67 ceiling. -/
theorem taxa67A_max (A R : Nat) : taxa67A 2022 67500 A R ≤ 85000 := by
  unfold taxa67A taxaReafetada; unfold Rate at *; simp only [if_true]; split <;> omega

end Law.Acts.Portaria_325_A_2019.P013
