import Law.Common
import Law.Militar.EMFAR
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 90/2015 (EMFAR), batch 007 — transitional rules of the decree and annex articles
# on promotion exclusion, courses, evaluation, reserve pay, weapons, inactivity, adidos, tirocínios

## Articles formalized
Decree: art. 3 (pilots' option for the 14-year regime, 90 days, reserve after 36 years), art. 5 (health
technicians: transition from sergeant to officer, deadlines, pay protection, four-year window), art. 9 (survival
of the old reserve regime until 2016-12-31, DL 166/2005 transitional regimes, 155.º n.º 1 for later promotions,
old age limit and 158.º n.º 3 for existing generals), art. 10 (one-year regulation deadline), art. 19 (old art.
130.º until the level-5 portaria; 180 days), art. 20 (minimum service of pilots by date of entry in the quadro),
art. 21 (180 days).
Annex: art. 60 (temporary / definitive exclusion from promotion, hearing bodies), art. 68 (preterição and
reconsideration), art. 79 (repetition, postponement, desistance of courses), art. 80 n.ºs 4–7 (nomination modes,
30-day publication, permanence obligation), art. 85 (periodic / extraordinary evaluation), art. 119 (reserve pay
by route of transition, completing 40 years, option of the convened), art. 122 (weapons), art. 150 (48 months of
temporary inactivity), art. 174 (adido ao quadro), art. 210 (tirocínios, embarkation/navigation time), art. 265
(RC/RV medical cases).

## Modelling choices and readings
* Entry into force: decree art. 24 (read in this session): "primeiro dia do segundo mês seguinte ao da sua
  publicação" — publication 2015-05-29 (DB header), hence 2015-07-01; n.º 2 of annex art. 153.º only from
  2017-01-01. Periods "a contar da" entry into force exclude the start day (`addDays`); one year ends on
  2016-07-01.
* Art. 3 n.º 2 does not repeat the 55-year age condition of 153.º n.º 1 c). Its n.º 1 says "sem prejuízo" of the
  deferral of 153.º n.º 2 (pilot age exemption) to 2017. Two readings: `optReserveSelf` (36 years suffice) and
  `optReserveWithAge` (age 55 still required before 2017-01-01). `art3_readings_differ_only_if`: with continuous
  service counted with the +10 % of 48.º n.º 3 (`EMFAR.milTenths`), an opting pilot (< 168 months after entry in
  the QP on 2015-07-01) can meet the 36 years before 2017 only with at least 209 months of military service
  before entering the QP; the deferral is therefore almost always dead for opting pilots. Not a finding.
* Art. 20 n.º 2 keeps the 8 / 12 years of old art. 170.º "nos termos do n.º 1 do artigo 2.º do DL 310/2007":
  DL 310/2007 art. 1 (12 years for pilots) applies only to entries in the pilots' quadro after that decree's entry
  into force (art. 2 n.º 1). That date was not read, so it is the parameter `dl310Start`.
  `pilotMin_mono`: without option the minimum never decreases with a later entry date.
* Art. 5: candidates "em formação" (n.º 4) must file within 30 days of entering their quadro; the others by
  2015-07-31. Pay protection n.º 2 is read as max(origin position, officer position).
* Art. 9 n.º 3/4: a militar covered by DL 166/2005 transitional rules who reaches the reserve before 2017 *not*
  under those rules falls in neither n.º 3 nor n.º 4 (`art9_neither`). Probably resolved by DL 166/2005 itself
  (not read); recorded as a note only.
* Art. 60 n.º 5: "dois anos seguidos ou interpolados" = two distinct years in the same posto. Annex 155.º n.º 2
  (read) sends the definitively excluded militar to the reserve; 68.º n.º 2 excludes him from reconsideration.
* Art. 79: "uma só vez" counted by an input of previous uses. Art. 79 n.º 1 applies to initial-formation courses
  (78.º n.º 1 a)), n.ºs 2–4 to promotion/specialisation courses (78.º n.º 1 c), d)), as the text says.
* Art. 85 n.º 2 b): `calmTop` says whether CALM/MGEN is the top rank of the quadro.
* Art. 119: the reserve-pay percentage by service time is a parameter (remuneration statute, not read).
* Art. 122 n.º 3: "a partir da publicação ... ou do momento da aquisição da arma" read per weapon as the later
  of the two dates; five-year periods counted by calendar year (29 February not special-cased). Note: n.º 5
  (reformados) lists only *judicial* disarmament, while n.º 4 also lists disciplinary measures and penalties
  (`reforma_ignores_disciplinary`); whether the RDM reaches reformados is outside the text. Not a finding.
* Art. 150: months of inactivity; the board's inability "por razões justificadas" is a Bool input.
* Art. 174 n.º 2 a), b) "por um período superior a um ano" runs from the day the functions began
  to the day of assessment, date to date (DL 47344/1966 [anexo] art. 279 c)). In the other reading
  it is the length foreseen for the posting.
* Art. 210 n.º 1 "num só posto" read as: dispensation granted in at most one rank of the career.
* Art. 265 n.º 3 read as: assistance lasts while not discharged and a transfer to a civil hospital is not possible
  without serious harm. N.º 1 assistance has no time cap while n.º 2 caps keeping the posto at 3 years.

## Findings
None.

## Left out
Art. 80 n.ºs 1–3, 6, 8 (places of training, competence, factors weighed — judgment); 60 n.ºs 3–4 (procedure);
119 n.º 5 (cumulation under another regime); amounts of indemnities (portaria).
-/

namespace Law.Acts.DL_90_2015.P007

open Law Law.Militar.EMFAR

/-! ## Dates of the decree -/

/-- Source: DL 90/2015 [decreto] art. 24 (vigor 1900-01-01). Entry into force: first day of the second month after
publication (2015-05-29), i.e. 2015-07-01. -/
def entryIntoForce : Date := ⟨2015, 7, 1⟩

/-- Source: DL 90/2015 [decreto] art. 24 (vigor 1900-01-01). Annex art. 153.º n.º 2 (pilots: no age limit for
voluntary reserve) only from 2017-01-01. -/
def art153n2Start : Date := ⟨2017, 1, 1⟩

/-! ## Art. 3 — pilots' option -/

/-- Source: DL 90/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Last day to opt: 90 days from entry into force. -/
def optionDeadline : Date := entryIntoForce.addDays 90

theorem optionDeadline_eq : optionDeadline = ⟨2015, 9, 29⟩ := by
  unfold optionDeadline entryIntoForce; decide

/-- Source: DL 90/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A pilot with fewer than 14 years (168 months) of
effective service after entering the QP on the entry-into-force date may opt, by declaration to the CEMFA within
the 90 days, for the regime of annex 171.º n.º 2 a). -/
def validOption (pilot : Bool) (effMonthsAfterQP : Nat) (declaration : Date) (toCEMFA : Bool) : Bool :=
  pilot && effMonthsAfterQP < 14 * 12 && toCEMFA &&
  decide (entryIntoForce ≤ declaration) && decide (declaration ≤ optionDeadline)

/-- Years of military service after which an opting pilot may declare the reserve.
Source: DL 90/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). -/
def optReserveYears : Nat := 36

/-- Source: DL 90/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Reading 1: 36 years of military service (in
tenths of a month, `EMFAR.milTenths`) suffice. -/
def optReserveSelf (effMonths studyMonths : Nat) : Bool :=
  decide (10 * (12 * optReserveYears) ≤ milTenths effMonths studyMonths)

/-- Source: DL 90/2015 [decreto] art. 3 n.º 1–2 (vigor 1900-01-01). Reading 2: before 2017-01-01 the 55-year age
of annex 153.º n.º 1 c) still applies (its exemption for pilots is deferred, decree art. 24). -/
def optReserveWithAge (today : Date) (ageMonths effMonths studyMonths : Nat) : Bool :=
  optReserveSelf effMonths studyMonths && (decide (art153n2Start ≤ today) || decide (12 * volAge ≤ ageMonths))

/-- The option replaces the 437 effective months of the 40-year rule by 393 (44 months earlier). -/
theorem opt_reserve_months (m : Nat) : optReserveSelf m 0 = true ↔ 393 ≤ m := by
  simp [optReserveSelf, milTenths, optReserveYears]; omega

theorem option_saves_44_months : 437 - 393 = 44 ∧
    (∀ m, 10 * (12 * volServiceYears) ≤ milTenths m 0 ↔ 437 ≤ m) := ⟨rfl, voluntary_service_iff⟩

/-- The two readings can differ only for a pilot who reaches 36 years before 2017: with `p` months of military
service before entering the QP, `e < 168` effective months after it on 2015-07-01 and fewer than 18 further
months, this needs `p ≥ 209`. -/
theorem art3_readings_differ_only_if (p e k : Nat) (he : e < 168) (hk : k < 18)
    (h : optReserveSelf (p + e + k) 0 = true) : 209 ≤ p := by
  simp [optReserveSelf, milTenths, optReserveYears] at h; omega

/-! ## Art. 20 — pilots' minimum effective service (annex 171.º n.º 2 a)) -/

/-- Source: DL 90/2015 [decreto] art. 20 n.º 1–2 (vigor 1900-01-01); with DL 90/2015 [decreto] art. 3 n.º 1.
Minimum years of effective service of a pilot for leaving the QP without indemnity: 14 if he entered the pilots'
quadro after 2015-07-01 or opted under art. 3; otherwise old art. 170.º: 12 if he entered after the entry into
force of DL 310/2007 (`dl310Start`, DL 310/2007 art. 2 n.º 1), else 8. -/
def pilotMinYears (dl310Start entry : Date) (opted : Bool) : Nat :=
  if decide (entryIntoForce < entry) || opted then 14
  else if decide (dl310Start < entry) then 12 else 8

theorem pilotMin_mono (s e e' : Date) (h : e.key ≤ e'.key) :
    pilotMinYears s e false ≤ pilotMinYears s e' false := by
  unfold pilotMinYears
  simp only [Bool.or_false, decide_eq_true_eq]
  show (if entryIntoForce.key < e.key then 14 else if s.key < e.key then 12 else 8) ≤
       (if entryIntoForce.key < e'.key then 14 else if s.key < e'.key then 12 else 8)
  split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## Art. 5 — health technicians to officers -/

/-- Source: DL 90/2015 [decreto] art. 5 n.º 1 a), n.º 3 (vigor 1900-01-01). Request deadline; planning despacho
deadline; maximum transition period in years. -/
def art5RequestDeadline : Date := ⟨2015, 7, 31⟩
def art5PlanningDeadline : Date := ⟨2015, 8, 31⟩
def art5MaxTransitionYears : Nat := 4

structure Art5Candidate where
  healthTech : Bool         -- enfermeiro / TDT / farmácia / medicina veterinária
  sergeantAtEIF : Bool      -- sergeant on 2015-07-01
  inTrainingAtEIF : Bool    -- in training on 2015-07-01 (n.º 4)
  quadroEntry : Option Date -- entry into the quadro (for n.º 4)
  hasDegree : Bool          -- degree required for the officers' health quadros
  request : Date            -- request to the CEM
  passedCourse : Bool       -- n.º 1 b)
  yearsIntoPlan : Nat       -- year of the planned transition in which it occurs (n.º 3)

/-- Source: DL 90/2015 [decreto] art. 5 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Transition to officer (entering
as STEN/ALF, n.º 2). -/
def art5Transits (c : Art5Candidate) : Bool :=
  c.healthTech && c.hasDegree && c.passedCourse && decide (c.yearsIntoPlan ≤ art5MaxTransitionYears) &&
  ((c.sergeantAtEIF && decide (c.request ≤ art5RequestDeadline)) ||
   (c.inTrainingAtEIF && match c.quadroEntry with
     | some q => decide (c.request ≤ q.addDays 30)
     | none => false))

/-- Source: DL 90/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Entry rank and pay: origin position kept until the
officer position equals or exceeds it. -/
def art5EntryRank : Posto := .alf
def art5Pay (origin officer : Cents) : Cents := max origin officer

theorem art5_request_30_days : art5RequestDeadline = entryIntoForce.addDays 30 := by
  unfold art5RequestDeadline entryIntoForce; decide

/-! ## Art. 9 — reserve and retirement transitional regime -/

/-- Source: DL 90/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Old arts. 121.º n.º 4, 152.º b), 159.º n.º 2,
206.º n.º 4 of DL 236/99 still apply on `today` to a militar who completed 20 years of military service between
2006-01-01 and 2015-07-01; only until 2016-12-31. -/
def oldReserveRegime (twentyYears today : Date) : Bool :=
  decide ((⟨2006, 1, 1⟩ : Date) ≤ twentyYears) && decide (twentyYears ≤ entryIntoForce) &&
  decide (today ≤ (⟨2016, 12, 31⟩ : Date))

/-- What a militar covered by the transitional rules of DL 166/2005 art. 3 n.ºs 2–4, 6 keeps. -/
structure Saved where
  reserveAndReforma : Bool  -- n.º 3: saved reserve, passage to reforma and reforma regimes
  reformaOnly : Bool        -- n.º 4: saved reforma regime (pension without reduction as at 2005-12-31)
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [decreto] art. 9 n.ºs 2–4 (vigor 1900-01-01). `reserve` = date of passage to reserve, if any,
and whether it was under the DL 166/2005 transitional rules (revoked for reserve from 2017-01-01). -/
def art9Saved (reserve : Option (Date × Bool)) : Saved :=
  match reserve with
  | some (d, underTransitional) =>
    if decide (d ≤ (⟨2016, 12, 31⟩ : Date)) then ⟨underTransitional, false⟩
    else ⟨false, true⟩   -- still active on 2017-01-01
  | none => ⟨false, true⟩

theorem art9_neither (d : Date) (h : d.key ≤ 20161231) : art9Saved (some (d, false)) = ⟨false, false⟩ := by
  have : d ≤ (⟨2016, 12, 31⟩ : Date) := h
  simp [art9Saved, this]

/-- Source: DL 90/2015 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Annex 155.º n.º 1 (maximum time in rank) applies
only to militares promoted after the entry into force. -/
def art155n1Applies (promotion : Date) : Bool := decide (entryIntoForce < promotion)

/-- Source: DL 90/2015 [decreto] art. 9 n.ºs 6–7 (vigor 1900-01-01). For general officers existing on 2015-07-01:
old art. 154.º n.º 1 b) until promotion to the next rank; old art. 158.º n.º 3 always. -/
def oldArt154bApplies (generalAtEIF promotedSince : Bool) : Bool := generalAtEIF && !promotedSince
def oldArt158n3Applies (generalAtEIF : Bool) : Bool := generalAtEIF

/-! ## Arts. 10, 19, 21 — regulation deadlines -/

/-- Source: DL 90/2015 [decreto] art. 10 (vigor 1900-01-01). Complementary social-security regulation within one
year of the entry into force. -/
def art10Deadline : Date := ⟨2016, 7, 1⟩

/-- Source: DL 90/2015 [decreto] art. 19 n.º 1–2 (vigor 1900-01-01). Old art. 130.º of DL 236/99 applies until the
level-5 portaria is in force; that portaria is due within 180 days. -/
def oldArt130Applies (portariaInForce : Bool) : Bool := !portariaInForce
def art19Deadline : Date := entryIntoForce.addDays 180

/-- Source: DL 90/2015 [decreto] art. 21 (vigor 1900-01-01). Diploma on horizontal progression due within 180 days. -/
def art21Deadline : Date := entryIntoForce.addDays 180

theorem art19_21_deadline : art19Deadline = ⟨2015, 12, 28⟩ ∧ art21Deadline = art19Deadline := by
  unfold art19Deadline art21Deadline entryIntoForce; decide

/-! ## Annex arts. 60 and 68 — exclusion and preterição -/

/-- The general conditions of promotion, annex 58.º a)–d). -/
inductive CondGeral | deveres | merito | qualidades | aptidao
  deriving DecidableEq, Repr

inductive Body | csd | conselhoSuperior | saudeJunta
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Body heard by the CEM for each condition. -/
def hearingBody : CondGeral → Body
  | .deveres => .csd | .merito | .qualidades => .conselhoSuperior | .aptidao => .saudeJunta

def firstThree (c : CondGeral) : Bool := c != .aptidao

inductive Exclusion | none | temporary | definitive
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 60 n.ºs 1, 5 (vigor 1900-01-01). `failing` = conditions now unmet;
`meritYears` = years in the current posto in which one of the first three failed for lack of absolute merit.
QP militar: two distinct such years (consecutive or not) ⇒ definitive exclusion. -/
def twoDistinct (l : List Nat) : Bool := l.any fun y => l.any fun z => y != z

def exclusion (qp : Bool) (failing : List CondGeral) (meritYears : List Nat) : Exclusion :=
  if qp && twoDistinct meritYears then .definitive
  else if failing.isEmpty then .none else .temporary

/-- Source: DL 90/2015 [anexo] art. 68 n.º 1 a)–e) (vigor 1900-01-01). Grounds of preterição. -/
def preterido (failing : List CondGeral) (specialFailImputable licencaIlimitada prisaoCrimeMilitar rdm : Bool) :
    Bool :=
  failing.any firstThree || specialFailImputable || licencaIlimitada || prisaoCrimeMilitar || rdm

/-- Source: DL 90/2015 [anexo] art. 68 n.º 2 (vigor 1900-01-01). Reconsidered on equal terms once the causes cease,
unless definitively excluded (60.º n.º 5). -/
def reconsidered (causesCeased : Bool) (ex : Exclusion) : Bool := causesCeased && ex != .definitive

/-- Unfitness (58.º d)) alone excludes temporarily but is not a ground of preterição. -/
theorem aptidao_excludes_without_preterition (qp : Bool) :
    exclusion qp [.aptidao] [] = .temporary ∧ preterido [.aptidao] false false false false = false := by
  cases qp <;> decide

/-- One year of failure is never definitive; two distinct years are, for QP militares. -/
theorem definitive_iff_two_years (y y' : Nat) (f : List CondGeral) :
    exclusion true f [y] ≠ .definitive ∧ (y ≠ y' → exclusion true f [y, y'] = .definitive) := by
  constructor
  · simp only [exclusion, twoDistinct, List.any_cons, List.any_nil, bne_self_eq_false, Bool.or_false,
      Bool.and_false, Bool.false_eq_true, if_false]
    split <;> simp
  · intro h
    simp [exclusion, twoDistinct, h]

/-! ## Annex art. 79 — courses -/

inductive RepeatCause | serviceAccident | offDutyAccident | parental | pregnancy
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 79 n.º 1 a)–d) (vigor 1900-01-01). Repetition after failing for absence in an
initial-formation course: off-duty accident/illness only once in the whole course and with the medical board's
opinion; parental leave with birth certificate; pregnancy with military medical certificate. -/
def mayRepeat (cause : RepeatCause) (priorOffDutyUses : Nat) (document : Bool) : Bool :=
  match cause with
  | .serviceAccident => true
  | .offDutyAccident => priorOffDutyUses == 0 && document
  | .parental | .pregnancy => document

inductive PostponeCause | service | parental | clinical | personal
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 79 n.º 2 a)–d) (vigor 1900-01-01). Grounds on which the CEM may postpone or
suspend a promotion/specialisation course (b)–d) on request; d) once only). -/
def mayPostpone (cause : PostponeCause) (requested document : Bool) (priorPersonal : Nat) : Bool :=
  match cause with
  | .service => document          -- "devidamente fundamentadas"
  | .parental | .clinical => requested && document
  | .personal => requested && priorPersonal == 0

inductive CourseEffect | demorado | preterido
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 79 n.ºs 3–4 (vigor 1900-01-01). Effect on the promotion falling due meanwhile. -/
def postponeEffect : PostponeCause → CourseEffect
  | .personal => .preterido
  | _ => .demorado

/-- Source: DL 90/2015 [anexo] art. 79 n.º 5 (vigor 1900-01-01). A militar who gave up a promotion course cannot be
nominated again. -/
def nominable (desisted : Bool) : Bool := !desisted

theorem preterido_only_personal (c : PostponeCause) : postponeEffect c = .preterido ↔ c = .personal := by
  cases c <;> decide

/-! ## Annex art. 80 — functioning of courses -/

inductive NominationMode | antiguidade | escolha | oferecimento | concurso
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 80 n.º 5 (vigor 1900-01-01). Conditions of courses leading to category change,
degree or specialisation published at least 30 days before the start. -/
def publicationInTime (publication start : Date) : Bool := decide (publication.addDays 30 ≤ start)

/-- Source: DL 90/2015 [anexo] art. 80 n.º 7 (vigor 1900-01-01). After such a course the militar stays in effective
service for the period fixed by the CEM, which may be reduced on request against an indemnity fixed by the CEM. -/
def mayLeaveAfterCourse (served minimum : Nat) (requested indemnityFixed : Bool) : Bool :=
  decide (minimum ≤ served) || (requested && indemnityFixed)

/-! ## Annex art. 85 — evaluation -/

/-- Source: DL 90/2015 [anexo] art. 85 n.º 2 a)–b) (vigor 1900-01-01). Militares in effective service subject to
periodic evaluation, at most one year apart. -/
def periodicEvaluated (p : Posto) (calmTop effective : Bool) : Bool :=
  effective && !(p == .alm || p == .valm || (p == .calm && calmTop))

def periodicIntervalOK (months : Nat) : Bool := months ≤ 12

/-- Source: DL 90/2015 [anexo] art. 85 n.º 3 a)–c) (vigor 1900-01-01). Extraordinary evaluation. -/
def extraordinaryDue (transfer : Bool) (monthsSinceLast : Nat) (evaluatorJustifies superiorOrder : Bool) : Bool :=
  (transfer && decide (6 ≤ monthsSinceLast)) || evaluatorJustifies || superiorOrder

/-! ## Annex art. 119 — reserve pay -/

/-- Routes to the reserve, annex 153.º n.º 1 a)–d). -/
inductive Route | ageLimit | maxTime | voluntary | other
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 119 n.ºs 1–3 (vigor 1900-01-01). Reserve pay (before supplements): routes a)–c)
equal to the active pay of the same posto and position; route d) the active pay times the service-time percentage
`pct` (milli-percent, set elsewhere), the condição-militar supplement included in the computation. -/
def reservePay (r : Route) (activePay : Cents) (pct : Rate) : Int :=
  match r with
  | .other => activePay * pct
  | _ => activePay * 100000

/-- Source: DL 90/2015 [anexo] art. 119 n.º 4 (vigor 1900-01-01). Right to complete 40 years of effective service
in reserve on duty (transition by age limit or under 155.º, not imputable). -/
def mayCompleteInReserve (byAgeLimitOr155 imputable : Bool) (effYears : Nat) : Bool :=
  byAgeLimitOr155 && !imputable && effYears < volServiceYears

/-- Source: DL 90/2015 [anexo] art. 119 n.º 6 (vigor 1900-01-01). Convened under 156.º: reserve pay or, by option,
the pay of the new post. -/
def convenedPay (optsForNew : Bool) (reserve new : Cents) : Cents := if optsForNew then new else reserve

/-- Routes a)–c) never get less than route d) when the percentage is at most 100 %. -/
theorem route_d_not_better (r : Route) (a : Cents) (pct : Rate) (ha : 0 ≤ a) (hp : pct ≤ 100000)
    (hr : r ≠ .other) : reservePay .other a pct ≤ reservePay r a pct := by
  cases r <;> simp [reservePay] at * <;> exact Int.mul_le_mul_of_nonneg_left hp ha

/-! ## Annex art. 122 — weapons -/

inductive Sit | ativo | reserva | reforma
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 122 n.º 3 (vigor 1900-01-01). Start of the five-year period: publication of the
change of situation or acquisition of the weapon (the later). -/
def certStart (publication acquisition : Date) : Date :=
  if decide (publication < acquisition) then acquisition else publication

def certDue (start : Date) (k : Nat) : Date := ⟨start.y + 5 * k, start.m, start.d⟩

/-- Source: DL 90/2015 [anexo] art. 122 n.ºs 2–3, 5 (vigor 1900-01-01). Every five-year period ended by `today`
contains a medical certificate. -/
def certsUpToDate (start today : Date) (certs : List Date) : Bool :=
  (List.range ((today.y - start.y) / 5 + 1)).all fun i =>
    !decide (certDue start (i + 1) ≤ today) ||
      certs.any fun c => decide (certDue start i < c) && decide (c ≤ certDue start (i + 1))

/-- Source: DL 90/2015 [anexo] art. 122 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Right to hold, use and carry a weapon
without licence. `penalty` = separação de serviço / reforma compulsiva / suspensão de serviço. -/
def armsRight (s : Sit) (penalty judicialDisarm disciplinaryDisarm certsOK : Bool) : Bool :=
  match s with
  | .ativo | .reserva => !penalty && !judicialDisarm && !disciplinaryDisarm
  | .reforma => certsOK && !judicialDisarm

theorem reforma_ignores_disciplinary (p : Bool) :
    armsRight .reforma p false true true = true ∧ armsRight .reserva p false true true = false := by
  cases p <;> decide

/-- Example: no certificate → the right of a reformado lapses on the fifth anniversary. -/
theorem cert_lapse_example :
    certsUpToDate ⟨2020, 3, 1⟩ ⟨2025, 2, 28⟩ [] = true ∧ certsUpToDate ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ [] = false ∧
    certsUpToDate ⟨2020, 3, 1⟩ ⟨2029, 1, 1⟩ [⟨2024, 6, 1⟩] = true := by decide

/-! ## Annex art. 150 — 48 months of temporary inactivity -/

inductive Origin | nonService | service
  deriving DecidableEq, Repr

inductive Inact | stays | mustRequestReforma
  deriving DecidableEq, Repr

/-- Source: DL 90/2015 [anexo] art. 150 n.º 1 a)–b) (vigor 1900-01-01). After 48 months without the board being able
to decide: non-service ⇒ must request reforma or unlimited leave; service ⇒ may stay up to 6 years, then must
request reforma (service accident / occupational disease) or unlimited leave. -/
def inactivityOutcome (o : Origin) (months : Nat) (boardDecided : Bool) : Inact :=
  if boardDecided || months < forcedChoiceMonths then .stays
  else match o with
    | .nonService => .mustRequestReforma
    | .service => if months < serviceRelatedMaxMonths then .stays else .mustRequestReforma

/-- Source: DL 90/2015 [anexo] art. 150 n.º 2 (vigor 1900-01-01). Custodial coercive measures do not take the militar
out of effective service. -/
def effectiveUnderCoercion : Bool := true

/-- A service-related inactivity gives exactly 24 more months than a non-service one. -/
theorem service_extra_24 (m : Nat) :
    (inactivityOutcome .nonService m false = .stays ↔ m < 48) ∧
    (inactivityOutcome .service m false = .stays ↔ m < 72) := by
  unfold inactivityOutcome
  simp only [forcedChoiceMonths, serviceRelatedMaxMonths, Bool.false_or]
  constructor
  · by_cases h : m < 48 <;> simp [h]
  · by_cases h : m < 48
    · simp [h]; omega
    · by_cases h2 : m < 72 <;> simp [h, h2]

/-! ## Annex art. 174 — adido ao quadro -/

inductive Situ | comissaoEspecial | inatividade | licencaIlimitada | comissaoNormal
  deriving DecidableEq, Repr

structure Normal where
  outsideSince : Option Date       -- a) in functions outside the FA structure since this day
  cooperationSince : Option Date   -- b) in military technical cooperation since this day
  today : Date
  almNotCEM : Bool          -- c)
  awaitingSeparation : Bool -- d)
  awaitingPublication : Bool -- e)
  reserveSustained : Bool   -- f) 159.º
  deficienteInActive : Bool -- g)
  pow : Bool                -- h) prisoner of war / missing
  deserter : Bool           -- i)
  legal : Bool              -- j)

/-- Since `since`, functions have lasted more than a year on `today`; `none`, no such functions.
Source: DL 90/2015 [anexo] art. 174 n.º 2 a), b) (vigor 2021-08-26). -/
def moreThanOneYear (since : Option Date) (today : Date) : Bool :=
  since.any fun d => decide (Law.Prazos.addMonths d 12 < today)

/-- Source: DL 90/2015 [anexo] art. 174 n.ºs 1–2 (vigor 2021-08-26). Adido ao quadro. -/
def adido (s : Situ) (n : Normal) : Bool :=
  match s with
  | .comissaoNormal =>
    moreThanOneYear n.outsideSince n.today || moreThanOneYear n.cooperationSince n.today ||
    n.almNotCEM || n.awaitingSeparation || n.awaitingPublication || n.reserveSustained ||
    n.deficienteInActive || n.pow || n.deserter || n.legal
  | _ => true

/-- Outside the structure since 10 January 2025: adido from 11 January 2026 on. -/
example : [10, 11].map (fun d => adido .comissaoNormal ⟨some ⟨2025, 1, 10⟩, none, ⟨2026, 1, d⟩,
    false, false, false, false, false, false, false, false⟩) = [false, true] := by decide

/-- Source: DL 90/2015 [anexo] art. 174 n.º 3 (vigor 2021-08-26). Effectives of the quadro exclude adidos. -/
def quadroEffectives (l : List (Situ × Normal)) : Nat := (l.filter fun x => !adido x.1 x.2).length

/-! ## Annex art. 210 — tirocínios -/

/-- Source: DL 90/2015 [anexo] art. 210 n.º 1 (vigor 1900-01-01). CEMA dispensation for exceptional service
convenience, in one rank only. -/
def mayDispense (exceptional : Bool) (priorDispensedRanks : Nat) : Bool := exceptional && priorDispensedRanks == 0

/-- Source: DL 90/2015 [anexo] art. 210 n.º 2 (vigor 1900-01-01). Embarkation time met when, for an eligible
subaltern whose reduction is granted, embarkation + service in the unit covers the requirement and embarkation is
at least half of it. Months. -/
def embarkOK (eligible granted : Bool) (required embark service : Nat) : Bool :=
  if eligible && granted then decide (required ≤ 2 * embark) && decide (required ≤ embark + service)
  else decide (required ≤ embark)

/-- Source: DL 90/2015 [anexo] art. 210 n.º 3 (vigor 1900-01-01). Navigation time halved, automatically, for an
eligible subaltern with at least one year in the unit. -/
def navOK (eligible : Bool) (serviceMonths required nav : Nat) : Bool :=
  if eligible && decide (12 ≤ serviceMonths) then decide (required ≤ 2 * nav) else decide (required ≤ nav)

/-- Halving embarkation under n.º 2 needs unit service of at least the other half; navigation is halved under n.º 3
with any service ≥ 12 months. -/
theorem n2_vs_n3 (r e s : Nat) (h : 2 * e = r) :
    (embarkOK true true r e s = true ↔ e ≤ s) ∧ navOK true 12 r e = true := by
  subst h; simp [embarkOK, navOK]; omega

/-! ## Annex art. 265 — RC/RV in treatment at the end of service -/

/-- Source: DL 90/2015 [anexo] art. 265 n.ºs 1–2 (vigor 1900-01-01). Service-related: assistance until the board's
decision is homologated; posto and form of service kept until then but at most three years from the impediment. -/
def assistanceServiceCase (homologated : Bool) : Bool := !homologated
def keptUntil (impediment : Date) (homologation : Date) : Date :=
  let cap : Date := ⟨impediment.y + rcMedicalMaxYears, impediment.m, impediment.d⟩
  if decide (homologation ≤ cap) then homologation else cap

/-- Source: DL 90/2015 [anexo] art. 265 n.º 3 (vigor 1900-01-01). Non-service hospitalisation: assistance unless
declined, while not discharged and transfer to a civil hospital is not possible without serious harm. -/
def assistanceNonService (declined discharged transferPossible : Bool) : Bool :=
  !declined && !discharged && !transferPossible

theorem kept_le_three_years (i h : Date) :
    (keptUntil i h).key ≤ (⟨i.y + 3, i.m, i.d⟩ : Date).key := by
  unfold keptUntil
  simp only [rcMedicalMaxYears]
  split
  · next hh => exact of_decide_eq_true hh
  · exact Nat.le_refl _

end Law.Acts.DL_90_2015.P007
