import Law.Common

/-!
# Portaria 67/2012 (estruturas residenciais para pessoas idosas, ERPI), part 7

## Articles formalized
2 (scope; when arts. 15.º-18.º and anexo II apply to existing homes, by the 30 % capacity-expansion test),
5 (who may be admitted: 65+ with a qualifying reason, justified exception for younger adults, carer respite),
6 (capacity 4..120, functional units of at most 60, units dispensed up to 80, n.º 5 extension for clinical discharge),
9-A (individual care plan: 6-month monitoring ceiling, revision triggers, signatures, family consultation),
11 (technical director: 50 % allowed up to 30 residents, variable schedule with 3 h daily presence below 15),
12 (minimum staff ratios, with the grande-dependência ratios, n.º 4 flexibility, n.º 5 external services,
n.º 6 volunteers excluded, n.º 7 small homes), 14 (internal regulation: contents, delivery, 30-day prior
communication of changes), 17 (access and parking, with the up-to-20 exemptions), 18 (functional areas, per-unit
autonomy, laundry and small-home dispensations).
Triaged: 16 (open-textured).

## Modelling choices and readings
* Capacities and staff are `Nat`. "Por cada N residentes" is read as one per started block of N (ceiling); the floor
  reading would leave a 7-resident home without any direct-care assistant (`ada_floor_reading_zero`), which the
  24-hour rule of 12 n.º 1 excludes.
* 12 n.º 3 ("Sempre que a estrutura residencial acolha idosos em situação de grande dependência") is read literally:
  one such resident switches the whole home to the stricter ratios (`grande_dependencia_cliff`).
* 12 n.º 5: "pessoal de cozinha e de limpeza" read as alíneas f), g) (kitchen) and e), h) (domestic/auxiliary staff),
  dispensed only when all three services (hygiene, laundry, meals) are contracted out.
* 12 n.º 7: homes up to 20 residents need "no mínimo" a)-d) and h); e), f), g) are then not required.
* 12 n.º 4 flexibility ("com a necessária flexibilidade") is a `Bool` input: when granted, the ratios are not binding.
* 2 n.º 2-3: capacity expansion compared exactly as `(new - old) * 100 > 30 * old`; exactly 30 % falls in n.º 3.
* 6 n.º 5: places above 120 are allowed only when every extra place is for adults with clinical and social discharge
  under a revised cooperation agreement (inputs).
* 9-A n.º 3: "periodicidade máxima de seis meses" read as: next evaluation no later than 6 calendar months after
  the previous one (day clamped to month end).
* 14 n.º 4: "até 30 dias prévios à sua entrada em vigor" read as communication at least 30 days before entry into
  force.
* 11 n.º 5: the 50 % allowance of n.º 4 still applies below 15 residents; n.º 5 only frees the weekly distribution.
* "Adulta", the qualifying reasons of 5 n.º 1 and all judgement calls are `Bool` inputs.

## Notes (not findings)
* 17 n.º 5 (main and service access may coincide up to 20 residents) adds nothing: n.º 6 already removes the n.º 4
  duty to have the two accesses for those homes (`art17_n5_redundant`).
* 17 n.º 6 exempts n.ºs 2 and 4 but not n.º 3, so a home up to 20 residents with no municipal parking rules still needs
  one ambulance/loading place (`small_home_still_needs_ambulance_place`), although n.º 3 reads as a fallback to n.º 2.
* 12 n.º 7 lists alínea e) among the dispensable ones only implicitly; e) applies from 40 residents anyway.
* 6: a 61..80-resident home is compliant with no functional units but not with a single unit (unit cap 60)
  (`art6_single_unit_vs_none`); from 81 residents at least two units are needed (`art6_two_units_needed`).
* 2 n.º 2-3 limit arts. 15.º-18.º: the art. 17/18 checks here are gated by `arts15to18Apply`.

## Findings
None.

## Left out
Anexo I area tables (fichas) and anexo II (not in this batch), the content of the Despacho Normativo 12/98 (an
input: whether the licence was issued under its anexo I), the RGEU, municipal parking rules (input), art. 12 n.ºs 8-10
(qualitative), 11 n.ºs 1-3 (qualifications and duties, judgement).
-/

namespace Law.Acts.Portaria_67_2012.P007

open Law

/-- Ceiling division, `n / k` rounded up (for `k > 0`). -/
def ceilDiv (n k : Nat) : Nat := (n + k - 1) / k

/-! ## Art. 2 — scope -/

/-- Situation of a residential structure under art. 2 n.º 1. -/
inductive Situacao where
  /-- a) new or adapted building -/
  | novo
  /-- b) licensing or cooperation agreement pending at entry into force -/
  | emCurso
  /-- c) already licensed / provisionally authorised / with cooperation agreement -/
  | existente
  deriving DecidableEq, Repr

/-- Capacity expansion strictly above 30 % of the previous capacity. -/
def expansaoAcima30 (old new : Nat) : Bool := decide ((new - old) * 100 > 30 * old)

/-- Source: Portaria 67/2012 [decreto] art. 2 n.º 2 (vigor 2023-11-14). Arts. 15.º-18.º apply unless the home is
an existing one (n.º 1 c)) not licensed under anexo I of DN 12/98, and does not expand capacity by more than 30 %. -/
def arts15to18Apply (s : Situacao) (licAnexoI_DN12_98 : Bool) (old new : Nat) : Bool :=
  match s with
  | .existente => licAnexoI_DN12_98 || expansaoAcima30 old new
  | _ => true

/-- Source: Portaria 67/2012 [decreto] art. 2 n.º 3 (vigor 2023-11-14). Anexo II applies, to the new area only, to
the homes of n.º 2 that do works expanding capacity by up to 30 %. -/
def anexoIIAppliesToNewArea (s : Situacao) (licAnexoI_DN12_98 : Bool) (old new : Nat) : Bool :=
  s == .existente && !licAnexoI_DN12_98 && old < new && !expansaoAcima30 old new

/-- The two regimes of n.º 2 and n.º 3 never overlap for the homes of n.º 2. -/
theorem art2_regimes_exclusive (old new : Nat) :
    ¬ (arts15to18Apply .existente false old new = true ∧
       anexoIIAppliesToNewArea .existente false old new = true) := by
  simp [arts15to18Apply, anexoIIAppliesToNewArea]
  intro h _; exact h

/-- Exactly 30 % (100 → 130) is still n.º 3 (anexo II), 31 % is n.º 2 (full arts. 15.º-18.º). -/
theorem art2_boundary :
    anexoIIAppliesToNewArea .existente false 100 130 = true ∧
    arts15to18Apply .existente false 100 130 = false ∧
    arts15to18Apply .existente false 100 131 = true := by decide

/-! ## Art. 5 — who is admitted -/

/-- Source: Portaria 67/2012 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Persons aged 65+ who cannot stay at home for
family reasons, dependency, isolation, loneliness or insecurity; n.º 2: younger adults in duly justified exceptional
situations; n.º 3: temporary stays for carer absence, impediment or rest. -/
def destinatario (idade : Nat) (adulto motivoN1 excecaoJustificada descansoCuidador : Bool) : Bool :=
  (decide (65 ≤ idade) && motivoN1) ||
  (decide (idade < 65) && adulto && excecaoJustificada) ||
  descansoCuidador

/-- Without the respite route, a person under 65 is admitted only through a justified exception. -/
theorem under65_needs_exception (i : Nat) (h : i < 65) (a m e : Bool) :
    destinatario i a m e false = true → e = true := by
  cases e <;> simp_all [destinatario] <;> omega

/-! ## Art. 6 — capacity and functional units -/

/-- Source: Portaria 67/2012 [decreto] art. 6 n.º 1 (vigor 2023-11-14). Capacity between 4 and 120 residents;
n.º 5: places above 120 allowed when all extra places, under a revised cooperation agreement, are for adults with
clinical and social discharge. -/
def capacidadeValida (cap : Nat) (lugaresAltaClinica : Nat) (acordoRevisto : Bool) : Bool :=
  decide (4 ≤ cap) &&
  (decide (cap ≤ 120) || (acordoRevisto && decide (cap - 120 ≤ lugaresAltaClinica)))

/-- Source: Portaria 67/2012 [decreto] art. 6 n.º 3 (vigor 2023-11-14). Each functional unit holds at most 60
residents; n.º 4: up to 80 residents units are optional; units, when used, partition the capacity (n.º 2). -/
def unidadesValidas (cap : Nat) (unidades : List Nat) : Bool :=
  (unidades.all (· ≤ 60)) &&
  (if unidades.isEmpty then decide (cap ≤ 80) else decide (unidades.foldr (· + ·) 0 = cap))

/-- A 70-resident home may run without units, but not as a single unit. -/
theorem art6_single_unit_vs_none :
    unidadesValidas 70 [] = true ∧ unidadesValidas 70 [70] = false := by decide

/-- Above 80 residents, a valid organisation has at least two units. -/
theorem art6_two_units_needed (cap : Nat) (h : 80 < cap) (u : Nat) :
    unidadesValidas cap [] = false ∧ unidadesValidas cap [u] = false := by
  constructor
  · simp [unidadesValidas]; omega
  · simp [unidadesValidas]; omega

/-! ## Art. 9-A — individual care plan (PIC) -/

/-- `k` calendar months later, day clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 67/2012 [decreto] art. 9-A n.º 3 (vigor 2023-11-14). The PIC is evaluated at most every six
months: the next evaluation must not be later than 6 months after the previous one. -/
def avaliacaoNoPrazo (anterior seguinte : Date) : Bool :=
  decide (seguinte ≤ addMonths anterior 6)

/-- Source: Portaria 67/2012 [decreto] art. 9-A n.º 3 (vigor 2023-11-14). Revision is due when requested by the
resident, legal representative or family, or when circumstances call for a change. -/
def revisaoDevida (pedidoResidente pedidoRepresentante pedidoFamilia circunstancias : Bool) : Bool :=
  pedidoResidente || pedidoRepresentante || pedidoFamilia || circunstancias

/-- Who consults the PIC. -/
inductive Consulente where
  | pessoa | representante | familia
  deriving DecidableEq, Repr

/-- Source: Portaria 67/2012 [decreto] art. 9-A n.º 4 (vigor 2023-11-14). The PIC is dated and signed by all
participating professionals and by the person, representative or family; it may be consulted by them "desde que
autorizado pelo próprio" (read as conditioning the family's access). -/
def picValido (datado assinadoProfissionais assinadoPessoaOuRepresentanteOuFamilia : Bool) : Bool :=
  datado && assinadoProfissionais && assinadoPessoaOuRepresentanteOuFamilia

/-- Source: Portaria 67/2012 [decreto] art. 9-A n.º 4 (vigor 2023-11-14). Consultation right. -/
def podeConsultar (c : Consulente) (autorizadoPeloProprio : Bool) : Bool :=
  match c with
  | .familia => autorizadoPeloProprio
  | _ => true

example : avaliacaoNoPrazo ⟨2024, 8, 31⟩ ⟨2025, 2, 28⟩ = true ∧
    avaliacaoNoPrazo ⟨2024, 8, 31⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 11 — technical director -/

/-- Source: Portaria 67/2012 [decreto] art. 11 n.º 4 (vigor 2023-11-14). Minimum dedication of the technical
director, in percent: 50 % allowed when capacity ≤ 30, otherwise full time. -/
def dedicacaoMinimaDT (cap : Nat) : Nat := if cap ≤ 30 then 50 else 100

/-- Source: Portaria 67/2012 [decreto] art. 11 n.º 5 (vigor 2023-11-14). Compliance of the director's schedule:
dedication at least the n.º 4 minimum; a variable weekly schedule only below 15 residents, with at least three hours
of presence every day. -/
def horarioDTValido (cap dedicacao : Nat) (horarioVariavel : Bool) (minHorasDiarias : Nat) : Bool :=
  decide (dedicacaoMinimaDT cap ≤ dedicacao) &&
  (!horarioVariavel || (decide (cap < 15) && decide (3 ≤ minHorasDiarias)))

/-- The variable-schedule regime is unavailable from 15 residents, even at full time. -/
theorem variavel_so_abaixo_15 (cap d h : Nat) (hc : 15 ≤ cap) :
    horarioDTValido cap d true h = false := by
  simp [horarioDTValido]; omega

/-! ## Art. 12 — staff -/

/-- Minimum staff by category (number of workers; animador counted as part-time posts). -/
structure Pessoal where
  animador : Nat
  enfermeiro : Nat
  ada : Nat
  adaNoturno : Nat
  encarregado : Nat
  cozinheiro : Nat
  ajudanteCozinha : Nat
  auxiliar : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 67/2012 [decreto] art. 12 n.º 2 (vigor 2024-12-11). Minimum staff besides the director, with
n.º 3 (grande dependência: nurse 1/20, ADA 1/5, auxiliary 1/15), n.º 5 (external hygiene, laundry and meals dispense
kitchen and cleaning staff) and n.º 7 (up to 20 residents only a)-d) and h)). -/
def pessoalMinimo (n : Nat) (grandeDependencia externalizado : Bool) : Pessoal :=
  let pequena := decide (n ≤ 20)
  { animador := ceilDiv n 40
    enfermeiro := if grandeDependencia then ceilDiv n 20 else ceilDiv n 40
    ada := if grandeDependencia then ceilDiv n 5 else ceilDiv n 8
    adaNoturno := ceilDiv n 20
    encarregado := if pequena || externalizado then 0 else if 40 ≤ n then 1 else 0
    cozinheiro := if pequena || externalizado then 0 else 1
    ajudanteCozinha := if pequena || externalizado then 0 else ceilDiv n 20
    auxiliar := if externalizado then 0
      else if grandeDependencia then ceilDiv n 15 else ceilDiv n 20 }

/-- Componentwise `≥`. -/
def Pessoal.cobre (p m : Pessoal) : Bool :=
  decide (m.animador ≤ p.animador) && decide (m.enfermeiro ≤ p.enfermeiro) && decide (m.ada ≤ p.ada) &&
  decide (m.adaNoturno ≤ p.adaNoturno) && decide (m.encarregado ≤ p.encarregado) &&
  decide (m.cozinheiro ≤ p.cozinheiro) && decide (m.ajudanteCozinha ≤ p.ajudanteCozinha) &&
  decide (m.auxiliar ≤ p.auxiliar)

/-- Source: Portaria 67/2012 [decreto] art. 12 n.º 4 (vigor 2024-12-11). Staffing compliance: the employed staff
`p` (volunteers excluded, n.º 6) covers the minimum, unless the indicators were flexibly adapted (n.º 4). -/
def pessoalConforme (p : Pessoal) (n : Nat) (grandeDependencia externalizado adaptacaoFlexivel : Bool) : Bool :=
  adaptacaoFlexivel || p.cobre (pessoalMinimo n grandeDependencia externalizado)

/-- One grande-dependência resident in a 40-resident home raises nurses 1 → 2, ADA 5 → 8, auxiliaries 2 → 3. -/
theorem grande_dependencia_cliff :
    (pessoalMinimo 40 false false).enfermeiro = 1 ∧ (pessoalMinimo 40 true false).enfermeiro = 2 ∧
    (pessoalMinimo 40 false false).ada = 5 ∧ (pessoalMinimo 40 true false).ada = 8 ∧
    (pessoalMinimo 40 false false).auxiliar = 2 ∧ (pessoalMinimo 40 true false).auxiliar = 3 := by decide

/-- The floor reading of "por cada 8 residentes" gives no day ADA to a 7-resident home. -/
theorem ada_floor_reading_zero : 7 / 8 = 0 ∧ (pessoalMinimo 7 false false).ada = 1 := by decide

/-- The grande-dependência ratios never lower any requirement. -/
theorem grande_dependencia_monotone (n : Nat) (e : Bool) :
    (pessoalMinimo n true e).cobre (pessoalMinimo n false e) = true := by
  cases e <;> simp [pessoalMinimo, Pessoal.cobre, ceilDiv] <;> omega

/-- Every home has at least one day ADA, one night ADA and one nurse (n ≥ 1). -/
theorem staff_never_zero (n : Nat) (h : 1 ≤ n) (g e : Bool) :
    1 ≤ (pessoalMinimo n g e).ada ∧ 1 ≤ (pessoalMinimo n g e).adaNoturno ∧
    1 ≤ (pessoalMinimo n g e).enfermeiro := by
  cases g <;> simp [pessoalMinimo, ceilDiv] <;> omega

/-! ## Art. 14 — internal regulation -/

/-- Contents required by art. 14 n.º 1. -/
structure Regulamento where
  admissaoListasEspera : Bool
  direitosDeveres : Bool
  horarioVisitas : Bool
  comparticipacoesFamiliares : Bool
  suprimentoConsentimento : Bool
  protocolosEmergencia : Bool

/-- Source: Portaria 67/2012 [decreto] art. 14 n.º 1 (vigor 2023-11-14). The internal regulation contains a)-f),
alínea d) only "quando aplicável" (family contributions apply). -/
def regulamentoCompleto (r : Regulamento) (comparticipacoesAplicaveis : Bool) : Bool :=
  r.admissaoListasEspera && r.direitosDeveres && r.horarioVisitas &&
  (!comparticipacoesAplicaveis || r.comparticipacoesFamiliares) &&
  r.suprimentoConsentimento && r.protocolosEmergencia

/-- Source: Portaria 67/2012 [decreto] art. 14 n.º 4 (vigor 2023-11-14). A change is communicated to the ISS, I. P.
at least 30 days before it enters into force. -/
def alteracaoComunicadaATempo (comunicacao entradaEmVigor : Date) : Bool :=
  decide (comunicacao.addDays 30 ≤ entradaEmVigor)

/-- Source: Portaria 67/2012 [decreto] art. 14 n.º 2 (vigor 2023-11-14). A copy is handed over when the services
contract is signed (the delivery date equals the contract date). -/
def entregaNoAtoDoContrato (dataContrato dataEntrega : Date) : Bool := dataContrato == dataEntrega

example : alteracaoComunicadaATempo ⟨2025, 1, 1⟩ ⟨2025, 1, 31⟩ = true ∧
    alteracaoComunicadaATempo ⟨2025, 1, 2⟩ ⟨2025, 1, 31⟩ = false := by decide

/-! ## Art. 17 — accesses -/

/-- Inputs of art. 17 for one building. -/
structure Acessos where
  acessosViaPublicaIdentificados : Bool
  regulamentoCamarario : Bool
  estacionamentoConformeCamara : Bool
  lugaresAmbulanciaCargas : Nat
  acessoPrincipal : Bool
  acessoServico : Bool

/-- Source: Portaria 67/2012 [decreto] art. 17 n.º 1 (vigor 2023-11-14). Access compliance: n.º 1 identified road
and pedestrian access; n.º 2 parking per municipal rules and n.º 4 main and service accesses, both waived up to 20
residents (n.º 6); n.º 3 at least one ambulance/loading place where no municipal rules exist (not waived by n.º 6);
n.º 5 main and service access may coincide up to 20 residents. -/
def acessosConformes (cap : Nat) (a : Acessos) : Bool :=
  let pequena := decide (cap ≤ 20)
  a.acessosViaPublicaIdentificados &&
  (pequena || !a.regulamentoCamarario || a.estacionamentoConformeCamara) &&
  (a.regulamentoCamarario || decide (1 ≤ a.lugaresAmbulanciaCargas)) &&
  (pequena || (a.acessoPrincipal && a.acessoServico))

/-- The same check with n.º 5 written out (a coinciding access counts as both up to 20 residents). -/
def acessosConformesN5 (cap : Nat) (a : Acessos) : Bool :=
  acessosConformes cap
    (if cap ≤ 20 && a.acessoPrincipal then { a with acessoServico := true } else a)

/-- Source: Portaria 67/2012 [decreto] art. 17 n.º 5 (vigor 2023-11-14). Writing out n.º 5 changes no outcome. -/
theorem art17_n5_redundant (cap : Nat) (a : Acessos) :
    acessosConformesN5 cap a = acessosConformes cap a := by
  unfold acessosConformesN5
  by_cases h : cap ≤ 20 <;> by_cases hp : a.acessoPrincipal = true <;>
    simp [h, hp, acessosConformes]

/-- A 20-resident home without municipal rules and without an ambulance place fails art. 17. -/
theorem small_home_still_needs_ambulance_place :
    acessosConformes 20 ⟨true, false, false, 0, false, false⟩ = false ∧
    acessosConformes 20 ⟨true, false, false, 1, false, false⟩ = true := by decide

/-! ## Art. 18 — functional areas -/

/-- Functional areas of art. 18 n.º 1 a)-i). -/
inductive Area where
  | rececao | direcao | pessoal | convivio | refeicoes | alojamento | cozinhaLavandaria | enfermagem | apoio
  deriving DecidableEq, Repr

def Area.all : List Area :=
  [.rececao, .direcao, .pessoal, .convivio, .refeicoes, .alojamento, .cozinhaLavandaria, .enfermagem, .apoio]

/-- Source: Portaria 67/2012 [decreto] art. 18 n.º 1 (vigor 2023-11-14). Whether an area is mandatory: all are,
except that n.º 6 lets homes up to 20 residents dispense areas when care and staff conditions stay adequate
(`dispensaJustificada`, per area). The laundry part of g) is handled by `lavandariaFisicaExigida` (n.º 5). -/
def areaObrigatoria (cap : Nat) (dispensaJustificada : Area → Bool) (x : Area) : Bool :=
  !(decide (cap ≤ 20) && dispensaJustificada x)

/-- Source: Portaria 67/2012 [decreto] art. 18 n.º 5 (vigor 2023-11-14). No dedicated laundry space is needed when
laundry is contracted out. -/
def lavandariaFisicaExigida (cap : Nat) (dispensaJustificada : Area → Bool) (lavandariaExterna : Bool) : Bool :=
  areaObrigatoria cap dispensaJustificada .cozinhaLavandaria && !lavandariaExterna

/-- Source: Portaria 67/2012 [decreto] art. 18 n.º 2 (vigor 2023-11-14). With more than one functional unit, each
unit has its own convívio/atividades and alojamento areas: the number of such areas is at least the number of units. -/
def autonomiaUnidades (numUnidades numConvivio numAlojamento : Nat) : Bool :=
  numUnidades ≤ 1 || (decide (numUnidades ≤ numConvivio) && decide (numUnidades ≤ numAlojamento))

/-- Above 20 residents every area of n.º 1 is mandatory, whatever is claimed as justified. -/
theorem all_areas_above_20 (cap : Nat) (h : 20 < cap) (d : Area → Bool) (x : Area) :
    areaObrigatoria cap d x = true := by
  simp [areaObrigatoria]; omega

end Law.Acts.Portaria_67_2012.P007
