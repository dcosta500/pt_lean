import Law.Common
import Law.Prazos.Counting

/-!
# DL 51/2011 (Regulamento Geral dos Estabelecimentos Prisionais, RGEP): arts. 182 to 261 (batch 014)

## Articles formalized
182 (open-regime decision: conditions, disclosure, communications, homologation), 183 (assignment of
open-regime prisoners; 15 days in the admission sector), 194 (placement in regime de segurança:
competence, 24 h communication, notification), 213 (physical and table-game activities in regime de
segurança), 220 (24 h communication of security-regime decisions), 223 (food for remand prisoners),
232 (diplomatic and consular visits), 236 (notice to SEF for foreigners with expulsion), 241 (pregnant
and post-partum prisoners and disciplinary measures f) and g)), 251 (child accompanying an outside
diligence), 253 (restrictions on internees), 254 (therapeutic and rehabilitation plan), 254-A
(open-regime requirements waived for inimputáveis), 261 (timetables).

## Modelling choices and readings
* Periods: art. 257 says «Os prazos previstos no presente Regulamento Geral contam-se de acordo com
  as normas previstas no Código do Procedimento Administrativo quando se trate de prazos relativos a
  procedimentos da administração penitenciária, contando-se em dias corridos nos demais casos».
  Under the CPA (art. 72 of the Code of 1991, now art. 87 of that of 2015) the day of the event is
  not counted, the period is suspended on Saturdays, Sundays and holidays, and an end on a day when
  the service is closed passes to the next working day.
* Read as periods of a procedure: the 60 days of art. 254 n.º 1 (a plan approved after a hearing)
  and the 30 of art. 261 n.º 2 (a despacho submitted to homologation). They are counted with
  `Law.Prazos.cpaEnd`; `C : Cal` is any calendar.
* The 24 hours of arts. 182 n.º 5, 194 n.º 2 and 220 also belong to a procedure. They are a ceiling
  on a communication due «imediatamente» or «de imediato», and the input is a number of hours. Art.
  87 e) of the CPA of 2015 takes a period of 24 hours as one day, and c) suspends it on weekends and
  holidays; the Code of 1991 only had the latter rule. The inputs are the hours that count.
* Read as «demais casos», in consecutive time: the 24 hours of notice of art. 232, whose visits «não
  dependem de autorização», and the lengths of time of arts. 183, 236, 241, 251 and 253.
* The two months of art. 236 n.º 1 are the notice given to the SEF of a foreseeable date. The
  expulsion was imposed by the court, and the prison service takes no decision on it: there is no
  procedure of its own, and the notice is counted back from the release, with no end to transfer.
* Units: hours for communication deadlines and diligences, minutes for activities, days for the
  admission stay and plan deadline, months (as indices) for notice and restriction periods, grams for food.
* Facts left to judgment ("razões de ordem e segurança", "razões de saúde, higiene e segurança", "reúna as
  condições necessárias", conformity with the CEPMPL presuppositions) are `Bool` inputs.
* Art. 236: "com uma antecedência de dois meses" is read as "at least two months before" the expected
  release (`sefNoticeOK`).
* Art. 253 n.º 4: "podendo ser prorrogado, após reapreciação, por igual prazo" admits a single-extension
  reading (at most 4 months in all) and a repeated-extension reading (no overall cap);
  `restriction_readings_differ` shows they part at a total of 6 months. Not a finding: either reading
  keeps every term within 2 months and under medical guidance.
* Art. 254 n.º 1: "completado no prazo de 60 dias" names no starting event; the start day is a
  parameter. Whatever it is, the plan is for somebody already interned, so it is not completed
  before that day.
* Art. 254-A: the requirements of CEPMPL art. 14 n.ºs 2–4 are restated locally (Lei 115/2009 art. 14,
  read from the DB). N.º 2 (≤ 1 year: mandatory placement) and n.º 3 (> 1 year: one sixth served) are
  combined as the sentence/time condition for interior placement.
* Art. 261 n.º 2: the 30 days run from the Regulation's entry into force (a parameter); the rule is spent
  in practice, but the duty of homologation (n.º 3) and the DG approval of n.º 1 remain. Two
  readings of «No prazo de 30 dias após a entrada em vigor»: the despacho is issued after the entry
  into force, because the duty only exists from then on (`timetablesOK`); or the period only sets
  the end, and a despacho issued before also complies.

## Findings
None.

## Observations (not findings)
* `admission_stay_exactly_15`: for prisoners under CEPMPL art. 14 n.º 2, art. 183 n.º 3 ("após a
  permanência no sector de admissão pelo período de 15 dias") together with art. 18 n.º 1 ("período não
  superior a 15 dias") leaves exactly one admissible stay before open-regime placement: 15 days.
* `exterior_needs_homologation`, `interior_effective_without_homologation`: art. 182 n.º 6.
* `seg_comm_194_eq_220`: arts. 194 n.º 2 and 220 set the same 24 h ceiling for the placement
  decision (one citing CEPMPL art. 198, the other art. 15 n.º 6): a redundancy.
* Art. 223 repeats art. 48 n.ºs 2 and 7 (1 kg per delivery, no drinks) for remand prisoners
  (`food_223_within_48`).
* `g_barred_post_partum`: within six months after birth measure g) is barred outright (art. 241 n.º 2),
  so for those cases the doctor hearing of n.º 1 matters only for measure f). Art. 241 n.º 2 cites
  "alínea g) do artigo 105.º" without "n.º 1": a drafting slip that changes nothing.
* `inimputavel_interior_superset`, `inimputavel_exterior_no_quarter`: art. 254-A only widens eligibility.

## Left out
Art. 183 n.º 2 (separate buildings) is kept as a Bool requirement; the content of the open-regime conditions
(art. 182 n.º 2) and of the timetables (art. 261) is not modelled beyond their presence.
-/

namespace Law.Acts.DL_51_2011.P014

open Law.Prazos (Cal cpaEnd)

/-! ## Art. 182 — open-regime decision -/

/-- Source: DL 51/2011 [anexo] art. 182 n.º 2 (vigor 1900-01-01). The three compulsory conditions
(activity, schedule and attendance rules, injunctions and prohibitions) are all present. -/
structure OpenConditions where
  activity : Bool
  scheduleAndAttendance : Bool
  injunctions : Bool
deriving Repr, DecidableEq

def OpenConditions.complete (c : OpenConditions) : Bool :=
  c.activity && c.scheduleAndAttendance && c.injunctions

inductive OpenKind | interior | exterior
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 182 n.º 5 (vigor 1900-01-01). Exterior decision communicated to
the TEP "imediatamente, sem exceder 24 horas". -/
def openTepCommMaxH : Nat := 24

structure OpenDecision where
  kind : OpenKind
  conds : OpenConditions
  /-- n.º 3: conditions made known before the prisoner's consent -/
  disclosedBeforeConsent : Bool
  consent : Bool
  /-- n.º 4: interior decision sent to the director-geral with the elements of art. 180 n.º 2 -/
  sentToDGWithElements : Bool
  /-- n.º 5: hours between the exterior decision and its communication to the TEP -/
  tepCommHours : Nat
  /-- n.º 6: homologation by the TEP -/
  homologated : Bool
deriving Repr

/-- Source: DL 51/2011 [anexo] art. 182 n.ºs 1–5 (vigor 1900-01-01). A regular open-regime decision:
complete conditions, disclosed before consent, and the communication proper to its kind. -/
def openDecisionRegular (d : OpenDecision) : Prop :=
  d.conds.complete = true ∧ d.disclosedBeforeConsent = true ∧ d.consent = true ∧
  match d.kind with
  | .interior => d.sentToDGWithElements = true
  | .exterior => d.tepCommHours ≤ openTepCommMaxH

/-- Source: DL 51/2011 [anexo] art. 182 n.º 6 (vigor 1900-01-01). The decision produces effects; an
exterior placement only after TEP homologation. -/
def openDecisionEffective (d : OpenDecision) : Prop :=
  openDecisionRegular d ∧ (d.kind = .exterior → d.homologated = true)

theorem exterior_needs_homologation (d : OpenDecision) (hk : d.kind = .exterior)
    (hh : d.homologated = false) : ¬ openDecisionEffective d := by
  intro ⟨_, h⟩; simp [h hk] at hh

theorem interior_effective_without_homologation (d : OpenDecision) (hk : d.kind = .interior)
    (hr : openDecisionRegular d) : openDecisionEffective d :=
  ⟨hr, fun h => by rw [hk] at h; cases h⟩

/-! ## Art. 183 — assignment -/

inductive SecurityLevel | especial | alta | media
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 183 n.º 3 (vigor 1900-01-01). "pelo período de 15 dias". -/
def openAdmissionStayDays : Nat := 15

/-- Source: DL 51/2011 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Stay in the admission sector
"por período não superior a 15 dias". -/
def admissionSectorMaxDays : Nat := 15

/-- Source: DL 51/2011 [anexo] art. 183 n.ºs 1–3 (vigor 1900-01-01). Open-regime assignment: medium
security, separate quarters where levels are mixed, and, for CEPMPL art. 14 n.º 2 prisoners, placement
only after the 15-day admission stay and the completed art. 19 assessment. -/
def openAssignmentOK (lvl : SecurityLevel) (mixedLevels separated : Bool) (code14n2 : Bool)
    (daysInAdmission : Nat) (assessmentDone : Bool) : Prop :=
  lvl = .media ∧ (mixedLevels = true → separated = true) ∧
  (code14n2 = true → openAdmissionStayDays ≤ daysInAdmission ∧ assessmentDone = true)

inductive Regime | comum | aberto | seguranca
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 183 n.º 4 (vigor 1900-01-01). During the 15 days the rules of the
regime comum apply. -/
def regimeDuringAdmission (code14n2 : Bool) (day : Nat) : Option Regime :=
  if code14n2 = true ∧ day < openAdmissionStayDays then some .comum else none

theorem admission_stay_exactly_15 (lvl : SecurityLevel) (m s : Bool) (d : Nat) (a : Bool)
    (h : openAssignmentOK lvl m s true d a) (h18 : d ≤ admissionSectorMaxDays) : d = 15 := by
  have := (h.2.2 rfl).1
  unfold openAdmissionStayDays at this; unfold admissionSectorMaxDays at h18; omega

/-! ## Arts. 194 and 220 — regime de segurança -/

inductive Proposer | centralServices | prisonDirector | other
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 194 n.º 2 (vigor 1900-01-01) and art. 220 (vigor 1900-01-01).
Communication to the MP at the TEP "sem exceder 24 horas" / "em prazo não superior a 24 horas". -/
def segCommMaxH : Nat := 24

/-- Source: DL 51/2011 [anexo] art. 194 n.ºs 1–2 (vigor 1900-01-01). Placement in regime de segurança:
decided by the director-geral on proposal of the central services or the prison director, presuppositions
of CEPMPL art. 15 n.ºs 1–2 met (judgment input), reasoned, and communicated to the MP within 24 h. -/
def segPlacementOK (proposer : Proposer) (byDG presuppositions reasoned : Bool) (commH : Nat) : Prop :=
  byDG = true ∧ (proposer = .centralServices ∨ proposer = .prisonDirector) ∧
  presuppositions = true ∧ reasoned = true ∧ commH ≤ segCommMaxH

/-- Source: DL 51/2011 [anexo] art. 194 n.º 3 (vigor 1900-01-01). The prisoner is always notified of the
placement; the grounds are disclosed unless order and security prevent it. -/
def groundsDisclosed (securityPrevents : Bool) : Bool := !securityPrevents

inductive Notifier | originPrison | destinationPrison
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 194 n.º 4 (vigor 1900-01-01). Notification by the prison of origin,
unless security reasons stated in the transfer order advise against it; then by the destination prison
after the transfer. -/
def notifier (reasonsInTransferOrder : Bool) : Notifier :=
  if reasonsInTransferOrder then .destinationPrison else .originPrison

inductive SegDecision | placement | maintenance | cessation
deriving Repr, DecidableEq

/-- Source: DL 51/2011 [anexo] art. 220 (vigor 1900-01-01). Every placement, maintenance and cessation
decision reaches the MP at the TEP within 24 h. -/
def segDecisionCommOK (_k : SegDecision) (commH : Nat) : Prop := commH ≤ segCommMaxH

theorem seg_comm_194_eq_220 (p : Proposer) (b q r : Bool) (h : Nat)
    (hp : segPlacementOK p b q r h) : segDecisionCommOK .placement h := hp.2.2.2.2

/-! ## Art. 213 — activities in regime de segurança -/

/-- Source: DL 51/2011 [anexo] art. 213 n.º 1 (vigor 1900-01-01). "uma hora diária de actividade física". -/
def segGymMinPerDay : Nat := 60
/-- Source: DL 51/2011 [anexo] art. 213 n.º 1 (vigor 1900-01-01). Table games "com a participação máxima
de quatro reclusos em simultâneo". -/
def segTableGameMax : Nat := 4

/-- Source: DL 51/2011 [anexo] art. 213 n.ºs 1, 3 (vigor 1900-01-01). Activity permitted: order and
security not at stake; gym time within one hour; table games of at most four; collective activities only
if space allows, authorized by the director, within the cap he sets case by case. -/
def segActivityOK (orderOK : Bool) (gymMin tablePlayers : Nat)
    (collective spaceAllows directorAuth : Bool) (cap participants : Nat) : Prop :=
  orderOK = true ∧ gymMin ≤ segGymMinPerDay ∧ tablePlayers ≤ segTableGameMax ∧
  (collective = true → spaceAllows = true ∧ directorAuth = true ∧ participants ≤ cap)

/-! ## Art. 223 — food for remand prisoners -/

/-- Source: DL 51/2011 [anexo] art. 223 n.º 2 (vigor 1900-01-01). "até ao peso máximo total de 1 kg por
cada entrega". -/
def remandFoodMaxG : Nat := 1000

/-- Source: DL 51/2011 [anexo] art. 223 n.ºs 1–2 (vigor 1900-01-01). A delivery is admitted: no meal cooked
outside, no drink, health/hygiene/security not against it, total ≤ 1 kg. -/
def remandDeliveryOK (cookedMeal drink reasonsAgainst : Bool) (grams : Nat) : Prop :=
  cookedMeal = false ∧ drink = false ∧ reasonsAgainst = false ∧ grams ≤ remandFoodMaxG

/-- Source: DL 51/2011 [anexo] art. 48 n.ºs 2, 7 (vigor 1900-01-01). General rule: packed food up to
1 kg per delivery (once a week), no drinks. -/
def art48DeliveryOK (drink : Bool) (grams : Nat) : Prop := drink = false ∧ grams ≤ 1000

theorem food_223_within_48 (c d r : Bool) (g : Nat) (h : remandDeliveryOK c d r g) :
    art48DeliveryOK d g := ⟨h.2.1, h.2.2.2⟩

/-! ## Art. 232 — diplomatic and consular visits -/

/-- Source: DL 51/2011 [anexo] art. 232 n.º 2 (vigor 1900-01-01). "Com a antecedência de 24 horas". -/
def diplomaticNoticeH : Nat := 24

/-- Source: DL 51/2011 [anexo] art. 232 n.ºs 1–2 (vigor 1900-01-01). No authorization needed; the visit
takes place on a working day within the hours set by the director (normal office hours), notified to the
director at least 24 h ahead, with the prisoner's consent. -/
def diplomaticVisitOK (workingDay withinSetHours consent : Bool) (noticeH : Nat) : Prop :=
  workingDay = true ∧ withinSetHours = true ∧ diplomaticNoticeH ≤ noticeH ∧ consent = true

/-! ## Art. 236 — foreigner with accessory expulsion -/

/-- Source: DL 51/2011 [anexo] art. 236 n.º 1 (vigor 1900-01-01). "com uma antecedência de dois meses". -/
def sefNoticeMonths : Nat := 2

/-- Source: DL 51/2011 [anexo] art. 236 n.ºs 1–2 (vigor 1900-01-01). When expulsion was imposed, the
director tells SEF the expected end date at least two months ahead (month indices), with the validity of
the identity documents. -/
def sefNoticeOK (expulsion : Bool) (noticeMonth releaseMonth : Nat) (docValidityIncluded : Bool) : Prop :=
  expulsion = true → noticeMonth + sefNoticeMonths ≤ releaseMonth ∧ docValidityIncluded = true

/-! ## Art. 241 — women prisoners and disciplinary measures -/

/-- Measures of CEPMPL art. 105 n.º 1 a)–g). -/
inductive DiscMeasure | a | b | c | d | e | f | g
deriving Repr, DecidableEq

structure Reclusa where
  pregnant : Bool
  puerperium : Bool
  afterInterruption : Bool
  /-- months since giving birth, if she has given birth -/
  monthsSinceBirth : Option Nat
deriving Repr

/-- Source: DL 51/2011 [anexo] art. 241 n.º 1 (vigor 1900-01-01). The prison doctor must be heard before
measure f) or g) for a pregnant, puerperal or post-interruption prisoner. -/
def doctorHearingRequired (r : Reclusa) (m : DiscMeasure) : Bool :=
  (m == .f || m == .g) && (r.pregnant || r.puerperium || r.afterInterruption)

/-- Source: DL 51/2011 [anexo] art. 241 n.º 2 (vigor 1900-01-01). Measure g) (disciplinary cell) is not
applicable in the six months after birth. -/
def measureApplicable (r : Reclusa) (m : DiscMeasure) : Bool :=
  match m, r.monthsSinceBirth with
  | .g, some k => decide (6 ≤ k)
  | _, _ => true

theorem g_barred_post_partum (r : Reclusa) (k : Nat) (hb : r.monthsSinceBirth = some k) (hk : k < 6) :
    measureApplicable r .g = false := by
  simp [measureApplicable, hb]; omega

/-! ## Art. 251 — child accompanying an outside diligence -/

/-- Source: DL 51/2011 [anexo] art. 251 (vigor 1900-01-01). The minor child may accompany the parent when
the diligence lasts more than a day, involves an overnight stay in another prison, and that prison has the
necessary conditions. -/
def childMayAccompany (minorChild : Bool) (diligenceHours : Nat) (overnightOtherPrison conditions : Bool) :
    Prop :=
  minorChild = true ∧ 24 < diligenceHours ∧ overnightOtherPrison = true ∧ conditions = true

/-! ## Art. 253 — restrictions on internees -/

/-- Source: DL 51/2011 [anexo] art. 253 n.º 4 (vigor 1900-01-01). Each term "pelo máximo de dois meses". -/
def restrictionMaxMonths : Nat := 2

/-- Source: DL 51/2011 [anexo] art. 253 n.ºs 2–4 (vigor 1900-01-01). A restriction is lawfully imposed:
prior written medical opinion, unless urgency with the doctor unreachable by any means; individualized and
necessary/adequate/proportionate (judgment input); written, reasoned, with a term of at most two months. -/
def restrictionOK (priorOpinion urgency doctorUnreachable proportionate writtenReasoned : Bool)
    (termMonths : Nat) : Prop :=
  (priorOpinion = true ∨ (urgency = true ∧ doctorUnreachable = true)) ∧ proportionate = true ∧
  writtenReasoned = true ∧ termMonths ≤ restrictionMaxMonths

/-- Source: DL 51/2011 [anexo] art. 253 n.º 4 (vigor 1900-01-01). Total duration of a chain of terms
under the two readings of "prorrogado ... por igual prazo": single extension, or repeated extensions. -/
def restrictionChainOK (singleExtension : Bool) (terms : List Nat) : Prop :=
  terms ≠ [] ∧ (∀ t ∈ terms, t ≤ restrictionMaxMonths) ∧ (singleExtension = true → terms.length ≤ 2)

theorem restriction_single_cap (terms : List Nat) (h : restrictionChainOK true terms) :
    terms.sum ≤ 2 * restrictionMaxMonths := by
  obtain ⟨_, hle, hl⟩ := h
  have hl := hl rfl
  match terms, hl with
  | [], _ => simp
  | [x], _ => simp at hle ⊢; unfold restrictionMaxMonths at *; omega
  | [x, y], _ => simp at hle ⊢; unfold restrictionMaxMonths at *; omega

theorem restriction_readings_differ :
    restrictionChainOK false [2, 2, 2] ∧ ¬ restrictionChainOK true [2, 2, 2] := by
  refine ⟨⟨by simp, by decide, by simp⟩, fun h => ?_⟩
  have := h.2.2 rfl; simp at this

/-! ## Art. 254 — therapeutic and rehabilitation plan -/

/-- Source: DL 51/2011 [anexo] art. 254 n.º 1 (vigor 2019-11-20). "completado no prazo de 60 dias". -/
def planDeadlineDays : Nat := 60

/-- Source: DL 51/2011 [anexo] art. 254 n.ºs 1–2 (vigor 2019-11-20), with art. 257. The plan is
completed within 60 days of the (unstated) start day, counted under the CPA, approved by the
director after hearing the technical council, then sent to the TEP. The start day is the first on
which the plan can be completed. -/
def planOK (C : Cal) (startDay completedDay : Nat)
    (councilHeard directorApproved sentToTep : Bool) : Prop :=
  startDay ≤ completedDay ∧ completedDay ≤ cpaEnd C false startDay planDeadlineDays ∧
  councilHeard = true ∧ directorApproved = true ∧ sentToTep = true

/-- Source: DL 51/2011 [anexo] art. 254 n.º 3 (vigor 2019-11-20). A copy is handed to the internee only
after TEP homologation (and where possible). -/
def copyToInternee (homologated possible : Bool) : Bool := homologated && possible

/-! ## Art. 254-A — open regime for inimputáveis -/

structure OpenEligibility where
  /-- CEPMPL art. 14 n.º 1 a)–b) (judgment) and consent -/
  baseConditions : Bool
  sentenceMonths : Nat
  servedMonths : Nat
  successfulJurisdictionalLeave : Bool
  noPendingPreventive : Bool
  /-- inimputável serving a security measure of internment -/
  inimputavel : Bool
deriving Repr

/-- Source: Lei 115/2009 [anexo] art. 14 n.ºs 2–3 (vigor 2010-10-03). Sentence/time condition for open
regime interior: sentence ≤ 1 year, or one sixth served. -/
def interiorTimeCondition (x : OpenEligibility) : Prop :=
  x.sentenceMonths ≤ 12 ∨ x.sentenceMonths ≤ 6 * x.servedMonths

/-- Source: Lei 115/2009 [anexo] art. 14 n.º 4 (vigor 2010-10-03). One quarter served. -/
def exteriorQuarter (x : OpenEligibility) : Prop := x.sentenceMonths ≤ 4 * x.servedMonths

/-- Source: DL 51/2011 [anexo] art. 254-A (vigor 2019-11-20). Interior eligibility: the requirements of
CEPMPL art. 14 n.ºs 2–3 do not apply to inimputáveis. -/
def interiorEligible (x : OpenEligibility) : Prop :=
  x.baseConditions = true ∧ (x.inimputavel = true ∨ interiorTimeCondition x)

/-- Source: DL 51/2011 [anexo] art. 254-A (vigor 2019-11-20). Exterior eligibility: the quarter of
CEPMPL art. 14 n.º 4 does not apply to inimputáveis; the leave and no-pending-case requirements stay. -/
def exteriorEligible (x : OpenEligibility) : Prop :=
  x.baseConditions = true ∧ (x.inimputavel = true ∨ exteriorQuarter x) ∧
  x.successfulJurisdictionalLeave = true ∧ x.noPendingPreventive = true

theorem inimputavel_interior_superset (x : OpenEligibility) (h : interiorEligible { x with inimputavel := false }) :
    interiorEligible { x with inimputavel := true } := ⟨h.1, Or.inl rfl⟩

theorem inimputavel_exterior_no_quarter (x : OpenEligibility) (hb : x.baseConditions = true)
    (hl : x.successfulJurisdictionalLeave = true) (hp : x.noPendingPreventive = true) :
    exteriorEligible { x with inimputavel := true, servedMonths := 0 } :=
  ⟨hb, Or.inl rfl, hl, hp⟩

/-- For imputáveis, the exterior quarter implies the interior time condition. -/
theorem quarter_implies_interior_time (x : OpenEligibility) (h : exteriorQuarter x) :
    interiorTimeCondition x := by
  unfold exteriorQuarter at h; unfold interiorTimeCondition; omega

/-! ## Art. 261 — timetables -/

/-- Source: DL 51/2011 [anexo] art. 261 n.º 2 (vigor 1900-01-01). "No prazo de 30 dias após a entrada
em vigor". -/
def timetableDespachoDays : Nat := 30

/-- Source: DL 51/2011 [anexo] art. 261 n.ºs 1–3, with art. 257 (vigor 1900-01-01). Accommodation
opening hours and silence period approved by the director-geral on the directors' proposal; the
director's despacho on meals, open air, visits, telephones and activities issued in the 30 days
after the entry into force, under the CPA, and homologated by the director-geral.

Other reading of «No prazo de 30 dias após a entrada em vigor»: a despacho from before the entry
into force also complies (see the header). -/
def timetablesOK (C : Cal) (dgApprovedOnProposal : Bool) (entryDay despachoDay : Nat)
    (homologatedByDG : Bool) : Prop :=
  dgApprovedOnProposal = true ∧ entryDay ≤ despachoDay ∧
  despachoDay ≤ cpaEnd C false entryDay timetableDespachoDays ∧ homologatedByDG = true

end Law.Acts.DL_51_2011.P014
