import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1913: DL 181/2006, DL 165-B/2009, DL 91/2012, DL 163/2012, DL 22/2014, DL 180/2014

## Articles formalized
* DL 181/2006 arts. 11 (60/20/20 split of coima proceeds), 12 n.º 2 (regional information due by 31 March).
* DL 165-B/2009 [corpo] arts. 3 (director: choice first, simplified concurso otherwise; 10-day publicity; jury of
  three), 4 (three-year commission renewable once; accumulation; 5-day acceptance; 90/60-day renewal deadlines;
  gestão corrente at most 90 days), 5 (grounds of cessation; 30-day pre-aviso; 90-day request with tacit approval
  after 30 days), 10 (social protection of concurso directors: exclusive local regime, insurance split 35/65 with
  the worker's share capped, unemployment protection), 12 (labour regime of centre workers; prior authorisation;
  contract contents; 30-day notice of a change of local law), 13 (local recruitment: requirements, 10-day publicity),
  17 (workers' social protection: local regime or insurance 35/65 with cap).
* DL 91/2012 [corpo] arts. 7 (directly harvested mixtures: 40 years unsown, ≤ 1 % non-typical, banned species,
  Rumex ≤ 0,05 %), 8 (grown mixtures: 40 years, five generations, forage components), 12 (5 % annual ceiling).
* DL 163/2012 [decreto] arts. 3 (one director-general, two deputies; suspension of academic links on request),
  10 (eligibility of consultants; compatibility).
* DL 22/2014 [corpo] arts. 7 (13-hour minimum; short actions 3–6 h), 8 (one-fifth cap on actions certified by the
  training entities and on MOOCs), 9 (≥ 50 % scientific-pedagogical, ≥ 4/5 accredited), 15 (internal trainers;
  three-year obligation; external trainers), 16 n.º 2 (25 h per year), 20-A (team of three; fee 50 % of TRU level 9),
  21 (31 August reporting; first failure voids the actions, second ends the accreditation).
* DL 180/2014 art. 3 d), e), h) (competition period; historic vehicle).

## Modelling choices and readings
* Money in cents, percentages as `Rate` (milli-percent); shares are exact in 10⁻⁵ cent (`scaled`).
* Periods in days (DL 165-B/2009 arts. 3–5, 12, 13) are counted as calendar days on `Date.toDays`: the articles do
  not state the counting regime. Year periods use `Law.Prazos.addMonths` (36 months = three years).
* "Até N dias antes do termo" (art. 4 n.ºs 4–5): the act must happen on or before the day N days before the end.
* DL 91/2012 arts. 7–8: "não tenha sido semeado nos 40 anos anteriores à data do pedido" — a sowing on day `s` is
  inside the window iff `s + 40 years > request`; sowing exactly 40 years before the request is allowed.
* DL 22/2014 art. 8 n.º 3 applies "o limite máximo previsto no número anterior" to MOOCs: read either as a separate
  one-fifth cap or as one cap shared with the n.º 1 b) actions; `caps_readings_differ` gives the case.
* DL 163/2012 art. 10 n.º 1 c): whether "habilitados com licenciatura … 14 valores" qualifies docentes and
  investigadores too, or only licenciados, is ambiguous; both readings are modelled (`consultant_readings_differ`).
* DL 180/2014 art. 3 h): "mais de 30 anos a contar da data do fabrico ou da primeira matrícula" read as either date
  sufficing (the older one governs, `historic_older_date_suffices`); strictly more than 30 years.
* DL 165-B/2009 arts. 10 n.º 4 / 17 n.º 2: the worker pays 35 % but no more than his notional Portuguese
  contribution (n.º 5 / n.º 3); IC pays 65 %. The text does not say who bears the difference when the cap binds.

## Findings
None.

## Notes
* DL 165-B/2009 arts. 10 n.º 5 and 17 n.º 3: read literally (IC 65 %, worker capped), the premium is not fully
  allocated when the cap binds (`cap_leaves_premium_unallocated`). The obvious reading is that IC bears the rest;
  a drafting gap, not reported as a finding.
* DL 165-B/2009 art. 4: renewal "uma única vez" gives a six-year maximum (`commission_max_six_years`); the 90-day
  report deadline always precedes the 60-day decision deadline (`report_before_decision`).
* DL 22/2014: art. 8 n.º 2 (≤ 1/5 non-CCPFC actions) and art. 9 (≥ 4/5 accredited) point the same way; MOOCs are
  accredited (art. 7 n.º 1 read with art. 6 n.º 1 e), read from the DB), so even under the separate-cap reading of
  art. 8 n.º 3 art. 9 can be met (`separate_caps_compatible_with_art9`).
* DL 163/2012 art. 4 n.º 3 cites "alíneas v) a x) do n.º 2 do artigo 2.º" (not checked; art. 4 triaged).

## Left out
* DL 181/2006 art. 12 n.º 1; DL 165-B/2009 art. 3 n.ºs 4–5, 7, art. 13 n.ºs 2–5 (procedure without a decidable
  condition); art. 10 n.º 7 / art. 17 n.º 4 (internal regulation). DL 91/2012 art. 7 n.ºs 2–3 and art. 8 n.º 2
  are judgment inputs. Triaged: DL 163/2012 arts. 4, 8.
-/

namespace Law.Acts.Varios.P1913

open Law
open Law.Prazos (addMonths)

/-! ## DL 181/2006 -/

/-- Source: DL 181/2006 [decreto] art. 11 (vigor 1900-01-01). Shares (milli-percent) of coima proceeds, whatever the
procedural stage of payment: State 60 %, entity that writes the auto and instructs 20 %, entity that applies 20 %. -/
def coimaShareState : Rate := 60000
def coimaShareInstructor : Rate := 20000
def coimaShareApplier : Rate := 20000

/-- Source: DL 181/2006 [decreto] art. 11 (vigor 1900-01-01). Split of a coima of `x` cents (10⁻⁵ cent units);
when the same entity instructs and applies, it receives both shares. -/
def coimaSplit (x : Cents) : Int × Int × Int :=
  (scaled x coimaShareState, scaled x coimaShareInstructor, scaled x coimaShareApplier)

theorem coimaSplit_exhaustive (x : Cents) :
    (coimaSplit x).1 + (coimaSplit x).2.1 + (coimaSplit x).2.2 = scaled x 100000 := by
  simp only [coimaSplit, scaled, coimaShareState, coimaShareInstructor, coimaShareApplier]; omega

/-- Source: DL 181/2006 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Regional services send the art. 7 information
to the Instituto do Ambiente by 31 March of each year. -/
def regionalInfoDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

def regionalInfoOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ regionalInfoDeadline year)

/-! ## DL 165-B/2009 — directors of cultural centres -/

/-- Source: DL 165-B/2009 [corpo] art. 3 n.ºs 1–2 (vigor 1900-01-01). Recruitment route: choice from members of the
diplomatic/consular mission (with the head's agreement) or leitores with relevant experience; only when that is not
possible, simplified concurso among persons with relevant experience. -/
inductive Route | choice | concurso | none
  deriving DecidableEq, Repr

def directorRoute (choicePossible missionMember headAgrees leitor relevantCV : Bool) : Route :=
  if choicePossible then
    if relevantCV && ((missionMember && headAgrees) || leitor) then .choice else .none
  else if relevantCV then .concurso else .none

/-- Source: DL 165-B/2009 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The simplified concurso is published for 10 days:
applications are open while `published ≤ t < published + 10`. -/
def concursoOpen (published t : Date) : Bool :=
  decide (published.toDays ≤ t.toDays ∧ t.toDays < published.toDays + 10)

/-- Source: DL 165-B/2009 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Jury: a president and two vogais designated by the
IC president among persons of recognised competence. -/
def juryValid (presidents vogais : Nat) (allCompetent designatedByICPresident : Bool) : Bool :=
  presidents == 1 && vogais == 2 && allCompetent && designatedByICPresident

theorem concurso_only_if_choice_impossible (a b c d : Bool) :
    directorRoute true a b c d ≠ .concurso := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- Source: DL 165-B/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Commission of three years, renewable once for an
equal period: end of the current commission given the start and the number of renewals (0 or 1). -/
def commissionEnd (start : Date) (renewals : Nat) : Date := addMonths start (36 * (min renewals 1 + 1))

def renewalAllowed (renewalsSoFar : Nat) : Bool := renewalsSoFar == 0

theorem commission_max_six_years (s : Date) (r : Nat) :
    commissionEnd s r = addMonths s 36 ∨ commissionEnd s r = addMonths s 72 := by
  unfold commissionEnd
  rcases Nat.le_total r 1 with h | h
  · rcases Nat.le_one_iff_eq_zero_or_eq_one.mp h with h0 | h1
    · subst h0; left; rfl
    · subst h1; right; rfl
  · right; rw [Nat.min_eq_right h]

/-- Source: DL 165-B/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A director recruited by choice holds the post in
accumulation while the other function lasts, within the n.º 1 limit: the earlier of the two end dates. -/
def choiceDirectorEnd (start functionEnd : Date) (renewals : Nat) : Date :=
  let c := commissionEnd start renewals
  if functionEnd ≤ c then functionEnd else c

/-- Source: DL 165-B/2009 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Acceptance within five days counted from the
publication of the designation despacho. -/
def acceptanceOnTime (published accepted : Date) : Bool :=
  decide (published.toDays ≤ accepted.toDays ∧ accepted.toDays ≤ published.toDays + 5)

/-- Source: DL 165-B/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The activity report is due up to 90 days before
the end of the commission; renewal also rests on the analysis of performance (judgment input). -/
def reportOnTime (commEnd report : Date) : Bool := decide (report.toDays + 90 ≤ commEnd.toDays)

/-- Source: DL 165-B/2009 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The renewal decision is communicated up to 60 days
before the end. -/
def decisionOnTime (commEnd notified : Date) : Bool := decide (notified.toDays + 60 ≤ commEnd.toDays)

theorem report_before_decision (e r : Date) (h : reportOnTime e r = true) :
    decisionOnTime e r = true := by
  simp only [reportOnTime, decisionOnTime, decide_eq_true_eq] at *; omega

/-- Source: DL 165-B/2009 [corpo] art. 4 n.ºs 6–7 (vigor 1900-01-01). After non-renewal, gestão corrente until the
new holder is designated, for at most 90 days. -/
def gestaoCorrenteOk (commEnd t : Date) : Bool := decide (t.toDays ≤ commEnd.toDays + 90)

/-- Source: DL 165-B/2009 [corpo] art. 5 (vigor 1900-01-01). Grounds of cessation of the director's commission. -/
inductive CessationGround
  | accumulatedFunctionEnded        -- a)
  | maxDurationReached              -- b)
  | nonRenewalNotified              -- c)
  | centreAbolished                 -- d)
  | presidentDecision (notice : Date) (effect : Date)  -- e)
  | ownRequest (filed : Date) (effect : Date) (decidedBy : Option Date)  -- f)

/-- Source: DL 165-B/2009 [corpo] art. 5 a)–f) (vigor 1900-01-01). Whether the ground validly ends the commission:
e) needs a reasoned decision with 30 days' pre-aviso; f) needs 90 days' notice and is granted (expressly, by the
`granted` input, or tacitly when no decision within 30 days of filing). For a), a) applies only to directors
recruited by choice (art. 4 n.º 2). -/
def cessationValid (byChoice reasoned granted : Bool) : CessationGround → Bool
  | .accumulatedFunctionEnded => byChoice
  | .maxDurationReached => true
  | .nonRenewalNotified => true
  | .centreAbolished => true
  | .presidentDecision n e => reasoned && decide (n.toDays + 30 ≤ e.toDays)
  | .ownRequest f e d =>
      decide (f.toDays + 90 ≤ e.toDays) &&
        (match d with
         | none => true
         | some t => if t.toDays ≤ f.toDays + 30 then granted else true)

theorem silence_grants_request (f e : Date) (h : f.toDays + 90 ≤ e.toDays) (r g c : Bool) :
    cessationValid c r g (.ownRequest f e none) = true := by
  simp [cessationValid, h]

/-- Source: DL 165-B/2009 [corpo] art. 10 n.ºs 1–3, 6 (vigor 1900-01-01). Social protection of directors recruited by
concurso. -/
inductive Regime | localOnly | portuguese
  deriving DecidableEq, Repr

def directorRegime (countryBoundByInstrument localRegistrationMandatory : Bool) : Regime :=
  if !countryBoundByInstrument && localRegistrationMandatory then .localOnly else .portuguese

/-- Source: DL 165-B/2009 [corpo] art. 10 n.º 3 (vigor 1900-01-01). CGA subscribers under the exclusive local regime
keep subscriber status, owe no quotas and the time does not count as paid quotas. -/
def cgaStatus (wasCGA : Bool) (r : Regime) : Bool × Bool × Bool :=
  -- (keepsSubscriber, owesQuota, timeCountsAsQuota)
  if wasCGA && r == .localOnly then (true, false, false) else (wasCGA, wasCGA, wasCGA)

/-- Source: DL 165-B/2009 [corpo] art. 10 n.º 6 (vigor 1900-01-01). Unemployment protection under DL 220/2006 is
guaranteed whenever it is not ensured under n.ºs 1–5. -/
def unemploymentFallback (protectedOtherwise : Bool) : Bool := !protectedOtherwise

/-- Source: DL 165-B/2009 [corpo] art. 10 n.ºs 4–5 (vigor 1900-01-01); DL 165-B/2009 [corpo] art. 17 n.ºs 2–3
(vigor 1900-01-01). Insurance for uncovered eventualities: worker 35 %, IC 65 %, the worker's share capped at what
he would pay in the Portuguese general regime (`ptCost`, cents). Result (worker, IC) in 10⁻⁵ cent. -/
def insuranceSplit (premium ptCost : Cents) : Int × Int :=
  (min (scaled premium 35000) (scaled ptCost 100000), scaled premium 65000)

theorem split_full_without_cap (p c : Cents) (h : scaled p 35000 ≤ scaled c 100000) :
    (insuranceSplit p c).1 + (insuranceSplit p c).2 = scaled p 100000 := by
  simp only [insuranceSplit]; rw [Int.min_eq_left h]; simp only [scaled]; omega

theorem cap_leaves_premium_unallocated (p c : Cents) (h : scaled c 100000 < scaled p 35000) :
    (insuranceSplit p c).1 + (insuranceSplit p c).2 < scaled p 100000 := by
  simp only [insuranceSplit, Int.min_eq_right (Int.le_of_lt h)]; simp only [scaled] at *; omega

/-- Source: DL 165-B/2009 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Insurance is taken (where possible) when the
director is under the exclusive local regime and that regime does not cover the eventualities. -/
def directorInsuranceRequired (r : Regime) (localCovers possible : Bool) : Bool :=
  r == .localOnly && !localCovers && possible

/-- Source: DL 165-B/2009 [corpo] art. 17 n.ºs 1–2 (vigor 1900-01-01). Workers are under the local regime when it
covers the general-regime eventualities and work accidents (unless an international instrument allows the
Portuguese system); otherwise insurance where possible. -/
def workerCoverage (localCovers instrumentAllowsPT possible : Bool) : String :=
  if instrumentAllowsPT then "portuguese-or-local per instrument"
  else if localCovers then "local" else if possible then "insurance" else "uncovered"

/-- Source: DL 165-B/2009 [corpo] art. 12 n.ºs 1–3 (vigor 1900-01-01). Law applicable to a matter: Portuguese public
employment regime for cessation, discipline, equality and incompatibilities unless local imperative law is more
favourable; subsidiarily for matters local law does not regulate; otherwise local private labour law. -/
inductive Matter | cessation | discipline | equality | incompat | other
  deriving DecidableEq, Repr

def applicableLaw (m : Matter) (localMoreFavourableImperative localRegulates : Bool) : String :=
  if m != .other && !localMoreFavourableImperative then "portuguese-public"
  else if !localRegulates then "portuguese-public-subsidiary"
  else "local-private"

/-- Source: DL 165-B/2009 [corpo] art. 12 n.ºs 4–5 (vigor 1900-01-01). A contract is valid only with prior
authorisation of the IC president, written form and all eleven mandatory particulars (alíneas a)–l)). -/
def contractValid (authorised written : Bool) (particularsPresent : Nat) : Bool :=
  authorised && written && particularsPresent == 11

/-- Source: DL 165-B/2009 [corpo] art. 12 n.º 7 (vigor 1900-01-01). A change in the local law identified under n.º 5
l) is communicated in writing within the 30 days after it takes effect. -/
def changeNoticeOnTime (effect notified : Date) (inWriting : Bool) : Bool :=
  inWriting && decide (effect.toDays ≤ notified.toDays ∧ notified.toDays ≤ effect.toDays + 30)

/-- Source: DL 165-B/2009 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Requirements for local recruitment: age ≥ 18
(unless local law provides otherwise, `localMinAge`), qualifications of the reference career, fitness, not barred,
command of Portuguese and of the local language; concurso published 10 days. -/
def candidateEligible (age : Nat) (localMinAge : Option Nat)
    (qualified fit notBarred portuguese localLanguage : Bool) : Bool :=
  decide (age ≥ localMinAge.getD 18) && qualified && fit && notBarred && portuguese && localLanguage

def localConcursoOpen (published t : Date) : Bool := concursoOpen published t

/-! ## DL 91/2012 — preservation seed mixtures -/

/-- Source: DL 91/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01); DL 91/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01).
The harvesting site must not have been sown in the 40 years before the application. -/
def siteUnsown (lastSown : Option Date) (application : Date) : Bool :=
  match lastSown with
  | none => true
  | some s => decide (addMonths s 480 ≤ application)

/-- Source: DL 91/2012 [corpo] art. 7 n.ºs 1–4 (vigor 1900-01-01). Directly harvested mixture: harvested in its
source area within the region of origin, site unsown for 40 years, adequate share and germination of typical
components (judgment inputs), at most 1 % by weight of non-typical species, no Avena fatua, Avena sterilis or
Cuscuta, and at most 0,05 % of Rumex other than R. acetosella and R. maritimus. Weights in any common unit. -/
def directMixtureOk (inSourceAreaInRegion : Bool) (lastSown : Option Date) (application : Date)
    (shareAdequate germinationSufficient : Bool)
    (total nonTypical bannedAvenaCuscuta rumexOther : Nat) : Bool :=
  inSourceAreaInRegion && siteUnsown lastSown application && shareAdequate && germinationSufficient &&
    decide (100 * nonTypical ≤ total) && bannedAvenaCuscuta == 0 && decide (10000 * rumexOther ≤ 5 * total)

/-- Source: DL 91/2012 [corpo] art. 8 n.ºs 1–4 (vigor 1900-01-01). Grown mixture: seeds harvested in the source area
in the region of origin, site unsown for 40 years, typical species (judgment), forage components meeting the
commercial-seed requirements before mixing, at most five generations of multiplication. -/
def grownMixtureOk (inSourceAreaInRegion : Bool) (lastSown : Option Date) (application : Date)
    (typical forageComponentsCompliant : Bool) (generations : Nat) : Bool :=
  inSourceAreaInRegion && siteUnsown lastSown application && typical && forageComponentsCompliant &&
    decide (generations ≤ 5)

/-- Source: DL 91/2012 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Preservation mixtures marketed in a year may not
exceed 5 % of the weight of all forage seed mixtures marketed in the country that year. -/
def annualQuotaOk (preservation totalForageMixtures : Nat) : Bool :=
  decide (100 * preservation ≤ 5 * totalForageMixtures)

theorem exactly_forty_years_ok (s : Date) : siteUnsown (some s) (addMonths s 480) = true := by
  show decide (Date.key _ ≤ Date.key _) = true
  exact decide_eq_true (Nat.le_refl _)

/-! ## DL 163/2012 — DGPJ -/

/-- Source: DL 163/2012 [decreto] art. 3 n.ºs 1–2 (vigor 2022-06-01). One director-general (1.º grau) and two
deputies (2.º grau); holding either post suspends, at the holder's request, contractual links with higher-education
institutions and the running of periods for academic examinations. -/
def dgpjDirectorGeneral : Nat := 1
def dgpjDeputies : Nat := 2

inductive DgpjPost | directorGeneral | deputy | other
  deriving DecidableEq, Repr

def academicSuspension (p : DgpjPost) (requested : Bool) : Bool := p != .other && requested

/-- Source: DL 163/2012 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Consultants in the planning and legislative
policy areas: a) doctors or masters in legal research or planning; b) persons of recognised merit (judgment);
c) university teachers, researchers and graduates with a five-year licenciatura or Bologna licenciatura plus
master's, with grade ≥ 14. `qualifierCoversAll` selects whether the qualification and grade in c) bind teachers and
researchers too. -/
def consultantEligible (qualifierCoversAll : Bool) (doctorOrMasterInArea merit : Bool)
    (teacherOrResearcher graduate fiveYearOrBolognaMaster : Bool) (grade : Nat) : Bool :=
  let qual := fiveYearOrBolognaMaster && decide (grade ≥ 14)
  doctorOrMasterInArea || merit ||
    (if qualifierCoversAll then (teacherOrResearcher || graduate) && qual
     else teacherOrResearcher || (graduate && qual))

theorem consultant_readings_differ :
    consultantEligible false false false true false false 12 = true ∧
    consultantEligible true false false true false false 12 = false := by decide

theorem grade_13_graduate_excluded (b : Bool) :
    consultantEligible b false false false true true 13 = false := by cases b <;> decide

/-- Source: DL 163/2012 [decreto] art. 10 n.º 2 (vigor 1900-01-01). No exclusivity: compatible with full-time
university teaching, and with any other function if authorised by the director-general. -/
def consultantCompatible (isUniversityTeaching authorised : Bool) : Bool := isUniversityTeaching || authorised

/-! ## DL 22/2014 — continuous training of teachers -/

/-- Source: DL 22/2014 [corpo] art. 6 n.º 1 (vigor 2025-02-15). Training modalities a)–e), used by arts. 7–8. -/
inductive Modality | course | workshop | studyCircle | shortAction | mooc
  deriving DecidableEq, Repr

/-- Source: DL 22/2014 [corpo] art. 7 n.ºs 1–2 (vigor 2025-02-15). Courses, workshops, study circles and MOOCs last
at least 13 hours and are CCPFC-accredited; short actions last between 3 and 6 hours. -/
def durationOk : Modality → Nat → Bool
  | .shortAction, h => decide (3 ≤ h ∧ h ≤ 6)
  | _, h => decide (13 ≤ h)

def ccpfcAccredited : Modality → Bool
  | .shortAction => false
  | _ => true

theorem short_and_long_disjoint (m : Modality) (h : Nat) (hm : m ≠ .shortAction) :
    durationOk m h = true → durationOk .shortAction h = false := by
  cases m <;> simp_all [durationOk] <;> omega

/-- Source: DL 22/2014 [corpo] art. 8 n.ºs 1–3 (vigor 2025-02-15). Hours that count for the ECD: actions certified by
the training entities (n.º 1 b)) count up to one fifth of the mandatory hours of the step/cycle; MOOCs (art. 6 n.º 1
e)) are under the same cap, either separately (`shared = false`) or jointly with the b) actions (`shared = true`).
Returns the countable hours. -/
def countableHours (shared : Bool) (mandatory accreditedOther entityCertified mooc : Nat) : Nat :=
  let cap := mandatory / 5
  if shared then
    let capped := min (entityCertified + mooc) cap
    accreditedOther + capped
  else accreditedOther + min entityCertified cap + min mooc cap

/-- Whether the hours used respect the art. 8 caps exactly (5·x ≤ mandatory, no rounding). -/
def capsRespected (shared : Bool) (mandatory entityCertified mooc : Nat) : Bool :=
  if shared then decide (5 * (entityCertified + mooc) ≤ mandatory)
  else decide (5 * entityCertified ≤ mandatory ∧ 5 * mooc ≤ mandatory)

theorem caps_readings_differ :
    capsRespected false 50 10 10 = true ∧ capsRespected true 50 10 10 = false := by decide

/-- Source: DL 22/2014 [corpo] art. 9 (vigor 1900-01-01). For evaluation and progression, at least 50 % of the training
is in the scientific-pedagogical dimension and at least four fifths is CCPFC-accredited. -/
def art9Ok (total scientificPedagogical accredited : Nat) : Bool :=
  decide (2 * scientificPedagogical ≥ total ∧ 5 * accredited ≥ 4 * total)

theorem separate_caps_compatible_with_art9 :
    capsRespected false 50 10 10 = true ∧ art9Ok 50 25 40 = true := by decide

/-- Source: DL 22/2014 [corpo] art. 15 n.ºs 1–2, 4–5 (vigor 1900-01-01). A teacher who held a research-leave
exemption joins the internal trainer pool for at least three school years after the grant ends; external trainers
(CCPFC-accredited, outside the associated schools) may be used only if no internal trainer has an adequate profile
or for central-service programmes needing a specific profile. -/
def mandatoryPoolUntilYear (grantEndSchoolYear : Nat) : Nat := grantEndSchoolYear + 3

def externalTrainerAllowed (accredited noAdequateInternal centralProgramme : Bool) : Bool :=
  accredited && (noAdequateInternal || centralProgramme)

/-- Source: DL 22/2014 [corpo] art. 16 n.º 2 (vigor 1900-01-01). If the pedagogical committee so decides, those
trainers give at least 25 hours of in-person training in each of the three school years. -/
def formerGranteeHoursOk (committeeDecided : Bool) (hoursPerYear : List Nat) : Bool :=
  !committeeDecided || (hoursPerYear.length == 3 && hoursPerYear.all (fun h => decide (25 ≤ h)))

theorem former_grantee_total_ge_75 (a b c : Nat)
    (h : formerGranteeHoursOk true [a, b, c] = true) : 75 ≤ a + b + c := by
  simp [formerGranteeHoursOk] at h; omega

/-- Source: DL 22/2014 [corpo] art. 20-A n.ºs 1, 3 (vigor 2019-06-29). External evaluation team: three experts, two
IGEC inspectors and one external expert; external experts are higher-education teachers or researchers, preferably
doctors, or masters/licenciados with an especially relevant recognised curriculum. -/
def teamValid (igecInspectors external : Nat) : Bool := igecInspectors == 2 && external == 1

def externalExpertEligible (teacherOrResearcher doctor masterOrLic relevantCV : Bool) : Bool :=
  teacherOrResearcher && (doctor || (masterOrLic && relevantCV))

/-- Source: DL 22/2014 [corpo] art. 20-A n.º 5 (vigor 2019-06-29). Fee per external evaluation and expert: 50 % of
level 9 of the TRU (`level9`, cents, a parameter); returns 10⁻⁵ cent. Travel and subsistence (n.º 6) are extra. -/
def expertFee (level9 : Cents) : Int := scaled level9 50000

/-- Source: DL 22/2014 [corpo] art. 20-A n.ºs 4–5 (vigor 2019-06-29). Global protocol value transferred from IGEC. -/
def protocolValue (level9 : Cents) (evaluations expertsPerEvaluation : Nat) : Int :=
  (evaluations * expertsPerEvaluation : Nat) * expertFee level9

/-- Source: DL 22/2014 [corpo] art. 21 n.ºs 2–3 (vigor 1900-01-01). Training entities submit the annual records
electronically by 31 August; the first failure ends the validity of the actions concerned, the second ends the
entity's accreditation. -/
def recordsDeadline (year : Nat) : Date := ⟨year, 8, 31⟩

inductive Sanction | none | actionsInvalid | accreditationEnds
  deriving DecidableEq, Repr

def reportingSanction (priorFailures : Nat) (sent : Option Date) (year : Nat) : Sanction :=
  match sent with
  | some d => if d ≤ recordsDeadline year then .none else
      if priorFailures = 0 then .actionsInvalid else .accreditationEnds
  | none => if priorFailures = 0 then .actionsInvalid else .accreditationEnds

theorem second_failure_ends_accreditation (k y : Nat) :
    reportingSanction (k + 1) none y = .accreditationEnds := rfl

/-! ## DL 180/2014 — vehicles in sporting competitions -/

/-- Source: DL 180/2014 [corpo] art. 3 d)–e) (vigor 2020-09-16). The competition runs from the start of the
administrative checks to the opening of the parc fermé after official results. -/
def inCompetition (checksStart parcFermeOpened t : Date) : Bool :=
  decide (checksStart ≤ t ∧ t ≤ parcFermeOpened)

/-- Source: DL 180/2014 [corpo] art. 3 h) (vigor 2020-09-16). Historic vehicle: designed or altered for
competition, more than 30 years from manufacture or first registration, in adequate condition. -/
def historicVehicle (forCompetition goodCondition : Bool) (manufactured : Date) (firstReg : Option Date)
    (today : Date) : Bool :=
  let old (d : Date) := decide (addMonths d 360 < today)
  forCompetition && goodCondition &&
    (old manufactured || (match firstReg with | some r => old r | none => false))

theorem historic_older_date_suffices (m r t : Date) (h : addMonths m 360 < t) :
    historicVehicle true true m (some r) t = true := by
  simp [historicVehicle, h]

theorem exactly_thirty_not_historic (m : Date) :
    historicVehicle true true m none (addMonths m 360) = false := by
  show (decide (Date.key _ < Date.key _) || false) = false
  simp

end Law.Acts.Varios.P1913
