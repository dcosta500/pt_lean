import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 40/2013 (Lei de organização e funcionamento do conselho de fiscalização da base de dados de perfis de ADN),
part 7

## Articles formalized
Corpo: 4 (duty of collaboration; INMLCF's 3-working-day communication of international-cooperation requests,
n.º 6), 5 (three members designated by the Assembleia da República by the d'Hondt method; posse within 10 days of
the list's publication; 4-year mandate ending with the successors' posse, renewable at most once), 7 (exhaustive
causes of early cessation; 60-day deadline to fill a vacancy; the substitute completes the mandate), 8 (immunity
for votes and opinions; detention only with authorisation of the AR except flagrante delicto for a crime punishable
with more than three years; suspension after definitive accusation, mandatory above three years), 14 (5-working-day
notice of the agenda; inclusion of a vogal's item requested in writing 8 working days ahead), 15 (quorum of two
members; majority of those present with the president's casting vote), 21 (revenue shares of 10 % of INMLCF DNA
exam receipts and 50 % of coimas; budget proposal approved by all members), 22 (secretary's eligibility, 4-year
commission of service, no overtime pay; auxiliary technician), 26 (crime of creating an unauthorised DNA database:
up to 2 years' prison or 240 days' fine; attempt punishable), 27 (coima of 1 500 € to 15 000 € for alíneas a)-f);
negligence always punished; competence; equal split between State and council).
Triaged: none.

## Modelling choices and readings
* Money in cents. Periods in calendar days use `Date.toDays`; working days use an input calendar `isWorkingDay`.
* "No prazo máximo de três dias úteis" (4 n.º 6): the communication comes no later than the third
  working day after the request.
  The trigger is read as the date the request reaches the INMLCF ("pedidos formulados").
* "Antecedência mínima de n dias úteis relativamente à data" (14): at least `n` working days strictly between the
  act and the meeting date.
* "Nos 10 dias seguintes à publicação" (5 n.º 3): `pub < posse ≤ pub + 10` (calendar days).
* "Não podendo ser renovado por mais de uma vez" (5 n.º 4): a member may be designated for a new consecutive
  mandate only if he has served at most one consecutive mandate before.
* d'Hondt (5 n.º 1) is applied to party weights given as input (e.g. seats in the AR); ties in the quotient are
  broken in favour of the lower list index, since the article is silent (modelling choice).
* "Pena de prisão superior a três anos" (8) is read as the statutory maximum of the crime, in months (> 36).
* Art. 15 n.º 2 "maioria dos membros presentes": two readings, `aprovadaAbs` (more than half of those present,
  casting vote only when exactly half voted for) and `aprovadaVotos` (more votes for than against, casting vote on
  a tie). They agree whenever nobody abstains (`leituras_coincidem_sem_abstencao`) and differ e.g. on 1-1-1 with the
  president voting for (`leituras_divergem`).
* Art. 21 n.º 4 "aprovada por todos os membros" is read as all three members (art. 5 n.º 1), not all present; it
  is a special rule displacing art. 15 for the budget proposal (`orcamento_exige_tres_votos` vs
  `deliberacao_ordinaria_com_um_voto`).
* Art. 27 n.º 4 (equal parts) and art. 21 n.º 2 d) (50 %) are the same rule; an odd cent goes to the State
  (modelling choice; `partilha_coimas_consistente`).
* Judgement facts ("reconhecida idoneidade", "competência para o desempenho do lugar", AR decisions, whether a
  conduct breaches Lei 5/2008) are `Bool` inputs.

## Notes (not findings)
* With no successors in office the mandate goes on past 4 years (5 n.º 4 "cessa com a posse dos novos membros"),
  a deliberate prorogatio (`mandato_prorrogado_sem_sucessores`).
* Art. 5 n.º 4 does not say whether completing a predecessor's mandate (7 n.º 3) counts as a mandate for the
  renewal limit; it is an input here.
* Art. 15: with only two members present, the president absent and a 1-1 vote, nothing passes under either reading.
* The crime of art. 26 (maximum 24 months) never allows detention without AR authorisation nor makes suspension
  mandatory under art. 8 (`crime_art26_sem_flagrante_nem_suspensao_obrigatoria`).
* Art. 27 n.º 1 b) "INMLCF, I. P,. ou ao LPC": punctuation slip; n.º 1 a) covers late communication under art. 4
  n.º 6 (`comunicacao_tardia_e_contraordenacao`).
* Art. 27 n.º 1 does not distinguish natural from legal persons nor dolo from negligence in the frame; n.º 5 sends
  the rest to the RGCO (DL 433/82), not read here.

## Findings
None.

## Left out
Art. 4 n.º 4-5 (promotion of a code of conduct; reporting to the CNPD: no decidable condition); art. 22 n.º 3
(list of the secretary's tasks); the contents of art. 2 and of Lei 5/2008 referred to by arts. 4, 21, 26, 27.
-/

namespace Law.Acts.Lei_40_2013.P007
open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Calendar helpers -/

/-- Working days `t` with `a < t < b`. -/
def wdStrictlyBetween (isWorkingDay : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays - 1)).filter
    (fun k => isWorkingDay (Date.ofDays (a.toDays + k + 1)))).length

/-! ## Art. 4 — duty of collaboration -/

/-- Source: Lei 40/2013 [corpo] art. 4 n.º 6 (vigor 2017-08-27). The INMLCF must communicate to the council every
international-cooperation request implying communication of DNA profiles within at most 3 working days. -/
def prazoComunicacaoPedidos : Nat := 3

/-- Source: Lei 40/2013 [corpo] art. 4 n.º 6 (vigor 2017-08-27). Communication made in time: on or after the
request and no later than the third working day after it.
Requests not implying profile communication are outside n.º 6. -/
def comunicacaoTempestiva (isWorkingDay : Date → Bool) (implicaPerfis : Bool) (pedido : Date)
    (comunicacao : Option Date) : Bool :=
  !implicaPerfis ||
  match comunicacao with
  | none => false
  | some c => decide (pedido.toDays ≤ c.toDays) &&
      dentroDeDiasUteis (porData isWorkingDay) pedido prazoComunicacaoPedidos c

/-- Request of Tuesday, 6 January 2026: the last day is Friday the 9th, and Saturday is late. -/
example : [9, 10].map (fun d => comunicacaoTempestiva (fun t => decide (t.weekday < 5)) true
    ⟨2026, 1, 6⟩ (some ⟨2026, 1, d⟩)) = [true, false] := by decide +kernel

/-- Source: Lei 40/2013 [corpo] art. 4 n.º 1-3 (vigor 2017-08-27). Breach of the duty to provide requested
information or to give access to the systems, files and documentation on DNA profiles. -/
def violaColaboracao (informacaoSolicitadaRecusada acessoSistemasRecusado : Bool) : Bool :=
  informacaoSolicitadaRecusada || acessoSistemasRecusado

/-! ## Art. 5 — designation and mandate -/

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The council has three members. -/
def numeroMembros : Nat := 3

/-- d'Hondt: index of the list with the highest quotient `w / (s+1)`; ties to the lower index. -/
def melhorLista (w s : List Nat) : Nat :=
  (List.range w.length).foldl (fun best i =>
    if w.getD i 0 * (s.getD best 0 + 1) > w.getD best 0 * (s.getD i 0 + 1) then i else best) 0

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Seats per list under the "método da média mais
alta de Hondt" after allocating `k` seats among lists with weights `w`. -/
def hondt (w : List Nat) : Nat → List Nat
  | 0 => w.map (fun _ => 0)
  | k + 1 =>
    let s := hondt w k
    let i := melhorLista w s
    s.set i (s.getD i 0 + 1)

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Seats on the council per list (3 seats). -/
def lugaresConselho (w : List Nat) : List Nat := hondt w numeroMembros

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A designation is valid only for a citizen of
recognised good standing designated by the AR. -/
def designacaoValida (cidadao reconhecidaIdoneidade designadoPelaAR : Bool) : Bool :=
  cidadao && reconhecidaIdoneidade && designadoPelaAR

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Posse before the AR in the 10 days following
publication of the list in the 1.ª série of the Diário da República. -/
def posseTempestiva (publicacao posse : Date) : Bool :=
  decide (publicacao.toDays < posse.toDays) && decide (posse.toDays ≤ publicacao.toDays + 10)

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Mandate length in years. -/
def duracaoMandatoAnos : Nat := 4

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The mandate ends with the posse of the new
members (not at the 4-year mark): a member is in office from his posse until his successors' posse, if any. -/
def emFuncoes (posse : Date) (posseSucessores : Option Date) (t : Date) : Bool :=
  decide (posse.toDays ≤ t.toDays) &&
  match posseSucessores with
  | none => true
  | some p => decide (t.toDays < p.toDays)

/-- Source: Lei 40/2013 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The mandate may be renewed at most once: a new
consecutive mandate is possible only after at most one consecutive mandate. -/
def podeSerReconduzido (mandatosConsecutivosCumpridos : Nat) : Bool :=
  decide (mandatosConsecutivosCumpridos ≤ 1)

theorem mandato_prorrogado_sem_sucessores (posse t : Date) (h : posse.toDays ≤ t.toDays) :
    emFuncoes posse none t = true := by
  simp [emFuncoes, h]

theorem no_maximo_dois_mandatos_consecutivos (n : Nat) :
    podeSerReconduzido n = true ↔ n + 1 ≤ 2 := by
  simp only [podeSerReconduzido, decide_eq_true_eq]; omega

/-- Two lists: an absolute majority of the weight always yields at least 2 of the 3 seats (checked for weights up
to 12). -/
theorem maioria_absoluta_dois_lugares :
    ∀ a b : Fin 13, b.val < a.val → 2 ≤ (lugaresConselho [a.val, b.val]).getD 0 0 := by
  decide +kernel

/-- Three equal lists get one seat each. -/
example : lugaresConselho [10, 10, 10] = [1, 1, 1] := by decide

/-! ## Art. 7 — irremovability and vacancies -/

/-- Causes of early cessation listed in art. 7 n.º 1 (others are any other ground). -/
inductive CausaCessacao where
  | morte
  | impossibilidadeFisicaPermanente
  /-- physical impossibility expected to last beyond the end of the mandate -/
  | impossibilidadeAlemDoTermo
  /-- physical impossibility expected to end before the end of the mandate -/
  | impossibilidadeTemporaria
  | renuncia
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 40/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Members are irremovable: functions cease before
the end of the mandate only for death, permanent physical impossibility, impossibility expected to outlast the
mandate, or renunciation. -/
def cessacaoAntecipadaAdmitida : CausaCessacao → Bool
  | .morte | .impossibilidadeFisicaPermanente | .impossibilidadeAlemDoTermo | .renuncia => true
  | .impossibilidadeTemporaria | .outra => false

/-- Source: Lei 40/2013 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The vacancy must be filled by a new AR
designation within 60 days of its occurrence. -/
def vagaPreenchidaATempo (vacatura designacao : Date) : Bool :=
  decide (designacao.toDays ≤ vacatura.toDays + 60)

/-- Source: Lei 40/2013 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The substitute completes the mandate of the member
replaced: his mandate ends when the predecessor's would. -/
def termoMandatoSubstituto (termoMandatoSubstituido : Date) : Date := termoMandatoSubstituido

/-! ## Art. 8 — immunities -/

/-- Source: Lei 40/2013 [corpo] art. 8 n.º 1 (vigor 1900-01-01). No civil, criminal or disciplinary liability for
votes or opinions issued in the exercise of functions. -/
def responsabilizavelPorVoto (votoOuOpiniaoNoExercicio : Bool) : Bool := !votoOuOpiniaoNoExercicio

/-- Source: Lei 40/2013 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Detention or preventive custody is lawful only
with AR authorisation, unless for a crime punishable with more than 3 years' prison and in flagrante delicto. -/
def detencaoLicita (autorizacaoAR : Bool) (penaMaximaMeses : Nat) (flagranteDelito : Bool) : Bool :=
  autorizacaoAR || (decide (penaMaximaMeses > 36) && flagranteDelito)

/-- Source: Lei 40/2013 [corpo] art. 8 n.º 3 (vigor 1900-01-01). After definitive accusation the AR decides on
suspension; suspension is mandatory for a crime punishable with more than 3 years' prison. -/
def suspensaoObrigatoria (penaMaximaMeses : Nat) : Bool := decide (penaMaximaMeses > 36)

/-- Source: Lei 40/2013 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Whether the member is suspended. -/
def suspenso (acusadoDefinitivamente : Bool) (penaMaximaMeses : Nat) (decisaoARSuspender : Bool) : Bool :=
  acusadoDefinitivamente && (suspensaoObrigatoria penaMaximaMeses || decisaoARSuspender)

/-! ## Art. 26 — crime -/

/-- Source: Lei 40/2013 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Maximum prison for creating a DNA profile
database outside the cases authorised by Lei 5/2008: 2 years (24 months). -/
def penaMaxPrisaoArt26Meses : Nat := 24

/-- Source: Lei 40/2013 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Maximum fine: 240 days. -/
def multaMaxArt26Dias : Nat := 240

/-- Source: Lei 40/2013 [corpo] art. 26 n.º 1-2 (vigor 1900-01-01). The conduct is punishable when a DNA profile
database is created (or attempted, n.º 2) outside the cases authorised by Lei 5/2008. -/
def punivelArt26 (criou tentou autorizadaLei5 : Bool) : Bool :=
  (criou || tentou) && !autorizadaLei5

/-- A sentence for the art. 26 crime: prison (months) or fine (days). -/
inductive PenaArt26 where
  | prisao (meses : Nat)
  | multa (dias : Nat)

/-- Source: Lei 40/2013 [corpo] art. 26 n.º 1 (vigor 1900-01-01). A sentence is within the frame when it is either
prison up to 24 months or a fine up to 240 days. -/
def penaArt26NaMoldura : PenaArt26 → Bool
  | .prisao m => decide (m ≤ penaMaxPrisaoArt26Meses)
  | .multa d => decide (d ≤ multaMaxArt26Dias)

theorem crime_art26_sem_flagrante_nem_suspensao_obrigatoria (fl : Bool) :
    detencaoLicita false penaMaxPrisaoArt26Meses fl = false ∧
    suspensaoObrigatoria penaMaxPrisaoArt26Meses = false := by
  cases fl <;> decide

/-! ## Art. 14 — agenda -/

/-- Source: Lei 40/2013 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The agenda of an ordinary meeting is notified
to the vogais at least 5 working days before the meeting date. -/
def ordemTrabalhosTempestiva (isWorkingDay : Date → Bool) (comunicacao reuniao : Date) : Bool :=
  decide (comunicacao.toDays < reuniao.toDays) && decide (5 ≤ wdStrictlyBetween isWorkingDay comunicacao reuniao)

/-- Source: Lei 40/2013 [corpo] art. 14 n.º 2 (vigor 1900-01-01). A vogal's item must be included when within the
council's competence and requested in writing at least 8 working days before the meeting. -/
def assuntoDeveSerIncluido (isWorkingDay : Date → Bool) (daCompetencia porEscrito : Bool)
    (pedido reuniao : Date) : Bool :=
  daCompetencia && porEscrito && decide (pedido.toDays < reuniao.toDays) &&
    decide (8 ≤ wdStrictlyBetween isWorkingDay pedido reuniao)

/-! ## Art. 15 — quorum and majority -/

/-- A vote of the council: members present, votes for and against (the rest abstain), whether the president is
present and voted for. -/
structure Votacao where
  presentes : Nat
  aFavor : Nat
  contra : Nat
  presidentePresente : Bool
  presidenteAFavor : Bool

/-- Well-formed: at most 3 present, votes within presents, president votes for only if present. -/
def Votacao.valida (v : Votacao) : Prop :=
  v.presentes ≤ numeroMembros ∧ v.aFavor + v.contra ≤ v.presentes ∧
  (v.presidenteAFavor = true → v.presidentePresente = true ∧ 1 ≤ v.aFavor)

/-- Source: Lei 40/2013 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Quorum: at least two members present. -/
def quorum (v : Votacao) : Bool := decide (2 ≤ v.presentes)

/-- Source: Lei 40/2013 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Reading A: more than half of those present vote
for; when exactly half do, the president's casting vote decides. -/
def aprovadaAbs (v : Votacao) : Bool :=
  quorum v && (decide (2 * v.aFavor > v.presentes) ||
    (decide (2 * v.aFavor = v.presentes) && v.presidenteAFavor))

/-- Source: Lei 40/2013 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Reading B: more votes for than against; on a tie
the president's casting vote decides. -/
def aprovadaVotos (v : Votacao) : Bool :=
  quorum v && (decide (v.aFavor > v.contra) ||
    (decide (v.aFavor = v.contra) && v.presidenteAFavor))

theorem leituras_coincidem_sem_abstencao (v : Votacao) (h : v.aFavor + v.contra = v.presentes) :
    aprovadaAbs v = aprovadaVotos v := by
  have h1 : (2 * v.aFavor > v.presentes) ↔ (v.aFavor > v.contra) := by omega
  have h2 : (2 * v.aFavor = v.presentes) ↔ (v.aFavor = v.contra) := by omega
  unfold aprovadaAbs aprovadaVotos
  rw [decide_eq_decide.mpr h1, decide_eq_decide.mpr h2]

/-- 3 present, 1 for, 1 against, 1 abstention, president for. -/
def votoUmUmUm : Votacao := ⟨3, 1, 1, true, true⟩

theorem leituras_divergem :
    votoUmUmUm.valida ∧ aprovadaVotos votoUmUmUm = true ∧ aprovadaAbs votoUmUmUm = false := by
  unfold Votacao.valida; decide

/-- 2 present, president for, the other against: under either reading a decision passes with one vote for. -/
def votoDoisPresentes : Votacao := ⟨2, 1, 1, true, true⟩

theorem deliberacao_ordinaria_com_um_voto :
    votoDoisPresentes.valida ∧ aprovadaAbs votoDoisPresentes = true ∧
      aprovadaVotos votoDoisPresentes = true := by
  unfold Votacao.valida; decide

/-! ## Art. 21 — revenue and budget -/

/-- Source: Lei 40/2013 [corpo] art. 21 n.º 2 a) (vigor 1900-01-01). Council's share (10 %, floored to the cent)
of INMLCF receipts from DNA profile exams and expert examinations for the national database. -/
def receitaExamesADN (receitasINMLCF : Cents) : Cents := receitasINMLCF * 10 / 100

/-- Source: Lei 40/2013 [corpo] art. 21 n.º 2 d) (vigor 1900-01-01). Council's share (50 %, floored) of the
coimas collected under art. 27 n.º 4. -/
def receitaCoimasConselho (coimasCobradas : Cents) : Cents := coimasCobradas * 50 / 100

/-- Source: Lei 40/2013 [corpo] art. 21 n.º 4 (vigor 1900-01-01). The annual budget proposal is approved by all
members of the council (all three, not merely those present). -/
def orcamentoAprovado (votosAFavor : Nat) : Bool := decide (votosAFavor = numeroMembros)

theorem orcamento_exige_tres_votos (n : Nat) : orcamentoAprovado n = true ↔ n = 3 := by
  simp [orcamentoAprovado, numeroMembros]

/-! ## Art. 22 — secretary -/

/-- Source: Lei 40/2013 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The secretary is appointed by the president from
among workers with a pre-existing public employment relationship, with a licenciatura and competence for the post,
after a favourable opinion of the council. -/
def secretarioNomeacaoValida (vinculoPublicoPrevio licenciatura competencia despachoPresidente
    parecerFavoravelConselho : Bool) : Bool :=
  vinculoPublicoPrevio && licenciatura && competencia && despachoPresidente && parecerFavoravelConselho

/-- Source: Lei 40/2013 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Commission of service periods of 4 years. -/
def comissaoServicoSecretarioAnos : Nat := 4

/-- Source: Lei 40/2013 [corpo] art. 22 n.º 6 (vigor 1900-01-01). The auxiliary technician is appointed by the
president from among workers with a pre-existing public employment relationship. -/
def tecnicoAuxiliarNomeacaoValida (vinculoPublicoPrevio despachoPresidente : Bool) : Bool :=
  vinculoPublicoPrevio && despachoPresidente

/-- Source: Lei 40/2013 [corpo] art. 22 n.º 7 (vigor 1900-01-01). The secretary is exempt from working hours, so no
overtime pay is due, whatever the hours worked. -/
def remuneracaoHorasExtraSecretario (_horasExtra : Nat) : Cents := 0

/-! ## Art. 27 — contraordenações -/

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 1 (vigor 2017-08-27). Minimum coima: 1 500 €. -/
def coimaMin : Cents := 150000

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 1 (vigor 2017-08-27). Maximum coima: 15 000 €. -/
def coimaMax : Cents := 1500000

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 1 b)-c) (vigor 2017-08-27). Failure to destroy samples / eliminate
profiles: not done within 30 days after the council's notification (as of date `hoje`). -/
def naoCumpridoEm30Dias (notificacao : Date) (cumprimento : Option Date) (hoje : Date) : Bool :=
  match cumprimento with
  | some c => decide (c.toDays > notificacao.toDays + 30)
  | none => decide (hoje.toDays > notificacao.toDays + 30)

/-- The facts relevant to art. 27 n.º 1. -/
structure Conduta where
  /-- a) breach of art. 2 n.º 3 e) or art. 4 n.º 1-3 collaboration duties -/
  violaColaboracao : Bool
  /-- a) breach of art. 4 n.º 6 (communication within 3 working days) -/
  violaComunicacao4n6 : Bool
  /-- b) samples not destroyed within 30 days of notification -/
  amostrasNaoDestruidas : Bool
  /-- c) profiles not eliminated within 30 days of notification -/
  perfisNaoEliminados : Bool
  /-- d) INMLCF communicated profiles outside art. 20 of Lei 5/2008 -/
  comunicacaoIndevida : Bool
  /-- e) samples kept outside the cases authorised by Lei 5/2008 -/
  conservacaoIndevida : Bool
  /-- f) breach of the right of access of art. 24 n.º 2-3 of Lei 5/2008 -/
  acessoNegado : Bool

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 1-2 (vigor 2017-08-27). The conduct is a contraordenação if it falls in
one of alíneas a)-f) and was committed with intent or negligence (negligence always punished). -/
def contraordenacao (c : Conduta) (dolo negligencia : Bool) : Bool :=
  (c.violaColaboracao || c.violaComunicacao4n6 || c.amostrasNaoDestruidas || c.perfisNaoEliminados ||
    c.comunicacaoIndevida || c.conservacaoIndevida || c.acessoNegado) && (dolo || negligencia)

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 1 (vigor 2017-08-27). A coima amount is within the frame. -/
def coimaNaMoldura (montante : Cents) : Bool := decide (coimaMin ≤ montante) && decide (montante ≤ coimaMax)

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 3 (vigor 2017-08-27). The coima is applied by the president of the
council after a prior deliberation of the council. -/
def aplicacaoCompetente (aplicadaPeloPresidente deliberacaoPrevia : Bool) : Bool :=
  aplicadaPeloPresidente && deliberacaoPrevia

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 4 (vigor 2017-08-27). Council's part of the coimas collected: equal
parts with the State (an odd cent goes to the State). -/
def parteConselho (cobrado : Cents) : Cents := cobrado / 2

/-- Source: Lei 40/2013 [corpo] art. 27 n.º 4 (vigor 2017-08-27). State's part of the coimas collected. -/
def parteEstado (cobrado : Cents) : Cents := cobrado - parteConselho cobrado

theorem partilha_coimas_consistente (x : Cents) :
    receitaCoimasConselho x = parteConselho x ∧ parteConselho x + parteEstado x = x ∧
    parteConselho x ≤ parteEstado x ∧ parteEstado x ≤ parteConselho x + 1 := by
  unfold receitaCoimasConselho parteEstado parteConselho
  unfold Cents at *
  omega

/-- A communication under art. 4 n.º 6 that is late (or missing) is, with intent or negligence, a
contraordenação under art. 27 n.º 1 a). -/
theorem comunicacao_tardia_e_contraordenacao (isWD : Date → Bool) (pedido : Date) (com : Option Date)
    (c : Conduta) (hc : c.violaComunicacao4n6 = !comunicacaoTempestiva isWD true pedido com)
    (hlate : comunicacaoTempestiva isWD true pedido com = false) (dolo neg : Bool)
    (hculpa : (dolo || neg) = true) :
    contraordenacao c dolo neg = true := by
  simp [contraordenacao, hc, hlate, hculpa]

end Law.Acts.Lei_40_2013.P007
