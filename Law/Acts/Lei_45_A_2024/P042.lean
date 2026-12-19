import Law.Common

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 042: arts. 281 to 333

## Articles formalized
art. 281 (CAE for associações zoófilas: who the CAE is for, n.º 2; the 180-day window, free of charge, to move
the registration to the new CAE, n.º 4), 284 (fuel subsidies: 0,06 €/l for coloured diesel up to 2 000 l a year,
plus 0,04 €/l for small farmers with the family-farming status, the petrol and LPG subsidies equal to the IEC
fishing-diesel reduction), 289 (Tribunal de Contas certification and parecer by 30 June of the following year),
291 (unforeseeable events for urgency contracting, large fires at 4 500 ha or 10 % of the concelho, exemptions
and exclusions from prior review, remittance within 30 days), 294 (1 450 000 € central allocation; fixed-term
replacement hiring capped by the seconded workers' charges), 295 (municipal preference in tax-enforcement sales:
ranking over the soil owner, 30 working days with silence as refusal, renotification below 85 % of base value),
296 (freeze of the procedural unit of account at its 2024 value), 297 (2 % update of the fixed component of the
service-and-risk supplement), 318 (civil disabled of the Armed Forces: who qualifies, 120-day request window),
332 (60-day deadline for the certification-fees portaria, Portaria 102/2013 applying meanwhile).

Triaged (`superseded`): arts. 286, 298, 299 (2025 measures and reports, deadlines in 2025), 333 (extensions until
31 December 2025).

## Modelling choices and readings
* Money in `Cents`; the art. 284 per-litre amounts in milli-euros (0,06 € = 60) because the 2026 budget uses
  0,062 €. Areas in whole hectares. Judgment inputs ("estritamente necessário", "urgência imperiosa", the DL 43/76
  accident conditions, "atividade principal") are `Bool` inputs.
* Entry into force of this law (1 January 2025) is read from art. 335.
* Day counts (arts. 281, 291, 318, 332) are calendar days via `Date.addDays`: none of these articles says how to
  count. Art. 295 n.º 3 says "dias úteis": the number of working days elapsed is an input.
* Art. 281 n.º 4 "no prazo de 180 dias após a sua entrada em vigor": "sua" is read as the new CAE (nearest
  antecedent). If read as this law, the window closes on 2025-06-30 (`n4_leitura_lei_fecha_junho`), likely before
  INE adds the CAE (n.º 3: "no próximo quadro de revisão"), so that reading would empty the right. Not a finding:
  the grammatical reading resolves it.
* Art. 284 n.º 1 the 2 000 l cap is read as applying to all four categories; n.º 2 increment only for persons who
  are both small farmers and family-farming status holders, and only on top of an n.º 1 subsidy. N.º 3 subsidies
  carry no 2 000 l cap; the per-unit reduction of art. 93 n.º 3 b) of the Código dos IEC is a parameter.
* Art. 291 n.º 2 for a fire touching several concelhos the "concelho atingido" is an input (the area of the
  concelho used for the 10 % test).
* Art. 295 n.º 3 a reply after the 30 working days is read as no reply (non-acceptance). N.º 4 applies whether or
  not the municipality accepted the first proposal.
* Art. 297 the 2 % is kept exact (`Law.scaled`, 10⁻⁵ cent): no rounding rule is stated.

## Cross-year comparisons (all read from the DB in this session)
* Art. 284 equals Lei 82/2023 art. 193 in amounts; Lei 73-A/2025 art. 225 raises them to 0,062 € and 0,042 €
  (`subsidio_2026_maior`).
* Art. 291 n.º 2 equals Lei 82/2023 art. 211 n.º 2; Lei 73-A/2025 art. 236 n.º 2 keeps only "5000 ha", so every
  2026 large fire is a 2025 one but not conversely (`grande_2026_implica_2025`, `grande_2025_nao_implica_2026`).

## Notes (not findings)
* Art. 284 the eligibility is a cliff: 2 000 l of annual consumption gives up to 200 €, 2 001 l gives nothing
  (`n1_degrau_2000`). A design choice.
* Art. 291 n.º 2 the 4 500 ha criterion only matters for concelhos larger than 45 000 ha
  (`criterio_absoluto_so_acima_45000`).
* Art. 291 n.º 5 sends to the Tribunal "contratos celebrados ao abrigo dos n.os 1 e 2", though n.º 2 is only a
  definition; same wording in Lei 82/2023 art. 211 n.º 5. Harmless: contracts under n.º 1 are covered.
* Art. 332 n.º 2: missing the 60-day deadline changes nothing; Portaria 102/2013 fees apply until approval.

## Findings
None.

## Left out
Art. 281 n.os 1 and 3 (Government and INE tasks); art. 284 n.º 4 (portaria); art. 294 n.os 4 to 6
(authorizations); art. 295 n.º 2 (content of the letter, modelled only as the trigger); art. 332 n.º 1 (revision
during 2025).
-/

namespace Law.Acts.Lei_45_A_2024.P042

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 45-A/2024 [decreto] art. 335 (vigor 1900-01-01). Entry into force of the 2025 budget law: 1 January 2025. -/
def entradaEmVigor : Date := ⟨2025, 1, 1⟩

/-! ## Art. 281: CAE for associações zoófilas -/

/-- An entity seeking the new CAE. -/
structure Entidade281 where
  semFinsLucrativos : Bool
  legalmenteConstituida : Bool
  /-- Main activity is protection, rescue, shelter and welfare of animals (and the campaigns listed); judgment. -/
  atividadePrincipalAnimal : Bool
  deriving Repr

/-- Source: Lei 45-A/2024 [decreto] art. 281 n.º 2 (vigor 1900-01-01). The CAE is for legally constituted non-profit entities whose main activity is animal protection. -/
def destinatariaCAE (e : Entidade281) : Bool :=
  e.semFinsLucrativos && e.legalmenteConstituida && e.atividadePrincipalAnimal

/-- Source: Lei 45-A/2024 [decreto] art. 281 n.º 4 (vigor 1900-01-01). Request to move the registration: legally constituted associação zoófila, within 180 days after the CAE enters into force. -/
def pedidoAtualizacaoAdmissivel (associacaoZoofila legalmenteConstituida : Bool)
    (inicioCAE pedido : Date) : Bool :=
  associacaoZoofila && legalmenteConstituida &&
    decide (inicioCAE ≤ pedido) && decide (pedido ≤ inicioCAE.addDays 180)

/-- Source: Lei 45-A/2024 [decreto] art. 281 n.º 4 (vigor 1900-01-01). The registration update is "sem encargos adicionais". -/
def encargoAtualizacao : Cents := 0

/-- Under the reading where "sua entrada em vigor" is this law, the window closes on 30 June 2025. -/
theorem n4_leitura_lei_fecha_junho : entradaEmVigor.addDays 180 = ⟨2025, 6, 30⟩ := by decide +kernel

/-! ## Art. 284: fuel subsidies -/

/-- Milli-euros (0,001 €), the unit in which the per-litre subsidies are written. -/
abbrev MilliEuro := Int

/-- A claimant under art. 284. -/
structure Requerente284 where
  pequenoAgricultor : Bool
  estatutoAgriculturaFamiliar : Bool
  pequenoAquicultor : Bool
  pequenaPescaArtesanalCosteira : Bool
  /-- Annual consumption of coloured and marked diesel, litres. -/
  consumoAnualLitros : Nat
  /-- Litres of that diesel used in the activity. -/
  litrosAtividade : Nat
  deriving Repr

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 1 (vigor 1900-01-01). Annual consumption cap: 2 000 l. -/
def limiteConsumo : Nat := 2000

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 1 (vigor 1900-01-01). Base subsidy: 0,06 € per litre. -/
def subsidioBase : MilliEuro := 60

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 2 (vigor 1900-01-01). Increment of 0,04 € per litre for small farmers with the family-farming status. -/
def acrescimoAgriculturaFamiliar : MilliEuro := 40

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 1 (vigor 1900-01-01). Eligible: one of the four categories and annual consumption up to 2 000 l. -/
def elegivelN1 (r : Requerente284) : Bool :=
  (r.pequenoAgricultor || r.estatutoAgriculturaFamiliar || r.pequenoAquicultor ||
    r.pequenaPescaArtesanalCosteira) && decide (r.consumoAnualLitros ≤ limiteConsumo)

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.os 1 e 2 (vigor 1900-01-01). Per-litre subsidy: 0,06 €, plus 0,04 € for small farmers holding the family-farming status. -/
def taxaPorLitro (r : Requerente284) : MilliEuro :=
  if elegivelN1 r then
    subsidioBase + (if r.pequenoAgricultor && r.estatutoAgriculturaFamiliar then acrescimoAgriculturaFamiliar else 0)
  else 0

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.os 1 e 2 (vigor 1900-01-01). Diesel subsidy, in milli-euros: per-litre amount times litres used in the activity. -/
def subsidioGasoleo (r : Requerente284) : MilliEuro :=
  taxaPorLitro r * (r.litrosAtividade : Int)

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 3 (vigor 1900-01-01). Beneficiaries of the petrol and LPG subsidies (no consumption cap). -/
def beneficiarioN3 (pequenaPesca pequenoAquicultor extracaoSalMarinho : Bool) : Bool :=
  pequenaPesca || pequenoAquicultor || extracaoSalMarinho

/-- Source: Lei 45-A/2024 [decreto] art. 284 n.º 3 a) e b) (vigor 1900-01-01). Petrol or LPG subsidy: quantity used in the activity times the per-unit reduction of the fishing-diesel rate (IEC art. 93 n.º 3 b), a parameter). -/
def subsidioGasolinaGPL (beneficiario : Bool) (quantidade : Nat) (reducaoPorUnidade : MilliEuro) : MilliEuro :=
  if beneficiario then (quantidade : Int) * reducaoPorUnidade else 0

/-- Source: Lei 73-A/2025 [decreto] art. 225 n.os 1 e 2 (vigor 2025-12-30). 2026 per-litre subsidy: 0,062 € plus 0,042 €, same conditions. -/
def taxaPorLitro2026 (r : Requerente284) : MilliEuro :=
  if elegivelN1 r then
    62 + (if r.pequenoAgricultor && r.estatutoAgriculturaFamiliar then 42 else 0)
  else 0

/-- The diesel subsidy never exceeds 200 € (2 000 l at 0,10 €) when litres used do not exceed consumption. -/
theorem subsidio_max (r : Requerente284) (h : r.litrosAtividade ≤ r.consumoAnualLitros) :
    subsidioGasoleo r ≤ 200000 := by
  unfold subsidioGasoleo taxaPorLitro
  by_cases he : elegivelN1 r = true
  · have h1 : r.consumoAnualLitros ≤ 2000 := by
      unfold elegivelN1 limiteConsumo at he; simp at he; exact he.2
    have : (r.litrosAtividade : Int) ≤ 2000 := by omega
    simp only [he, if_true, subsidioBase, acrescimoAgriculturaFamiliar]
    unfold MilliEuro at *
    cases r.pequenoAgricultor && r.estatutoAgriculturaFamiliar <;> simp <;> omega
  · simp [he]

/-- Cliff at 2 000 l: a small farmer with the status using everything in the activity gets 200 € at 2 000 l and nothing at 2 001 l. -/
theorem n1_degrau_2000 :
    subsidioGasoleo ⟨true, true, false, false, 2000, 2000⟩ = 200000 ∧
    subsidioGasoleo ⟨true, true, false, false, 2001, 2001⟩ = 0 := by decide

/-- The 2026 budget gives every eligible claimant strictly more per litre, by 2 or 4 milli-euros. -/
theorem subsidio_2026_maior (r : Requerente284) (h : elegivelN1 r = true) :
    taxaPorLitro2026 r - taxaPorLitro r = 2 ∨ taxaPorLitro2026 r - taxaPorLitro r = 4 := by
  unfold taxaPorLitro2026 taxaPorLitro subsidioBase acrescimoAgriculturaFamiliar
  simp only [h, if_true]
  cases r.pequenoAgricultor && r.estatutoAgriculturaFamiliar <;> decide

/-! ## Art. 289: accounts of elected organs of sovereignty -/

/-- Source: Lei 45-A/2024 [decreto] art. 289 n.os 1 e 2 (vigor 1900-01-01). Deadline for the Tribunal de Contas certification (n.º 1) and parecer (n.º 2) on the accounts of a year: 30 June of the following year. -/
def prazoTribunalContas (anoContas : Nat) : Date := ⟨anoContas + 1, 6, 30⟩

/-- Source: Lei 45-A/2024 [decreto] art. 289 n.os 1 e 2 (vigor 1900-01-01). Acts owed by the Tribunal for a year: certification always; parecer also while the LEO is not fully in force. -/
def atosDevidos (leoPlenamenteEmVigor : Bool) : List String :=
  if leoPlenamenteEmVigor then ["certificacao"] else ["certificacao", "parecer"]

/-- Source: Lei 45-A/2024 [decreto] art. 289 n.º 1 (vigor 1900-01-01). Certification issued on time. -/
def emitidoATempo (anoContas : Nat) (emissao : Date) : Bool := decide (emissao ≤ prazoTribunalContas anoContas)

/-! ## Art. 291: prior review by the Tribunal de Contas -/

/-- Source: Lei 45-A/2024 [decreto] art. 291 n.º 2 (vigor 1900-01-01). Large fire: rural fire with burnt area ≥ 4 500 ha or ≥ 10 % of the affected concelho. -/
def incendioGrandesDimensoes (rural : Bool) (areaArdidaHa areaConcelhoHa : Nat) : Bool :=
  rural && (decide (4500 ≤ areaArdidaHa) || decide (areaConcelhoHa ≤ 10 * areaArdidaHa))

/-- Source: Lei 73-A/2025 [decreto] art. 236 n.º 2 (vigor 2025-12-30). 2026 definition: burnt area ≥ 5 000 ha. -/
def incendioGrandesDimensoes2026 (rural : Bool) (areaArdidaHa : Nat) : Bool :=
  rural && decide (5000 ≤ areaArdidaHa)

/-- Source: Lei 45-A/2024 [decreto] art. 291 n.º 1 (vigor 1900-01-01). Unforeseeable event for CCP art. 24 n.º 1 c): large fire or event justifying an EU Civil Protection Mechanism or bilateral request, only as strictly necessary and for imperative urgency. -/
def acontecimentoImprevisivel (grandeIncendio pedidoAuxilioUEouBilateral estritamenteNecessario urgenciaImperiosa : Bool) : Bool :=
  estritamenteNecessario && urgenciaImperiosa && (grandeIncendio || pedidoAuxilioUEouBilateral)

/-- Categories of acts listed in art. 291 n.os 3 and 4. -/
inductive Categoria291
  | combateIncendiosPNGIFRPOCIF      -- n.º 3 a)
  | forcasDestacadas                -- n.º 3 b)
  | digitalizacaoEscolas            -- n.º 3 c)
  | transferenciasDescentralizacao  -- n.º 4 a)
  | contratosProgramaAutarquias     -- n.º 4 b)
  | delegacaoMunicipiosFreguesias   -- n.º 4 c)
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 291 n.os 3 e 4 (vigor 1900-01-01). Subject to prior review: only acts outside the listed exemptions (n.º 3) and exclusions (n.º 4); successive and concurrent review always remain. -/
def sujeitoFiscalizacaoPrevia (c : Categoria291) (sujeitoPelaLOPTC : Bool) : Bool :=
  sujeitoPelaLOPTC && c == .outra

/-- Source: Lei 45-A/2024 [decreto] art. 291 n.º 5 (vigor 1900-01-01). Contracts under n.os 1 and 2 go to the Tribunal within 30 days after celebration. -/
def prazoRemessa (celebracao : Date) : Date := celebracao.addDays 30

/-- For concelhos up to 45 000 ha the 4 500 ha criterion adds nothing: the 10 % test decides. -/
theorem criterio_absoluto_so_acima_45000 (a c : Nat) (hc : c ≤ 45000) :
    incendioGrandesDimensoes true a c = decide (c ≤ 10 * a) := by
  unfold incendioGrandesDimensoes
  by_cases h : c ≤ 10 * a
  · simp [h]
  · have : ¬ 4500 ≤ a := by omega
    simp [h, this]

/-- Every 2026 large fire is a 2025 large fire. -/
theorem grande_2026_implica_2025 (r : Bool) (a c : Nat) :
    incendioGrandesDimensoes2026 r a = true → incendioGrandesDimensoes r a c = true := by
  unfold incendioGrandesDimensoes2026 incendioGrandesDimensoes
  cases r <;> simp <;> omega

/-- Not conversely: 4 500 ha anywhere, or 1 000 ha in a 10 000 ha concelho, qualified in 2025 but not in 2026. -/
theorem grande_2025_nao_implica_2026 :
    incendioGrandesDimensoes true 4500 100000 = true ∧ incendioGrandesDimensoes2026 true 4500 = false ∧
    incendioGrandesDimensoes true 1000 10000 = true ∧ incendioGrandesDimensoes2026 true 1000 = false := by
  decide

/-! ## Art. 294: secondment to European institutions -/

/-- Source: Lei 45-A/2024 [decreto] art. 294 n.º 1 (vigor 1900-01-01). Central allocation at the PCM: 1 450 000 €. -/
def dotacaoCentralizada : Cents := 1450000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 294 n.º 2 (vigor 1900-01-01). Charges covered per seconded worker: pay, supplements and social-protection contributions, whatever the career or bond. -/
def encargosCobertos (remuneracoes suplementos contribuicoes : Cents) : Cents :=
  remuneracoes + suplementos + contribuicoes

/-- Source: Lei 45-A/2024 [decreto] art. 294 n.º 3 (vigor 1900-01-01). Fixed-term replacement hiring without formalities: only while the secondment lasts and if its charges do not exceed those of the seconded workers. -/
def contratacaoSubstituicaoPermitida (duranteDestacamento : Bool) (encargosContratados encargosDestacados : Cents) : Bool :=
  duranteDestacamento && decide (encargosContratados ≤ encargosDestacados)

/-! ## Art. 295: municipal preference in tax-enforcement sales -/

/-- Holders compared in art. 295 n.º 1. -/
inductive Preferente
  | municipio
  | proprietarioSolo  -- Código Civil art. 1535
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 295 n.º 1 (vigor 1900-01-01). The municipality ranks immediately above the soil owner: when both exercise, the municipality prevails. -/
def prevalece (exerceMunicipio exerceSolo : Bool) : Option Preferente :=
  if exerceMunicipio then some .municipio else if exerceSolo then some .proprietarioSolo else none

/-- Source: Lei 45-A/2024 [decreto] art. 295 n.º 3 (vigor 1900-01-01). Reply window: 30 working days. -/
def prazoRespostaDiasUteis : Nat := 30

/-- Source: Lei 45-A/2024 [decreto] art. 295 n.º 3 (vigor 1900-01-01). The proposal is accepted only by an acceptance given within 30 working days; silence is non-acceptance. Input: working days elapsed at the reply and its content. -/
def propostaAceite : Option (Nat × Bool) → Bool
  | some (dias, aceita) => decide (dias ≤ prazoRespostaDiasUteis) && aceita
  | none => false

/-- Source: Lei 45-A/2024 [decreto] art. 295 n.º 4 (vigor 1900-01-01). Sale below 85 % of the base value: the municipality must be notified again to exercise the preference definitively. -/
def renotificacaoObrigatoria (valorVenda valorBase : Cents) : Bool :=
  decide (valorVenda * cem < valorBase * 85000)

/-- Exactly 85 % does not trigger n.º 4; one cent less does. -/
theorem n4_limiar_estrito : renotificacaoObrigatoria 85000 100000 = false ∧
    renotificacaoObrigatoria 84999 100000 = true := by decide

/-! ## Art. 296: procedural unit of account -/

/-- Source: Lei 45-A/2024 [decreto] art. 296 (vigor 1900-01-01). Until a new regulation enters into force, the 2024 value applies and the automatic update does not; afterwards this article gives nothing (`none`). -/
def valorUC (novoRegulamentoEmVigor : Bool) (valor2024 _valorAtualizacaoAutomatica : Cents) : Option Cents :=
  if novoRegulamentoEmVigor then none else some valor2024

/-! ## Art. 297: service-and-risk supplement -/

/-- Source: Lei 45-A/2024 [decreto] art. 297 (vigor 1900-01-01). Fixed component updated by 2 % in 2025, exact, in units of 10⁻⁵ cent. -/
def componenteFixaAtualizada (componente2024 : Cents) : Int := scaled componente2024 (cem + 2000)

/-! ## Art. 318: civil disabled of the Armed Forces -/

/-- Source: Lei 45-A/2024 [decreto] art. 318 n.º 1 (vigor 1900-01-01). Holder of the right: Portuguese citizen, member of a security corps or civilian collaborating in military support operations overseas, with reduced earning capacity from an accident under DL 43/76 arts. 1 and 2. -/
def titularPensao318 (portugues corporacaoSegurancaOuCivilColaborante diminuicaoCapacidade acidenteDL43_76 : Bool) : Bool :=
  portugues && corporacaoSegurancaOuCivilColaborante && diminuicaoCapacidade && acidenteDL43_76

/-- Source: Lei 45-A/2024 [decreto] art. 318 n.º 2 (vigor 1900-01-01). Qualification must be requested within 120 days after this law's entry into force. -/
def prazoRequerimento318 : Date := entradaEmVigor.addDays 120

/-- Source: Lei 45-A/2024 [decreto] art. 318 n.º 2 (vigor 1900-01-01). Request on time. -/
def requerimentoTempestivo318 (pedido : Date) : Bool := decide (pedido ≤ prazoRequerimento318)

/-- The window ran until 1 May 2025 (calendar days). -/
theorem prazo318_1maio : prazoRequerimento318 = ⟨2025, 5, 1⟩ := by decide +kernel

/-! ## Art. 332: transitional provisions -/

/-- Fee regime for certification under DL 165/2006 art. 5 n.º 6. -/
inductive RegimeTaxas
  | portariaNova
  | portaria102_2013
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 332 n.º 2 (vigor 1900-01-01). Deadline for the portaria: 60 days after entry into force. -/
def prazoPortaria332 : Date := entradaEmVigor.addDays 60

/-- Source: Lei 45-A/2024 [decreto] art. 332 n.º 2 (vigor 1900-01-01). Until the new portaria is approved, the Portaria 102/2013 fee norms apply, regardless of the deadline. -/
def regimeTaxas (portariaAprovada : Option Date) (d : Date) : RegimeTaxas :=
  match portariaAprovada with
  | some a => if a ≤ d then .portariaNova else .portaria102_2013
  | none => .portaria102_2013

/-- The 60-day deadline fell on 2 March 2025; a portaria still missing in December 2026 leaves Portaria 102/2013 applying. -/
theorem portaria_prazo_e_interino : prazoPortaria332 = ⟨2025, 3, 2⟩ ∧
    regimeTaxas none ⟨2026, 12, 9⟩ = .portaria102_2013 := by decide +kernel

end Law.Acts.Lei_45_A_2024.P042
