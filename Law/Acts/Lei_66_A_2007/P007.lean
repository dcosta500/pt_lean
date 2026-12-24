import Law.Common
import Law.Prazos.Counting
import Law.Eleicoes.Hondt
import Law.Majorias.Votes

/-!
# Lei 66-A/2007 (Conselho das Comunidades Portuguesas): composition, elections, mandate, plenary,
# Conselho Permanente

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 3 n.º 1: at most 90 members, elected by Portuguese residents abroad who are AR electors.
* art. 4 n.ºs 2–3: election scheduled by the Government with ≥ 60 days' antecedence; fallback
  scheduling by two thirds of the Council members once 90 days have elapsed after the fourth
  anniversary of the publication of the previous official results.
* art. 5: active electoral capacity (18 years completed by 60 days before the election, registered
  in the AR rolls, incapacities of n.º 2 b) and c)).
* art. 7: passive capacity: complete list proposed by 2 % of the circle's electors, capped at 75;
  candidate registered in the circle.
* art. 8 n.ºs 2, 3, 5: four-year mandates, single list vote, limit of three successive mandates.
* art. 10 n.º 1: Hondt conversion with tie rule d) (imported from `Law.Eleicoes.Hondt`; the DB text
  of Lei 14/1979 art. 16 a)–d) was read and states the same rules); n.º 4: portaria with the circles
  and mandates up to 65 days before the election; n.º 5: at least one councillor per circle.
* art. 11: presentation window (30 to 20 days before), list size (effective = mandates, substitutes =
  effective), 50 % of each gender, one list per candidate, declarations, rejection of ineligible
  candidates and two-day substitution under pain of rejection of the whole list.
* art. 17 n.º 3: appeal to the CNE within 48 hours of notification.
* art. 18 n.ºs 1–2: mandate from posse to publication of the next official results.
* art. 20 n.º 1: temporary substitution of at most 60 days.
* art. 22: substitute = next candidate in the order; 15 days to return the acceptance term; appeal
  5 working days, decision 10 working days; substitute ceases when the member resumes.
* art. 25: grounds for loss of mandate, unjustified absences (illness / force majeure justify),
  appeal deadlines.
* art. 32: plenary of the 90 elected members, non-voting participants and guests, convocation with
  ≥ 60 days' notice, one ordinary meeting per mandate.
* art. 37: Conselho Permanente of 12 members (2/1/2/3/4 by region), substitutes, parity (LO 3/2006
  [corpo] art. 2 n.º 1 read from the DB: minimum 40 % of each sex, rounded to the nearest unit),
  convocation by the president, the Government member or two thirds of its members.
* art. 39: deliberations of the Conselho Permanente by simple majority of the votes of members present.
* art. 39-B n.º 1: local sections may meet ordinarily at intervals of at most one year.

## Modelling choices and readings
* Days are natural-number day indices (`Date.toDays` where calendar dates matter); "x dias antes da
  eleição" for a day `d` and election `e` is `d + x ≤ e`. Working days use `Law.Prazos.addC` with a
  business-day calendar given as input. Hours (art. 17) are hour indices.
* art. 4 n.º 3 "depois de decorridos 90 dias após a data em que perfaçam quatro anos": the fourth
  anniversary is the same day and month four years later, or 28 February when there is no 29
  (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`). The times elapse and do not pass from
  a Sunday or holiday; scheduling is allowed from anniversary + 90 days (inclusive). Whether the
  Government "failed" n.º 2 is a `Bool` input. Read literally, n.º 3 does
  not repeat the 60-day antecedence of n.º 2 (whose subject is the Government member); left as is.
* art. 7 n.º 1 "por um mínimo de 2 % dos eleitores inscritos ... até ao limite máximo de 75": main
  reading (`proponentesOk`): the requirement is 2 % capped at 75 proposers. The alternative reading
  (75 as a maximum number of proposers, `proponentesOkCeiling`) makes candidacy impossible in any circle
  with more than 3 750 electors (`ceiling_reading_infeasible_iff`); the cap reading is the coherent one.
* art. 11 n.º 4 "garantir, na indicação de candidatos efetivos e suplentes ... 50 % de candidatos de
  cada género": read jointly over effective + substitutes (`paridadeLista`, always satisfiable because
  the list has 2·M names). Read separately for effective and for substitutes it cannot be met when the
  circle has an odd number of mandates (`separate_gender_reading_infeasible_odd`), e.g. the one-mandate
  circles that art. 10 n.º 5 contemplates. Noted, not a finding: the joint reading resolves it.
* art. 25 n.º 1 f) "A falta injustificada a uma reunião do plenário ou três reuniões das comissões ou do
  Conselho Permanente, sem exceder, no total, o limite de três faltas injustificadas": read as one
  unjustified plenary absence, or three unjustified absences counted together across committees and the
  Conselho Permanente (`perdaPorFaltas`). The alternative (three in the same body) differs exactly in
  mixed cases such as 2 committee + 1 CP absences (`faltas_readings_differ`). The words "sem exceder"
  taken literally (loss only above three) would contradict "três reuniões"; not adopted.
* art. 39 "maioria simples": more votes in favour than against among those present (`plurality`).
  The article sets no quorum (`cp_no_quorum_in_art39`); a quorum may come from the Council's rules or
  general administrative law, which were not checked.
* art. 32 n.º 4 a) "Ordinariamente, uma vez por mandato" read as exactly one ordinary meeting.

## Notes (not findings)
* art. 32 n.º 1 says the plenary is "os 90 membros eleitos" while art. 3 n.º 1 says "um máximo de 90"
  and art. 10 n.º 4 lets a portaria fix the mandates: with fewer than 90 mandates the literal count is
  unattainable (`plenario_literal_needs_90`). Read as "all elected members"; drafting slip.
* art. 10 n.º 4 (portaria up to 65 days before) vs art. 4 n.º 2 (scheduling ≥ 60 days before): when the
  election is scheduled with 60–64 days' antecedence the portaria must already be out before the date
  is fixed (`portaria_precedes_marking`). Feasible, only a sequencing constraint.
* art. 18: the mandate "tem a duração de quatro anos" (n.º 1) but ends only with the publication of the
  next results (n.º 2); if the Government does not schedule, the fallback of art. 4 n.º 3 opens only
  after anniversary + 90 days (`fallback_cycle_exceeds_four_years`). This is a deliberate extension rule.
* art. 22 n.º 5 speaks of "perda de capacidade eleitoral" while n.ºs 2, 4 and 6 speak of "perda da
  capacidade de substituição": drafting slip, read as the latter.
* art. 37: the alíneas add up to the 12 members of n.º 1 (`cp_total_12`); two thirds of 12 is 8
  (`cp_convocation_two_thirds_iff`). LO 3/2006 parity gives minimum 1, 1, 2 for 2-, 3-, 4-member
  regions and 0 for 1-member regions, hence the alternation clause (`cp_parity_minimums`).

## Findings
None.

## Left out
* Organisational parts: art. 3 n.º 3, art. 4 n.ºs 1 and 4, art. 8 n.º 1 (circles by portaria),
  art. 11 n.ºs 6 and 8 (identification items, verification duties), art. 17 n.ºs 1–2, art. 18 n.º 3,
  art. 22 n.ºs 3–4, art. 25 n.º 3, art. 32 n.ºs 5–7, art. 37 n.ºs 5–6, art. 39-B n.º 2 (whether a
  country "justifies" subsections is judgment).
* The incompatibilities of art. 30 and the verification of art. 19 (inputs of `perdaMandato`).
-/

namespace Law.Acts.Lei_66_A_2007.P007

open Law

/-! ## Composition (art. 3, art. 10 n.º 5, art. 32 n.º 1) -/

/-- Source: Lei 66-A/2007 [decreto] art. 3 n.º 1 (vigor 2023-08-22). Maximum number of members. -/
def maxMembros : Nat := 90

/-- Source: Lei 66-A/2007 [decreto] art. 10 n.º 4 (vigor 2023-08-22); art. 10 n.º 5 (vigor 2023-08-22);
art. 3 n.º 1 (vigor 2023-08-22). A map of mandates per circle (portaria): each circle at least one
councillor and at most 90 in total. -/
def mapaOk (mandatos : List Nat) : Prop :=
  (∀ m ∈ mandatos, 1 ≤ m) ∧ mandatos.sum ≤ maxMembros

/-- Source: Lei 66-A/2007 [decreto] art. 32 n.º 1 (vigor 2023-08-22). Literal reading: "os 90 membros
eleitos". -/
def plenarioLiteral (eleitos : Nat) : Prop := eleitos = 90

theorem mapa_sum_ge_circles : ∀ (l : List Nat), (∀ m ∈ l, 1 ≤ m) → l.length ≤ l.sum
  | [], _ => Nat.le_refl _
  | a :: t, h => by
    have ha := h a (by simp)
    have ht := mapa_sum_ge_circles t (fun m hm => h m (by simp [hm]))
    simp only [List.length_cons, List.sum_cons]; omega

/-- A valid map exists iff there are at most 90 circles (art. 10 n.º 5 vs art. 3 n.º 1). -/
theorem mapa_feasible_iff (c : Nat) :
    (∃ l : List Nat, l.length = c ∧ mapaOk l) ↔ c ≤ 90 := by
  constructor
  · rintro ⟨l, rfl, h1, h2⟩
    have := mapa_sum_ge_circles l h1
    unfold maxMembros at h2; omega
  · intro hc
    refine ⟨List.replicate c 1, by simp, ?_, ?_⟩
    · intro m hm; simp [List.mem_replicate] at hm; omega
    · simp [maxMembros]; exact hc

/-- Art. 32 n.º 1 read literally cannot hold whenever the portaria allocates fewer than 90 mandates. -/
theorem plenario_literal_needs_90 (l : List Nat) (h : l.sum < 90) : ¬ plenarioLiteral l.sum := by
  unfold plenarioLiteral; omega

/-! ## Scheduling the election (art. 4) -/

/-- Source: Lei 66-A/2007 [decreto] art. 4 n.º 2 (vigor 2015-04-17). Government scheduling: at least
60 days' antecedence (`marca`, `eleicao` day indices). -/
def marcacaoGovernoOk (marca eleicao : Nat) : Prop := marca + 60 ≤ eleicao

/-- Fourth anniversary of a date: the same day and month, or the last day of that month. -/
def quatroAnos (t : Date) : Date := Law.Prazos.addMonths t 48

/-- Source: Lei 66-A/2007 [decreto] art. 4 n.º 3 (vigor 2015-04-17). First day on which the Council may
schedule: 90 days after the fourth anniversary of the publication of the previous official results. -/
def inicioMarcacaoConselho (publicacao : Date) : Nat := (quatroAnos publicacao).toDays + 90

/-- Results published on 29 February 2096: 2100 has no 29 February, so the 90 days run from the
28th. -/
example : inicioMarcacaoConselho ⟨2096, 2, 29⟩ = Date.toDays ⟨2100, 2, 28⟩ + 90 := by
  decide +kernel

/-- Source: Lei 66-A/2007 [decreto] art. 4 n.º 3 (vigor 2015-04-17). Fallback scheduling by two thirds
of the Council members, only if n.º 2 was not observed, from anniversary + 90 days. -/
def marcacaoConselhoOk (governoFalhou : Bool) (votosFavor membros : Nat) (publicacao : Date)
    (marca : Nat) : Prop :=
  governoFalhou = true ∧ 3 * votosFavor ≥ 2 * membros ∧ inicioMarcacaoConselho publicacao ≤ marca

/-! ## Active capacity (art. 5) -/

/-- Inputs about a voter. Judgment facts of n.º 2 b) are `Bool`s. -/
structure Eleitor where
  residenteEstrangeiro : Bool
  nascimento : Date
  inscritoCadernosAR : Bool
  /-- "notoriamente apresentem limitação ou alteração grave das funções mentais" -/
  limitacaoMentalGrave : Bool
  internadoPsiquiatrico : Bool
  declaradoJuntaDoisMedicos : Bool
  /-- "privados de direitos políticos, por decisão judicial transitada em julgado" -/
  privadoDireitosPoliticos : Bool

/-- 18 years completed on or before `t` (birthday on 29 Feb counts from 1 March in common years). -/
def completou18 (nascimento t : Date) : Bool := decide (⟨nascimento.y + 18, nascimento.m, nascimento.d⟩ ≤ t)

/-- Source: Lei 66-A/2007 [decreto] art. 5 n.º 2 b), c) (vigor 2019-02-10). Incapacities (also used by
art. 25 n.º 1 c)). -/
def incapaz (e : Eleitor) : Bool :=
  (e.limitacaoMentalGrave && (e.internadoPsiquiatrico || e.declaradoJuntaDoisMedicos)) ||
    e.privadoDireitosPoliticos

/-- Source: Lei 66-A/2007 [decreto] art. 5 n.º 1 (vigor 2019-02-10); art. 3 n.º 1 (vigor 2023-08-22).
Active capacity: resident abroad, 18 completed by 60 days before the election, registered in the AR
rolls, and no incapacity of n.º 2. -/
def capacidadeAtiva (e : Eleitor) (eleicao : Date) : Bool :=
  e.residenteEstrangeiro && completou18 e.nascimento (Date.ofDays (eleicao.toDays - 60)) &&
    e.inscritoCadernosAR && !incapaz e

/-- At the minimum antecedence of art. 4 n.º 2, the age cut-off date of art. 5 n.º 1 is the scheduling
day itself: the electorate is closed as to age on the day the election is fixed. -/
theorem age_cutoff_at_min_antecedence (marca eleicao : Nat) (h : marca + 60 = eleicao) :
    eleicao - 60 = marca := by omega

/-! ## Passive capacity (art. 7) -/

/-- Source: Lei 66-A/2007 [decreto] art. 7 n.º 1 (vigor 2015-04-17). Main reading: proposers at least
2 % of the circle's registered electors, the requirement being capped at 75. -/
def proponentesOk (inscritos proponentes : Nat) : Prop :=
  2 * inscritos ≤ 100 * proponentes ∨ 75 ≤ proponentes

/-- Source: Lei 66-A/2007 [decreto] art. 7 n.º 1 (vigor 2015-04-17). Alternative reading: at least 2 %
and at most 75 proposers. -/
def proponentesOkCeiling (inscritos proponentes : Nat) : Prop :=
  2 * inscritos ≤ 100 * proponentes ∧ proponentes ≤ 75

/-- Source: Lei 66-A/2007 [decreto] art. 7 n.ºs 1–2 (vigor 2015-04-17); art. 11 n.º 3 (vigor 2023-08-22).
Eligibility: elector, registered in the circle, on a complete list with enough proposers. -/
def elegivel (eleitor recenseadoNoCirculo listaCompleta : Bool) (inscritos proponentes : Nat) : Prop :=
  eleitor = true ∧ recenseadoNoCirculo = true ∧ listaCompleta = true ∧ proponentesOk inscritos proponentes

/-- Under the ceiling reading no list can be proposed in a circle with more than 3 750 electors. -/
theorem ceiling_reading_infeasible_iff (E : Nat) :
    (∃ p, proponentesOkCeiling E p) ↔ E ≤ 3750 := by
  unfold proponentesOkCeiling
  constructor
  · rintro ⟨p, h1, h2⟩; omega
  · intro h; exact ⟨75, by omega, by omega⟩

/-- Under the cap reading, 75 proposers always suffice, and the two readings agree up to 3 750 electors. -/
theorem cap_reading_always_feasible (E : Nat) : proponentesOk E 75 := Or.inr (Nat.le_refl _)

theorem readings_agree_small (E p : Nat) (hE : E ≤ 3750) (hp : p ≤ 75) :
    proponentesOk E p ↔ proponentesOkCeiling E p := by
  unfold proponentesOk proponentesOkCeiling; omega

/-! ## Election (art. 8, art. 10) -/

/-- Source: Lei 66-A/2007 [decreto] art. 8 n.º 2 (vigor 2023-08-22); art. 18 n.º 1 (vigor 2015-04-17).
Mandate length in years. -/
def anosMandato : Nat := 4

/-- Source: Lei 66-A/2007 [decreto] art. 8 n.º 5 (vigor 2023-08-22). A councillor who has served
`sucessivos` successive mandates may be elected again only if fewer than three. -/
def podeSerReeleito (sucessivos : Nat) : Bool := sucessivos < 3

/-- Source: Lei 66-A/2007 [decreto] art. 8 n.º 3 (vigor 2023-08-22). A ballot is valid only with exactly
one list marked (single list vote). -/
def votoValido (listasAssinaladas : Nat) : Bool := listasAssinaladas == 1

/-- Source: Lei 66-A/2007 [decreto] art. 10 n.º 1 a)–d) (vigor 2023-08-22). Mandates per list in a
circle by the Hondt highest-average method, ties for the last mandate to the list with fewer votes. -/
def mandatosCirculo (votos : List Nat) (mandatos : Nat) : List Nat :=
  Law.Eleicoes.Hondt.seatsL votos mandatos

/-- Source: Lei 66-A/2007 [decreto] art. 10 n.º 4 (vigor 2023-08-22). The portaria fixing circles and
mandates is published at the latest 65 days before the election. -/
def portariaOk (portaria eleicao : Nat) : Prop := portaria + 65 ≤ eleicao

/-- With scheduling at 60–64 days' antecedence (allowed by art. 4 n.º 2), the portaria of art. 10 n.º 4
must be published before the election date is fixed. -/
theorem portaria_precedes_marking (portaria marca eleicao : Nat) (hm : marcacaoGovernoOk marca eleicao)
    (hlate : eleicao < marca + 65) (hp : portariaOk portaria eleicao) : portaria < marca := by
  unfold marcacaoGovernoOk at hm; unfold portariaOk at hp; omega

example : mandatosCirculo [600, 400, 200] 4 = [2, 1, 1] := by decide +kernel

/-! ## Lists (art. 11) -/

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.º 1 (vigor 2023-08-22). Presentation between the 30th and
the 20th day before the election (inclusive). -/
def apresentacaoOk (dia eleicao : Nat) : Prop := dia + 20 ≤ eleicao ∧ eleicao ≤ dia + 30

/-- A list: effective and substitute candidates by gender. -/
structure Lista where
  efetivosF : Nat
  efetivosM : Nat
  suplentesF : Nat
  suplentesM : Nat

def Lista.efetivos (l : Lista) : Nat := l.efetivosF + l.efetivosM
def Lista.suplentes (l : Lista) : Nat := l.suplentesF + l.suplentesM

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.º 3 (vigor 2023-08-22). Effective = mandates of the
circle, substitutes = effective. -/
def tamanhoOk (l : Lista) (mandatos : Nat) : Prop := l.efetivos = mandatos ∧ l.suplentes = l.efetivos

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.º 4 (vigor 2023-08-22). Joint reading: 50 % of each
gender over effective and substitute candidates together. -/
def paridadeLista (l : Lista) : Prop := l.efetivosF + l.suplentesF = l.efetivosM + l.suplentesM

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.º 4 (vigor 2023-08-22). Separate reading: 50 % among the
effective and 50 % among the substitutes. -/
def paridadeListaSeparada (l : Lista) : Prop := l.efetivosF = l.efetivosM ∧ l.suplentesF = l.suplentesM

theorem joint_gender_reading_feasible (M : Nat) :
    ∃ l, tamanhoOk l M ∧ paridadeLista l :=
  ⟨⟨M, 0, 0, M⟩, by simp [tamanhoOk, Lista.efetivos, Lista.suplentes], by simp [paridadeLista]⟩

theorem separate_gender_reading_infeasible_odd (M : Nat) (hM : M % 2 = 1) :
    ¬ ∃ l, tamanhoOk l M ∧ paridadeListaSeparada l := by
  rintro ⟨l, ⟨h1, _⟩, h3, _⟩
  unfold Lista.efetivos at h1; omega

/-- Declarations of a candidate (art. 11 n.ºs 5, 7). -/
structure Declaracao where
  outrasListas : Nat          -- other lists on which the candidate appears
  declaraNaoOutroCirculo : Bool
  aceita : Bool

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.ºs 5, 7 (vigor 2023-08-22). A candidate on one list only,
declaring no other candidacy and accepting. -/
def declaracaoOk (d : Declaracao) : Prop :=
  d.outrasListas = 0 ∧ d.declaraNaoOutroCirculo = true ∧ d.aceita = true

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.ºs 9–10 (vigor 2023-08-22). After rejection of
`inelegiveis` candidates, the list stands only if all are substituted within two days of the rejection;
otherwise the whole list is refused. -/
def listaSubsiste (inelegiveis substituidos rejeicao substituicao : Nat) : Bool :=
  inelegiveis == 0 || (substituidos == inelegiveis && decide (substituicao ≤ rejeicao + 2))

/-- Source: Lei 66-A/2007 [decreto] art. 11 n.º 2 (vigor 2023-08-22). Mandates conferred in the order of
the list: the first `k` candidates are elected. -/
def eleitosDaLista {α : Type} (ordem : List α) (k : Nat) : List α := ordem.take k

/-! ## Appeals (art. 17) -/

/-- Source: Lei 66-A/2007 [decreto] art. 17 n.º 3 (vigor 2023-08-22). Appeal to the CNE within 48 hours
of notification (hour indices). -/
def recursoCNEOk (notificacao interposicao : Nat) : Prop :=
  notificacao ≤ interposicao ∧ interposicao ≤ notificacao + 48

/-! ## Mandate (art. 18) -/

/-- Source: Lei 66-A/2007 [decreto] art. 18 n.º 2 (vigor 2015-04-17). In office from the posse until the
publication of the official results of the following election (exclusive). -/
def emFuncoes (posse publicacaoSeguinte dia : Nat) : Bool := posse ≤ dia && dia < publicacaoSeguinte

/-- If the Government does not schedule and the Council uses art. 4 n.º 3, the next results are
published at least anniversary + 90 days after the previous ones: the mandate necessarily outlasts the
four years of art. 18 n.º 1. -/
theorem fallback_cycle_exceeds_four_years (f : Bool) (v m : Nat) (pub : Date) (marca eleicao pubSeg : Nat)
    (h : marcacaoConselhoOk f v m pub marca) (h1 : marca ≤ eleicao) (h2 : eleicao ≤ pubSeg) :
    (quatroAnos pub).toDays + 90 ≤ pubSeg := by
  obtain ⟨_, _, h3⟩ := h
  unfold inicioMarcacaoConselho at h3; omega

/-! ## Substitution (art. 20, art. 22) -/

/-- Source: Lei 66-A/2007 [decreto] art. 20 n.º 1 (vigor 2015-04-17). Temporary substitution for at
most 60 days. -/
def substituicaoTemporariaOk (dias : Nat) : Bool := dias ≤ 60

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 1 (vigor 2015-04-17). The substitute is the next
candidate in the order of precedence who still has the capacity to substitute. -/
def substituto {α : Type} (seguintes : List (α × Bool)) : Option α :=
  (seguintes.find? (·.2)).map (·.1)

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 2 (vigor 2015-04-17). The acceptance term must be
returned within 15 days of receipt of the notice, under pain of losing the capacity to substitute. -/
def aceitacaoATempo (rececao devolucao : Nat) : Bool := devolucao ≤ rececao + 15

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 5 (vigor 2015-04-17); art. 25 n.º 4 (vigor 2023-08-22).
Last day to appeal: 5 working days after notification (business-day calendar `util`). -/
def prazoRecurso (util : Nat → Bool) (notificacao : Nat) : Nat := Law.Prazos.addC util notificacao 5

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 5 (vigor 2015-04-17); art. 25 n.º 4 (vigor 2023-08-22).
Last day for the Government member to decide: 10 working days after the appeal. -/
def prazoDecisao (util : Nat → Bool) (recurso : Nat) : Nat := Law.Prazos.addC util recurso 10

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 7 (vigor 2015-04-17). The substitute ceases functions
on the day the elected member resumes. -/
def substitutoEmFuncoes (inicio retoma dia : Nat) : Bool := inicio ≤ dia && dia < retoma

/-- Source: Lei 66-A/2007 [decreto] art. 22 n.º 6 (vigor 2015-04-17); art. 25 n.º 5 (vigor 2023-08-22).
Loss (of substitution capacity or of the mandate) takes effect from publication on the Government
portal and the MNE website. -/
def perdaEfetiva (publicacao dia : Nat) : Bool := publicacao ≤ dia

/-- Appeal + decision always end at least 15 calendar days after notification, whatever the calendar. -/
theorem recurso_decisao_min (util : Nat → Bool) (n : Nat) :
    n + 15 ≤ prazoDecisao util (prazoRecurso util n) := by
  unfold prazoDecisao prazoRecurso
  have h1 := Law.Prazos.addC_ge util n 5
  have h2 := Law.Prazos.addC_ge util (Law.Prazos.addC util n 5) 10
  omega

/-! ## Loss of mandate (art. 25) -/

/-- Reason for an absence. -/
inductive Motivo | doenca | forcaMaior | outro
  deriving DecidableEq, Repr

/-- Source: Lei 66-A/2007 [decreto] art. 25 n.º 2 (vigor 2023-08-22). Absences for illness or force
majeure are justified. -/
def justificada : Motivo → Bool
  | .outro => false
  | _ => true

def injustificadas (l : List Motivo) : Nat := (l.filter (fun m => !justificada m)).length

/-- Source: Lei 66-A/2007 [decreto] art. 25 n.º 1 f) (vigor 2023-08-22). Main reading: one unjustified
plenary absence, or three unjustified absences across committees and the Conselho Permanente. -/
def perdaPorFaltas (plenario comissoes cp : List Motivo) : Bool :=
  decide (1 ≤ injustificadas plenario) || decide (3 ≤ injustificadas comissoes + injustificadas cp)

/-- Source: Lei 66-A/2007 [decreto] art. 25 n.º 1 f) (vigor 2023-08-22). Alternative reading: three in
the same body. -/
def perdaPorFaltasPorOrgao (plenario comissoes cp : List Motivo) : Bool :=
  decide (1 ≤ injustificadas plenario) || decide (3 ≤ injustificadas comissoes) ||
    decide (3 ≤ injustificadas cp)

theorem faltas_readings_differ :
    perdaPorFaltas [] [.outro, .outro] [.outro] = true ∧
      perdaPorFaltasPorOrgao [] [.outro, .outro] [.outro] = false := by decide

/-- Justified absences never cost the mandate. -/
theorem justified_never_lose (p c k : List Motivo) (hp : ∀ m ∈ p, m ≠ .outro)
    (hc : ∀ m ∈ c, m ≠ .outro) (hk : ∀ m ∈ k, m ≠ .outro) : perdaPorFaltas p c k = false := by
  have z : ∀ l : List Motivo, (∀ m ∈ l, m ≠ .outro) → injustificadas l = 0 := by
    intro l hl
    unfold injustificadas
    rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
    intro m hm
    cases m with
    | outro => exact absurd rfl (hl _ hm)
    | _ => simp [justificada]
  simp [perdaPorFaltas, z p hp, z c hc, z k hk]

/-- Grounds of art. 25 n.º 1 other than absences. -/
structure Causas where
  inelegivelArt19 : Bool
  incompatibilidadeArt30 : Bool
  mudouResidenciaForaDoCirculo : Bool
  naoAceitouOuRenunciou : Bool
  /-- final conviction in criminal proceedings (Portugal or abroad) with a custodial sentence -/
  condenacaoPenaPrisao : Bool

/-- Source: Lei 66-A/2007 [decreto] art. 25 n.º 1 a)–g) (vigor 2023-08-22). Loss of mandate; c) reuses
the incapacities of art. 5 n.º 2. -/
def perdaMandato (c : Causas) (e : Eleitor) (plenario comissoes cp : List Motivo) : Bool :=
  c.inelegivelArt19 || c.incompatibilidadeArt30 || incapaz e || c.mudouResidenciaForaDoCirculo ||
    c.naoAceitouOuRenunciou || perdaPorFaltas plenario comissoes cp || c.condenacaoPenaPrisao

/-! ## Plenary (art. 32) -/

/-- Who may sit in the plenary. -/
inductive Participante
  | conselheiro
  | membroGovernoEmigracao
  | deputadoCirculoEmigracao
  | deputadoGrupoParlamentar
  | convidado
  deriving DecidableEq, Repr

/-- Source: Lei 66-A/2007 [decreto] art. 32 n.ºs 1–3 (vigor 2023-08-22). Only elected councillors vote. -/
def temVoto : Participante → Bool
  | .conselheiro => true
  | _ => false

/-- Source: Lei 66-A/2007 [decreto] art. 32 n.º 2 c) (vigor 2023-08-22). At most one deputy per
parliamentary group participates by right. -/
def deputadosGrupoOk (porGrupo : List Nat) : Bool := porGrupo.all (· ≤ 1)

/-- Source: Lei 66-A/2007 [decreto] art. 32 n.º 4 (vigor 2023-08-22). Convocation by the Government
member with at least 60 days' notice; exactly one ordinary meeting per mandate. -/
def convocacaoPlenarioOk (porGoverno : Bool) (convocacao reuniao : Nat) : Prop :=
  porGoverno = true ∧ convocacao + 60 ≤ reuniao

def ordinariasPlenarioOk (ordinariasNoMandato : Nat) : Bool := ordinariasNoMandato == 1

/-! ## Conselho Permanente (art. 37, art. 39) -/

inductive Regiao | africa | asiaOceania | americaNorte | americaCentralSul | europa
  deriving DecidableEq, Repr

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 1 a)–e) (vigor 2015-04-17). Members per regional
council. -/
def membrosCP : Regiao → Nat
  | .africa => 2
  | .asiaOceania => 1
  | .americaNorte => 2
  | .americaCentralSul => 3
  | .europa => 4

def regioes : List Regiao := [.africa, .asiaOceania, .americaNorte, .americaCentralSul, .europa]

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 1 (vigor 2015-04-17). Total membership. -/
def totalCP : Nat := 12

theorem cp_total_12 : (regioes.map membrosCP).sum = totalCP := by decide

/-- Source: LO 3/2006 [corpo] art. 2 n.º 1 (vigor 2019-07-27). Parity: minimum 40 % of each sex, rounded
to the nearest unit (`(4n + 5) / 10`; an exact half cannot occur). Applied by Lei 66-A/2007 [decreto]
art. 37 n.º 3 (vigor 2015-04-17). -/
def minimoPorSexo (n : Nat) : Nat := (4 * n + 5) / 10

theorem cp_parity_minimums :
    regioes.map (fun r => minimoPorSexo (membrosCP r)) = [1, 0, 1, 1, 2] := by decide

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 3 (vigor 2015-04-17). Composition of a region's
delegation (women `f`, men `m`): parity minimum for each sex; for one-member regions alternation with the
previous election, "sempre que possível" (`possivel`). -/
def paridadeCPOk (r : Regiao) (f m : Nat) (anteriorMulher possivel : Bool) : Bool :=
  f + m == membrosCP r && minimoPorSexo (membrosCP r) ≤ f && minimoPorSexo (membrosCP r) ≤ m &&
    (membrosCP r != 1 || !possivel || (if anteriorMulher then m == 1 else f == 1))

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 2 (vigor 2015-04-17). Substitutes equal in number to the
effective members. -/
def suplentesCPOk (r : Regiao) (suplentes : Nat) : Bool := suplentes == membrosCP r

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 4 (vigor 2015-04-17). Convocation by its president, by the
Government member, or by at least two thirds of its members. -/
def convocacaoCPOk (peloPresidente peloGoverno : Bool) (membrosRequerentes : Nat) : Bool :=
  peloPresidente || peloGoverno || decide (2 * totalCP ≤ 3 * membrosRequerentes)

theorem cp_convocation_two_thirds_iff (k : Nat) :
    convocacaoCPOk false false k = true ↔ 8 ≤ k := by
  simp [convocacaoCPOk, totalCP]; omega

/-- Source: Lei 66-A/2007 [decreto] art. 37 n.º 4 (vigor 2015-04-17). At least one ordinary meeting a
year. -/
def ordinariasCPOk (ordinariasNoAno : Nat) : Bool := ordinariasNoAno ≥ 1

/-- Source: Lei 66-A/2007 [decreto] art. 39 (vigor 2015-04-17). Simple majority of the votes of the
members present: more votes for than against. -/
def deliberacaoCP (favor contra : Nat) : Prop := Law.Majorias.Votes.plurality favor contra

/-- Art. 39 states no quorum: one member present voting in favour suffices under the article. -/
theorem cp_no_quorum_in_art39 : deliberacaoCP 1 0 := by
  unfold deliberacaoCP Law.Majorias.Votes.plurality; omega

/-- Simple majority is weaker than absolute majority of those present (abstentions). -/
theorem cp_simple_not_absolute :
    deliberacaoCP 5 4 ∧ ¬ Law.Majorias.Votes.absPresent 12 5 := by
  unfold deliberacaoCP Law.Majorias.Votes.plurality Law.Majorias.Votes.absPresent; omega

/-! ## Local sections (art. 39-B) -/

/-- Source: Lei 66-A/2007 [decreto] art. 39-B n.º 1 (vigor 2015-04-17). Consecutive ordinary meetings of
a local section at most one year apart. -/
def periodicidadeSeccaoOk (anterior seguinte : Date) : Bool :=
  decide (seguinte ≤ ⟨anterior.y + 1, anterior.m, anterior.d⟩)

end Law.Acts.Lei_66_A_2007.P007
