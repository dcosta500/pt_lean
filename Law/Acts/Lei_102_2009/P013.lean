import Law.Common
import Law.Idades.Ages
import Law.Eleicoes.Hondt
import Law.Trabalho.Contraordenacoes

/-!
# Lei n.º 102/2009 (regime jurídico da promoção da segurança e saúde no trabalho), batch 013

## Articles formalized
Art. 3 (scope; independent-worker regime for family farms, artisans and small fishing; principles-only cases),
art. 14 n.ºs 2, 3, 6, 7 (mandatory/optional inquiries; 30-day delivery of a delegated maritime report),
art. 18 (written consultation at least once a year, 15-day parecer extendable by the employer, tacit satisfaction,
written reasons for e)–h), coima classes), art. 21 (admissible lists, 20 % subscription, list composition, the
n.º 4 ceiling table, the n.º 5 maritime count, three-year mandate, substitution, five-hour monthly credit, D'Hondt
allocation imported from `Law.Eleicoes.Hondt`), art. 27 (promoters, "100 ou 20 %" convocation, 90-day notice),
art. 29 (electoral commission: ranking rules for president and secretary, size, 5-day and 48-hour deadlines),
art. 30 (5–15 day list period, majority with casting vote), art. 31 (48-hour delivery of the caderno, coima),
art. 32 (5-day complaint window, 10-day decision), art. 33 (5-day admission decision, 48-hour cure, letters in order
of presentation), art. 34 (ballots in the 15 days before the vote), art. 35 (one section per establishment with ≥ 10
workers, ≤ 500 voters per section, coimas), art. 36 (3–5 hour voting, closing ≤ 21h, schedule 5 days before, night
shift first, dispersed establishments, coimas), art. 39 (15-day posting and remittance, coima), art. 46 (records,
40-year retention, transfer on cessation, coima), art. 49 (prohibited agents: two permitted purposes, 15-day prior
notice, shorter for elimination if justified), art. 66 (conditions prohibited to minors; discotheques under 16),
art. 68 (conditioned activities only from 16, employer assessment and communication, coimas), arts. 69–72 (the
conditioned physical, biological, chemical agents and working conditions, with the 85 dB(A), 0/42 ºC and 15 kg
thresholds; art. 72 n.º 2 joint liability), art. 73-B n.ºs 5–7 (5-year documentation, coima grave, who is liable),
art. 76 (groups that may use the SNS; proof and costs).

## Modelling choices and readings
* Day periods are `Nat` day numbers; a period of `n` days after `e` is met by an act on day `≤ e + n`. Hour periods
  (48 hours) are in hours. Times of day are minutes after midnight.
* Judgment facts ("particularmente grave", "devidamente fundamentado", "compatíveis com a sua especificidade",
  "atividade de risco elevado", microempresa/pequena empresa) are `Bool` inputs.
* Labour coima severity reuses `Law.Trabalho.Contraordenacoes.Grav`; the minor/age notions reuse
  `Law.Idades.Ages` (`Age`, `minor`, `olderR2`).
* Art. 27 n.º 2 «no mínimo, por 100 ou 20 %» is read as: either threshold suffices.
* Art. 21 n.º 5 d) «demais marítimos» is read as the seafarers not counted under a)–c) (ships with fewer than five,
  or not on board), to which the n.º 4 table applies; with none left the count is 0.
* Art. 29 n.º 1 b) «menos antiguidade na empresa, desde que superior a dois anos» is read as the least senior among
  workers with more than two years (`olderR2 2`).
* Art. 32 n.º 2: the 10 days run from the complaint (the text does not say); art. 36 n.º 3 «cinco dias antes» is read
  as at least five days before.
* Art. 68 n.º 1 is drafted as «O menor com idade igual ou superior a 16 anos só pode realizar as actividades …
  referidas na presente subsecção»; it is read, with arts. 69–72, as: the conditioned activities may be done by a
  minor only from 16 and only if the employer complies with n.º 2.
* Art. 70: biological groups 3 and 4 are not conditioned *here*; `exposureStatus` returns `notInSubsection` for
  them (their regime lies outside this batch), never "permitted".

## Notes (not findings)
* `art29_no_secretary_if_all_junior`, `art29_president_may_be_secretary`: in a company where no worker has more than
  two years' seniority (e.g. any company in its first two years) nobody satisfies art. 29 n.º 1 b); and when only
  one worker has more than two years, that worker is both the president (most senior) and the only possible
  secretary. N.º 2 covers only refusal; art. 30 n.º 2 i) (the commission resolves «dúvidas e omissões») can fill the
  gap once the commission exists, so this is recorded as a drafting gap, not a finding.
* `fishing_scope_differs`: art. 3 n.º 2 counts vessels «com comprimento inferior a 15 m», art. 76 n.º 1 e) vessels
  «até esse comprimento»; a 15.00 m vessel is counted only by art. 76. The two articles serve different purposes
  (applicable regime vs. SNS route), so the divergence is a drafting difference at a single boundary length.
* `art21_maritime_exceeds_general_ceiling`: the n.º 5 maritime count is not bounded by the n.º 4 ceiling (three
  ships of 201 seafarers give 15 representatives, against 5 under n.º 4 for 603 workers and a table maximum of 7); n.º 5 is the special rule, so this is by design.
* `art21_at_most_five_worker_lists`: the 20 % subscription and the one-list-per-worker rule allow at most five
  non-union lists.
* `art27_vs_art21_threshold`: in a company of 1000 workers, 100 workers can convene the election (art. 27 n.º 2) but
  a list they subscribe is not admissible (art. 21 n.º 2 needs 200).
* Art. 66 n.º 1 m) («clubes nocturnos e similares», all minors) and n.º 2 («discotecas e similares», under 16) overlap
  if discotheques are «similares» to night clubs; then n.º 2 adds nothing. Modelled literally as distinct items.
* `art36_opening_no_later_than_18h`: 3 hours minimum and 21h closing force the polls to open by 18h.

## Left out
Art. 3 n.º 1 a) (all branches: no condition); art. 14 n.ºs 1, 4, 5 (competence, rights to make observations);
art. 18 n.ºs 2 and 7 (access to information, proposals at any time: only via the n.º 9 coima); art. 30 n.º 2 a)–h)
(tasks); art. 33 n.ºs 1, 5; art. 34 n.º 3; art. 36 n.º 8; art. 39 n.º 2; art. 46 n.ºs 2, 5; art. 49 n.ºs 2, 5, 6;
art. 73-B n.ºs 1–4 (task list); the coima frames themselves (Código do Trabalho art. 554, in
`Law.Trabalho.Contraordenacoes`).
-/

namespace Law.Acts.Lei_102_2009.P013

open Law.Idades.Ages (Age minor olderR2)
open Law.Trabalho.Contraordenacoes (Grav)

/-! ## Art. 3 — scope -/

inductive Sector | privado | cooperativoSocial | outro
  deriving DecidableEq, Repr

inductive WorkerKind | employee | independent | domestic | economicallyDependent | other
  deriving DecidableEq, Repr

inductive Regime | full | independentRegime | principlesOnly | notCovered
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 3 n.º 2 (vigor 2014-02-27). Fishing branch: the armador operates at most two
vessels shorter than 15 m (lengths in cm, literal count of vessels < 1500 cm). -/
def smallFishing (fleetCm : List Nat) : Bool := (fleetCm.filter (· < 1500)).length ≤ 2

/-- Source: Lei 102/2009 [corpo] art. 3 n.ºs 1–3 (vigor 2014-02-27). Which regime of the law applies:
a displacing special regime excludes it; private/cooperative/social sectors only; family farms, artisans in own
premises and small fishing get the independent-worker regime; domestic service and economically dependent work
get the principles, if compatible. -/
def art3Regime (specialRegimeDisplaces : Bool) (sector : Sector) (kind : WorkerKind)
    (familyFarm artisanOwnPremises : Bool) (fishingFleetCm : Option (List Nat))
    (compatible : Bool) : Regime :=
  if specialRegimeDisplaces then .notCovered
  else match kind with
    | .domestic | .economicallyDependent => if compatible then .principlesOnly else .notCovered
    | .other => .notCovered
    | _ =>
      if sector = .outro then .notCovered
      else if familyFarm || artisanOwnPremises ||
              (match fishingFleetCm with | some f => smallFishing f | none => false)
        then .independentRegime
      else if kind = .independent then .independentRegime
      else .full

/-! ## Art. 14 — inquiries -/

/-- Source: Lei 102/2009 [corpo] art. 14 n.ºs 2–3 (vigor 2015-11-01). The labour inspectorate must hold an
inquiry into a fatal or particularly grave accident; health/social-security bodies may inquire into occupational
disease or other harm to health. -/
def inspectorateMustInquire (fatal particularlyGrave : Bool) : Bool := fatal || particularlyGrave
def healthBodiesMayInquire (occupationalDiseaseOrHarm : Bool) : Bool := occupationalDiseaseOrHarm

/-- Source: Lei 102/2009 [corpo] art. 14 n.ºs 6–7 (vigor 2015-11-01). For an inquiry on a ship under the Maritime
Labour Convention delegated under n.º 6 b), the report goes to the competent body within 30 days of conclusion. -/
def maritimeReportOnTime (delegated : Bool) (concludedDay deliveredDay : Nat) : Bool :=
  !delegated || (concludedDay ≤ deliveredDay && deliveredDay ≤ concludedDay + 30)

/-! ## Art. 18 — consultation of workers -/

inductive Matter18 | a | b | c | d | e | f | g | h | i | j | l | m
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 18 n.º 1 (vigor 2014-02-27). Duty met in a year: written consultation, at
least once, of the SST representatives or, failing them, the workers themselves. -/
def consultationDutyMet (writtenConsultationsInYear : Nat) : Bool := 1 ≤ writtenConsultationsInYear

/-- Source: Lei 102/2009 [corpo] art. 18 n.º 3 (vigor 2014-02-27). Parecer deadline: 15 days from the request, or a
longer period set by the employer. -/
def parecerDeadline (employerPeriod : Option Nat) : Nat :=
  match employerPeriod with
  | some p => max 15 p
  | none => 15

/-- Source: Lei 102/2009 [corpo] art. 18 n.ºs 3 and 5 (vigor 2014-02-27). The consultation requirement is met once
the parecer is delivered, or once the deadline has run without it. -/
def consultationSatisfied (requestDay : Nat) (employerPeriod : Option Nat) (parecerDay : Option Nat)
    (today : Nat) : Bool :=
  match parecerDay with
  | some p => p ≤ today
  | none => requestDay + parecerDeadline employerPeriod < today

/-- Source: Lei 102/2009 [corpo] art. 18 n.º 4 (vigor 2014-02-27). Rejecting the parecer on matters e), f), g), h)
must be reasoned in writing. -/
def writtenReasonsRequired (mt : Matter18) (parecerAccepted : Bool) : Bool :=
  !parecerAccepted && (mt = .e || mt = .f || mt = .g || mt = .h)

/-- Source: Lei 102/2009 [corpo] art. 18 n.ºs 8–9 (vigor 2014-02-27). Severity of the violation of each n.º:
n.º 1 muito grave; n.ºs 2, 4, 6 leve. -/
def art18Severity : Nat → Option Grav
  | 1 => some .mg
  | 2 | 4 | 6 => some .leve
  | _ => none

theorem art18_tacit_never_before_15 (r : Nat) (ep : Option Nat) (t : Nat) :
    consultationSatisfied r ep none t = true → r + 15 < t := by
  unfold consultationSatisfied parecerDeadline
  cases ep <;> simp <;> omega

/-! ## Art. 21 — SST representatives -/

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 4 (vigor 2015-11-01). Ceiling on the number of representatives by
company size (unless the collective instrument provides otherwise). -/
def maxReps (n : Nat) : Nat :=
  if n < 61 then 1 else if n ≤ 150 then 2 else if n ≤ 300 then 3 else if n ≤ 500 then 4
  else if n ≤ 1000 then 5 else if n ≤ 1500 then 6 else 7

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 4 (vigor 2015-11-01). Representatives elected within the ceiling, or
any number fixed by the collective instrument. -/
def repsWithinCeiling (n reps : Nat) (irctProvides : Bool) : Bool := irctProvides || reps ≤ maxReps n

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 5 a)–c) (vigor 2015-11-01). Representatives per ship with `s`
seafarers. -/
def shipReps (s : Nat) : Nat :=
  if s < 5 then 0 else if s < 50 then 1 else if s ≤ 200 then 3 else 5

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 5 (vigor 2015-11-01). Count for a company operating MLC ships: per-ship
counts plus, for the remaining seafarers (n.º 5 d)), the n.º 4 table. -/
def maritimeReps (ships : List Nat) (seafarersOffShips : Nat) : Nat :=
  let perShip := (ships.map shipReps).sum
  let rest := seafarersOffShips + ((ships.filter (· < 5)).sum)
  perShip + (if rest = 0 then 0 else maxReps rest)

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 2 (vigor 2015-11-01). A list may run if presented by a union with
represented workers, or subscribed by at least 20 % of the company's workers. -/
def listAdmissible (byUnionWithMembers : Bool) (subscribers workers : Nat) : Bool :=
  byUnionWithMembers || workers ≤ 5 * subscribers

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 3 (vigor 2015-11-01). Effective candidates equal to the seats and as
many substitutes. -/
def listCompositionOk (seats effective substitutes : Nat) : Bool := effective == seats && substitutes == seats

/-- Source: Lei 102/2009 [corpo] art. 21 n.º 1 (vigor 2015-11-01). Seats per list by the D'Hondt method. -/
def allocate (votes : List Nat) (seats : Nat) : List Nat := Law.Eleicoes.Hondt.seatsL votes seats

inductive SubstReason | renuncia | impedimentoDefinitivo | outro
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 21 n.ºs 6–8 (vigor 2015-11-01). Three-year mandate (years since election),
substitution only on renunciation or definitive impediment, five hours of credit per month. -/
def inMandate (yearsSinceElection : Nat) : Bool := yearsSinceElection < 3
def substitutionAllowed (r : SubstReason) : Bool := r != .outro
def creditUsedOk (hoursUsedInMonth : Nat) : Bool := hoursUsedInMonth ≤ 5

theorem maxReps_mono : ∀ m n, m ≤ n → maxReps m ≤ maxReps n := by
  intro m n h; unfold maxReps; split <;> split <;> (try split) <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;>
    (try split) <;> omega

theorem art21_maritime_exceeds_general_ceiling :
    maritimeReps [201, 201, 201] 0 = 15 ∧ maxReps 603 = 5 := by decide

/-- Lists subscribed by disjoint groups of workers, each of at least 20 %: at most five. -/
theorem art21_at_most_five_worker_lists (subs : List Nat) (workers : Nat) (hw : 0 < workers)
    (h : ∀ s ∈ subs, workers ≤ 5 * s) (hdisj : subs.sum ≤ workers) : subs.length ≤ 5 := by
  have key : ∀ l : List Nat, (∀ s ∈ l, workers ≤ 5 * s) → l.length * workers ≤ 5 * l.sum := by
    intro l; induction l with
    | nil => simp
    | cons x xs ih =>
      intro hl
      have hx := hl x (by simp)
      have := ih (fun s hs => hl s (by simp [hs]))
      simp [List.sum_cons, Nat.succ_mul]; omega
  have k := key subs h
  have : subs.length * workers ≤ 5 * workers := Nat.le_trans k (Nat.mul_le_mul_left 5 hdisj)
  exact Nat.le_of_mul_le_mul_right this hw

/-! ## Art. 27 — promotion of the election -/

/-- Source: Lei 102/2009 [corpo] art. 27 n.ºs 1–2 (vigor 1900-01-01). Promoted by a union with represented workers,
or by workers whose convocation is subscribed by at least 100 or at least 20 % of the workers. -/
def convocationValid (byUnionWithMembers : Bool) (subscribers workers : Nat) : Bool :=
  byUnionWithMembers || 100 ≤ subscribers || workers ≤ 5 * subscribers

/-- Source: Lei 102/2009 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The election date is communicated to the labour
bodies and the employer at least 90 days ahead. -/
def electionNoticeOk (communicationDay electionDay : Nat) : Bool := communicationDay + 90 ≤ electionDay

/-- With more than 500 workers, 100 subscribers is the easier threshold; up to 500, 20 % is. -/
theorem art27_crossover (w s : Nat) :
    (500 ≤ w → 100 ≤ s → convocationValid false s w = true) ∧
    (w ≤ 500 → 5 * s ≥ w → convocationValid false s w = true) := by
  unfold convocationValid; constructor <;> intros <;> simp_all <;> omega

theorem art27_vs_art21_threshold :
    convocationValid false 100 1000 = true ∧ listAdmissible false 100 1000 = false := by decide

/-! ## Art. 29 — electoral commission -/

structure Worker where
  seniority : Age
  age : Age
  qual : Nat

/-- Lexicographic `≤` on equal-length keys. -/
def lexLe : List Nat → List Nat → Bool
  | a :: as, b :: bs => a < b || (a == b && lexLe as bs)
  | _, _ => true

/-- Source: Lei 102/2009 [corpo] art. 29 n.º 1 b) (vigor 1900-01-01). Seniority «superior a dois anos». -/
def overTwoYears (s : Age) : Bool := 2 < s.y || (s.y == 2 && 0 < s.d)

theorem overTwoYears_iff (s : Age) : overTwoYears s = true ↔ olderR2 2 s := by
  unfold overTwoYears olderR2; simp

/-- Source: Lei 102/2009 [corpo] art. 29 n.º 1 a) (vigor 1900-01-01). President: most seniority, then older, then
more qualifications. -/
def presKey (w : Worker) : List Nat := [w.seniority.y, w.seniority.d, w.age.y, w.age.d, w.qual]
def IsPresident (ws : List Worker) (w : Worker) : Prop :=
  w ∈ ws ∧ ∀ v ∈ ws, lexLe (presKey v) (presKey w) = true

/-- Source: Lei 102/2009 [corpo] art. 29 n.º 1 b) (vigor 1900-01-01). Secretary: among workers with more than two
years' seniority, the least senior; ties to the older, then to more qualifications. `secPref w v`: `w` ranks at
least as high as `v`. -/
def secPref (w v : Worker) : Bool :=
  (lexLe [w.seniority.y, w.seniority.d] [v.seniority.y, v.seniority.d] &&
    !lexLe [v.seniority.y, v.seniority.d] [w.seniority.y, w.seniority.d]) ||
  (w.seniority.y == v.seniority.y && w.seniority.d == v.seniority.d &&
    lexLe [v.age.y, v.age.d, v.qual] [w.age.y, w.age.d, w.qual])
def IsSecretary (ws : List Worker) (w : Worker) : Prop :=
  w ∈ ws ∧ overTwoYears w.seniority = true ∧
    ∀ v ∈ ws, overTwoYears v.seniority = true → secPref w v = true

/-- Source: Lei 102/2009 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Commission size: president, secretary, two more
workers unless micro or small enterprise, one representative per list. -/
def commissionSize (microOrSmall : Bool) (lists : Nat) : Nat :=
  2 + (if microOrSmall then 0 else 2) + lists

/-- Source: Lei 102/2009 [corpo] art. 29 n.ºs 3–5 (vigor 1900-01-01). Worker members invested within 5 days of the
BTE publication of the convocation; list representatives join the day after admission of the lists; composition
communicated to the employer within 48 hours of the acceptance (hours). -/
def investitureOnTime (bteDay acceptanceDay : Nat) : Bool := bteDay ≤ acceptanceDay && acceptanceDay ≤ bteDay + 5
def listRepJoinDay (admissionDay : Nat) : Nat := admissionDay + 1
def compositionCommunicatedOnTime (acceptanceHour commHour : Nat) : Bool := commHour ≤ acceptanceHour + 48

theorem art29_no_secretary_if_all_junior (ws : List Worker)
    (h : ∀ w ∈ ws, overTwoYears w.seniority = false) : ¬ ∃ w, IsSecretary ws w := by
  rintro ⟨w, hw, ho, _⟩; rw [h w hw] at ho; exact Bool.false_ne_true ho

theorem art29_president_may_be_secretary :
    let senior : Worker := ⟨⟨3, 0⟩, ⟨40, 0⟩, 1⟩
    let junior : Worker := ⟨⟨1, 0⟩, ⟨30, 0⟩, 1⟩
    IsPresident [senior, junior] senior ∧ IsSecretary [senior, junior] senior := by
  refine ⟨⟨by simp, ?_⟩, ⟨by simp, by decide, ?_⟩⟩
  · intro v hv; simp at hv; rcases hv with rfl | rfl <;> decide
  · intro v hv ho; simp at hv; rcases hv with rfl | rfl
    · decide
    · simp [overTwoYears] at ho

/-! ## Art. 30 — commission competence and functioning -/

/-- Source: Lei 102/2009 [corpo] art. 30 n.º 1 (vigor 1900-01-01). The list-submission period is 5 to 15 days. -/
def listPeriodOk (days : Nat) : Bool := 5 ≤ days && days ≤ 15

/-- Source: Lei 102/2009 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Majority, with the president's casting vote. -/
def commissionApproves (yes no : Nat) (presidentYes : Bool) : Bool := no < yes || (yes == no && presidentYes)

theorem art30_never_deadlocked (y n : Nat) (p : Bool) :
    commissionApproves y n p = true ∨ commissionApproves n y (!p) = true := by
  unfold commissionApproves; cases p <;> simp <;> omega

/-! ## Arts. 31–34 — caderno, complaints, lists, ballots -/

/-- Source: Lei 102/2009 [corpo] art. 31 n.ºs 1 and 3 (vigor 1900-01-01). The employer delivers the caderno within
48 hours of receiving the communication naming president and secretary; violation is muito grave. -/
def cadernoOnTime (receivedHour deliveredHour : Nat) : Bool := deliveredHour ≤ receivedHour + 48
def art31Severity (onTime contentOk : Bool) : Option Grav := if onTime && contentOk then none else some .mg

/-- Source: Lei 102/2009 [corpo] art. 32 n.ºs 1–2 (vigor 1900-01-01). Complaints within 5 days of posting; decision
within 10 days (from the complaint). -/
def complaintOnTime (postingDay complaintDay : Nat) : Bool :=
  postingDay ≤ complaintDay && complaintDay ≤ postingDay + 5
def complaintDecisionOnTime (complaintDay decisionDay : Nat) : Bool := decisionDay ≤ complaintDay + 10

theorem art32_corrections_by_day_15 (p c d : Nat) :
    complaintOnTime p c = true → complaintDecisionOnTime c d = true → d ≤ p + 15 := by
  unfold complaintOnTime complaintDecisionOnTime; simp; omega

/-- Source: Lei 102/2009 [corpo] art. 33 n.ºs 2–4 (vigor 1900-01-01). Admission decided within 5 days of the end of
the submission period; a rejected list may be cured within 48 hours (hours); admitted lists get letters in order of
presentation (`letterIndex` = number of admitted lists presented earlier; 0 = A). -/
def admissionOnTime (periodEndDay decisionDay : Nat) : Bool :=
  periodEndDay ≤ decisionDay && decisionDay ≤ periodEndDay + 5
def cureOnTime (rejectionHour cureHour : Nat) : Bool := cureHour ≤ rejectionHour + 48
def letterIndex (admittedPresentationTimes : List Nat) (t : Nat) : Nat :=
  (admittedPresentationTimes.filter (· < t)).length

/-- Source: Lei 102/2009 [corpo] art. 34 n.ºs 1–2 (vigor 1900-01-01). Ballots are prepared in the 15 days before the
vote and list the lists in the alphabetical order of admission (`letterIndex`). -/
def ballotsTimingOk (prepDay electionDay : Nat) : Bool := prepDay < electionDay && electionDay ≤ prepDay + 15

/-! ## Arts. 35–36 — voting sections and the vote -/

/-- Source: Lei 102/2009 [corpo] art. 35 n.ºs 1–2 (vigor 1900-01-01). An establishment with at least 10 workers has at
least one section; no section has more than 500 voters (checked as total capacity). -/
def sectionsOk (workers voters sections : Nat) : Bool :=
  (workers < 10 || 1 ≤ sections) && voters ≤ 500 * sections

/-- Source: Lei 102/2009 [corpo] art. 35 n.º 4 (vigor 1900-01-01). Missing section in an establishment with ≥ 10
workers: muito grave; not releasing the table members from work (n.º 3, final part): grave. -/
def art35Severity (missingSection notReleased : Bool) : Option Grav :=
  if missingSection then some .mg else if notReleased then some .grave else none

/-- Source: Lei 102/2009 [corpo] art. 36 n.º 3 (vigor 1900-01-01). Voting lasts 3 to 5 hours, closes by 21h, and the
schedule is fixed (at least) five days before the vote. Times in minutes after midnight. -/
def votingScheduleOk (openMin closeMin fixDay electionDay : Nat) : Bool :=
  openMin + 180 ≤ closeMin && closeMin ≤ openMin + 300 && closeMin ≤ 21 * 60 && fixDay + 5 ≤ electionDay

/-- Source: Lei 102/2009 [corpo] art. 36 n.ºs 4, 6, 7 (vigor 1900-01-01). Shift work: the night-shift vote comes
before the day-shift vote. Dispersed establishments: same day and hours everywhere, unless impossible, in which case
the urns are opened simultaneously for the count. -/
def shiftOrderOk (nightStart dayStart : Nat) : Bool := nightStart < dayStart
def dispersedOk (sameDayAndHours possible simultaneousOpening : Bool) : Bool :=
  sameDayAndHours || (!possible && simultaneousOpening)

/-- Source: Lei 102/2009 [corpo] art. 36 n.º 9 (vigor 1900-01-01). Urns not at the workplaces (n.º 1): muito grave;
denying the time needed to vote (n.º 5): grave. -/
def art36Severity (n1Violated n5Violated : Bool) : Option Grav :=
  if n1Violated then some .mg else if n5Violated then some .grave else none

theorem art36_opening_no_later_than_18h (o c f e : Nat) :
    votingScheduleOk o c f e = true → o ≤ 18 * 60 := by
  unfold votingScheduleOk; simp; omega

/-! ## Art. 39 — publicity of the result -/

/-- Source: Lei 102/2009 [corpo] art. 39 n.ºs 1 and 3 (vigor 1900-01-01). Posting for 15 days from the count and
remittance within the same 15 days; employer opposition to the posting is grave. -/
def postingPeriodOk (countDay postedFrom postedUntil : Nat) : Bool :=
  postedFrom ≤ countDay && countDay + 15 ≤ postedUntil
def remittanceOnTime (countDay sentDay : Nat) : Bool := countDay ≤ sentDay && sentDay ≤ countDay + 15
def art39Severity (employerOpposed : Bool) : Option Grav := if employerOpposed then some .grave else none

/-! ## Art. 46 — records -/

inductive RecordKind | riskAssessment | exposedWorkers | healthSurveillance | accidents | doctorId | clinicalFile
  deriving DecidableEq, Repr

inductive Holder | labourBody | healthBody
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 46 n.º 3 (vigor 1900-01-01). Records kept for at least 40 years after the end
of the exposure (dates compared by `Law.Date` key). -/
def retentionOk (exposureEnd disposal : Law.Date) : Bool :=
  decide (({ exposureEnd with y := exposureEnd.y + 40 } : Law.Date) ≤ disposal)

/-- Source: Lei 102/2009 [corpo] art. 46 n.º 4 (vigor 1900-01-01). On cessation of activity records go to the labour
body, clinical files to the health body. -/
def transferTo : RecordKind → Holder
  | .clinicalFile => .healthBody
  | _ => .labourBody

/-- Source: Lei 102/2009 [corpo] art. 46 n.º 6 (vigor 1900-01-01). Any violation of the article is grave. -/
def art46Severity (violated : Bool) : Option Grav := if violated then some .grave else none

/-! ## Art. 49 — prohibited agents -/

inductive Purpose49 | research | elimination | other
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 49 n.ºs 1, 3, 4 (vigor 1900-01-01). Use only for exclusive research or
elimination, with prior communication of the four items 15 days ahead; for elimination a shorter, duly justified
period is allowed. -/
def prohibitedAgentUseOk (p : Purpose49) (itemsCommunicated : Bool) (commDay startDay : Nat)
    (shorterJustified : Bool) : Bool :=
  p != .other && itemsCommunicated &&
    (commDay + 15 ≤ startDay || (p == .elimination && shorterJustified && commDay < startDay))

theorem art49_research_needs_15_days (c s : Nat) (ok : Bool) :
    prohibitedAgentUseOk .research true c s ok = true → c + 15 ≤ s := by
  unfold prohibitedAgentUseOk; simp

/-! ## Arts. 66, 68–72 — minors -/

inductive Cond66 | collapse | compressedGas | chemicalContainers | vehicles | silica | moltenMetal | glassBlowing
  | ferociousAnimals | underground | sewers | airportRunways | nightClubs | machinePacedPieceRate | hardwoodDust
  | discotheque
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 66 n.ºs 1–2 (vigor 2015-06-01). Prohibited to every minor (n.º 1 a)–o)), and
discotheques to minors under 16 (n.º 2). -/
def prohibited66 (a : Age) (c : Cond66) : Prop :=
  minor a ∧ (c ≠ .discotheque ∨ a.y < 16)

instance (a : Age) (c : Cond66) : Decidable (prohibited66 a c) := by
  unfold prohibited66 minor; infer_instance

inductive Chem71 | ethylAcetate | uricAcid | alcohols | butane | ketones | chloronaphthalenes | proteolyticEnzymes
  | manganese | ironOxide | propane | phosphorusSesquisulfide | sodiumSulfate | zinc
  deriving DecidableEq, Repr

inductive Cond72 | riskyEquipment | demolition | dangerousManoeuvres | dismantling | animalRemains | landfillWaste
  | excessiveEffort | silos | refrigerationLeak | slaughterhousesEtc
  deriving DecidableEq, Repr

inductive Exposure
  | uv | noise (dBA : Nat) | vibration | temperature (celsius : Int) | mediumVoltage
  | bio (group : Nat) | chem (c : Chem71) | cond (c : Cond72) | manualLoad (kg : Nat)
  deriving DecidableEq, Repr

inductive Status | conditioned | notInSubsection
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 69 (vigor 1900-01-01). Physical agents: UV, noise above 85 dB(A), vibration,
temperatures below 0 ºC or above 42 ºC, medium voltage. -/
def physicalConditioned : Exposure → Bool
  | .uv | .vibration | .mediumVoltage => true
  | .noise d => 85 < d
  | .temperature t => t < 0 || 42 < t
  | _ => false

/-- Source: Lei 102/2009 [corpo] art. 70 (vigor 1900-01-01). Biological agents of risk groups 1 and 2. -/
def bioConditioned (g : Nat) : Bool := g == 1 || g == 2

/-- Source: Lei 102/2009 [corpo] art. 71 (vigor 1900-01-01). The thirteen listed chemical agents (all of `Chem71`).
Source: Lei 102/2009 [corpo] art. 72 n.º 1 (vigor 1900-01-01). The listed working conditions, manual loads above
15 kg. -/
def exposureStatus : Exposure → Status
  | .bio g => if bioConditioned g then .conditioned else .notInSubsection
  | .chem _ | .cond _ => .conditioned
  | .manualLoad kg => if 15 < kg then .conditioned else .notInSubsection
  | e => if physicalConditioned e then .conditioned else .notInSubsection

/-- Source: Lei 102/2009 [corpo] art. 68 n.ºs 1–2 (vigor 1900-01-01). A minor may do a conditioned activity only
from 16 and only if the employer assessed the exposure, took the measures and communicated to the inspectorate. -/
def minorMayDoConditioned (a : Age) (assessedAndMeasures communicated : Bool) : Prop :=
  16 ≤ a.y ∧ assessedAndMeasures = true ∧ communicated = true

/-- Source: Lei 102/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Non-communication: leve; other violations of
n.ºs 1–2: grave (the employer is liable). -/
def art68Severity (otherViolation notCommunicated : Bool) : Option Grav :=
  if otherViolation then some .grave else if notCommunicated then some .leve else none

/-- Source: Lei 102/2009 [corpo] art. 72 n.º 2 (vigor 1900-01-01). For demolitions, dangerous manoeuvres and
dismantling, the executing entities are liable together with the employer. -/
def executingEntityAlsoLiable : Cond72 → Bool
  | .demolition | .dangerousManoeuvres | .dismantling => true
  | _ => false

theorem art69_72_boundaries_not_conditioned :
    exposureStatus (.noise 85) = .notInSubsection ∧ exposureStatus (.temperature 0) = .notInSubsection ∧
    exposureStatus (.temperature 42) = .notInSubsection ∧ exposureStatus (.manualLoad 15) = .notInSubsection ∧
    exposureStatus (.bio 3) = .notInSubsection := by decide

/-- A 16- or 17-year-old may be placed in a discotheque (n.º 2 does not reach them) but never in a night club
(n.º 1 m)), under the literal reading that the two are distinct. -/
theorem art66_discotheque_vs_nightclub :
    ¬ prohibited66 ⟨16, 0⟩ .discotheque ∧ prohibited66 ⟨17, 0⟩ .nightClubs := by decide

/-! ## Art. 73-B — SST service documentation and liability -/

inductive ServiceMode | internal | common | external
  deriving DecidableEq, Repr

inductive Party | employer | externalService
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 73-B n.º 5 (vigor 2014-02-27). Documentation kept available for five years
(years elapsed). -/
def documentationKeptOk (yearsKept : Nat) : Bool := 5 ≤ yearsKept

/-- Source: Lei 102/2009 [corpo] art. 73-B n.ºs 6–7 (vigor 2014-02-27). Violation is grave; for n.ºs 1–3 the
external service is liable if it is the one in breach, the employer for common and internal services; n.ºs 4–5 bind
the employer. -/
def art73BLiable (paragraph : Nat) (mode : ServiceMode) : Party :=
  if paragraph ≤ 3 && mode == .external then .externalService else .employer
def art73BSeverity : Grav := .grave

/-! ## Art. 76 — SNS -/

/-- Source: Lei 102/2009 [corpo] art. 76 n.º 1 e) (vigor 2014-02-27). Fishing on a vessel under 15 m whose armador
operates at most two fishing vessels up to that length (lengths in cm). -/
def snsFishing (vesselCm : Nat) (fleetCm : List Nat) : Bool :=
  vesselCm < 1500 && (fleetCm.filter (· ≤ 1500)).length ≤ 2

inductive Group76 | independent | seasonalOrFixedTermFarm | artisanApprentice | domestic
  | fishing (vesselCm : Nat) (fleetCm : List Nat) | microEnterprise (highRisk : Bool) | other

/-- Source: Lei 102/2009 [corpo] art. 76 n.ºs 1–2 (vigor 2014-02-27). Health promotion and surveillance may be
provided by the SNS for the listed groups, on proof of the situation and payment of the costs. -/
def snsGroup : Group76 → Bool
  | .independent | .seasonalOrFixedTermFarm | .artisanApprentice | .domestic => true
  | .fishing v f => snsFishing v f
  | .microEnterprise hr => !hr
  | .other => false
def snsAvailable (g : Group76) (proofGiven costsPaid : Bool) : Bool := snsGroup g && proofGiven && costsPaid

theorem fishing_scope_differs :
    smallFishing [1000, 1000, 1500] = true ∧ snsFishing 1000 [1000, 1000, 1500] = false := by decide

end Law.Acts.Lei_102_2009.P013
