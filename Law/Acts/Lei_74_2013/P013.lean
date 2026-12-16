import Law.Common

/-!
# Lei n.º 74/2013 (Tribunal Arbitral do Desporto, TAD) — batch 013

Articles formalized:
* context `decreto`: art. 3 (transitional rule), art. 5 (entry into force);
* context `anexo` (Lei do TAD): arts. 4, 8, 10, 12, 13, 15, 17, 19, 20, 22, 23, 26, 39, 41, 43, 44, 47, 48,
  54, 55, 56, 57.
Nothing triaged (`results/triage/Lei_74_2013_013.jsonl` is empty).

## Modelling choices and readings
* Art. 39 (counting): every period of this law is continuous (n.º 1). The count starts on the business day
  after the day the citation/notification is deemed received (n.º 2); we read "inicia-se" as: that business day
  is day 1, so a period of `k` days ends on `start + (k - 1)`. If the end falls on a day the court is closed, it
  moves to the next open day (n.º 4). Which days are business days and which days the court is open are inputs
  (`Calendar`). Searches for such days are bounded (`searchFuel` = 366 days); `none` means no such day was found.
* Art. 39 n.º 3: the default period of 5 days applies "na falta de disposição especial ou de determinação do
  TAD"; when both exist we give priority to the special provision (the text does not rank them).
* Art. 4 n.ºs 4–5: those periods run from the *autuação* in the sports body (not from a notification), so
  art. 39 n.º 2 does not fit them; we read them as continuous calendar periods (art. 39 n.º 1) in which the day of
  the trigger is not counted: the 45/75-day period ends on `autuação + 45/75`, and the 10-day avocation window is
  `(end, end + 10]`.
* Art. 3 n.º 1–2: a process started on the very day of entry into force is not "iniciado após"; we treat it as
  pending at that date (so the law applies only with the parties' agreement). Art. 5: entry into force is read as
  `installation + 90` days.
* Majorities (arts. 12, 17, 44): "maioria de votos" with a casting vote = more votes in favour than against, or a
  tie broken by the president. "Pelo menos metade dos seus membros" = `2 · present ≥ members`. "Dois terços" =
  `3 · votes ≥ 2 · base` (the `≥` reading).
* Mandates "três anos, podendo ser renovado por dois períodos idênticos" (arts. 10 n.º 4, 13 n.º 2, 15 n.º 2):
  at most three terms, nine years.
* Art. 8 n.º 3: voluntary arbitration implies renouncing "os recursos referidos nos números anteriores", read as
  both the TCA appeal and the câmara de recurso of n.º 1 (and hence the STA appeal of n.º 7, which presupposes a
  câmara decision).
* Judgment elements ("reconhecido mérito", "razões fundadas", "fundado receio de lesão grave", "motivo
  específico") are `Bool` inputs.

## Notes (not findings)
* Art. 3 n.º 3: the arbitral commissions "mantêm-se em vigor até 31 de julho de 2016, data a partir da qual" the
  competence passes to the TAD. Read literally with both bounds inclusive, both bodies are competent on
  2016-07-31 (`commission_tad_overlap_day`); a one-day drafting slip, not a real conflict.
* Art. 10 n.º 2 makes the TAD president a member of the Conselho de Arbitragem Desportiva, and n.º 6 forbids
  Conselho members to act as arbiters in TAD disputes, while art. 19 n.º 1 makes the president a member of the
  câmara de recurso. Art. 19 says the câmara is made of the president "além" of eight arbiters, so the president's
  seat can be read as non-arbitral (presiding); only under the reading that sitting in the câmara is acting as an
  arbiter do the two clash (`president_chamber_clash_if_arbitral`). Not reported as a finding.
* Art. 8 n.º 1 requires the parties that opt for the câmara de recurso to renounce "ao recurso da decisão que
  vier a ser proferida", while n.º 7 opens an appeal to the STA from the câmara decision on conflicting case law.
  Read as an extraordinary appeal for uniformity of case law (n.º 8), it is not covered by the renunciation; we
  encode n.º 7 as available.
* Art. 12: with 11 members in office, a n.º 3 matter needs 8 votes, so four impeded members (n.º 4) make the
  deliberation impossible (`qualified_blocked_by_four_impediments`). Art. 22 n.º 2 counts its two-thirds over the
  "respetivos membros", art. 12 n.º 3 over members "em efetividade de funções": the bases differ only with vacancies.
* Art. 19 + art. 22: renewing half of the eight câmara arbiters every two years gives each a four-year seat,
  equal to the four-year arbiter term (`chamber_seat_matches_arbiter_term`); only the half drawn by lot in the
  first renewal serves two years.
* Art. 39 n.º 2: a notification received on a Friday gains the weekend (`friday_notification_example`).

## Findings
None.

## Left out
Art. 4 n.º 2 (CPTA means of redress, by reference); art. 8 n.ºs 2 and 8 procedural regime (by reference to the
CPTA) beyond the 45-day limit and the devolutive effect; art. 10 n.º 7 and art. 15 n.º 4 (fees fixed by others);
art. 15 n.º 3 qualifications of the secretary-general; art. 20 n.ºs 4–6 (non-discrimination, independence,
liability standard by reference to judges); art. 41 n.º 9 and art. 43 n.ºs 1–3, 5–7 (evidence powers with no
decidable condition beyond what is encoded); art. 57 n.ºs 1–3, 6 (sequence of acts, no period).
-/

namespace Law.Acts.Lei_74_2013.P013

open Law

/-! ## Calendar helpers (art. 39) -/

/-- Which days are business days and on which days the TAD is open: inputs, not fixed by the law. -/
structure Calendar where
  businessDay : Date → Bool
  courtOpen : Date → Bool

/-- Bound for searching the next business / open day. -/
def searchFuel : Nat := 366

/-- First day from `d` on (`d` included) satisfying `p`, looking at most `n` days ahead. -/
def firstFrom (p : Date → Bool) (d : Date) : Nat → Option Date
  | 0 => none
  | n + 1 => if p d then some d else firstFrom p (d.addDays 1) n

/-- Source: Lei 74/2013 [anexo] art. 39 n.º 2 (vigor 1900-01-01). The first counted day: the business day after the day the citation or notification is deemed received. -/
def countStart (c : Calendar) (received : Date) : Option Date :=
  firstFrom c.businessDay (received.addDays 1) searchFuel

/-- Source: Lei 74/2013 [anexo] art. 39 n.º 1 e n.º 4 (vigor 1900-01-01). Last day of a continuous period of `k` days counted from `countStart`; moved to the next day the court is open. -/
def lastDay (c : Calendar) (received : Date) (k : Nat) : Option Date := do
  let s ← countStart c received
  firstFrom c.courtOpen (s.addDays (k - 1)) searchFuel

/-- An act done on `act` is within a `k`-day period triggered by a notification received on `received`. -/
def withinPeriod (c : Calendar) (received : Date) (k : Nat) (act : Date) : Bool :=
  match lastDay c received k with
  | some e => decide (act ≤ e)
  | none => false

/-- Source: Lei 74/2013 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Period for an act: the special provision, else the TAD's determination, else 5 days. -/
def actPeriod (special tadFixed : Option Nat) : Nat :=
  match special, tadFixed with
  | some k, _ => k
  | none, some k => k
  | none, none => 5

/-- Weekends are not business days; the court is closed on weekends (example calendar). -/
def weekdaysCalendar : Calendar :=
  { businessDay := fun d => decide (d.weekday < 5), courtOpen := fun d => decide (d.weekday < 5) }

/-- Art. 39 n.º 2 in action: notified on Friday 2026-12-11, the default 5-day period starts on Monday
2026-12-14 and ends on Friday 2026-12-18, two days later than a naive count from the notification. -/
theorem friday_notification_example :
    Date.weekday ⟨2026, 12, 11⟩ = 4 ∧
    lastDay weekdaysCalendar ⟨2026, 12, 11⟩ (actPeriod none none) = some ⟨2026, 12, 18⟩ ∧
    Date.addDays ⟨2026, 12, 11⟩ 5 = ⟨2026, 12, 16⟩ := by
  decide +kernel

/-- With every day a business and open day, a `k`-day period (k ≥ 1) ends `k` days after receipt. -/
theorem lastDay_all_open (received : Date) (k : Nat) :
    lastDay ⟨fun _ => true, fun _ => true⟩ received k =
      some ((received.addDays 1).addDays (k - 1)) := by
  simp [lastDay, countStart, firstFrom, searchFuel]

/-! ## Decreto, arts. 3 and 5 — entry into force and transitional rule -/

/-- Source: Lei 74/2013 [decreto] art. 5 (vigor 1900-01-01). The law enters into force 90 days after the installation of the TAD. -/
def entryIntoForce (installation : Date) : Date := installation.addDays 90

/-- Source: Lei 74/2013 [decreto] art. 3 n.º 1 e n.º 2 (vigor 1900-01-01). The law applies to processes started after entry into force; to disputes pending at that date only with the parties' agreement. -/
def lawApplies (entry started : Date) (partiesAgree : Bool) : Bool :=
  if entry < started then true else partiesAgree

/-- Source: Lei 74/2013 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Last day of the arbitral commissions with exclusive or prior competence (Lei 28/98 art. 30). -/
def commissionsEnd : Date := ⟨2016, 7, 31⟩

/-- Source: Lei 74/2013 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The commissions remain competent "até" 31 July 2016. -/
def commissionCompetent (d : Date) : Bool := decide (d ≤ commissionsEnd)

/-- Source: Lei 74/2013 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Their competence passes to the TAD "a partir" of that date. -/
def tadTakesOver (d : Date) : Bool := decide (commissionsEnd ≤ d)

/-- Read literally (both bounds inclusive), 31 July 2016 belongs to both regimes, and to that day only. -/
theorem commission_tad_overlap_day (d : Date) :
    (commissionCompetent d && tadTakesOver d) = true ↔ d.key = commissionsEnd.key := by
  simp only [commissionCompetent, tadTakesOver, Bool.and_eq_true, decide_eq_true_eq]
  show d.key ≤ commissionsEnd.key ∧ commissionsEnd.key ≤ d.key ↔ _
  omega

/-- Every day is covered by at least one of the two regimes (no gap). -/
theorem commission_tad_no_gap (d : Date) : (commissionCompetent d || tadTakesOver d) = true := by
  simp only [commissionCompetent, tadTakesOver, Bool.or_eq_true, decide_eq_true_eq]
  show d.key ≤ commissionsEnd.key ∨ commissionsEnd.key ≤ d.key
  omega

/-- A process started on the day of entry into force needs the parties' agreement (it is not "após"). -/
theorem same_day_needs_agreement (entry : Date) : lawApplies entry entry false = false := by
  have : ¬ entry < entry := fun h => Nat.lt_irrefl entry.key h
  simp only [lawApplies, this, if_false]

/-! ## Anexo, art. 4 — jurisdiction and access -/

/-- The sports body whose act is challenged (art. 4 n.º 3). -/
inductive Body
  | federationDiscipline   -- órgão de disciplina da federação
  | federationJustice      -- órgão de justiça da federação
  | liga                   -- órgão de liga profissional
  | otherEntity            -- órgão de outra entidade desportiva
  deriving DecidableEq, Repr

/-- A challenged act or omission. -/
structure Challenged where
  body : Body
  /-- art. 4 n.º 1: issued in the exercise of regulatory, organisational, management or disciplinary powers -/
  withinPowers : Bool
  /-- art. 4 n.º 3 a): for the justice organ, the decision was given on appeal from a federative organ other
  than the disciplinary organ -/
  onAppealFromNonDiscipline : Bool
  /-- art. 4 n.º 3 b): final decision of the liga / other entity organ -/
  finalDecision : Bool
  /-- art. 4 n.º 6: question on technical and disciplinary rules directly concerning the playing of the competition -/
  fieldOfPlay : Bool
  deriving Repr

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 1 e n.º 6 (vigor 1900-01-01). Subject-matter jurisdiction of the TAD: acts within those powers, excluding field-of-play questions. -/
def withinJurisdiction (x : Challenged) : Bool := x.withinPowers && !x.fieldOfPlay

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Which acts can be brought to the TAD by way of appeal. -/
def appealableAct (x : Challenged) : Bool :=
  match x.body with
  | .federationDiscipline => true
  | .federationJustice => x.onAppealFromNonDiscipline
  | .liga | .otherEntity => x.finalDecision

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 3 e n.º 6 (vigor 1900-01-01). Access by appeal is admissible only for a listed act within jurisdiction. -/
def accessByAppeal (x : Challenged) : Bool := withinJurisdiction x && appealableAct x

/-- A federation justice organ's decision reviewing a disciplinary deliberation never reaches the TAD by appeal:
the route runs from the disciplinary deliberation itself. -/
theorem justice_review_of_discipline_not_appealable (x : Challenged)
    (hb : x.body = .federationJustice) (h : x.onAppealFromNonDiscipline = false) :
    accessByAppeal x = false := by
  simp [accessByAppeal, appealableAct, hb, h]

/-- Field-of-play questions are excluded whatever the body (n.º 6 prevails over n.º 3). -/
theorem fieldOfPlay_excluded (x : Challenged) (h : x.fieldOfPlay = true) : accessByAppeal x = false := by
  simp [accessByAppeal, withinJurisdiction, h]

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Days for the sports body to decide, counted from the autuação: 45, or 75 on grounds of complexity. -/
def bodyDecisionDays (complex : Bool) : Nat := if complex then 75 else 45

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Last day for the sports body's decision. -/
def bodyDeadline (autuacao : Date) (complex : Bool) : Date := autuacao.addDays (bodyDecisionDays complex)

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Days to file the request for avocation, from the end of the n.º 4 period. -/
def avocationDays : Nat := 10

/-- Source: Lei 74/2013 [anexo] art. 4 n.º 4 e n.º 5 (vigor 1900-01-01). Avocation by the TAD: not for disciplinary processes under Lei 38/2012 art. 59; only if the body did not decide in time; request within 10 days after that period ends. -/
def avocationAdmissible (autuacao : Date) (complex : Bool) (lei38Art59 : Bool)
    (decidedOn : Option Date) (request : Date) : Bool :=
  let e := bodyDeadline autuacao complex
  let late := match decidedOn with
    | none => true
    | some d => decide (e < d)
  !lei38Art59 && late && decide (e < request) && decide (request ≤ e.addDays avocationDays)

/-- A body that decides in time forecloses avocation. -/
theorem avocation_needs_delay (a : Date) (c l : Bool) (d r : Date) (h : d ≤ bodyDeadline a c) :
    avocationAdmissible a c l (some d) r = false := by
  have : ¬ (bodyDeadline a c < d) := by
    show ¬ ((bodyDeadline a c).key < d.key)
    have : d.key ≤ (bodyDeadline a c).key := h
    omega
  simp [avocationAdmissible, this]

/-- Latest avocation request: 55 days after autuação (85 in complex cases). -/
theorem avocation_latest (complex : Bool) :
    bodyDecisionDays complex + avocationDays = if complex then 85 else 55 := by
  cases complex <;> rfl

/-! ## Anexo, art. 8 — appeals from arbitral decisions -/

/-- Necessary or voluntary arbitration. -/
inductive Arbitration
  | necessary
  | voluntary
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 1 e n.º 3 (vigor 1900-01-01). Appeal to the Tribunal Central Administrativo: unless the parties chose the câmara de recurso; renounced in voluntary arbitration. -/
def appealToTCA (k : Arbitration) (choseChamber : Bool) : Bool :=
  k == .necessary && !choseChamber

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 1 e n.º 3 (vigor 1900-01-01). Appeal to the câmara de recurso: by agreement of the parties; renounced in voluntary arbitration. -/
def appealToChamber (k : Arbitration) (choseChamber : Bool) : Bool :=
  k == .necessary && choseChamber

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Days within which the TCA decides the appeal (urgent process, devolutive effect only). -/
def tcaDecisionDays : Nat := 45

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The TCA appeal has merely devolutive effect. -/
def tcaAppealSuspensive : Bool := false

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Appeal to the Constitutional Court and LAV impugnation remain available in all cases. -/
def constitutionalAndLavAvailable (_k : Arbitration) : Bool := true

/-- Courts competent for the appeal (n.º 1) and impugnation (n.º 4). -/
inductive Court
  | tcaSul
  | relacaoDomicile   -- Relação of the domicile of the person against whom the award is invoked
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 5 (vigor 1900-01-01). TCA Sul for awards in necessary arbitration, the Relação of the domicile for voluntary arbitration. -/
def competentCourt : Arbitration → Court
  | .necessary => .tcaSul
  | .voluntary => .relacaoDomicile

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Challenging the award never affects the sporting effects already executed. -/
def challengeAffectsSportingEffects : Bool := false

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Appeal from the câmara de recurso to the STA when it contradicts, on the same fundamental question of law and legislation, a TCA or STA judgment. -/
def appealToSTA (chamberDecision contradiction : Bool) : Bool := chamberDecision && contradiction

/-- Source: Lei 74/2013 [anexo] art. 8 n.º 8 (vigor 1900-01-01). The STA appeal period runs from the notification of the arbitral decision. -/
def staPeriodRunsFromArbitralNotification : Bool := true

/-- TCA appeal and câmara de recurso are alternatives in necessary arbitration, and both closed in voluntary
arbitration; there, the Relação is competent only for the n.º 4 impugnation. -/
theorem appeal_routes (k : Arbitration) (c : Bool) :
    !(appealToTCA k c && appealToChamber k c) = true ∧
    (k = .necessary → (appealToTCA k c || appealToChamber k c) = true) ∧
    (k = .voluntary → appealToTCA k c = false ∧ appealToChamber k c = false ∧
      competentCourt k = .relacaoDomicile ∧ constitutionalAndLavAvailable k = true) := by
  cases k <;> cases c <;> decide

/-! ## Anexo, arts. 10, 12, 13, 15, 17 — Conselho de Arbitragem Desportiva and TAD bodies -/

/-- Designating entities of the Conselho (art. 10 n.º 1 a)–h)). -/
inductive Designator
  | cop | cdp | cnd | csm | cstaf | csmp | crup | oa
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Number of Conselho members designated by each entity. -/
def designatedBy : Designator → Nat
  | .cop => 2 | .cdp => 2 | .cnd => 1 | .csm => 1 | .cstaf => 1 | .csmp => 1 | .crup => 1 | .oa => 1

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Total membership: 11, i.e. the 10 designated plus the TAD president. -/
def councilSize : Nat := 11

def allDesignators : List Designator := [.cop, .cdp, .cnd, .csm, .cstaf, .csmp, .crup, .oa]

/-- The listed designations add up to the "10 dos quais assim designados", and with the president to 11. -/
theorem council_composition_consistent :
    (allDesignators.map designatedBy).foldl (· + ·) 0 = 10 ∧
    (allDesignators.map designatedBy).foldl (· + ·) 0 + 1 = councilSize := by
  decide

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Conselho mandate: three years, renewable for two identical periods. -/
def councilTermYears : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Mandate of the TAD president and vice-president: three years, renewable for two identical periods. -/
def presidencyTermYears : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Mandate of the two vogais of the conselho diretivo: three years, renewable for two identical periods. -/
def vogalTermYears : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 4, art. 13 n.º 2, art. 15 n.º 2 (vigor 1900-01-01). Maximum number of terms: the first plus two renewals. -/
def maxTerms : Nat := 3

/-- A new term may start only if fewer than `maxTerms` were served. -/
def mayStartTerm (served : Nat) : Bool := served < maxTerms

/-- Any admissible sequence of terms totals at most nine years. -/
theorem max_tenure_nine (served : Nat) (h : mayStartTerm served = true) :
    (served + 1) * councilTermYears ≤ 9 := by
  simp [mayStartTerm, maxTerms, councilTermYears] at *
  omega

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 5 (vigor 1900-01-01). A member filling a vacancy only completes the predecessor's mandate: its end is unchanged. -/
def vacancyMandateEnd (predecessorEnd : Date) : Date := predecessorEnd

/-- Roles relevant to the incompatibility of art. 10 n.º 6. -/
inductive Role
  | tadPresident
  | tadVicePresident
  | designatedCouncilMember
  | listArbiter
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Who sits on the Conselho. -/
def councilMember : Role → Bool
  | .tadPresident => true
  | .designatedCouncilMember => true
  | _ => false

/-- Source: Lei 74/2013 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Conselho members may not act as arbiters, lawyers or representatives in TAD disputes. -/
def mayActAsArbiterOrCounsel (r : Role) : Bool := !councilMember r

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Members of the câmara de recurso: the TAD president (or the vice-president in substitution) besides eight list arbiters. -/
def chamberMember : Role → Bool
  | .tadPresident => true
  | .tadVicePresident => true
  | .listArbiter => true
  | .designatedCouncilMember => false

/-- If sitting on the câmara de recurso counts as acting as an arbiter, the TAD president is both required to
sit (art. 19 n.º 1) and barred (art. 10 n.ºs 2 and 6). Under the "presiding, non-arbitral seat" reading there is
no clash (see the header note). -/
theorem president_chamber_clash_if_arbitral :
    chamberMember .tadPresident = true ∧ mayActAsArbiterOrCounsel .tadPresident = false ∧
    mayActAsArbiterOrCounsel .tadVicePresident = true := by
  decide

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The Conselho meets each semester and when convened by its president, on his own initiative or at the request of at least half of its members. -/
def councilConvened (byPresident : Bool) (members requesting : Nat) : Bool :=
  byPresident || decide (members ≤ 2 * requesting)

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Quorum: at least half of the members present. -/
def quorate (members present : Nat) : Bool := decide (members ≤ 2 * present)

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Majority of votes, the president having a casting vote. -/
def majorityWithCasting (inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  decide (against < inFavour) || (inFavour == against && presidentInFavour)

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Matters of art. 11 a), c) and f) need the approval of two thirds of the members in office. -/
def qualifiedApproval (inOffice inFavour : Nat) : Bool := decide (2 * inOffice ≤ 3 * inFavour)

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 4 (vigor 1900-01-01). A member is barred when the matter concerns an arbitration involving an entity he belongs to or represents (a), a lawyer of his firm (b), or a party with whom he has a relation that would ground excuse or suspicion (c, decided by the Conselho). -/
def impeded (entityLink sameFirm escusaRelation : Bool) : Bool := entityLink || sameFirm || escusaRelation

/-- Source: Lei 74/2013 [anexo] art. 12 n.º 2 e n.º 3 (vigor 1900-01-01). Outcome of a Conselho deliberation (votes counted only among non-impeded members present). -/
def councilPasses (members inOffice present inFavour against : Nat) (presidentInFavour qualifiedMatter : Bool) : Bool :=
  quorate members present && majorityWithCasting inFavour against presidentInFavour &&
    (!qualifiedMatter || qualifiedApproval inOffice inFavour)

/-- With 11 members in office, a qualified matter needs 8 votes; if 4 or more are impeded (n.º 4) it cannot pass. -/
theorem qualified_blocked_by_four_impediments (impededCount inFavour : Nat) (hi : 4 ≤ impededCount)
    (hv : inFavour + impededCount ≤ 11) : qualifiedApproval 11 inFavour = false := by
  simp [qualifiedApproval]
  omega

/-- The minimum quorum for 11 members is 6 present. -/
theorem council_min_quorum : quorate 11 6 = true ∧ quorate 11 5 = false := by decide

/-- Source: Lei 74/2013 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Exclusion of an arbiter from the list: two thirds of the Conselho members, with well-founded reasons (e.g. refusal or permanent incapacity). -/
def arbiterExclusion (councilMembers inFavour : Nat) (foundedReasons : Bool) : Bool :=
  foundedReasons && decide (2 * councilMembers ≤ 3 * inFavour)

/-- The two two-thirds bases (art. 12 n.º 3: in office; art. 22 n.º 2: members) coincide without vacancies,
and with vacancies art. 22 is the stricter one. -/
theorem exclusion_base_vs_qualified (m e f : Nat) (he : e ≤ m) :
    arbiterExclusion m f true = true → qualifiedApproval e f = true := by
  simp [arbiterExclusion, qualifiedApproval]
  omega

/-- Source: Lei 74/2013 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The TAD president and vice-president are elected by the plenary of arbiters from among the arbiters. -/
def eligibleForPresidency (isListArbiter : Bool) : Bool := isListArbiter

/-- Source: Lei 74/2013 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The conselho diretivo: president, vice-president, two vogais and the secretary-general. -/
def boardSize : Nat := 1 + 1 + 2 + 1

/-- Source: Lei 74/2013 [anexo] art. 15 n.º 2 (vigor 1900-01-01). One vogal is elected by the plenary of arbiters from its members, the other designated by the Conselho Nacional do Desporto. -/
inductive VogalOrigin
  | electedByArbiters
  | designatedByCND
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The two vogais must come one from each origin. -/
def vogaisValid (v1 v2 : VogalOrigin) : Bool := v1 != v2

/-- Source: Lei 74/2013 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The conselho diretivo meets monthly and when convened by the TAD president. -/
def boardMeetsOrdinarilyPerYear : Nat := 12

/-- Source: Lei 74/2013 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Board deliberations: quorum of half its members, majority of votes, president's casting vote. -/
def boardPasses (present inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  quorate boardSize present && majorityWithCasting inFavour against presidentInFavour

/-- The five-member board needs three present; a 1–1 vote among two members never passes for lack of quorum. -/
theorem board_quorum : quorate boardSize 3 = true ∧ quorate boardSize 2 = false ∧
    ∀ p, boardPasses 2 1 1 p = false := by
  refine ⟨by decide, by decide, ?_⟩
  intro p; cases p <;> decide

/-! ## Anexo, arts. 19, 20, 22, 23, 26 — câmara de recurso and arbiters -/

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 1 (vigor 1900-01-01). The câmara de recurso: the president (or vice-president) plus eight arbiters designated by the Conselho. -/
def chamberArbiters : Nat := 8

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Every two years half of the eight arbiters are replaced; at the first renewal those leaving are drawn by lot. -/
def chamberRenewalYears : Nat := 2

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Arbiters replaced at each renewal. -/
def chamberReplacedPerRenewal : Nat := chamberArbiters / 2

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Years served on the câmara: 2 for the half drawn at the first renewal, else two renewal intervals. -/
def chamberSeatYears (drawnAtFirstRenewal : Bool) : Nat :=
  if drawnAtFirstRenewal then chamberRenewalYears else 2 * chamberRenewalYears

/-- Source: Lei 74/2013 [anexo] art. 19 n.º 3 (vigor 1900-01-01). The designated arbiter must accept; he must then sit in every appeal unless an impediment, recusal or other specific reason recognised by the TAD president. -/
def mustSitInAppeal (accepted impedimentRecognised : Bool) : Bool := accepted && !impedimentRecognised

/-- Source: Lei 74/2013 [anexo] art. 20 n.º 1 (vigor 1900-01-01). At most 40 arbiters on the TAD list. -/
def maxArbiters : Nat := 40

/-- Source: Lei 74/2013 [anexo] art. 20 n.º 2 e n.º 3 (vigor 1900-01-01). Eligibility for the list: natural, fully capable person; jurist or qualified sports personality of recognised integrity and competence; approved by the Conselho. -/
def arbiterEligible (naturalPerson fullyCapable jurist qualifiedSportsPersonality integrityAndCompetence approvedByCouncil : Bool) : Bool :=
  naturalPerson && fullyCapable && (jurist || qualifiedSportsPersonality) && integrityAndCompetence && approvedByCouncil

/-- Source: Lei 74/2013 [anexo] art. 20 n.º 1 (vigor 1900-01-01). A list is admissible in size. -/
def listSizeOk (n : Nat) : Bool := n ≤ maxArbiters

/-- Source: Lei 74/2013 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Arbiters are designated for a renewable period of four years. -/
def arbiterTermYears : Nat := 4

/-- Source: Lei 74/2013 [anexo] art. 22 n.º 3 (vigor 1900-01-01). A replacement for an excluded arbiter is included for the quadrennium in course: his term ends with it. -/
def replacementTermEnd (quadrenniumEnd : Date) : Date := quadrenniumEnd

/-- Outside the first renewal, a câmara seat lasts exactly one arbiter term; the câmara always fits in the list. -/
theorem chamber_seat_matches_arbiter_term :
    chamberSeatYears false = arbiterTermYears ∧ chamberSeatYears true < arbiterTermYears ∧
    chamberReplacedPerRenewal = 4 ∧ listSizeOk chamberArbiters = true := by
  decide

/-- Source: Lei 74/2013 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Days to declare acceptance in writing after the communication of the designation. -/
def acceptanceDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The designation is accepted if acceptance is declared within 3 days, or the intention to act is otherwise revealed in that period; otherwise it is deemed refused. -/
def designationAccepted (c : Calendar) (communicated : Date) (declaredOn : Option Date)
    (otherwiseRevealedInTime : Bool) : Bool :=
  otherwiseRevealedInTime ||
    match declaredOn with
    | some d => withinPeriod c communicated acceptanceDays d
    | none => false

/-- Source: Lei 74/2013 [anexo] art. 23 n.º 1 e n.º 3 (vigor 1900-01-01). Nobody must act as arbiter; once accepted, excuse is legitimate only on a supervening cause making it impossible; an unjustified excuse makes the arbiter liable. -/
def liableForExcuse (accepted supervening : Bool) : Bool := accepted && !supervening

/-- Silence with no other sign of acceptance is refusal. -/
theorem silence_is_refusal (c : Calendar) (t : Date) : designationAccepted c t none false = false := rfl

/-- Source: Lei 74/2013 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Days to set out in writing the grounds for recusing an arbiter, from knowledge of the constitution of the panel or of the grounds. -/
def recusalDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 26 n.º 1 (vigor 1900-01-01). A recusal is on time if filed within 3 days of the later of the two moments of knowledge the party invokes. -/
def recusalOnTime (c : Calendar) (knowledge : Date) (filed : Date) : Bool :=
  withinPeriod c knowledge recusalDays filed

/-- Source: Lei 74/2013 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Maximum days for the TAD president to decide a contested recusal. -/
def recusalDecisionDays : Nat := 5

/-- Source: Lei 74/2013 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The president decides only if the arbiter does not step down and the designating party insists. -/
def presidentDecidesRecusal (arbiterRenounces partyInsists : Bool) : Bool := !arbiterRenounces && partyInsists

/-- Source: Lei 74/2013 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The president's recusal decision cannot be appealed. -/
def recusalDecisionAppealable : Bool := false

/-! ## Anexo, arts. 41, 43, 44, 47, 48 — procedure -/

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Interim measures require a well-founded fear of serious and hardly reparable harm. -/
def interimGrantable (seriousIrreparableHarmFear requestedWithInitialOrDefence : Bool) : Bool :=
  seriousIrreparableHarmFear && requestedWithInitialOrDefence

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 4 (vigor 1900-01-01). Interim measures are requested with the initial request or with the defence. -/
def interimRequestTimely (withInitialRequest withDefence : Bool) : Bool := withInitialRequest || withDefence

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 2 e n.º 3 (vigor 1900-01-01). Necessary arbitration: the TAD alone may grant interim measures; voluntary: recourse to the TAD bars them elsewhere. Either way, no other jurisdiction. -/
def otherJurisdictionMayGrant (_k : Arbitration) : Bool := false

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 5 (vigor 1900-01-01). The respondent is heard, with 5 days, unless hearing seriously endangers the measure. -/
def respondentHearingDays (seriousRisk : Bool) : Option Nat := if seriousRisk then none else some 5

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 6 (vigor 1900-01-01). The interim procedure is urgent: decided within 5 days of receipt, opposition or hearing. -/
def interimDecisionDays : Nat := 5

/-- Nature of the dispute, deciding who rules on interim measures before the panel exists (art. 41 n.º 7). -/
inductive DisputeNature
  | administrative
  | civil
  deriving DecidableEq, Repr

/-- Interim-measure deciders. -/
inductive InterimDecider
  | tadPanel
  | presidentTCASul
  | presidentRelacaoLisboa
  deriving DecidableEq, Repr

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 7 (vigor 1900-01-01). Before distribution or panel constitution, the president of TCA Sul or of the Relação de Lisboa decides, by the nature of the dispute. -/
def interimDecider (panelConstituted : Bool) (n : DisputeNature) : InterimDecider :=
  if panelConstituted then .tadPanel
  else match n with
    | .administrative => .presidentTCASul
    | .civil => .presidentRelacaoLisboa

/-- Source: Lei 74/2013 [anexo] art. 41 n.º 8 (vigor 1900-01-01). The grant may be conditioned on a sufficient guarantee by the applicant (discretionary). -/
def grantWithGuarantee (granted guaranteeRequired guaranteeGiven : Bool) : Bool :=
  granted && (!guaranteeRequired || guaranteeGiven)

/-- Source: Lei 74/2013 [anexo] art. 43 n.º 4 (vigor 1900-01-01). On a reasoned request the panel may grant up to 5 days to complete the indication of evidence. -/
def evidenceCompletionPeriodOk (reasonedRequest : Bool) (days : Nat) : Bool := reasonedRequest && days ≤ 5

/-- Source: Lei 74/2013 [anexo] art. 44 n.º 1 e n.º 2 (vigor 1900-01-01). The award is decided by majority with all arbiters taking part; without a majority the presiding arbiter decides. Votes are outcome labels. -/
def awardOutcome (votes : List Nat) (presidentVote : Nat) : Nat :=
  match votes.find? (fun o => decide (votes.length < 2 * votes.count o)) with
  | some o => o
  | none => presidentVote

/-- On a three-arbiter panel split three ways, the presiding arbiter's vote is the award. -/
theorem split_panel_president_decides (a b c : Nat) (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    awardOutcome [a, b, c] c = c := by
  simp [awardOutcome, List.find?, hab, hac, hbc, Ne.symm hab, Ne.symm hac, Ne.symm hbc]

/-- Two of three arbiters agreeing outvote the president. -/
theorem two_outvote_president (a p : Nat) : awardOutcome [a, a, p] p = a := by
  by_cases h : a = p
  · subst h; simp [awardOutcome, List.find?]
  · simp [awardOutcome, List.find?, Ne.symm h]

/-- Source: Lei 74/2013 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Days to request correction, annulment or clarification of the award after its notification. -/
def correctionRequestDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Grounds: material error, missing art. 46 element or contradiction, obscurity or ambiguity. -/
def correctionGround (materialError missingElementOrContradiction obscurity : Bool) : Bool :=
  materialError || missingElementOrContradiction || obscurity

/-- Source: Lei 74/2013 [anexo] art. 47 n.º 2 (vigor 1900-01-01). The other party and counter-interested parties have 3 days; then the panel decides in 5. -/
def correctionHearingDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 47 n.º 2 (vigor 1900-01-01). Days for the panel's decision on the request. -/
def correctionDecisionDays : Nat := 5

/-- Source: Lei 74/2013 [anexo] art. 47 n.º 1 (vigor 1900-01-01). A correction request is admissible if on a ground and in time. -/
def correctionAdmissible (c : Calendar) (notified filed : Date) (ground : Bool) : Bool :=
  ground && withinPeriod c notified correctionRequestDays filed

/-- Source: Lei 74/2013 [anexo] art. 48 (vigor 1900-01-01). Days to bring the impugnation action of art. 8 n.º 4. -/
def impugnationDays : Nat := 15

/-- Source: Lei 74/2013 [anexo] art. 48 (vigor 1900-01-01). The action is timely within 15 days of the notification of the award or, if there was one, of the art. 47 decision. -/
def impugnationOnTime (c : Calendar) (awardNotified : Date) (correctionNotified : Option Date) (filed : Date) : Bool :=
  withinPeriod c (correctionNotified.getD awardNotified) impugnationDays filed

/-! ## Anexo, arts. 54–57 — necessary arbitration procedure -/

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 1 (vigor 1900-01-01). The instance is constituted when the initial request is received by the TAD secretariat (or the file is remitted). -/
def instanceStart (receivedBySecretariat : Date) : Date := receivedBySecretariat

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Days to file the initial request in an appeal under art. 4 n.º 3 a) or b), from notification of the act to the applicant. -/
def initialRequestDays : Nat := 10

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Timeliness of the initial request in appeal cases. -/
def initialRequestOnTime (c : Calendar) (actNotified filed : Date) : Bool :=
  withinPeriod c actNotified initialRequestDays filed

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Required content of the initial request (a)–f)). -/
structure InitialRequest where
  partiesIdentified : Bool
  notificationAddress : Bool
  factsLawClaims : Bool
  evidenceReferred : Bool
  valueOfCase : Bool
  arbiterDesignated : Bool

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 3 (vigor 1900-01-01). All mandatory elements present. -/
def requestComplete (r : InitialRequest) : Bool :=
  r.partiesIdentified && r.notificationAddress && r.factsLawClaims && r.evidenceReferred &&
    r.valueOfCase && r.arbiterDesignated

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Days to make good a missing arbitration fee. -/
def feeCureDays : Nat := 3

/-- Source: Lei 74/2013 [anexo] art. 54 n.º 4 e n.º 5 (vigor 1900-01-01). The request is admitted if the fee is paid (or the omission cured within 3 days) and it is complete (or completed in the period fixed after an invitation). -/
def requestAdmitted (feePaidOrCured : Bool) (r : InitialRequest) (completedAfterInvitation : Bool) : Bool :=
  feePaidOrCured && (requestComplete r || completedAfterInvitation)

/-- Source: Lei 74/2013 [anexo] art. 55 n.º 1 (vigor 1900-01-01). The respondent has 10 days from citation to contest; no counterclaim. -/
def contestDays : Nat := 10

/-- Source: Lei 74/2013 [anexo] art. 55 n.º 1 (vigor 1900-01-01). No counterclaim is allowed. -/
def counterclaimAllowed : Bool := false

/-- Source: Lei 74/2013 [anexo] art. 55 n.º 1 e n.º 3 (vigor 1900-01-01). The contestation counts if filed in time and the fee is paid with it. -/
def contestationCounts (c : Calendar) (cited filed : Date) (feePaid : Bool) : Bool :=
  feePaid && withinPeriod c cited contestDays filed

/-- Source: Lei 74/2013 [anexo] art. 55 n.º 4 e art. 56 n.º 4 (vigor 1900-01-01). Failure to contest (or of counter-interested parties to speak) has no default effect: the Tribunal decides on the file. -/
def defaultJudgment (_noContestation : Bool) : Bool := false

/-- Source: Lei 74/2013 [anexo] art. 56 n.º 1 (vigor 1900-01-01). The claimant may reply within 10 days, only on the exceptions raised. -/
def replyDays : Nat := 10

/-- Source: Lei 74/2013 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Admissibility of a reply. -/
def replyAdmissible (c : Calendar) (cited filed : Date) (onlyExceptions : Bool) : Bool :=
  onlyExceptions && withinPeriod c cited replyDays filed

/-- Source: Lei 74/2013 [anexo] art. 56 n.º 2 e n.º 3 (vigor 1900-01-01). Counter-interested parties designate an arbiter and may speak within 10 days; their submission is admitted only with the fee. -/
def counterInterestedSubmissionAdmitted (c : Calendar) (cited filed : Date) (feePaid : Bool) : Bool :=
  feePaid && withinPeriod c cited 10 filed

/-- Source: Lei 74/2013 [anexo] art. 57 n.º 4 (vigor 1900-01-01). If the parties agree on written pleadings, they file them within 10 days. -/
def writtenPleadingsOnTime (c : Calendar) (agreedWritten : Bool) (notified filed : Date) : Bool :=
  agreedWritten && withinPeriod c notified 10 filed

/-- Source: Lei 74/2013 [anexo] art. 57 n.º 5 (vigor 1900-01-01). Expert opinions may be joined up to the presentation of the pleadings. -/
def opinionAdmissible (joined pleadings : Date) : Bool := decide (joined ≤ pleadings)

/-- Art. 54 n.º 2 and art. 4 n.º 5: the initial request after a decision and the avocation request after a
missed deadline both get 10 days, and the respondent's contestation period is the same. -/
theorem ten_day_symmetry : initialRequestDays = avocationDays ∧ contestDays = initialRequestDays ∧
    replyDays = contestDays := by decide

end Law.Acts.Lei_74_2013.P013
