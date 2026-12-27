import Law.Common
import Law.Justica.Magistrados

/-!
# Lei 68/2019 (Estatuto do Ministério Público), arts. 5 – 146 (selected)

## Articles formalized
* 5 n.º 3 (written deadline of ≥ 10 days for the duty to cooperate, outside criminal / contraordenacional matters).
* 19 n.ºs 3, 5 (publication of PGR directives in the 2.ª série; activity report by 31 May).
* 21 n.º 4 (request by ≥ one third of the CSMP members to refer a question to the Conselho Consultivo).
* 25 (election dates: 30 days before cessation / 60 days after a vacancy; ≥ 45 days' notice).
* 26 (lists: ≥ 15 subscribers, 2 substitutes per candidate, no candidate on two lists, no-candidacy fallback).
* 29 (48 h appeal to the STA; irregularities annul only if they influence the result).
* 31 n.ºs 2, 5, 7 (lay members' impediment, full-time remuneration, senhas de presença = ¾ UC).
* 32 (3-year mandates, ≤ 2 consecutive, replacement chain, vacatura, suspension and loss of mandate,
  180-day suspension, caducity of AR / Government members).
* 33 (ordinary / extraordinary meetings, plurality with casting vote, quorums 13 / 7 / 3, impediments).
* 34 (sections: composition of the permanent and disciplinary sections, 3-year / 18-month periods).
* 46 (opinions within 60 days unless complexity, with prior notice; urgency priority).
* 58 (DCIAP: catalogue of crimes, n.º 2 and n.º 3 conditions for direct investigation, prevention list).
* 60 n.ºs 4 – 5, 64 n.ºs 3 – 5 (comissão de serviço of 3 years, renewable; authorisation of the tutela).
* 77 (reafetação: same comarca, ≤ 60 km, prior hearing, end at next movement, 3-year renewal bar).
* 81 (substitution; > 15 days opens art. 76 n.º 2 a) – c)).
* 109 (impediments by marriage / kinship: straight line any degree, collateral ≤ 2.º grau; 5-year bar after
  practising as advogado etc.).
* 112 (detention and custodial measures: thresholds 3 and 5 years; search presided by a judge).
* 124 (modalities of unpaid leave and their duration limits), 127 (holidays after leave).
* 134 (representation allowance 20 % / 10 %), 136 (accumulation / substitution pay: > 30 consecutive or
  > 90 interpolated days; between ⅕ and the whole remuneration).
* 144 (no classification while in a non-MP comissão; 2 years after its end).
* 146 (requirements for entry: nationality, rights, degree routes i) – iii), training, public-service rules).

## Modelling choices and readings
* Days are `Nat` counted as written ("dias"); 48 h = 2 days; months for long periods (3 years = 36 months).
* Art. 124 a), e): «até um ano» and «superior a um ano» take the whole months and the days beyond
  them, one day being already more than a year (`maisDeMeses`); «inferior a 15 anos» is fewer than
  180 whole months.
* Judgment facts ("motivo atendível", "especial complexidade", "manifesta gravidade", "devidamente
  justificado", whether irregularities "influírem no seu resultado") are `Bool` inputs.
* UC and the remunerations are parameters (cents).
* Composition of the CSMP (art. 22, read from the DB): PGR + procuradores-gerais regionais + 1 PGA + 6
  procuradores da República + 5 AR members + 2 Government members. Art. 22 d) speaks of "as quatro
  procuradorias-gerais regionais"; we read this as four procuradores-gerais regionais (one per procuradoria),
  but keep the number as a parameter `nPGR` and prove the quorum facts for every value and for `nPGR = 4`.
* Art. 32 n.º 7 a): "crime doloso, praticado no exercício de funções ou punível com pena de prisão superior a
  três anos" is read with "doloso" governing both branches.
* Art. 127 n.º 7: "aplica-se o disposto no n.º 2" is read as concerning leaves that span two civil years;
  a c) / d) leave of < 2 years beginning and ending in the same year stays under n.º 1, which names a) – d)
  explicitly (`regime127` takes this reading; `regime127_literal` the literal one, and
  `readings127_differ` shows they differ exactly in that case).
* Art. 136: "período superior a 30 dias seguidos ou 90 dias interpolados" — strict thresholds on both.
* Art. 109: kinship is given as (line, degree); marriage / união de facto as a flag.

## Notes (not findings)
* Art. 25: in the vacatura case the PGR's 45-day notice and the 60-day window leave only the first 15 days after
  the vacancy to publish the notice (`vacatura_aviso_window`); before cessation the notice must be published
  ≥ 45 days before cessation (`cessacao_aviso_early`).
* Art. 33 n.º 3 (7 members to call an extraordinary meeting) and art. 21 n.º 4 (one third of the members)
  coincide at 7 with four regional PGRs (`seven_eq_third`).
* Each quorum of art. 33 n.º 5 is an absolute majority of the body (`quorums_majority`), and art. 34 n.º 6 a)
  "proporcional" splits 5 seats between 4 PGRs regionais and 6 procuradores exactly as 2 + 3
  (`disciplinar_proportional_exact`).
* Art. 33 n.º 7 lets impeded members be replaced only in the disciplinary and merit sections; the permanent
  section (5 members, quorum 3) cannot deliberate if 3 members are impeded under n.º 6
  (`permanente_blocked`). Art. 34 n.º 2 lets the plenary avocate, so this is not a finding.
* Art. 112: a magistrate can be detained in flagrante delicto for a crime with maximum 4 – 5 years but not
  subjected to custodial coercive measures before the trial date (`detido_sem_coacao`): consistent design.
* Art. 124: a) (≤ 1 year) and e) (> 1 and < 15 years) are disjoint; no modality covers ≥ 15 years
  (`licenca_15_none`).
* Art. 127 n.º 2 presupposes a leave over two civil years; a c) / d) leave of < 2 years can touch three (e.g.
  December to January 13 months later); the middle year has no service, so nothing is lost.

## Findings
None.

## Left out
Lists of competences in arts. 19 n.ºs 1 – 2, 21 n.ºs 2 – 3 (no decidable condition), the coercive means and
procedural sanctions referred to in art. 5 n.ºs 2, 4, the CPA impartiality regime (31 n.º 3), the comissão
quotas of art. 60 n.º 1 (portaria), and art. 58 n.º 5 – 6 (description of coordination and of the EU
regulation procedure).
-/

namespace Law.Acts.Lei_68_2019.P019

open Law
open Law.Justica.Magistrados (Licenca)

/-! ## Art. 5: duty to cooperate -/

/-- Matter in which the MP requests cooperation. -/
inductive Materia | penal | contraordenacional | outra
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The MP may fix in writing a deadline for
cooperation, with a warning of the crime of desobediência, only outside criminal and contraordenacional matters
and only if the deadline is "não inferior a 10 dias" and the request is in writing. -/
def prazoColaboracaoValido (m : Materia) (escrito : Bool) (dias : Nat) : Bool :=
  m == .outra && escrito && 10 ≤ dias

/-- Source: Lei 68/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). On refusal, or on untimely or unjustified
non-provision, the MP asks the competent court for coercive means; the request must have been "devidamente
justificado" (n.º 1). -/
def pedeMeiosCoercivos (pedidoJustificado recusa naoTempestiva injustificada : Bool) : Bool :=
  pedidoJustificado && (recusa || naoTempestiva || injustificada)

theorem prazo_penal_never (escrito : Bool) (d : Nat) :
    prazoColaboracaoValido .penal escrito d = false ∧
    prazoColaboracaoValido .contraordenacional escrito d = false := by
  simp [prazoColaboracaoValido]

/-! ## Art. 19: PGR directives and the annual report -/

/-- Kind of act issued by the PGR under art. 19 n.º 2. -/
inductive DiretivaTipo
  | b_interpretativa   -- alínea b), interpreting legal provisions
  | b_outra            -- alínea b), other
  | c_politicaCriminal -- alínea c)
  | art11n3            -- concerning art. 11 n.º 3
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Directives of n.º 2 b) that interpret legal
provisions, those of c) and those on art. 11 n.º 3 are published in the 2.ª série of the Diário da República;
all others are only registered internally. -/
def publicaDR : DiretivaTipo → Bool
  | .b_interpretativa | .c_politicaCriminal | .art11n3 => true
  | _ => false

/-- Source: Lei 68/2019 [decreto] art. 19 n.º 5 (vigor 1900-01-01). The activity report on the previous judicial
year is presented "até ao dia 31 de maio de cada ano": timely iff presented in year `ano` on or before 31 May. -/
def relatorioTempestivo (ano : Nat) (apresentado : Date) : Bool :=
  apresentado.y == ano && decide (apresentado ≤ ⟨ano, 5, 31⟩)

/-! ## Art. 22 (context) and art. 21: composition and the one-third request -/

/-- Source: Lei 68/2019 [decreto] art. 22 (vigor 1900-01-01). Number of CSMP members: PGR (a), the `nPGR`
procuradores-gerais regionais (b), one PGA (c), six procuradores da República (d), five AR members (e), two
Government members (f). -/
def membrosCSMP (nPGR : Nat) : Nat := 1 + nPGR + 1 + 6 + 5 + 2

/-- Source: Lei 68/2019 [decreto] art. 22 d) (vigor 1900-01-01). "as quatro procuradorias-gerais regionais";
read as four procuradores-gerais regionais. -/
def pgrRegionais : Nat := 4

/-- Source: Lei 68/2019 [decreto] art. 21 n.º 4 (vigor 1900-01-01). A referral to the Conselho Consultivo may
be proposed to the PGR "a requerimento de pelo menos um terço dos membros". -/
def requerimentoTercoOk (nPGR requerentes : Nat) : Bool :=
  membrosCSMP nPGR ≤ 3 * requerentes

/-! ## Art. 25: election dates -/

/-- Source: Lei 68/2019 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Elections take place within the 30 days
before the cessation of the mandates (`cessacao`, a day number) or within the first 60 days after a vacancy. -/
def dataEleicaoOk (vacatura : Bool) (ref eleicao : Nat) : Bool :=
  if vacatura then ref < eleicao && eleicao ≤ ref + 60
  else ref ≤ eleicao + 30 && eleicao < ref

/-- Source: Lei 68/2019 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The PGR announces the date "com a
antecedência mínima de 45 dias" by notice in the Diário da República. -/
def avisoOk (aviso eleicao : Nat) : Bool := aviso + 45 ≤ eleicao

/-- Both conditions of art. 25. -/
def eleicaoRegular (vacatura : Bool) (ref aviso eleicao : Nat) : Bool :=
  dataEleicaoOk vacatura ref eleicao && avisoOk aviso eleicao

theorem vacatura_aviso_window (v a e : Nat) (h : eleicaoRegular true v a e = true) : a ≤ v + 15 := by
  simp [eleicaoRegular, dataEleicaoOk, avisoOk] at h; omega

theorem cessacao_aviso_early (c a e : Nat) (h : eleicaoRegular false c a e = true) : a + 45 < c := by
  simp [eleicaoRegular, dataEleicaoOk, avisoOk] at h; omega

/-! ## Art. 26: lists -/

/-- A candidacy list for the vogais of art. 22 d). -/
structure Lista where
  subscritores : Nat
  efetivos : List Nat     -- identifiers of effective candidates
  suplentes : List Nat    -- identifiers of substitutes
  deriving Repr

/-- Source: Lei 68/2019 [decreto] art. 26 n.ºs 1 – 2 (vigor 1900-01-01). A list needs ≥ 15 subscribing electors
of the college and two substitutes for each effective candidate. -/
def listaValida (l : Lista) : Bool :=
  15 ≤ l.subscritores && l.suplentes.length == 2 * l.efetivos.length

/-- Source: Lei 68/2019 [decreto] art. 26 n.º 3 (vigor 1900-01-01). "Não pode haver candidatos inscritos por
mais de uma lista": no person appears on two lists (as effective or substitute). -/
def semDuplicados (ls : List Lista) : Bool :=
  let todos := ls.map (fun l => (l.efetivos ++ l.suplentes).eraseDups)
  let flat := todos.foldr (· ++ ·) []
  flat.eraseDups.length == flat.length

/-- Source: Lei 68/2019 [decreto] art. 26 n.º 4 (vigor 1900-01-01). With no candidacy the CSMP opens a new
process and organises lists from the eligible magistrates (art. 24 n.º 2), who cannot refuse; candidacies may
still be presented. Returns whether a designated magistrate's refusal is admissible (never). -/
def recusaAdmissivelSemCandidaturas (_haCandidaturas : Bool) : Bool := false

theorem lista_tamanho (l : Lista) (h : listaValida l = true) :
    (l.efetivos ++ l.suplentes).length = 3 * l.efetivos.length := by
  simp [listaValida] at h; simp [List.length_append]; omega

/-! ## Art. 29: electoral litigation -/

/-- Source: Lei 68/2019 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Appeal against the electoral commission's
decisions to the STA "no prazo de 48 horas" (hours elapsed since the decision). -/
def impugnacaoTempestiva (horas : Nat) : Bool := horas ≤ 48

/-- Source: Lei 68/2019 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Irregularities in voting or counting annul
the election only if they influenced its result. -/
def anulaEleicao (irregularidade influiu : Bool) : Bool := irregularidade && influiu

/-! ## Art. 31: status of members -/

/-- Source: Lei 68/2019 [decreto] art. 31 n.º 2 (vigor 1900-01-01). A non-magistrate vogal cannot take part in
the classification or disciplinary decision of a magistrate who intervened in a case where the vogal was
mandatário or party, nor in any matter where the vogal was mandatário or party. -/
def vogalLeigoImpedido (magistradoVogal intervieramMesmoProcesso assuntoProprio : Bool) : Bool :=
  !magistradoVogal && (intervieramMesmoProcesso || assuntoProprio)

/-- Source: Lei 68/2019 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Full-time vogais receive the remuneration of
the magistrate vogal of the highest category: the maximum of the magistrate vogais' remunerations. -/
def remuneracaoTempoIntegral (remVogaisMagistrados : List Nat) : Nat := remVogaisMagistrados.foldr max 0

/-- Source: Lei 68/2019 [decreto] art. 31 n.º 7 (vigor 1900-01-01). Senhas de presença "no valor correspondente
a três quartos da UC" (exact, in 1/4 cents: `3 * uc` quarter-cents); travel allowances only if domiciled outside
the Lisbon metropolitan area. -/
def senhaQuartos (uc : Nat) : Nat := 3 * uc
def temAjudasCusto (domicilioForaAML : Bool) : Bool := domicilioForaAML

theorem remuneracao_ge (l : List Nat) (x : Nat) (h : x ∈ l) : x ≤ remuneracaoTempoIntegral l := by
  induction l with
  | nil => cases h
  | cons a t ih =>
    simp [remuneracaoTempoIntegral, List.foldr] at *
    rcases h with h | h
    · subst h; omega
    · have := ih h; simp at this; omega

/-! ## Art. 32: exercise of office -/

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Vogais of art. 22 c) and d): 3-year
mandates (months), not eligible "para mais de dois mandatos consecutivos". -/
def mandatoMeses : Nat := 36
def elegivelMandato (mandatosConsecutivosAnteriores : Nat) : Bool := mandatosConsecutivosAnteriores < 2

/-- Who is called when a magistrate vogal leaves the category, moves district or is impeded. -/
inductive Chamado | seguinteLista | suplente1 | suplente2 | vacatura
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 32 n.ºs 4 – 5 (vigor 1900-01-01). The next element of the same list if
there is one, then the first substitute, then the second; failing the second, vacatura and a new election. -/
def chamar (haSeguinte haSup1 haSup2 : Bool) : Chamado :=
  if haSeguinte then .seguinteLista
  else if haSup1 then .suplente1
  else if haSup2 then .suplente2
  else .vacatura

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 6 (vigor 1900-01-01). Substitutes serve until the end of the
original holder's mandate (month index). -/
def fimMandatoSubstituto (inicioMandatoOriginal : Nat) : Nat := inicioMandatoOriginal + mandatoMeses

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 3 (vigor 1900-01-01). A magistrate cannot refuse the office of
vogal, save for a "motivo atendível" arising or known after the list was presented. -/
def recusaVogalAdmissivel (motivoAtendivel superveniente : Bool) : Bool := motivoAtendivel && superveniente

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 7 (vigor 1900-01-01). Suspension of the mandate: pronúncia or
trial date for an intentional crime committed in office or punishable with > 3 years' imprisonment, or
preventive suspension in disciplinary proceedings. -/
def suspendeMandato (pronunciaOuJulgamento doloso noExercicio : Bool) (penaMaxAnos : Nat)
    (suspensaoPreventiva : Bool) : Bool :=
  (pronunciaOuJulgamento && doloso && (noExercicio || 3 < penaMaxAnos)) || suspensaoPreventiva

/-- Source: Lei 68/2019 [decreto] art. 32 n.ºs 10 – 11 (vigor 1900-01-01). Temporary suspension for illness or
parental leave "por período não superior a 180 dias"; prolongation beyond that equals definitive impediment. -/
def suspensaoTemporariaOk (dias : Nat) : Bool := dias ≤ 180
def impedimentoDefinitivoPorSuspensao (dias : Nat) : Bool := 180 < dias

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 8 (vigor 1900-01-01). Loss of mandate: renúncia, definitive
impediment, unjustified absence from 3 consecutive or 5 interpolated meetings, sanction implying removal. -/
def perdeMandato (renuncia impedimentoDefinitivo : Bool) (faltasConsecutivas faltasInterpoladas : Nat)
    (sancaoAfastamento : Bool) : Bool :=
  renuncia || impedimentoDefinitivo || 3 ≤ faltasConsecutivas || 5 ≤ faltasInterpoladas || sancaoAfastamento

/-- Source: Lei 68/2019 [decreto] art. 32 n.º 13 (vigor 1900-01-01). The mandate of AR-elected vogais lapses at
the first meeting of the newly elected AR; that of Government-designated vogais at the investiture of a new
justice minister (who must confirm them or designate anew). -/
inductive Origem | ar | governo | magistrados
  deriving DecidableEq, Repr
def caduca (o : Origem) (primeiraReuniaoNovaAR posseNovoMinistro : Bool) : Bool :=
  match o with
  | .ar => primeiraReuniaoNovaAR
  | .governo => posseNovoMinistro
  | .magistrados => false

theorem max_consecutive_elected_months (k : Nat) (h : elegivelMandato k = true) :
    (k + 1) * mandatoMeses ≤ 72 := by
  simp [elegivelMandato, mandatoMeses] at *; omega

theorem long_suspension_loses (d : Nat) (h : 180 < d) (f1 f2 : Nat) (r s : Bool) :
    perdeMandato r (impedimentoDefinitivoPorSuspensao d) f1 f2 s = true := by
  simp [perdeMandato, impedimentoDefinitivoPorSuspensao, h]

theorem chamar_vacatura_iff (a b c : Bool) :
    chamar a b c = .vacatura ↔ a = false ∧ b = false ∧ c = false := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## Art. 33: functioning -/

inductive Orgao | plenario | disciplinar | merito | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Minimum presence: 13 for the plenary,
7 for the disciplinary and merit sections, 3 for the permanent section. -/
def quorum : Orgao → Nat
  | .plenario => 13
  | .disciplinar | .merito => 7
  | .permanente => 3

def deliberacaoValida (o : Orgao) (presentes : Nat) : Bool := quorum o ≤ presentes

/-- Source: Lei 68/2019 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Plenary: ordinarily once a month;
extraordinarily when called by the PGR on his own initiative or at the request of at least seven members. -/
def extraordinariaConvocada (iniciativaPGR : Bool) (requerentes : Nat) : Bool := iniciativaPGR || 7 ≤ requerentes

/-- Source: Lei 68/2019 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Plurality of votes, the PGR having a
casting vote: approved iff more votes in favour, or a tie with the PGR in favour. -/
def aprovada (favor contra : Nat) (pgrFavor : Bool) : Bool :=
  contra < favor || (favor == contra && pgrFavor)

/-- Source: Lei 68/2019 [decreto] art. 33 n.ºs 6 – 7 (vigor 1900-01-01). PGRs regionais and elected magistrates
do not take part in deliberations on their immediate superiors or subordinates; in the disciplinary and merit
sections an impeded member is replaced when quorum would otherwise fail. Effective presence: -/
def presencaEfetiva (o : Orgao) (presentes impedidos substitutos : Nat) : Nat :=
  match o with
  | .disciplinar | .merito => presentes - impedidos + min impedidos substitutos
  | _ => presentes - impedidos

theorem seven_eq_third : requerimentoTercoOk pgrRegionais 7 = true ∧ requerimentoTercoOk pgrRegionais 6 = false := by
  decide

theorem permanente_blocked (s : Nat) : deliberacaoValida .permanente (presencaEfetiva .permanente 5 3 s) = false := by
  simp [deliberacaoValida, presencaEfetiva, quorum]

/-! ## Art. 34: sections -/

/-- Source: Lei 68/2019 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Permanent section: PGR + 4 vogais designated
by the plenary for 3 years, renewable once. -/
def membrosPermanente : Nat := 1 + 4
def designacaoPermanenteOk (mandatosAnteriores : Nat) : Bool := mandatosAnteriores ≤ 1

/-- Source: Lei 68/2019 [decreto] art. 34 n.º 6 (vigor 1900-01-01). Disciplinary section: PGR; five of the
members of art. 22 b) and d) in proportion to their representation; the PGA of 22 c); three of the 22 e)
personalities (18-month periods); one of the 22 f) personalities by lot (18-month rotation). -/
def membrosDisciplinar : Nat := 1 + 5 + 1 + 3 + 1
def periodoRotativoMeses : Nat := 18

/-- Proportional split (art. 34 n.º 6 a)) of 5 seats between the `nPGR` regional PGRs and the 6 procuradores. -/
def quotaProporcional (seats grupo total : Nat) : Nat := seats * grupo / total

theorem disciplinar_proportional_exact :
    quotaProporcional 5 pgrRegionais (pgrRegionais + 6) = 2 ∧ quotaProporcional 5 6 (pgrRegionais + 6) = 3 ∧
    5 * pgrRegionais % (pgrRegionais + 6) = 0 := by decide

theorem quorums_majority :
    2 * quorum .plenario > membrosCSMP pgrRegionais ∧
    2 * quorum .disciplinar > membrosDisciplinar ∧
    2 * quorum .permanente > membrosPermanente := by decide

/-- For any number of regional PGRs, the plenary quorum of 13 is an absolute majority iff nPGR ≤ 10. -/
theorem plenario_majority_iff (n : Nat) : 2 * quorum .plenario > membrosCSMP n ↔ n ≤ 10 := by
  simp [quorum, membrosCSMP]; omega

/-! ## Art. 46: opinions of the Conselho Consultivo -/

/-- Source: Lei 68/2019 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Opinions within 60 days, unless their
complexity makes a longer period indispensable and the probable delay was communicated in advance. -/
def parecerTempestivo (dias : Nat) (complexidadeIndispensavel comunicadoPreviamente : Bool) : Bool :=
  dias ≤ 60 || (complexidadeIndispensavel && comunicadoPreviamente)

/-- Source: Lei 68/2019 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Urgent requests have priority: order key
(urgent first, then by arrival). -/
def prioridade (urgente : Bool) (chegada : Nat) : Nat × Nat := (if urgente then 0 else 1, chegada)

/-! ## Art. 58: DCIAP -/

/-- Crime catalogue of art. 58 n.º 1 a) – n). -/
inductive Crime
  | dih | terrorismo | segurancaEstado | segurancaEstadoEleitoral | traficoPessoas | estupefacientesIntl
  | armasIntl | branqueamento | corrupcao | prevaricacao | administracaoDanosa | fraudeSubsidio
  | ecoFinOrganizada | ecoFinInternacional | mercadoValores | cibercrime | outro
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 58 n.º 1 (vigor 2026-03-29). Crimes whose investigation the DCIAP
coordinates; crimes against State security except electoral crimes (c)); prevaricação only if punishable with
> 2 years (h)). -/
def coordena : Crime → Nat → Bool
  | .segurancaEstadoEleitoral, _ => false
  | .prevaricacao, pena => 2 < pena
  | .outro, _ => false
  | _, _ => true

/-- Source: Lei 68/2019 [decreto] art. 58 n.º 4 (vigor 2026-03-29). Prevention actions: g) – l) of n.º 1. -/
def prevencao : Crime → Nat → Bool
  | .branqueamento, _ | .corrupcao, _ | .administracaoDanosa, _ | .fraudeSubsidio, _
  | .ecoFinOrganizada, _ | .ecoFinInternacional, _ => true
  | .prevaricacao, pena => 2 < pena
  | _, _ => false

/-- Source: Lei 68/2019 [decreto] art. 58 n.ºs 2 – 3 (vigor 2026-03-29). The DCIAP directs the inquiry itself
(n.º 2) for a n.º 1 crime of special relevance occurring in comarcas of different procuradorias-gerais
regionais, or (n.º 3) after a PGR despacho, for a crime of manifest gravity whose complexity or territorial
dispersion justifies concentrated direction. -/
def dirigeInquerito (c : Crime) (pena : Nat) (especialRelevancia variasPGR : Bool)
    (despachoPGR manifestaGravidade complexidadeOuDispersao : Bool) : Bool :=
  (coordena c pena && especialRelevancia && variasPGR) ||
  (despachoPGR && manifestaGravidade && complexidadeOuDispersao)

theorem prevencao_sub_coordena (c : Crime) (p : Nat) (h : prevencao c p = true) : coordena c p = true := by
  cases c <;> simp_all [prevencao, coordena]

/-- n.º 3 is not limited to the catalogue: a crime outside n.º 1 can be taken by the DCIAP. -/
theorem n3_outside_catalogue : dirigeInquerito .outro 0 false false true true true = true := by decide

/-! ## Arts. 60, 64: comissão de serviço -/

/-- Source: Lei 68/2019 [decreto] art. 60 n.ºs 4 – 5 (vigor 1900-01-01). Technical consultants and police
officers at the DCIAP serve in comissão de serviço for 3 years, renewable, subject to authorisation of the
tutela after hearing the body concerned. Month at which the current term ends. -/
def termoComissaoDCIAP (inicio renovacoes : Nat) : Nat := inicio + 36 * (renovacoes + 1)
def disponibilidadeDCIAP (autorizacaoTutela : Bool) : Bool := autorizacaoTutela

/-- Source: Lei 68/2019 [decreto] art. 64 n.ºs 3 – 5 (vigor 1900-01-01). Specialists of the núcleo de assessoria
técnica: comissão de serviço of 3 years, renewable; exceptionally (special complexity of a case) mobility or
cedência de interesse público; availability depends on authorisation of the tutela. -/
inductive RegimeNAT | comissao | mobilidadeOuCedencia
  deriving DecidableEq, Repr
def regimeNAT (excecionalComplexidade : Bool) : RegimeNAT :=
  if excecionalComplexidade then .mobilidadeOuCedencia else .comissao
def termoComissaoNAT (inicio renovacoes : Nat) : Nat := inicio + 36 * (renovacoes + 1)

/-! ## Art. 77: reafetação -/

/-- Source: Lei 68/2019 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Reassignment by the CSMP requires prior
hearing, the same comarca, and a place no more than 60 km away. -/
def reafetacaoAdmissivel (decididaCSMP ouvido mesmaComarca : Bool) (km : Nat) : Bool :=
  decididaCSMP && ouvido && mesmaComarca && km ≤ 60

/-- Source: Lei 68/2019 [decreto] art. 77 n.º 3 (vigor 1900-01-01). It ends with the next movement and cannot be
renewed for the same magistrate without consent before three years (months since the previous one). -/
def renovacaoAdmissivel (acordo : Bool) (mesesDesdeAnterior : Nat) : Bool := acordo || 36 ≤ mesesDesdeAnterior

/-! ## Art. 81: substitutions -/

/-- Source: Lei 68/2019 [decreto] art. 81 n.º 2 (vigor 1900-01-01). For absences or impediments over 15 days the
coordinator may use art. 76 n.º 2 a) – c) (reafetação, afetação de processos, acumulação). -/
def podeUsarMobilidade (diasFalta : Nat) : Bool := 15 < diasFalta

/-- Source: Lei 68/2019 [decreto] art. 81 n.ºs 1, 3 (vigor 1900-01-01). Substitute: where two or more
magistrates serve in the procuradoria / department they substitute each other; otherwise a magistrate of the
same comarca, preferably of the same specialisation. -/
inductive Substituto | reciproco | mesmaComarcaEspecializacao | mesmaComarca
  deriving DecidableEq, Repr
def substituto (doisOuMais haMesmaEspecializacao : Bool) : Substituto :=
  if doisOuMais then .reciproco
  else if haMesmaEspecializacao then .mesmaComarcaEspecializacao else .mesmaComarca

/-! ## Art. 109: impediments -/

inductive Linha | reta | colateral
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 109 a) – c) (vigor 1900-01-01). The tie: marriage or união de facto, or
kinship / affinity in any degree of the straight line or up to the 2.º grau of the collateral line. -/
def vinculoImpeditivo (casamentoOuUniao : Bool) (parentesco : Option (Linha × Nat)) : Bool :=
  casamentoOuUniao ||
  match parentesco with
  | some (.reta, _) => true
  | some (.colateral, g) => g ≤ 2
  | none => false

/-- Source: Lei 68/2019 [decreto] art. 109 d) (vigor 1900-01-01). Not in procuradorias covering a concelho where
in the last five years the magistrate practised as advogado / defensor or had an office as advogado,
solicitador, agente de execução or administrador judicial (months since that activity ended). -/
def impedidoAdvocacia (exerceuNoConcelho : Bool) (mesesDesdeFim : Nat) : Bool :=
  exerceuNoConcelho && mesesDesdeFim < 60

theorem irmaos_impedidos : vinculoImpeditivo false (some (.colateral, 2)) = true := by decide
theorem tio_nao_impedido : vinculoImpeditivo false (some (.colateral, 3)) = false := by decide

/-! ## Art. 112: detention and coercive measures -/

/-- Source: Lei 68/2019 [decreto] art. 112 n.º 1 (vigor 1900-01-01). Detention only on a judge's warrant, save in
flagrante delicto for a crime punishable with maximum imprisonment > 3 years. -/
def detencaoPermitida (mandadoJuiz flagrante : Bool) (penaMax : Nat) : Bool :=
  mandadoJuiz || (flagrante && 3 < penaMax)

/-- Source: Lei 68/2019 [decreto] art. 112 n.º 2 (vigor 1900-01-01). Custodial coercive measures only after the
despacho setting the trial date, save for an intentional crime with maximum > 5 years. -/
def coacaoPrivativaPermitida (diaJulgamentoDesignado doloso : Bool) (penaMax : Nat) : Bool :=
  diaJulgamentoDesignado || (doloso && 5 < penaMax)

/-- Source: Lei 68/2019 [decreto] art. 112 n.º 5 (vigor 1900-01-01). A search of the magistrate's domicile is
null unless presided by the competent judge, who warns the CSMP in advance. -/
def buscaValida (presididaJuiz : Bool) : Bool := presididaJuiz

theorem detido_sem_coacao :
    detencaoPermitida false true 4 = true ∧ coacaoPrivativaPermitida false true 4 = false := by decide

theorem coacao_without_judgment_imp_flagrant_detention (p : Nat) (h : coacaoPrivativaPermitida false true p = true) :
    detencaoPermitida false true p = true := by
  simp [coacaoPrivativaPermitida, detencaoPermitida] at *; omega

/-! ## Arts. 124, 127: unpaid leave and holidays -/

/-- Source: Lei 68/2019 [decreto] art. 124 (vigor 1900-01-01). Duration limits of the modalities
(whole months and the days beyond them): a) "até um ano"; e) "superior a um ano e inferior a 15
anos" (reusing `EMP.longaDuracaoOk`); b) – d) have no limit in this article. -/
def duracaoModalidadeOk : Licenca → Nat → Nat → Bool
  | .ateUmAno, m, d => !Law.Justica.Magistrados.maisDeMeses 12 m d
  | .longaDuracao, m, d => Law.Justica.Magistrados.EMP.longaDuracaoOk m d
  | _, _, _ => true

/-- A leave of one year and ten days is a long-duration leave and no longer one «até um ano». -/
example : duracaoModalidadeOk .ateUmAno 12 10 = false ∧
    duracaoModalidadeOk .longaDuracao 12 10 = true := by decide

theorem licenca_a_e_disjoint (m d : Nat) :
    ¬ (duracaoModalidadeOk .ateUmAno m d = true ∧
      duracaoModalidadeOk .longaDuracao m d = true) := by
  cases h : Law.Justica.Magistrados.maisDeMeses 12 m d <;>
    simp [duracaoModalidadeOk, Law.Justica.Magistrados.EMP.longaDuracaoOk, h]

theorem licenca_15_none (m d : Nat) (h : 180 ≤ m) :
    duracaoModalidadeOk .ateUmAno m d = false ∧ duracaoModalidadeOk .longaDuracao m d = false := by
  have h1 : 12 < m := by omega
  have h2 : ¬ m < 180 := by omega
  simp [duracaoModalidadeOk, Law.Justica.Magistrados.EMP.longaDuracaoOk,
    Law.Justica.Magistrados.maisDeMeses, h1, h2]

/-- Holiday regime after leave. -/
inductive Regime127 | mesmoAno | doisAnos | formacao | longa
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 127 n.ºs 1, 2, 3 – 5, 7 (vigor 1900-01-01). Which regime applies, given
the modality, the civil years of start and end and the granted duration in months. Formação → n.ºs 3 – 4; long
leave → n.ºs 5 – 6; c) / d) of ≥ 2 years → n.ºs 5 – 6; otherwise same year → n.º 1, else n.º 2. -/
def regime127 (l : Licenca) (anoInicio anoFim meses : Nat) : Regime127 :=
  match l with
  | .formacao => .formacao
  | .longaDuracao => .longa
  | .orgInternacional | .conjuge =>
      if 24 ≤ meses then .longa else if anoInicio == anoFim then .mesmoAno else .doisAnos
  | .ateUmAno => if anoInicio == anoFim then .mesmoAno else .doisAnos

/-- Literal reading of n.º 7: every c) / d) leave under 2 years goes to n.º 2. -/
def regime127_literal (l : Licenca) (anoInicio anoFim meses : Nat) : Regime127 :=
  match l with
  | .orgInternacional | .conjuge => if 24 ≤ meses then .longa else .doisAnos
  | _ => regime127 l anoInicio anoFim meses

theorem readings127_differ (l : Licenca) (a b m : Nat) :
    regime127 l a b m ≠ regime127_literal l a b m ↔
      (l = .orgInternacional ∨ l = .conjuge) ∧ m < 24 ∧ a = b := by
  cases l <;> simp [regime127, regime127_literal] <;>
    (by_cases h1 : 24 ≤ m <;> by_cases h2 : a = b <;> simp [h1, h2] <;> omega)

/-- Source: Lei 68/2019 [decreto] art. 127 n.ºs 1, 2, 4 (vigor 1900-01-01). Holidays "proporcional ao tempo de
serviço prestado": full entitlement `base` (days) scaled by days served over the days of the year (floor). -/
def feriasProporcionais (base servido diasAno : Nat) : Nat := base * servido / diasAno

/-- Source: Lei 68/2019 [decreto] art. 127 n.ºs 3, 5 (vigor 1900-01-01). If the holidays could not be taken
before a formação or long-duration leave, the corresponding pay and subsidy are due within the 60 days after
the start of the leave. -/
def pagamentoTempestivo (diasAposInicio : Nat) : Bool := diasAposInicio ≤ 60

theorem ferias_prop_le (b s n : Nat) (h : s ≤ n) : feriasProporcionais b s n ≤ b := by
  unfold feriasProporcionais
  have : b * s ≤ b * n := Nat.mul_le_mul_left b h
  exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm n b]; exact this)

/-! ## Art. 134: representation allowance -/

inductive Cargo | pgr | vicePGR | pgRegional | diretorDCIAP | diretorDCECID | diretorDIAPRegional
  | coordenadorComarca | outro
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 134 n.ºs 1 – 2 (vigor 1900-01-01). Allowance rate (milli-percent):
PGR 20 %; Vice-PGR, PGRs regionais, director of DCIAP, directors of the contencioso do Estado / interesses
coletivos e difusos departments and of the regional DIAPs, and coordinators of comarca / administrative-fiscal
procuradorias 10 %. -/
def taxaRepresentacao : Cargo → Rate
  | .pgr => 20000
  | .outro => 0
  | _ => 10000

/-- Allowance in cents (exact quotient by 100 000; the statute gives no rounding). -/
def subsidioRepresentacao (c : Cargo) (vencimento : Cents) : Int := scaled vencimento (taxaRepresentacao c) / 100000

/-! ## Art. 136: accumulation and substitution -/

/-- Source: Lei 68/2019 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Pay is due for accumulation / substitution
lasting more than 30 consecutive days or 90 interpolated days in the same judicial year. -/
def remuneracaoDevida (diasSeguidos diasInterpolados : Nat) : Bool := 30 < diasSeguidos || 90 < diasInterpolados

/-- Source: Lei 68/2019 [decreto] art. 136 n.º 2 (vigor 1900-01-01). The amount fixed by the minister lies
between one fifth and the whole of the remuneration of the post concerned. -/
def montanteOk (remuneracaoLugar montante : Nat) : Bool :=
  remuneracaoLugar ≤ 5 * montante && montante ≤ remuneracaoLugar

theorem montante_frame_nonempty (r : Nat) : montanteOk r r = true := by
  simp [montanteOk]; omega

/-! ## Art. 144: classification while in comissão -/

/-- Source: Lei 68/2019 [decreto] art. 144 n.ºs 1 – 3 (vigor 1900-01-01). Magistrates in a comissão de serviço not
counted as MP function are not classified, and after it ends can only be classified once two years have
passed (`mesesDesdeCessacao = none` while still in comissão); meanwhile the last classification counts as
updated. -/
def classificavel (comissaoNaoMP : Bool) (mesesDesdeCessacao : Option Nat) : Bool :=
  if !comissaoNaoMP then true
  else match mesesDesdeCessacao with
    | none => false
    | some k => 24 ≤ k

/-! ## Art. 146: entry requirements -/

/-- Academic route of art. 146 c). -/
inductive Via
  | licenciatura5anos                     -- i)
  | bolonhaMaisMestradoCurricular         -- ii)
  | bolonhaMaisExperiencia (meses : Nat)  -- iii) effective forensic / related experience
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 146 c) (vigor 2025-07-25). Route iii) needs experience "de duração
efetiva não inferior a cinco anos". -/
def viaOk : Via → Bool
  | .licenciatura5anos | .bolonhaMaisMestradoCurricular => true
  | .bolonhaMaisExperiencia m => 60 ≤ m
  | .nenhuma => false

/-- Source: Lei 68/2019 [decreto] art. 146 (vigor 2025-07-25). All of a) – e) are cumulative. -/
def ingressoOk (portugues direitosCivisPoliticos : Bool) (v : Via)
    (formacaoAproveitamento requisitosFuncaoPublica : Bool) : Bool :=
  portugues && direitosCivisPoliticos && viaOk v && formacaoAproveitamento && requisitosFuncaoPublica

end Law.Acts.Lei_68_2019.P019
