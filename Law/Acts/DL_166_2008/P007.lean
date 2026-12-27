import Law.Common
import Law.Coimas.Ambiente
import Law.Fiscal.CPPT
import Law.Prazos.Auxiliares

/-!
# DL 166/2008 (Reserva Ecológica Nacional): arts. 11, 16-A, 18, 22, 24, 37, 42, 48 (batch 007)

## Articles formalized (`DL 166/2008 [decreto]`, text from `data/dre.sqlite3`)
* art. 11 (municipal REN delimitation: procedural conference, decisive conference by simple majority,
  silence = no objection, CNT consultation, reformulation, definitive approval, CCDR substitution, homologation);
* art. 16-A (simplified alterations: eligibility thresholds of n.º 1 a)–d), APA opinion, 5/25/40-day periods,
  approval conditions; DIA/DIncA route with a 10-day approval);
* art. 18 (reintegration of excluded areas: 5 years / plan execution period, works not started, title in force);
* art. 22 (comunicação prévia: 5-day check, 15-day supply with suspension, 15-day APA opinion, 20-day rejection
  window, rejection grounds, start after 25 days or 10 days for DFCI actions);
* art. 24 n.ºs 1, 4, 5, 7 (joint procedural conference; 5-day remittance to APA; simultaneity with
  the RAN entity; dispensation of the comunicação prévia after a favourable AIA/AIncA
  pronouncement);
* art. 37 (classification of the offences, attempt with halved limits, accessory sanctions and publicity);
* art. 42 (authorisation where no municipal delimitation exists; tacit approval after 40 days; nullity of a PDM
  revision without a delimitation under RCM 81/2012);
* art. 48 (entry into force 30 days after publication on 2008-08-22).

## Modelling choices and readings
* The act has no counting rule of its own. The periods in days of arts. 11, 16-A, 22, 24 and 42 run
  in an administrative procedure and are counted in working days (DL 4/2015 [anexo] art. 87 b), c),
  f)), by `fimDiasUteis` on the national calendar. The other reading counts consecutive days (Código
  Civil art. 279). Art. 48 is an entry into force, in consecutive days.
* Art. 11 n.º 1: the «antecedência não inferior a 15 dias» is counted in working days back from the
  conference, and its end does not pass. The other reading counts 15 consecutive days.
* A period is only missed, and silence only counts, after its last day: the day `hoje` is an input,
  and an act dated after it does not exist yet.
* Art. 42 n.º 3: the diploma's reading is taken. On that of DL 4/2015 [anexo] art. 130 n.º 2, a
  notification sent on the first working day after the 40 days still prevents the tacit approval.
* Art. 18: a reintegration is due only after the last day of the five years, or of the plan's
  execution period (on the other reading, already on it). These are durations: the end does not
  pass.
* Judgment facts (compatibility, "não prejudica a preservação do valor natural", "não coloquem em causa as
  funções") are `Bool` inputs.
* Art. 11 n.ºs 4, 7, 8: an entity that is silent or absent "nada tem a opor à proposta", so in the conferência
  decisória it is counted with the votes for the proposal. "Maioria simples" = more votes for than against.
* Art. 11 n.º 7: a tie is left undecided (`decisoria_tie_undecided`). The other reading applies DL
  4/2015 [anexo] art. 33 n.º 1, the president's casting vote except in a secret ballot; but the
  conference is not a collegial body and art. 11 does not say who chairs it.
* Art. 11 n.º 11: a municipality that declares it will not consult the CNT reformulates at once
  (a); one that says nothing, only after the 15 days (b).
* Art. 16-A n.º 1 b)–d): "correspondam a 5 % / 2,5 % da área total" is read as "up to" that share; areas in m²
  (1 ha = 10 000 m²); compared without division (`100·alt ≤ 5·área`).
* Art. 22: `pedido` = day of the CCDR's request for corrections (n.º 3); the n.º 4 period runs from
  it. Two readings of the n.º 4 suspension for the n.º 7 start period are given (`startDay`,
  `suspends`).
* Art. 22 n.º 7: the 25 and 10 days are not periods to act but a wait; they are counted in working
  days, like the 20 days of n.º 6 beside them. On consecutive days an ordinary action presented on
  2-3-2026 could start on 27-3, before the rejection window closes on 30-3.
* Art. 37: frames from `Law.Coimas.Ambiente.t15` (Lei 50/2006 art. 22), in cents. Attempt (n.º 4): both limits
  halved (all t15 limits are even, so exact). There is no negligent attempt: an attempt is an act
  of execution of an offence the agent «decidiu cometer» (DL 433/1982 art. 12 n.º 1), and n.º 5 is
  read as covering the completed offence; on the other reading it reaches the attempt too.
  In n.º 7 "montante máximo da coima abstratamente aplicável" has
  two readings for an attempt (the halved or the full frame); `publicity_attempt_full_reading_never` shows that
  on the full-frame reading an attempt can never be published.

## Findings
* `dfci_started_yet_rejectable`, `dfci_start_precedes_rejection_window`: depends on the reading.
  Art. 22 n.º 7 says that «A não rejeição nos termos do número anterior determina» that the actions
  may start, those of defence of the forest against fire (DFCI) «no prazo de 10 dias a contar da
  data da apresentação da comunicação prévia»; n.º 6 gives the CCDR «20 dias» to reject, from the
  same date or from the end of the n.º 4 period. The text of n.º 7 is the same in the republication
  of DL 124/2019. No rule was found in the article on the action that has started and is then
  rejected.
  - the DFCI action may start once 10 days pass without a rejection, and the 20 days still run: from
    the 10th day to the end of the window an action may have lawfully started and still be
    rejected, with or without corrections;
  - n.º 7 is a special rule that also shortens to 10 days the period to reject these actions: no
    action starts before that period ends. No defect;
  - «não rejeição» requires the 20 days to have ended: no action that has started is rejected, but
    the 10 days have no effect of their own.

  The 10 days end before the 20 whether they are working or consecutive days; the theorem holds
  for every day of presentation (day numbers).

## Notes (not findings)
* Art. 11 n.ºs 9–13: the consultation of the CNT is optional («pode promover a consulta»). If it was
  asked in time and the opinion is not issued within the 22 days of n.º 10, neither n.º 11 c) nor
  n.º 13 b) applies (`cnt_silence_no_outcome`); the article gives no consequence for that silence.
* Art. 11 n.º 11 a) and b) overlap (a late or missing CNT request satisfies both); harmless.
* Art. 11 n.º 1: a conference on the 22nd working day must be convened by the 7th (proposal of
  2-3-2026: by 11-3).
* Art. 16-A n.º 1: the ceilings are continuous at 2 ha and 40 ha and the admissible area is monotone in the
  prédio area (`alt16A_mono`); the boundary areas belong to two letters (harmless: "um dos requisitos").
* Art. 22 with corrections: if the n.º 4 suspension does not extend the n.º 7 start period, ordinary actions
  may also start (25th day) before the rejection window closes
  (`ordinary_overlap_iff_no_suspension`); on the suspension reading they cannot. Left as a reading,
  not a finding.
* Art. 16-A n.º 6 a): a missing APA opinion (n.º 5 period lapsed) does not allow approval; no tacit rule.

## Left out
* Art. 11 n.ºs 2–3 (subject matter and form of the opinion), art. 16-A n.ºs 2, 10–12, art. 18 n.º 3 procedure,
  art. 22 n.ºs 1–2, 8 (RJUE prazos, not read), 9, art. 24 n.ºs 2–3, 9, art. 37 n.º 8: procedure /
  references.
* DL 4/2015 [anexo] art. 130 n.º 3 (suspension of a tacit approval period), municipal holidays.
-/

namespace Law.Acts.DL_166_2008.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Frame t15)
open Law.Fiscal.CPPT (open_within_ten)
open Law.Prazos (Adequate Cal W addC addC_add addC_lt addC_mono_k addC_mono_s addMonths calendario
  cpaEnd cpa_transfer_idle emFalta fimDiasUteis fimDoPrazo firstFrom_mono opn_sub_biz pt roll
  roll_ge roll_mono uteisEntre)

/-! ## Art. 11 — delimitation at municipal level -/

/-- Source: DL 166/2008 [decreto] art. 11 n.º 1 (vigor 2019-08-29). The conference is held within 22
days of the proposal and convened at least 15 days before it (`convocacao`), both in working
days. -/
def conferenceOk (proposta conf convocacao : Date) : Bool :=
  decide (conf ≤ fimDiasUteis proposta 22) &&
    decide (15 ≤ uteisEntre calendario.biz (convocacao.toDays - 1) (conf.toDays - 1))

/-- Proposal of 2-3-2026: the last day for the conference is 1-4, convened by 11-3 at the latest. -/
example : fimDiasUteis ⟨2026, 3, 2⟩ 22 = ⟨2026, 4, 1⟩ ∧
    [11, 12].map (fun d => conferenceOk ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    conferenceOk ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ ⟨2026, 3, 2⟩ = false := by
  decide +kernel

/-- Position of an entity in a conference. -/
inductive Pos | favor | oppose | silent | absent deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 4, 8 (vigor 2019-08-29). An entity that gives no opinion or does
not attend "nada tem a opor à proposta de delimitação". -/
def opposes : Pos → Bool | .oppose => true | _ => false

/-- Outcome of the procedural conference. -/
inductive ConfOutcome | approved | decisoria deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 5–6 (vigor 2019-08-29). Convergence of the CCDR with the proposal
and no opposing entity: the opinion becomes definitive approval; otherwise (CCDR divergence, or entities diverging
from a favourable CCDR) a conferência decisória within 15 days of the CCDR's final position. -/
def afterConference (ccdrFavorable : Bool) (entities : List Pos) : ConfOutcome :=
  if ccdrFavorable && !(entities.any opposes) then .approved else .decisoria

/-- Source: DL 166/2008 [decreto] art. 11 n.º 6 (vigor 2019-08-29). Last day for the conferência decisória,
counted from the CCDR's final position. -/
def decisoriaDeadline (finalPos : Date) : Date := fimDiasUteis finalPos 15

/-- With a favourable CCDR, approval follows whenever no entity expressly opposes (silence / absence included). -/
theorem silence_never_blocks (ps : List Pos) (h : ∀ p ∈ ps, p ≠ .oppose) :
    afterConference true ps = .approved := by
  have : ps.any opposes = false := by
    rw [List.any_eq_false]
    intro x hx
    have := h x hx
    cases x <;> simp_all [opposes]
  simp [afterConference, this]

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 7–8 (vigor 2019-08-29). Decision by simple majority; silent and
absent participants count as not opposing the proposal (n.º 4 applied by n.º 8). `some true` = favourable,
`some false` = unfavourable, `none` = tie. -/
def decisoria (votes : List Pos) : Option Bool :=
  let no := (votes.filter opposes).length
  let yes := votes.length - no
  if no < yes then some true else if yes < no then some false else none

theorem decisoria_tie_undecided : decisoria [.favor, .oppose] = none := by decide

/-- Source: DL 166/2008 [decreto] art. 11 n.º 9 (vigor 2019-08-29). The municipality may ask the CNT
within 15 working days of an unfavourable decision (`decisao`). -/
def cntRequestTimely (decisao pedido : Date) : Bool := decide (pedido ≤ fimDiasUteis decisao 15)

/-- Source: DL 166/2008 [decreto] art. 11 n.º 10 (vigor 2019-08-29). The CNT answers within 22
working days of the request, not extendable. -/
def cntOpinionDeadline (pedido : Date) : Date := fimDiasUteis pedido 22

/-- Source: DL 166/2008 [decreto] art. 11 n.º 11 (vigor 2019-08-29). Reformulation is due on an
unfavourable decision when (a) the municipality declares it will not consult the CNT (`declina`),
(b) the 15 days lapse without a request, or (c) the CNT opinion on a timely request is unfavourable.
`cnt` = the opinion issued by `hoje`, if any. -/
def mustReformulate (decisionFav : Bool) (decisao : Date) (pedido : Option Date) (declina : Bool)
    (cnt : Option Bool) (hoje : Date) : Bool :=
  let pedidoFeito := pedido.any fun p => decide (p ≤ hoje)
  !decisionFav &&
    ((declina && !pedidoFeito) ||
      emFalta (fimDiasUteis decisao 15) hoje pedido ||
      (pedido.any (fun p => decide (p ≤ hoje) && cntRequestTimely decisao p) && cnt == some false))

/-- Decision of 2-3-2026, no request: silent until 23-3, reformulation from 24-3; a municipality
that declines reformulates at once. -/
example : [23, 24].map (fun d =>
      mustReformulate false ⟨2026, 3, 2⟩ none false none ⟨2026, 3, d⟩) = [false, true] ∧
    mustReformulate false ⟨2026, 3, 2⟩ none true none ⟨2026, 3, 3⟩ = true ∧
    cntOpinionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 1⟩ := by
  decide +kernel

/-- Path that triggers the CCDR's definitive approval. -/
inductive ApprovalTrigger | decisoriaFav | cntFav | reformulated deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 12–13 (vigor 2019-08-29). What starts the period for
the definitive approval: (a) the favourable decision, (b) the favourable CNT opinion on a timely
request, (c) receipt of the reformulated proposal. -/
def approvalTrigger (decisionFav : Bool) (decisao : Date) (pedido : Option Date) (cnt : Option Bool)
    (reformReceived : Bool) : Option ApprovalTrigger :=
  if decisionFav then some .decisoriaFav
  else if pedido.any (cntRequestTimely decisao) && cnt == some true then some .cntFav
  else if reformReceived then some .reformulated
  else none

/-- Source: DL 166/2008 [decreto] art. 11 n.º 13 (vigor 2019-08-29). The CCDR approves within 15
working days of the trigger. -/
def approvalDeadline (trigger : Date) : Date := fimDiasUteis trigger 15

/-- If the CNT, timely asked, stays silent, no letter of n.º 11 or n.º 13 applies, on any day. -/
theorem cnt_silence_no_outcome (decisao pedido hoje : Date)
    (h : cntRequestTimely decisao pedido = true) :
    mustReformulate false decisao (some pedido) false none hoje = false ∧
      approvalTrigger false decisao (some pedido) none false = none := by
  simp only [cntRequestTimely, decide_eq_true_eq] at h
  simp [mustReformulate, approvalTrigger, emFalta, h]

/-- Source: DL 166/2008 [decreto] art. 11 n.º 14 (vigor 2019-08-29). The CCDR reformulates and
approves when the municipality has not done so within 44 working days of the notification. -/
def ccdrSubstitutes (notificacao : Date) (reform : Option Date) (hoje : Date) : Bool :=
  emFalta (fimDiasUteis notificacao 44) hoje reform

/-- Source: DL 166/2008 [decreto] art. 11 n.º 15 (vigor 2019-08-29). That approval produces effects
only after ministerial homologation. -/
def substituteApprovalEffective (homologated : Bool) : Bool := homologated

/-- Notified on 2-3-2026: the 44th working day is 5-5, and only from 6-5 does the CCDR
substitute. -/
example : [5, 6].map (fun d => ccdrSubstitutes ⟨2026, 3, 2⟩ none ⟨2026, 5, d⟩) = [false, true] ∧
    decisoriaDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ ∧
    approvalDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

/-! ## Art. 16-A — simplified alterations -/

/-- Source: DL 166/2008 [decreto] art. 16-A n.º 1 b)–d) (vigor 2019-08-29). Area-based ceilings, m²: b) 5 %
up to 500 m² in a prédio up to 2 ha; c) 2,5 % in a prédio between 2 ha and 40 ha; d) 2,5 % up to 2,50 ha in a
prédio of 40 ha or more. -/
def areaOk (alt area : Nat) : Bool :=
  (area ≤ 20000 && 100 * alt ≤ 5 * area && alt ≤ 500) ||
  (20000 ≤ area && area ≤ 400000 && 1000 * alt ≤ 25 * area) ||
  (400000 ≤ area && 1000 * alt ≤ 25 * area && alt ≤ 25000)

/-- Source: DL 166/2008 [decreto] art. 16-A n.º 1 (vigor 2019-08-29). Eligibility for the simplified regime: the
ground (evolution of conditions from projects to execute) and one requirement: a) enlargement up to 100 % of
licensed installations whose activity was not interrupted in the last 12 months (the last flag:
whether it was interrupted at all), or b)–d). -/
def eligible16A (ground : Bool) (enlargement : Option (Nat × Nat × Bool × Bool))
    (alt area : Nat) : Bool :=
  ground &&
  ((match enlargement with
    | some (ext, existing, licensed, interrupted) =>
        ext ≤ existing && licensed && !interrupted
    | none => false) || areaOk alt area)

/-- The area ceiling is monotone in the prédio area: no cliff at 2 ha or 40 ha. -/
theorem alt16A_mono (alt a a' : Nat) (h : areaOk alt a = true) (hle : a ≤ a') : areaOk alt a' = true := by
  simp only [areaOk, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- At exactly 2 ha letters b) and c) give the same 500 m². -/
theorem alt16A_cont_2ha : areaOk 500 20000 = true ∧ areaOk 501 20000 = false := by decide

/-- APA opinion of art. 16-A n.º 3. -/
inductive Opinion | fav | favCond | unfav deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 16-A n.ºs 3–5 (vigor 2019-08-29). The CCDR requests the
binding APA opinion within 5 days of the proposal, except for areas of art. 4 n.º 4 e) (áreas de
instabilidade de vertentes); the opinion is due within 25 days of the proposal. -/
def apaOpinionRequired (instabVertentes : Bool) : Bool := !instabVertentes
def apaRequestDeadline (proposta : Date) : Date := fimDiasUteis proposta 5
def apaOpinionDeadline (proposta : Date) : Date := fimDiasUteis proposta 25

/-- Source: DL 166/2008 [decreto] art. 16-A n.º 6 (vigor 2019-08-29). Within 40 days of the proposal the CCDR
approves when arts. 16 n.ºs 1–2 are met and (a) the APA opinion is favourable or conditionally favourable, or
(b) for áreas de instabilidade de vertentes, the CCDR shows no harm to the natural value and risk prevention. -/
def approve16A (cumpre16 instabVertentes ccdrNoHarm : Bool) (op : Option Opinion) : Bool :=
  cumpre16 && (if instabVertentes then ccdrNoHarm
               else op == some .fav || op == some .favCond)

/-- Source: DL 166/2008 [decreto] art. 16-A n.º 6 (vigor 2019-08-29). Last day of the 40 working
days for that decision. -/
def decision16ADeadline (proposta : Date) : Date := fimDiasUteis proposta 40

/-- Source: DL 166/2008 [decreto] art. 16-A n.ºs 7–9 (vigor 2019-08-29). Alterations from projects
with a favourable or conditionally favourable DIA / DIncA follow the simplified regime: last day to
approve, 10 working days from the proposal. -/
def aiaRoute (diaFavOrCond : Bool) (proposta : Date) : Option Date :=
  if diaFavOrCond then some (fimDiasUteis proposta 10) else none

/-- Proposal of 2-3-2026: the ends of 5, 10, 25 and 40 working days. -/
example : apaRequestDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    aiaRoute true ⟨2026, 3, 2⟩ = some ⟨2026, 3, 16⟩ ∧
    apaOpinionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 7⟩ ∧
    decision16ADeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 28⟩ := by
  decide +kernel

/-! ## Art. 18 — reintegration -/

inductive ExclusionKind | project | plan deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 18 n.ºs 1–2 (vigor 2019-08-29). An excluded area not used for the purposes
of the exclusion and whose works have not started is reintegrated: a) after 5 years from a
project-based exclusion, b) after the execution period of the municipal / intermunicipal plan (last
day `planEnd`); with a valid title for the project, only when the title lapses. -/
def reintegrationDue (kind : ExclusionKind) (excluded planEnd today : Date)
    (destined worksStarted titleInForce : Bool) : Bool :=
  let deadline := match kind with
    | .project => addMonths excluded 60
    | .plan => planEnd
  !destined && !worksStarted && decide (deadline < today) && !titleInForce

theorem title_blocks_reintegration (k : ExclusionKind) (e p t : Date) (d w : Bool) :
    reintegrationDue k e p t d w true = false := by
  simp [reintegrationDue]

/-- Excluded on 10-3-2021: on 10-3-2026 the five years have not passed yet. -/
example : [10, 11].map (fun d => reintegrationDue .project ⟨2021, 3, 10⟩ ⟨2021, 3, 10⟩
    ⟨2026, 3, d⟩ false false false) = [false, true] := by
  decide +kernel

/-- Source: DL 166/2008 [decreto] art. 18 n.ºs 3–4 (vigor 2019-08-29). Once due, the municipality must promote
the alteration of the municipal REN chart; it may promote it at any time. -/
def mustPromoteAlteration (due : Bool) : Bool := due

/-! ## Art. 22 — comunicação prévia -/

/-- Source: DL 166/2008 [decreto] art. 22 n.º 3 (vigor 2019-08-29). Last day of the formal check:
5 working days from the presentation. -/
def checkDeadline (comunicacao : Date) : Date := fimDiasUteis comunicacao 5

/-- Source: DL 166/2008 [decreto] art. 22 n.º 4 (vigor 2019-08-29). Last day to supply what was
asked on `pedido`: 15 working days, the procedure suspended meanwhile. -/
def supplyDeadline (pedido : Date) : Date := fimDiasUteis pedido 15

/-- Source: DL 166/2008 [decreto] art. 22 n.º 5 (vigor 2019-08-29). The binding APA opinion is due
within 15 working days of the request. -/
def apa22Deadline (pedido : Date) : Date := fimDiasUteis pedido 15

/-- Source: DL 166/2008 [decreto] art. 22 n.º 4 (vigor 2019-08-29). Liminar rejection when the
deficiencies are still not supplied after the last day of the 15. -/
def liminarRejection (pedido : Date) (supplied : Option Date) (hoje : Date) : Bool :=
  emFalta (supplyDeadline pedido) hoje supplied

/-- Source: DL 166/2008 [decreto] art. 22 n.º 6 (vigor 2019-08-29). Last day to reject, as a day
number: 20 working days from the presentation, or from the end of the n.º 4 period when corrections
were asked on day `pedido`. -/
def fimRejeicao (comunicacao : Nat) (pedido : Option Nat) : Nat :=
  match pedido with
  | none => cpaEnd calendario false comunicacao 20
  | some p => cpaEnd calendario false (cpaEnd calendario false p 15) 20

/-- `fimRejeicao` as a date. -/
def rejectionDeadline (comunicacao : Date) (pedido : Option Date) : Date :=
  Date.ofDays (fimRejeicao comunicacao.toDays (pedido.map Date.toDays))

/-- Source: DL 166/2008 [decreto] art. 22 n.º 6 (vigor 2019-08-29). Grounds: art. 20 n.º 3 a) and b) not both met,
conditions of the portaria not met, or unfavourable APA opinion. -/
def rejectionGround (cumpre20_3 condPortaria apaUnfav : Bool) : Bool :=
  !cumpre20_3 || !condPortaria || apaUnfav

/-- A rejection on day `d` is timely. -/
def rejectionTimely (comunicacao : Date) (pedido : Option Date) (d : Date) : Bool :=
  decide (d ≤ rejectionDeadline comunicacao pedido)

/-- Source: DL 166/2008 [decreto] art. 22 n.º 7 (vigor 2019-08-29). Without rejection the uses may
start 25 working days after the presentation, DFCI actions 10; as a day number. `suspends`: reading
where the n.º 4 suspension (15 days) also extends this period. -/
def fimEspera (dfci suspends : Bool) (comunicacao : Nat) (pedido : Option Nat) : Nat :=
  cpaEnd calendario false comunicacao
    ((if dfci then 10 else 25) + (if suspends && pedido.isSome then 15 else 0))

/-- `fimEspera` as a date. -/
def startDay (dfci suspends : Bool) (comunicacao : Date) (pedido : Option Date) : Date :=
  Date.ofDays (fimEspera dfci suspends comunicacao.toDays (pedido.map Date.toDays))

/-- Presented and corrections asked on 2-3-2026: check until 9-3, supply and APA opinion until
23-3, rejection until 30-3 without corrections and 21-4 with them; starts on 7-4 (28-4 on the
suspension reading), DFCI on 16-3. -/
example : checkDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    apa22Deadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ ∧
    [23, 24].map (fun d => liminarRejection ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) = [false, true] ∧
    rejectionDeadline ⟨2026, 3, 2⟩ none = ⟨2026, 3, 30⟩ ∧
    startDay false false ⟨2026, 3, 2⟩ none = ⟨2026, 4, 7⟩ ∧
    startDay true false ⟨2026, 3, 2⟩ none = ⟨2026, 3, 16⟩ ∧
    rejectionDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 3, 2⟩) = ⟨2026, 4, 21⟩ ∧
    startDay false true ⟨2026, 3, 2⟩ (some ⟨2026, 3, 2⟩) = ⟨2026, 4, 28⟩ := by
  decide +kernel

/-- The other reading of n.º 7, in consecutive days: the 25 end inside the rejection window. -/
example : fimDoPrazo ⟨2026, 3, 2⟩ 25 = ⟨2026, 3, 27⟩ ∧
    fimDoPrazo ⟨2026, 3, 2⟩ 25 < rejectionDeadline ⟨2026, 3, 2⟩ none := by
  decide +kernel

/-- Two or more working days apart, the shorter period ends first, from any day. -/
theorem fim_uteis_lt (inicio : Nat) {menor maior : Nat} (h : menor + 2 ≤ maior) :
    cpaEnd calendario false inicio menor < cpaEnd calendario false inicio maior := by
  have hopn : calendario.opn = calendario.biz := by
    funext dia
    simp [Cal.opn, calendario, pt]
  simp only [cpaEnd, Bool.false_eq_true, ↓reduceIte, hopn]
  calc roll calendario.biz (addC calendario.biz inicio menor)
      ≤ addC calendario.biz inicio (menor + 1) := firstFrom_mono _ _ _ _ (Nat.le_succ _)
    _ < addC calendario.biz inicio (menor + 2) := addC_lt _ _ _
    _ ≤ addC calendario.biz inicio maior := addC_mono_k _ _ h
    _ ≤ roll calendario.biz (addC calendario.biz inicio maior) := roll_ge _ _

/-- Corrections asked from the presentation on leave at least 35 working days to reject. -/
theorem fimRejeicao_ge {comunicacao pedido : Nat} (h : comunicacao ≤ pedido) :
    cpaEnd calendario false comunicacao 35 ≤ fimRejeicao comunicacao (some pedido) := by
  simp only [fimRejeicao, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  apply roll_mono
  rw [show 35 = 15 + 20 from rfl, addC_add]
  exact addC_mono_s _ (Nat.le_trans (addC_mono_s _ h _) (roll_ge _ _)) _

/-- Finding that depends on the reading: if the 20 days of n.º 6 also run for DFCI actions, with or
without corrections the start day of n.º 7 comes before the end of the rejection window. No defect
if n.º 7 also shortens that window to 10 days. -/
theorem dfci_start_precedes_rejection_window (suspends : Bool) (comunicacao : Nat)
    (pedido : Option Nat) (h : ∀ p ∈ pedido, comunicacao ≤ p) :
    fimEspera true suspends comunicacao pedido < fimRejeicao comunicacao pedido := by
  cases pedido with
  | none =>
    cases suspends <;> exact fim_uteis_lt _ (by simp)
  | some p =>
    refine Nat.lt_of_lt_of_le ?_ (fimRejeicao_ge (h p rfl))
    cases suspends <;> exact fim_uteis_lt _ (by simp)

/-- On the same reading: a DFCI action presented on 2-3-2026 may start on 16-3 and still be
rejected on 23-3. -/
theorem dfci_started_yet_rejectable :
    startDay true false ⟨2026, 3, 2⟩ none < ⟨2026, 3, 23⟩ ∧
      rejectionTimely ⟨2026, 3, 2⟩ none ⟨2026, 3, 23⟩ = true := by
  decide +kernel

/-- Ordinary actions without corrections: start only after the window closes. -/
theorem ordinary_no_overlap (suspends : Bool) (comunicacao : Nat) :
    fimRejeicao comunicacao none < fimEspera false suspends comunicacao none := by
  cases suspends <;> exact fim_uteis_lt _ (by simp)

/-- The calendar always has a working day ahead. -/
theorem calendario_adequate : Adequate calendario.biz := fun dia => by
  obtain ⟨aberto, h1, h2, h3⟩ := open_within_ten (dia + 1)
  exact ⟨aberto, by omega, by simp only [W]; omega, opn_sub_biz _ _ h3⟩

/-- Ordinary actions with corrections asked within the check: the start precedes the end of the
window iff the suspension does not extend the start period. -/
theorem ordinary_overlap_iff_no_suspension (suspends : Bool)
    {comunicacao pedido : Nat} (h : comunicacao ≤ pedido)
    (hr : pedido ≤ cpaEnd calendario false comunicacao 5) :
    fimEspera false suspends comunicacao (some pedido) < fimRejeicao comunicacao (some pedido) ↔
      suspends = false := by
  cases suspends with
  | false =>
    exact iff_of_true (Nat.lt_of_lt_of_le (fim_uteis_lt _ (by simp)) (fimRejeicao_ge h)) rfl
  | true =>
    have htol : ∀ dia, calendario.tol dia = false := fun _ => rfl
    have hfim := fun inicio n => cpa_transfer_idle calendario htol calendario_adequate inicio n
    refine iff_of_false (Nat.not_lt.mpr ?_) (by decide)
    show cpaEnd calendario false (cpaEnd calendario false pedido 15) 20 ≤
      cpaEnd calendario false comunicacao 40
    rw [hfim comunicacao 4] at hr
    rw [hfim pedido 14, hfim _ 19, hfim comunicacao 39]
    show addC calendario.biz (addC calendario.biz pedido 15) 20 ≤
      addC calendario.biz comunicacao (5 + 15 + 20)
    rw [addC_add, addC_add]
    exact addC_mono_s _ (addC_mono_s _ hr _) _

/-! ## Art. 24 — uses subject to other regimes -/

/-- Source: DL 166/2008 [decreto] art. 24 n.º 1 (vigor 2023-02-11). The CCDR promotes a procedural conference when
an anexo II use falls in an area needing a water-resources title, a classified area or a RAN area. -/
def jointConference (needsWaterTitle classified inRAN : Bool) : Bool := needsWaterTitle || classified || inRAN

/-- Source: DL 166/2008 [decreto] art. 24 n.º 4 (vigor 2023-02-11). Elements for the water-use title are sent to
APA within 5 working days of the application. -/
def remitToAPAOk (pedido envio : Date) : Bool := decide (envio ≤ fimDiasUteis pedido 5)

/-- Application of 2-3-2026: the last day to send is 9-3. -/
example : [9, 10].map (fun d => remitToAPAOk ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 166/2008 [decreto] art. 24 n.º 5 (vigor 2023-02-11). Exclusively REN and RAN: the conference is held
simultaneously with the meeting of the regional RAN entity. -/
def simultaneousWithRAN (needsWaterTitle classified inRAN : Bool) : Bool :=
  inRAN && !needsWaterTitle && !classified

/-- Source: DL 166/2008 [decreto] art. 24 n.º 7 (vigor 2023-02-11). A favourable express or tacit CCDR pronouncement
in an AIA / AIncA procedure at execution-project stage dispenses the comunicação prévia. -/
def cpDispensed (aiaExecProject ccdrFavExpressOrTacit : Bool) : Bool := aiaExecProject && ccdrFavExpressOrTacit

/-! ## Art. 37 — contraordenações -/

/-- Offences of art. 37: n.º 1 a) (no comunicação prévia), n.º 3 a) (interdicted uses), n.º 3 b) (conditions /
minimisation measures not complied with). -/
inductive Offence | n1a | n3a | n3b deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 37 n.ºs 1, 3 (vigor 2019-08-29). n.º 1 a) leve; n.º 3 a), b) muito grave. -/
def grav : Offence → Grav
  | .n1a => .leve
  | .n3a | .n3b => .mg

/-- Frame in cents (Lei 50/2006 art. 22 via `t15`); `none` = not punishable. An attempt is
punishable only for n.º 3, with both limits halved, and only with intent.
Source: DL 166/2008 [decreto] art. 37 n.º 4 (vigor 2019-08-29).
Source: DL 433/1982 [corpo] art. 12 n.º 1 (vigor 1900-01-01). -/
def frame37 (o : Offence) (w : Who) (c : Cul) (attempt : Bool) : Option Frame :=
  let f := t15 (grav o) w c
  if attempt then
    (if grav o == .mg && c == .dolo then some ⟨f.lo / 2, f.hi / 2⟩ else none)
  else some f

example : frame37 .n3a .sing .neg true = none ∧ (frame37 .n3a .sing .dolo true).isSome = true ∧
    (frame37 .n3a .sing .neg false).isSome = true := by
  decide

theorem leve_attempt_not_punishable (w : Who) (c : Cul) : frame37 .n1a w c true = none := by
  cases w <;> cases c <;> rfl

/-- Source: DL 166/2008 [decreto] art. 37 n.º 6 (vigor 2019-08-29). Accessory sanctions of Lei 50/2006 art. 30
n.º 1 only for n.º 3 offences. -/
def accessoryAllowed (o : Offence) : Bool := grav o == .mg

/-- Source: DL 166/2008 [decreto] art. 37 n.º 7 (vigor 2019-08-29). Publicity of a n.º 3 conviction when the
concrete coima exceeds half the maximum of the abstract frame `maxAbstract`. -/
def publicityAllowed (o : Offence) (coima maxAbstract : Nat) : Bool :=
  grav o == .mg && maxAbstract < 2 * coima

/-- On the reading where the abstract maximum for an attempt is the full (unhalved) frame, no attempt coima can
ever be published. -/
theorem publicity_attempt_full_reading_never (o : Offence) (w : Who) (c : Cul) (f : Frame) (coima : Nat)
    (hf : frame37 o w c true = some f) (hc : coima ≤ f.hi) :
    publicityAllowed o coima (t15 (grav o) w c).hi = false := by
  cases o <;> cases w <;> cases c <;>
    simp [frame37, grav, t15, publicityAllowed] at hf ⊢ <;> subst hf <;> simp at hc <;> omega

/-! ## Art. 42 — no municipal delimitation -/

/-- Source: DL 166/2008 [decreto] art. 42 n.º 1 (vigor 2012-12-01). Art. 20 n.º 1 uses in anexo III areas not yet
delimited need CCDR authorisation. -/
def authorisationNeeded (art20_1Use inAnexoIII delimited : Bool) : Bool := art20_1Use && inAnexoIII && !delimited

/-- Source: DL 166/2008 [decreto] art. 42 n.º 2 (vigor 2012-12-01). The applicant is the interested party when the
action needs no licensing or prior communication, otherwise the municipality. -/
def applicantIsInterested (needsLicOrCP : Bool) : Bool := !needsLicOrCP

/-- Source: DL 166/2008 [decreto] art. 42 n.º 3 (vigor 2012-12-01). Tacit approval when the 40
working days from the application pass without a final decision. `decisao` = its date, if any. -/
def tacitlyApproved (pedido : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  emFalta (fimDiasUteis pedido 40) hoje decisao

/-- Application of 2-3-2026: tacit approval from 29-4, not undone by a decision of 30-4; a decision
of 28-4 prevents it. -/
example : [⟨2026, 4, 12⟩, ⟨2026, 4, 28⟩, ⟨2026, 4, 29⟩].map (tacitlyApproved ⟨2026, 3, 2⟩ none) =
      [false, false, true] ∧
    tacitlyApproved ⟨2026, 3, 2⟩ (some ⟨2026, 4, 30⟩) ⟨2026, 5, 4⟩ = true ∧
    tacitlyApproved ⟨2026, 3, 2⟩ (some ⟨2026, 4, 28⟩) ⟨2026, 5, 4⟩ = false := by
  decide +kernel

/-- Source: DL 166/2008 [decreto] art. 42 n.º 5 (vigor 2012-12-01). Without a REN delimitation in force, a PDM
revision is null unless the municipal delimitation follows the orientations of RCM 81/2012. -/
def pdmRevisionValid (delimInForce delimUnderRCM81_2012 : Bool) : Bool := delimInForce || delimUnderRCM81_2012

/-! ## Art. 48 — entry into force -/

/-- Source: DL 166/2008 [decreto] art. 48 (vigor 1900-01-01). In force 30 days after publication (DR of 2008-08-22). -/
def entradaEmVigor : Date := Date.addDays ⟨2008, 8, 22⟩ 30

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2008, 9, 21⟩ := by decide

end Law.Acts.DL_166_2008.P007
