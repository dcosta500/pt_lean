import Law.Common

/-!
# Varios batch 1870: DL 68/2004 arts. 13, 14, 15, 19, 20, DL 1/2007 arts. 1-A, 11, DL 239/2007 arts. 9 to 14, 22,
# DL 138/2009 arts. 7, 9, DL 12/2011 arts. 3, 12, 16, DL 22/2019 arts. 6, 11, 12

## Articles formalized
* DL 68/2004 (ficha técnica da habitação) art. 13 (offences a) to f), coima frames by kind of offender, negligence
  always punishable), art. 14 (accessory sanctions, two-year cap for b) and c)), art. 15 (instructing and deciding
  authority per offence, revenue split 60/40 and 100 % to the municipality for d)), art. 19 (90-day term for the
  portaria), art. 20 (90-day adaptation term from the portaria's entry into force).
* DL 1/2007 art. 1-A c) (royal jelly: secretion of worker bees aged 3 to 10 days), art. 11 (accessory sanctions,
  two-year cap for b) to g)).
* DL 239/2007 (provas de agregação) art. 9 (45 + 5 working days), art. 10 (jury composition), art. 11 (quorum,
  voting, casting vote, dispensation of the prior meeting, presence at the public provas), art. 12 (preliminary
  appraisal: 60, 10, 5 working days, prior hearing before a non-admission), art. 13 (40 working days, two sessions of
  at most 2 h with a 2 h to 24 h gap, seminar 1 h + discussion 1 h, equal time for the candidate), art. 14 (result,
  10 + 5 working days), art. 22 (entry into force 30 days after publication on 2007-06-19).
* DL 138/2009 art. 7 (three unpaid members, DGPC director presides, three-year mandate), art. 9 (60-day term).
* DL 12/2011 art. 3 n.º 2 (conditions for an implementing measure), art. 12 (assessment before placing on the market,
  presumptions of conformity with annex V, ten-year retention, ten-day delivery, Portuguese language), art. 16
  (provisions whose breach is a serious economic offence, seizure, ASAE).
* DL 22/2019 art. 6 (transition of workers: conditions, effects on publication of the list, 90-day delivery of files),
  art. 11 n.ºs 2 to 5 (delegation contracts lapse when the municipality assumes the competences; platforms by end of
  2020), art. 12 (entry into force, retroactive effects to 2019-01-01, 60-day opt-out communication for 2019).

## Modelling choices and readings
* Coimas are `Cents`; percentages are `Rate` (milli-percent, 100 % = 100000).
* "N dias após / a contar de" a date does not count that date (last day = date + N). "Dois/três/dez anos" from a date
  end on the same calendar day that many years later.
* Working days ("dias úteis", DL 239/2007) are an abstract index (`WorkDay := Nat`, one unit per working day):
  holidays are outside the text. The trigger of the 10-day final homologation (art. 14 n.º 2) is not stated; it is
  read as the final deliberation.
* DL 239/2007 art. 11: votes are `Bool` (no abstentions, n.º 1). "Vogais habilitados a votar" (n.º 2) at the final
  meeting are the vogais present at that meeting who attended all provas (n.º 7 a)). The president's vote is
  counted when he is of the branch (n.º 9 a)); otherwise he only breaks a tie (n.º 9 b)); in both cases a tie is
  decided by his vote (n.º 8). Art. 10 n.º 5 (retired catedráticos) is covered by treating them as top-rank members.
* Art. 13 n.º 5 b) "dispõe de tempo igual" is read as: the candidate may use up to the time used by the jury.
* DL 12/2011 art. 3 n.º 2 a): the 200 000 units are only indicative ("de modo indicativo"); significance is a judgment
  input and `aboveIndicativeVolume` is a helper. "10 dias" in art. 12 n.º 7 are calendar days.
* DL 68/2004 and DL 138/2009: entry into force is not in this batch; it is a parameter of arts. 19, 20 and 9.

## Findings
None.

## Notes (not findings)
* DL 68/2004 art. 15 n.º 4 gives 40 % of the coimas "para a câmara municipal" among the beneficiaries, but the
  municipality only instructs offence d) (n.º 3), whose revenue n.º 5 gives wholly to it: the 40 % municipal branch
  of n.º 4 never applies (`municipal_forty_percent_branch_dead`). Harmless (lex specialis).
* DL 68/2004 art. 15 n.ºs 1 to 3 assign every offence of art. 13 n.º 1 to exactly one authority
  (`authority_partition`).
* DL 68/2004 art. 13 n.º 5: for f) the collective minimum (3 490 €) equals the singular maximum
  (`f_collective_min_eq_singular_max`), and f) has the lowest singular minimum.
* DL 239/2007 art. 10 n.º 3: since a majority of vogais must be of the branch and a majority external, at least one
  vogal is both (`some_vogal_external_and_in_branch`). Art. 11 n.º 2 is checked again at each deliberation; the
  two-thirds quorum of n.º 7 b) does not imply it (`two_thirds_quorum_without_external_majority`).
* DL 239/2007: the critical path from the application to the final homologation is at most 165 working days plus the
  time between the provas and the final deliberation (`agregacao_timeline_bound`).
* DL 12/2011 art. 16 n.º 1 does not list art. 12 n.º 1 (assessment before placing on the market); the breach is
  reached through art. 4 n.º 1 (CE marking and declaration of conformity before placing, read in this session).
* DL 22/2019 art. 12: effects (2019-01-01) precede entry into force (2019-01-31) (`effects_precede_entry_into_force`).

## Left out
DL 68/2004 art. 13 n.º 1 (descriptions of the offences, kept as labels), art. 14 n.º 1 "gravidade" (input);
DL 1/2007 art. 1-A a), b), d) (qualitative definitions); DL 239/2007 art. 9 n.º 3, art. 11 n.ºs 3, 5, 10, 11,
art. 12 n.º 2 (contents of the appraisal, judgment inputs), art. 13 n.º 3; DL 138/2009 art. 7 n.ºs 1, 7;
DL 12/2011 art. 3 n.ºs 1, 3, art. 12 n.ºs 5, 6 (definitions); DL 22/2019 art. 6 n.ºs 2, 3, 5, 6, 8 to 11
(continuity of contracts, funding), art. 11 n.º 1. Triaged: DL 36-A/2011 art. 14, DL 22/2019 art. 8 (superseded).
-/

namespace Law.Acts.Varios.P1870

open Law

/-! ## Helpers -/

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- A working-day index (one unit per "dia útil"). -/
abbrev WorkDay := Nat

/-- Kind of offender for the two-tier coima frames. -/
inductive Offender where
  | natural | legal
  deriving DecidableEq, Repr

/-- Degree of fault. -/
inductive Fault where
  | intent | negligence
  deriving DecidableEq, Repr

/-! ## DL 68/2004 art. 13 -/

/-- The offences of art. 13 n.º 1 a) to f). -/
inductive Offence13 where
  | a  -- inaccurate information in the ficha técnica
  | b  -- false declaration by the technician responsible for the works
  | c  -- fichas not kept in an archive (art. 5 n.º 1)
  | d  -- copy not deposited (or late) with the câmara municipal (art. 5 n.º 2)
  | e  -- breach of art. 11
  | f  -- breach of art. 12 (advertising)
  deriving DecidableEq, Repr

/-- Source: DL 68/2004 [corpo] art. 13 n.ºs 2 to 5 (vigor 1900-01-01). Coima frame (min, max) in cents by offence and
kind of offender. -/
def frame13 : Offence13 → Offender → Cents × Cents
  | .a, .natural | .b, .natural | .c, .natural | .d, .natural | .e, .natural => (249000, 349000)
  | .a, .legal | .b, .legal | .e, .legal => (1247000, 4489000)
  | .c, .legal | .d, .legal => (748000, 2494000)
  | .f, .natural => (174000, 349000)
  | .f, .legal => (349000, 4489000)

/-- Source: DL 68/2004 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Negligence is always punishable. -/
def punishable13 (_ : Fault) : Bool := true

/-- Source: DL 68/2004 [corpo] art. 13 n.ºs 2 to 6 (vigor 1900-01-01). A coima lies within the frame. -/
def coimaValid13 (o : Offence13) (k : Offender) (x : Cents) : Bool :=
  punishable13 .negligence && decide ((frame13 o k).1 ≤ x) && decide (x ≤ (frame13 o k).2)

def allOffences13 : List Offence13 := [.a, .b, .c, .d, .e, .f]

/-- Every frame is well formed, and the collective frame never starts below the singular one. -/
theorem frames13_well_formed :
    allOffences13.all (fun o => decide ((frame13 o .natural).1 ≤ (frame13 o .natural).2) &&
      decide ((frame13 o .legal).1 ≤ (frame13 o .legal).2) &&
      decide ((frame13 o .natural).1 ≤ (frame13 o .legal).1)) = true := by decide

/-- For f) the collective minimum equals the singular maximum (3 490 €). -/
theorem f_collective_min_eq_singular_max : (frame13 .f .legal).1 = (frame13 .f .natural).2 := by decide

/-- f) has the lowest singular minimum of all offences. -/
theorem f_lowest_singular_min (o : Offence13) : (frame13 .f .natural).1 ≤ (frame13 o .natural).1 := by
  cases o <;> decide

/-! ## DL 68/2004 art. 14 -/

/-- Accessory sanctions of art. 14 n.º 1. -/
inductive Accessory14 where
  | seizure | temporaryClosure | activityBan
  deriving DecidableEq, Repr

/-- Source: DL 68/2004 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Maximum duration in years: two for b) and c),
none for seizure. -/
def maxYears14 : Accessory14 → Option Nat
  | .seizure => none
  | _ => some 2

/-- Source: DL 68/2004 [corpo] art. 14 n.ºs 1, 2 (vigor 1900-01-01). An accessory sanction may be applied when the
gravity of the offence justifies it; b) and c) may last at most until two years after the final conviction. -/
def accessory14Valid (s : Accessory14) (gravityJustifies : Bool) (finalDecision endDate : Date) : Bool :=
  gravityJustifies &&
  match maxYears14 s with
  | none => true
  | some k => decide (endDate ≤ addYears finalDecision k)

/-! ## DL 68/2004 art. 15 -/

/-- Authorities named in art. 15. -/
inductive Authority15 where
  | consumerInstitute | imoppi | municipality
  deriving DecidableEq, Repr

/-- Source: DL 68/2004 [corpo] art. 15 n.ºs 1 to 3 (vigor 1900-01-01). Who supervises and instructs: Instituto do
Consumidor for f), IMOPPI for a) to c) and e), the câmara municipal for d). -/
def instructs15 : Offence13 → Authority15
  | .f => .consumerInstitute
  | .d => .municipality
  | _ => .imoppi

/-- Who decides the coima: CACMEP (f), the IMOPPI president, the municipal president (d). -/
inductive Decider15 where
  | cacmep | imoppiPresident | mayor
  deriving DecidableEq, Repr

/-- Source: DL 68/2004 [corpo] art. 15 n.ºs 1 to 3 (vigor 1900-01-01). Who applies the coimas and other sanctions. -/
def decides15 : Offence13 → Decider15
  | .f => .cacmep
  | .d => .mayor
  | _ => .imoppiPresident

/-- Source: DL 68/2004 [corpo] art. 15 n.ºs 4, 5 (vigor 1900-01-01). Revenue share of the State and of the instructing
authority (milli-percent): 60/40, except d), whose revenue goes wholly to the municipality. -/
def revenueShares15 (o : Offence13) : Rate × Rate :=
  if o = .d then (0, 100000) else (60000, 40000)

/-- Each offence is instructed by exactly one authority, and every authority has at least one offence. -/
theorem authority_partition :
    allOffences13.filter (fun o => instructs15 o == .imoppi) = [.a, .b, .c, .e] ∧
    allOffences13.filter (fun o => instructs15 o == .municipality) = [.d] ∧
    allOffences13.filter (fun o => instructs15 o == .consumerInstitute) = [.f] := by decide

/-- The shares always add up to 100 %. -/
theorem revenue_shares_total (o : Offence13) : (revenueShares15 o).1 + (revenueShares15 o).2 = 100000 := by
  cases o <;> decide

/-- Note: the 40 % municipal branch of n.º 4 never applies, since the municipality only instructs d) (n.º 5). -/
theorem municipal_forty_percent_branch_dead (o : Offence13) (h : instructs15 o = .municipality) :
    (revenueShares15 o).2 = 100000 := by
  cases o <;> simp_all [instructs15] <;> decide

/-! ## DL 68/2004 arts. 19, 20 -/

/-- Source: DL 68/2004 [corpo] art. 19 (vigor 1900-01-01). The model of the ficha is approved by joint portaria within
90 days of the decree's entry into force (a parameter). -/
def portariaDeadline19 (decreeInForce : Date) : Date := decreeInForce.addDays 90

/-- Source: DL 68/2004 [corpo] art. 20 (vigor 1900-01-01). Professionals adapt their advertising and information within
90 days of the portaria's entry into force. -/
def adaptationDeadline20 (portariaInForce : Date) : Date := portariaInForce.addDays 90

/-- Source: DL 68/2004 [corpo] art. 20 (vigor 1900-01-01). Advertising/information complies with the new requirements
or is still within the adaptation period. -/
def compliant20 (portariaInForce today : Date) (meetsRequirements : Bool) : Bool :=
  meetsRequirements || decide (today ≤ adaptationDeadline20 portariaInForce)

/-! ## DL 1/2007 art. 1-A -/

/-- Source: DL 1/2007 [corpo] art. 1-A c) (vigor 2026-07-11). Royal jelly: secretion of the cephalic glands
(hypopharyngeal and mandibular) of worker bees of Apis mellifera aged between 3 and 10 days. -/
def isRoyalJelly (apisMellifera workerBee cephalicGlandSecretion : Bool) (beeAgeDays : Nat) : Bool :=
  apisMellifera && workerBee && cephalicGlandSecretion && decide (3 ≤ beeAgeDays) && decide (beeAgeDays ≤ 10)

/-! ## DL 1/2007 art. 11 -/

/-- Accessory sanctions of art. 11 n.º 1 a) to g). -/
inductive Accessory11 where
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 1/2007 [corpo] art. 11 n.ºs 1, 2 (vigor 1900-01-01). Applied together with a coima, according to gravity
and fault (judgment input); b) to g) last at most two years from the final conviction, a) has no cap. -/
def accessory11Valid (s : Accessory11) (coimaApplied gravityAndFaultJustify : Bool) (finalDecision endDate : Date) :
    Bool :=
  coimaApplied && gravityAndFaultJustify &&
  (s == .a || decide (endDate ≤ addYears finalDecision 2))

/-! ## DL 239/2007 art. 9, 12, 13, 14: working-day deadlines -/

/-- Source: DL 239/2007 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The rector appoints the jury within 45 working days of
receiving the application. -/
def juryAppointmentDeadline (applicationReceived : WorkDay) : WorkDay := applicationReceived + 45

/-- Source: DL 239/2007 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Written notice of the appointment within five working
days (also art. 12 n.º 6 and art. 14 n.º 3 for the homologation dispatches). -/
def notificationDeadline (dispatch : WorkDay) : WorkDay := dispatch + 5

/-- Source: DL 239/2007 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Preliminary appraisal within 60 working days of the
jury's appointment. -/
def preliminaryDeadline (appointment : WorkDay) : WorkDay := appointment + 60

/-- Source: DL 239/2007 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Homologation of the preliminary report by the rector
within 10 working days (also art. 14 n.º 2 for the final result, read from the final deliberation). -/
def homologationDeadline (report : WorkDay) : WorkDay := report + 10

/-- Source: DL 239/2007 [corpo] art. 13 n.º 1 (vigor 2023-08-01). The provas take place at most 40 working days after
the homologation of the admission. -/
def provasDeadline (admissionHomologated : WorkDay) : WorkDay := admissionHomologated + 40

/-- Source: DL 239/2007 [corpo] art. 12 n.ºs 1, 4, 5 (vigor 1900-01-01). Outcome of the eliminatory preliminary
appraisal: admission requires the art. 7 conditions and the fit and quality of the report and seminar theme
(judgment inputs) and a report signed by all members; a non-admission can only be homologated after the prior hearing. -/
def preliminaryOutcome (meetsAdmissionConditions reportAndThemeFit signedByAll : Bool) : Option Bool :=
  if signedByAll then some (meetsAdmissionConditions && reportAndThemeFit) else none

/-- Source: DL 239/2007 [corpo] art. 12 n.º 5 (vigor 1900-01-01). The rector may homologate the deliberation: a
non-admission requires the prior hearing of the candidate, whatever the nature of the institution. -/
def mayHomologatePreliminary (admitted priorHearingHeld : Bool) : Bool := admitted || priorHearingHeld

/-- Critical path: from the application to the final homologation, at most 165 working days plus the time between the
provas and the final deliberation. -/
theorem agregacao_timeline_bound (r n p h pv d f : Nat)
    (h1 : n ≤ juryAppointmentDeadline r) (h2 : p ≤ preliminaryDeadline n) (h3 : h ≤ homologationDeadline p)
    (h4 : pv ≤ provasDeadline h) (h5 : pv ≤ d) (h6 : f ≤ homologationDeadline d) :
    f ≤ r + 165 + (d - pv) := by
  simp only [juryAppointmentDeadline, preliminaryDeadline, homologationDeadline, provasDeadline] at *
  omega

/-! ## DL 239/2007 art. 10: jury composition -/

/-- A vogal of the agregação jury. -/
structure Vogal where
  /-- Belongs to the university teaching or research career. -/
  inCareer : Bool
  /-- Professor catedrático or investigador-coordenador (retired ones included, n.º 5). -/
  topRank : Bool
  /-- Of the branch or speciality of the provas. -/
  inBranch : Bool
  /-- Of a related branch or speciality. -/
  inRelatedBranch : Bool
  /-- External to the university where the provas were requested. -/
  external : Bool

/-- Source: DL 239/2007 [corpo] art. 10 n.ºs 2, 4, 5 (vigor 1900-01-01). Members of the careers must be catedráticos
or investigadores-coordenadores of the branch or a related one; other specialists of recognised merit may sit. -/
def vogalEligible (v : Vogal) : Bool :=
  !v.inCareer || (v.topRank && (v.inBranch || v.inRelatedBranch))

/-- Source: DL 239/2007 [corpo] art. 10 n.ºs 1, 3, 4 (vigor 1900-01-01). The president (rector or delegate catedrático
or investigador-coordenador) and five to nine vogais, the majority of them of the branch and the majority external. -/
def juryValid (presidentQualified : Bool) (vs : List Vogal) : Bool :=
  presidentQualified && decide (5 ≤ vs.length) && decide (vs.length ≤ 9) &&
  decide (vs.length < 2 * vs.countP (·.inBranch)) &&
  decide (vs.length < 2 * vs.countP (·.external)) &&
  vs.all vogalEligible

theorem countP_union_bound {α} (p q : α → Bool) :
    ∀ l : List α, l.countP p + l.countP q ≤ l.length + l.countP (fun x => p x && q x)
  | [] => by simp
  | x :: xs => by
    have ih := countP_union_bound p q xs
    simp only [List.countP_cons, List.length_cons]
    cases p x <;> cases q x <;> simp <;> omega

/-- In a valid jury at least one vogal is both external and of the branch. -/
theorem some_vogal_external_and_in_branch (pq : Bool) (vs : List Vogal) (h : juryValid pq vs = true) :
    0 < vs.countP (fun v => v.inBranch && v.external) := by
  simp only [juryValid, Bool.and_eq_true, decide_eq_true_eq] at h
  have := countP_union_bound (·.inBranch) (·.external) vs
  omega

/-! ## DL 239/2007 art. 11: functioning of the jury -/

/-- A vogal at the final deliberation. -/
structure VogalAtVote where
  external : Bool
  /-- Present, physically or by teleconference, at all the provas of art. 5. -/
  attendedAllProvas : Bool
  /-- Present (physically or by teleconference) at the deliberation meeting. -/
  presentAtMeeting : Bool
  /-- Nominal vote (no abstentions, n.º 1): `true` = Aprovado. -/
  approves : Bool

/-- Source: DL 239/2007 [corpo] art. 11 n.º 7 a) (vigor 2023-08-01). Only those present at all the provas vote. -/
def voters (vs : List VogalAtVote) : List VogalAtVote :=
  vs.filter (fun v => v.attendedAllProvas && v.presentAtMeeting)

/-- Source: DL 239/2007 [corpo] art. 11 n.ºs 2, 7 b) (vigor 2023-08-01). Quorum of the final meeting: at least two
thirds of the vogais present and entitled to vote, and a majority of the voters external. -/
def finalQuorum (vs : List VogalAtVote) : Bool :=
  decide (2 * vs.length ≤ 3 * (voters vs).length) &&
  decide ((voters vs).length < 2 * (voters vs).countP (·.external))

/-- Source: DL 239/2007 [corpo] art. 11 n.ºs 1, 2, 7 to 9 and art. 14 n.º 2 (vigor 2023-08-01). Final result
(`some true` = Aprovado): the president's vote counts when he is of the branch, otherwise only on a tie; a tie is
decided by his casting vote. `none` when the jury cannot deliberate. -/
def finalResult (vs : List VogalAtVote) (presidentInBranch presidentApproves : Bool) : Option Bool :=
  if finalQuorum vs then
    let vt := voters vs
    let pa := if presidentInBranch && presidentApproves then 1 else 0
    let pr := if presidentInBranch && !presidentApproves then 1 else 0
    let yes := vt.countP (·.approves) + pa
    let no := (vt.length - vt.countP (·.approves)) + pr
    some (if yes = no then presidentApproves else decide (no < yes))
  else none

/-- The two-thirds quorum of n.º 7 b) does not secure the external majority of n.º 2: six vogais, three external,
one external absent: five of six present, but only two of the five voters external. -/
theorem two_thirds_quorum_without_external_majority :
    let ext : VogalAtVote := ⟨true, true, true, true⟩
    let absent : VogalAtVote := ⟨true, true, false, true⟩
    let int : VogalAtVote := ⟨false, true, true, true⟩
    let vs := [ext, ext, absent, int, int, int]
    2 * vs.length ≤ 3 * (voters vs).length ∧ finalResult vs false true = none := by decide

/-- A president outside the branch decides an even split of the vogais. -/
theorem president_breaks_tie (vs : List VogalAtVote) (pApp : Bool) (hq : finalQuorum vs = true)
    (htie : 2 * (voters vs).countP (·.approves) = (voters vs).length) :
    finalResult vs false pApp = some pApp := by
  simp only [finalResult, hq, if_true, Bool.false_and]
  have : (voters vs).countP (·.approves) + 0 = (voters vs).length - (voters vs).countP (·.approves) + 0 := by omega
  simp [this]

/-- Source: DL 239/2007 [corpo] art. 11 n.º 4 (vigor 2023-08-01). The prior meetings may exceptionally be dispensed
on the president's initiative when, heard in writing, no vogal asks for a meeting and all favour admission. -/
def priorMeetingDispensable (presidentInitiative : Bool) (vogalAsksMeeting favoursAdmission : List Bool) : Bool :=
  presidentInitiative && !vogalAsksMeeting.any id && favoursAdmission.all id

/-- Source: DL 239/2007 [corpo] art. 11 n.º 6 (vigor 2023-08-01). At the public provas the president and the
candidate attend in person; any number of vogais may join by teleconference if authorised by the president and the
technical conditions are met. -/
def provasAttendanceValid (presidentInPerson candidateInPerson : Bool) (remoteVogais : Nat)
    (presidentAuthorisedRemote technicalConditions : Bool) : Bool :=
  presidentInPerson && candidateInPerson &&
  (remoteVogais == 0 || (presidentAuthorisedRemote && technicalConditions))

/-! ## DL 239/2007 art. 13: the provas -/

/-- Source: DL 239/2007 [corpo] art. 13 n.º 2 (vigor 2023-08-01). Two sessions of at most two hours each, separated by
at least two and at most twenty-four hours (minutes). -/
def sessionsValid (session1Min session2Min gapMin : Nat) : Bool :=
  decide (session1Min ≤ 120) && decide (session2Min ≤ 120) && decide (120 ≤ gapMin) && decide (gapMin ≤ 1440)

/-- Source: DL 239/2007 [corpo] art. 13 n.ºs 4, 5 (vigor 2023-08-01). Seminar or lesson of at most one hour, followed
by a discussion of at most one hour, in which the candidate may use as much time as the jury members. -/
def seminarValid (seminarMin juryDiscussionMin candidateDiscussionMin : Nat) : Bool :=
  decide (seminarMin ≤ 60) && decide (juryDiscussionMin + candidateDiscussionMin ≤ 60) &&
  decide (candidateDiscussionMin ≤ juryDiscussionMin)

/-- If the candidate uses the whole of his equal time, the jury members have at most 30 minutes in the seminar
discussion. -/
theorem jury_half_hour_when_equal (s j : Nat) (h : seminarValid s j j = true) : j ≤ 30 := by
  simp only [seminarValid, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- The public provas span at most 28 hours from the start of the first session to the end of the second. -/
theorem provas_span_bound (a b g : Nat) (h : sessionsValid a b g = true) : a + g + b ≤ 1680 := by
  simp only [sessionsValid, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## DL 239/2007 art. 22 -/

/-- Source: DL 239/2007 [corpo] art. 22 (vigor 1900-01-01). In force 30 days after publication (2007-06-19). -/
def entryIntoForce239 : Date := Date.addDays ⟨2007, 6, 19⟩ 30

example : entryIntoForce239 = ⟨2007, 7, 19⟩ := by decide

/-! ## DL 138/2009 arts. 7, 9 -/

/-- Source: DL 138/2009 [corpo] art. 7 n.ºs 2, 3 (vigor 2021-06-08). The steering committee of the Fundo de
Salvaguarda has three unpaid members appointed by the culture minister on DGPC proposal, chaired by the DGPC
director-general. -/
def committeeValid (members : Nat) (appointedByMinisterOnDgpcProposal chairIsDgpcDirector remunerated : Bool) : Bool :=
  members == 3 && appointedByMinisterOnDgpcProposal && chairIsDgpcDirector && !remunerated

/-- Source: DL 138/2009 [corpo] art. 7 n.º 4 (vigor 2021-06-08). The mandate lasts three years. -/
def mandateEnd (start : Date) : Date := addYears start 3

/-- Source: DL 138/2009 [corpo] art. 9 (vigor 1900-01-01). The joint portaria is due within 60 days of the decree's
entry into force (a parameter). -/
def regulationDeadline138 (decreeInForce : Date) : Date := decreeInForce.addDays 60

/-! ## DL 12/2011 art. 3 -/

/-- Source: DL 12/2011 [decreto] art. 3 n.º 2 a) (vigor 1900-01-01). Indicative threshold: above 200 000 units a year. -/
def aboveIndicativeVolume (unitsPerYear : Nat) : Bool := decide (200000 < unitsPerYear)

/-- Source: DL 12/2011 [decreto] art. 3 n.º 2 (vigor 1900-01-01). A product may be subject to an implementing measure
when it has a significant sales volume (indicatively the threshold above), a significant environmental impact and a
significant improvement potential without excessive cost (judgment inputs). -/
def implementingMeasureEligible (significantVolume significantImpact improvementPotential : Bool) : Bool :=
  significantVolume && significantImpact && improvementPotential

/-! ## DL 12/2011 art. 12 -/

/-- Source: DL 12/2011 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A product covered by an implementing measure may be
placed on the market or put into service only after its conformity assessment. -/
def mayPlaceOnMarket (coveredByMeasure conformityAssessed : Bool) : Bool := !coveredByMeasure || conformityAssessed

/-- Assessment procedures among which the manufacturer chooses (n.º 2). -/
inductive Procedure12 where
  | internalDesignControl  -- annex IV
  | managementSystem       -- annex V
  deriving DecidableEq, Repr

/-- Source: DL 12/2011 [decreto] art. 12 n.ºs 3, 4 (vigor 1900-01-01). The management system is presumed to meet
annex V when the designer is EMAS-registered with design in the scope of the registration, or has a management
system including design applied under published harmonised standards. -/
def presumedAnnexV (emasRegistered designInEmasScope harmonisedSystem systemIncludesDesign : Bool) : Bool :=
  (emasRegistered && designInEmasScope) || (harmonisedSystem && systemIncludesDesign)

/-- Source: DL 12/2011 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Documentation and declarations are kept for ten
years after the manufacture of the last product. -/
def retentionEnd (lastManufacture : Date) : Date := addYears lastManufacture 10

/-- Source: DL 12/2011 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Documents are delivered within 10 days of receiving
the authority's request. -/
def deliveryDeadline (requestReceived : Date) : Date := requestReceived.addDays 10

/-- Source: DL 12/2011 [decreto] art. 12 n.ºs 7, 8 (vigor 1900-01-01). The manufacturer meets its documentation duties:
documents kept while the retention period runs, delivered on time, and drafted in Portuguese (other EU official
languages only in addition). -/
def documentationCompliant (lastManufacture today requestReceived delivered : Date) (requested kept inPortuguese : Bool) :
    Bool :=
  (decide (retentionEnd lastManufacture < today) || kept) &&
  (!requested || decide (delivered ≤ deliveryDeadline requestReceived)) &&
  inPortuguese

/-! ## DL 12/2011 art. 16 -/

/-- Source: DL 12/2011 [decreto] art. 16 n.º 1 (vigor 2021-07-28). Provisions (article, number; `none` = whole article)
whose breach is a serious economic offence under the RJCE. -/
def offenceProvisions16 : List (Nat × Option Nat) :=
  [(4, some 1), (4, some 3), (5, some 1), (6, none), (9, some 1), (12, some 7), (12, some 8)]

/-- Source: DL 12/2011 [decreto] art. 16 n.ºs 1, 2 (vigor 2021-07-28). The breach of art. `a` n.º `n` is a serious
economic offence (attempt and negligence punishable under the RJCE). -/
def seriousEconomicOffence (a : Nat) (n : Option Nat) : Bool :=
  offenceProvisions16.contains (a, n) || (a == 6)

/-- Source: DL 12/2011 [decreto] art. 16 n.ºs 3, 4 (vigor 2021-07-28). Seizure of the products may accompany the coima
when their normal use is dangerous enough to justify it; applied by the ASAE inspector-general. -/
def seizureAllowed (coimaApplied normalUseDangerous : Bool) : Bool := coimaApplied && normalUseDangerous

/-- The retention and delivery duties of art. 12 n.º 7 and the language duty of n.º 8 are sanctioned; the prior
assessment duty of art. 12 n.º 1 is not listed (it is reached through art. 4 n.º 1). -/
theorem art12_sanctions :
    seriousEconomicOffence 12 (some 7) = true ∧ seriousEconomicOffence 12 (some 8) = true ∧
    seriousEconomicOffence 12 (some 1) = false ∧ seriousEconomicOffence 4 (some 1) = true := by decide

/-! ## DL 22/2019 art. 6 -/

/-- Source: DL 22/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A worker transits to the municipality's staff map
when the transferred competence is that of art. 2 n.º 1 a) or b), the câmara gave a prior favourable opinion, the
worker has a public employment bond in the DGPC or the regional culture directorates (Norte, Centro, Alentejo,
Algarve) and works in the transferred monument or museum. -/
def workerTransits (competenceAorB favourableOpinion publicBondInOrigin worksAtTransferredSite : Bool) : Bool :=
  competenceAorB && favourableOpinion && publicBondInOrigin && worksAtTransferredSite

/-- Source: DL 22/2019 [decreto] art. 6 n.º 4 (vigor 1900-01-01). The transition takes effect on publication of the
homologated nominal list in the 2nd series of the Diário da República. -/
def transitionEffective (listPublished : Option Date) (today : Date) : Bool :=
  match listPublished with
  | some p => decide (p ≤ today)
  | none => false

/-- Source: DL 22/2019 [decreto] art. 6 n.º 7 (vigor 1900-01-01). Individual files are delivered within 90 days of the
publication of the list. -/
def filesDeliveryDeadline (listPublished : Date) : Date := listPublished.addDays 90

/-! ## DL 22/2019 art. 11 -/

/-- Source: DL 22/2019 [decreto] art. 11 n.ºs 2 to 4 (vigor 1900-01-01). A delegation contract under DL 30/2015 stays in
force (possibly extended) until the municipality assumes the competences, and lapses on that date. -/
def delegationContractInForce (assumption : Option Date) (today : Date) : Bool :=
  match assumption with
  | some a => decide (today < a)
  | none => true

/-- Source: DL 22/2019 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Electronic platforms adapted by the end of 2020. -/
def platformsDeadline : Date := ⟨2020, 12, 31⟩

/-! ## DL 22/2019 art. 12 -/

/-- Source: DL 22/2019 [decreto] art. 12 n.º 1 (vigor 1900-01-01). In force the day after publication (2019-01-30). -/
def entryIntoForce22 : Date := Date.addDays ⟨2019, 1, 30⟩ 1

/-- Source: DL 22/2019 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Effects from 2019-01-01. -/
def effectsFrom22 : Date := ⟨2019, 1, 1⟩

/-- Source: DL 22/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). For 2019, municipalities not wishing to exercise the
competences communicate it to the DGAL, after a deliberation of their deliberative organs, within 60 calendar days
after entry into force. -/
def optOutDeadline2019 : Date := entryIntoForce22.addDays 60

/-- Source: DL 22/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Valid opt-out for 2019. -/
def optOutValid2019 (deliberationTaken : Bool) (communicated : Date) : Bool :=
  deliberationTaken && decide (communicated ≤ optOutDeadline2019)

theorem effects_precede_entry_into_force :
    entryIntoForce22 = ⟨2019, 1, 31⟩ ∧ effectsFrom22 < entryIntoForce22 ∧ optOutDeadline2019 = ⟨2019, 4, 1⟩ := by
  decide +kernel

end Law.Acts.Varios.P1870
