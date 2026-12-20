import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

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
* art. 24 n.ºs 1, 4, 5, 7, 9 (joint procedural conference; 5-day remittance to APA; simultaneity with the RAN
  entity; dispensation of the comunicação prévia after a favourable AIA/AIncA pronouncement);
* art. 37 (classification of the offences, attempt with halved limits, accessory sanctions and publicity);
* art. 42 (authorisation where no municipal delimitation exists; tacit approval after 40 days; nullity of a PDM
  revision without a delimitation under RCM 81/2012);
* art. 48 (entry into force 30 days after publication on 2008-08-22).

## Modelling choices and readings
* Day periods are counted as continuous days on `Nat` day numbers (day 0 = the trigger); the articles do not state
  the counting regime and none is applied. Year periods (art. 18) use `Law.Prazos.addMonths`.
* Judgment facts (compatibility, "não prejudica a preservação do valor natural", "não coloquem em causa as
  funções") are `Bool` inputs.
* Art. 11 n.ºs 4, 7, 8: an entity that is silent or absent "nada tem a opor à proposta", so in the conferência
  decisória it is counted with the votes for the proposal. "Maioria simples" = more votes for than against.
* Art. 16-A n.º 1 b)–d): "correspondam a 5 % / 2,5 % da área total" is read as "up to" that share; areas in m²
  (1 ha = 10 000 m²); compared without division (`100·alt ≤ 5·área`).
* Art. 22: `r` = day the CCDR's request for corrections (n.º 3) is made; the n.º 4 period ends at `r + 15`.
  Two readings of the n.º 4 suspension for the n.º 7 start period are given (`startDay`, `suspends`).
* Art. 37: frames from `Law.Coimas.Ambiente.t15` (Lei 50/2006 art. 22), in cents. Attempt (n.º 4): both limits
  halved (all t15 limits are even, so exact). In n.º 7 "montante máximo da coima abstratamente aplicável" has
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
    day 10 to the end of the window an action may have lawfully started and still be rejected, with
    or without corrections;
  - n.º 7 is a special rule that also shortens to 10 days the period to reject these actions: no
    action starts before that period ends. No defect;
  - «não rejeição» requires the 20 days to have ended: no action that has started is rejected, but
    the 10 days have no effect of their own.

## Notes (not findings)
* Art. 11 n.º 7 has no tie-break rule (`decisoria_tie_undecided`); general rules on collegial bodies were not read.
* Art. 11 n.ºs 9–13: if the CNT does not issue its opinion within the 22 days of n.º 10, neither n.º 11 c) nor
  n.º 13 b) applies (`cnt_silence_no_outcome`); the article gives no consequence for that silence.
* Art. 11 n.º 11 a) and b) overlap (a late or missing CNT request satisfies both); harmless.
* Art. 11 n.º 1: the 22-day conference with ≥ 15 days' notice forces the convocation by day 7 (`convocation_by_day7`).
* Art. 16-A n.º 1: the ceilings are continuous at 2 ha and 40 ha and the admissible area is monotone in the
  prédio area (`alt16A_mono`); the boundary areas belong to two letters (harmless: "um dos requisitos").
* Art. 22 with corrections: if the n.º 4 suspension does not extend the n.º 7 start period, ordinary actions
  may also start (day 25) before the rejection window closes (`ordinary_overlap_iff_no_suspension`); on the
  suspension reading they cannot. Left as a reading, not a finding.
* Art. 16-A n.º 6 a): a missing APA opinion (n.º 5 period lapsed) does not allow approval; no tacit rule.

## Left out
* Art. 11 n.ºs 2–3 (subject matter and form of the opinion), art. 16-A n.ºs 2, 10–12, art. 18 n.º 3 procedure,
  art. 22 n.ºs 1–2, 8 (RJUE prazos, not read), 9, art. 24 n.ºs 2–3, art. 37 n.ºs 5, 8: procedure / references.
-/

namespace Law.Acts.DL_166_2008.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Frame t15)
open Law.Prazos (addMonths)

/-! ## Art. 11 — delimitation at municipal level -/

/-- Source: DL 166/2008 [decreto] art. 11 n.º 1 (vigor 2019-08-29). The CCDR holds the conference within 22 days
of the proposal (day `c`), convened at least 15 days in advance (convocation day `v`). -/
def conferenceOk (c v : Nat) : Bool := c ≤ 22 && v + 15 ≤ c

theorem convocation_by_day7 (c v : Nat) (h : conferenceOk c v = true) : v ≤ 7 := by
  simp only [conferenceOk, Bool.and_eq_true, decide_eq_true_eq] at h; omega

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
def decisoriaDeadline (finalPos : Nat) : Nat := finalPos + 15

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

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 9–10 (vigor 2019-08-29). After an unfavourable decision the
municipality may ask the CNT within 15 days of it; the CNT answers within 22 days of the request, not
extendable. Days counted from the decision. -/
def cntRequestTimely (req : Nat) : Bool := req ≤ 15
def cntOpinionDeadline (req : Nat) : Nat := req + 22

/-- Source: DL 166/2008 [decreto] art. 11 n.º 11 (vigor 2019-08-29). The municipality must reformulate when the
decision is unfavourable and (a) it does not request the CNT, (b) it lets the 15 days lapse, or (c) the CNT opinion
is unfavourable. `req` = day of the request (none: never); `cnt` = CNT opinion (none: not issued). -/
def mustReformulate (decisionFav : Bool) (req : Option Nat) (cnt : Option Bool) : Bool :=
  !decisionFav && match req with
    | none => true
    | some r => !cntRequestTimely r || cnt == some false

/-- Path that triggers the CCDR's definitive approval. -/
inductive ApprovalTrigger | decisoriaFav | cntFav | reformulated deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 12–13 (vigor 2019-08-29). The CCDR approves within 15 days after
(a) the favourable decision, (b) the favourable CNT opinion, (c) receipt of the reformulated proposal. -/
def approvalTrigger (decisionFav : Bool) (req : Option Nat) (cnt : Option Bool) (reformReceived : Bool) :
    Option ApprovalTrigger :=
  if decisionFav then some .decisoriaFav
  else if (match req with | some r => cntRequestTimely r | none => false) && cnt == some true then some .cntFav
  else if reformReceived then some .reformulated
  else none

def approvalDeadline (trigger : Nat) : Nat := trigger + 15

/-- If the CNT, timely asked, stays silent, no letter of n.º 11 or n.º 13 applies. -/
theorem cnt_silence_no_outcome :
    mustReformulate false (some 10) none = false ∧ approvalTrigger false (some 10) none false = none := by
  decide

/-- Source: DL 166/2008 [decreto] art. 11 n.ºs 14–15 (vigor 2019-08-29). If the municipality does not reformulate
within 44 days of notification, the CCDR reformulates and approves; that approval produces effects only after
ministerial homologation. `reform` = day of reformulation (none: never), counted from notification. -/
def ccdrSubstitutes (reform : Option Nat) : Bool :=
  match reform with
  | none => true
  | some d => 44 < d

def substituteApprovalEffective (homologated : Bool) : Bool := homologated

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
licensed installations whose activity was not interrupted in the last 12 months, or b)–d). -/
def eligible16A (ground : Bool) (enlargement : Option (Nat × Nat × Bool × Nat)) (alt area : Nat) : Bool :=
  ground &&
  ((match enlargement with
    | some (ext, existing, licensed, monthsInterrupted) =>
        ext ≤ existing && licensed && monthsInterrupted == 0
    | none => false) || areaOk alt area)

/-- The area ceiling is monotone in the prédio area: no cliff at 2 ha or 40 ha. -/
theorem alt16A_mono (alt a a' : Nat) (h : areaOk alt a = true) (hle : a ≤ a') : areaOk alt a' = true := by
  simp only [areaOk, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- At exactly 2 ha letters b) and c) give the same 500 m². -/
theorem alt16A_cont_2ha : areaOk 500 20000 = true ∧ areaOk 501 20000 = false := by decide

/-- APA opinion of art. 16-A n.º 3. -/
inductive Opinion | fav | favCond | unfav deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 16-A n.ºs 3–5 (vigor 2019-08-29). The CCDR requests the binding APA opinion
within 5 days of the proposal, except for areas of art. 4 n.º 4 e) (áreas de instabilidade de vertentes); the
opinion is due within 25 days of the proposal. -/
def apaOpinionRequired (instabVertentes : Bool) : Bool := !instabVertentes
def apaRequestDeadline : Nat := 5
def apaOpinionDeadline : Nat := 25

/-- Source: DL 166/2008 [decreto] art. 16-A n.º 6 (vigor 2019-08-29). Within 40 days of the proposal the CCDR
approves when arts. 16 n.ºs 1–2 are met and (a) the APA opinion is favourable or conditionally favourable, or
(b) for áreas de instabilidade de vertentes, the CCDR shows no harm to the natural value and risk prevention. -/
def approve16A (cumpre16 instabVertentes ccdrNoHarm : Bool) (op : Option Opinion) : Bool :=
  cumpre16 && (if instabVertentes then ccdrNoHarm
               else op == some .fav || op == some .favCond)
def decision16ADeadline : Nat := 40

/-- Source: DL 166/2008 [decreto] art. 16-A n.ºs 7–9 (vigor 2019-08-29). Alterations from projects with a
favourable or conditionally favourable DIA / DIncA follow the simplified regime and are approved within 10 days. -/
def aiaRoute (diaFavOrCond : Bool) : Option Nat := if diaFavOrCond then some 10 else none

/-! ## Art. 18 — reintegration -/

inductive ExclusionKind | project | plan deriving DecidableEq, Repr

/-- Source: DL 166/2008 [decreto] art. 18 n.ºs 1–2 (vigor 2019-08-29). An excluded area not used for the purposes
of the exclusion and whose works have not started is reintegrated: a) after 5 years from a project-based
exclusion, b) after the execution period of the municipal / intermunicipal plan (parameter `planEnd`); with a
valid title for the project, only when the title lapses. -/
def reintegrationDue (kind : ExclusionKind) (excluded planEnd today : Date)
    (destined worksStarted titleInForce : Bool) : Bool :=
  let deadline := match kind with
    | .project => addMonths excluded 60
    | .plan => planEnd
  !destined && !worksStarted && decide (deadline ≤ today) && !titleInForce

theorem title_blocks_reintegration (k : ExclusionKind) (e p t : Date) (d w : Bool) :
    reintegrationDue k e p t d w true = false := by
  simp [reintegrationDue]

/-- Source: DL 166/2008 [decreto] art. 18 n.ºs 3–4 (vigor 2019-08-29). Once due, the municipality must promote
the alteration of the municipal REN chart; it may promote it at any time. -/
def mustPromoteAlteration (due : Bool) : Bool := due

/-! ## Art. 22 — comunicação prévia -/

/-- Source: DL 166/2008 [decreto] art. 22 n.ºs 3–5 (vigor 2019-08-29). Formal check within 5 days of presentation;
the communicant supplies within 15 days on pain of rejection, procedure suspended meanwhile; APA opinion
within 15 days of the request. -/
def checkDeadline : Nat := 5
def supplyPeriod : Nat := 15
def apa22Deadline (req : Nat) : Nat := req + 15

/-- Source: DL 166/2008 [decreto] art. 22 n.º 4 (vigor 2019-08-29). Liminar rejection when the deficiencies are not
supplied within 15 days of the request `r`. -/
def liminarRejection (r : Nat) (supplied : Option Nat) : Bool :=
  match supplied with
  | none => true
  | some s => r + supplyPeriod < s

/-- Source: DL 166/2008 [decreto] art. 22 n.º 6 (vigor 2019-08-29). Last day to reject: 20 days from presentation,
or from the end of the n.º 4 period when corrections were requested on day `r`. -/
def rejectionDeadline (r : Option Nat) : Nat :=
  match r with
  | none => 20
  | some r => r + supplyPeriod + 20

/-- Source: DL 166/2008 [decreto] art. 22 n.º 6 (vigor 2019-08-29). Grounds: art. 20 n.º 3 a) and b) not both met,
conditions of the portaria not met, or unfavourable APA opinion. -/
def rejectionGround (cumpre20_3 condPortaria apaUnfav : Bool) : Bool :=
  !cumpre20_3 || !condPortaria || apaUnfav

/-- A rejection on day `d` is timely. -/
def rejectionTimely (r : Option Nat) (d : Nat) : Bool := d ≤ rejectionDeadline r

/-- Source: DL 166/2008 [decreto] art. 22 n.º 7 (vigor 2019-08-29). Without rejection the uses may start 25 days
after presentation, DFCI actions 10 days after. `suspends`: reading where the n.º 4 suspension (15 days) also
extends this period. -/
def startDay (dfci suspends : Bool) (r : Option Nat) : Nat :=
  (if dfci then 10 else 25) + (if suspends && r.isSome then supplyPeriod else 0)

/-- Finding that depends on the reading: if the 20 days of n.º 6 also run for DFCI actions, with or
without corrections the start day of n.º 7 comes before the end of the rejection window. No defect
if n.º 7 also shortens that window to 10 days. -/
theorem dfci_start_precedes_rejection_window (s : Bool) (r : Option Nat) :
    startDay true s r < rejectionDeadline r := by
  cases r <;> cases s <;> simp [startDay, rejectionDeadline, supplyPeriod] <;> omega

/-- On the same reading: a DFCI action presented on day 0 may start on day 10 and still be rejected
on day 15. -/
theorem dfci_started_yet_rejectable :
    startDay true false none ≤ 15 ∧ rejectionTimely none 15 = true := by decide

/-- Ordinary actions without corrections: start (25) only after the window (20) closes. -/
theorem ordinary_no_overlap (s : Bool) : rejectionDeadline none < startDay false s none := by
  cases s <;> decide

/-- Ordinary actions with corrections requested within the 5 days: the start precedes the window's end iff the
suspension does not extend the start period. -/
theorem ordinary_overlap_iff_no_suspension (s : Bool) (r : Nat) (hr : r ≤ checkDeadline) :
    (startDay false s (some r) < rejectionDeadline (some r)) ↔ s = false := by
  cases s <;> simp [startDay, rejectionDeadline, supplyPeriod, checkDeadline] at * <;> omega

/-! ## Art. 24 — uses subject to other regimes -/

/-- Source: DL 166/2008 [decreto] art. 24 n.º 1 (vigor 2023-02-11). The CCDR promotes a procedural conference when
an anexo II use falls in an area needing a water-resources title, a classified area or a RAN area. -/
def jointConference (needsWaterTitle classified inRAN : Bool) : Bool := needsWaterTitle || classified || inRAN

/-- Source: DL 166/2008 [decreto] art. 24 n.º 4 (vigor 2023-02-11). Elements for the water-use title are sent to
APA within 5 days of the application. -/
def remitToAPAOk (sentDay : Nat) : Bool := sentDay ≤ 5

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

/-- Source: DL 166/2008 [decreto] art. 37 n.º 4 (vigor 2019-08-29). Attempt punishable only for n.º 3, with both
limits halved. Frame in cents (Lei 50/2006 art. 22 via `t15`); `none` = not punishable. -/
def frame37 (o : Offence) (w : Who) (c : Cul) (attempt : Bool) : Option Frame :=
  let f := t15 (grav o) w c
  if attempt then (if grav o == .mg then some ⟨f.lo / 2, f.hi / 2⟩ else none) else some f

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

/-- Source: DL 166/2008 [decreto] art. 42 n.º 3 (vigor 2012-12-01). Tacit approval absent a final decision within
40 days of the application. `decision` = day of the final decision, if any. -/
def tacitlyApproved (decision : Option Nat) (today : Nat) : Bool :=
  40 < today && match decision with
    | none => true
    | some d => 40 < d

/-- Source: DL 166/2008 [decreto] art. 42 n.º 5 (vigor 2012-12-01). Without a REN delimitation in force, a PDM
revision is null unless the municipal delimitation follows the orientations of RCM 81/2012. -/
def pdmRevisionValid (delimInForce delimUnderRCM81_2012 : Bool) : Bool := delimInForce || delimUnderRCM81_2012

/-! ## Art. 48 — entry into force -/

/-- Source: DL 166/2008 [decreto] art. 48 (vigor 1900-01-01). In force 30 days after publication (DR of 2008-08-22). -/
def entradaEmVigor : Date := Date.addDays ⟨2008, 8, 22⟩ 30

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2008, 9, 21⟩ := by decide

end Law.Acts.DL_166_2008.P007
