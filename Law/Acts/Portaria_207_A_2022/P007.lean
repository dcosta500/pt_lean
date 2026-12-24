import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 207-A/2022 (Regulamento eleitoral dos representantes dos beneficiários no CGS da ADSE), part 7

## Articles formalized
Anexo: 4 (comissão eleitoral: start and end of functions, convocation, quorum, simple majority,
casting vote), 5 (caderno eleitoral: who is on it, consultation by 80 days before, final caderno
by 60 days before), 6 (reclamações: consultation period of at least 15 days, decision within 2
days, no appeal), 7 (marcação: in August, working day, at least 90 days ahead, number of e-voting
days), 8 (listas: 4 + 4 candidates, 40 % gender threshold, 100 proponents, filing 60 days before,
one list per subscriber, the documents of n.º 3), 10 (admissão: 7-day verification, 3-day remedy,
2-day admission, insanable grounds, 2 + 2-day reclamação), 11 (publication within 2 days,
communication channel per beneficiary), 12 (campanha 15-30 days ending at 0 h of the eve, two
communications per list, 2-day lead, none after e-voting starts), 13 (who votes, one vote per
beneficiary, e-voting up to 4 days, voting hours), 15 (secções de voto: at least one per place,
three members designated by 15 days before, one representative per list indicated by 5 days
before), 17 (voto por correspondência: request by 15 days before, late notice within 2 days,
mailing by 12 days before, annulment rules, receipt by the eve), 21 (impugnação: 5 days,
remittance in 2 days, decision in 7 days), 22 (proclamation and publication of results), 23
(counting of the periods, `termoPrazo`). Triaged: none.

## Modelling choices and readings
* Days are `Nat` day numbers (e.g. `Date.toDays`). Periods are counted by art. 23: «Os prazos
  previstos no presente Regulamento são contínuos, não se suspendendo aos sábados, domingos e
  feriados» (n.º 1) and «Quando o prazo para a prática do ato termine a um sábado, domingo ou
  feriado, transfere-se o seu termo para o primeiro dia útil seguinte» (n.º 2).
* "No prazo de k dias" after an event on day `e` ends on `termoPrazo C e k`: day `e + k` or, if it
  is a Saturday, Sunday or holiday of the calendar `C` (input), the next working day. The day of the
  event is out (read from art. 279 b) of the Código Civil, since the Regulamento does not say so). A
  period counted from the end of another runs from the moved end.
* "Até N dias antes de D" is `t + N ≤ D`, counted back from the election, and is read as not moving:
  a later end would leave fewer than N days for what comes next. The alternative is that n.º 2 also
  moves these ends. For the filing of the lists, where being late means refusal, both are given
  (`prazoEntrega`, `prazoEntregaTransferido`), and they differ (`leituras_prazo_entrega_diferem`).
  The alternative also reaches the request to vote by post, where being late loses a right too («sob
  pena de não poder exercer o direito de voto por esta via», 17 n.º 2); there only the first reading
  is encoded. The receipt of the postal vote «até ao dia anterior ao da eleição» (17 n.º 7) cannot
  move in either: for an election on a Monday, its end would pass to the day of the election itself.
  The «antecedência mínima» of arts. 7 n.º 1 and 12 n.º 3 is counted in the same way.
* The five days of art. 4 n.º 1 are when the commission takes up its functions, and the 15 to 30
  days of art. 12 n.º 1 are how long the campaign lasts. They are not periods for an act, and do not
  move.
* 4 n.º 1 «em funções após cinco dias contados da marcação»: read as from day `M + 6` (after the five days `M+1..M+5`);
  4 n.º 7: functions end on the day of proclamation (inclusive).
* 4 n.º 4 «maioria simples dos votos dos membros presentes»: more votes in favour than against; a tie is broken by the
  president (n.º 5), whose vote is an input.
* 8 n.º 3 c) «limiar mínimo de representação equilibrada de 40 % de pessoas de cada sexo» is read two ways: per
  sub-list (4 effective, 4 substitutes) or over the 8 ordered names. `paridade_efetivos_por_sublista` /
  `paridade_lista_total`: both force exact parity (2/2, resp. 4/4); `leituras_genero_diferem`: only the per-sub-list
  reading rejects 3 + 1 effective / 1 + 3 substitutes.
* 6 n.º 1: the consultation lasts at least 15 days. If its last day is a Saturday, Sunday or
  holiday, the time to complain ends on the next working day, and the two days for the decision
  (n.º 2) and the final caderno (5 n.º 5) come after it.
* 10: if no irregularity is notified, admission is read as due at the end of the 7-day verification; otherwise within
  2 days after the 3-day remedy period. Refused lists are notified "de imediato" (same day), reclaim within 2 days, and
  the commission decides within 2 days. Promulgation itself (n.º 6) has no deadline.
* 13 n.º 6-7 b): the e-voting days run up to and including election day, so `D - primeiroDia + 1 ≤ 4`; times are
  minutes (`dia * 1440 + minutos`), the end hour exclusive. 13 n.º 5 («Não é considerada uma segunda tentativa de
  voto») is read as: only a voter's first vote counts (`votosEfetivos`).
* Judgement calls (fundamentação, "devidamente credenciado", "conformidade" of documents) are `Bool` inputs.

## Notes (not findings)
* Campaign (12 n.º 1): if the campaign is the whole interval from promulgation to 0 h of the eve,
  the 30-day maximum can only be met by promulgating no earlier than 31 days before the election
  (`campanha_intervalo_total_excede`). On the latest art. 10 schedule the lists are decided 44 days
  before, or later by the days that art. 23 n.º 2 moves the five ends (`prazo_listas_max`; 37 days
  before in the example `listas_2026_37_dias_antes`), so promulgation would have to be held back.
  Art. 3 n.º 1 c) (read from the DB) gives the commission the power to «Fixar o período da campanha
  eleitoral», which supports the reading that the commission fixes a 15-30 day window inside that
  interval (`campanha_janela_possivel`).
* 5 n.º 5 releases the final caderno once «decorrido o prazo de reclamações», not after the 2-day decisions of 6 n.º 2;
  read literally the final caderno may precede decisions (`caderno_final_antes_decisoes`). Harmless in practice.
* Timeline check: marking ≥ 90 days ahead, commission in functions 6 days after marking,
  consultation by D-80, 15-day reclamations, decisions and final caderno by D-60 fit together, also
  when the end of the reclamations moves, if the consultation opens on D-84
  (`calendario_caderno_viavel`).
* Marking in August with a 90-day lead puts every election on or after 30 October (`eleicao_nao_antes_30_outubro`).
* Art. 3 n.º 1 j) (read from the DB) has the commission send its parecer on an impugnação «ao conselho diretivo»,
  whereas 21 n.º 3 sends it, with the impugnação, «para decisão ao membro do Governo». Both can be complied with; the
  decision-maker is the Government member (21 n.º 2-4), which is what is formalized.
* 17 n.º 1 cites «alínea b) do n.º 2.º do artigo 11.º» (sic, "n.º 2.º"); 17 n.º 2 «criado para o feito» (sic).
  22 n.º 2 «da membro do Governo». Drafting slips without effect.

## Findings
None.

## Left out
Content of ballots (13 n.º 8-9), the electronic-vote platform, the content of the minutes and summary publication
(4 n.º 6), the opening of postal envelopes at the polling station (17 n.º 9-10, procedure only), newspaper choice.
-/

namespace Law.Acts.Portaria_207_A_2022.P007

open Law
open Law.Prazos (Cal pt roll roll_ge)

/-! ## Art. 23 — Contagem dos prazos -/

/-- Source: Portaria 207-A/2022 [anexo] art. 23 n.º 1, n.º 2 (vigor 1900-01-01). Last day of a
period of `dias` consecutive days for an act, moved to the next working day if it is a Saturday,
Sunday or holiday. -/
def termoPrazo (C : Cal) (evento dias : Nat) : Nat := roll C.biz (evento + dias)

theorem termoPrazo_ge (C : Cal) (evento dias : Nat) : evento + dias ≤ termoPrazo C evento dias :=
  roll_ge _ _

/-! ## Art. 4 — Comissão eleitoral -/

/-- Source: Portaria 207-A/2022 [anexo] art. 4 n.º 1, n.º 7 (vigor 1900-01-01). The commission is in functions from
the day after the fifth day counted from the marking until the proclamation of the results (inclusive). -/
def emFuncoes (marcacao : Nat) (proclamacao : Option Nat) (t : Nat) : Bool :=
  marcacao + 5 < t && (match proclamacao with | none => true | some p => t ≤ p)

/-- Source: Portaria 207-A/2022 [anexo] art. 4 n.º 2 (vigor 1900-01-01). A meeting is validly convened by the
president or by one third of the members. -/
def convocacaoValida (peloPresidente : Bool) (subscritores membros : Nat) : Bool :=
  peloPresidente || membros ≤ 3 * subscritores

/-- Source: Portaria 207-A/2022 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def quorum (presentes membros : Nat) : Bool := membros < 2 * presentes

/-- Source: Portaria 207-A/2022 [anexo] art. 4 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Outcome of a deliberation:
`none` without quorum; otherwise simple majority of the votes of those present, the president's vote deciding a tie. -/
def deliberacao (presentes membros favor contra : Nat) (presidenteAFavor : Bool) : Option Bool :=
  if quorum presentes membros then
    some (if contra < favor then true else if favor < contra then false else presidenteAFavor)
  else none

/-- With quorum every motion is decided one way or the other (the casting vote closes ties). -/
theorem deliberacao_sempre_decide (p n f c : Nat) (b : Bool) (h : quorum p n = true) :
    ∃ r, deliberacao p n f c b = some r := by
  simp [deliberacao, h]

/-- The casting vote matters only in a tie. -/
theorem voto_qualidade_so_empate (p n f c : Nat) (h : quorum p n = true) (hne : f ≠ c) :
    deliberacao p n f c true = deliberacao p n f c false := by
  simp only [deliberacao, h, if_true]
  by_cases h1 : c < f
  · simp [h1]
  · have : f < c := by omega
    simp [h1, this]

/-! ## Art. 5 and 6 — Caderno eleitoral and reclamações -/

/-- Source: Portaria 207-A/2022 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Only titular beneficiaries with a valid
registration in force on the day before the marking of the election are on the caderno. -/
def noCaderno (titular : Bool) (inscricaoValidaEm : Nat → Bool) (marcacao : Nat) : Bool :=
  titular && inscricaoValidaEm (marcacao - 1)

/-- Source: Portaria 207-A/2022 [anexo] art. 5 n.º 4, n.º 5; art. 6 n.º 1, n.º 2 (vigor 1900-01-01).
A schedule for the caderno: consultation opens (`abertura`) by 80 days before the election `D` and
lasts at least 15 days, until `fimReclamacoes`; decisions are due within 2 days; the final caderno
is released after the reclamation period and by 60 days before `D`. -/
structure CalendarioCaderno where
  abertura : Nat
  fimReclamacoes : Nat
  decisoes : Nat
  cadernoFinal : Nat

/-- Source: Portaria 207-A/2022 [anexo] art. 6 n.º 1, art. 23 n.º 2 (vigor 1900-01-01). Last day to
complain: the last day of the consultation or, if it is a Saturday, Sunday or holiday, the next
working day. -/
def CalendarioCaderno.termoReclamacoes (C : Cal) (c : CalendarioCaderno) : Nat :=
  roll C.biz c.fimReclamacoes

/-- Source: Portaria 207-A/2022 [anexo] art. 5 n.º 4, n.º 5; art. 6 n.º 1, n.º 2; art. 23 (vigor
1900-01-01). Validity of the caderno schedule against election day `D`. -/
def CalendarioCaderno.valido (C : Cal) (c : CalendarioCaderno) (D : Nat) : Prop :=
  c.abertura + 80 ≤ D ∧ c.abertura + 15 ≤ c.fimReclamacoes ∧
  c.termoReclamacoes C ≤ c.decisoes ∧ c.decisoes ≤ termoPrazo C (c.termoReclamacoes C) 2 ∧
  c.termoReclamacoes C < c.cadernoFinal ∧ c.cadernoFinal + 60 ≤ D

/-- Source: Portaria 207-A/2022 [anexo] art. 6 n.º 1, art. 23 n.º 2 (vigor 1900-01-01). A
reclamation is admissible if lodged by an interested beneficiary, on the ground of omission or undue
inclusion, during the consultation period, whose end `fim` may move. -/
def reclamacaoAdmissivel (C : Cal) (interessado omissaoOuInclusaoIndevida : Bool)
    (abertura fim t : Nat) : Bool :=
  interessado && omissaoOuInclusaoIndevida && abertura ≤ t && t ≤ roll C.biz fim

/-- Source: Portaria 207-A/2022 [anexo] art. 6 n.º 2 (vigor 1900-01-01). No appeal lies from the commission's
decision on a reclamation of the caderno. -/
def recursoDecisaoReclamacao : Bool := false

/-- Source: Portaria 207-A/2022 [anexo] art. 7 n.º 1 (vigor 1900-01-01); art. 4 n.º 1. Together with
the 90-day minimum lead of the marking, the caderno timeline is feasible, and the commission is
already in functions when the consultation opens, for every election day with a working day between
the 69th and the 61st day before it (`hC`). -/
theorem calendario_caderno_viavel (C : Cal) (M D : Nat) (h : M + 90 ≤ D)
    (hC : roll C.biz (D - 69) ≤ D - 61) :
    let termo := roll C.biz (D - 69)
    let c : CalendarioCaderno := ⟨D - 84, D - 69, termo, termo + 1⟩
    c.valido C D ∧ emFuncoes M none c.abertura = true := by
  have h2 := termoPrazo_ge C (roll C.biz (D - 69)) 2
  simp only [CalendarioCaderno.valido, CalendarioCaderno.termoReclamacoes, emFuncoes]
  refine ⟨by omega, ?_⟩
  simp
  omega

/-- 5 n.º 5 waits only for the end of the reclamation period: a valid schedule can release the final
caderno before the reclamation decisions (note, not a finding). Here the election is on 10 November
2026, the reclamations run from 18 August to 2 September, and the caderno comes out on the 3rd, with
decisions due on the 4th. -/
theorem caderno_final_antes_decisoes :
    let dia (m d : Nat) := (⟨2026, m, d⟩ : Date).toDays
    (⟨dia 8 18, dia 9 2, dia 9 4, dia 9 3⟩ : CalendarioCaderno).valido pt (dia 11 10) ∧
      dia 9 3 < dia 9 4 := by
  unfold CalendarioCaderno.valido
  decide +kernel

/-! ## Art. 7 — Marcação -/

/-- Source: Portaria 207-A/2022 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Marking: made in August of the election
year, for a working day at least 90 days later; the number of e-voting days is fixed with it (art. 13 n.º 6: up to 4). -/
def marcacaoValida (diaUtil : Date → Bool) (ano : Nat) (marcacao eleicao : Date) (diasVotoEletronico : Nat) : Prop :=
  marcacao.y = ano ∧ marcacao.m = 8 ∧ marcacao.valid = true ∧ eleicao.valid = true ∧
  diaUtil eleicao = true ∧ marcacao.toDays + 90 ≤ eleicao.toDays ∧
  1 ≤ diasVotoEletronico ∧ diasVotoEletronico ≤ 4

/-- An August marking with a 90-day lead never yields an election before 30 October of that year. -/
theorem eleicao_nao_antes_30_outubro (u : Date → Bool) (ano : Nat) (m e : Date) (k : Nat)
    (h : marcacaoValida u ano m e k) : (⟨ano, 10, 30⟩ : Date).toDays ≤ e.toDays := by
  obtain ⟨hy, hm, hv, -, -, hd, -⟩ := h
  have hd1 : 1 ≤ m.d := by
    simp [Date.valid, hm] at hv; omega
  have : (⟨ano, 10, 30⟩ : Date).toDays ≤ m.toDays + 90 := by
    obtain ⟨y, mm, d⟩ := m
    simp only at hy hm hd1
    subst hy hm
    simp [Date.toDays]
  omega

/-! ## Art. 8 — Listas -/

/-- Sex of a candidate, for the gender-balance threshold. -/
inductive Sexo | f | m deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 3 c) (vigor 1900-01-01). At least 40 % of the names are of each
sex. -/
def limiar40 (l : List Sexo) : Bool :=
  40 * l.length ≤ 100 * (l.filter (· == .f)).length &&
  40 * l.length ≤ 100 * (l.filter (· == .m)).length

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 3 c) (vigor 1900-01-01). Reading 1: ordered list of exactly
4 effective and 4 substitutes, the 40 % threshold met in each sub-list. -/
def composicaoPorSublista (efetivos suplentes : List Sexo) : Bool :=
  efetivos.length == 4 && suplentes.length == 4 && limiar40 efetivos && limiar40 suplentes

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 3 c) (vigor 1900-01-01). Reading 2: 4 + 4 names, the 40 %
threshold met over the whole list of 8. -/
def composicaoTotal (efetivos suplentes : List Sexo) : Bool :=
  efetivos.length == 4 && suplentes.length == 4 && limiar40 (efetivos ++ suplentes)

private def listas4 : List (List Sexo) :=
  let s := [Sexo.f, Sexo.m]
  s.flatMap fun a => s.flatMap fun b => s.flatMap fun c => s.map fun d => [a, b, c, d]

private theorem listas4_completo (l : List Sexo) (h : l.length = 4) : l ∈ listas4 := by
  match l, h with
  | [a, b, c, d], _ => cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- Under the per-sub-list reading, the four effective candidates must be exactly two of each sex. -/
theorem paridade_efetivos_por_sublista (e s : List Sexo) (h : composicaoPorSublista e s = true) :
    (e.filter (· == .f)).length = 2 := by
  simp only [composicaoPorSublista, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨he, -⟩, hl⟩, -⟩ := h
  have hm := listas4_completo e he
  have : ∀ l ∈ listas4, limiar40 l = true → (l.filter (· == .f)).length = 2 := by decide
  exact this e hm hl

/-- Under the whole-list reading, the eight names must be exactly four of each sex. -/
theorem paridade_lista_total (e s : List Sexo) (h : composicaoTotal e s = true) :
    ((e ++ s).filter (· == .f)).length = 4 := by
  simp only [composicaoTotal, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨he, hs⟩, hl⟩ := h
  have h1 := listas4_completo e he
  have h2 := listas4_completo s hs
  have : ∀ a ∈ listas4, ∀ b ∈ listas4, limiar40 (a ++ b) = true →
      ((a ++ b).filter (· == .f)).length = 4 := by decide
  exact this e h1 s h2 hl

/-- The readings differ: 3 women + 1 man effective, 1 woman + 3 men substitutes passes only the whole-list reading. -/
theorem leituras_genero_diferem :
    composicaoTotal [.f, .f, .f, .m] [.f, .m, .m, .m] = true ∧
    composicaoPorSublista [.f, .f, .f, .m] [.f, .m, .m, .m] = false := by decide

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 4 (vigor 1900-01-01). A titular beneficiary `b` subscribes more
than one list (prohibited). -/
def subscreveMaisDeUma (proponentesPorLista : List (List Nat)) (b : Nat) : Bool :=
  decide (1 < (proponentesPorLista.filter (·.contains b)).length)

/-- A candidacy file, as submitted and after any remedy. -/
structure Candidatura where
  /-- day the file reached the president of the commission -/
  entregue : Nat
  /-- proponents meeting 8 n.º 2 (titular, valid registration, contributions paid) and not on another list -/
  proponentesValidos : Nat
  efetivos : List Sexo
  suplentes : List Sexo
  /-- 8 n.º 2: members and mandatário are titular beneficiaries with valid registration and contributions paid -/
  membrosElegiveis : Bool
  /-- 8 n.º 3 b): mandatário + suplente, e-mail address, two acceptance terms -/
  mandatarios : Bool
  /-- 8 n.º 3 d)-g): acceptance terms, CVs, declarations of interests, programme with one-page A4 summary -/
  documentos : Bool
  /-- 8 n.º 5: file in pdf and proponents in Excel sent to the announced e-mail address -/
  formatoEnvio : Bool

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 1, art. 23 n.º 1 (vigor 1900-01-01). Last day to
file a candidacy for the election of day `D`, in the reading of the header: 60 days before, with no
move. -/
def prazoEntrega (D : Nat) : Nat := D - 60

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 1, art. 23 n.º 2 (vigor 1900-01-01). The other
reading: this end also moves to the next working day. -/
def prazoEntregaTransferido (C : Cal) (D : Nat) : Nat := roll C.biz (D - 60)

/-- For an election on Wednesday 4 November 2026 the 60th day before is Saturday 5 September: a list
filed on Monday the 7th is late in one reading and in time in the other. -/
theorem leituras_prazo_entrega_diferem :
    prazoEntrega (⟨2026, 11, 4⟩ : Date).toDays = (⟨2026, 9, 5⟩ : Date).toDays ∧
      prazoEntregaTransferido pt (⟨2026, 11, 4⟩ : Date).toDays = (⟨2026, 9, 7⟩ : Date).toDays := by
  decide +kernel

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 1, n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). Conformity of a
candidacy: filed by 60 days before election day `D`, at least 100 valid proponents, 4 + 4 candidates meeting the
40 % threshold (per-sub-list reading), eligible members, mandatários and documents. -/
def conformeArt8 (D : Nat) (c : Candidatura) : Bool :=
  decide (c.entregue + 60 ≤ D) && decide (100 ≤ c.proponentesValidos) &&
  composicaoPorSublista c.efetivos c.suplentes && c.membrosElegiveis && c.mandatarios && c.documentos &&
  c.formatoEnvio

/-- Source: Portaria 207-A/2022 [anexo] art. 8 n.º 6 (vigor 1900-01-01). A candidacy is excluded if the mandatário,
when asked, does not produce the original file. -/
def excluidaPorFaltaOriginal (solicitado apresentado : Bool) : Bool := solicitado && !apresentado

/-! ## Art. 10 — Admissão -/

/-- Source: Portaria 207-A/2022 [anexo] art. 10 n.º 2, n.º 3, n.º 4; art. 23 (vigor 1900-01-01).
Admission decision. The proponents requirement (8 n.º 3 a)) and lateness are insanable; any other
irregularity, if notified on `notificacao`, must be remedied within 3 days (`suprida`), otherwise
the list is refused; the file as finally remedied must conform to art. 8. -/
def admitida (C : Cal) (D : Nat) (c : Candidatura) (notificacao suprida : Option Nat) : Bool :=
  decide (c.entregue + 60 ≤ D) && decide (100 ≤ c.proponentesValidos) &&
  (match notificacao with
   | none => true
   | some n => match suprida with
     | some s => decide (n ≤ s) && decide (s ≤ termoPrazo C n 3)
     | none => false) &&
  conformeArt8 D c

/-- Fewer than 100 valid proponents can never be remedied. -/
theorem proponentes_insanavel (C : Cal) (D : Nat) (c : Candidatura) (n s : Option Nat)
    (h : c.proponentesValidos < 100) : admitida C D c n s = false := by
  simp [admitida]; omega

/-- Source: Portaria 207-A/2022 [anexo] art. 10 n.º 1, n.º 2, n.º 3, n.º 5; art. 23 (vigor
1900-01-01). Latest day by which the lists are decided, from the end `T` of the filing period: 7
days to verify; if an irregularity is notified, 3 to remedy and 2 to admit; if a list is refused
(notified at once), 2 to reclaim and 2 to decide. -/
def prazoDecisaoListas (C : Cal) (T : Nat) (notificacao : Option Nat) (houveRecusa : Bool) : Nat :=
  let adm := match notificacao with
    | none => termoPrazo C T 7
    | some n => termoPrazo C (termoPrazo C n 3) 2
  if houveRecusa then termoPrazo C (termoPrazo C adm 2) 2 else adm

/-- If no end moves by more than `k` days, on the longest art. 10 schedule the lists are decided at
most `16 + 5 * k` days after the filing deadline: `44 - 5 * k` days before the election. -/
theorem prazo_listas_max (C : Cal) (k : Nat) (hC : ∀ z, roll C.biz z ≤ z + k) (D T n : Nat)
    (hT : T + 60 = D) (hn : n ≤ termoPrazo C T 7) (r : Bool) :
    prazoDecisaoListas C T (some n) r + 44 ≤ D + 5 * k ∧
      prazoDecisaoListas C T none r + 44 ≤ D + 5 * k := by
  have hP (e d : Nat) : termoPrazo C e d ≤ e + d + k := hC (e + d)
  have h7 := hP T 7
  have h3 := hP n 3
  have h2 := hP (termoPrazo C n 3) 2
  have a1 := hP (termoPrazo C (termoPrazo C n 3) 2) 2
  have a2 := hP (termoPrazo C (termoPrazo C (termoPrazo C n 3) 2) 2) 2
  have b1 := hP (termoPrazo C T 7) 2
  have b2 := hP (termoPrazo C (termoPrazo C T 7) 2) 2
  cases r <;> simp [prazoDecisaoListas] <;> omega

/-- For the election of Wednesday 18 November 2026 the filing period ends on 19 September. With an
irregularity notified on the last day (28 September) and a refusal, the lists are decided on 12
October, 37 days before. -/
theorem listas_2026_37_dias_antes :
    let dia (m d : Nat) := (⟨2026, m, d⟩ : Date).toDays
    dia 9 19 + 60 = dia 11 18 ∧ termoPrazo pt (dia 9 19) 7 = dia 9 28 ∧
      prazoDecisaoListas pt (dia 9 19) (some (dia 9 28)) true = dia 10 12 ∧
      dia 10 12 + 37 = dia 11 18 := by
  decide +kernel

/-! ## Art. 11 — Publicidade -/

/-- Source: Portaria 207-A/2022 [anexo] art. 11 n.º 1, art. 23 (vigor 1900-01-01). Electoral
information is published on the ADSE website within two days of being available. -/
def publicacaoTempestiva (C : Cal) (disponivel publicado : Nat) : Bool :=
  disponivel ≤ publicado && publicado ≤ termoPrazo C disponivel 2

/-- Individual communication channel after admission of the lists. -/
inductive Canal | correioEletronico | carta deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2022 [anexo] art. 11 n.º 2 a), b) (vigor 1900-01-01). Beneficiaries reachable by e-mail
are informed by e-mail; the others by letter, which also carries the programme summaries and the postal-vote form
(in addition, one publication in two national daily newspapers, n.º 2 c)). -/
def canal (temCorreioEletronico : Bool) : Canal :=
  if temCorreioEletronico then .correioEletronico else .carta

/-- Source: Portaria 207-A/2022 [anexo] art. 11 n.º 2 b) (vigor 1900-01-01). Whether the postal-vote form is sent
with the individual communication. -/
def recebeImpressoCorrespondencia (temCorreioEletronico : Bool) : Bool := canal temCorreioEletronico == .carta

/-! ## Art. 12 — Campanha -/

/-- Source: Portaria 207-A/2022 [anexo] art. 12 n.º 1, n.º 5 (vigor 1900-01-01). Reading "whole interval": the
campaign runs from promulgation day `P` until 0 h of the eve of election day `D` and must last 15 to 30 days. -/
def campanhaIntervaloTotalValida (P D : Nat) : Bool := P + 15 + 1 ≤ D && D ≤ P + 30 + 1

/-- Source: Portaria 207-A/2022 [anexo] art. 12 n.º 1, n.º 5 (vigor 1900-01-01); art. 3 n.º 1 c). Reading "window":
the commission fixes the start `inicio ≥ P`; the campaign ends at 0 h of the eve and lasts 15 to 30 days. -/
def campanhaJanelaValida (P inicio D : Nat) : Bool :=
  P ≤ inicio && inicio + 15 + 1 ≤ D && D ≤ inicio + 30 + 1

/-- Source: Portaria 207-A/2022 [anexo] art. 12 n.º 1, n.º 5 (vigor 1900-01-01). Campaign and propaganda actions
are allowed on day `t` iff `t` is in the fixed window and before the eve. -/
def campanhaAberta (inicio D t : Nat) : Bool := inicio ≤ t && t + 1 < D

/-- Under the whole-interval reading, promulgating 32 or more days before the election always
exceeds the 30-day maximum. -/
theorem campanha_intervalo_total_excede (P D : Nat) (h : P + 32 ≤ D) :
    campanhaIntervaloTotalValida P D = false := by
  simp [campanhaIntervaloTotalValida]; omega

/-- Under the window reading, any promulgation at least 16 days before the election admits a valid campaign. -/
theorem campanha_janela_possivel (P D : Nat) (h : P + 16 ≤ D) : ∃ i, campanhaJanelaValida P i D = true :=
  ⟨D - 16, by simp [campanhaJanelaValida]; omega⟩

/-- Source: Portaria 207-A/2022 [anexo] art. 12 n.º 2, n.º 3 (vigor 1900-01-01). A request by a list's mandatário
to circulate a communication is granted iff the list has used fewer than two, the request comes at least two days
before the circulation day, and that day is before the start of e-voting. -/
def comunicacaoDeferida (jaDivulgadas : Nat) (pedido divulgacao inicioVotoEletronico : Nat) : Bool :=
  jaDivulgadas < 2 && pedido + 2 ≤ divulgacao && divulgacao < inicioVotoEletronico

/-! ## Art. 13 — Voto -/

/-- Source: Portaria 207-A/2022 [anexo] art. 13 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Votes actually counted, in
order of casting (each vote is `(voter, list)`): only voters on the caderno, and only each voter's first vote,
whatever its form; `vistos` are voters who already attempted a vote. -/
def votosEfetivosDesde (caderno : Nat → Bool) : List Nat → List (Nat × Nat) → List (Nat × Nat)
  | _, [] => []
  | vistos, (v, l) :: r =>
    if caderno v && !vistos.contains v then (v, l) :: votosEfetivosDesde caderno (v :: vistos) r
    else votosEfetivosDesde caderno (v :: vistos) r

/-- Source: Portaria 207-A/2022 [anexo] art. 13 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Counted votes of an
election. -/
def votosEfetivos (caderno : Nat → Bool) (vs : List (Nat × Nat)) : List (Nat × Nat) :=
  votosEfetivosDesde caderno [] vs

private theorem votosEfetivosDesde_inv (c : Nat → Bool) (vs : List (Nat × Nat)) : ∀ vistos : List Nat,
    ((votosEfetivosDesde c vistos vs).map Prod.fst).Nodup ∧
    ∀ x ∈ votosEfetivosDesde c vistos vs, x.1 ∉ vistos := by
  induction vs with
  | nil => intro _; simp [votosEfetivosDesde]
  | cons hd r ih =>
    intro vistos
    obtain ⟨v, l⟩ := hd
    obtain ⟨ihn, ihm⟩ := ih (v :: vistos)
    simp only [votosEfetivosDesde]
    split
    · rename_i hc
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at hc
      have hnv : v ∉ vistos := by simpa using hc.2
      refine ⟨List.nodup_cons.mpr ⟨?_, ihn⟩, ?_⟩
      · intro hm
        obtain ⟨x, hx, hx1⟩ := List.mem_map.mp hm
        exact ihm x hx (by simp [hx1])
      · intro x hx
        rcases List.mem_cons.mp hx with h | h
        · subst h; exact hnv
        · exact fun hv => ihm x h (List.mem_cons_of_mem _ hv)
    · exact ⟨ihn, fun x hx hv => ihm x hx (List.mem_cons_of_mem _ hv)⟩

/-- Each voter has at most one counted vote, and only voters on the caderno are counted. -/
theorem um_voto_por_eleitor (c : Nat → Bool) (vs : List (Nat × Nat)) :
    ((votosEfetivos c vs).map Prod.fst).Nodup := (votosEfetivosDesde_inv c vs []).1

/-- Source: Portaria 207-A/2022 [anexo] art. 13 n.º 6, n.º 7 b) (vigor 1900-01-01). E-voting: at most four days,
the last being election day `D`, open uninterruptedly from 9:00 of the first day to 17:00 (continental) of `D`; time
`t` in minutes from day 0. -/
def votoEletronicoAberto (primeiroDia D : Nat) (t : Nat) : Bool :=
  primeiroDia ≤ D && D < primeiroDia + 4 && primeiroDia * 1440 + 540 ≤ t && t < D * 1440 + 1020

/-- Region of a polling station, for the in-person voting hours. -/
inductive Regiao | continente | madeira | acores deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2022 [anexo] art. 13 n.º 7 a) (vigor 1900-01-01). In-person voting on election day:
9:00-17:00 on the mainland and in Madeira, 8:00-16:00 in the Azores (local time, minutes after midnight). -/
def votoPresencialAberto (r : Regiao) (minutoLocal : Nat) : Bool :=
  match r with
  | .acores => 480 ≤ minutoLocal && minutoLocal < 960
  | _ => 540 ≤ minutoLocal && minutoLocal < 1020

/-- Under 13 n.º 6 e-voting never opens more than three days before election day. -/
theorem voto_eletronico_inicio (p D t : Nat) (h : votoEletronicoAberto p D t = true) : D ≤ p + 3 := by
  simp [votoEletronicoAberto] at h; omega

/-! ## Art. 15 — Secções de voto -/

/-- Source: Portaria 207-A/2022 [anexo] art. 15 n.º 2, n.º 3, n.º 4 (vigor 2022-08-20). A polling place is properly
staffed iff it has at least one ballot-box section, each with three members designated by the commission by 15 days
before election day `D`, and at most one representative per list, accredited by the mandatário and indicated to the
commission by 5 days before `D`. -/
def secaoRegular (D : Nat) (seccoes : Nat) (membros : Nat) (designacao : Nat)
    (representantesDaLista : Nat) (indicacaoRepresentante : Option Nat) (credenciado : Bool) : Bool :=
  decide (1 ≤ seccoes) && membros == 3 && decide (designacao + 15 ≤ D) &&
  (match indicacaoRepresentante with
   | none => representantesDaLista == 0
   | some i => decide (representantesDaLista ≤ 1) && decide (i + 5 ≤ D) && credenciado)

/-! ## Art. 17 — Voto por correspondência -/

/-- Source: Portaria 207-A/2022 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The postal-vote request (filled in and
signed) is accepted iff received by 15 days before election day `D`. -/
def pedidoCorrespondenciaAceite (preenchidoAssinado : Bool) (rececao D : Nat) : Bool :=
  preenchidoAssinado && decide (rececao + 15 ≤ D)

/-- Source: Portaria 207-A/2022 [anexo] art. 17 n.º 3, n.º 4; art. 23 (vigor 1900-01-01). The ADSE's
duty after a request: a late request is answered in writing within 2 days of receipt (with polling
places and alternatives); an accepted one is answered by mailing the ballot, two envelopes and the
programmes by 12 days before `D`. -/
def respostaTempestiva (C : Cal) (preenchidoAssinado : Bool) (rececao D resposta : Nat) : Bool :=
  decide (rececao ≤ resposta) &&
    if pedidoCorrespondenciaAceite preenchidoAssinado rececao D then decide (resposta + 12 ≤ D)
    else decide (resposta ≤ termoPrazo C rececao 2)

/-- Source: Portaria 207-A/2022 [anexo] art. 17 n.º 5, n.º 6, n.º 7, n.º 8 (vigor 1900-01-01). A postal vote is
valid iff folded in four inside a plain opaque white envelope, put with a letter bearing name, number and a
recognised (or employer-stamped) signature into the RST envelope addressed to the president of the commission, and
received by the day before the election; otherwise it is annulled. -/
def votoCorrespondenciaValido (dobradoEnvelopeBrancoSemDizeres cartaIdentificacao assinaturaReconhecidaOuSelo
    envelopeRSTEnderecado : Bool) (rececao D : Nat) : Bool :=
  dobradoEnvelopeBrancoSemDizeres && cartaIdentificacao && assinaturaReconhecidaOuSelo && envelopeRSTEnderecado &&
  decide (rececao + 1 ≤ D)

/-- A request accepted on the last day still leaves the ADSE 3 days to mail the ballot, and the voter 11 days to
return it. -/
theorem correspondencia_folgas (C : Cal) (D r e : Nat)
    (h : pedidoCorrespondenciaAceite true r D = true)
    (he : respostaTempestiva C true r D e = true) : r + 3 ≤ D - 12 ∧ e + 11 ≤ D - 1 := by
  simp [respostaTempestiva, h] at he
  simp [pedidoCorrespondenciaAceite] at h
  omega

/-! ## Art. 21 and 22 — Impugnação and results -/

/-- Source: Portaria 207-A/2022 [anexo] art. 21 n.º 1, n.º 2; art. 23 (vigor 1900-01-01). An
impugnação is admissible iff filed by a list, reasoned, on the ground of a breach of the
Regulamento, at the ADSE, within 5 days of the disclosure of the results. -/
def impugnacaoAdmissivel (C : Cal) (porLista fundamentada violacaoRegulamento : Bool)
    (divulgacao entrada : Nat) : Bool :=
  porLista && fundamentada && violacaoRegulamento && divulgacao ≤ entrada &&
    entrada ≤ termoPrazo C divulgacao 5

/-- Results disclosed on Tuesday 10 November 2026: the fifth day is Sunday, and the impugnação is in
time on Monday the 16th. -/
theorem impugnacao_na_segunda :
    impugnacaoAdmissivel pt true true true (⟨2026, 11, 10⟩ : Date).toDays
        (⟨2026, 11, 16⟩ : Date).toDays = true ∧
      impugnacaoAdmissivel pt true true true (⟨2026, 11, 10⟩ : Date).toDays
        (⟨2026, 11, 17⟩ : Date).toDays = false := by
  decide +kernel

/-- Source: Portaria 207-A/2022 [anexo] art. 21 n.º 3, n.º 4; art. 22 n.º 2; art. 23 (vigor
1900-01-01). Latest days: the file is sent with the commission's opinion within 2 days of filing,
the Government member decides within 7 days of receiving it, and the commission establishes and
publishes the final results within 2 days of receiving the decision. -/
def prazoFinalComImpugnacao (C : Cal) (entrada : Nat) : Nat :=
  termoPrazo C (termoPrazo C (termoPrazo C entrada 2) 7) 2

/-- Source: Portaria 207-A/2022 [anexo] art. 22 n.º 1, art. 23 n.º 2 (vigor 1900-01-01). Without
impugnação, the president may proclaim the results once the 5-day period has run; publication in two
national dailies follows within 2 days. -/
def proclamacaoPermitida (C : Cal) (divulgacao t : Nat) (impugnada : Bool) : Bool :=
  !impugnada && termoPrazo C divulgacao 5 < t

/-- Source: Portaria 207-A/2022 [anexo] art. 22 n.º 1, art. 23 (vigor 1900-01-01). Publication of
the final results in the newspapers within 2 days of the proclamation. -/
def publicacaoResultadosTempestiva (C : Cal) (proclamacao publicacao : Nat) : Bool :=
  proclamacao ≤ publicacao && publicacao ≤ termoPrazo C proclamacao 2

/-- With an impugnação, if no end moves by more than `k` days, the final results are due at most
`16 + 4 * k` days after the disclosure of the provisional ones, and the commission is still in
functions to establish them (art. 4 n.º 7: it ends only with the proclamation). -/
theorem impugnacao_prazo_total (C : Cal) (k : Nat) (hC : ∀ z, roll C.biz z ≤ z + k) (M d e : Nat)
    (h : impugnacaoAdmissivel C true true true d e = true) (hM : M + 5 < d) :
    prazoFinalComImpugnacao C e ≤ d + 16 + 4 * k ∧
      emFuncoes M none (prazoFinalComImpugnacao C e) = true := by
  have hP (a b : Nat) : termoPrazo C a b ≤ a + b + k := hC (a + b)
  have h5 := hP d 5
  have h2 := hP e 2
  have h7 := hP (termoPrazo C e 2) 7
  have h9 := hP (termoPrazo C (termoPrazo C e 2) 7) 2
  have g2 := termoPrazo_ge C e 2
  have g7 := termoPrazo_ge C (termoPrazo C e 2) 7
  have g9 := termoPrazo_ge C (termoPrazo C (termoPrazo C e 2) 7) 2
  simp [impugnacaoAdmissivel] at h
  simp [prazoFinalComImpugnacao, emFuncoes]
  omega

/-- An impugnação filed in time blocks proclamation under 22 n.º 1: no day is both still open for impugnação and
open for proclamation. -/
theorem prazos_impugnacao_proclamacao_disjuntos (C : Cal) (d t : Nat) (b : Bool) :
    ¬ (proclamacaoPermitida C d t b = true ∧ t ≤ termoPrazo C d 5) := by
  simp [proclamacaoPermitida]

end Law.Acts.Portaria_207_A_2022.P007
