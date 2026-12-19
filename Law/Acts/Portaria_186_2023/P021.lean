import Law.Common

/-!
# Portaria 186/2023 (Regulamento do Mar 2030), batch 021

## Articles formalized
* Secção X (data collection, control and inspection): art. 116 (eligible expenses by operation type, the 60 % use
  condition for patrol vessels and aircraft), art. 118 (support rates 85 % / 100 %, highest rate wins).
* Secção XI: art. 126 (support rates 50 / 60 / 75 / 100 %, highest rate wins).
* Secção XII (production and marketing plans): art. 135 (grant = rate × eligible expenses; annual cap 11 / 10 / 9 / 8 %
  of the average value of marketed production over the three previous calendar years, by year; 750 000 € per plan;
  25 staff), art. 136 (75 %).
* Secção XIII: art. 141 (minimum eligible investment 5 000 €), art. 146 (50 / 60 / 100 % by beneficiary of art. 142).
* Secção XIV (local development, GAL): art. 154 (grant modalities; flat rate of 40 % of direct staff costs),
  art. 155 (rates), art. 156 (who analyses and decides, 35 working days for the opinion, hearing, homologation).
* Secção XV: art. 166 (50 % private / 100 % public), art. 167 (DGPM opinion within 15 working days, silence =
  favourable; the managing authority replaces the DGPM when it applies or on conflict of interest).

## Modelling choices and readings
* Rates are `Law.Rate` (milli-percent, 1 % = 1000); money is `Law.Cents`. Grants are kept exact as
  `Law.scaled` (10⁻⁵ cent); the statute gives no rounding. Caps are compared in the same unit.
* "Até X %" is encoded as the maximum rate; the actual rate is any value up to it (`rateOk`).
* The "highest rate wins" rules (118 n.º 2, 126 n.º 3, 155 n.º 3) are encoded as a maximum over every alínea the
  operation qualifies for; the general rate of n.º 1 (126, 155) applies only when no alínea of n.º 2 applies, and is
  in any case the lowest.
* Classifications that turn on judgment (public body, collective interest, innovative features, small-scale coastal
  fishing, membership in an art. 112 / 142 / 150 alínea) are `Bool` inputs.
* Periods "em dias úteis" are counted on an index of working days (`Nat`), supplied by the caller; the CPA calendar
  is not modelled. "No prazo máximo de n dias úteis a contar de s" is `d ≤ s + n`.
* Art. 135 n.º 2: the year of the annual support is an input; "os restantes apoios anuais" covers every year other
  than 2023, 2024 and 2025. Recently recognised producer organisations (n.º 3) use the same cap, measured on their
  members' production: the caller supplies the relevant average. The 25-staff limit of n.º 4 is a check on the staff
  count considered.
* Art. 154 n.º 2 b) i): the hourly rate is fixed by the call (aviso); it is a parameter.

## Two readings (note, not a finding)
* Art. 155 n.º 2 d) iii) «Que sejam de interesse coletivo, tenham um beneficiário coletivo ou tenham características
  inovadoras, se for caso disso, a nível local, e assegurem o acesso público aos seus resultados» lists the middle
  conditions with "ou", where art. 126 n.º 2 c) ii) uses "e". Read with "ou", any collective beneficiary of a
  collective-interest operation with public access to results gets 100 % instead of 60 % (alínea a)).
  `art155_leituras_diferem` gives the exact case. The text is the DB text; both readings are kept (`Leitura155`).

## Notes (not findings)
* Art. 116 opens "designadamente" and its alínea c) says "entre outras": the lists are open; only the 60 % use
  condition of c) vii) is a decidable restriction.
* Art. 116 a) xi) and c) viii) both cover vehicle leasing, the same item for two operation types.
* Art. 135 n.º 2 a)–c) refer to the support for 2023–2025; d) remains in force.
* Art. 167 n.º 2 attaches the tacit favourable opinion to "o parecer referido no número anterior" (the DGPM's); it is
  not applied to the managing authority's opinion of n.º 3.

## Left out
Art. 116 lists of expense types (open lists, encoded only as the mapping of list to operation type); art. 154 n.º 3
(the call chooses the modality and may set a cap: a parameter); art. 156 n.º 1 (content of the opinion) and n.º 5
(hearing under the CPA, encoded only as a precondition of the final decision); art. 167 n.º 1 (competence of the DGPM).
-/

namespace Law.Acts.Portaria_186_2023.P021

open Law

/-- An actual rate respects a maximum rate "de até". -/
def rateOk (max r : Rate) : Bool := decide (0 ≤ r) && decide (r ≤ max)

/-- Grant (exact, in 10⁻⁵ cent) at rate `r` on eligible expenses `e`. -/
def grant (e : Cents) (r : Rate) : Int := scaled e r

/-! ## Art. 116 — eligible expenses (Secção X) -/

/-- Operation type of art. 112: alínea a) (data collection) or alínea b) with its subalínea (control). -/
inductive Tipo112 where
  | recolhaDados
  | controlo (sub : Nat)
  deriving DecidableEq, Repr

/-- Which list of art. 116 governs. -/
inductive Lista116 where
  | a | b | c | nenhuma
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 116 (vigor 2024-11-29). Alínea a) lists expenses for art. 112 a)
operations, b) for art. 112 b) i), c) for art. 112 b) ii) to xv). -/
def lista116 : Tipo112 → Lista116
  | .recolhaDados => .a
  | .controlo s => if s = 1 then .b else if 2 ≤ s ∧ s ≤ 15 then .c else .nenhuma

/-- Source: Portaria 186/2023 [anexo] art. 116 c) vii) (vigor 2024-11-29). Acquisition or modernisation of patrol
vessels and aircraft is eligible only if used for fisheries control in at least 60 % of their annual use time.
`controlTime` and `totalTime` are in any common unit. -/
def patrulhaElegivel (t : Tipo112) (controlTime totalTime : Nat) : Bool :=
  lista116 t == .c && decide (100 * controlTime ≥ 60 * totalTime)

/-- The 60 % condition has a sharp threshold: exactly 60 % qualifies, any share below does not. -/
theorem patrulha_limiar (s total : Nat) (hs : 2 ≤ s ∧ s ≤ 15) :
    patrulhaElegivel (.controlo s) (60 * total) (100 * total) = true ∧
    (∀ c, 100 * c < 60 * total → patrulhaElegivel (.controlo s) c total = false) := by
  have h1 : s ≠ 1 := by omega
  have hl : lista116 (.controlo s) = .c := by simp [lista116, h1, hs]
  refine ⟨?_, ?_⟩
  · simp [patrulhaElegivel, hl]; omega
  · intro c hc; simp [patrulhaElegivel, hl]; omega

/-! ## Art. 118 — support rates (Secção X) -/

/-- An operation of Secção X, as far as art. 118 needs it. -/
structure Op118 where
  tipo : Tipo112
  organismoPublico : Bool
  pequenaPescaCosteira : Bool

/-- Source: Portaria 186/2023 [anexo] art. 118 n.ºs 1 e 2 (vigor 2024-11-29). Up to 85 % for art. 112 b) operations;
up to 100 % for art. 112 a) operations, public beneficiaries or small-scale coastal fishing; the highest applicable
maximum rate applies. -/
def taxa118 (o : Op118) : Rate :=
  let is100 := (o.tipo == .recolhaDados) || o.organismoPublico || o.pequenaPescaCosteira
  if is100 then 100000 else 85000

/-- Every Secção X operation gets 85 % or 100 %; a private control operation outside small-scale coastal fishing
is the only 85 % case. -/
theorem taxa118_valores (o : Op118) :
    (taxa118 o = 85000 ↔ (o.tipo ≠ .recolhaDados ∧ o.organismoPublico = false ∧ o.pequenaPescaCosteira = false)) ∧
    (taxa118 o = 85000 ∨ taxa118 o = 100000) := by
  cases o with
  | mk t p q => cases t <;> cases p <;> cases q <;> simp [taxa118]

/-! ## Art. 126 — support rates (Secção XI) -/

structure Op126 where
  orgAquicultoresOuColetivo : Bool
  orgProdutores : Bool
  organismoPublico : Bool
  interesseColetivo : Bool
  beneficiarioColetivo : Bool
  inovadoraOuAcessoPublico : Bool

/-- Source: Portaria 186/2023 [anexo] art. 126 n.ºs 1 a 3 (vigor 2023-10-31). 50 % in general; up to 60 % for
aquaculture organisations or other collective beneficiaries; 75 % for producer organisations or their associations;
100 % for public bodies or collective-interest operations with a collective beneficiary that are innovative or ensure
public access to results; the highest applies. -/
def taxa126 (o : Op126) : Rate :=
  if o.organismoPublico || (o.interesseColetivo && o.beneficiarioColetivo && o.inovadoraOuAcessoPublico) then 100000
  else if o.orgProdutores then 75000
  else if o.orgAquicultoresOuColetivo then 60000
  else 50000

/-- The rate is between 50 % and 100 %. -/
theorem taxa126_bounds (o : Op126) : 50000 ≤ taxa126 o ∧ taxa126 o ≤ 100000 := by
  unfold taxa126; split <;> (try split) <;> (try split) <;> decide

/-! ## Art. 135 and 136 — producer organisations (Secção XII) -/

/-- Source: Portaria 186/2023 [anexo] art. 136 (vigor 2023-10-31). Maximum support rate 75 % of eligible expenses. -/
def taxa136 : Rate := 75000

/-- Source: Portaria 186/2023 [anexo] art. 135 n.º 2 (vigor 2026-06-02). Annual cap as a share of the average annual
value of marketed production in the three previous calendar years: 11 % (2023), 10 % (2024), 9 % (2025),
8 % otherwise. -/
def capShare135 (year : Nat) : Rate :=
  if year = 2023 then 11000 else if year = 2024 then 10000 else if year = 2025 then 9000 else 8000

/-- Source: Portaria 186/2023 [anexo] art. 135 n.º 4 (vigor 2026-06-02). Cap per production and marketing plan:
750 000 €. -/
def capPlano135 : Cents := 75000000

/-- Source: Portaria 186/2023 [anexo] art. 135 n.º 4 (vigor 2026-06-02). At most 25 staff counted for support. -/
def maxColaboradores135 : Nat := 25

/-- Source: Portaria 186/2023 [anexo] art. 135 n.ºs 1 a 4 (vigor 2026-06-02). Annual grant to a producer
organisation (exact, 10⁻⁵ cent): rate × eligible expenses, capped by the year's share of the average marketed
production (of the PO, or of its members if recently recognised: `avgProd` is supplied accordingly) and by
750 000 € per plan. -/
def apoio135 (year : Nat) (avgProd e : Cents) (r : Rate) : Int :=
  min (grant e r) (min (scaled avgProd (capShare135 year)) (scaled capPlano135 100000))

/-- Source: Portaria 186/2023 [anexo] art. 135 n.º 4 (vigor 2026-06-02). Staff considered may not exceed 25. -/
def staffOk135 (n : Nat) : Bool := decide (n ≤ maxColaboradores135)

/-- The production-based cap never rises from one year to the next. -/
theorem capShare135_antitone (y₁ y₂ : Nat) (h : 2023 ≤ y₁) (h' : y₁ ≤ y₂) : capShare135 y₂ ≤ capShare135 y₁ := by
  unfold capShare135
  by_cases a : y₁ = 2023 <;> by_cases b : y₁ = 2024 <;> by_cases c : y₁ = 2025 <;>
  by_cases a' : y₂ = 2023 <;> by_cases b' : y₂ = 2024 <;> by_cases c' : y₂ = 2025 <;> simp [*] <;> omega

/-- Above an average production of 9 375 000 € the 8 % cap exceeds the 750 000 € plan cap, so for large POs the plan
cap binds (from 2026). -/
theorem plano_binds (y : Nat) (hy : 2026 ≤ y) (avg : Int) (e : Cents) (r : Rate) (havg : 937500000 ≤ avg) :
    apoio135 y avg e r = min (grant e r) (scaled capPlano135 100000) := by
  have : capShare135 y = 8000 := by
    unfold capShare135
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  unfold apoio135; rw [this]; simp only [scaled, capPlano135]
  have : (75000000 : Int) * 100000 ≤ avg * 8000 := by omega
  rw [Int.min_eq_right this]

/-! ## Art. 141 and 146 (Secção XIII) -/

/-- Source: Portaria 186/2023 [anexo] art. 141 (vigor 2023-10-31). Operations must have eligible investment of at
least 5 000 €. -/
def elegivel141 (investimento : Cents) : Bool := decide (500000 ≤ investimento)

/-- Beneficiary categories of art. 142. -/
inductive Benef142 where
  | empresa | privadaSemFinsLucrativos | organismoPublico
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 146 (vigor 2023-10-31). Maximum rate by beneficiary of art. 142:
a) 50 %, b) 60 %, c) 100 %. -/
def taxa146 : Benef142 → Rate
  | .empresa => 50000
  | .privadaSemFinsLucrativos => 60000
  | .organismoPublico => 100000

/-! ## Art. 154 to 156 — local development (Secção XIV) -/

/-- Source: Portaria 186/2023 [anexo] art. 154 n.º 2 b) ii) (vigor 2023-10-31). Flat rate of 40 % of eligible
direct staff costs covers all the other eligible costs (exact, 10⁻⁵ cent). -/
def outrosCustos154 (staff : Cents) : Int := scaled staff 40000

/-- Source: Portaria 186/2023 [anexo] art. 154 n.º 2 b) (vigor 2023-10-31). Under the simplified-cost modality, total
eligible costs are hours × hourly rate (set by the call) plus the 40 % flat rate; grant = rate × total. -/
def custoTotal154 (hours : Nat) (hourlyRate : Cents) : Int :=
  let staff : Cents := hours * hourlyRate
  scaled staff 100000 + outrosCustos154 staff

/-- Total eligible cost under the flat rate is exactly 140 % of direct staff costs. -/
theorem custoTotal154_140 (h : Nat) (hr : Cents) : custoTotal154 h hr = scaled (h * hr) 140000 := by
  simp only [custoTotal154, outrosCustos154, scaled]; omega

/-- Readings of art. 155 n.º 2 d) iii) ("..., tenham um beneficiário coletivo ou tenham características inovadoras
..., e assegurem o acesso público"). -/
inductive Leitura155 where
  /-- collective interest ∧ (collective beneficiary ∨ innovative) ∧ public access -/
  | literalOu
  /-- collective interest ∧ collective beneficiary ∧ innovative ∧ public access (as art. 126 n.º 2 c) ii)) -/
  | cumulativa
  deriving DecidableEq, Repr

structure Op155 where
  /-- `true` for art. 150 b) (running and animation of the EDL), `false` for art. 150 a). -/
  funcionamentoEDL : Bool
  orgPescadoresOuColetivo : Bool
  capturasIndesejadas : Bool
  orgProdutores : Bool
  acores : Bool
  pequenaPescaCosteira : Bool
  organismoPublico : Bool
  interesseColetivo : Bool
  beneficiarioColetivo : Bool
  inovadora : Bool
  acessoPublico : Bool

def dIII (l : Leitura155) (o : Op155) : Bool :=
  match l with
  | .literalOu => o.interesseColetivo && (o.beneficiarioColetivo || o.inovadora) && o.acessoPublico
  | .cumulativa => o.interesseColetivo && o.beneficiarioColetivo && o.inovadora && o.acessoPublico

/-- Source: Portaria 186/2023 [anexo] art. 155 n.ºs 1 a 3 (vigor 2024-11-29). Up to 100 % for art. 150 b); for
art. 150 a): 50 % in general, 60 % fishers' organisations or collective beneficiaries, 75 % unwanted catches or
producer organisations, 85 % Azores, 100 % small-scale coastal fishing, public body or d) iii); highest applies. -/
def taxa155 (l : Leitura155) (o : Op155) : Rate :=
  if o.funcionamentoEDL then 100000
  else if o.pequenaPescaCosteira || o.organismoPublico || dIII l o then 100000
  else if o.acores then 85000
  else if o.capturasIndesejadas || o.orgProdutores then 75000
  else if o.orgPescadoresOuColetivo then 60000
  else 50000

/-- Witness: collective beneficiary (fishers' organisation), collective interest, public access, not innovative. -/
def op155Exemplo : Op155 :=
  { funcionamentoEDL := false, orgPescadoresOuColetivo := true, capturasIndesejadas := false,
    orgProdutores := false, acores := false, pequenaPescaCosteira := false, organismoPublico := false,
    interesseColetivo := true, beneficiarioColetivo := true, inovadora := false, acessoPublico := true }

/-- The two readings of d) iii) differ: a collective beneficiary of a non-innovative collective-interest operation
with public access gets 100 % on the literal reading and only 60 % on the cumulative one. -/
theorem art155_leituras_diferem :
    taxa155 .literalOu op155Exemplo = 100000 ∧ taxa155 .cumulativa op155Exemplo = 60000 := by decide

/-- The literal reading never gives less than the cumulative one. -/
theorem art155_literal_ge (o : Op155) : taxa155 .cumulativa o ≤ taxa155 .literalOu o := by
  cases o; rename_i a b c d e f g h i j k
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases h <;> cases i <;>
    cases j <;> cases k <;> decide

/-- Who analyses the GAL applications and who decides (art. 156 n.ºs 1 to 3). -/
inductive Orgao156 where
  | estruturaTecnicaLocal | autoridadeGestao | orgaoGestaoGAL | gestor
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 156 n.ºs 1 e 2 (vigor 2026-06-02). The local technical structure gives the
opinion, except for applications by the GAL, members of its management bodies or the local technical team, or on
conflict of interest, where the managing authority does (it may delegate to an intermediate body). -/
def parecerista156 (excecaoN2 : Bool) : Orgao156 :=
  if excecaoN2 then .autoridadeGestao else .estruturaTecnicaLocal

/-- Source: Portaria 186/2023 [anexo] art. 156 n.º 3 (vigor 2026-06-02). The GAL management body decides, or the
gestor in the n.º 2 cases. -/
def decisor156 (excecaoN2 : Bool) : Orgao156 :=
  if excecaoN2 then .gestor else .orgaoGestaoGAL

/-- Source: Portaria 186/2023 [anexo] art. 156 n.º 4 (vigor 2026-06-02). The opinion is due within 35 working days of
the application deadline (working-day index). -/
def parecerNoPrazo156 (dataLimite emissao : Nat) : Bool := decide (emissao ≤ dataLimite + 35)

/-- Source: Portaria 186/2023 [anexo] art. 156 n.ºs 5 e 6 (vigor 2026-06-02). A final decision requires the prior
hearing of the applicant; a decision of the GAL management body produces effects only once homologated by the gestor
(or, for GAL of the autonomous regions, by the regional coordinator). -/
def decisaoEficaz156 (excecaoN2 audiencia homologada : Bool) : Bool :=
  audiencia && (excecaoN2 || homologada)

/-! ## Art. 166 and 167 (Secção XV) -/

/-- Source: Portaria 186/2023 [anexo] art. 166 (vigor 2023-10-31). Support rate: 50 % for private beneficiaries,
100 % for public bodies ("é de", a fixed rate). -/
def taxa166 (organismoPublico : Bool) : Rate := if organismoPublico then 100000 else 50000

/-- Opinion state under art. 167. -/
inductive Parecer where
  | favoravel | desfavoravel
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 167 n.ºs 2 e 3 (vigor 2023-10-31). The DGPM gives its opinion within 15
working days of the application deadline; silence in that period counts as favourable. When the DGPM is the applicant
or on conflict of interest the managing authority gives the opinion instead (no tacit rule). `emitido` is the opinion
actually issued, with its working-day index; `hoje` is the day of evaluation. Returns `none` while pending. -/
def parecer167 (dgpmImpedida : Bool) (dataLimite hoje : Nat) (emitido : Option (Nat × Parecer)) : Option Parecer :=
  match emitido with
  | some (d, p) => if dgpmImpedida || d ≤ dataLimite + 15 then some p
                   else if hoje > dataLimite + 15 then some .favoravel else none
  | none => if !dgpmImpedida && hoje > dataLimite + 15 then some .favoravel else none

/-- Once the 15 working days run out with no opinion, the DGPM opinion is favourable, and a late unfavourable opinion
does not change that. -/
theorem parecer167_tacito (lim hoje d : Nat) (h : lim + 15 < hoje) (hd : lim + 15 < d) :
    parecer167 false lim hoje none = some .favoravel ∧
    parecer167 false lim hoje (some (d, .desfavoravel)) = some .favoravel := by
  refine ⟨?_, ?_⟩
  · simp [parecer167, h]
  · have h1 : ¬ d ≤ lim + 15 := by omega
    simp [parecer167, h1, h]

end Law.Acts.Portaria_186_2023.P021
