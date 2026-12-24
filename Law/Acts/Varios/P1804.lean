import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1804: DL 495/1988, DL 145/2009, DL 247-B/2008, DL 152/2009, DL 83/2023, Portaria 851/2010

## Articles formalized
* DL 495/1988 (SGPS) art. 5: real-estate ban and its three exceptions (n.º 1 a)), one-year lock on alienation or
  encumbrance of qualifying holdings with the exchange / reinvestment / dominated-acquirer exceptions (n.º 1 b)),
  reinvestment window of six months extended to the end of the second following exercise for sales of at least
  1 milhão de contos (n.º 5), credit only to dominated or participated companies (n.º 1 c)), cap at the book value of
  the holding for non-dominated participated companies unless by suprimentos (n.º 2), not credit for RGICSF (n.º 3),
  25 % own-funds cap on real estate for participated companies' installation (n.º 6).
* DL 495/1988 art. 9: registrars' 30-day communication from registration (even provisional), annual inventory by
  30 June, 10 working days after IGF notification. Art. 10 n.ºs 2-5: auditor designation, routing of infractions
  (IGF coimas / MP dissolution), Banco de Portugal supervision trigger. Art. 13: list of sanctioned provisions, coima
  frames (negligence 100 000$00-2 000 000$00, dolo 100 000$00-4 000 000$00), dissolution cause and its conditions,
  interim prohibition.
* DL 145/2009 (medical devices, advertising chapter) art. 49 (5-year retention of advertising records from first
  diffusion), art. 50 (per-visit documents, 180-day portaria and 60-day despacho), art. 52 (30-day benefit
  communication, 30-day validation window, tacit validity, 5-year retention, benefit definition and exclusions,
  attribution to the organiser), art. 55 (free samples, cumulative conditions), art. 56 n.º 4 (10-day delivery of
  advertising copy), art. 61 (coima frame), art. 62 (subsidiary authors, suspension at most two years).
* DL 247-B/2008 art. 10: card issuance blocked until the fiscal declaration / NISS, cancellation after more than one
  year of suspension without refund, discretionary refusal on nullities.
* DL 152/2009 (aquaculture animal health) art. 5 (10-day DGAV opinion, tacitly favourable; registration-only cases),
  art. 42 (four-week transmission to the Standing Committee), art. 51 (disease-free zone: (a or b) and c); community
  procedure above 75 % of the territory or for a shared basin), art. 56 (coima frames, halved for attempt and
  negligence), art. 57 (accessory sanctions b)-f) at most two years from res judicata), art. 59 (10/10/20/60 split).
* DL 83/2023 art. 5: suspension of DL 40/2017 art. 3 n.º 8 only while needed and at most one year from entry into force.
* Portaria 851/2010 art. 10-A (decision deadlines and tacit approval), art. 16 (120-day regularisation, revocation,
  lapse), art. 18 (council composition count and convocation by two thirds).

## Modelling choices and readings
* "N dias" are counted with calendar days (`Date.addDays`) except where the text says "dias úteis" (DL 495/1988
  art. 9 n.º 4), where the working-day calendar is a parameter `wd : Date → Bool`. "N meses/anos" use `addMonths`.
* DL 495/1988 amounts are escudos (no euro conversion is in the text); "1 milhão de contos" = 10⁹ escudos.
* DL 495/1988 art. 5 n.º 5: "o prazo previsto na parte final da alínea b)" is read as the six-month reinvestment
  window (the only period that runs from the alienation). "Exercício" is taken as the calendar year (the SGPS's
  accounting year is not in the text); the end of the second following exercise is 31 December of year + 2.
* DL 495/1988 art. 5 n.º 1 b): the exchange / reinvestment / dominated-acquirer exceptions speak only of
  "alienação"; an encumbrance ("onerar") within the year has no exception (`encumbrance_within_year_never`).
* DL 145/2009 art. 61: rate in milli-percent; the maximum is min(15 % of turnover, 180 000 €), compared exactly.
* Judgment-laden conditions ("especial gravidade", "adequada", "possível regularização", "necessário") are inputs.
* DL 83/2023 art. 5: the entry-into-force date of DL 83/2023 is a parameter (not in the article).

## Findings
* `dl145_frame_empty_iff` (depends on the reading): DL 145/2009 art. 61 n.º 1, «coima entre (euro)
  2 000 e 15 % do volume de negócios do responsável ou (euro) 180 000, consoante o que for
  inferior». If "consoante o que for inferior" only sets the maximum (the literal reading), when the
  turnover is below 13 333,34 € (15 % below 2 000 €; including zero turnover) the maximum is below
  the minimum and no coima fits the frame. If the minimum of 2 000 € holds even then, the coima is
  2 000 € and the defect disappears; no definition encodes this second reading. Art. 61-A n.º 4 only
  covered a turnover for a period shorter than the economic year or the first exercise, so it did
  not resolve a full-year low turnover, and DL 29/2024 revoked it: its art. 53 revokes DL 145/2009
  and its art. 52 n.º 5 keeps, of art. 61, only «as alíneas mm) e nn) do n.º 1», to which the
  finding is now limited. Same pattern as Law/Saude/Medicamento and DL 48-A/2010.

## Notes
* DL 495/1988 art. 13 n.º 1 sanctions art. 9 n.º 4 (late inventory after notification) but not art. 9 n.º 2: the first
  missed 30 June is not itself a contra-ordenação (`missed_june_not_sanctioned`).
* DL 495/1988 art. 5 n.º 1 c) and art. 3 n.º 5 are both coima offences (art. 13 n.º 1) and dissolution causes
  (art. 13 n.º 2); art. 3 n.º 6 is only a dissolution cause (`art3n6_dissolution_only`).
* The extended reinvestment window of art. 5 n.º 5 always ends after the ordinary six months
  (`extended_window_later`), so "alargado" is coherent.
* DL 152/2009 art. 58 names the "director-geral de Veterinária" and art. 5 n.º 7 the "DGV", while the rest of the act
  says DGAV: renaming artefact, no effect on any computed rule.
* DL 247-B/2008 art. 10: n.º 2 blocks issuance while the NISS "não for atribuído", but n.º 3 cancels only for "não
  promoção da inscrição": a delay on the social-security side keeps the request suspended without cancellation.
* DL 145/2009 art. 50 n.º 4 does not say from when the 180 days run: the start is a parameter.

## Left out
DL 495/1988 art. 5 n.º 3 (qualification for RGICSF purposes, a flag) and n.º 4 (disclosure in accounts, no condition
beyond the duty); DL 145/2009 art. 49 n.º 1, n.º 2 c)-g), art. 50 n.ºs 1, 3, art. 56 n.ºs 1-3, 5 (qualitative duties
and competences); DL 152/2009 art. 42 n.º 4, art. 51 n.º 3 (EU procedure). Triaged: DL 247-B/2008 art. 47 (spent
transitional rules), DL 152/2009 art. 58 (competence).
-/

namespace Law.Acts.Varios.P1804

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## DL 495/1988: SGPS -/

/-- Exceptions to the real-estate ban. -/
inductive RealEstateUse
  | ownInstallation          -- needed for the SGPS's own installation
  | participatedInstallation -- installation of companies with holdings under art. 1 n.º 2
  | executionAward           -- adjudicated in enforcement against its debtors
  | liquidationTransfer      -- from liquidation of participated companies by global transfer (CSC art. 148)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 495/1988 [corpo] art. 5 n.º 1 a) (vigor 1998-12-02). An SGPS may acquire or hold real estate only in
the three excepted cases. -/
def mayHoldRealEstate : RealEstateUse → Bool
  | .other => false
  | _ => true

/-- Source: DL 495/1988 [corpo] art. 5 n.º 6 (vigor 1998-12-02). Book acquisition value of real estate for the
installation of participated companies may not exceed 25 % of the SGPS's own funds. -/
def participatedInstallationCapOk (acqValue ownFunds : Int) : Bool := decide (acqValue * 100 ≤ 25 * ownFunds)

/-- One million contos, in escudos (1 conto = 1 000$00). -/
def oneMillionContos : Int := 1000000 * 1000

/-- Source: DL 495/1988 [corpo] art. 5 n.º 1 b), n.º 5 (vigor 1998-12-02). End of the reinvestment window: six months
after the alienation, extended to the end of the second exercise after the alienation (calendar year read) when the
alienation value is not below 1 milhão de contos. -/
def reinvestmentDeadline (alienation : Date) (valueEscudos : Int) : Date :=
  if oneMillionContos ≤ valueEscudos then ⟨alienation.y + 2, 12, 31⟩ else addMonths alienation 6

inductive Disposal | alienation | encumbrance
  deriving DecidableEq, Repr

/-- Source: DL 495/1988 [corpo] art. 5 n.º 1 b), n.º 5 (vigor 1998-12-02). A qualifying holding may be alienated or
encumbered once a year has passed since its acquisition; earlier only an alienation by exchange, to a company
dominated by the SGPS (CSC art. 486 n.º 1), or whose proceeds are reinvested in qualifying holdings within the window. -/
def mayDispose (kind : Disposal) (acquired dt : Date) (byExchange acquirerDominated : Bool)
    (reinvestedOn : Option Date) (valueEscudos : Int) : Bool :=
  decide (addYears acquired 1 ≤ dt) ||
  (kind == .alienation &&
    (byExchange || acquirerDominated ||
      match reinvestedOn with
      | some r => decide (r ≤ reinvestmentDeadline dt valueEscudos)
      | none => false))

theorem encumbrance_within_year_never (acq dt : Date) (e d : Bool) (r : Option Date) (v : Int)
    (h : dt < addYears acq 1) : mayDispose .encumbrance acq dt e d r v = false := by
  have : ¬ (addYears acq 1 ≤ dt) := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [mayDispose, this]

theorem extended_window_later (t : Date) (v : Int) (hm : t.m ≤ 12) (hm1 : 1 ≤ t.m) :
    addMonths t 6 < reinvestmentDeadline t v ∨ reinvestmentDeadline t v = addMonths t 6 := by
  unfold reinvestmentDeadline
  split
  · left
    have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := by
      intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
    show Date.key (addMonths t 6) < Date.key ⟨t.y + 2, 12, 31⟩
    simp only [addMonths, Date.key]
    have h1 := hd (t.y + (t.m - 1 + 6) / 12) ((t.m - 1 + 6) % 12 + 1)
    have h2 : (t.m - 1 + 6) / 12 ≤ 1 := by omega
    have h3 : (t.m - 1 + 6) % 12 + 1 ≤ 12 := by omega
    have h4 := Nat.min_le_right t.d (Date.daysInMonth (t.y + (t.m - 1 + 6) / 12) ((t.m - 1 + 6) % 12 + 1))
    omega
  · right; rfl

/-- Who receives SGPS credit. -/
inductive Borrower
  | dominated          -- dominated by the SGPS (CSC art. 486)
  | participated       -- holding under art. 1 n.º 2 or art. 3 n.º 3 b)-c), not dominated
  | other
  deriving DecidableEq, Repr

/-- Source: DL 495/1988 [corpo] art. 5 n.º 1 c), n.º 2 (vigor 1998-12-02). Credit is allowed to dominated companies
without limit; to non-dominated participated companies up to the value of the holding in the last approved balance
sheet, unless granted through suprimentos; never to others. -/
def mayGrantCredit (b : Borrower) (creditTotal holdingBookValue : Int) (bySuprimento : Bool) : Bool :=
  match b with
  | .dominated => true
  | .participated => bySuprimento || decide (creditTotal ≤ holdingBookValue)
  | .other => false

theorem suprimento_lifts_cap (c v : Int) : mayGrantCredit .participated c v true = true := by
  simp [mayGrantCredit]

/-- Source: DL 495/1988 [corpo] art. 5 n.º 3 (vigor 1998-12-02). Lawful credit under n.º 1 c)/n.º 2 and treasury
operations by dominated/group participated companies in favour of the SGPS are not credit for RGICSF purposes. -/
def notRGICSFCredit (lawfulArt5Credit treasuryOpByGroupCompanyForSGPS : Bool) : Bool :=
  lawfulArt5Credit || treasuryOpByGroupCompanyForSGPS

/-- Source: DL 495/1988 [corpo] art. 9 n.º 1 (vigor 1998-12-02). The registrar communicates the incorporation or
amendment to IGF within 30 days of the registration, even if provisional. -/
def registrarCommunicationTimely (registration sent : Date) : Bool :=
  decide (sent ≤ registration.addDays 30)

/-- Source: DL 495/1988 [corpo] art. 9 n.º 2 (vigor 1998-12-02). Annual inventory of holdings sent to IGF by 30 June. -/
def annualInventoryTimely (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 6, 30⟩)

/-- Source: DL 495/1988 [corpo] art. 9 n.ºs 3-4 (vigor 1998-12-02). After IGF's notification the SGPS must send the
inventory within 10 working days from the notification. -/
def inventoryAfterNotificationTimely (wd : Date → Bool) (notified sent : Date) : Bool :=
  decide (notified ≤ sent) && dentroDeDiasUteis (porData wd) notified 10 sent

/-- From Friday, 9 January 2026, the last day is Friday the 23rd, and Saturday is late. -/
example : [23, 24].map (fun d => inventoryAfterNotificationTimely (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: DL 495/1988 [corpo] art. 10 n.º 2 (vigor 1998-12-02). An SGPS must have an auditor (ROC or SROC) from the
start of activity, unless already required by other provisions (then this rule adds nothing). -/
def auditorRuleBreached (alreadyRequiredElsewhere hasAuditorFromStart : Bool) : Bool :=
  !alreadyRequiredElsewhere && !hasAuditorFromStart

/-- Provisions of DL 495/1988 referred to by art. 13. -/
inductive Prov
  | a2n2 | a2n4 | a3n3 | a3n4 | a3n5 | a3n6 | a4n2
  | a5n1a | a5n1b | a5n1c | a5n2 | a5n4 | a5n6
  | a8n2 | a9n2 | a9n4 | a10n2 | a11n2 | a12n2
  deriving DecidableEq, Repr

/-- Source: DL 495/1988 [corpo] art. 13 n.º 1 (vigor 1998-12-02). Provisions whose violation is a contra-ordenação. -/
def coimaOffence : Prov → Bool
  | .a2n2 | .a2n4 | .a3n3 | .a3n4 | .a3n5 | .a4n2
  | .a5n1a | .a5n1b | .a5n1c | .a5n2 | .a5n4 | .a5n6
  | .a8n2 | .a9n4 | .a10n2 | .a11n2 | .a12n2 => true
  | .a3n6 | .a9n2 => false

/-- Source: DL 495/1988 [corpo] art. 13 n.º 2 (vigor 1998-12-02). Provisions whose violation can ground judicial
dissolution: art. 3 n.ºs 5-6 and art. 5 n.º 1 c). -/
def dissolutionCause : Prov → Bool
  | .a3n5 | .a3n6 | .a5n1c => true
  | _ => false

inductive Fault | negligence | intent
  deriving DecidableEq, Repr

/-- Source: DL 495/1988 [corpo] art. 13 n.º 1 (vigor 1998-12-02). Coima frame (min, max) in escudos. -/
def sgpsCoimaFrame : Fault → Int × Int
  | .negligence => (100000, 2000000)
  | .intent => (100000, 4000000)

/-- Source: DL 495/1988 [corpo] art. 13 n.º 1 (vigor 1998-12-02). A coima is lawful for a listed offence and within
the frame. -/
def sgpsCoimaLawful (p : Prov) (f : Fault) (x : Int) : Bool :=
  coimaOffence p && decide ((sgpsCoimaFrame f).1 ≤ x ∧ x ≤ (sgpsCoimaFrame f).2)

/-- Source: DL 495/1988 [corpo] art. 13 n.º 2 (vigor 1998-12-02); art. 10 n.º 4 (vigor 1998-12-02). The court may
dissolve the SGPS when a dissolution-cause provision is violated, the MP requests it (IGF having communicated it) and
the court finds especial gravidade by frequency or amount. -/
def mayDissolve (p : Prov) (mpRequest especialGravidade : Bool) : Bool :=
  dissolutionCause p && mpRequest && especialGravidade

/-- Source: DL 495/1988 [corpo] art. 13 n.º 3 (vigor 1998-12-02). As an incident of that action the court may forbid
acquisitions/alienations of holdings until final judgment. -/
def interimProhibitionAvailable (dissolutionActionPending finalJudgment : Bool) : Bool :=
  dissolutionActionPending && !finalJudgment

/-- Source: DL 495/1988 [corpo] art. 10 n.º 4 (vigor 1998-12-02). IGF applies the art. 13 n.º 1 coimas and communicates
to the MP the infractions that determine dissolution. -/
def igfRouting (p : Prov) : Bool × Bool := (coimaOffence p, dissolutionCause p)

/-- Source: DL 495/1988 [corpo] art. 10 n.º 5 (vigor 1998-12-02). SGPS in an RGICSF art. 117 situation are also under
Banco de Portugal special registration and supervision. -/
def bdpSupervised (rgicsfArt117Situation : Bool) : Bool := rgicsfArt117Situation

theorem art3n6_dissolution_only : coimaOffence .a3n6 = false ∧ dissolutionCause .a3n6 = true := by decide

theorem art5n1c_both : coimaOffence .a5n1c = true ∧ dissolutionCause .a5n1c = true := by decide

theorem missed_june_not_sanctioned (f : Fault) (x : Int) : sgpsCoimaLawful .a9n2 f x = false := by
  simp [sgpsCoimaLawful, coimaOffence]

theorem intent_frame_contains_negligence (p : Prov) (x : Int) (h : sgpsCoimaLawful p .negligence x = true) :
    sgpsCoimaLawful p .intent x = true := by
  simp only [sgpsCoimaLawful, sgpsCoimaFrame, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, h.2.1, by omega⟩

/-! ## DL 145/2009: medical devices advertising -/

/-- Source: DL 145/2009 [decreto] art. 49 n.º 2 a)-b) (vigor 1900-01-01). Advertising records are kept for five years
from the date of first diffusion. -/
def adRecordsKeptOk (firstDiffusion keptUntil : Date) : Bool := decide (addYears firstDiffusion 5 ≤ keptUntil)

/-- Source: DL 145/2009 [decreto] art. 50 n.º 2 (vigor 1900-01-01). At each visit, for every device presented, a copy
of the labelling and the instructions for use are presented or made available. Each entry: (labelling, instructions). -/
def visitCompliant (devices : List (Bool × Bool)) : Bool := devices.all fun d => d.1 && d.2

/-- Source: DL 145/2009 [decreto] art. 50 n.ºs 4-5 (vigor 1900-01-01). The portaria is due within 180 days (start not
stated: parameter) and the SNS-access despacho within 60 days after the portaria. -/
def portariaDue (start : Date) : Date := start.addDays 180

/-- Source: DL 145/2009 [decreto] art. 50 n.º 5 (vigor 1900-01-01). Despacho due 60 days after the portaria. -/
def despachoDue (portaria : Date) : Date := portaria.addDays 60

/-- Source: DL 145/2009 [decreto] art. 52 n.ºs 11-12 (vigor 2017-07-01). A benefit is any advantage valued in money,
excluding regular pay for subordinate work and pay for non-subordinate work by an economically dependent provider. -/
def isReportableBenefit (valuedInMoney regularSubordinatePay dependentNonSubordinatePay : Bool) : Bool :=
  valuedInMoney && !regularSubordinatePay && !dependentNonSubordinatePay

/-- Source: DL 145/2009 [decreto] art. 52 n.º 5 (vigor 2017-07-01). The grantor communicates the benefit on INFARMED's
site within 30 days from its effective grant. -/
def benefitCommunicationTimely (granted communicated : Date) : Bool :=
  decide (communicated ≤ granted.addDays 30)

inductive Validation | validated | refusedWithReasons | silent
  deriving DecidableEq, Repr

/-- Source: DL 145/2009 [decreto] art. 52 n.ºs 6-8 (vigor 2017-07-01). Status of the record: the beneficiary validates
or gives reasoned non-validation within 30 days of INFARMED's notification; silence makes the record tacitly valid
(it can still be corrected when shown inaccurate). Returns `some true` valid, `some false` not validated, `none`
pending. -/
def recordStatus (notified today : Date) (v : Validation) : Option Bool :=
  match v with
  | .validated => some true
  | .refusedWithReasons => some false
  | .silent => if notified.addDays 30 < today then some true else none

theorem silence_never_invalid (n t : Date) : recordStatus n t .silent ≠ some false := by
  simp only [recordStatus]; split <;> simp

/-- Source: DL 145/2009 [decreto] art. 52 n.º 9 (vigor 2017-07-01). A benefit transferred directly to entities
intervening in the scientific/promotional action is deemed granted to the organising entity. -/
def deemedBeneficiaryIsOrganiser (transferredToIntervenientsOfAction : Bool) : Bool :=
  transferredToIntervenientsOfAction

/-- Source: DL 145/2009 [decreto] art. 52 n.º 4 (vigor 2017-07-01). Event documentation kept five years from the end
of the action or event. -/
def eventDocsKeptOk (eventEnd keptUntil : Date) : Bool := decide (addYears eventEnd 5 ≤ keptUntil)

/-- Source: DL 145/2009 [decreto] art. 52 n.º 1 (vigor 2017-07-01). Sponsorship of an event must be stated in the
promotional and participants' documentation and in later publications, and be communicated to INFARMED beforehand. -/
def sponsorshipCompliant (inPromo inParticipantDocs inPublications communicated : Bool)
    (communicatedOn eventStart : Date) : Bool :=
  inPromo && inParticipantDocs && inPublications && communicated && decide (communicatedOn < eventStart)

/-- Recipient of a free sample. -/
inductive SampleRecipient | qualifiedProfessional | otherProfessional | generalPublic
  deriving DecidableEq, Repr

/-- Source: DL 145/2009 [decreto] art. 55 n.ºs 1-2 (vigor 2010-03-21). Samples of devices under art. 45 n.º 2
(professional-only devices) only to professionals entitled to decide their use, on a dated and signed written request,
with "Amostra gratuita"/"Venda proibida" and with labelling and instructions; samples of other devices to the public
need only the mentions and the labelling/instructions. -/
def sampleAllowed (professionalOnlyDevice : Bool) (r : SampleRecipient)
    (writtenSignedRequest mentions labellingAndInstructions : Bool) : Bool :=
  if professionalOnlyDevice then
    r == .qualifiedProfessional && writtenSignedRequest && mentions && labellingAndInstructions
  else mentions && labellingAndInstructions

theorem professional_only_never_to_public (w m l : Bool) :
    sampleAllowed true .generalPublic w m l = false := by
  simp [sampleAllowed]

/-- Source: DL 145/2009 [decreto] art. 55 n.º 3 (vigor 2010-03-21). The sample control system is kept available for
five years. -/
def sampleControlKeptOk (from_ keptUntil : Date) : Bool := decide (addYears from_ 5 ≤ keptUntil)

/-- Source: DL 145/2009 [decreto] art. 56 n.º 4 (vigor 2017-07-01). A copy of each advertisement is sent to INFARMED
within at most 10 days of the request. -/
def adCopyTimely (requested sent : Date) : Bool := decide (sent ≤ requested.addDays 10)

/-- Source: DL 145/2009 [decreto] art. 61 n.º 1 (vigor 2024-04-06). Minimum coima, in cents (2 000 €). -/
def dl145Min : Cents := 200000

/-- Source: DL 145/2009 [decreto] art. 61 n.º 1 (vigor 2024-04-06). Maximum coima, in 10⁻⁵ cent (exact): the lesser
of 15 % of the turnover and 180 000 €. -/
def dl145MaxScaled (turnover : Cents) : Int :=
  min (scaled turnover 15000) (scaled 18000000 100000)

/-- Source: DL 145/2009 [decreto] art. 61 n.º 1 mm)-nn) (vigor 2024-04-06). A coima `x` (cents) is within the frame. -/
def dl145CoimaLawful (turnover x : Cents) : Bool :=
  decide (dl145Min ≤ x ∧ x * 100000 ≤ dl145MaxScaled turnover)

/-- FINDING (depends on the reading): if 15 % of the turnover only limits the maximum, the frame is
empty exactly when the turnover is below 13 333,34 €. If the minimum of 2 000 € holds even then,
there is no defect. -/
theorem dl145_frame_empty_iff (vn : Cents) :
    dl145MaxScaled vn < dl145Min * 100000 ↔ vn < 1333334 := by
  simp only [dl145MaxScaled, scaled, dl145Min]
  unfold Cents at *
  constructor
  · intro h
    rcases Int.le_total (vn * 15000) (18000000 * 100000) with h' | h'
    · rw [Int.min_eq_left h'] at h; omega
    · rw [Int.min_eq_right h'] at h; omega
  · intro h
    have : vn * 15000 ≤ 18000000 * 100000 := by omega
    rw [Int.min_eq_left this]; omega

/-- The same finding, for each amount: in the first reading, no coima is within the frame. -/
theorem dl145_no_lawful_coima_small_turnover (vn x : Cents) (h : vn < 1333334) :
    dl145CoimaLawful vn x = false := by
  have h2 := (dl145_frame_empty_iff vn).2 h
  simp only [dl145CoimaLawful, dl145Min] at *
  unfold Cents at *
  simp only [decide_eq_false_iff_not]
  omega

/-- Subsidiarily liable parties for the chapter xiii offences. -/
inductive AdParty | advertiser | agency | otherAdvertisingActivity | mediaHolder | mediaConcessionaire | other
  deriving DecidableEq, Repr

/-- Source: DL 145/2009 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Advertiser, agency, other advertising operators,
holder of the medium or its concessionaire are punished subsidiarily as authors or co-authors. -/
def subsidiarilyLiable : AdParty → Bool
  | .other => false
  | _ => true

/-- Source: DL 145/2009 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Suspension of the device's advertising, ordered
with a coima for chapter xiii violations, may not exceed two years (in months). -/
def adSuspensionLawful (coimaForChapterXIII : Bool) (months : Nat) : Bool := coimaForChapterXIII && months ≤ 24

/-! ## DL 247-B/2008: company card -/

/-- Source: DL 247-B/2008 [corpo] art. 10 n.ºs 1, 2, 4 (vigor 1900-01-01). The card may be issued only once the fiscal
start-of-activity declaration (when due) is delivered and the NISS (when subject to social security) is assigned;
it may be refused or suspended for nullities in the incorporation (discretionary). -/
def mayIssueCard (declDue declDelivered ssSubject nissAssigned nullities refuseForNullities : Bool) : Bool :=
  (!declDue || declDelivered) && (!ssSubject || nissAssigned) && !(nullities && refuseForNullities)

/-- Source: DL 247-B/2008 [corpo] art. 10 n.º 3 (vigor 1900-01-01). A request suspended for more than one year for
missing fiscal declaration or non-promotion of the social-security enrolment is cancelled, without refund. -/
def requestCancelled (suspendedSince today : Date) (dueToDeclOrEnrolment : Bool) : Bool :=
  dueToDeclOrEnrolment && decide (addYears suspendedSince 1 < today)

/-- Source: DL 247-B/2008 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Refund on cancellation: none. -/
def refundOnCancellation (_paid : Cents) : Cents := 0

theorem no_niss_no_card (d dd n r : Bool) : mayIssueCard d dd true false n r = false := by
  cases d <;> cases dd <;> simp [mayIssueCard]

/-! ## DL 152/2009: aquaculture animal health -/

/-- Source: DL 152/2009 [decreto] art. 5 n.ºs 3-4 (vigor 2013-05-11). DGAV's opinion is due in 10 days; absent an
opinion by then it is deemed favourable. `opinion = none`: not issued. -/
def dgavOpinionFavourable (requested today : Date) (opinion : Option Bool) : Option Bool :=
  match opinion with
  | some b => some b
  | none => if requested.addDays 10 < today then some true else none

/-- Cases of art. 5 n.º 7. -/
inductive AquaCase
  | nonMarketHolding   -- a) installations other than aquaculture businesses, animals not to be marketed
  | putAndTake         -- b) put-and-take fisheries
  | smallHumanConsumption -- c) businesses placing animals only for human consumption under Reg. 853/2004 art. 1 n.º 3 c)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 152/2009 [decreto] art. 5 n.ºs 1, 7 (vigor 2013-05-11). Only registration (not authorisation) is
required in the cases of n.º 7. -/
def registrationOnly : AquaCase → Bool
  | .other => false
  | _ => true

/-- Source: DL 152/2009 [decreto] art. 42 n.ºs 1-3 (vigor 2013-05-11). Measures are due when an emerging disease can
compromise aquatic-animal health; the case goes to the Standing Committee within four weeks of informing the other
Member States and EFTA. -/
def emergingMeasuresDue (canCompromiseHealth : Bool) : Bool := canCompromiseHealth

/-- Source: DL 152/2009 [decreto] art. 42 n.º 3 (vigor 2013-05-11). Transmission deadline: four weeks (28 days). -/
def committeeTransmissionTimely (informed transmitted : Date) : Bool :=
  decide (transmitted ≤ informed.addDays 28)

/-- Source: DL 152/2009 [decreto] art. 51 n.º 1 (vigor 1900-01-01). A zone or compartment may be declared free if
(a) no susceptible species are present or (b) the pathogen cannot survive there, and (c) annex iv part ii conditions
are met. -/
def mayDeclareFree (noSusceptibleSpecies pathogenCannotSurvive annexIVMet : Bool) : Bool :=
  (noSusceptibleSpecies || pathogenCannotSurvive) && annexIVMet

/-- Source: DL 152/2009 [decreto] art. 51 n.º 2 (vigor 1900-01-01). The community procedure replaces the national one
when the zones cover more than 75 % of the territory (`coverPermille` of 1000) or a basin is shared with another
Member State. -/
def communityProcedure (coverPermille : Nat) (sharedBasin : Bool) : Bool :=
  decide (750 < coverPermille) || sharedBasin

inductive Agent | natural | collective
  deriving DecidableEq, Repr

/-- Source: DL 152/2009 [decreto] art. 56 n.ºs 1-2 (vigor 1900-01-01). Coima frame (min, max) in cents: 250 € to
3 740 € (natural) or 44 890 € (collective); attempt and negligence halve both limits. -/
def aquaFrame (a : Agent) (attemptOrNegligence : Bool) : Cents × Cents :=
  let base : Cents × Cents := match a with
    | .natural => (25000, 374000)
    | .collective => (25000, 4489000)
  if attemptOrNegligence then (base.1 / 2, base.2 / 2) else base

theorem aquaFrame_halves_exact (a : Agent) :
    2 * (aquaFrame a true).1 = (aquaFrame a false).1 ∧ 2 * (aquaFrame a true).2 = (aquaFrame a false).2 := by
  cases a <;> decide

theorem aquaFrame_nonempty (a : Agent) (b : Bool) : (aquaFrame a b).1 < (aquaFrame a b).2 := by
  cases a <;> cases b <;> decide

inductive Accessory | seizure | profBan | subsidyLoss | fairBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 152/2009 [decreto] art. 57 n.ºs 1-2 (vigor 1900-01-01). Accessory sanctions b)-f) last at most two
years (in months) from res judicata; seizure (a) has no duration. Applied with a coima, by gravity and fault. -/
def accessoryLawful (s : Accessory) (withCoima : Bool) (months : Nat) : Bool :=
  withCoima && (s == .seizure || months ≤ 24)

inductive FineShare | reporting | investigating | deciding | state
  deriving DecidableEq, Repr

/-- Source: DL 152/2009 [decreto] art. 59 (vigor 1900-01-01). Share of the fines in percent. -/
def fineSharePct : FineShare → Nat
  | .reporting => 10
  | .investigating => 10
  | .deciding => 20
  | .state => 60

theorem fineShares_sum_100 :
    fineSharePct .reporting + fineSharePct .investigating + fineSharePct .deciding + fineSharePct .state = 100 := by
  decide

/-! ## DL 83/2023 -/

/-- Source: DL 83/2023 [decreto] art. 5 (vigor 1900-01-01). DL 40/2017 art. 3 n.º 8 is set aside only while needed for
platform interoperability and never beyond one year from the entry into force of DL 83/2023 (parameter). -/
def art3n8SetAside (entryIntoForce today : Date) (neededForInteroperability : Bool) : Bool :=
  neededForInteroperability && decide (entryIntoForce ≤ today) && decide (today ≤ addYears entryIntoForce 1)

/-! ## Portaria 851/2010: certification of training entities -/

inductive CertRequest
  | qualityPolicy            -- n.º 1: certification, extension or transfer under the quality policy
  | sectoralNational         -- n.º 2: sectoral certification / extension, entity not under art. 4 n.º 2
  | sectoralEstablished      -- n.º 2: art. 4 n.º 2 entity established in Portugal
  | sectoralFreeProvision    -- n.º 2: art. 4 n.º 2 entity under free provision of services
  | sectoralTransfer         -- n.º 3: transfer between entities established in Portugal
  deriving DecidableEq, Repr

/-- Source: Portaria 851/2010 [decreto] art. 10-A n.ºs 1-3 (vigor 2013-09-24). Decision period in days; the sectoral
legislation's period (if any) prevails for sectoral requests. -/
def decisionDays (r : CertRequest) (sectoralPeriod : Option Nat) : Nat :=
  match r with
  | .qualityPolicy => 90
  | .sectoralNational => sectoralPeriod.getD 60
  | .sectoralEstablished => sectoralPeriod.getD 30
  | .sectoralFreeProvision => sectoralPeriod.getD 15
  | .sectoralTransfer => sectoralPeriod.getD 30

/-- Source: Portaria 851/2010 [decreto] art. 10-A n.ºs 1, 4, 5 (vigor 2013-09-24). Tacit approval: only for n.ºs 2-3
requests, when no decision by the end of the period counted from filing with proof of payment of the fee. -/
def tacitlyApproved (r : CertRequest) (sectoralPeriod : Option Nat) (filedWithFeeProof : Date)
    (decided : Option Date) (today : Date) : Bool :=
  r != .qualityPolicy &&
  let deadline := filedWithFeeProof.addDays (decisionDays r sectoralPeriod)
  decide (deadline < today) &&
  match decided with
  | some d => decide (deadline < d)
  | none => true

theorem quality_policy_never_tacit (p : Option Nat) (f : Date) (d : Option Date) (t : Date) :
    tacitlyApproved .qualityPolicy p f d t = false := by
  simp [tacitlyApproved]

/-- Source: Portaria 851/2010 [decreto] art. 16 n.ºs 1, 2, 4, 5 (vigor 2013-09-24). Revocation outcome. A first
(non-repeated) regularisable breach gets, on request, up to 120 consecutive days; revocation then only if not
regularised in time; opposing the audit leads to revocation. Other breaches: revocation according to gravity
(judgment input). -/
def revoke (repeatOfPriorAudit regularisable requestedPeriod : Bool) (grantedDays : Nat)
    (regularisedInTime opposedAudit revokeByGravity : Bool) : Bool :=
  if !repeatOfPriorAudit && regularisable && requestedPeriod && grantedDays ≤ 120 then
    opposedAudit || !regularisedInTime
  else revokeByGravity

/-- Source: Portaria 851/2010 [decreto] art. 16 n.º 6 (vigor 2013-09-24). Lapse of the certification. -/
def certificationLapses (extinctWithoutTransfer foreignEntityLostLegality : Bool)
    (establishedInPT : Bool) (consecutiveYearsWithoutTraining : Nat) (banned : Bool) : Bool :=
  extinctWithoutTransfer || foreignEntityLostLegality ||
  (establishedInPT && 2 ≤ consecutiveYearsWithoutTraining) || banned

theorem regularised_not_revoked (g : Nat) (hg : g ≤ 120) (b : Bool) :
    revoke false true true g true false b = false := by
  simp [revoke, hg]

/-- Source: Portaria 851/2010 [decreto] art. 18 n.º 2 (vigor 2013-09-24). Number of members of the council, given the
number of ministers tutoring art. 6 n.º 3 entities and the numbers of union and employer confederations. -/
def councilSize (ministers unionConfs employerConfs : Nat) : Nat :=
  2 + 1 + 1 + 1 + 1 + ministers + 2 * unionConfs + employerConfs

/-- Source: Portaria 851/2010 [decreto] art. 18 n.º 4 (vigor 2013-09-24). Extraordinary meeting: by the president, on
his own initiative or on the initiative of two thirds of the members. -/
def meetingConvened (presidentInitiative : Bool) (initiators members : Nat) : Bool :=
  presidentInitiative || decide (3 * initiators ≥ 2 * members)

/-- Source: Portaria 851/2010 [decreto] art. 18 n.º 3 (vigor 2013-09-24). At most three independent experts. -/
def expertsOk (experts : Nat) : Bool := experts ≤ 3

end Law.Acts.Varios.P1804
