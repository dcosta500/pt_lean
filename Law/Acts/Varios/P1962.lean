import Law.Common

/-!
# Varios — batch 1962

Articles formalized:
* DRR 30/2002/A [corpo] arts. 4, 7 (Azores advisory council: six-monthly ordinary meetings, extraordinary
  meetings at the request of one third of the members; first meeting within 30 days of entry into force).
* DRR 6/2005/M [decreto] arts. 95, 96, 97 (Madeira staff: coordinator career, auxiliary careers,
  three-year progression modules, recruitment conditions by escalão / years / classification).
* DRR 29/2021/A [decreto] art. 2 (vigência 2022) and [anexo] arts. 2, 4, 5 (Azores one-off social support
  to higher-education students: definitions, eligibility by 25 % income drop and 1 350 € per-capita
  ceiling, 5 % increase for households with more than one student).
* DRR 20/2022/A [anexo] art. 4 n.º 3 (at most 16 coordination designations in the SRAAC).
* DRR 22/2024/A [corpo] arts. 6, 7, 8, 13, 14 (Azores 2024 support for maize / sorghum seed: densities,
  invoice window, 80 % with per-hectare caps, 2,7 M€ budget with rateio, 5 % on-site controls,
  reductions for over-declaration).

Triaged: DR 10/2012 arts. 8, 10, 14 (`organisational`), 19 (`reference-only`); DRR 6/2005/M art. 93
(`organisational`); DRR 20/2022/A arts. 7, 13, 20, 29 (`organisational`).

## Modelling choices and readings
* Money in cents, rates in milli-percent; `scaled` products are in 10⁻⁵ cent. No rounding (none given),
  except the rateio of DRR 22/2024/A art. 8, which uses floor division (the statute gives no method).
* Areas are in ares (1/100 ha) so that "por hectare" densities and caps stay integer.
* DRR 30/2002/A art. 7: published 2002-11-22 (DB header), in force the next day, 2002-11-23; "nos 30
  dias posteriores" = up to and including entry into force + 30 calendar days.
* DRR 6/2005/M art. 97 n.º 3 "classificação mínima de Bom": the classification scale is not in these
  texts, so "at least Bom" is a `Bool` input. N.º 5 (deserted competition) and n.º 7 (tractorista) only
  send to DLR 23/99/M art. 6 n.º 2 and DL 404-A/98 art. 10, not read here: modelled as an outcome tag and
  a `Bool` input respectively.
* DRR 29/2021/A anexo art. 4: the escalões table of n.º 2 and the amount table of art. 5 n.º 1 are
  "(ver documento original)"; the per-capita ceiling of 1 350 € is in the text and is applied to every
  route (n.º 2 is phrased as a general condition "no momento da candidatura"). The art. 3 conditions are a
  `Bool` input; n.º 4 b) (trabalhador-estudante who lost the job involuntarily) is read as not requiring
  the art. 3 conditions, as the text names none. The base amount of art. 5 is a parameter.
* DRR 22/2024/A art. 14: when the declared amount does not exceed the determined amount, the declared one
  is used (n.º 1 only covers the opposite case). N.º 3 (null determined area → refused) is the case
  `det = 0`, which in the formula already gives 0 for any positive declaration.
* DRR 22/2024/A art. 8 n.º 2: the rateio factor is limit / total requested, applied to each eligible
  amount as the text says ("o montante elegível é objeto de rateio").

## Theorems
* `reducao_nao_negativa`, `reducao_cliff_30`, `reducao_salto_10` (DRR 22/2024/A art. 14 n.º 2: the
  support never goes negative; at a 30 % over-declaration 40 % of the determined amount is still paid,
  and one cent more pays nothing; just above 10 % the support drops by more than 20 %).
* `apoio_le_80`, `apoio_monotono_area` (art. 7 n.º 2).
* `rateio_le_elegivel` (art. 8 n.º 2).
* `majoracao_ge_base` (DRR 29/2021/A anexo art. 5 n.º 2).

## Findings
None.

## Notes (not findings)
* DRR 22/2024/A art. 8: "montante total dos pedidos de apoio" (support requested) is compared with the
  budget, while the rateio is applied to the eligible amount, of which support is only 80 % (capped);
  the factor limit/total then over-shrinks support. A drafting looseness, harmless for the budget.
* DRR 22/2024/A and DRR 29/2021/A are spent single-campaign schemes (2024 seed purchases; vigência
  2022-01-01 to 2022-12-31 unless extended); formalized anyway.
* Left out as organisational: DRR 30/2002/A art. 4 n.º 3 (invited participants); DRR 20/2022/A art. 4
  n.ºs 1–2; DRR 22/2024/A art. 7 n.ºs 1, 4, 5 (form, de minimis limit of Reg. 1408/2013 as an external
  parameter not modelled, non-cumulation), art. 13 n.ºs 1–2.
-/

namespace Law.Acts.Varios.P1962
open Law

/-! ## DRR 30/2002/A -/

/-- Source: DRR 30/2002/A [corpo] art. 4 n.º 1 (vigor 2014-02-14). An ordinary meeting is due once six
months have elapsed since the previous ordinary meeting. -/
def ordinariaDevida (mesesDesdeUltima : Nat) : Bool := decide (6 ≤ mesesDesdeUltima)

/-- Source: DRR 30/2002/A [corpo] art. 4 n.ºs 1–2 (vigor 2014-02-14). An extraordinary meeting takes
place when convened by the president, or when at least one third of the members request it and indicate
the matters for the agenda. -/
def extraordinariaConvocavel (convocadaPresidente : Bool) (membros pedem : Nat) (agendaIndicada : Bool) :
    Bool :=
  convocadaPresidente || (decide (3 * pedem ≥ membros) && agendaIndicada)

/-- Source: DRR 30/2002/A [corpo] art. 7 (vigor 1900-01-01). Entry into force: day after publication
(2002-11-22). -/
def entradaVigor30_2002 : Date := Date.addDays ⟨2002, 11, 22⟩ 1

/-- Source: DRR 30/2002/A [corpo] art. 7 (vigor 1900-01-01). The council meets within the 30 days after
entry into force: a first meeting on day `d` is timely iff entry ≤ d ≤ entry + 30. -/
def primeiraReuniaoTempestiva (d : Date) : Bool :=
  decide (entradaVigor30_2002 ≤ d) && decide (d ≤ Date.addDays entradaVigor30_2002 30)

example : entradaVigor30_2002 = ⟨2002, 11, 23⟩ := by decide
example : primeiraReuniaoTempestiva ⟨2002, 12, 23⟩ = true ∧
    primeiraReuniaoTempestiva ⟨2002, 12, 24⟩ = false := by decide

/-! ## DRR 6/2005/M -/

inductive CategoriaCoord | coordenadorEspecialista | coordenador
  deriving DecidableEq, Repr

/-- Source: DRR 6/2005/M [decreto] art. 95 n.º 2 (vigor 1900-01-01). Recruitment pool: coordinator
specialist from coordinators with ≥ 3 years in the category; coordinator from section heads with proven
administrative experience. -/
def recrutavelCoord : CategoriaCoord → (eCoordenador : Bool) → (anosCategoria : Nat) →
    (eChefeSeccao experienciaAdministrativa : Bool) → Bool
  | .coordenadorEspecialista, eCoord, anos, _, _ => eCoord && decide (3 ≤ anos)
  | .coordenador, _, _, eChefe, exp => eChefe && exp

inductive EstruturaCarreira | vertical | horizontal
  deriving DecidableEq, Repr

inductive CarreiraAuxiliar
  | auxiliarTopografia | auxiliarTecnico | tractorista | auxiliarCantina | cozinheiro | fielArmazem
  deriving DecidableEq, Repr

/-- Source: DRR 6/2005/M [decreto] art. 96 n.º 2 (vigor 1900-01-01). Auxiliary topography is a vertical
career; the other careers of n.º 1 are horizontal. -/
def estrutura : CarreiraAuxiliar → EstruturaCarreira
  | .auxiliarTopografia => .vertical
  | _ => .horizontal

/-- Source: DRR 6/2005/M [decreto] art. 96 n.º 3 (vigor 1900-01-01). Escalão reached in the category of
encarregado de armazéns after `anos` years, progressing by three-year modules from escalão 1 (the top
escalão is a parameter, not in this text). -/
def escalaoEncarregado (escalaoMax anos : Nat) : Nat := min escalaoMax (anos / 3 + 1)

/-- Source: DRR 6/2005/M [decreto] art. 97 n.ºs 1–4, 6 (vigor 1900-01-01). Entry into each auxiliary
category, always by competition. -/
inductive Destino
  | auxTopografiaPrincipal (eAuxTopografia : Bool) (escalao : Nat)
  | ingressoEscolaridade (escolaridadeObrigatoria : Bool)  -- topografia, cantina, fiel, técnico
  | encarregadoArmazens (eChefeArmazem : Bool) (anos : Nat) (peloMenosBom : Bool)
  | chefeArmazem (eFielArmazem : Bool) (escalao : Nat)
  | cozinheiro (escolaridadeObrigatoria experienciaAdequada : Bool)
  | tractorista (cumpreArt10DL404A98 : Bool)

/-- Source: DRR 6/2005/M [decreto] art. 97 (vigor 1900-01-01). Candidate eligibility for each
competition (n.º 1: escalão ≥ 3; n.º 3: ≥ 3 years and at least Bom; n.º 4: escalão ≥ 4; n.º 7 by
reference to DL 404-A/98 art. 10, an input). -/
def recrutavelAux (concurso : Bool) : Destino → Bool
  | .auxTopografiaPrincipal e esc => concurso && e && decide (3 ≤ esc)
  | .ingressoEscolaridade esc => concurso && esc
  | .encarregadoArmazens e anos bom => concurso && e && decide (3 ≤ anos) && bom
  | .chefeArmazem e esc => concurso && e && decide (4 ≤ esc)
  | .cozinheiro esc exp => concurso && esc && exp
  | .tractorista ok => ok

inductive ResultadoChefeArmazem | provido | regimeArt6n2DLR23_99M
  deriving DecidableEq, Repr

/-- Source: DRR 6/2005/M [decreto] art. 97 n.º 5 (vigor 1900-01-01). If the competition for chefe de
armazém is deserted, DLR 23/99/M art. 6 n.º 2 applies. -/
def concursoChefeArmazem (deserto : Bool) : ResultadoChefeArmazem :=
  if deserto then .regimeArt6n2DLR23_99M else .provido

/-! ## DRR 29/2021/A -/

/-- Source: DRR 29/2021/A [decreto] art. 2 (vigor 1900-01-01). In force from 2022-01-01 to 2022-12-31,
or to the extended end date if extended under DLR 22/2021/A art. 13. -/
def vigente29_2021 (prorrogadoAte : Option Date) (d : Date) : Bool :=
  decide (⟨2022, 1, 1⟩ ≤ d) && decide (d ≤ prorrogadoAte.getD ⟨2022, 12, 31⟩)

/-- Source: DRR 29/2021/A [anexo] art. 2 c) (vigor 2022-03-08). Displaced student: studies outside the
island of residence, or travels more than 50 km from the place of residence. -/
def estudanteDeslocado (foraIlhaResidencia : Bool) (distanciaKm : Nat) : Bool :=
  foraIlhaResidencia || decide (50 < distanciaKm)

/-- Source: DRR 29/2021/A [anexo] art. 2 f) (vigor 2022-03-08). Monthly per-capita income = annual
household income / members / 12, compared exactly with `teto` cents (annual ≤ 12 · members · teto). -/
def perCapitaMensalAte (rendimentoAnual : Cents) (membros : Nat) (teto : Cents) : Bool :=
  decide (0 < membros) && decide (rendimentoAnual ≤ 12 * (membros : Int) * teto)

/-- 1 350 € in cents. -/
def tetoPerCapita : Cents := 135000

/-- Source: DRR 29/2021/A [anexo] art. 4 n.º 1 b) (vigor 2022-03-08). A drop of at least 25 % from `antes`
to `depois`. -/
def quebra25 (antes depois : Cents) : Bool := decide (100 * (antes - depois) ≥ 25 * antes)

/-- Three consecutive months (pairs: 2019 month, homologous current month) each with a ≥ 25 % drop. -/
def tresMesesConsecutivos : List (Cents × Cents) → Bool
  | a :: b :: c :: r =>
      (quebra25 a.1 a.2 && quebra25 b.1 b.2 && quebra25 c.1 c.2) || tresMesesConsecutivos (b :: c :: r)
  | _ => false

/-- Source: DRR 29/2021/A [anexo] art. 4 (vigor 2022-03-08). Eligibility: per-capita monthly income of the
last liquidated year ≤ 1 350 € (n.º 2), and either (n.º 1) the art. 3 conditions with a ≥ 25 % drop
between the per-capita incomes of the second half of 2019 and the second half of the last liquidated year
(n.º 3), or (n.º 4 a)) the art. 3 conditions with a ≥ 25 % drop in three consecutive months against the
same months of 2019, or (n.º 4 b)) a trabalhador-estudante who involuntarily lost the job. -/
def elegivel (rendimentoAnual : Cents) (membros : Nat) (condicoesArt3 : Bool)
    (semestre2019 semestreUltimo : Cents) (meses : List (Cents × Cents))
    (trabalhadorEstudante perdeuVinculoInvoluntario : Bool) : Bool :=
  perCapitaMensalAte rendimentoAnual membros tetoPerCapita &&
    ((condicoesArt3 && quebra25 semestre2019 semestreUltimo) ||
     (condicoesArt3 && tresMesesConsecutivos meses) ||
     (trabalhadorEstudante && perdeuVinculoInvoluntario))

/-- Source: DRR 29/2021/A [anexo] art. 5 (vigor 1900-01-01). One-off non-refundable support (10⁻⁵ cent):
the table amount (`base`, table missing from the DB) increased by 5 % when more than one household member
attends higher education. -/
def apoioSocial (base : Cents) (outrosNoSuperior : Bool) : Int :=
  if outrosNoSuperior then scaled base 105000 else scaled base 100000

theorem majoracao_ge_base (b : Int) (h : 0 ≤ b) (o : Bool) :
    scaled b 100000 ≤ apoioSocial b o := by
  cases o <;> simp [apoioSocial, scaled] <;> omega

/-! ## DRR 20/2022/A -/

/-- Source: DRR 20/2022/A [anexo] art. 4 n.º 3 (vigor 1900-01-01). Coordination functions: up to 16
workers with a public employment bond of indefinite duration, designated by despacho of the Secretário
Regional. -/
def designacaoCoordenacaoOk (jaDesignados : Nat) (vinculoIndeterminado despacho : Bool) : Bool :=
  decide (jaDesignados + 1 ≤ 16) && vinculoIndeterminado && despacho

/-! ## DRR 22/2024/A -/

inductive Cultura | milho | sorgo
  deriving DecidableEq, Repr

/-- Source: DRR 22/2024/A [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Maximum density per determined
hectare (area in ares): maize ≤ 90 000 seeds/ha, sorghum ≤ 70 kg/ha (`quantidade` in seeds or kg). -/
def densidadeOk : Cultura → (quantidade ares : Nat) → Bool
  | .milho, q, a => decide (100 * q ≤ 90000 * a)
  | .sorgo, q, a => decide (100 * q ≤ 70 * a)

/-- Source: DRR 22/2024/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). Invoices dated 2024-01-01 to
2024-06-15 inclusive. -/
def faturaElegivel (d : Date) : Bool := decide (⟨2024, 1, 1⟩ ≤ d) && decide (d ≤ ⟨2024, 6, 15⟩)

/-- Source: DRR 22/2024/A [corpo] art. 6 n.º 1 (vigor 1900-01-01). Eligible request: density respected and
complete invoice information, every invoice in the window. -/
def pedidoElegivel (c : Cultura) (quantidade ares : Nat) (infoCompleta : Bool) (faturas : List Date) :
    Bool :=
  densidadeOk c quantidade ares && infoCompleta && faturas.all faturaElegivel

/-- Source: DRR 22/2024/A [corpo] art. 7 n.º 2 (vigor 1900-01-01). Per-hectare cap in cents: 265 € (maize),
145 € (sorghum). -/
def tetoHa : Cultura → Cents
  | .milho => 26500
  | .sorgo => 14500

/-- Source: DRR 22/2024/A [corpo] art. 7 n.ºs 2–3 (vigor 1900-01-01). Maximum support (10⁻⁵ cent): 80 % of
the eligible amount (invoices net of VAT, after art. 14 adjustments), capped at the per-hectare limit
times the area (ares / 100). -/
def apoioMax (c : Cultura) (elegivel : Cents) (ares : Nat) : Int :=
  min (scaled elegivel 80000) (tetoHa c * (ares : Int) * 1000)

theorem apoio_le_80 (c : Cultura) (e : Cents) (a : Nat) : apoioMax c e a ≤ scaled e 80000 :=
  Int.min_le_left _ _

theorem apoio_monotono_area (c : Cultura) (e : Cents) (a₁ a₂ : Nat) (h : a₁ ≤ a₂) :
    apoioMax c e a₁ ≤ apoioMax c e a₂ := by
  have hc : 0 ≤ tetoHa c := by cases c <;> decide
  have : tetoHa c * (a₁ : Int) * 1000 ≤ tetoHa c * (a₂ : Int) * 1000 := by
    have := Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr h) hc
    simp only [Cents] at *
    omega
  simp only [apoioMax]
  simp only [Cents] at *
  omega

/-- 2 700 000 € in cents. -/
def limiteOrcamental : Cents := 270000000

/-- Source: DRR 22/2024/A [corpo] art. 8 (vigor 2025-07-15). Rateio: if total requests exceed the
2 700 000 € budget, each eligible amount is scaled by limit / total (floor). -/
def elegivelAposRateio (elegivel totalPedidos : Cents) : Cents :=
  if limiteOrcamental < totalPedidos then elegivel * limiteOrcamental / totalPedidos else elegivel

theorem rateio_le_elegivel (e t : Cents) (he : 0 ≤ e) : elegivelAposRateio e t ≤ e := by
  unfold elegivelAposRateio
  split
  · rename_i h
    have ht : 0 < t := by unfold limiteOrcamental at h; simp only [Cents] at *; omega
    have h1 : e * limiteOrcamental ≤ e * t :=
      Int.mul_le_mul_of_nonneg_left (Int.le_of_lt h) he
    have h2 : e * limiteOrcamental / t ≤ e * t / t := Int.ediv_le_ediv ht h1
    rw [Int.mul_ediv_cancel _ (Int.ne_of_gt ht)] at h2
    exact h2
  · exact Int.le_refl _

/-- Source: DRR 22/2024/A [corpo] art. 13 n.º 3 (vigor 1900-01-01). On-site control sample: at least 5 %
of the requests and at least 5 % of the amounts at stake. -/
def amostraOk (pedidosAmostra pedidosTotal : Nat) (montanteAmostra montanteTotal : Cents) : Bool :=
  decide (100 * pedidosAmostra ≥ 5 * pedidosTotal) && decide (100 * montanteAmostra ≥ 5 * montanteTotal)

/-- Source: DRR 22/2024/A [corpo] art. 14 (vigor 1900-01-01). Amount on which support is computed, from the
declared and the determined (by controls) amounts: difference ≤ 10 % of determined → determined;
> 10 % and ≤ 30 % → determined minus twice the difference; > 30 % → nothing. Null determined area with a
positive declaration → refused (n.º 3). -/
def montanteBase (declarado determinado : Cents) : Cents :=
  if declarado ≤ determinado then declarado
  else
    let dif := declarado - determinado
    if 100 * dif ≤ 10 * determinado then determinado
    else if 100 * dif ≤ 30 * determinado then determinado - 2 * dif
    else 0

theorem reducao_nao_negativa (decl det : Int) (h : 0 ≤ decl) : 0 ≤ montanteBase decl det := by
  unfold montanteBase
  repeat' split
  all_goals (simp only [Cents] at *; omega)

/-- At a difference of exactly 30 % the base is 40 % of the determined amount; any larger difference gives 0. -/
theorem reducao_cliff_30 (det dif : Int) (h0 : 0 < det) :
    (100 * dif = 30 * det → 10 * montanteBase (det + dif) det = 4 * det) ∧
    (100 * dif > 30 * det → montanteBase (det + dif) det = 0) := by
  constructor
  · intro h
    unfold montanteBase
    repeat' split
    all_goals (simp only [Cents] at *; omega)
  · intro h
    unfold montanteBase
    repeat' split
    all_goals (simp only [Cents] at *; omega)

/-- Just above the 10 % tolerance the base falls below 80 % of the determined amount. -/
theorem reducao_salto_10 (det dif : Int) (h : 100 * dif > 10 * det)
    (h30 : 100 * dif ≤ 30 * det) : 10 * montanteBase (det + dif) det < 8 * det := by
  unfold montanteBase
  repeat' split
  all_goals (simp only [Cents] at *; omega)

end Law.Acts.Varios.P1962
