import Law.Common
import Law.Majorias.Votes
import Law.Profissoes.Ordens

/-!
# Lei 101/2015 (Estatuto da Ordem dos Economistas), batch 015: transition, members, organs, elections

## Articles formalized
* `[decreto]` art. 3 (regulations within 180 days of publication; old regulations survive until replaced),
  art. 4 (current mandates end 2017-12-31; transitional holders of new competences; electoral regulation
  within 30 days and assembleia representativa elections within 90 days of publication; provisional councils
  of 5 and provisional secretariats until 2017-12-31), art. 8 (entry into force 90 days after publication).
* `[anexo2]` (the republished Estatuto, decreto art. 7): art. 8 (member categories; sénior ≥ 15 years,
  conselheiro ≥ 25 years; honorary members on proposal of the direção or ≥ 50 efetivos; students exempt from
  fees), 13 (equiparação of EU professional organisations), 14 (honorary titles), 15 (stage: ≤ 12 months,
  patrono > 5 years, 30-day appointment, dispensations, cessation, pay floor RMMG + 25 %, presumption of work,
  fee exemption), 18 (cancellation), 27 (assembleia representativa ≤ 51, Hondt by territorial circle),
  28 (competences, read with art. 29 into a matter → majority/quorum table; 30-day acceptance of resignation),
  29 (assembleia representativa: mesa, ordinary meetings, extraordinary requests, majorities, quorums),
  32 (conselho geral), 35 (direção), 40 (conselho de supervisão 2/2/1, co-option), 42 (conselho de disciplina
  e jurisdição), 43 (conselho da profissão: one-third cap on direção appointees), 45 (conselho da profissão
  meetings), 52 (assembleia regional), 55 (direção regional), 56 (electoral capacity, eligibility,
  incompatibilities), 57 (mandates), 59 (voting: postal vote, ballots 10 working days before), 60 (lists 60
  days before; 40 % gender rule with the 20 % exception), 61 (Hondt / simple majority / presidential system).
* Out-of-batch facts, each with its own `Source:` line, read in this session: Estatuto art. 2 n.º 2 (five
  delegações regionais = the territorial circles), art. 25 n.º 1 (national organs), CRP art. 126 n.ºs 1–3
  (presidential system: more than half of valid votes, blanks excluded; runoff of the top two within 21 days),
  Lei 2/2013 art. 15-A n.º 3 (40/40/20 split of the supervisory organ, reused as `Ordens.splitOk`).

## Modelling choices and readings
* Days are calendar days via `Law.Date.toDays`/`addDays`. "N dias a contar da publicação" ends on
  `publication.addDays N`; publication is 2015-08-20 (header of the DR, shown by the DB).
* "Maioria de votos dos membros … na reunião" / "dos membros presentes" is read as more than half of those
  present (`Votes.absPresent`); "maioria dos membros em efetividade de funções" as `Votes.absEff`; "dois terços
  dos membros … em efetividade de funções" as `Votes.twoThirdsEff`. "Maioria" without qualifier (arts. 35, 55)
  is read as more than half of those present.
* Art. 52 c) ii) "pelo menos, 50 ou 10 % dos membros" is read as: either threshold suffices.
* Art. 43 e) "até um terço do universo do conselho": two readings (third of the whole council including the
  appointees, or of the other members); both are encoded and `prof_council_readings_differ` gives the cases.
* Art. 57 n.º 1 "renováveis por uma única vez, para as mesmas funções": at most one earlier mandate in the same
  functions (consecutive or not; the text does not say consecutive).
* Hondt ties (art. 27 n.º 2, art. 61 a)) go to the first-listed circle/list: the text does not settle ties.
* Working days (art. 59 n.º 5) are Monday–Friday minus a list of holidays given as a parameter; the search for
  the previous working day is bounded at 30 consecutive non-working days (never reached in practice).
* Judgment facts (merit, "reconhecido interesse público", conflicts of interest, "comprovada interrupção",
  "carência económica comprovada") are `Bool` inputs. RMMG is a parameter.

## FINDINGS
* `electoral_regulation_due_before_entry_into_force`, `ar_elections_due_on_entry_day`: depends on
  the reading. Decreto art. 4 n.º 4 wants the electoral regulation approved «No prazo de 30 dias a
  contar da publicação da presente lei», and n.º 5 the elections for the assembleia representativa
  concluded «No prazo de 90 dias a contar da publicação da presente lei», «de acordo com as novas
  normas estatutárias». By art. 8 the law «entra em vigor 90 dias após a sua publicação».
  - art. 8 also covers art. 4 (no clause brings the transitional articles into force earlier): the
    period for the regulation ends (2015-09-19) 60 days before the law is in force (2015-11-18),
    and the elections must be concluded at the latest on the day on which the rules that they
    follow enter into force;
  - the periods counted from publication show that art. 4 was meant to prepare the entry into force
    and applies from publication: the acts can be done in time. No defect.
* `cs_no_eligible_external_candidates`, `cdj_no_eligible_external_candidates`: depends on the
  reading. By Estatuto art. 56 n.º 2 «Só podem ser candidatos a bastonário, a membro do conselho de
  supervisão e do conselho de disciplina e jurisdição, os membros efetivos que exerçam atividade
  profissional há mais de 10 anos e estejam inscritos na Ordem há mais de cinco anos», while art. 40
  n.º 2 b) and n.º 3 require two elected members of the conselho de supervisão «não inscritos na
  Ordem», and art. 42 n.ºs 2–3 at least two elected members of the conselho de disciplina e
  jurisdição «que não sejam membros da Ordem». All three articles are in the 2024-03-01 text.
  - art. 56 n.º 2 covers every candidate for those organs (it draws no distinction by seat): a
    non-member is never a membro efetivo, so no candidate for those seats is eligible;
  - art. 56 n.º 2 only covers the candidates for the seats of members, because by arts. 40 n.º 4 and
    42 n.º 4 the election «deve garantir a eleição de membros inscritos e membros não inscritos».
    No defect. For the conselho de supervisão, Lei 2/2013 (read) supports this reading: art. 15-A
    n.º 3 b) wants the academic members «não inscritos na associação profissional», and by art. 52
    n.º 1 its rules «prevalecem sobre as normas legais ou estatutárias que as contrariem».

## Notes (not findings)
* `cs_method_art61_vs_art40`: art. 61 a) lists the organs elected by Hondt and omits the conselho de
  supervisão, a national organ (art. 25 n.º 1 f)), so art. 61 b) gives it «maioria simples», whereas
  art. 40 n.º 3 says «método de representação proporcional». Resolved by art. 40 n.º 3 as the special rule;
  kept as a note.
* `fees_low_quorum_idle`: art. 29 n.º 6 lets meetings on art. 28 j)–o) open with one third present, but the
  fixing of quotas (art. 28 k)) needs a majority of the members in functions (art. 29 n.º 5 b)), unreachable
  with fewer than half present. For l)–o) the relaxed quorum is effective (`budget_low_quorum_effective`).
* `bastonario_list_gender_infeasible`: art. 60 n.º 3's 40 % rule cannot be met by a single-candidate
  "list" (bastonário) unless the 20 % exception applies; read as aimed at collegial lists.
* `conselheiro_is_senior`: the conselheiro threshold (25 years) implies the sénior one (15 years).
  Art. 14 n.º 1 b) repeats art. 8 n.º 4 (honorary member). Art. 15 n.º 1 f) sets no cap on prorrogação.
* `hondt_small_circle_unrepresented`: with D'Hondt apportionment a small delegação can get no seat in the
  assembleia representativa (illustrative member counts, not data).
* `coopted_mandate_out_of_sync`: art. 57 n.º 4 starts the co-opted member's four years at posse, so the
  co-opted member of the conselho de supervisão (art. 40 n.º 2 c)) ends out of step with the elected ones.
* DB artefact: the decreto refers to the Estatuto «aprovado no anexo I», the DB text is the republication in
  anexo II (decreto art. 7); the article numbers used here are those of the republished Estatuto.

## Left out
Pure competences of art. 28 other than the decidable rules, art. 4 n.ºs 2–3 beyond the organ mapping,
art. 8 n.ºs 2, 3 and 5 (inscription as the criterion of the category), art. 13 n.º 3 (revoked),
art. 15 n.ºs 3, 5–7, 10 and 12 (reference / organisational / proportionality / deferral on request),
art. 18 n.º 3 (loss of the honorary membership), art. 29 n.º 2 (powers of the mesa), art. 40 n.ºs 1
and 4 and art. 42 n.ºs 1, 3 and 4 (independence, electoral method and guarantee; n.º 4 of both is
only used in the findings), art. 56 n.ºs 5 and 7 beyond `Bool` inputs, art. 59 n.ºs 1–2, 3 a), 4
and 6 and art. 60 n.º 2 (procedure).
-/

namespace Law.Acts.Lei_101_2015.P015

open Law
open Law.Majorias.Votes
open Law.Profissoes

/-! ## Entry into force and transitional rules (`[decreto]`) -/

/-- Source: Lei 101/2015 [decreto] art. 8 (vigor 1900-01-01). Publication date (DR 162/2015, 2015-08-20). -/
def publication : Date := ⟨2015, 8, 20⟩

/-- Source: Lei 101/2015 [decreto] art. 8 (vigor 1900-01-01). "entra em vigor 90 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 11, 18⟩ := by decide +kernel

/-- Source: Lei 101/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The Ordem approves the Estatuto's
regulations within 180 days of publication. -/
def regulationsDeadline : Date := publication.addDays 180

/-- Source: Lei 101/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). A regulation approved under the old
Estatuto (DL 174/98) stays in force iff it contradicts neither Lei 2/2013 nor the new Estatuto and the new
regulation has not yet been published. -/
def oldRegulationInForce (contradictsLei2_2013 contradictsEstatuto newPublished : Bool) : Bool :=
  !contradictsLei2_2013 && !contradictsEstatuto && !newPublished

/-- Source: Lei 101/2015 [decreto] art. 4 n.ºs 1 and 5 (vigor 1900-01-01). Current elective mandates, and those
of the assembleia representativa elected under n.º 5, end on 2017-12-31. -/
def transitionalMandateEnd : Date := ⟨2017, 12, 31⟩

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The conselho geral approves the electoral
regulation (Estatuto art. 63), on proposal of the direção, within 30 days of publication. -/
def electoralRegulationDeadline : Date := publication.addDays 30

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Elections for the assembleia
representativa, under the new statutory rules, concluded within 90 days of publication. -/
def arElectionDeadline : Date := publication.addDays 90

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Timely approval of the electoral
regulation. -/
def electoralRegulationTimely (approvedOn : Date) : Prop := approvedOn ≤ electoralRegulationDeadline

/-- Finding that depends on the reading: if art. 8 also covers art. 4, the 30-day deadline for the
electoral regulation expires 60 days before the law is in force. No defect if art. 4, which counts
from publication, applies from then. -/
theorem electoral_regulation_due_before_entry_into_force :
    electoralRegulationDeadline = ⟨2015, 9, 19⟩ ∧ electoralRegulationDeadline < entryIntoForce ∧
    entryIntoForce.toDays = electoralRegulationDeadline.toDays + 60 := by decide +kernel

/-- Under that same reading, the elections must be concluded at the latest on the day on which the
rules that they follow enter into force, and any approval of the regulation while the law is in
force is late. -/
theorem ar_elections_due_on_entry_day :
    arElectionDeadline = entryIntoForce ∧
    ∀ d : Date, entryIntoForce ≤ d → ¬ electoralRegulationTimely d := by
  refine ⟨by decide +kernel, ?_⟩
  intro d h h2
  have e1 : entryIntoForce.key = 20151118 := by decide +kernel
  have e2 : electoralRegulationDeadline.key = 20150919 := by decide +kernel
  unfold electoralRegulationTimely at h2
  show False
  have : d.key ≤ electoralRegulationDeadline.key := h2
  have : entryIntoForce.key ≤ d.key := h
  omega

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). New organs whose competences are
transitionally exercised by old ones. -/
inductive NewOrgan | conselhoFiscal | conselhoSupervisaoDisciplina | direcoesRegionais
  deriving DecidableEq, Repr

inductive OldOrgan | conselhoFiscalizadorContas | comissaoDisciplinaProfissional | secretariadosRegionais
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). "respetivamente" mapping. -/
def transitionalHolder : NewOrgan → OldOrgan
  | .conselhoFiscal => .conselhoFiscalizadorContas
  | .conselhoSupervisaoDisciplina => .comissaoDisciplinaProfissional
  | .direcoesRegionais => .secretariadosRegionais

/-- Source: Lei 101/2015 [decreto] art. 4 n.ºs 6 and 8 (vigor 1900-01-01). Provisional councils of the new
colleges (and provisional secretariats for Centro e Alentejo) act until the n.º 1 term, then until replaced at
the first following ordinary elections. -/
def provisionalBodyActs (d : Date) (replacedAtOrdinaryElections : Bool) : Prop :=
  d ≤ transitionalMandateEnd ∨ replacedAtOrdinaryElections = false

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Provisional council: five members
designated by the direção nacional, who choose a president among themselves. -/
def provisionalCouncilOk (members : Nat) (designatedByDirecao presidentAmongMembers : Bool) : Prop :=
  members = 5 ∧ designatedByDirecao = true ∧ presidentAmongMembers = true

/-- Source: Lei 101/2015 [decreto] art. 4 n.º 9 (vigor 1900-01-01). Provisional secretariats are installed by
the direção nacional. -/
def provisionalSecretariatInstalledBy : String := "direção nacional"

/-! ## Members (`[anexo2]` arts. 8, 13, 14, 18) -/

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 1 (vigor 2024-03-01). Member categories. -/
inductive Category | efetivo | estagiario | honorario | estudante | senior | conselheiro
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 6 (vigor 2024-03-01). Sénior: inscribed, ≥ 15 years of
practice. -/
def isSenior (inscribed : Bool) (yearsPractice : Nat) : Prop := inscribed = true ∧ yearsPractice ≥ 15

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 7 (vigor 2024-03-01). Conselheiro: inscribed, ≥ 25 years. -/
def isConselheiro (inscribed : Bool) (yearsPractice : Nat) : Prop := inscribed = true ∧ yearsPractice ≥ 25

theorem conselheiro_is_senior (i : Bool) (y : Nat) (h : isConselheiro i y) : isSenior i y :=
  ⟨h.1, by have := h.2; omega⟩

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 4 (vigor 2024-03-01); Lei 101/2015 [anexo2] art. 14 n.º 1
(vigor 2024-03-01); Lei 101/2015 [anexo2] art. 18 n.º 3 (vigor 1900-01-01); Lei 101/2015 [anexo2] art. 28 l)
(vigor 2024-03-01). Proposal to the assembleia representativa (honorary membership, honorary titles, loss of
honorary status): by the direção or by at least 50 membros efetivos. -/
def honoraryProposalOk (byDirecao : Bool) (effectiveProposers : Nat) : Prop :=
  byDirecao = true ∨ effectiveProposers ≥ 50

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 4 (vigor 2024-03-01). Honorary member: reconhecido interesse
público (judgment), proper proposal, deliberation of the assembleia representativa. -/
def honoraryAdmitted (publicInterest : Bool) (byDirecao : Bool) (proposers : Nat) (arApproves : Bool) : Prop :=
  publicInterest = true ∧ honoraryProposalOk byDirecao proposers ∧ arApproves = true

/-- Source: Lei 101/2015 [anexo2] art. 8 n.º 8 (vigor 2024-03-01). Students pay neither quota nor inscription
fee. -/
def feeDue (c : Category) (fee : Cents) : Cents := if c = .estudante then 0 else fee

/-- Source: Lei 101/2015 [anexo2] art. 13 n.ºs 1–2 (vigor 2024-03-01). A permanent representation of an EU/EEA
professional organisation is equated to a sociedade de economistas iff its manager is a professional and the
voting capital is majority-held by professionals (and/or qualifying organisations) — or, without share
capital, the voting rights are. -/
def equatedToSociety (managerIsProfessional hasShareCapital : Bool)
    (profVotingCapital totalVotingCapital profVotingRights totalVotingRights : Nat) : Prop :=
  managerIsProfessional = true ∧
    (if hasShareCapital then 2 * profVotingCapital > totalVotingCapital
     else 2 * profVotingRights > totalVotingRights)

/-- Source: Lei 101/2015 [anexo2] art. 14 n.º 1 (vigor 2024-03-01). Honorary titles: economista emérito
(members only) and membro honorário; merit is a judgment input. -/
inductive Title | economistaEmerito | membroHonorario
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 14 n.ºs 1–2 (vigor 2024-03-01). Award of a title; former bastonários keep
"bastonário emérito" honorarily (no deliberation). -/
def titleAwarded (t : Title) (isMember merit byDirecao : Bool) (proposers : Nat) (arApproves : Bool) : Prop :=
  merit = true ∧ honoraryProposalOk byDirecao proposers ∧ arApproves = true ∧
    (t = .economistaEmerito → isMember = true)

def bastonarioEmerito (wasBastonario : Bool) : Bool := wasBastonario

/-- Source: Lei 101/2015 [anexo2] art. 18 n.ºs 1–2 (vigor 1900-01-01). Inscription is cancelled on a written
request to the direção with the cédula delivered, or on expulsion after disciplinary proceedings. -/
def inscriptionCancelled (writtenRequest cedulaDelivered expelled : Bool) : Prop :=
  (writtenRequest = true ∧ cedulaDelivered = true) ∨ expelled = true

/-! ## Professional stage (`[anexo2]` art. 15) -/

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 1 a) (vigor 2024-03-01). Maximum stage duration in months, from
inscription. -/
def stageMaxMonths : Nat := 12

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 1 c) (vigor 2024-03-01). A patrono chosen by the candidate is a
membro efetivo with more than five years of professional experience. -/
def patronoEligible (efetivo : Bool) (yearsExperience : Nat) : Prop := efetivo = true ∧ yearsExperience > 5

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 1 c) (vigor 2024-03-01). Otherwise the Ordem indicates one within
30 days of inscription. -/
def patronoIndicationDeadline (inscription : Date) : Date := inscription.addDays 30

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 2 (vigor 2024-03-01). Stage dispensed: other cases of the
Estatuto, licenciatura in economics concluded before 1999-04-26, relevant mestrado/doutoramento, or stage
integrated in the degree. -/
def stageDispensed (otherCase : Bool) (licenciaturaOn : Option Date) (relevantMasterOrPhd stageInDegree : Bool) :
    Prop :=
  otherCase = true ∨ (∃ d, licenciaturaOn = some d ∧ d < (⟨1999, 4, 26⟩ : Date)) ∨
    relevantMasterOrPhd = true ∨ stageInDegree = true

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 4 (vigor 2024-03-01); Lei 101/2015 [anexo2] art. 15 n.º 1 a), f)
(vigor 2024-03-01). The stage ceases on integration as efetivo, on exceeding 12 months (plus any suspension or
prorrogation granted under n.º 1 f)), or on death/interdiction. -/
def stageCeases (integrated deathOrInterdiction : Bool) (monthsElapsed grantedExtraMonths : Nat) : Prop :=
  integrated = true ∨ monthsElapsed > stageMaxMonths + grantedExtraMonths ∨ deathOrInterdiction = true

/-- Source: Lei 101/2015 [anexo2] art. 15 n.ºs 8–9 (vigor 2024-03-01). The stage is presumed to involve work;
then pay must be at least RMMG + 25 % (`4·pay ≥ 5·rmmg`, exact). -/
def stagePayOk (presumptionRebutted : Bool) (rmmg pay : Cents) : Prop :=
  presumptionRebutted = true ∨ 4 * pay ≥ 5 * rmmg

theorem stage_pay_above_rmmg (rmmg pay : Cents) (h0 : 0 < rmmg) (h : stagePayOk false rmmg pay) :
    pay > rmmg := by
  unfold stagePayOk at h
  rcases h with h | h
  · cases h
  · simp only [Cents] at *; omega

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 11 (vigor 2024-03-01). Access fees are waived on proven economic
hardship, on request to the conselho de supervisão. -/
def accessFeeDue (hardshipProven requested : Bool) (fee : Cents) : Cents :=
  if hardshipProven && requested then 0 else fee

/-- Source: Lei 101/2015 [anexo2] art. 15 n.º 1 g), h) (vigor 2024-03-01). Insurance duties of the estagiário:
never professional liability; personal accidents unless the stage runs under an employment contract. -/
def stagiaireMustInsure (liability : Bool) (underEmploymentContract : Bool) : Bool :=
  if liability then false else !underEmploymentContract

/-! ## Assembleia representativa (`[anexo2]` arts. 27–29) -/

/-- Source: Lei 101/2015 [anexo2] art. 27 n.º 1 (vigor 2024-03-01). At most 51 members. -/
def arSizeOk (n : Nat) : Prop := n ≤ 51

/-- Source: Lei 101/2015 [anexo2] art. 2 n.º 2 (vigor 1900-01-01). The five delegações regionals (territorial
circles): Norte, Algarve, Centro e Alentejo, Madeira, Açores. -/
inductive Circle | norte | algarve | centroAlentejo | madeira | acores
  deriving DecidableEq, Repr

/-- Index of the highest Hondt quotient `v i / (s i + 1)`; ties to the earliest entry. -/
def hondtBest : List Nat → List Nat → Nat → Nat → Nat → Nat → Nat
  | v :: vs, s :: ss, i, bv, bs, bi =>
      if v * (bs + 1) > bv * (s + 1) then hondtBest vs ss (i + 1) v s i
      else hondtBest vs ss (i + 1) bv bs bi
  | _, _, _, _, _, bi => bi

def incAt : List Nat → Nat → List Nat
  | [], _ => []
  | x :: xs, 0 => (x + 1) :: xs
  | x :: xs, n + 1 => x :: incAt xs n

/-- Source: Lei 101/2015 [anexo2] art. 27 n.º 2 (vigor 2024-03-01); Lei 101/2015 [anexo2] art. 61 a)
(vigor 2024-03-01). D'Hondt highest-average allocation of `k` seats among counts `v`. -/
def hondt (v : List Nat) : Nat → List Nat
  | 0 => v.map (fun _ => 0)
  | k + 1 =>
    let s := hondt v k
    incAt s (hondtBest v s 0 0 0 0)

/-- Illustrative member counts (not data): Madeira (300) and Açores (100) of 18 000 members get no seat out of 51. -/
theorem hondt_small_circle_unrepresented :
    hondt [9000, 600, 8000, 300, 100] 51 = [27, 1, 23, 0, 0] := by decide

/-- Source: Lei 101/2015 [anexo2] art. 28 (vigor 2024-03-01); Lei 101/2015 [anexo2] art. 29 n.ºs 5–6
(vigor 1900-01-01). Matters of the assembleia representativa, grouped by the majority they need. -/
inductive ArMatter
  | mesaOrFiscalElection     -- a), b)
  | dismissal                -- c), d) destituição of national office holders
  | dissolutionFusion        -- e)
  | estatutoAmendment        -- f)
  | participation            -- g)
  | regulation               -- h), i)
  | remunerationProposal     -- j)
  | fees                     -- k) quotas e taxas
  | revenueAllocation        -- art. 29 n.º 5 b) regras de afetação de receitas
  | honorary                 -- l)
  | titles                   -- m)
  | resignation              -- n)
  | planBudget               -- o)
  | accounts                 -- p)
  | realEstate               -- q)
  | motions                  -- r)
  | residual                 -- s)
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 5 a) (vigor 1900-01-01). Matters needing two thirds of the
members in functions. -/
def ArMatter.twoThirds : ArMatter → Bool
  | .dismissal | .dissolutionFusion | .estatutoAmendment => true
  | _ => false

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 5 b) (vigor 1900-01-01). Matters needing a majority of the
members in functions. -/
def ArMatter.absoluteEff : ArMatter → Bool
  | .participation | .regulation | .fees | .revenueAllocation => true
  | _ => false

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 6 (vigor 1900-01-01). Matters of art. 28 j) to o). -/
def ArMatter.jToO : ArMatter → Bool
  | .remunerationProposal | .fees | .honorary | .titles | .resignation | .planBudget => true
  | _ => false

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 5 (vigor 1900-01-01). Approval with `E` members in functions,
`p` present, `f` in favour. -/
def arApproved (m : ArMatter) (E p f : Nat) : Prop :=
  if m.twoThirds then twoThirdsEff E f
  else if m.absoluteEff then absEff E f
  else absPresent p f

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 6 (vigor 1900-01-01). Quorum to open the meeting: two thirds for
the n.º 5 a) matters, otherwise a majority, or one third for art. 28 j)–o). -/
def arQuorum (m : ArMatter) (E p : Nat) : Prop :=
  if m.twoThirds then 3 * p ≥ 2 * E
  else 2 * p > E ∨ (m.jToO = true ∧ 3 * p ≥ E)

/-- Note: a meeting opened on the one-third quorum (fewer than half present) can never fix the quotas. -/
theorem fees_low_quorum_idle (E p f : Nat) (hf : f ≤ p) (hlow : 2 * p ≤ E) (h3 : 3 * p ≥ E) :
    arQuorum .fees E p ∧ ¬ arApproved .fees E p f := by
  simp only [arQuorum, arApproved, ArMatter.twoThirds, ArMatter.absoluteEff, ArMatter.jToO, absEff]
  simp only [Bool.false_eq_true, if_false, if_true, true_and]
  omega

/-- Note: for the budget the relaxed quorum is effective (51 in functions, 17 present, 9 in favour). -/
theorem budget_low_quorum_effective : arQuorum .planBudget 51 17 ∧ arApproved .planBudget 51 17 9 := by
  simp [arQuorum, arApproved, ArMatter.twoThirds, ArMatter.absoluteEff, ArMatter.jToO, absPresent]

/-- The two-thirds matters always also satisfy the n.º 5 b) rule (for `E > 0`). -/
theorem twoThirds_implies_absEff (E f : Nat) (h : 0 < E) (h2 : twoThirdsEff E f) : absEff E f := by
  unfold twoThirdsEff at h2; unfold absEff; omega

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 4 (vigor 1900-01-01). Extraordinary meeting: requested by the
direção, or by at least 10 % of the members for dismissals or motions. -/
def arExtraordinaryOk (m : ArMatter) (byDirecao : Bool) (requesters E : Nat) : Prop :=
  byDirecao = true ∨ ((m = .dismissal ∨ m = .motions) ∧ 10 * requesters ≥ E)

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 3 (vigor 1900-01-01). Ordinary meetings: plan and budget in the
last quarter, report and accounts in the first quarter. -/
def arOrdinaryMonthOk (m : ArMatter) (month : Nat) : Prop :=
  (m = .planBudget ∧ 10 ≤ month ∧ month ≤ 12) ∨ (m = .accounts ∧ 1 ≤ month ∧ month ≤ 3)

/-- Source: Lei 101/2015 [anexo2] art. 29 n.º 1 (vigor 1900-01-01). Mesa: presidente, vice-presidente, two
secretaries. -/
def arMesaSize : Nat := 4

/-- Source: Lei 101/2015 [anexo2] art. 28 n) (vigor 2024-03-01). Resignations of national office holders are
accepted within 30 days. -/
def resignationAcceptanceDeadline (request : Date) : Date := request.addDays 30

/-! ## Conselho geral, direção (`[anexo2]` arts. 32, 35) -/

/-- Source: Lei 101/2015 [anexo2] art. 32 a) (vigor 1900-01-01). Ordinary meetings per year (semestral). -/
def cgOrdinaryPerYear : Nat := 2

/-- Source: Lei 101/2015 [anexo2] art. 32 b) (vigor 1900-01-01). Extraordinary meeting on the bastonário's
initiative or on request of a national organ or of at least 20 % of the members. -/
def cgExtraordinaryOk (bastonario byNationalOrgan : Bool) (requesters n : Nat) : Prop :=
  bastonario = true ∨ byNationalOrgan = true ∨ 5 * requesters ≥ n

/-- Source: Lei 101/2015 [anexo2] art. 32 c) (vigor 1900-01-01); Lei 101/2015 [anexo2] art. 45 c)
(vigor 1900-01-01); Lei 101/2015 [anexo2] art. 52 d) (vigor 1900-01-01). A requested extraordinary meeting
takes place at most 15 days after receipt of the request. -/
def extraordinaryMeetingDeadline (receipt : Date) : Date := receipt.addDays 15

/-- Source: Lei 101/2015 [anexo2] art. 32 d) (vigor 1900-01-01). Electoral-irregularity appeals: meeting within
the 8 days after filing. -/
def electoralAppealMeetingDeadline (filing : Date) : Date := filing.addDays 8

/-- Source: Lei 101/2015 [anexo2] art. 32 e) (vigor 1900-01-01). Binding prior opinions need a majority of the
members of the conselho geral. -/
def cgBindingOpinionApproved (n f : Nat) : Prop := absEff n f

/-- Source: Lei 101/2015 [anexo2] art. 35 a)–b) (vigor 1900-01-01). Direção: fortnightly meetings; deliberates
with at least four members present, by majority of those present. -/
def direcaoApproved (present f : Nat) : Prop := present ≥ 4 ∧ absPresent present f

/-- Source: Lei 101/2015 [anexo2] art. 35 a) (vigor 1900-01-01). Ordinary meetings: every 15 days. -/
def direcaoMeetingIntervalDays : Nat := 15

/-! ## Conselho de supervisão and conselho de disciplina e jurisdição (`[anexo2]` arts. 40, 42) -/

/-- Membership status of a person relative to the Ordem. -/
inductive Status | notInscribed | efetivo | otherMember
  deriving DecidableEq, Repr

structure Person where
  status : Status
  yearsActivity : Nat
  yearsInscribed : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 40 n.º 2 (vigor 2024-03-01). Five voting members: two inscribed, two
academics not inscribed, one co-opted personality not inscribed. -/
def csComposition (inscribed academics : List Person) (coopted : Person) : Prop :=
  inscribed.length = 2 ∧ academics.length = 2 ∧ (∀ x ∈ inscribed, x.status ≠ .notInscribed) ∧
    (∀ x ∈ academics, x.status = .notInscribed) ∧ coopted.status = .notInscribed

/-- Source: Lei 101/2015 [anexo2] art. 40 n.º 2 c) (vigor 2024-03-01). Co-option by absolute majority of the
four other voting members. -/
def csCooptionApproved (votesFor : Nat) : Prop := absEff 4 votesFor

theorem coopt_needs_both_groups (v : Nat) (h : v ≤ 2) : ¬ csCooptionApproved v := by
  unfold csCooptionApproved absEff; omega

/-- Source: Lei 2/2013 [corpo] art. 15-A n.º 3 (vigor 2023-04-27); Lei 101/2015 [anexo2] art. 40 n.º 2
(vigor 2024-03-01). The 2/2/1 composition meets the framework's 40/40/20 split. -/
theorem cs_meets_framework_split : Ordens.splitOk 5 2 2 1 := by unfold Ordens.splitOk; decide

/-- Source: Lei 101/2015 [anexo2] art. 40 n.ºs 5–6 (vigor 2024-03-01). The provedor sits ex officio without
vote; the president is chosen among the non-inscribed members. -/
def csPresidentEligible (p : Person) : Prop := p.status = .notInscribed

def csVotingMembers : Nat := 5

/-- Source: Lei 101/2015 [anexo2] art. 42 n.º 2 (vigor 2024-03-01). CDJ: five members, at least two
non-members. -/
def cdjComposition (members : List Person) : Prop :=
  members.length = 5 ∧ (members.filter (fun x => x.status = .notInscribed)).length ≥ 2

/-- Source: Lei 101/2015 [anexo2] art. 42 n.º 5 (vigor 2024-03-01). Meetings convened by the president or on
request of at least a third of the members; held only with at least four present. -/
def cdjMeetingOk (byPresident : Bool) (requesters present : Nat) : Prop :=
  (byPresident = true ∨ 3 * requesters ≥ 5) ∧ present ≥ 4

/-! ## Conselho da profissão (`[anexo2]` arts. 43, 45) -/

/-- Source: Lei 101/2015 [anexo2] art. 43 (vigor 1900-01-01). Size: bastonário + one per protocol
institution + one per protocol association + one per specialty council + direção appointees. -/
def profCouncilSize (institutions associations colleges appointees : Nat) : Nat :=
  1 + institutions + associations + colleges + appointees

/-- Source: Lei 101/2015 [anexo2] art. 43 e) (vigor 1900-01-01). Reading A: appointees up to a third of the
whole council (appointees included). -/
def appointeesOkWhole (i a c e : Nat) : Prop := 3 * e ≤ profCouncilSize i a c e

/-- Source: Lei 101/2015 [anexo2] art. 43 e) (vigor 1900-01-01). Reading B: up to a third of the other
members. -/
def appointeesOkOthers (i a c e : Nat) : Prop := 3 * e ≤ profCouncilSize i a c 0

theorem appointeesOkWhole_iff (i a c e : Nat) :
    appointeesOkWhole i a c e ↔ 2 * e ≤ profCouncilSize i a c 0 := by
  unfold appointeesOkWhole profCouncilSize; omega

theorem prof_council_readings_differ :
    appointeesOkWhole 2 1 1 2 ∧ ¬ appointeesOkOthers 2 1 1 2 := by
  unfold appointeesOkWhole appointeesOkOthers profCouncilSize; decide

/-- Source: Lei 101/2015 [anexo2] art. 45 a)–b) (vigor 1900-01-01). Plenary: annual ordinary meeting;
extraordinary on the bastonário's initiative or at the request of the comissão permanente or ≥ 20 %. -/
def profExtraordinaryOk (bastonario byPermanentCommission : Bool) (requesters n : Nat) : Prop :=
  bastonario = true ∨ byPermanentCommission = true ∨ 5 * requesters ≥ n

/-- Source: Lei 101/2015 [anexo2] art. 45 d) (vigor 1900-01-01); Lei 101/2015 [anexo2] art. 52 f)
(vigor 1900-01-01). Opening: half of the members, or one hour later with any number. -/
def halfOrAfterHourQuorum (n present : Nat) (afterOneHour : Bool) : Prop :=
  2 * present ≥ n ∨ afterOneHour = true

/-- Source: Lei 101/2015 [anexo2] art. 45 e) (vigor 1900-01-01). Majority of those present, except proposals on
art. 44 a) matters (opinions on specialty regulations), which need a majority of the council's members. -/
def profApproved (art44a : Bool) (n present f : Nat) : Prop :=
  if art44a then absEff n f else absPresent present f

theorem prof_art44a_needs_half_present (n p f : Nat) (hf : f ≤ p) (hp : 2 * p ≤ n) :
    ¬ profApproved true n p f := by
  simp only [profApproved, absEff, if_true]; omega

/-! ## Regional organs (`[anexo2]` arts. 52, 55) -/

/-- Source: Lei 101/2015 [anexo2] art. 52 b) (vigor 1900-01-01). Ordinary meetings: accounts by 1 March;
plan and budget in the last quarter, or in the first quarter of the mandate for its first exercise. -/
def regionalOrdinaryOk (accounts : Bool) (firstExerciseOfMandate : Bool) (d : Date) : Prop :=
  if accounts then d.m < 3 ∨ (d.m = 3 ∧ d.d = 1)
  else if firstExerciseOfMandate then 1 ≤ d.m ∧ d.m ≤ 3
  else 10 ≤ d.m ∧ d.m ≤ 12

/-- Source: Lei 101/2015 [anexo2] art. 52 c) (vigor 1900-01-01). Extraordinary meeting: by the mesa, or on
request of the direção regional or of at least 50 or 10 % of the delegation's members. -/
def regionalExtraordinaryOk (byMesa byDirecaoRegional : Bool) (requesters n : Nat) : Prop :=
  byMesa = true ∨ byDirecaoRegional = true ∨ requesters ≥ 50 ∨ 10 * requesters ≥ n

/-- From 500 members on, 50 requesters always suffice; below 500 the 10 % threshold is the lower one. -/
theorem regional_threshold_min (n : Nat) :
    (500 ≤ n → regionalExtraordinaryOk false false 50 n) ∧
    (n < 500 → ∀ r, 10 * r ≥ n → regionalExtraordinaryOk false false r n) := by
  unfold regionalExtraordinaryOk
  constructor
  · intro _; simp
  · intro _ r h; simp; omega

/-- Source: Lei 101/2015 [anexo2] art. 52 e) (vigor 1900-01-01). Majority of present, except dismissal of
regional office holders: majority of the members of the assembleia regional. -/
def regionalApproved (dismissal : Bool) (n present f : Nat) : Prop :=
  if dismissal then absEff n f else absPresent present f

/-- Source: Lei 101/2015 [anexo2] art. 55 a)–b) (vigor 1900-01-01). Direção regional: monthly; deliberates
with at least two members present, by majority. -/
def direcaoRegionalApproved (present f : Nat) : Prop := present ≥ 2 ∧ absPresent present f

/-! ## Electoral capacity, mandates, voting (`[anexo2]` arts. 56, 57, 59, 60, 61) -/

/-- Source: Lei 101/2015 [anexo2] art. 25 n.º 1 (vigor 2024-03-01) and n.º 2. Organs of the Ordem. -/
inductive Organ
  | assembleiaRepresentativa | conselhoGeral | direcao | bastonario | conselhoFiscal | conselhoSupervisao
  | conselhoDisciplina | colegios | conselhoProfissao | provedor | assembleiaRegional | direcaoRegional
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 56 n.º 1 (vigor 2024-03-01). Active capacity: membro efetivo in full
rights; for regional organs, inscribed in that circumscription. -/
def mayVote (p : Person) (fullRights regionalOrgan inCircumscription : Bool) : Prop :=
  p.status = .efetivo ∧ fullRights = true ∧ (regionalOrgan = true → inCircumscription = true)

/-- Source: Lei 101/2015 [anexo2] art. 56 n.ºs 2–3 (vigor 2024-03-01). Passive capacity. -/
def mayStand (o : Organ) (p : Person) : Prop :=
  match o with
  | .bastonario | .conselhoSupervisao | .conselhoDisciplina =>
      p.status = .efetivo ∧ p.yearsActivity > 10 ∧ p.yearsInscribed > 5
  | .conselhoGeral | .direcao | .direcaoRegional => p.status = .efetivo ∧ p.yearsActivity > 5
  | _ => True

/-- Finding that depends on the reading: if art. 56 n.º 2 covers every candidate for the organ, the
two academic seats of the conselho de supervisão (art. 40 n.º 2 b)) can only be filled by
non-inscribed persons, none of whom may stand. No defect if it only covers the seats of members. -/
theorem cs_no_eligible_external_candidates (ins acad : List Person) (c : Person)
    (h : csComposition ins acad c) : ¬ ∀ x ∈ acad, mayStand .conselhoSupervisao x := by
  obtain ⟨_, hl, _, hn, _⟩ := h
  intro hall
  match acad, hl with
  | x :: _, _ =>
    have hx := hall x (List.mem_cons_self ..)
    have := hn x (List.mem_cons_self ..)
    simp only [mayStand] at hx
    rw [this] at hx
    exact absurd hx.1 (by decide)

/-- Under that same reading, every CDJ composition has at least two members who could not have
stood. -/
theorem cdj_no_eligible_external_candidates (ms : List Person) (h : cdjComposition ms) :
    ¬ ∀ x ∈ ms, mayStand .conselhoDisciplina x := by
  intro hall
  have hpos : 0 < (ms.filter (fun x => x.status = .notInscribed)).length := by
    have := h.2; omega
  obtain ⟨x, hx⟩ := List.exists_mem_of_length_pos hpos
  rw [List.mem_filter] at hx
  have h1 := hall x hx.1
  have h2 : x.status = .notInscribed := by simpa using hx.2
  simp only [mayStand] at h1
  rw [h2] at h1
  exact absurd h1.1 (by decide)

/-- Source: Lei 101/2015 [anexo2] art. 56 n.º 4 (vigor 2024-03-01). A candidate to the direção, conselho
geral, conselho de supervisão, CDJ or direções regionais stands for one office in one of those organs. -/
def candidaciesOk (offices : List Organ) : Prop :=
  (offices.filter (fun o => o = .direcao ∨ o = .conselhoGeral ∨ o = .conselhoSupervisao ∨
    o = .conselhoDisciplina ∨ o = .direcaoRegional)).length ≤ 1

/-- Source: Lei 101/2015 [anexo2] art. 56 n.º 6 (vigor 2024-03-01). Kinds of function, pairwise
incompatible. -/
inductive FnKind | executive | disciplinary | audit | supervision | provedor
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 56 n.ºs 5–7 (vigor 2024-03-01). Holding functions is compatible iff all
of one kind and none of the external incompatibilities (public-service leadership, manifest conflict, union or
employer bodies, higher-education leadership in economics, conflicting associations) applies. -/
def holdingsCompatible (kinds : List FnKind) (externalIncompatibility : Bool) : Prop :=
  externalIncompatibility = false ∧ ∀ k ∈ kinds, ∀ k' ∈ kinds, k = k'

/-- Source: Lei 101/2015 [anexo2] art. 57 n.ºs 1–2 (vigor 2024-03-01). Four-year mandates from 1 January of
the first year to 31 December of the fourth; substitutes only complete the term. -/
def mandateEnd (startYear : Nat) : Date := ⟨startYear + 3, 12, 31⟩

/-- Source: Lei 101/2015 [anexo2] art. 57 n.ºs 2–3 (vigor 2024-03-01). A substitute or interim-elected member
ends with the replaced member's mandate. -/
def substituteEnd (replacedStartYear : Nat) (_takesOfficeOn : Date) : Date := mandateEnd replacedStartYear

/-- Source: Lei 101/2015 [anexo2] art. 57 n.º 4 (vigor 2024-03-01). Co-opted members: four years from posse. -/
def cooptedEnd (posse : Date) : Date := ⟨posse.y + 4, posse.m, posse.d⟩

theorem coopted_mandate_out_of_sync :
    cooptedEnd ⟨2018, 3, 1⟩ ≠ mandateEnd 2018 ∧ mandateEnd 2018 < cooptedEnd ⟨2018, 3, 1⟩ := by decide

/-- Source: Lei 101/2015 [anexo2] art. 57 n.º 1 (vigor 2024-03-01). Renewable once for the same functions:
eligible again iff fewer than two earlier mandates in those functions. -/
def mayRenew (priorMandatesSameFunctions : Nat) : Prop := priorMandatesSameFunctions ≤ 1

/-- Source: Lei 101/2015 [anexo2] art. 59 n.º 3 b) (vigor 2024-03-01). A postal vote counts iff received by the
president of the mesa up to the election day inclusive. -/
def postalVoteCounts (received election : Date) : Prop := received ≤ election

def isWorkingDay (holidays : List Date) (n : Nat) : Bool :=
  (n + 2) % 7 < 5 && !(holidays.any (fun h => h.toDays == n))

/-- Previous working day before day-number `n` (bounded search). -/
def prevWorking (holidays : List Date) : Nat → Nat → Nat
  | 0, n => n
  | f + 1, n => if isWorkingDay holidays (n - 1) then n - 1 else prevWorking holidays f (n - 1)

def backWorking (holidays : List Date) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => prevWorking holidays 30 (backWorking holidays n k)

/-- Source: Lei 101/2015 [anexo2] art. 59 n.º 5 (vigor 2024-03-01). Ballots, lists and programmes are e-mailed
to every voter at the latest 10 working days before the election. -/
def ballotsTimely (holidays : List Date) (sent election : Date) : Prop :=
  sent.toDays ≤ backWorking holidays election.toDays 10

theorem ballots_example :
    ballotsTimely [] ⟨2025, 11, 14⟩ ⟨2025, 11, 28⟩ ∧ ¬ ballotsTimely [] ⟨2025, 11, 17⟩ ⟨2025, 11, 28⟩ ∧
    ballotsTimely [⟨2025, 12, 1⟩, ⟨2025, 12, 8⟩] ⟨2025, 11, 26⟩ ⟨2025, 12, 12⟩ ∧
    ¬ ballotsTimely [⟨2025, 12, 1⟩, ⟨2025, 12, 8⟩] ⟨2025, 11, 27⟩ ⟨2025, 12, 12⟩ := by
  unfold ballotsTimely; decide

/-- Source: Lei 101/2015 [anexo2] art. 60 n.º 1 (vigor 2024-03-01). Lists are delivered at least 60 days before
the election date. -/
def listTimely (delivered election : Date) : Prop := delivered.toDays + 60 ≤ election.toDays

/-- Source: Lei 101/2015 [anexo2] art. 60 n.º 3 (vigor 2024-03-01). A list of `n` with `w` of one sex: each sex
at least 40 %, unless the less-represented sex is below 20 % of the electorate (`minority` of `electorate`). -/
def genderRule (n w minority electorate : Nat) : Prop :=
  5 * minority < electorate ∨ (w ≤ n ∧ 5 * w ≥ 2 * n ∧ 5 * (n - w) ≥ 2 * n)

theorem genderRule_no_exception (n w m e : Nat) (h : 5 * m ≥ e) :
    genderRule n w m e ↔ Ordens.genderOk n w := by
  unfold genderRule Ordens.genderOk; omega

/-- Note: a single-candidate list can comply only through the 20 % exception. -/
theorem bastonario_list_gender_infeasible (w m e : Nat) (h : 5 * m ≥ e) : ¬ genderRule 1 w m e := by
  unfold genderRule; omega

/-- Source: Lei 101/2015 [anexo2] art. 61 (vigor 2024-03-01). Counting systems. -/
inductive VotingSystem | hondt | simpleMajority | presidential
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 61 a)–b) (vigor 2024-03-01). Counting system per elected organ. -/
def art61System : Organ → VotingSystem
  | .assembleiaRepresentativa | .conselhoGeral | .conselhoDisciplina | .colegios => .hondt
  | .bastonario => .presidential
  | _ => .simpleMajority

/-- Source: Lei 101/2015 [anexo2] art. 40 n.º 3 (vigor 2024-03-01). The conselho de supervisão's elected
members: proportional representation. -/
def art40Proportional : Bool := true

theorem cs_method_art61_vs_art40 :
    art61System .conselhoSupervisao = .simpleMajority ∧ art40Proportional = true := by decide

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 126 n.ºs 1–3
(vigor 1997-10-05); Lei 101/2015 [anexo2] art. 61 b) (vigor 2024-03-01). Bastonário: first round won with more
than half of the valid votes (blanks excluded); otherwise a runoff of the top two within 21 days. -/
def bastonarioFirstRound (w : Nat) (others : List Nat) : Prop := Ordens.crp126 w others

def bastonarioRunoffDeadline (firstRound : Date) : Date := firstRound.addDays 21

/-- Source: Lei 101/2015 [anexo2] art. 61 b) (vigor 2024-03-01). Simple majority of votes cast. -/
def simpleMajorityWinner (w : Nat) (others : List Nat) : Prop := ∀ o ∈ others, w > o

/-- A simple-majority winner need not win a bastonário first round. -/
theorem simple_majority_not_presidential :
    simpleMajorityWinner 40 [35, 25] ∧ ¬ bastonarioFirstRound 40 [35, 25] := by
  unfold simpleMajorityWinner bastonarioFirstRound Ordens.crp126 Ordens.sumL; decide

end Law.Acts.Lei_101_2015.P015
