import Law.Common

/-!
# Lei 10/2014 (ERSAR statutes): transitional deadlines, information duty, rule-making, complaints,
# board of directors, fiscal único, advisory and tariff councils, independence

## Articles formalized
* [decreto] art. 8 (extension of statute art. 5 n.º 3 and art. 13 to state delegated-management systems depends on the
  revision of two sets of diplomas; one-year revision deadline), art. 11 (tariff regulations within 180 days, internal
  regulations within 90 days of entry into force).
* [anexo] art. 6 (30-day ceiling for information requests), art. 12 (public consultation of at least 30 working days
  unless justified urgency; publication), art. 14 (complaints decided within 90 days, extension), art. 18 (staggered
  board terms, six-month gap; appointment blackout and its exception), art. 19 (exclusivity; two-year cooling-off,
  half-salary compensation, refund capped at three years), art. 20 (six-year non-renewable board mandate), art. 21
  (grounds for cessation, justified motive for dismissal, holdover, 45-day refill), art. 24 n.os 4 and 5 (duty to give
  reasons when departing from recommendations or opinions; publicity within 15 days), art. 32 (four-year non-renewable
  fiscal único), art. 35 (advisory council composition, attendance fees, meetings, representation procedure), art. 36
  (three-year advisory mandate; substitutes), art. 37 (tariff council composition, meetings), art. 49 (60-day prior
  approval with tacit approval, refusal grounds, prior authorisation).

## Modelling choices and readings
* Entry into force: Lei 10/2014 [decreto] art. 12 (read in this session) "entra em vigor no primeiro dia do mês
  seguinte ao da sua publicação"; publication date 2014-03-06 (DR header), hence 2014-04-01 (`entry_is_2014_04_01`).
* Day periods counted from a date `t` end on `t.addDays k` (the starting day is not counted). The act gives no counting
  rule; this is a modelling choice. Working-day periods are kept as plain counts of working days.
* Durations of mandates are in months (6 years = 72, 4 years = 48, 3 years = 36). Art. 20 is read as a ceiling, since
  art. 18 n.º 5 expressly allows shortening a mandate to stagger simultaneous appointments.
* Art. 14 n.º 2: "prorrogado por igual período" (another 90 days) when ERSAR needs information; "por um período
  superior mediante acordo com o queixoso" is an extension strictly longer than 90 days, with the complainant's
  agreement.
* Art. 19 n.º 2: "devolução de todas as remunerações líquidas auferidas, até ao máximo de três anos" is read as: the net
  monthly remunerations supplied by the caller, of which at most 36 months count, multiplied by the CPI update
  coefficient (an input, milli-percent, 100000 = 1). Which remunerations are meant is not said; the list is an input.
* Art. 35 n.º 12: "maioria simples das entidades consultadas" is read as more than half of the entities consulted, with
  silence counted as acceptance (al. b)); an entity that presents an alternative proposal is counted as refusing.
* Judgment facts (justified urgency, "motivo justificado" elements, grounds of refusal, idoneidade) are `Bool` inputs.

## Findings
* Art. 35 n.º 12 c)/d): c) applies «Em caso de aceitação pela maioria simples das entidades
  consultadas» and d) «Em caso de recusa da proposta pela maioria simples das entidades
  consultadas». Silence counts as acceptance (b)), so an even number of entities can split evenly,
  and a tie is in neither (`art35_tie_no_branch`). Only this gap between c) and d) is claimed. That
  the statute gives no answer is not: without a majority for acceptance there is no invitation, and
  the procedure, which «é adotado», can only end in the decision of the president, who decides even
  against a majority.

## Notes (not findings)
* Decreto art. 8: the one-year revision deadline has no consequence attached; a late revision still triggers the
  extension (`art8_late_revision_still_extends`).
* Art. 18 n.º 5 + art. 20: two members appointed together cannot both receive the full six-year mandate
  (`art18_simultaneous_full_terms_violate`); the statute itself provides the fix (shortening), so not a finding.
* Art. 19 n.º 2 applies to "titulares de cargos de direção ou equiparados", wording that differs from "membros do
  conselho de administração" used elsewhere in the article; kept as written (input flag).
* Art. 21 n.º 5: on expiry or renúncia the member stays until replaced, so actual service can exceed 72 months; n.º 6
  (refill within 45 days) bounds that if complied with; holdover arises only on those two grounds (`art21_holdover_only`).
* Art. 24 n.º 5 does not say from when the 15 days run; we count from the decision.
* Art. 35 and art. 37: the tariff council's seats f) to k) mirror the advisory council's i) to n) seat for seat
  (`art37_mirrors_art35`). Art. 37 n.º 3 c) ends with a comma instead of a semicolon (DB text), harmless.

## Left out
Purely organisational content: art. 14 n.os 1, 3 to 5; art. 18 n.os 1 to 4; art. 21 n.º 1 beyond the closed list;
art. 24 n.os 1 to 3 (list of competences); art. 35 n.os 1 to 4, 10, 15, 16; art. 37 n.os 1, 2, 7, 8; art. 49 n.os 1 to 3.
-/

namespace Law.Acts.Lei_10_2014.P007

open Law

/-! ## Entry into force (used by decreto arts. 8 and 11) -/

/-- Publication date of Lei 10/2014 (DR n.º 46/2014, Série I de 2014-03-06). -/
def publication : Date := ⟨2014, 3, 6⟩

/-- Source: Lei 10/2014 [decreto] art. 12 (vigor 1900-01-01). Entry into force on the first day of the month following publication. -/
def entryIntoForce (pub : Date) : Date :=
  if pub.m = 12 then ⟨pub.y + 1, 1, 1⟩ else ⟨pub.y, pub.m + 1, 1⟩

theorem entry_is_2014_04_01 : entryIntoForce publication = ⟨2014, 4, 1⟩ := by decide

/-- Add `k` years; 29 February falls back to 28 February in a common year (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, if t.m = 2 && t.d = 29 && !Date.isLeap (t.y + k) then 28 else t.d⟩

/-! ## [decreto] art. 8 -/

/-- Source: Lei 10/2014 [decreto] art. 8 (vigor 1900-01-01). Statute art. 5 n.º 3 and art. 13 extend to state delegated-management systems only once both the systems' diplomas and the transfer-model diplomas are revised. -/
def art8ExtensionApplies (revisedOwnDiplomas revisedTransferModel : Bool) : Bool :=
  revisedOwnDiplomas && revisedTransferModel

/-- Source: Lei 10/2014 [decreto] art. 8 (vigor 1900-01-01). The revision must be concluded within one year of entry into force. -/
def art8RevisionDeadline : Date := addYears (entryIntoForce publication) 1

/-- Source: Lei 10/2014 [decreto] art. 8 (vigor 1900-01-01). Whether a revision concluded on `d` is within the deadline. -/
def art8RevisionTimely (d : Date) : Bool := decide (d ≤ art8RevisionDeadline)

theorem art8_deadline : art8RevisionDeadline = ⟨2015, 4, 1⟩ := by decide

/-- The deadline carries no sanction: a late but complete revision still triggers the extension. -/
theorem art8_late_revision_still_extends :
    art8RevisionTimely ⟨2016, 1, 1⟩ = false ∧ art8ExtensionApplies true true = true := by decide

/-! ## [decreto] art. 11 -/

inductive RegKind | tarifario | interno
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [decreto] art. 11 n.º 1 e n.º 2 (vigor 1900-01-01). Days from entry into force: 180 for tariff regulations, 90 for internal regulations. -/
def art11Days : RegKind → Nat
  | .tarifario => 180
  | .interno => 90

/-- Source: Lei 10/2014 [decreto] art. 11 (vigor 1900-01-01). Last day for approving each kind of regulation. -/
def art11Deadline (k : RegKind) : Date := (entryIntoForce publication).addDays (art11Days k)

/-- Source: Lei 10/2014 [decreto] art. 11 (vigor 1900-01-01). Approval on `d` is timely. -/
def art11Timely (k : RegKind) (d : Date) : Bool := decide (d ≤ art11Deadline k)

theorem art11_deadlines :
    art11Deadline .interno = ⟨2014, 6, 30⟩ ∧ art11Deadline .tarifario = ⟨2014, 9, 28⟩ := by
  decide +kernel

/-! ## [anexo] art. 6 -/

/-- Source: Lei 10/2014 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Period applicable to an information request: another legal period prevails; otherwise ERSAR may fix at most 30 days (`none` = the fixed period is unlawful). -/
def art6ApplicableDays (otherLegalPeriod : Option Nat) (ersarFixed : Nat) : Option Nat :=
  match otherLegalPeriod with
  | some p => some p
  | none => if ersarFixed ≤ 30 then some ersarFixed else none

/-- Source: Lei 10/2014 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Every entity, public or private, must cooperate when the information is requested for ERSAR's attributions. -/
def art6MustCooperate (requestedForAttributions : Bool) : Bool := requestedForAttributions

theorem art6_ceiling (e d : Nat) (h : art6ApplicableDays none e = some d) : d ≤ 30 := by
  unfold art6ApplicableDays at h
  split at h <;> simp_all
  omega

/-! ## [anexo] art. 12 -/

/-- Source: Lei 10/2014 [anexo] art. 12 n.º 1 (vigor 1900-01-01). A regulation with external effect within ERSAR's competence needs a public consultation of at least 30 working days, or a shorter (non-empty) one when urgency is duly justified. -/
def art12ConsultationOk (externalEffect ersarCompetent urgencyJustified : Bool) (workingDays : Nat) : Bool :=
  if externalEffect && ersarCompetent then
    decide (30 ≤ workingDays) || (urgencyJustified && decide (0 < workingDays))
  else true

/-- Source: Lei 10/2014 [anexo] art. 12 n.º 3 e n.º 4 (vigor 1900-01-01). After consultation a reasoned report is published online; external regulations go to the 2.ª série of the DR and to ERSAR's website. -/
def art12PublicationOk (reportPublished inDR2aSerie onWebsite : Bool) : Bool :=
  reportPublished && inDR2aSerie && onWebsite

theorem art12_short_needs_urgency (n : Nat) (h : n < 30) :
    art12ConsultationOk true true false n = false := by
  simp [art12ConsultationOk]; omega

/-! ## [anexo] art. 14 n.º 2 -/

inductive Extension
  | none
  | info
  | agreed (extraDays : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). An extension is valid: by an equal period (90) if ERSAR needs further information, or longer than 90 days with the complainant's agreement. -/
def art14ExtensionValid (needsInfo complainantAgrees : Bool) : Extension → Bool
  | .none => true
  | .info => needsInfo
  | .agreed e => complainantAgrees && decide (90 < e)

/-- Source: Lei 10/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Days from receipt of the request for the decision: 90, plus the extension. -/
def art14DecisionDays : Extension → Nat
  | .none => 90
  | .info => 180
  | .agreed e => 90 + e

/-- Without the complainant's agreement the decision period never exceeds 180 days. -/
theorem art14_max_without_agreement (x : Extension) (ni : Bool)
    (h : art14ExtensionValid ni false x = true) : art14DecisionDays x ≤ 180 := by
  cases x <;> simp_all [art14ExtensionValid, art14DecisionDays]

/-! ## [anexo] arts. 18, 20, 32, 36: appointments and mandates -/

/-- Source: Lei 10/2014 [anexo] art. 20 (vigor 1900-01-01). Board mandate: six years (72 months), not renewable. -/
def art20MaxMonths : Nat := 72

/-- Source: Lei 10/2014 [anexo] art. 20 (vigor 1900-01-01). An appointment is lawful if it is not a renewal and lasts at most six years (shorter only to stagger, art. 18 n.º 5). -/
def art20AppointmentOk (durationMonths : Nat) (isRenewal : Bool) : Bool :=
  !isRenewal && decide (durationMonths ≤ art20MaxMonths)

/-- Source: Lei 10/2014 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Members appointed together must have term ends (in months) at least six months apart, pairwise. -/
def art18TermsStaggered : List Nat → Bool
  | [] => true
  | e :: es => es.all (fun f => decide (6 ≤ e - f ∨ 6 ≤ f - e)) && art18TermsStaggered es

/-- Source: Lei 10/2014 [anexo] art. 18 n.º 6 (vigor 1900-01-01). No appointment between the government's dismissal or the calling of elections and the investiture of the new government, unless the post is vacant and the appointment urgent. -/
def art18AppointmentAllowed (inBlackout vacancy urgent : Bool) : Bool :=
  !inBlackout || (vacancy && urgent)

/-- Source: Lei 10/2014 [anexo] art. 18 n.º 6 (vigor 1900-01-01). An appointment made under the exception depends on confirmation by the newly appointed government. -/
def art18NeedsConfirmation (inBlackout vacancy urgent : Bool) : Bool :=
  inBlackout && vacancy && urgent

/-- Two members appointed in the same month cannot both get the full six-year mandate. -/
theorem art18_simultaneous_full_terms_violate (start : Nat) :
    art18TermsStaggered [start + art20MaxMonths, start + art20MaxMonths] = false := by
  simp [art18TermsStaggered]

/-- Three simultaneous appointments are feasible within art. 20 (e.g. 72, 66 and 60 months). -/
theorem art18_three_feasible (start : Nat) :
    art18TermsStaggered [start + 72, start + 66, start + 60] = true ∧
    art20AppointmentOk 60 false = true := by
  simp [art18TermsStaggered, art20AppointmentOk, art20MaxMonths]

/-- Source: Lei 10/2014 [anexo] art. 32 (vigor 1900-01-01). Fiscal único: four years (48 months), not renewable. -/
def art32AppointmentOk (durationMonths : Nat) (isRenewal : Bool) : Bool :=
  !isRenewal && durationMonths == 48

/-- Source: Lei 10/2014 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Advisory council members: three years (36 months), replaceable at any time by the appointing entity. -/
def art36MandateEnd (startMonth : Nat) (replacedAt : Option Nat) : Nat :=
  match replacedAt with
  | some r => min r (startMonth + 36)
  | none => startMonth + 36

/-! ## [anexo] art. 19 -/

inductive OtherFunction | none | teachingResearchUnpaid | teachingResearchPaid | other
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Exclusivity: no sovereign, regional or local office, no other public or professional function except unpaid teaching or research, no link with regulated or conflicting entities. -/
def art19Compatible (holdsOffice : Bool) (f : OtherFunction) (linkRegulated linkConflicting : Bool) : Bool :=
  !holdsOffice && (f == .none || f == .teachingResearchUnpaid) && !linkRegulated && !linkConflicting

/-- Source: Lei 10/2014 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Breach of the two-year (24-month) cooling-off: a link with a regulated entity within 24 months of leaving, by a holder of a direção post or equivalent. -/
def art19Breach (isDirecaoHolder contractWithRegulated : Bool) (monthsSinceCessation : Nat) : Bool :=
  isDirecaoHolder && contractWithRegulated && decide (monthsSinceCessation < 24)

/-- Source: Lei 10/2014 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Monthly compensation during the cooling-off: 1/2 of the monthly salary (exact, in 10⁻⁵ cent). -/
def art19MonthlyCompensation (monthlySalary : Cents) : Int := scaled monthlySalary 50000

/-- Source: Lei 10/2014 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Refund on breach: the net remunerations received, at most three years (36 months), times the CPI update coefficient (exact, in 10⁻⁵ cent). -/
def art19Refund (netMonthly : List Cents) (cpiCoef : Rate) : Int :=
  scaled ((netMonthly.take 36).foldr (· + ·) 0) cpiCoef

/-- Months beyond the 36th never add to the refund. -/
theorem art19_refund_cap (l extra : List Cents) (c : Rate) (h : l.length = 36) :
    art19Refund (l ++ extra) c = art19Refund l c := by
  simp [art19Refund, h]
  rw [List.take_of_length_le (by omega)]

/-! ## [anexo] art. 21 -/

inductive Cessation
  | termExpiry | renuncia | deathIncapacity | supervenientIncompat | conviction | imprisonment
  | dissolutionDismissal | extinction
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 21 n.º 2 f) (vigor 1900-01-01). The mandate ceases on each listed ground; on dissolution or dismissal, except for members whose mandate is expressly kept in a successor body. -/
def art21Ceases (g : Cessation) (keptInSuccessor : Bool) : Bool :=
  match g with
  | .dissolutionDismissal => !keptInSuccessor
  | _ => true

/-- Source: Lei 10/2014 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Justified motive: serious fault or individual/collective responsibility found in an inquiry by a body independent of the Government, after the advisory council's opinion and a parliamentary hearing. -/
def art21JustifiedMotive (faultOrResponsibility independentInquiry advisoryOpinion parliamentHearing : Bool) : Bool :=
  faultOrResponsibility && independentInquiry && advisoryOpinion && parliamentHearing

/-- Source: Lei 10/2014 [anexo] art. 21 n.º 1 e n.º 3 (vigor 1900-01-01). Early removal (dissolution or dismissal) is lawful only by a Council of Ministers resolution based on justified motive. -/
def art21RemovalLawful (cmResolution justifiedMotive : Bool) : Bool := cmResolution && justifiedMotive

/-- Source: Lei 10/2014 [anexo] art. 21 n.º 5 (vigor 1900-01-01). On expiry of the term or renúncia the member stays in office until actually replaced. -/
def art21HoldsOver : Cessation → Bool
  | .termExpiry | .renuncia => true
  | _ => false

/-- Source: Lei 10/2014 [anexo] art. 21 n.º 6 (vigor 1900-01-01). A vacancy is filled within 45 days of its occurrence. -/
def art21RefillBy (vacancy : Date) : Date := vacancy.addDays 45

/-- Holdover pending replacement happens only on expiry of the term or renúncia, never on the other grounds. -/
theorem art21_holdover_only (g : Cessation) (h : art21HoldsOver g = true) :
    g = .termExpiry ∨ g = .renuncia := by
  cases g <;> simp_all [art21HoldsOver]

/-! ## [anexo] art. 24 n.os 4 and 5 -/

inductive ErsarAct | recommendation | opinion | other
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 24 n.º 4 (vigor 1900-01-01). An entity whose decision departs from an ERSAR recommendation (n.º 1 d)) or opinion (n.º 1 f)) must state its reasons expressly. -/
def art24MustGiveReasons (a : ErsarAct) (departs : Bool) : Bool :=
  departs && (a == .recommendation || a == .opinion)

/-- Source: Lei 10/2014 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Such decisions are published (ERSAR's site, the decider's site, an official publication) within 15 days, counted here from the decision. -/
def art24PublishBy (decision : Date) : Date := decision.addDays 15

/-! ## [anexo] art. 35: advisory council -/

/-- The alíneas of art. 35 n.º 5. -/
inductive Al35 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q
  deriving DecidableEq, Repr

def Al35.all : List Al35 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q]

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 5 (vigor 1900-01-01). Seats per alínea ("um representante de cada uma das regiões autónomas" = 2). -/
def art35Seats : Al35 → Nat
  | .a | .b | .c | .d | .e | .f | .h | .k | .l | .m => 1
  | .g | .n | .q => 2
  | .j => 3
  | .i | .o | .p => 4

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 6 (vigor 1900-01-01). Sector specialists: at most three. -/
def art35MaxSpecialists : Nat := 3

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 4, n.º 5 e n.º 6 (vigor 1900-01-01). Council size: president, the n.º 5 seats and `s` specialists (valid only if `s ≤ 3`). -/
def art35Size (s : Nat) : Option Nat :=
  if s ≤ art35MaxSpecialists then some (1 + (Al35.all.map art35Seats).foldr (· + ·) 0 + s) else none

theorem art35_size_range : art35Size 0 = some 32 ∧ art35Size 3 = some 35 ∧ art35Size 4 = none := by decide

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 7 (vigor 1900-01-01). Members under a) to e) sit by inherence. -/
def art35Inherent (x : Al35) : Bool := x == .a || x == .b || x == .c || x == .d || x == .e

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 11 (vigor 1900-01-01). Categories i) to q) may agree to share the mandate, alternating at mid-term. -/
def art35MaySplitMandate (x : Al35) : Bool :=
  x == .i || x == .j || x == .k || x == .l || x == .m || x == .n || x == .o || x == .p || x == .q

/-- Source: Lei 10/2014 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Members under art. 35 n.º 5 f) to q) may have alternates. -/
def art36MayHaveAlternate (x : Al35) : Bool := !art35Inherent x

/-- Alternates are allowed exactly for the seats not held by inherence. -/
theorem art36_alternates_complement_inherent :
    Al35.all.all (fun x => art36MayHaveAlternate x != art35Inherent x) = true := by decide

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 8 (vigor 1900-01-01). Attendance fee of the president and specialists: at most two daily allowances (ajudas de custo for travel in national territory). -/
def art35FeeOk (fee allowance : Cents) : Bool := decide (fee ≤ 2 * allowance)

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 9 (vigor 1900-01-01). Representatives of non-profit NGOs may ask for a travel compensation equal to one allowance; not cumulable with the n.º 8 fee. -/
def art35NgoCompensation (isNgoNonProfit requested alreadyPaidN8 : Bool) (allowance : Cents) : Cents :=
  if isNgoNonProfit && requested && !alreadyPaidN8 then allowance else 0

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 13 (vigor 1900-01-01). At least two ordinary meetings a year. -/
def art35OrdinaryOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 14 (vigor 1900-01-01). Extraordinary meeting: on the president's initiative, at the request of at least one third of the members, or of the board's president. -/
def art35ExtraordinaryOk (presidentInitiative boardPresidentRequest : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || boardPresidentRequest || decide (3 * requesters ≥ members)

/-- Outcome of the art. 35 n.º 12 procedure. `noRule`: neither c) nor d) names the case. -/
inductive RepOutcome | invite | presidentDecides | noRule
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 12 (vigor 1900-01-01). Representation procedure: entities have 30 working days; silence counts as acceptance (b)); acceptance by simple majority leads to a formal invitation (c)); refusal by simple majority to a reasoned decision by the president (d)). -/
def art35Procedure (consulted refusing : Nat) : RepOutcome :=
  -- silent entities count as accepting; `refusing` covers alternative proposals and express refusals
  let accepting := consulted - refusing
  if 2 * accepting > consulted then .invite
  else if 2 * refusing > consulted then .presidentDecides
  else .noRule

/-- Source: Lei 10/2014 [anexo] art. 35 n.º 12 b) (vigor 1900-01-01). Time to answer: 30 working days. -/
def art35AnswerWorkingDays : Nat := 30

/-- Finding, in the words of c) and d) only: with an even number of entities split evenly neither
applies. `noRule` says that no alínea names the tie; the president decides, as there is no majority
for acceptance. -/
theorem art35_tie_no_branch (k : Nat) : art35Procedure (2 * k) k = .noRule := by
  simp [art35Procedure]; omega

/-- The gap is only the tie: otherwise exactly one branch applies. -/
theorem art35_no_gap_without_tie (n r : Nat) (hr : r ≤ n) (h : 2 * r ≠ n) :
    art35Procedure n r ≠ .noRule := by
  simp only [art35Procedure]
  split
  · simp
  · split
    · simp
    · omega

/-! ## [anexo] art. 37: tariff council -/

/-- The alíneas of art. 37 n.º 3. -/
inductive Al37 | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

def Al37.all : List Al37 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k]

/-- Source: Lei 10/2014 [anexo] art. 37 n.º 3 (vigor 2024-10-28). Seats per alínea. -/
def art37Seats : Al37 → Nat
  | .a | .b | .c | .d | .e | .h | .i | .j => 1
  | .k => 2
  | .g => 3
  | .f => 4

/-- Source: Lei 10/2014 [anexo] art. 37 n.º 3 (vigor 2024-10-28). Council size, including its president (the advisory council's president). -/
def art37Size : Nat := 1 + (Al37.all.map art37Seats).foldr (· + ·) 0

theorem art37_size : art37Size = 18 := by decide

/-- Source: Lei 10/2014 [anexo] art. 37 n.º 4 (vigor 2024-10-28). Tariff council posts are not remunerated. -/
def art37Pay : Cents := 0

/-- Source: Lei 10/2014 [anexo] art. 37 n.º 5 e n.º 6 (vigor 2024-10-28). One ordinary meeting a year; extraordinary on the president's initiative, one third of the members, or the board president's request. -/
def art37MeetingOk (ordinary : Bool) (meetingsInYear : Nat) (presidentInitiative boardPresidentRequest : Bool)
    (requesters : Nat) : Bool :=
  if ordinary then decide (1 ≤ meetingsInYear)
  else presidentInitiative || boardPresidentRequest || decide (3 * requesters ≥ art37Size)

/-- Tariff council f)–k) mirror the advisory council i)–n) seat for seat. -/
theorem art37_mirrors_art35 :
    [art37Seats .f, art37Seats .g, art37Seats .h, art37Seats .i, art37Seats .j, art37Seats .k] =
    [art35Seats .i, art35Seats .j, art35Seats .k, art35Seats .l, art35Seats .m, art35Seats .n] := by decide

/-- Six of the eighteen tariff councillors can force an extraordinary meeting. -/
theorem art37_six_suffice : art37MeetingOk false 0 false false 6 = true ∧
    art37MeetingOk false 0 false false 5 = false := by decide

/-! ## [anexo] art. 49 -/

inductive ApprovalStatus | approved | refused | tacitlyApproved | pending
  deriving DecidableEq, Repr

/-- Source: Lei 10/2014 [anexo] art. 49 n.º 4 e n.º 6 (vigor 1900-01-01). Budget, multi-year plan, management report and accounts need approval within 60 days of receipt; without an express decision in that period they are tacitly approved. `decision` = (approve?, day after receipt). -/
def art49Status (daysSinceReceipt : Nat) (decision : Option (Bool × Nat)) : ApprovalStatus :=
  match decision with
  | some (ok, day) =>
      if day ≤ 60 then (if ok then .approved else .refused)
      else if daysSinceReceipt > 60 then .tacitlyApproved else .pending
  | none => if daysSinceReceipt > 60 then .tacitlyApproved else .pending

/-- Source: Lei 10/2014 [anexo] art. 49 n.º 5 (vigor 1900-01-01). Refusal only on a reasoned ground of illegality, harm to ERSAR's ends or the public interest, or an unfavourable advisory-council opinion. -/
def art49RefusalLawful (reasoned illegality harmToEnds harmPublicInterest unfavourableOpinion : Bool) : Bool :=
  reasoned && (illegality || harmToEnds || harmPublicInterest || unfavourableOpinion)

/-- Source: Lei 10/2014 [anexo] art. 49 n.º 7 (vigor 1900-01-01). Accepting donations, inheritances or legacies, and acquiring or selling immovables, are legally ineffective without prior authorisation of the finance and environment ministers. -/
def art49ActEffective (needsAuthorisation authorised : Bool) : Bool :=
  !needsAuthorisation || authorised

/-- Silence past day 60 always yields approval: the ministers cannot refuse late. -/
theorem art49_late_refusal_ineffective (n d : Nat) (hn : 60 < n) (hd : 60 < d) :
    art49Status n (some (false, d)) = .tacitlyApproved := by
  simp [art49Status, Nat.not_le.mpr hd, hn]

end Law.Acts.Lei_10_2014.P007
