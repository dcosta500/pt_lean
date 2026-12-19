import Law.Common

/-!
# DL 142/2019 (civil aviation security), batch 007

Articles formalized: art. 12 (CNFALSEC meetings), 18 (CAFALSEC composition and notice to ANSAC),
20 (CAFALSEC meetings), 41 (airport ID cards: issuer, binding opinion, refusal/suspension/cancellation
grounds), 45 n.º 4, 47, 59 (three-month regulatory deadlines; alert levels), 53 (precautionary measures),
56 (accessory sanctions).

Modelling choices and readings:
* "dois terços dos seus membros" is read as at least two thirds: `3 * calling ≥ 2 * total`.
* Art. 12 n.º 2 (emergency) is read as waiving the 30-day notice of n.º 1 (convocation "por qualquer meio
  expedito ... sem divulgação prévia da agenda"); it does not widen who may convene.
* Art. 12 n.º 4: subcommittees meet "sempre que determinado pela ANSAC"; only n.os 2 and 3 are applied to
  them, so no minimum notice period applies to subcommittee meetings (only the ANSAC trigger and minutes rule).
* Deadlines of "três meses a contar da data da publicação" are computed from the publication date
  2019-09-19 (DR n.º 180/2019) by moving to the same day three months later, 2019-12-19; the day exists, so no
  end-of-month adjustment is needed.
* Judgment-laden facts ("fundadas suspeitas", "razões devidamente fundamentadas", "risco iminente",
  "estritamente necessário") are `Bool` inputs.

Notes (not findings):
* Art. 12 n.º 3 gives CNFALSEC 30 *working* days to send the minutes; art. 20 n.º 4 gives CAFALSEC 30 days
  with no "úteis". Different units for parallel rules, modelled separately.
* Art. 18 n.º 1 has twelve live alíneas (e) revoked); k) and l) say "Representante" without "um", so the
  number of persons may exceed twelve. `cafalsecEntities` counts alíneas, not persons.
* Art. 41 n.º 7 allows cancelling access "às zonas reservadas e restritas" in the n.º 5 situations, while
  n.º 5 itself only concerns "zonas restritas de segurança". Harmless widening; noted only.
* Art. 41 n.º 5 a) lists crime categories "sem prejuízo da reabilitação judicial": a rehabilitated
  conviction does not count (modelled as `rehabilitated = false` required).
* CAFALSEC extraordinary notice (15 days, art. 20 n.º 2) always satisfies the 5-day notice to ANSAC
  (art. 18 n.º 4): theorem `cafalsec_extraordinary_notice_covers_ansac`.

Findings: none.
-/

namespace Law.Acts.DL_142_2019.P007

open Law

/-- Two-thirds (at least) of the members. -/
def atLeastTwoThirds (calling total : Nat) : Bool := 2 * total ≤ 3 * calling

/-! ## Art. 12 — CNFALSEC -/

inductive CnfConvener | ansac | members (calling : Nat) | other
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Minimum notice for convening CNFALSEC: 30 days. -/
def cnfNoticeDays : Nat := 30

/-- Source: DL 142/2019 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Valid convocation: by ANSAC or two thirds of members, with 30 days' notice unless an emergency (n.º 2). -/
def cnfConvocationValid (c : CnfConvener) (totalMembers noticeDays : Nat) (emergency : Bool) : Bool :=
  let byWhom := match c with
    | .ansac => true
    | .members k => atLeastTwoThirds k totalMembers
    | .other => false
  byWhom && (emergency || cnfNoticeDays ≤ noticeDays)

/-- Source: DL 142/2019 [corpo] art. 12 n.º 2 (vigor 1900-01-01). In an emergency the meeting may be held without prior agenda; otherwise the agenda is required. -/
def cnfAgendaRequired (emergency : Bool) : Bool := !emergency

/-- Source: DL 142/2019 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Minutes sent to ANSAC's executive service and the members within 30 working days after the meeting. -/
def cnfMinutesTimely (workingDaysAfterMeeting : Nat) : Bool := workingDaysAfterMeeting ≤ 30

/-- Source: DL 142/2019 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Subcommittees meet whenever ANSAC so determines; no notice period (only n.os 2 and 3 apply). -/
def subcommitteeMeetingValid (determinedByAnsac : Bool) : Bool := determinedByAnsac

/-- Source: DL 142/2019 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Subcommittee minutes follow n.º 3: 30 working days. -/
def subcommitteeMinutesTimely (workingDaysAfterMeeting : Nat) : Bool :=
  cnfMinutesTimely workingDaysAfterMeeting

theorem cnf_other_never_valid (n d : Nat) (e : Bool) :
    cnfConvocationValid .other n d e = false := by
  simp [cnfConvocationValid]

/-- Outside an emergency, 29 days' notice is never enough, whoever convenes. -/
theorem cnf_short_notice_invalid (c : CnfConvener) (n d : Nat) (h : d < 30) :
    cnfConvocationValid c n d false = false := by
  unfold cnfConvocationValid cnfNoticeDays
  cases c <;> simp <;> omega

/-! ## Art. 18 — CAFALSEC composition -/

/-- Members of CAFALSEC by alínea (e) is revoked). -/
inductive CafEntity
  | aerodromeDirector | securityManager | gnrOrPsp | pj | sis | customs | health | ans | tourism
  | nationalCarriers | groundHandlers | foreignAirlinesRep
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 18 n.º 1 (vigor 2023-10-29). The twelve live alíneas a)–d), f)–m) of CAFALSEC's composition; the aerodrome director presides. -/
def cafalsecEntities : List CafEntity :=
  [.aerodromeDirector, .securityManager, .gnrOrPsp, .pj, .sis, .customs, .health, .ans, .tourism,
   .nationalCarriers, .groundHandlers, .foreignAirlinesRep]

/-- Source: DL 142/2019 [corpo] art. 18 n.º 1 a) (vigor 2023-10-29). The aerodrome director presides. -/
def cafalsecChair : CafEntity := .aerodromeDirector

/-- Source: DL 142/2019 [corpo] art. 18 n.º 2 (vigor 2023-10-29). A substitute may be designated, but the substitute may not in turn be represented. -/
def cafSubstitutionValid (depth : Nat) : Bool := depth ≤ 1

/-- Source: DL 142/2019 [corpo] art. 18 n.º 4 (vigor 2023-10-29). ANSAC must be notified of date and agenda at least five days before the meeting. -/
def cafAnsacNotified (daysBefore : Nat) : Bool := 5 ≤ daysBefore

/-- Source: DL 142/2019 [corpo] art. 18 n.º 6 (vigor 2023-10-29). Other entities attend only by decision of the director, on a member's proposal, when necessary and convenient. -/
def cafGuestAdmitted (proposedByMember directorDecides necessaryAndConvenient : Bool) : Bool :=
  proposedByMember && directorDecides && necessaryAndConvenient

theorem cafalsec_twelve : cafalsecEntities.length = 12 := rfl
theorem chair_is_member : cafalsecChair ∈ cafalsecEntities := by decide

/-- With one person per alínea, two thirds means 8 of 12. -/
theorem cafalsec_two_thirds_is_eight :
    atLeastTwoThirds 8 cafalsecEntities.length = true ∧
    atLeastTwoThirds 7 cafalsecEntities.length = false := by decide

/-! ## Art. 20 — CAFALSEC meetings -/

/-- Source: DL 142/2019 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Ordinary plenary meetings quarterly: four per year. -/
def cafOrdinaryMeetingsPerYear : Nat := 12 / 3

inductive CafConvener | director | members (calling : Nat) | other
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Extraordinary meeting: convened by the director or two thirds of members, with 15 days' notice. -/
def cafExtraordinaryValid (c : CafConvener) (totalMembers noticeDays : Nat) : Bool :=
  let byWhom := match c with
    | .director => true
    | .members k => atLeastTwoThirds k totalMembers
    | .other => false
  byWhom && 15 ≤ noticeDays

/-- Source: DL 142/2019 [corpo] art. 20 n.º 3 (vigor 1900-01-01). A decision taken against the opposition of directly interested entities may be proposed to ANSAC for discussion in CNFALSEC. -/
def cafEscalationAvailable (opposedByInterestedEntities : Bool) : Bool := opposedByInterestedEntities

/-- Source: DL 142/2019 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Minutes sent to ANSAC's executive service within 30 (calendar) days after the meeting. -/
def cafMinutesTimely (daysAfterMeeting : Nat) : Bool := daysAfterMeeting ≤ 30

/-- A validly convened extraordinary meeting leaves enough time for the 5-day notice to ANSAC. -/
theorem cafalsec_extraordinary_notice_covers_ansac (c : CafConvener) (n d : Nat)
    (h : cafExtraordinaryValid c n d = true) : cafAnsacNotified d = true := by
  unfold cafExtraordinaryValid at h
  unfold cafAnsacNotified
  cases c <;> simp_all <;> omega

/-! ## Art. 41 — airport identification cards -/

inductive Issuer | ansac | infrastructureDirector
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Issuer: ANSAC for cards valid at two or more national aerodromes, otherwise (n.º 2) the director of that aerodrome. -/
def cardIssuer (aerodromesCovered : Nat) : Issuer :=
  if 2 ≤ aerodromesCovered then .ansac else .infrastructureDirector

/-- Crime categories of art. 41 n.º 5 a). -/
inductive CrimeKind
  | life | physicalIntegrity | privacy | property | society | telecomSecurity | publicOrder
  | publicAuthority | prohibitedWeapon | otherCrime
  deriving Repr, DecidableEq

structure Conviction where
  kind : CrimeKind
  intentional : Bool
  /-- maximum prison term of the offence, in months -/
  maxPrisonMonths : Nat
  final : Bool
  rehabilitated : Bool
  /-- committed in airport restricted security areas -/
  inRestrictedArea : Bool
  /-- by nature or frequency a vulnerability for civil aviation security (judgment) -/
  vulnerability : Bool

/-- Source: DL 142/2019 [corpo] art. 41 n.º 5 a) (vigor 1900-01-01). Final conviction for a listed intentional crime, for possession of a prohibited weapon, or any other intentional crime punishable with more than three years' prison, unless rehabilitated. -/
def groundA (c : Conviction) : Bool :=
  c.final && !c.rehabilitated &&
  (match c.kind with
   | .prohibitedWeapon => true
   | .otherCrime => c.intentional && decide (36 < c.maxPrisonMonths)
   | _ => c.intentional)

/-- Source: DL 142/2019 [corpo] art. 41 n.º 5 b) (vigor 1900-01-01). False statements, or conviction for intentional crimes in restricted areas or that are a vulnerability for civil aviation security. -/
def groundB (falseStatements : Bool) (c : Conviction) : Bool :=
  falseStatements || (c.intentional && (c.inRestrictedArea || c.vulnerability))

structure Applicant where
  convictions : List Conviction
  falseStatements : Bool
  /-- n.º 5 c): founded suspicion of terrorism, violent or highly organised crime (judgment) -/
  terrorismSuspicion : Bool
  /-- n.º 5 d) -/
  irregularStay : Bool
  /-- "entre outras razões devidamente fundamentadas" -/
  otherReasonedGround : Bool

/-- Source: DL 142/2019 [corpo] art. 41 n.º 5 (vigor 1900-01-01). Sufficient ground for refusing access to restricted security areas (alíneas a)–d) or another reasoned ground). -/
def refusalGround (a : Applicant) : Bool :=
  a.convictions.any groundA || a.falseStatements || a.convictions.any (groundB false) ||
  a.terrorismSuspicion || a.irregularStay || a.otherReasonedGround

/-- Source: DL 142/2019 [corpo] art. 41 n.º 3 (vigor 1900-01-01). Issue or renewal requires a favourable binding opinion of the competent security force, and (n.º 5) no refusal ground. -/
def authorisationMayIssue (favourableBindingOpinion : Bool) (a : Applicant) : Bool :=
  favourableBindingOpinion && !refusalGround a

/-- Source: DL 142/2019 [corpo] art. 41 n.º 6 (vigor 1900-01-01). Suspension possible while the holder is an arguido for crimes in restricted areas or in airport functions (until final judgment), or in the case of n.º 5 d). -/
def suspensionPossible (arguidoRelevant finalJudgment irregularStay : Bool) : Bool :=
  (arguidoRelevant && !finalJudgment) || irregularStay

/-- Source: DL 142/2019 [corpo] art. 41 n.º 7 (vigor 1900-01-01). Cancellation possible in the n.º 5 situations. -/
def cancellationPossible (a : Applicant) : Bool := refusalGround a

/-- A non-final or rehabilitated conviction never counts under a). -/
theorem groundA_needs_final_unrehabilitated (c : Conviction) (h : groundA c = true) :
    c.final = true ∧ c.rehabilitated = false := by
  unfold groundA at h
  cases hf : c.final <;> cases hr : c.rehabilitated <;> simp_all

/-- An unlisted intentional crime with a maximum of exactly three years is not an a) ground. -/
theorem three_years_not_enough (c : Conviction) (hk : c.kind = .otherCrime) (hm : c.maxPrisonMonths = 36) :
    groundA c = false := by
  unfold groundA; rw [hk, hm]; simp

/-- Without a favourable binding opinion no card is issued, whatever the applicant's record. -/
theorem no_opinion_no_card (a : Applicant) : authorisationMayIssue false a = false := rfl

theorem issuer_two_or_more (n : Nat) (h : 2 ≤ n) : cardIssuer n = .ansac := by
  simp [cardIssuer, h]

/-! ## Arts. 45, 47, 59 — regulatory deadlines and alert levels -/

/-- Source: DL 142/2019 [corpo] art. 45 n.º 4 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 180/2019, 2019-09-19), start of the three-month periods. -/
def publication : Date := ⟨2019, 9, 19⟩

/-- Same day `k` months later (valid when that day exists in the target month). -/
def addMonthsSameDay (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: DL 142/2019 [corpo] art. 45 n.º 4 (vigor 1900-01-01). National Quality Control Programme approved by ANSAC regulation within three months of publication. -/
def qualityProgrammeDeadline : Date := addMonthsSameDay publication 3

/-- Source: DL 142/2019 [corpo] art. 47 n.º 4 (vigor 1900-01-01). Alert-level procedures approved by ANSAC within three months of publication. -/
def alertProceduresDeadline : Date := addMonthsSameDay publication 3

/-- Source: DL 142/2019 [corpo] art. 59 (vigor 1900-01-01). National Training Programme approved by ANSAC regulation within three months of publication. -/
def trainingProgrammeDeadline : Date := addMonthsSameDay publication 3

/-- Approval on time. -/
def approvedOnTime (deadline approval : Date) : Bool := decide (approval ≤ deadline)

theorem deadlines_are_2019_12_19 :
    qualityProgrammeDeadline = ⟨2019, 12, 19⟩ ∧ alertProceduresDeadline = ⟨2019, 12, 19⟩ ∧
    trainingProgrammeDeadline = ⟨2019, 12, 19⟩ ∧ qualityProgrammeDeadline.valid = true := by decide

/-- Source: DL 142/2019 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Alert levels by colour: green basic, yellow intermediate, orange high. -/
inductive AlertLevel | green | yellow | orange
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 47 n.º 1 a)–c) (vigor 1900-01-01). Severity rank: basic < intermediate < high. -/
def AlertLevel.rank : AlertLevel → Nat
  | .green => 0 | .yellow => 1 | .orange => 2

theorem alert_rank_injective (a b : AlertLevel) (h : a.rank = b.rank) : a = b := by
  cases a <;> cases b <;> simp_all [AlertLevel.rank]

/-! ## Art. 53 — precautionary measures -/

/-- Source: DL 142/2019 [corpo] art. 53 n.º 1 (vigor 1900-01-01). ANSAC or ANAC may suspend certificates/approvals for at most six months, on duly reasoned security grounds. -/
def precautionarySuspensionValid (byAnsacOrAnac reasonedSecurityGrounds : Bool) (months : Nat) : Bool :=
  byAnsacOrAnac && reasonedSecurityGrounds && decide (months ≤ 6)

/-- Source: DL 142/2019 [corpo] art. 53 n.º 2 (vigor 1900-01-01). ANAC inspectors may suspend activities, close premises or ground aircraft immediately, in writing and reasoned, when not doing so may cause imminent risk. -/
def inspectorMeasureValid (anacInspectorOnDuty written reasoned imminentRisk : Bool) : Bool :=
  anacInspectorOnDuty && written && reasoned && imminentRisk

/-- Source: DL 142/2019 [corpo] art. 53 n.º 3 (vigor 1900-01-01). ANSAC may close premises, suspend activities or ground aircraft under imminent threat of unlawful interference, when strictly necessary. -/
def ansacThreatMeasureValid (byAnsac imminentThreat strictlyNecessary : Bool) : Bool :=
  byAnsac && imminentThreat && strictlyNecessary

theorem precautionary_max_six (a r : Bool) (m : Nat) (h : precautionarySuspensionValid a r m = true) :
    m ≤ 6 := by
  simp [precautionarySuspensionValid] at h; omega

/-! ## Art. 56 — accessory sanctions -/

inductive AccessorySanction
  | forfeiture | tenderBan | authorisationSuspension | professionBan
  deriving Repr, DecidableEq

/-- Source: DL 142/2019 [corpo] art. 56 (vigor 1900-01-01). Maximum duration in months: b) tender ban 2 years, c) suspension 1 year, d) profession ban 1 year; a) forfeiture has no duration. -/
def maxMonths : AccessorySanction → Option Nat
  | .forfeiture => none
  | .tenderBan => some 24
  | .authorisationSuspension => some 12
  | .professionBan => some 12

/-- Source: DL 142/2019 [corpo] art. 56 (vigor 1900-01-01). An accessory sanction is applied by ANAC only together with the coima, and within its maximum duration. -/
def accessoryValid (s : AccessorySanction) (withCoima : Bool) (months : Nat) : Bool :=
  withCoima && match maxMonths s with
    | none => true
    | some mx => decide (months ≤ mx)

theorem no_accessory_without_coima (s : AccessorySanction) (m : Nat) :
    accessoryValid s false m = false := rfl

theorem tender_ban_longest (s : AccessorySanction) (mx : Nat) (h : maxMonths s = some mx) : mx ≤ 24 := by
  cases s <;> simp [maxMonths] at h <;> omega

end Law.Acts.DL_142_2019.P007
