import Law.Common
import Law.Civil.GeralObrigacoes
import Law.IRC.Regimes
import Law.IMT.Rates
import Law.Prazos.Suspensos

/-!
# EBF (DL 215/1989, anexo): Madeira free zone, municipal property tax exemptions, controlled-cost
# housing, rents, shipping, sports clubs, intellectual property, baldios, majorated costs, cinema

## Formalized
Articles formalized: 36-A, 42, 44, 44-B, 45-B, 45-C, 47, 50, 51, 54, 58, 59, 59-A, 59-E, 59-F, 59-I,
59-J. None triaged.

## Units
Money is integer cents and rates milli-percent (1 % = 1000), so `rate * cents` is in 10⁻⁵ cent. IMT
amounts come from `Law.IMT` and are in 10⁻⁶ cent. Where a half or a quota is involved the function
returns a stated multiple of the exact amount; nothing is rounded. Jobs under 36-A n.º 5 b) are in
hundredths of an annual work unit (UTA): 250 is 2.5 UTA.

## Validity in time
This file says what the articles provide, not whether they are still in force (see `Law.EBF.Sunset`).
The DRE text still displays four articles that later acts expressly repealed: 42 (Lei 83-C/2013,
artigo 210.º), 47 and 50 (Lei 43/2018, artigos 4.º and 5.º, from 2019-01-01) and 59-F (DL 45/2018,
artigo 17.º a)). They are formalized because exemptions granted for 7 or 25 years outlive the repeal
(EBF artigo 3.º n.º 2) and because the rules are complete. For
the lapse of 44-B, 51, 54, 58, 59-A, 59-E, 59-I and 59-J see `Law.EBF.Sunset`.

## Readings chosen
* 36-A n.º 3 does not say who picks among the three ceilings: the choice is an argument (`Teto`).
* 36-A n.º 4 is applied literally to the UTA count of n.º 5 b); a count between two steps has no
  plafond (`plafond` returns `none`). See the findings.
* 36-A n.º 6: the 50 % deduction applies to the whole IRC coleta. The comparison of n.º 3 is made
  against tax at the general rate `g`, an argument (17 % in artigo 87.º n.º 1 CIRC).
* 36-A n.º 14: "na proporção da taxa de IRC aplicável" is read as applicable rate / general rate.
* Periods in days are counted from the day after the event (artigo 279.º b) CC). Deadlines follow
  the national calendar; Madeira regional and municipal holidays are not in it.
* The 60 and 90-day requests to the tax office (44, 44-B, 47, 50) and the refund of 59-F n.º 12 are
  periods of the tax procedure and also pass from a Saturday (`fimEmDiaAberto`; LGT art. 57 n.º 3,
  CPPT art. 20 n.º 1, applied to every date: the DB has only the wording in force since 27 February
  2021). The other reading, Código Civil art. 279 e) alone, leaves a Saturday.
* The start of activity of 36-A n.º 2 and the request to the ICA of 59-F n.º 10 pass from a Sunday
  or holiday (Código Civil art. 279 e)). Other readings: the first is a fact, so it does not move;
  the second is an end in an administrative procedure, which also passes from a Saturday (CPA art.
  87 f)).
* The application of income of 59 n.º 1 ends with the fourth tax year, on 31 December, and the month
  for notifying an impediment is counted from that end; its "último dia útil" keeps the holidays as
  an input (`feriado`). The other reading: the application is an act, so a last day on a Sunday or
  holiday passes to the next working day (Código Civil art. 279 e)).
* 44 n.º 2 has no start rule for alínea o): the general rule of EBF artigo 12.º (the date on which the
  conditions are met) fills it. N.º 10 has no cessation rule for alínea a); the general artigo 14.º
  applies and the function returns `none`.
* 44 n.º 10 a) "logo que deixem de verificar-se" is combined with artigo 9.º n.º 1 b) CIMI (tax due from
  the year after the exemption ends); b) and c) say "no ano, inclusive".
* 45-B n.º 5: each spouse has one half, taxed at the rate of the whole property (artigo 17.º n.º 6 b)
  CIMT, which 45-B n.º 1 b) invokes). `Law.IMT.couple_gap` shows what the other reading (the table
  applied to half the value) would give.
* 45-B n.º 6 refers to artigo 11.º n.º 8 CIMT, whose c) is limited to "casos do n.º 2 do artigo 9.º e da
  alínea b) do n.º 1 do artigo 17.º"; whether it reaches 45-B is an argument.
* 47 n.º 1 and 50 n.º 1 do not say when the period starts: we take the year in which the conditions are
  met (EBF artigo 12.º).
* 54 n.º 2: the 50 % limit is applied in each of the three years.
* 59-F n.º 2 "majoração até um máximo de 30 %" can be a ceiling for the resulting rate or a 30 % increase
  of the rate. Both are kept (`Majoracao59F`); `majoracao_leituras` compares them.

## Findings
* `plafond_lacunas`, `dois_e_meio_sem_plafond`: 36-A n.º 4 sets plafonds for "um a dois", "três a cinco",
  "seis a 30" … jobs, but n.º 5 b) counts part-time and intermittent workers as fractions (UTA). With two
  full-time workers and one half-time worker the entity has 2.5 jobs and no plafond at all; n.º 2 has the
  same hole between 5 and 6 (`requisito_lacuna`). It depends on reading the steps as whole numbers; the
  act has no rounding rule.
* `divisao94_fora_de_J`: 36-A n.º 7 g) cites "NACE Rev. 2, secção J, divisão 94", but by the article's
  own list section J holds divisions 58 to 63 and 94 falls between R (90-93) and S (95, 96). The same
  words are in Lei 64/2015, artigo 3.º, so it is not a consolidation slip. Practical effect is small: the
  list is introduced by "designadamente".

## Left out
36-A n.º 10 a) (which results are foreign-source) and n.os 13, 16 (which other regimes continue) are
inputs or references. 44 n.º 11 (exemptions by agreement follow their own law). 45-B n.º 1 does not call
artigo 17.º n.º 4 or n.º 10 CIMT (10 % and 7,5 % flat rates, without any exemption); those cases are in
`Law.IMT.select`. 47 n.º 6 (subsidiary law). 59-F n.os 9, 13, 14 (revision of the provisional recognition,
EU aid intensity, regulation). 59-I n.º 3 and 42 n.º 2 (evidence) appear as conditions.
-/

namespace Law.Acts.DL_215_1989.P002
open Law Law.Date Law.Civil.GeralObrigacoes
open Law.IRC.Regimes (lastDayMonthAfter)
open Law.Prazos (calendario passaFim roll)

/-- A last day that falls on a Saturday, Sunday or holiday, passed to the next working day.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27) "transferindo-se o seu termo, quando os
prazos terminarem em dia em que os serviços ou os tribunais estiverem encerrados, para o primeiro
dia útil seguinte". -/
def fimEmDiaAberto (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- Linear arithmetic after unfolding the unit abbreviations `Cents` and `Rate` to `Int`. -/
local macro "lin" : tactic => `(tactic| ((try simp only [Cents, Rate] at *); omega))

/-! ## Artigo 36.º-A: Madeira free zone, licences from 2015 -/

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 1 (vigor 2026-01-01). Licences covered: from 1 January 2015 to 31 December 2026, both included. -/
def licencaAbrangida (licenca : Date) : Bool :=
  decide ((⟨2015, 1, 1⟩ : Date) ≤ licenca) && decide (licenca ≤ ⟨2026, 12, 31⟩)

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 1 (vigor 2026-01-01). IRC rate for covered income within the plafond: 5 % until 31 December 2033; afterwards the general rate `g`. -/
def taxaZFM (g : Rate) (data : Date) : Rate :=
  if data ≤ ⟨2033, 12, 31⟩ then 5000 else g

/-- The three groups of entities of n.º 1. -/
inductive EntidadeZFM
  /-- a): licensed within the industrial free zone. -/
  | industrial
  /-- b): licensed for sea or air transport. -/
  | transporte
  /-- c), second part: every other entity. -/
  | outra
  deriving DecidableEq, Repr

/-- The other party to an operation. -/
inductive Contraparte
  | instaladaNaZF
  /-- `estabelecimentoPTForaZF`: the operation is with a permanent establishment of the non-resident
  located in Portuguese territory outside the free zone. -/
  | naoResidente (estabelecimentoPTForaZF : Bool)
  | residenteForaDaZF
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 1 c), final part (vigor 2026-01-01). Operations with entities installed in the free zone or with non-residents, except establishments in Portuguese territory outside the zone. -/
def Contraparte.admitida : Contraparte → Bool
  | .instaladaNaZF => true
  | .naoResidente e => !e
  | .residenteForaDaZF => false

inductive RendimentoZFM
  /-- From industrial activities of artigo 4.º n.º 1 of DRg 53/82, qualified under its n.os 2 and 3, or
  from activities accessory or complementary to them. -/
  | industriaQualificada
  /-- From the licensed transport activity; `entrePortosNacionais`: carriage of passengers or cargo
  between national ports. -/
  | transporte (entrePortosNacionais : Bool)
  /-- Any other activity. -/
  | outraAtividade (exercidaNaZonaIndustrial ambitoInstitucionalZF : Bool) (c : Contraparte)
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 1 a), b) and c) (vigor 2026-01-01). Which income of which entity is taxed at the reduced rate. Alínea c) reaches industrial entities and the "restantes entidades não mencionadas nas alíneas anteriores", so not the other income of transport entities. -/
def rendimentoAbrangido : EntidadeZFM → RendimentoZFM → Bool
  | .industrial, .industriaQualificada => true
  | .transporte, .transporte nacionais => !nacionais
  | .industrial, .outraAtividade zonaInd _ c => zonaInd && c.admitida
  | .outra, .outraAtividade _ ambito c => ambito && c.admitida
  | _, _ => false

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 2 (vigor 2026-01-01). Last day to start activity: six months from the date of the licence, or one year for industrial activities and sea or air transport. -/
def limiteInicioAtividade (industrialOuTransporte : Bool) (licenca : Date) : Date :=
  passaFim (addMonths licenca (if industrialOuTransporte then 12 else 6))

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 2 a), b) and n.º 18 (vigor 2026-01-01). Eligibility requirement: one to five jobs created in the first six months of activity and at least €75,000 invested in tangible or intangible fixed assets in the first two years; or six or more jobs in the first six months. `uta6m` in hundredths of UTA (n.º 18 sends the count to n.º 5). -/
def requisitoElegibilidade (uta6m : Nat) (investimento2anos : Cents) : Bool :=
  (decide (100 ≤ uta6m ∧ uta6m ≤ 500) && decide (7500000 ≤ investimento2anos)) || decide (600 ≤ uta6m)

/-- A worker, for the job count of n.º 5. -/
structure Trabalhador where
  /-- Earns employment income paid or made available by the licensed entity. -/
  pagoPelaEntidade : Bool
  residenteFiscalRAM : Bool
  exerceAtividadeNaRAM : Bool
  /-- Worker or crew member of a ship or pleasure craft registered in the MAR. -/
  navioRegistadoMAR : Bool
  /-- Share of comparable full-time work, in hundredths of UTA (100 = full time). -/
  uta : Nat
  /-- Assigned by a temporary work agency, the licensed entity being the user. -/
  cedidoTrabalhoTemporario : Bool
  /-- Occasional assignment, the licensed entity being the assignee. -/
  cedenciaOcasional : Bool
  /-- Plurality of employers whose representative employer is not licensed in the free zone. -/
  pluralidadeRepresentanteForaZFM : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 5 a) and c) (vigor 2026-01-01). Whether a worker counts: paid by the entity and tax resident in Madeira, or working there, or on MAR-registered ships; except the three exclusions of c). -/
def Trabalhador.conta (t : Trabalhador) : Bool :=
  t.pagoPelaEntidade && (t.residenteFiscalRAM || t.exerceAtividadeNaRAM || t.navioRegistadoMAR) &&
    !t.cedidoTrabalhoTemporario && !t.cedenciaOcasional && !t.pluralidadeRepresentanteForaZFM

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 5 b) (vigor 2026-01-01). Number of jobs in hundredths of UTA: each counted worker weighs in proportion to comparable full-time work. -/
def contagemUTA (ts : List Trabalhador) : Nat :=
  ts.foldr (fun t n => (if t.conta then t.uta else 0) + n) 0

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 4 (vigor 2026-01-01). Maximum taxable amount at the reduced rate (cents), by jobs kept in the year in hundredths of UTA. `none`: no alínea covers that number of jobs. -/
def plafond (uta : Nat) : Option Cents :=
  if 100 ≤ uta ∧ uta ≤ 200 then some 273000000
  else if 300 ≤ uta ∧ uta ≤ 500 then some 355000000
  else if 600 ≤ uta ∧ uta ≤ 3000 then some 2187000000
  else if 3100 ≤ uta ∧ uta ≤ 5000 then some 3554000000
  else if 5100 ≤ uta ∧ uta ≤ 10000 then some 5468000000
  else if 10000 < uta then some 20550000000
  else none

/-- The job counts for which n.º 4 sets no plafond: under one, and each open interval between steps. The last two alíneas ("51 a 100", "mais de 100") are the only ones without a hole between them. -/
theorem plafond_lacunas (u : Nat) : plafond u = none ↔
    u < 100 ∨ (200 < u ∧ u < 300) ∨ (500 < u ∧ u < 600) ∨ (3000 < u ∧ u < 3100) ∨
      (5000 < u ∧ u < 5100) := by
  unfold plafond
  repeat' split
  all_goals simp
  all_goals omega

/-- Where plafonds exist, more jobs never lower them. -/
theorem plafond_mono (u v : Nat) (p q : Cents) (h : u ≤ v) (hp : plafond u = some p)
    (hq : plafond v = some q) : p ≤ q := by
  unfold plafond at hp hq
  repeat' split at hp
  all_goals (repeat' split at hq)
  all_goals simp at hp hq
  all_goals subst hp hq
  all_goals first | decide | omega

/-- A worker resident in Madeira, paid by the entity, with no exclusion, working `uta` hundredths. -/
def trabalhadorSimples (uta : Nat) : Trabalhador := ⟨true, true, true, false, uta, false, false, false⟩

/-- Two full-time workers give a plafond of 2.73 million; hiring a third at half time leaves the entity
with no applicable plafond; a third at full time gives 3.55 million. -/
theorem dois_e_meio_sem_plafond :
    plafond (contagemUTA [trabalhadorSimples 100, trabalhadorSimples 100]) = some 273000000 ∧
    plafond (contagemUTA [trabalhadorSimples 100, trabalhadorSimples 100, trabalhadorSimples 50]) = none ∧
    plafond (contagemUTA [trabalhadorSimples 100, trabalhadorSimples 100, trabalhadorSimples 100]) =
      some 355000000 := by decide

/-- Between 5 and 6 jobs neither eligibility requirement of n.º 2 is met, whatever is invested, although
an entity with 5 jobs and €75,000 qualifies. -/
theorem requisito_lacuna (u : Nat) (inv : Cents) (h1 : 500 < u) (h2 : u < 600) :
    requisitoElegibilidade u inv = false ∧ requisitoElegibilidade 500 7500000 = true := by
  constructor
  · simp [requisitoElegibilidade]; omega
  · decide

/-- The annual ceilings of n.º 3, of which one applies. -/
inductive Teto
  | valorAcrescentadoBruto
  | custosMaoDeObra
  | volumeDeNegocios
  deriving DecidableEq, Repr

/-- Yearly amounts of the entity, each with whether it is attributable to activity carried out through an adequate business structure located in Madeira. -/
abbrev Parcelas := List (Cents × Bool)

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 17 (vigor 2026-01-01). For n.º 3 only amounts attributable to the activity carried out through an adequate structure in Madeira count as generated, borne or made there. -/
def imputavelRAM (ps : Parcelas) : Cents :=
  ps.foldr (fun p s => (if p.2 then p.1 else 0) + s) 0

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 3 (vigor 2026-01-01). Yearly ceiling of the tax benefits (10⁻⁵ cent): 20.1 % of gross value added, or 30.1 % of labour costs, or 15.1 % of turnover, all in Madeira. -/
def tetoBeneficios (t : Teto) (vab custosPessoal vendas : Parcelas) : Int :=
  match t with
  | .valorAcrescentadoBruto => 20100 * imputavelRAM vab
  | .custosMaoDeObra => 30100 * imputavelRAM custosPessoal
  | .volumeDeNegocios => 15100 * imputavelRAM vendas

/-- Contributions of n.º 6. The first four are judgments ("contribuam para …", "promovam …"). -/
structure CondicoesIndustriais where
  modernizacao : Bool
  diversificacao : Bool
  contratacaoAltamenteQualificados : Bool
  melhoriaAmbiental : Bool
  /-- Jobs created, in hundredths of UTA (n.º 18). -/
  postosCriados : Nat
  /-- Those jobs (at least 15) kept for a minimum of five years. -/
  mantidosCincoAnos : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 6 and n.º 18 (vigor 2026-01-01). Right to the 50 % deduction from the IRC coleta: licensed for the industrial free zone and at least two of the five conditions, the fifth being 15 jobs kept for at least five years. -/
def deducaoIndustrial (zonaIndustrial : Bool) (c : CondicoesIndustriais) : Bool :=
  zonaIndustrial && decide (2 ≤ c.modernizacao.toNat + c.diversificacao.toNat +
    c.contratacaoAltamenteQualificados.toNat + c.melhoriaAmbiental.toNat +
    (decide (1500 ≤ c.postosCriados) && c.mantidosCincoAnos).toNat)

/-- Source: DL 215/1989 [anexo] art. 36-A n.os 1, 4 and 6 (vigor 2026-01-01). IRC on covered taxable income `base` ≥ 0 in a year up to 2033, before the ceiling of n.º 3: 5 % up to the plafond `p`, the general rate `g` on the rest, halved when n.º 6 applies. Unit 10⁻⁷ cent (a percentage of a percentage). -/
def coletaZFM (g : Rate) (p base : Cents) (deducao50 : Bool) : Int :=
  (if deducao50 then 50 else 100) * (5000 * min base p + g * (base - min base p))

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 3 (vigor 2026-01-01). IRC after the yearly ceiling `teto` (10⁻⁵ cent): the saving against tax at the general rate, together with the other benefits of the regime in the year (`outros`, 10⁻⁵ cent), may not exceed the ceiling, so the IRC saving is cut to what is left. Unit 10⁻⁷ cent. -/
def impostoZFM (g : Rate) (p base : Cents) (deducao50 : Bool) (teto outros : Int) : Int :=
  let normal := 100 * (g * base)
  normal - min (normal - coletaZFM g p base deducao50) (100 * max 0 (teto - outros))

private theorem split_rate (g a b : Int) : g * (b - a) = g * b - g * a := Int.mul_sub g b a

/-- The regime never costs more than general taxation, and the saving never exceeds the ceiling. -/
theorem impostoZFM_limites (g : Rate) (p base : Cents) (d : Bool) (teto outros : Int)
    (hg : 5000 ≤ g) (hb : 0 ≤ base) (hp : 0 ≤ p) :
    impostoZFM g p base d teto outros ≤ 100 * (g * base) ∧
    100 * (g * base) - impostoZFM g p base d teto outros ≤ 100 * max 0 (teto - outros) := by
  have hm : 0 ≤ min base p := by simp only [Cents] at *; omega
  have h1 : 5000 * min base p ≤ g * min base p := Int.mul_le_mul_of_nonneg_right hg hm
  have h2 : 0 ≤ g * (base - min base p) :=
    Int.mul_nonneg (by simp only [Rate] at *; omega) (by simp only [Cents] at *; omega)
  have h3 := split_rate g (min base p) base
  unfold impostoZFM coletaZFM
  simp only [Cents, Rate] at *
  generalize g * min base p = A at *
  generalize g * (base - min base p) = B at *
  generalize g * base = C at *
  generalize min base p = m at *
  cases d <;> simp <;> omega

/-- The activities of n.º 7, as (NACE Rev. 2 section, division). -/
abbrev Nace := Char × Nat

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 7 b) to g) (vigor 2026-01-01). Section and division of each activity listed ("designadamente", so not exhaustive); alínea a) is the whole of section C and has no division. -/
def listaNace : List (Char × List Nace) :=
  [('b', [('D', 35), ('E', 36), ('E', 37), ('E', 38), ('E', 39)]),
   ('c', [('G', 45), ('G', 46)]),
   ('d', [('H', 49), ('H', 50), ('H', 51), ('H', 52), ('H', 53), ('N', 79), ('J', 61)]),
   ('e', [('L', 68), ('N', 77), ('J', 58), ('J', 59), ('J', 60), ('J', 62), ('J', 63), ('C', 33), ('S', 95),
      ('M', 69), ('M', 70), ('M', 71), ('M', 72), ('M', 73), ('M', 74), ('N', 77), ('N', 78), ('N', 80),
      ('N', 81), ('N', 82), ('P', 85), ('K', 64)]),
   ('f', [('P', 85)]),
   ('g', [('E', 37), ('J', 59), ('J', 60), ('J', 63), ('R', 90), ('R', 91), ('R', 92), ('R', 93), ('P', 85),
      ('N', 78), ('N', 79), ('S', 96), ('R', 91), ('J', 94)])]

/-- The list orders divisions as it orders sections: a division of an earlier section has a lower number. -/
def secoesOrdenadas (l : List Nace) : Bool :=
  l.all fun x => l.all fun y => !(decide (x.1 < y.1)) || decide (x.2 < y.2)

/-- Every entry of n.º 7 except "secção J, divisão 94" fits one ordering of sections and divisions. With
that entry the list contradicts itself, and the only letters that would fit 94 are R and S. -/
theorem divisao94_fora_de_J :
    let todas := listaNace.flatMap (·.2)
    let resto := todas.filter (· ≠ ('J', 94))
    secoesOrdenadas todas = false ∧ secoesOrdenadas resto = true ∧
    "ABCDEFGHIJKLMNOPQRSTU".toList.filter (fun s => secoesOrdenadas ((s, 94) :: resto)) = ['R', 'S'] := by
  decide +kernel

/-- Facts for the exclusions of n.º 8. -/
structure PerfilZFM where
  atividadeIntragrupo : Bool
  /-- Main activity in 70.10 (head offices) or 70.22 (management consultancy) of section M. -/
  principal7010ou7022 : Bool
  /-- Main activity in section K (financial and insurance activities). -/
  principalSecaoK : Bool
  /-- Class 64.20, holding companies of non-financial shares (n.º 7 e), final part). -/
  gestaoParticipacoesNaoFinanceiras : Bool
  siderurgiaFibrasCarvaoOuNaval : Bool
  agriculturaFlorestaPescaAquiculturaOuExtrativa : Bool
  empresaEmDificuldade : Bool
  injuncaoDeRecuperacaoPendente : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 8 a) to e) (vigor 2026-01-01). Excluded entities: intragroup activity with main activity in 70.10 or 70.22; main activity in section K, except non-financial holding companies; steel, synthetic fibres, coal, shipbuilding; primary sector and extraction; undertakings in difficulty; pending recovery order. -/
def excluidaZFM (e : PerfilZFM) : Bool :=
  (e.atividadeIntragrupo && e.principal7010ou7022) ||
  (e.principalSecaoK && !e.gestaoParticipacoesNaoFinanceiras) ||
  e.siderurgiaFibrasCarvaoOuNaval || e.agriculturaFlorestaPescaAquiculturaOuExtrativa ||
  e.empresaEmDificuldade || e.injuncaoDeRecuperacaoPendente

/-- Source: DL 215/1989 [anexo] art. 36-A n.os 1, 2, 8, 15 and 16 (vigor 2026-01-01). Access to the regime: licence in the window, or licence under the preceding article (n.º 16, from 1 January 2015); activity started in time; eligibility requirement met; not excluded; and no benefit of the same nature under another regime used for the same income (n.º 15). -/
def acedeZFM (licenca inicio : Date) (licenciadaArtigo36 industrialOuTransporte : Bool) (uta6m : Nat)
    (investimento2anos : Cents) (perfil : PerfilZFM) (outroBeneficioMesmaNatureza : Bool) : Bool :=
  (licencaAbrangida licenca || licenciadaArtigo36) &&
  decide (inicio ≤ limiteInicioAtividade industrialOuTransporte licenca) &&
  requisitoElegibilidade uta6m investimento2anos && !excluidaZFM perfil && !outroBeneficioMesmaNatureza

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 9 (vigor 2026-01-01). Non-financial holding companies: taxed under n.º 1 and subject to the ceilings of n.º 3. The paragraph does not mention the plafonds of n.º 4; whether they apply is the argument `comPlafond`. Unit 10⁻⁷ cent. -/
def impostoSGPS (g : Rate) (base : Cents) (comPlafond : Option Cents) (teto outros : Int) : Int :=
  impostoZFM g (comPlafond.getD base) base false teto outros

/-- Without plafond and with the ceiling not reached, a holding company pays 5 % on everything. -/
theorem sgps_sem_plafond (g : Rate) (base : Cents) (teto outros : Int) (hg : 5000 ≤ g) (hb : 0 ≤ base)
    (ht : g * base - 5000 * base ≤ teto - outros) :
    impostoSGPS g base none teto outros = 100 * (5000 * base) := by
  have h1 : 5000 * base ≤ g * base := Int.mul_le_mul_of_nonneg_right hg hb
  unfold impostoSGPS impostoZFM coletaZFM
  simp only [Option.getD_none, Int.min_self, Int.sub_self, Int.mul_zero]
  simp only [Cents, Rate] at *
  generalize g * base = C at *
  simp; omega

/-- A shareholder or member of a company under the regime. -/
structure Socio where
  residentePT : Bool
  /-- Resident or domiciled in a listed, clearly more favourable tax regime. -/
  regimePrivilegiado : Bool
  /-- The company is one of those of n.º 1 a) or b) (industrial or transport). -/
  sociedadeIndustrialOuTransporte : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 10 and n.º 11 b) (vigor 2026-01-01). Who enjoys the IRS or IRC exemption, for income up to 31 December 2033: not members in privileged regimes, and residents in Portugal only when the company is industrial or a carrier. -/
def socioIsento (s : Socio) (data : Date) : Bool :=
  decide (data ≤ (⟨2033, 12, 31⟩ : Date)) && !s.regimePrivilegiado &&
    (!s.residentePT || s.sociedadeIndustrialOuTransporte)

/-- Net result of a period plus the net value of the changes in equity not reflected in it, as determined for IRC, split by n.º 10 a). -/
structure ResultadoPeriodo where
  total : Cents
  /-- Part that benefits from the reduced rate. -/
  aTaxaReduzida : Cents
  /-- Part outside the reduced rate derived from income obtained outside Portugal, except operations with entities in listed privileged regimes. -/
  estrangeiroNaoPrivilegiado : Cents
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 10 a) and b) (vigor 2026-01-01). Exempt income of an eligible member, multiplied by `r.total` (the proportion is a fraction with that denominator): profits (including redemption of shares without capital reduction) in the proportion of the two parts of the result; interest and other remuneration of member loans, advances or undrawn profits in full. -/
def isentoSocioVezesTotal (r : ResultadoPeriodo) (lucros jurosDeSuprimentos : Cents) : Int :=
  lucros * (r.aTaxaReduzida + r.estrangeiroNaoPrivilegiado) + jurosDeSuprimentos * r.total

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 11 a) (vigor 2026-01-01). Exempt part (10⁻⁵ cent) of a distribution `d` of reserves: layers (amount, exempt proportion of the period of origin), oldest first, are used up in that order. -/
def isentoReservas : List (Cents × Rate) → Cents → Int
  | [], _ => 0
  | (montante, proporcao) :: resto, d =>
    proporcao * min montante d + isentoReservas resto (d - min montante d)

/-- The order matters: distributing €100 out of €100 of 2015 reserves (40 % exempt) and €100 of 2016
reserves (90 % exempt) frees €40, not €90. -/
theorem reservas_mais_antigas_primeiro :
    isentoReservas [(10000, 40000), (10000, 90000)] 10000 = 40000 * 10000 := by decide

/-- Taxes of n.º 12. -/
inductive OutroTributo
  | impostoDoSelo | imi | imt | derramaRegional | derramaMunicipal | taxa
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 12 (vigor 2026-01-01). Amount payable (10⁻⁵ cent) of one of those taxes, for one act or period, when the benefit otherwise due is `beneficio` cents on a normal amount `devido`: the benefit is limited to 80 % of that tax, separately for each tax and each act or period. -/
def outroTributoDevido (_t : OutroTributo) (devido beneficio : Cents) : Int :=
  100000 * devido - min (100000 * beneficio) (80000 * devido)

/-- Source: DL 215/1989 [anexo] art. 36-A n.º 14 (vigor 2026-01-01). Special payment on account and autonomous taxation, multiplied by the general rate `g`: due only in the proportion (applicable rate)/(general rate), except the autonomous taxation of n.os 1 and 8 of artigo 88.º CIRC, due in full. -/
def pagamentoProporcionalVezesG (g aplicavel : Rate) (excecaoArtigo88n1ou8 : Bool) (normal : Cents) : Int :=
  if excecaoArtigo88n1ou8 then g * normal else aplicavel * normal

/-! ## Artigo 42.º: dividends from Portuguese-speaking African countries and East Timor (repealed) -/

structure LucrosPALOP where
  /-- Subsidiary resident in a Portuguese-speaking African country or in East Timor. -/
  afiliadaPALOPouTimor : Bool
  beneficiariaResidente : Bool
  beneficiariaSujeitaNaoIsentaIRC : Bool
  afiliadaSujeitaNaoIsentaImpostoAnalogo : Bool
  participacaoDireta : Bool
  /-- Share of the capital, milli-percent. -/
  participacao : Rate
  /-- The holding was kept for at least two years. -/
  detidaDoisAnos : Bool
  /-- Rate at which the subsidiary's profits were taxed. -/
  taxaTributacao : Rate
  /-- Profits from activities generating passive income (royalties, securities gains, foreign property,
  off-market insurance or banking). -/
  rendimentosPassivos : Bool
  /-- The taxpayer holds evidence of the conditions (n.º 2). -/
  provaDisponivel : Bool
  deriving Repr

/-- Source: DL 215/1989 [anexo] art. 42 n.º 1 a) to c) and n.º 2 (vigor 1900-01-01). When the CIRC deduction for distributed profits extends to these subsidiaries: both entities taxed and not exempt, direct holding of at least 25 % for not less than two years, profits taxed at 10 % or more and not from passive income, and evidence at hand. -/
def deducaoLucrosPALOP (l : LucrosPALOP) : Bool :=
  l.afiliadaPALOPouTimor && l.beneficiariaResidente && l.beneficiariaSujeitaNaoIsentaIRC &&
  l.afiliadaSujeitaNaoIsentaImpostoAnalogo && l.participacaoDireta && decide (25000 ≤ l.participacao) &&
  l.detidaDoisAnos && decide (10000 ≤ l.taxaTributacao) && !l.rendimentosPassivos && l.provaDisponivel

/-! ## Artigo 44.º: exemptions from municipal property tax (IMI) -/

/-- The alíneas of n.º 1. -/
inductive Alinea44
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q
  deriving DecidableEq, Repr

def Alinea44.todas : List Alinea44 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q]

/-- A property and its holder, by alínea. `direto`: the property, or part of it, is directly intended for
the pursuit of the entity's purposes. -/
inductive Caso44
  | estadoEstrangeiro (representacaoDiplomaticaOuConsular reciprocidade : Bool)
  | segurancaSocial (direto : Bool)
  | religiosa (personalidadeReconhecida exclusivoCultoOuFimNaoEconomicoConexo : Bool)
  | associacaoSindicalOuProfissional (direto : Bool)
  | utilidadePublica (direto : Bool)
  /-- IPSS and equivalents. `misericordia`: any property it owns is covered. -/
  | ipss (misericordia proprietaria direto : Bool)
  /-- `financeiraOuIntragrupo`: financial intermediation, insurance, their auxiliaries, or intragroup
  services (n.º 12). -/
  | zonaFranca (direto financeiraOuIntragrupo : Bool)
  | ensinoParticular (integradoNoSistemaEducativo direto : Bool)
  | desportivaOuJuvenil (legalmenteConstituida direto : Bool)
  /-- Property lent free of charge; `cessionariaAbrangida`: public entity exempt under artigo 11.º CIMI or
  an entity of alíneas a) to i). -/
  | cedidoGratuitamente (cessionariaAbrangida direto : Bool)
  | capitaisPublicos (exclusivamente cedidoAEntidadePublica atividadeInteressePublico : Bool)
  | coletividade (utilidadePublica sede deliberacaoAssembleiaMunicipal : Bool)
  /-- `emConjuntoOuSitio`: the building is covered only as part of a set or site classified as a national
  monument (n.º 13). -/
  | classificado (monumentoNacional individualInteressePublicoOuMunicipal emConjuntoOuSitio : Bool)
  | redePublicaEscolas (diretaOuIndiretamente : Bool)
  | aguaSaneamentoResiduos (exclusivamenteAfeto : Bool)
  | lojaComHistoria (reconhecidaPeloMunicipio noInventarioNacional : Bool)
  deriving DecidableEq, Repr

def Caso44.alinea : Caso44 → Alinea44
  | .estadoEstrangeiro .. => .a | .segurancaSocial .. => .b | .religiosa .. => .c
  | .associacaoSindicalOuProfissional .. => .d | .utilidadePublica .. => .e | .ipss .. => .f
  | .zonaFranca .. => .g | .ensinoParticular .. => .h | .desportivaOuJuvenil .. => .i
  | .cedidoGratuitamente .. => .j | .capitaisPublicos .. => .l | .coletividade .. => .m
  | .classificado .. => .n | .redePublicaEscolas .. => .o | .aguaSaneamentoResiduos .. => .p
  | .lojaComHistoria .. => .q

/-- Source: DL 215/1989 [anexo] art. 44 n.º 1 a) to q), n.º 12 and n.º 13 (vigor 2023-01-01). Substantive conditions of each exemption, with the exclusion of financial and intragroup entities from g) and of buildings that are merely part of a classified set or site from n). -/
def Caso44.isento : Caso44 → Bool
  | .estadoEstrangeiro rep rec => rep && rec
  | .segurancaSocial d => d
  | .religiosa pj ex => pj && ex
  | .associacaoSindicalOuProfissional d => d
  | .utilidadePublica d => d
  | .ipss mis prop d => d || (mis && prop)
  | .zonaFranca d fin => d && !fin
  | .ensinoParticular int d => int && d
  | .desportivaOuJuvenil leg d => leg && d
  | .cedidoGratuitamente c d => c && d
  | .capitaisPublicos ex ced act => ex && ced && act
  | .coletividade up sede del => up && sede && del
  | .classificado mn ind conj => (mn || ind) && !conj
  | .redePublicaEscolas d => d
  | .aguaSaneamentoResiduos ex => ex
  | .lojaComHistoria r inv => r && inv

/-- The event whose year is the first exempt year. -/
inductive Marco44
  | destinoAosFins
  | aquisicaoDaPropriedade
  | cedencia
  | classificacaoOuReconhecimento
  | reconhecimentoEInventario
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 44 n.º 2 a) to e) (vigor 2023-01-01). Event whose year, included, is the first year of exemption. `none` for alínea o), which n.º 2 does not mention (the general rule of EBF artigo 12.º applies). -/
def marcoInicial : Alinea44 → Option Marco44
  | .a | .b | .c | .d | .g | .h | .i | .m | .p => some .destinoAosFins
  | .e | .f => some .aquisicaoDaPropriedade
  | .j | .l => some .cedencia
  | .n => some .classificacaoOuReconhecimento
  | .q => some .reconhecimentoEInventario
  | .o => none

/-- How an exemption is recognised. -/
inductive Via44
  /-- n.º 3: order of the Minister of Finance, at the request of the entity; no deadline is set. -/
  | despachoMinistro
  /-- n.º 4: ex officio. -/
  | oficiosa
  /-- n.os 5 a) and 6: automatic. -/
  | automatica
  /-- n.º 5 b): recognition by the municipality. -/
  | municipio
  /-- n.º 7: request to the head of the tax administration, within 60 days. -/
  | requerimentoDiretorGeral
  /-- n.º 8: request to the head of the local tax office, within 60 days. -/
  | requerimentoChefeFinancas
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 44 n.os 3 to 8 (vigor 2023-01-01). Route of recognition by alínea. For n), `interesseMunicipal` separates buildings of municipal interest (recognised by the municipality) from national monuments and buildings of public interest (automatic). -/
def viaReconhecimento (interesseMunicipal : Bool) : Alinea44 → Via44
  | .a => .despachoMinistro
  | .e | .f => .oficiosa
  | .n => if interesseMunicipal then .municipio else .automatica
  | .q => .automatica
  | .g => .requerimentoDiretorGeral
  | .b | .c | .d | .h | .i | .j | .l | .m | .o | .p => .requerimentoChefeFinancas

/-- Source: DL 215/1989 [anexo] art. 44 n.º 4 (vigor 2023-01-01). Conditions of ex officio recognition of e) and f): registration in the matriz in the entity's name, property directly intended for its purposes, and proof of its legal nature. -/
def reconhecimentoOficioso (inscritoEmNomeDaEntidade destinoDireto provaNaturezaJuridica : Bool) : Bool :=
  inscritoEmNomeDaEntidade && destinoDireto && provaNaturezaJuridica

/-- First year of a benefit that depends on a request: `anoNormal` if filed within `prazo` days of
`gatilho` (the last day passed to an open day), otherwise the year after the year of filing. -/
def primeiroAnoComPedido (prazo anoNormal : Nat) (gatilho pedido : Date) : Nat :=
  if pedido ≤ fimEmDiaAberto (gatilho.addDays prazo) then anoNormal else pedido.y + 1

/-- Source: DL 215/1989 [anexo] art. 44 n.os 2, 7, 8 and 9 (vigor 2023-01-01). First exempt year. `anoMarco`: year of the event of n.º 2 (for o), EBF artigo 12.º). For requests under n.os 7 and 8, filed within 60 days of `gatilho` (the determining fact or, in n.º 8 where applicable, the entry into force of the exemption), that year; filed later, the year after filing; never filed, `none`. The other routes have no filing deadline. -/
def primeiroAnoIsento (interesseMunicipal : Bool) (al : Alinea44) (anoMarco : Nat) (gatilho : Date)
    (pedido : Option Date) : Option Nat :=
  match viaReconhecimento interesseMunicipal al with
  | .requerimentoDiretorGeral | .requerimentoChefeFinancas =>
    pedido.map (primeiroAnoComPedido 60 anoMarco gatilho)
  | .despachoMinistro => pedido.map fun _ => anoMarco
  | .oficiosa | .automatica | .municipio => some anoMarco

/-- One day late can cost two years of exemption: for a fact of 15 November 2025 the last day is 14
January 2026 and the exemption starts in 2025; a request on 15 January 2026 starts it in 2027. -/
theorem um_dia_dois_anos :
    primeiroAnoIsento false .h 2025 ⟨2025, 11, 15⟩ (some ⟨2026, 1, 14⟩) = some 2025 ∧
    primeiroAnoIsento false .h 2025 ⟨2025, 11, 15⟩ (some ⟨2026, 1, 15⟩) = some 2027 := by
  decide +kernel

/-- A late request always loses at least the year of the fact. -/
theorem atraso_perde_o_ano (prazo : Nat) (gatilho pedido : Date) (h : gatilho.y ≤ pedido.y)
    (tarde : ¬ pedido ≤ fimEmDiaAberto (gatilho.addDays prazo)) :
    gatilho.y + 1 ≤ primeiroAnoComPedido prazo gatilho.y gatilho pedido := by
  unfold primeiroAnoComPedido; rw [if_neg tarde]; omega

/-- Events (n.º 10 b) and c)) that end the exemptions of n) and q): declassification (n) or loss of municipal recognition or of the place in the national inventory; or the building being considered vacant or in ruins under artigos 112.º n.º 3 and 112.º-B CIMI. -/
structure FimPatrimonio where
  desclassificado : Bool
  deixouDeEstarReconhecido : Bool
  foraDoInventario : Bool
  devolutoOuRuina : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 44 n.º 10 b) and c) (vigor 2023-01-01). Whether the exemption of n) or q) ends. For q) the text requires recognition "e" inventory; losing either ends it, as both are conditions of n.º 1 q). Other alíneas: `false` (see `primeiroAnoTributado`). -/
def cessaPatrimonio : Alinea44 → FimPatrimonio → Bool
  | .n, f => f.desclassificado || f.deixouDeEstarReconhecido || f.devolutoOuRuina
  | .q, f => f.deixouDeEstarReconhecido || f.foraDoInventario || f.devolutoOuRuina
  | _, _ => false

/-- Source: DL 215/1989 [anexo] art. 44 n.º 10 (vigor 2023-01-01). First taxed year when the cause of cessation occurs in year `y`. In b) to m), o) and p) the exemption ends as soon as the conditions fail and IMI is due from the following year (artigo 9.º n.º 1 b) CIMI; the holder must declare it under artigo 13.º n.º 1 g) CIMI); in n) and q) it ends "no ano, inclusive". `none` for a), which n.º 10 does not mention. -/
def primeiroAnoTributado (y : Nat) : Alinea44 → Option Nat
  | .a => none
  | .n | .q => some y
  | _ => some (y + 1)

/-- Source: DL 215/1989 [anexo] art. 44 n.os 5 and 6 (vigor 2023-01-01). The exemptions of n) and q) survive a transfer of the building; the others depend on the new holder meeting the conditions. -/
def subsisteNaTransmissao (al : Alinea44) (novoTitularCumpre : Bool) : Bool :=
  match al with
  | .n | .q => true
  | _ => novoTitularCumpre

/-- N.º 2 omits exactly alínea o) and n.º 10 exactly alínea a). -/
theorem alineas_sem_regra :
    Alinea44.todas.filter (fun x => (marcoInicial x).isNone) = [.o] ∧
    Alinea44.todas.filter (fun x => (primeiroAnoTributado 2026 x).isNone) = [.a] := by decide

/-! ## Artigo 44.º-B: IMI rate reductions with an environmental purpose -/

/-- Facts for n.º 2. Energy classes are positions on the scale of the certification system, which the act
does not reproduce: a higher number is a better class and `posicaoA` is class A. -/
structure Eficiencia where
  classe : Option Nat
  posicaoA : Nat
  /-- Class previously certified, before construction, reconstruction, alteration, extension or
  conservation works; `none` if there were no such works or no earlier certificate. -/
  classeAntesDasObras : Option Nat
  /-- Uses treated waste water or rainwater, as defined by ministerial order. -/
  aproveitaAguas : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 44-B n.º 2 a) to c) (vigor 2017-01-01). Energy efficiency: class A or better; or a class at least two steps better than the one certified before the works; or use of treated waste water or rainwater. -/
def Eficiencia.verificada (e : Eficiencia) : Bool :=
  (match e.classe with
   | some c => decide (e.posicaoA ≤ c) ||
      (match e.classeAntesDasObras with
       | some a => decide (a + 2 ≤ c)
       | none => false)
   | none => false) || e.aproveitaAguas

inductive Predio44B
  | urbano (e : Eficiencia)
  /-- `areaClassificada`: rural property within a classified area; `servicosEcossistema`: provides ecosystem services that the market cannot appropriate, recognised as such by the ICNF. -/
  | rustico (areaClassificada servicosEcossistemaReconhecidos : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 44-B n.os 1 and 3 (vigor 2017-01-01). Highest reduction of the IMI rate the municipality may set: 25 % for energy-efficient urban property, 50 % for rural property in classified areas with recognised ecosystem services. -/
def reducaoMaxima : Predio44B → Rate
  | .urbano e => if e.verificada then 25000 else 0
  | .rustico area serv => if area && serv then 50000 else 0

/-- Source: DL 215/1989 [anexo] art. 44-B n.os 1, 3, 4, 5, 6 and 7 (vigor 2017-01-01). IMI rate, multiplied by 100000, for year `ano`: the municipal assembly's reduction `fixada` (`none`: no resolution), within the maximum, for five years. The first year is that of the determining fact if recognition is requested within 60 days, otherwise the year after the request. -/
def taxaImiReduzida (taxa : Rate) (pr : Predio44B) (fixada : Option Rate) (facto : Date)
    (pedido : Option Date) (ano : Nat) : Int :=
  match fixada, pedido with
  | some r, some p =>
    let ini := primeiroAnoComPedido 60 facto.y facto p
    if ini ≤ ano ∧ ano < ini + 5 then taxa * (100000 - min r (reducaoMaxima pr)) else taxa * 100000
  | _, _ => taxa * 100000

/-- The route of n.º 2 b) does not need a good class: any two-step improvement qualifies, however low the
resulting class, while one step does only if it reaches A. -/
theorem melhoria_basta (a c posA : Nat) (h : c < posA) :
    Eficiencia.verificada ⟨some c, posA, some a, false⟩ = true ↔ a + 2 ≤ c := by
  simp [Eficiencia.verificada]; omega

/-! ## Artigo 45.º-B: first purchase of controlled-cost housing -/

structure Aquisicao45B where
  primeiraAquisicao : Bool
  /-- Urban property or unit intended only for the buyer's own permanent home. -/
  exclusivoHabitacaoPropriaPermanente : Bool
  custosControlados : Bool
  /-- Owns, or owned at any time in the previous three years, an urban dwelling or a partial right over one. -/
  titularNosTresAnosAnteriores : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 45-B n.os 1 and 3 (vigor 2026-05-25). Access to the benefits: first purchase of a controlled-cost home intended only for own and permanent housing, by a buyer who does not own, and in the previous three years did not own, an urban dwelling or a partial right over one. -/
def Aquisicao45B.elegivel (a : Aquisicao45B) : Bool :=
  a.primeiraAquisicao && a.exclusivoHabitacaoPropriaPermanente && a.custosControlados &&
    !a.titularNosTresAnosAnteriores

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 1 a), b) and n.º 7 (vigor 2026-05-25). IMT (10⁻⁶ cent) on the purchase for own and permanent housing of the whole property of value `v`: exempt up to the first bracket of table b) of artigo 17.º n.º 1 CIMT, the rates of that table above it; only if the municipal assembly so resolved on the proposal of the câmara. Otherwise table a). The flat rates of artigo 17.º n.os 4 and 10 CIMT are not considered. -/
def imt45B (a : Aquisicao45B) (deliberacaoMunicipal : Bool) (v : Cents) : Int :=
  if a.elegivel && deliberacaoMunicipal then
    if v ≤ Law.IMT.l4 then 0 else Law.IMT.taxJ v
  else Law.IMT.taxB Law.IMT.tableA v

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 2 (vigor 2026-05-25). Stamp duty of verba 1.1 (0.8 %, 10⁻⁵ cent): deduction from the coleta, up to its amount, limited to the same 0.8 % of the upper limit of the first bracket of table b). N.º 7 makes only the benefits of n.º 1 depend on the municipality, so this one does not. -/
def selo45B (a : Aquisicao45B) (v : Cents) : Int :=
  800 * v - (if a.elegivel then min (800 * v) (800 * Law.IMT.l4) else 0)

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 4 (vigor 2026-05-25). Limit of the stamp duty deduction (10⁻⁵ cent times `den`) for a share or right `num/den`, or, in exchanges of property, for the difference of values `num` over the value `den`: reduced in the same proportion. -/
def limiteSelo45B (num den : Int) : Int := 800 * Law.IMT.l4 * min num den

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 5 (vigor 2026-05-25). Twice the IMT (10⁻⁶ cent) of one spouse on a property worth `v` that becomes common property: conditions and tax are assessed for each spouse separately on equal halves, each filing a declaration; the rate is that of the whole value. -/
def imtConjugeVezes2 (a : Aquisicao45B) (deliberacaoMunicipal : Bool) (v : Cents) : Int :=
  imt45B a deliberacaoMunicipal v

/-- Twice the IMT of the couple on a home worth `v`. -/
def imtCasalVezes2 (a b : Aquisicao45B) (deliberacaoMunicipal : Bool) (v : Cents) : Int :=
  imtConjugeVezes2 a deliberacaoMunicipal v + imtConjugeVezes2 b deliberacaoMunicipal v

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 4 and n.º 5 (vigor 2026-05-25). Twice the stamp duty (10⁻⁵ cent) of one spouse on a property worth `v` that becomes common property: duty on one half of the value, less the deduction, whose limit is also halved (`limiteSelo45B 1 2`). Eligibility is assessed for that spouse alone. -/
def seloConjugeVezes2 (a : Aquisicao45B) (v : Cents) : Int :=
  800 * v - (if a.elegivel then min (800 * v) (limiteSelo45B 1 2) else 0)

/-- Two eligible spouses together pay the stamp duty that a single eligible buyer would pay. -/
theorem selo_casal_igual (a b : Aquisicao45B) (v : Cents) (ha : a.elegivel = true) (hb : b.elegivel = true) :
    seloConjugeVezes2 a v + seloConjugeVezes2 b v = 2 * selo45B a v := by
  have h : min (1 : Int) 2 = 1 := by decide
  simp only [seloConjugeVezes2, selo45B, limiteSelo45B, ha, hb, h, if_true]; lin

/-- Alíneas a) and b) together are exactly table b), the one for young first-time buyers, and never worse
than the ordinary table a). -/
theorem imt45B_tabela_b (a : Aquisicao45B) (v : Cents) (h : a.elegivel = true) :
    imt45B a true v = Law.IMT.taxJ v := by
  simp only [imt45B, h, Bool.and_self, if_true]
  split
  · rename_i hv; simp [Law.IMT.taxJ, hv]
  · rfl

theorem imt45B_nunca_pior (a : Aquisicao45B) (m : Bool) (v : Cents) (h0 : 0 ≤ v) :
    imt45B a m v ≤ Law.IMT.taxB Law.IMT.tableA v := by
  by_cases h : a.elegivel = true
  · cases m
    · simp [imt45B]
    · rw [imt45B_tabela_b a v h]; exact Law.IMT.b_le_a v h0
  · simp [imt45B, h]

/-- If one spouse owned a home in the last three years, the couple loses half of the benefit, not all:
at €330,539 the eligible spouse pays nothing and the other half of table a). -/
theorem casal_metade (a b : Aquisicao45B) (v : Cents) (ha : a.elegivel = true) (hb : b.elegivel = false)
    (hv : v ≤ Law.IMT.l4) :
    imtCasalVezes2 a b true v = Law.IMT.taxB Law.IMT.tableA v := by
  simp [imtCasalVezes2, imtConjugeVezes2, imt45B, ha, hb, hv]

/-- The stamp duty deduction saves at most 0.8 % of €330,539, that is €2,644.312. -/
theorem selo45B_poupanca (a : Aquisicao45B) (v : Cents) (h0 : 0 ≤ v) :
    800 * v - selo45B a v ≤ 264431200 * 100 ∧ 0 ≤ selo45B a v := by
  unfold selo45B Law.IMT.l4; split <;> lin

/-- Events after the purchase that artigo 11.º n.º 8 CIMT treats as ending the benefit. -/
structure Vicissitudes where
  /-- Different use given within six years of the purchase. -/
  destinoDiferenteEm6Anos : Bool
  /-- Exceptions of a) i) to iii): sale; change in the household, or of workplace to more than 100 km away, with the property still intended only for housing. -/
  excecaoVendaAgregadoOuTrabalho : Bool
  /-- Not used as own and permanent home within six months of the purchase. -/
  naoAfetoEm6Meses : Bool
  /-- c): the buyer is considered a dependant at any time in the six years. -/
  consideradoDependente : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 45-B n.º 6 (vigor 2026-05-25). Lapse of the benefits when one of the situations of artigo 11.º n.º 8 CIMT occurs. `alineaCAplicavel`: whether c), written for the young buyers' cases, also reaches this article. -/
def caduca45B (alineaCAplicavel : Bool) (x : Vicissitudes) : Bool :=
  (x.destinoDiferenteEm6Anos && !x.excecaoVendaAgregadoOuTrabalho) || x.naoAfetoEm6Meses ||
    (alineaCAplicavel && x.consideradoDependente)

/-! ## Artigo 45.º-C: rents at moderate prices -/

structure Renda45C where
  /-- Contract intended only for renting for housing. -/
  exclusivoHabitacao : Bool
  /-- Monthly rent. -/
  rendaMensal : Cents
  /-- Date on which the income is earned. -/
  auferidoEm : Date
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 45-C n.os 1 and 2 (vigor 2026-05-25). Income covered: housing contracts with monthly rent not above `limite` (n.os 2 and 3 of artigo 2.º of DL 97/2026: 2.5 times the 2026 minimum monthly wage, updatable by ministerial order), earned up to 31 December 2029. -/
def Renda45C.abrangida (r : Renda45C) (limite : Cents) : Bool :=
  r.exclusivoHabitacao && decide (r.rendaMensal ≤ limite) && decide (r.auferidoEm ≤ (⟨2029, 12, 31⟩ : Date))

/-- Source: DL 215/1989 [anexo] art. 45-C n.º 1 (vigor 2026-05-25). Autonomous IRS rate on rental income: 10 %, unless a more favourable rate applies. `ordinaria`: rate under artigo 72.º CIRS, with its reductions for contract length. -/
def taxaRenda45C (r : Renda45C) (limite : Cents) (ordinaria : Rate) : Rate :=
  if r.abrangida limite then min 10000 ordinaria else ordinaria

/-- The holder of the rental income for n.º 2. -/
inductive Titular45C
  | irc
  /-- IRS category B; `contabilidadeOrganizada`: organised accounts. -/
  | irsCategoriaB (contabilidadeOrganizada : Bool)
  | irsCategoriaF
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 45-C n.º 2 (vigor 2026-05-25). Percentage of the covered rent that is taxed for IRC taxpayers and IRS category B taxpayers with organised accounts: 50 %; otherwise 100 %. -/
def percentagemConsiderada (t : Titular45C) (r : Renda45C) (limite : Cents) : Rate :=
  match t with
  | .irc | .irsCategoriaB true => if r.abrangida limite then 50000 else 100000
  | _ => 100000

/-- The limit is a cliff. With the ordinary rate of 25 %, a rent just above the limit leaves the landlord
less, after tax, than the limit itself, up to exactly 1.2 times the limit (expenses ignored). -/
theorem degrau_renda (d : Date) (hd : d ≤ ⟨2029, 12, 31⟩) (limite renda : Cents) (h : limite < renda) :
    (100000 - taxaRenda45C ⟨true, renda, d⟩ limite 25000) * renda <
      (100000 - taxaRenda45C ⟨true, limite, d⟩ limite 25000) * limite ↔ 5 * renda < 6 * limite := by
  have h1 : Renda45C.abrangida ⟨true, renda, d⟩ limite = false := by
    simp [Renda45C.abrangida]; intro h'; simp only [Cents] at *; omega
  have h2 : Renda45C.abrangida ⟨true, limite, d⟩ limite = true := by
    simp [Renda45C.abrangida, hd]
  have h3 : min (10000 : Rate) 25000 = 10000 := by decide
  simp only [taxaRenda45C, h1, h2, h3, Bool.false_eq_true, if_false, if_true]
  simp only [Cents, Rate] at *
  omega

/-! ## Artigos 47.º and 50.º: IMI exemptions for a fixed number of years (repealed from 2019) -/

/-- Exempt years `[primeiro, fim)`. -/
structure Janela where
  primeiro : Nat
  fim : Nat
  deriving DecidableEq, Repr

def Janela.anos (j : Janela) : Nat := j.fim - j.primeiro

/-- Exemption of `duracao` years that would start in `anoInicio`. A late request moves the start to the
year after filing but keeps the year in which the exemption would have ended. -/
def janelaIsencao (duracao prazo anoInicio : Nat) (gatilho pedido : Date) : Janela :=
  ⟨primeiroAnoComPedido prazo anoInicio gatilho pedido, anoInicio + duracao⟩

/-- A building and the event from which artigo 47.º counts. -/
inductive Predio47
  /-- n.º 1: tourist utility granted definitively, in `ano`. -/
  | utilidadeTuristica (ano : Nat)
  /-- n.º 2: granted beforehand, in `ano`; `prazoCumprido`: the deadline for opening or reopening to the
  public, or for finishing the works, was met. -/
  | tituloPrevio (ano : Nat) (prazoCumprido : Bool)
  /-- n.º 3: urban property used for turismo de habitação, works finished in `ano`. -/
  | turismoDeHabitacao (ano : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 47 n.os 1 to 5 (vigor 1900-01-01). Seven years of IMI exemption: from the year of the grant of tourist utility (n.os 1 and 2, the latter only if the opening or works deadline was met) or of the end of the works (n.º 3); requested within 60 days of `publicacao`, the publication of the order granting tourist utility. Later requests start the year after filing and end when a timely one would have ended. -/
def isencao47 (pr : Predio47) (publicacao pedido : Date) : Option Janela :=
  match pr with
  | .utilidadeTuristica a => some (janelaIsencao 7 60 a publicacao pedido)
  | .tituloPrevio a ok => if ok then some (janelaIsencao 7 60 a publicacao pedido) else none
  | .turismoDeHabitacao a => some (janelaIsencao 7 60 a publicacao pedido)

/-- Source: DL 215/1989 [anexo] art. 50 n.os 1 to 3 (vigor 1900-01-01). Twenty-five years of IMI exemption for urban property used only for public underground car parks declared of municipal utility by the municipal assembly, from the year the works are completed; requested, with the declaration, within 90 days of completion. Later requests start the year after filing and end when a timely one would have ended. -/
def isencao50 (exclusivoEstacionamentoSubterraneoPublico utilidadeMunicipal : Bool) (conclusao pedido : Date) :
    Option Janela :=
  if exclusivoEstacionamentoSubterraneoPublico && utilidadeMunicipal then
    some (janelaIsencao 25 90 conclusao.y conclusao pedido)
  else none

/-- Under these articles delay shortens the exemption: a late request leaves nothing exactly when it is
filed in the last exempt year or after. -/
theorem atraso_esgota (duracao prazo a : Nat) (g p : Date)
    (tarde : ¬ p ≤ fimEmDiaAberto (g.addDays prazo)) :
    (janelaIsencao duracao prazo a g p).anos = 0 ↔ a + duracao ≤ p.y + 1 := by
  unfold janelaIsencao Janela.anos primeiroAnoComPedido
  rw [if_neg tarde]; simp only; omega

/-- Under 44-B n.os 6 and 7, with no such cut-off, the late applicant still gets the fifth year counted
from the postponed start. Fact on 1 March 2017, request on 10 January 2020: reduced until 2025. -/
theorem atraso_nao_encurta_44B :
    (List.range 12).map (fun k => taxaImiReduzida 300 (.rustico true true) (some 50000) ⟨2017, 3, 1⟩
      (some ⟨2020, 1, 10⟩) (2017 + k)) =
    [30000000, 30000000, 30000000, 30000000, 15000000, 15000000, 15000000, 15000000, 15000000,
      30000000, 30000000, 30000000] := by decide

/-! ## Artigo 51.º: shipping companies -/

/-- Source: DL 215/1989 [anexo] art. 51 a) (vigor 2008-07-01). Taxable profit (10⁻⁵ cent) of a national merchant shipping company: only 30 % of the profits arising exclusively from sea transport; other profits in full. -/
def lucroArmador (transporteMaritimo outros : Cents) : Int := 30000 * transporteMaritimo + 100000 * outros

/-- Source: DL 215/1989 [anexo] art. 51 b) (vigor 2008-07-01). Stamp duty exemption: external financing contracted by a national merchant shipping company to buy ships, containers or other ship equipment, also when arranged through national financial institutions (so `_viaInstituicaoNacional` is irrelevant). -/
def seloIsentoArmador (empresaArmadora financiamentoExterno paraNaviosOuEquipamento
    _viaInstituicaoNacional : Bool) : Bool :=
  empresaArmadora && financiamentoExterno && paraNaviosOuEquipamento

/-! ## Artigo 54.º: sports, cultural and recreational associations -/

/-- Source: DL 215/1989 [anexo] art. 54 n.º 1 (vigor 2012-01-01). Income still taxed under IRC: none if the association is covered by artigo 11.º CIRC and its total gross income subject to tax and not exempt under the Code does not exceed €7,500; otherwise all of it. -/
def rendimentoTributado54 (abrangidaArtigo11 : Bool) (brutoSujeitoNaoIsento : Cents) : Cents :=
  if abrangidaArtigo11 && decide (brutoSujeitoNaoIsento ≤ 750000) then 0 else brutoSujeitoNaoIsento

/-- Source: DL 215/1989 [anexo] art. 54 n.º 2 (vigor 2012-01-01). Twice the amounts a sports club may deduct from its taxable income in the year of the investment and the two following years, for `inv` invested in new infrastructure and not coming from subsidies, with taxable income `m0`, `m1`, `m2` ≥ 0: each year up to 50 % of it, the excess carried to the end of the second following year. -/
def deducoes54Vezes2 (inv m0 m1 m2 : Cents) : Int × Int × Int :=
  let d0 := min (2 * inv) m0
  let d1 := min (2 * inv - d0) m1
  let d2 := min (2 * inv - d0 - d1) m2
  (d0, d1, d2)

/-- The whole investment is recovered exactly when it does not exceed half of the taxable income of the
three years together; the rest is lost. -/
theorem investimento54_recuperado (inv m0 m1 m2 : Cents) (h1 : 0 ≤ m1) (h2 : 0 ≤ m2) :
    let d := deducoes54Vezes2 inv m0 m1 m2
    d.1 + d.2.1 + d.2.2 = min (2 * inv) (m0 + m1 + m2) := by
  simp only [deducoes54Vezes2]; lin

/-! ## Artigo 58.º: copyright income -/

/-- Kind of work from which the income comes. -/
inductive Obra
  /-- Literary, artistic or scientific property, sale of unique works of art, works of pedagogical or
  scientific dissemination. -/
  | abrangida
  | escritaSemCaraterLiterarioArtisticoOuCientifico
  | arquitetura
  | publicitaria
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 58 n.os 1 to 3 (vigor 2015-01-01). Twice the amount left out of IRS aggregation, for income `r` ≥ 0 net of other benefits: 50 %, at most €10,000, when earned by the original holder of copyright or related rights resident in Portugal; nothing for non-literary writing, architecture or advertising. -/
def excluido58Vezes2 (o : Obra) (titularOriginario residente : Bool) (r : Cents) : Int :=
  if o = .abrangida && titularOriginario && residente then min r 2000000 else 0

/-- Source: DL 215/1989 [anexo] art. 58 n.os 1 to 3 (vigor 2015-01-01). Twice the income considered in the aggregation. -/
def englobado58Vezes2 (o : Obra) (titularOriginario residente : Bool) (r : Cents) : Int :=
  2 * r - excluido58Vezes2 o titularOriginario residente r

/-- "Apenas por 50 %" holds up to €20,000 of income; above that the considered part is income minus
€10,000. -/
theorem englobado58_metade_iff (r : Cents) :
    englobado58Vezes2 .abrangida true true r = r ↔ r ≤ 2000000 := by
  simp [englobado58Vezes2, excluido58Vezes2]; lin

/-! ## Artigo 59.º: baldios -/

/-- Origin of income of a baldio. -/
inductive OrigemBaldio
  /-- From the land, including assignment of exploitation or lease. -/
  | terrenos
  /-- Transfer of goods or supply of services common to the compartes. -/
  | bensOuServicosComuns
  /-- Capital income as defined for IRS (n.º 2). -/
  | capitais
  /-- Gains from the onerous transfer of parts of the baldio (n.º 2). -/
  | alienacaoDePartes
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Last day to apply income obtained
in year `y` (calendar tax years): end of the fourth year after it, the end of a tax year, which does
not move. -/
def limiteAfetacao (y : Nat) : Date := ⟨y + 4, 12, 31⟩

/-- Last working day at or before day `d` of a month (0 if none). `feriado`: public holidays. -/
def ultimoUtilAte (feriado : Date → Bool) (y m : Nat) : Nat → Nat
  | 0 => 0
  | d + 1 =>
    if feriado ⟨y, m, d + 1⟩ || decide (5 ≤ weekday ⟨y, m, d + 1⟩) then ultimoUtilAte feriado y m d
    else d + 1

/-- Source: DL 215/1989 [anexo] art. 59 n.º 1, final part (vigor 1900-01-01). Last day to notify the tax authority of a justified impediment for income of year `y`: last working day of the first month after the end of the period for applying it. -/
def limiteNotificacaoImpedimento (feriado : Date → Bool) (y : Nat) : Date :=
  ⟨y + 5, 1, ultimoUtilAte feriado (y + 5) 1 31⟩

/-- Application of income of a baldio. -/
structure AfetacaoBaldio where
  /-- Forest investment or other improvements in the baldio, or improvements in the community that owns and
  manages it, according to the approved plan, local custom or decisions of the compartes' bodies. -/
  finalidadeAdmitida : Bool
  /-- Date of application, if it took place. -/
  data : Option Date
  justoImpedimento : Bool
  /-- Date of notification of the impediment, with written reasons. -/
  notificadoEm : Option Date
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 59 n.os 1 and 2 (vigor 1900-01-01). IRC exemption of income obtained in year `y` by a baldio covered by artigo 2.º n.º 1 b) CIRC: not for capital income or gains on parts of the baldio; for the rest, when applied to the admitted purposes by the end of the fourth following year, or when a justified impediment was notified in time. -/
def isentoBaldio (feriado : Date → Bool) (o : OrigemBaldio) (y : Nat) (a : AfetacaoBaldio) : Bool :=
  (o = .terrenos || o = .bensOuServicosComuns) && a.finalidadeAdmitida &&
    ((match a.data with | some d => decide (d ≤ limiteAfetacao y) | none => false) ||
     (a.justoImpedimento && match a.notificadoEm with
       | some n => decide (n ≤ limiteNotificacaoImpedimento feriado y) | none => false))

/-- For income of 2021 the notification ends on Friday 30 January 2026, as the 31st is a Saturday. -/
theorem notificacao_2021 :
    limiteNotificacaoImpedimento (fun _ => false) 2021 = ⟨2026, 1, 30⟩ := by decide

/-- Source: DL 215/1989 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Income governed by artigo 9.º CIRC instead: baldio administered, by delegation or direct use, by the parish council of the area or the competent public service, with the income reverting to that body. -/
def aplicaArtigo9CIRC (administradoPorFreguesiaOuServico reverteAFavorDela : Bool) : Bool :=
  administradoPorFreguesiaOuServico && reverteAFavorDela

/-- Source: DL 215/1989 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Withholding (10⁻⁵ cent) on baldio income distributed directly to the compartes, treated as capital income for IRS: 28 % of amounts in money and of amounts in kind that do not fall under n.º 1. -/
def retencaoCompartes (dinheiro especie : Cents) (especieEnquadravelN1 : Bool) : Int :=
  28000 * (dinheiro + if especieEnquadravelN1 then 0 else especie)

/-- Source: DL 215/1989 [anexo] art. 59 n.º 5 (vigor 1900-01-01). What the comparte still owes (negative: refund) after the withholding: nothing, as it is final, unless aggregation is chosen, when `coleta`, the IRS attributable to that income, is due less the amount withheld. -/
def saldoComparte (optaEnglobamento : Bool) (coleta retido : Int) : Int :=
  if optaEnglobamento then coleta - retido else 0

/-- Source: DL 215/1989 [anexo] art. 59 n.º 6 (vigor 1900-01-01). IMI exemption of baldio land, recognised ex officio: property registered in the name of the baldio and not exploited by a third party outside agricultural, forestry or silvopastoral activity. -/
def imiIsentoBaldio (inscritoEmNomeDoBaldio exploradoPorTerceiro atividadeAgricolaSilvicolaOuSilvopastoril : Bool) :
    Bool :=
  inscritoEmNomeDoBaldio && !(exploradoPorTerceiro && !atividadeAgricolaSilvicolaOuSilvopastoril)

/-! ## Artigos 59.º-A, 59.º-E, 59.º-I, 59.º-J: costs deducted above 100 % -/

/-- The taxpayer who bears the cost. -/
inductive SujeitoPassivo
  /-- `principalComercialIndustrialAgricola`: commercial, industrial or agricultural activity as main
  activity. -/
  | irc (contabilidadeOrganizada principalComercialIndustrialAgricola : Bool)
  /-- IRS category B: organised accounts, or otherwise the simplified regime. -/
  | irs (contabilidadeOrganizada : Bool)
  deriving DecidableEq, Repr

inductive Energia
  | eletricidade
  | gnv
  deriving DecidableEq, Repr

/-- Vehicles of 59.º-A, all booked as tangible fixed assets of the taxpayer if `ativoFixo`. -/
inductive Veiculo
  /-- Public passenger transport. -/
  | passageiros (lotacao : Nat)
  /-- Road haulage, public or for hire; gross weight in kg. -/
  | mercadorias (pesoBrutoKg : Nat)
  | taxi
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 59-A a), b) and c) (vigor 1900-01-01). Vehicles and taxpayers covered: passenger vehicles with 22 seats or more and goods vehicles of 3.5 t or more, of IRC taxpayers licensed by the IMT, I. P.; taxis of licensed IRC or IRS taxpayers with organised accounts. Always tangible fixed assets. -/
def veiculoAbrangido (s : SujeitoPassivo) (v : Veiculo) (ativoFixo licenciado : Bool) : Bool :=
  ativoFixo && licenciado &&
  match v, s with
  | .passageiros lot, .irc .. => decide (22 ≤ lot)
  | .mercadorias kg, .irc .. => decide (3500 ≤ kg)
  | .taxi, .irc co _ => co
  | .taxi, .irs co => co
  | _, _ => false

/-- Source: DL 215/1989 [anexo] art. 59-A, opening words (vigor 1900-01-01). Deductible amount (10⁻⁵ cent) of electricity or natural gas bought in Portugal to supply vehicles: 130 % for electricity and 120 % for gas if the vehicle is covered; otherwise the cost itself. -/
def gastoEnergia (s : SujeitoPassivo) (v : Veiculo) (ativoFixo licenciado adquiridaEmPT : Bool) (e : Energia)
    (custo : Cents) : Int :=
  (if veiculoAbrangido s v ativoFixo licenciado && adquiridaEmPT then
    match e with | .eletricidade => 130000 | .gnv => 120000
  else 100000) * custo

/-- The opening words admit category B of IRS in general, but the alíneas leave it only taxis. -/
theorem irs_so_taxi (co af lic : Bool) (v : Veiculo)
    (h : veiculoAbrangido (.irs co) v af lic = true) : v = .taxi ∧ co = true := by
  cases v <;> simp [veiculoAbrangido] at h ⊢; exact h.2

/-- Source: DL 215/1989 [anexo] art. 59-E (vigor 1900-01-01). Cost of the period (10⁻⁵ cent) for expenses with organic certification of holdings with organic production: 140 %, for IRC and IRS taxpayers with organised accounts. -/
def gastoCertificacaoBiologica (s : SujeitoPassivo) (producaoBiologica : Bool) (despesa : Cents) : Int :=
  (if producaoBiologica && (match s with | .irc co _ => co | .irs co => co) then 140000 else 100000) * despesa

/-- A "loja com história". -/
structure LojaComHistoria where
  reconhecidaPeloMunicipio : Bool
  noInventarioNacional : Bool
  /-- Documents state the address of the unit and identify the taxpayer to whom it is assigned (n.º 3). -/
  documentosCompletos : Bool
  deriving DecidableEq, Repr

def LojaComHistoria.abrangida (l : LojaComHistoria) : Bool :=
  l.reconhecidaPeloMunicipio && l.noInventarioNacional && l.documentosCompletos

/-- Source: DL 215/1989 [anexo] art. 59-I n.os 1 and 3 (vigor 1900-01-01). Cost of the period (10⁻⁵ cent) for conservation and maintenance works in premises of historic shops: 110 %, for IRC taxpayers whose main activity is commercial, industrial or agricultural and IRS taxpayers outside the simplified regime. -/
def gastoObrasLoja (s : SujeitoPassivo) (l : LojaComHistoria) (custo : Cents) : Int :=
  (if l.abrangida && (match s with | .irc _ principal => principal | .irs co => co) then 110000
   else 100000) * custo

/-- Source: DL 215/1989 [anexo] art. 59-I n.os 2 and 3 (vigor 1900-01-01). Landlords (IRS category F): the conservation and maintenance costs of artigo 41.º n.º 7 CIRS (the 24 months before the lease) count at 110 % when they concern premises of historic shops. `admitidoArtigo41n7`: that paragraph's own conditions are met. -/
def gastoPrediaisLoja (admitidoArtigo41n7 : Bool) (l : LojaComHistoria) (custo : Cents) : Int :=
  if admitidoArtigo41n7 then (if l.abrangida then 110000 else 100000) * custo else 0

/-- Source: DL 215/1989 [anexo] art. 59-J (vigor 1900-01-01). Cost of the period (10⁻⁵ cent) for tax-accepted depreciation of electric-solar or exclusively electric boats held as tangible fixed assets: 120 %, for IRC taxpayers whose main activity is commercial, industrial or agricultural and IRS taxpayers with organised accounts. -/
def gastoDepreciacaoEmbarcacao (s : SujeitoPassivo) (eletrossolarOuEletrica ativoFixo : Bool)
    (depreciacaoAceite : Cents) : Int :=
  (if eletrossolarOuEletrica && ativoFixo && (match s with | .irc _ principal => principal | .irs co => co)
   then 120000 else 100000) * depreciacaoAceite

/-! ## Artigo 59.º-F: film and audiovisual production (repealed) -/

/-- The types of work of n.º 6. -/
inductive TipoObra
  | portuguesa
  | coproducaoInternacional
  | iniciativaPortuguesaAnaloga
  | iniciativaEstrangeiraAnaloga
  /-- Foreign work produced wholly or partly in Portugal through a local executive producer, a branch, or a
  specific vehicle of limited duration. -/
  | estrangeiraComProdutorLocal
  | outra
  deriving DecidableEq, Repr

structure Projeto59F where
  /-- Resident, or non-resident with an establishment in Portugal, registered under artigos 58.º and 59.º of DL 124/2013. -/
  promotorRegistado : Bool
  /-- n.º 5 a): work for cinemas, television or on-demand services. -/
  destinoAdmitido : Bool
  tipo : TipoObra
  documentario : Bool
  /-- Eligible production expenditure in national territory. -/
  despesaElegivelPT : Cents
  /-- n.º 5 c): falls under artigo 12.º n.º 3 d) of DL 124/2013. -/
  excluidoArtigo12n3d : Bool
  /-- n.º 8: provisional recognition by the ICA obtained before the expenditure. -/
  reconhecimentoProvisorioPrevio : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 59-F n.os 1, 5, 6 and 8 (vigor 1900-01-01). Access to the incentive: registered promoter, admitted destination and type of work, eligible production expenditure in Portugal of at least €500,000 (€250,000 for documentaries), no exclusion, and provisional recognition before the expenditure. -/
def Projeto59F.elegivel (p : Projeto59F) : Bool :=
  p.promotorRegistado && p.destinoAdmitido && decide (p.tipo ≠ .outra) &&
  decide ((if p.documentario then 25000000 else 50000000) ≤ p.despesaElegivelPT) &&
  !p.excluidoArtigo12n3d && p.reconhecimentoProvisorioPrevio

/-- Two readings of "majoração até um máximo de 30 %" in n.º 2. -/
inductive Majoracao59F
  /-- The increased percentage may reach 30 %. -/
  | tetoDaTaxa
  /-- The 25 % may be increased by up to 30 % of itself, to 32.5 %. -/
  | acrescimoRelativo
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 59-F n.os 1 and 2 (vigor 1900-01-01). Highest percentage on ordinary expenditure: 25 %, or the increased percentage when the original version is in Portuguese or the work has special artistic relevance or a very significant impact. -/
def taxaMaximaGeral (m : Majoracao59F) (linguaPortuguesaOuRelevancia : Bool) : Rate :=
  if linguaPortuguesaOuRelevancia then
    match m with | .tetoDaTaxa => 30000 | .acrescimoRelativo => 32500
  else 25000

/-- Source: DL 215/1989 [anexo] art. 59-F n.os 1, 3 and 7 (vigor 1900-01-01). Amount of the incentive (10⁻⁵ cent): `taxa` on ordinary eligible expenditure and always 30 % on expenditure in low-density territories, pay of disabled actors and technicians, or projects of significant impact (`despesaN3`); at most €4,000,000 per work. -/
def incentivo59F (taxa : Rate) (despesaGeral despesaN3 : Cents) : Int :=
  min (taxa * despesaGeral + 30000 * despesaN3) (100000 * 400000000)

/-- If n.º 2 allowed 32.5 %, the expenditure that n.º 3 favours with "sempre de 30 %" would be worse
treated than ordinary expenditure of the same work. With a ceiling of 30 % it never is. -/
theorem majoracao_leituras :
    (∀ b, taxaMaximaGeral .tetoDaTaxa b ≤ 30000) ∧ 30000 < taxaMaximaGeral .acrescimoRelativo true := by
  decide

/-- Source: DL 215/1989 [anexo] art. 59-F n.os 4 and 12 (vigor 1900-01-01). Use of the incentive: deducted from the IRC coleta of each period, in order, up to the period in which the work is completed (last of `coletas`); returns the amount deducted and the rest, which is refunded. All in 10⁻⁵ cent. -/
def usarIncentivo : Int → List Int → Int × Int
  | saldo, [] => (0, saldo)
  | saldo, c :: cs =>
    let r := usarIncentivo (saldo - min saldo c) cs
    (min saldo c + r.1, r.2)

/-- Lack of coleta never costs the beneficiary anything: deductions plus refund equal the incentive. -/
theorem incentivo_conservado (s : Int) (cs : List Int) :
    (usarIncentivo s cs).1 + (usarIncentivo s cs).2 = s := by
  induction cs generalizing s with
  | nil => simp [usarIncentivo]
  | cons c cs ih => have := ih (s - min s c); simp only [usarIncentivo]; omega

/-- Source: DL 215/1989 [anexo] art. 59-F n.º 10 (vigor 1900-01-01). Last day to ask the ICA for final recognition, after completion and certification of the accounts by a statutory auditor: end of January of the year after completion, or, for taxpayers with a different tax period (artigo 8.º n.os 2 and 3 CIRC), end of the month after the end of the period. `fimPeriodo`: last day of the tax period of completion. -/
def limiteReconhecimentoDefinitivo (conclusao : Date) (periodoDiferente : Bool) (fimPeriodo : Date) : Date :=
  passaFim (if periodoDiferente then lastDayMonthAfter fimPeriodo 1 else ⟨conclusao.y + 1, 1, 31⟩)

/-- Source: DL 215/1989 [anexo] art. 59-F n.º 12 (vigor 1900-01-01). Last day to refund the part that could not be deducted: 60 days after the ICA's decision on final recognition is communicated to the tax authority. -/
def limiteReembolso (comunicacao : Date) : Date := fimEmDiaAberto (comunicacao.addDays 60)

/-- Source: DL 215/1989 [anexo] art. 59-F n.º 11 (vigor 1900-01-01). Amount added to the IRC of the period of completion when more was deducted than the final recognition supports: the IRC not assessed because of the excess, plus compensatory interest `juros`. -/
def reposicao59F (deduzido definitivo juros : Int) : Int :=
  if definitivo < deduzido then deduzido - definitivo + juros else 0

/-- Deadlines that move, and one that does not. A fact of 2 November 2025 has its 60th day on 1
January 2026, so a request of 2 January is in time; a licence of 25 June 2025 gives until 26
December; income of 2019 until Sunday 31 December 2023; 31 January 2027 is a Sunday and 17 January
2026 a Saturday. -/
example : primeiroAnoIsento false .h 2025 ⟨2025, 11, 2⟩ (some ⟨2026, 1, 2⟩) = some 2025 ∧
    primeiroAnoIsento false .h 2025 ⟨2025, 11, 2⟩ (some ⟨2026, 1, 3⟩) = some 2027 ∧
    limiteInicioAtividade false ⟨2025, 6, 25⟩ = ⟨2025, 12, 26⟩ ∧
    limiteAfetacao 2019 = ⟨2023, 12, 31⟩ ∧
    limiteReconhecimentoDefinitivo ⟨2026, 6, 1⟩ false ⟨2026, 12, 31⟩ = ⟨2027, 2, 1⟩ ∧
    limiteReembolso ⟨2025, 11, 18⟩ = ⟨2026, 1, 19⟩ := by
  decide +kernel

end Law.Acts.DL_215_1989.P002
