import Law.Common

/-!
# Lei 39/2021 (regime jurídico de criação, modificação e extinção de freguesias), batch 007

Text read from `data/dre.sqlite3` (Lei n.º 39/2021, DR n.º 121/2021, Série I de 2021-06-24).

## Articles formalized
* art. 6 n.ºs 1–2: economic viability (judgment input) and the 30 % Fundo de Financiamento de
  Freguesias floor for the new parish (`fffFloorMet`, `eficaciaOk`).
* art. 7 n.ºs 1–3: electors floor (750, or 250 in interior territories), area ceiling 25 % of the
  municipality, urban area floor 2 %, contiguity, all cumulative (`populacaoOk`, `territorioOk`,
  `art7Ok`).
* art. 10 n.ºs 1–3: who may propose (one third of the members of each parish assembly, or the
  citizens' threshold borrowed from Lei 75/2013 art. 12 n.º 1 c)) and the mandatory content/annexes.
* art. 11 n.ºs 1–3: 15 working-day opinion of the junta, special meeting, approval in every parish
  assembly by absolute majority of the members em efetividade de funções.
* art. 12 n.ºs 1–6: referral to the municipal assemblies, câmara opinion in 15 working days,
  silence = favourable, approval in every municipal assembly by majority of members em efetividade.
* art. 15 n.ºs 1–4: six-month freeze before national elections; for intercalary elections only the
  parishes involved, from the triggering fact until the election; first election at the next
  national local elections.
* art. 17 n.ºs 1–3: installing commission (≤ 6 months, odd size, at most five citizens).
* art. 25 n.ºs 1–2: transitional correction of the 2012/2013 aggregations (arts. 5–7 minus 6 n.º 2
  and 7 n.º 2; start within one year; simple majority).
* art. 30: entry into force 180 days after publication.

## Modelling choices
* Areas are in any common unit (`Nat`); percentages are compared by cross-multiplication.
* Times in art. 15/17 are abstract day indices (`Nat`) and "seis meses" is a parameter `s`; the
  freeze window is `[e - s, e)` (creation on the day exactly six months before is inside it).
* Art. 7 n.º 1: main reading (`minEleitores`) treats b) as a special floor that replaces a) in
  interior territories; the literal-cumulative reading (a) also applies there, making b) dead) is
  `minEleitoresCumulative`; `art7_readings_differ` gives the exact divergence (250 ≤ e < 750).
  N.º 3 says the population and territory *criteria* are cumulative, which supports the main reading.
* Art. 10 n.º 1 b) imports Lei 75/2013 [anexo] art. 12 n.º 1 c) (30×/50× the assembly size, switch at
  5000); "aquele número de cidadãos eleitores" is read as the parish's registered electors.
  Art. 10 speaks of "freguesia de origem" in the singular; with several origin parishes we require the
  threshold in each (parallel to a)).
* Art. 17 n.º 3 c) "em número não superior a cinco": read as a total for the commission.
* Art. 30: "180 dias após a sua publicação" computed as publication + 180 calendar days = 2021-12-21;
  art. 25 n.º 2 one-year window then ends 2022-12-21 (same day and month, next year).

## Notes (not findings)
* Art. 15 n.º 3 says "a proibição prevista no número anterior" (n.º 2, intercalary elections); read
  so, it is coherent.
* Art. 25 n.º 2 (simple majority to *start* the correction) and art. 11 n.º 3 / art. 12 n.º 6
  (absolute majority to *approve* in the arts. 10–13 procedure that follows) are two different votes;
  `simple_not_absolute` shows the first does not imply the second.
* Art. 25 n.º 1 waives art. 7 n.º 2 entirely, so a correction may produce a discontinuous parish or
  one above 25 % of the municipality (`correction_skips_territory`); art. 25 n.º 3 (restore the earlier
  parishes) bounds this in practice.
* Art. 11 has no silence rule for the junta's opinion, art. 12 n.º 5 has one for the câmara.

## Findings
* `commission_expires_before_election`: depends on the reading. Until the organs are constituted,
  art. 17 n.º 1 gives the administration to an installing commission, «definida nos termos da lei
  que cria a freguesia, cujas funções não podem exceder o prazo de seis meses». The first election
  is on the date of the «eleições autárquicas seguintes» (art. 15 n.º 4), and art. 15 n.º 1 forbids
  the creation in the six months before any national election.
  - the six months run from the creation (art. 18 n.º 1: from the entry into force of the law that
    creates the parish, taken as the date of art. 15 n.º 1): the parish is created more than six
    months before its first election, the commission always ends before it, and in between nobody
    lawfully administers the parish;
  - the six months run from the installation, whose date the law that creates the parish can set,
    since it defines the commission: the commission can last until the election. No defect.

## Left out
* Arts. 4, 5, 8, 9, 13, 14, 16, 18–24 are outside this batch. The judgment parts (viability report,
  "erro manifesto e excecional", list of interior territories in Portaria 208/2017, DGAL data) are
  `Bool` inputs. Art. 17 n.ºs 4–5 (how citizens are chosen; competences) are organisational.
-/

namespace Law.Acts.Lei_39_2021.P007

open Law

/-! ## Art. 6 — eficácia e eficiência da gestão pública -/

/-- Source: Lei 39/2021 [decreto] art. 6 n.º 2 (vigor 1900-01-01). New parish's FFF share must be at
least 30 % of the FFF of the origin parish(es): `10 * new ≥ 3 * origins`. -/
def fffFloorMet (fffNova : Cents) (fffOrigem : List Cents) : Bool :=
  decide (10 * fffNova ≥ 3 * fffOrigem.foldl (· + ·) 0)

/-- Source: Lei 39/2021 [decreto] art. 6 n.ºs 1–2 (vigor 1900-01-01). Criterion met: viability shown
by the prospective financial report (judgment input) and the FFF floor. -/
def eficaciaOk (viabilidadeDemonstrada : Bool) (fffNova : Cents) (fffOrigem : List Cents) : Bool :=
  viabilidadeDemonstrada && fffFloorMet fffNova fffOrigem

/-! ## Art. 7 — população e território -/

/-- Source: Lei 39/2021 [decreto] art. 7 n.º 1 a)–b) (vigor 1900-01-01). Minimum electors per parish:
250 in interior territories (Portaria 208/2017 annex), otherwise 750 (main reading). -/
def minEleitores (interior : Bool) : Nat := if interior then 250 else 750

/-- Source: Lei 39/2021 [decreto] art. 7 n.º 1 a)–b) (vigor 1900-01-01). Alternative literal reading:
both alíneas apply cumulatively, so a) binds everywhere. -/
def minEleitoresCumulative (interior : Bool) : Nat := max 750 (if interior then 250 else 0)

/-- Source: Lei 39/2021 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Population criterion. -/
def populacaoOk (eleitores : Nat) (interior : Bool) : Bool := decide (eleitores ≥ minEleitores interior)

/-- Inputs of the territory criterion (areas in any common unit). -/
structure Territorio where
  area : Nat
  areaMunicipio : Nat
  urbana : Bool
  continuo : Bool
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 7 n.º 2 a)–c) (vigor 1900-01-01). Area ≤ 25 % of the
municipality; urban parishes ≥ 2 %; territory contiguous. -/
def territorioOk (t : Territorio) : Bool :=
  decide (4 * t.area ≤ t.areaMunicipio) &&
  (!t.urbana || decide (50 * t.area ≥ t.areaMunicipio)) &&
  t.continuo

/-- Source: Lei 39/2021 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Population and territory criteria
are cumulative. -/
def art7Ok (eleitores : Nat) (interior : Bool) (t : Territorio) : Bool :=
  populacaoOk eleitores interior && territorioOk t

/-- The two readings of art. 7 n.º 1 differ exactly for interior parishes with 250–749 electors. -/
theorem art7_readings_differ (e : Nat) (interior : Bool) :
    (decide (e ≥ minEleitores interior) ≠ decide (e ≥ minEleitoresCumulative interior)) ↔
      (interior = true ∧ 250 ≤ e ∧ e < 750) := by
  cases interior <;> simp [minEleitores, minEleitoresCumulative] <;> omega

/-- Urban parishes must lie in the band [2 %, 25 %] of the municipal area; the band is never empty
for a municipality of positive area that is a multiple of 100 units (e.g. 10 % qualifies). -/
theorem urban_band_nonempty (A : Nat) :
    territorioOk ⟨10 * A, 100 * A, true, true⟩ = true := by
  simp [territorioOk]; omega

/-! ## Art. 10 — proposta de criação -/

/-- Source: Lei 75/2013 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). Citizens needed to requisition an
extraordinary session of the parish assembly: 30 × assembly size if the parish has ≤ 5000 registered
electors, 50 × otherwise. -/
def cidadaosNecessarios (membrosAssembleia eleitoresInscritos : Nat) : Nat :=
  if eleitoresInscritos ≤ 5000 then 30 * membrosAssembleia else 50 * membrosAssembleia

/-- One origin parish, as seen by art. 10 n.º 1. -/
structure Origem where
  membrosAssembleia : Nat
  membrosProponentes : Nat
  eleitoresInscritos : Nat
  cidadaosProponentes : Nat
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 10 n.º 1 a)–b) (vigor 1900-01-01). Standing to propose: one
third of the members of the assembly of each parish concerned, or the citizens' threshold of
Lei 75/2013 art. 12 c) in each origin parish. -/
def legitimidade (os : List Origem) : Bool :=
  os.all (fun o => decide (3 * o.membrosProponentes ≥ o.membrosAssembleia)) ||
  os.all (fun o => decide (o.cidadaosProponentes ≥ cidadaosNecessarios o.membrosAssembleia o.eleitoresInscritos))

/-- Mandatory content and annexes of the proposal. -/
structure Proposta where
  denominacao : Bool
  delimitacaoESede : Bool
  modelo : Bool
  fundamentacaoArts4a9 : Bool
  mapaNova : Bool
  mapaOrigem : Bool
  inventario : Bool
  trabalhadores : Bool
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 10 n.ºs 2–3 (vigor 1900-01-01). The proposal states a)–d) of
n.º 2 and carries the listed documents a)–d) of n.º 3 (1:25 000 maps, inventory, staff). -/
def propostaCompleta (p : Proposta) : Bool :=
  p.denominacao && p.delimitacaoESede && p.modelo && p.fundamentacaoArts4a9 &&
  p.mapaNova && p.mapaOrigem && p.inventario && p.trabalhadores

/-- Cliff in the borrowed threshold: going from 5000 to 5001 registered electors raises the citizens
needed by 20 × the assembly size. -/
theorem cidadaos_cliff (m : Nat) :
    cidadaosNecessarios m 5001 = cidadaosNecessarios m 5000 + 20 * m := by
  simp [cidadaosNecessarios]; omega

/-! ## Arts. 11–12 — deliberations -/

/-- Absolute majority of members em efetividade de funções (`E` in office, `f` in favour). -/
def maioriaAbsolutaEfetividade (E f : Nat) : Bool := decide (2 * f > E)

/-- Source: Lei 39/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The junta's mandatory opinion is
due within at most 15 working days of the request. -/
def parecerJuntaTempestivo (diasUteis : Nat) : Bool := decide (diasUteis ≤ 15)

/-- A parish assembly vote: members in office, votes in favour, and whether the meeting was
specifically convened for the purpose. -/
structure VotoAF where
  efetividade : Nat
  favor : Nat
  reuniaoEspecifica : Bool
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 11 n.ºs 2–3 (vigor 1900-01-01). Approved only if every parish
assembly involved, in a specially convened meeting, approves by absolute majority of its members in
office. -/
def aprovadaAssembleiasFreguesia (vs : List VotoAF) : Bool :=
  !vs.isEmpty && vs.all (fun v => v.reuniaoEspecifica && maioriaAbsolutaEfetividade v.efetividade v.favor)

/-- Source: Lei 39/2021 [decreto] art. 12 n.ºs 4–5 (vigor 1900-01-01). The câmara's opinion counts as
issued if given within 15 working days; if none is given by then it is deemed favourable.
`parecer = none` means no opinion issued. -/
def parecerCamaraEfetivo (parecer : Option (Nat × Bool)) : Bool :=
  match parecer with
  | some (dias, favoravel) => if dias ≤ 15 then favoravel else true
  | none => true

/-- A municipal assembly vote. -/
structure VotoAM where
  efetividade : Nat
  favor : Nat
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 12 n.ºs 1, 6 (vigor 1900-01-01). Only a proposal approved under
art. 11 n.º 3 reaches the municipal assemblies; it then needs approval in all of them by majority of
their members in office. -/
def aprovadaAssembleiasMunicipais (af : List VotoAF) (am : List VotoAM) : Bool :=
  aprovadaAssembleiasFreguesia af && !am.isEmpty &&
  am.all (fun v => maioriaAbsolutaEfetividade v.efetividade v.favor)

/-- Silence of the câmara can never block the proposal (art. 12 n.º 5): only an opinion issued in time
can be unfavourable. -/
theorem camara_unfavourable_only_if_timely (p : Option (Nat × Bool)) :
    parecerCamaraEfetivo p = false → ∃ d, d ≤ 15 ∧ p = some (d, false) := by
  intro h
  match p, h with
  | some (d, b), h =>
    unfold parecerCamaraEfetivo at h
    by_cases hd : d ≤ 15
    · simp [hd] at h; exact ⟨d, hd, by simp [h]⟩
    · simp [hd] at h

/-! ## Art. 15 — suspension around elections -/

/-- An election relevant to art. 15. `facto` is the fact that triggered an intercalary election;
`envolvida` says whether the parish in question takes part in it. -/
structure Eleicao where
  data : Nat
  nacional : Bool
  facto : Nat
  envolvida : Bool
  deriving Repr

/-- Source: Lei 39/2021 [decreto] art. 15 n.ºs 1–3 (vigor 1900-01-01). Creation at day `c` is barred
by election `el`: national elections bar every creation in the `s` days ("seis meses") before; an
intercalary election bars only parishes involved in it, from the triggering fact until the vote. -/
def criacaoVedada (s c : Nat) (el : Eleicao) : Bool :=
  if el.nacional then decide (c < el.data ∧ el.data ≤ c + s)
  else el.envolvida && decide (el.facto ≤ c ∧ c < el.data)

/-- Source: Lei 39/2021 [decreto] art. 15 n.º 4 (vigor 1900-01-01). The first election of the new
parish's organs is the next national local election after creation (given as `e`, with `c < e`). -/
def primeiraEleicaoValida (c e : Nat) : Bool := decide (c < e)

/-- Source: Lei 39/2021 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Last day the installing
commission may function: its term cannot exceed `s` ("seis meses") from its start `c`. -/
def fimMaximoComissao (s c : Nat) : Nat := c + s

/-- **Finding that depends on the reading.** If the six months of art. 17 n.º 1 run from the
creation at `c`, lawful under art. 15 n.º 1 with respect to the next national local election `e`
(art. 15 n.º 4), the commission ends strictly before election day, hence before the organs can be
constituted at any `t ≥ e`. No defect if they run from an installation date that the creation law
sets. -/
theorem commission_expires_before_election (s c e t : Nat)
    (hFirst : primeiraEleicaoValida c e = true)
    (hLawful : criacaoVedada s c ⟨e, true, 0, true⟩ = false)
    (hOrgans : e ≤ t) :
    fimMaximoComissao s c < e ∧ fimMaximoComissao s c < t := by
  simp [primeiraEleicaoValida, criacaoVedada, fimMaximoComissao] at *
  omega

/-! ## Art. 17 — installing commission -/

/-- Source: Lei 39/2021 [decreto] art. 17 n.ºs 2–3 (vigor 1900-01-01). Composition: presidents of the
origin juntas, one representative per party/group represented, and at most five citizens; total odd. -/
def comissaoValida (presidentes representantes cidadaos : Nat) : Bool :=
  decide (cidadaos ≤ 5) && (presidentes + representantes + cidadaos) % 2 == 1

/-- Source: Lei 39/2021 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The commission may still act on
day `t` only within its maximum term. -/
def comissaoEmFuncoes (s c t : Nat) : Bool := decide (c ≤ t ∧ t ≤ fimMaximoComissao s c)

/-- N.ºs 2 and 3 are always jointly satisfiable: 0 or 1 citizens fixes the parity. -/
theorem comissao_always_possible (p r : Nat) : ∃ k, k ≤ 1 ∧ comissaoValida p r k = true := by
  by_cases h : (p + r) % 2 = 1
  · exact ⟨0, by omega, by simp [comissaoValida]; omega⟩
  · exact ⟨1, by omega, by simp [comissaoValida]; omega⟩

/-! ## Arts. 25 and 30 — transitional correction, entry into force -/

/-- Source: Lei 39/2021 [decreto] art. 30 (vigor 1900-01-01). Entry into force 180 days after
publication (DR of 2021-06-24). -/
def entradaEmVigor : Date := Date.addDays ⟨2021, 6, 24⟩ 180

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2021, 12, 21⟩ := by decide

/-- Source: Lei 39/2021 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Last day to start the correction
procedure: one year after entry into force (same day and month of 2022). -/
def fimPrazoCorrecao : Date := ⟨entradaEmVigor.y + 1, entradaEmVigor.m, entradaEmVigor.d⟩

/-- Source: Lei 39/2021 [decreto] art. 25 n.ºs 1–2 (vigor 1900-01-01). Transitional correction of an
aggregation under Lei 22/2012 / Lei 11-A/2013: manifest and exceptional error harming the population
(judgment), arts. 5 and 6 n.º 1 (inputs) and art. 7 n.º 1 (population only; art. 6 n.º 2 and art. 7
n.º 2 waived), started in time, after simple-majority deliberations of the parish and municipal
assemblies (favour > against). -/
def correcaoAdmissivel (erroManifesto prejuizo art5 viabilidade : Bool) (eleitores : Nat)
    (interior : Bool) (inicio : Date) (votosAF votosAM : List (Nat × Nat)) : Bool :=
  erroManifesto && prejuizo && art5 && viabilidade && populacaoOk eleitores interior &&
  decide (inicio ≤ fimPrazoCorrecao) &&
  !votosAF.isEmpty && votosAF.all (fun v => decide (v.1 > v.2)) &&
  !votosAM.isEmpty && votosAM.all (fun v => decide (v.1 > v.2))

theorem fimPrazoCorrecao_eq : fimPrazoCorrecao = ⟨2022, 12, 21⟩ := by
  rw [fimPrazoCorrecao, entradaEmVigor_eq]

/-- A correction can go ahead for a parish that would fail the ordinary territory criterion (here: a
discontinuous parish covering 60 % of the municipality) and the FFF floor is not even asked. -/
theorem correction_skips_territory :
    correcaoAdmissivel true true true true 800 false ⟨2022, 6, 1⟩ [(5, 4)] [(10, 3)] = true ∧
    art7Ok 800 false ⟨60, 100, false, false⟩ = false := by
  refine ⟨?_, by decide⟩
  simp [correcaoAdmissivel, populacaoOk, minEleitores, fimPrazoCorrecao_eq]
  decide

/-- The simple majority that starts the correction (art. 25 n.º 2) does not give the absolute majority
of members in office required to approve it (arts. 11 n.º 3, 12 n.º 6): e.g. 4–3 with 13 in office. -/
theorem simple_not_absolute :
    decide (4 > 3) = true ∧ maioriaAbsolutaEfetividade 13 4 = false := by decide

end Law.Acts.Lei_39_2021.P007
