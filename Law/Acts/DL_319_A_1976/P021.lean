import Law.Common
import Law.CRP.Presidente

/-!
# Decreto-Lei n.º 319-A/76 (decreto), batch 021 — presidential election: eligibility, candidacies, polling stations

## Formalized
* art. 4.º: passive electoral capacity (elector, Portuguese of origin, "maiores de 35 anos"); civil servants need
  no authorisation.
* art. 12.º, art. 32.º: single election day; abroad, voting on the day before (8 h – 19 h) and on election day
  (8 h – national closing hour); assemblies meet at 8 h.
* arts. 14.º, 17.º, 18.º, 20.º, 21.º, 23.º, 25.º, 28.º: candidacy filing and litigation deadlines (hours).
* art. 29.º: withdrawal of candidacy (72 h before; after the first vote, top two until 18 h of the 2nd day,
  then the others in vote order until 12 h of the 3rd day).
* arts. 31.º, 34.º, 35.º, 35.º-A, 38.º, 39.º, 42.º, 43.º: polling assemblies, sections, mobile early-voting desks,
  composition of the desk, excuses, designation chain, constitution, voter rolls, working materials.
* art. 41.º-A: immunity of candidacy delegates from detention.
* arts. 56.º, 60.º, 64.º: poster spaces, cost of media / venues, telephone installation.

## Modelling choices and readings
* Day deadlines: `Int` day offsets with election day = 0 (day before = −1). "Até ao N.º dia anterior" and
  "até N dias antes" both read as `day ≤ −N`.
* Hour deadlines: `Int` hours after a stated trigger instant. For art. 29.º, hours are counted from 00:00 of the
  election day (n.º 1) or of the first-vote day (n.ºs 3–4).
* Judgment calls are `Bool` inputs: "sensivelmente superior a 1000/500" (arts. 31.º n.º 2, 35.º-A n.º 3), "motivo de
  força maior ou justa causa" (art. 35.º n.º 4), regularity of a withdrawal declaration.
* art. 4.º "maiores de 35 anos": read as in `Law.CRP.Presidente.eligibleAge` (completed years ≥ 35);
  `art4_age_matches_crp` shows the two agree.
* art. 35.º n.º 5 a) "idade superior a 65 anos": literal reading, completed years > 65, or exactly 65 and at least
  one day past the birthday (input `pastBirthday`).
* art. 12.º n.º 3: the national closing hour is a parameter (`closingHour`), not stated in this batch.
* art. 41.º-A n.º 1: "superior a três anos" = maximum prison strictly above 36 months; both conditions cumulative.

## Notes (not findings)
* arts. 14.º and 28.º (DB vigor 1900-01-01) name the Supremo Tribunal de Justiça as the court of candidacies, while
  art. 29.º n.º 1 (vigor 2011-12-01) sends withdrawals to the president of the Tribunal Constitucional. The
  STJ wording is the unconsolidated original text in the DB; recorded as a DB artefact, not as a finding.
* art. 56.º n.º 1 (spaces 72 h before the campaign, i.e. by day −17 with art. 44.º n.º 1) and n.º 2 (one space per
  candidacy) fall on the same day as the airtime lot (`Law.Eleicoes.PresidenteRegioes.prAirtimeLot`), when the
  litigation chain may still be open; the number of spaces is therefore an input.
* art. 42.º n.º 1 still refers to the "comissão administrativa municipal"; kept as text.

## Theorems
`art4_age_matches_crp`, `abroad_two_day_window`, `withdrawal_runoff_before_edital`, `designation_chain_fits`,
`spaces_before_campaign`, `venue_price_quarter`.

## Findings
None.
-/

namespace Law.Acts.DL_319_A_1976.P021

/-! ### Art. 4.º — eligibility -/

/-- Source: DL 319-A/1976 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Eligible for President: elector, Portuguese of origin, "maiores de 35 anos" (completed years ≥ 35). -/
def eligible (eleitor portuguesOrigem : Bool) (ageYears : Nat) : Prop :=
  eleitor = true ∧ portuguesOrigem = true ∧ 35 ≤ ageYears

/-- Source: DL 319-A/1976 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Public-sector employees need no authorisation to run. -/
def needsAuthorisation (_funcionarioPublico : Bool) : Bool := false

theorem art4_age_matches_crp (a : Nat) :
    eligible true true a ↔ Law.CRP.Presidente.eligibleAge a := by
  unfold eligible Law.CRP.Presidente.eligibleAge; simp

/-! ### Arts. 12.º and 32.º — election day and hours -/

/-- Where the polling assembly sits. -/
inductive Place | national | abroad
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 12 n.ºs 1-3 (vigor 2010-12-20). Voting is open at day `d` (−1 or 0) and hour `h`: nationally only on day 0 (from 8 h to `closingHour`); abroad day −1 from 8 h to 19 h and day 0 from 8 h to `closingHour`. -/
def votingOpen (closingHour : Nat) (p : Place) (d : Int) (h : Nat) : Prop :=
  match p with
  | .national => d = 0 ∧ 8 ≤ h ∧ h < closingHour
  | .abroad => (d = -1 ∧ 8 ≤ h ∧ h < 19) ∨ (d = 0 ∧ 8 ≤ h ∧ h < closingHour)

/-- Source: DL 319-A/1976 [decreto] art. 32 n.ºs 1-2 (vigor 2000-08-29). Assemblies meet at 8 h on election day (abroad: also at 8 h on the day before, per art. 12.º n.ºs 2-3). -/
def meetingStart (p : Place) : List (Int × Nat) :=
  match p with
  | .national => [(0, 8)]
  | .abroad => [(-1, 8), (0, 8)]

/-- Abroad, voting spans two days and covers every national voting slot. -/
theorem abroad_two_day_window (c : Nat) (d : Int) (h : Nat) :
    votingOpen c .national d h → votingOpen c .abroad d h := by
  intro hv; exact Or.inr hv

/-! ### Candidacies: arts. 14.º, 17.º, 18.º, 20.º, 21.º, 23.º, 25.º, 28.º -/

/-- Source: DL 319-A/1976 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Filing day (election = day 0) on time iff "até trinta dias antes". -/
def filingOnTime (day : Int) : Prop := day ≤ -30

/-- Source: DL 319-A/1976 [decreto] art. 14 n.º 2 (vigor 1900-01-01). After the filing deadline the president posts the list of candidates' names (no deadline stated); `true` = the posting is due. -/
def namesEditalDue (filingPeriodOver : Bool) : Bool := filingPeriodOver

/-- Source: DL 319-A/1976 [decreto] art. 17 (vigor 1900-01-01). Verification of regularity, authenticity and eligibility within the 3 days (72 h) after the filing deadline. -/
def verificationOnTime (hoursAfterDeadline : Nat) : Prop := hoursAfterDeadline ≤ 72

/-- Source: DL 319-A/1976 [decreto] art. 18 (vigor 1900-01-01). Procedural irregularity: immediate notice; the agent must cure within 24 h of notification. -/
def cureOnTime (irregular : Bool) (hoursAfterNotice : Nat) : Prop :=
  irregular = true → hoursAfterNotice ≤ 24

/-- Source: DL 319-A/1976 [decreto] art. 20 n.ºs 1-2 (vigor 1900-01-01). Complaint to the judge-president by candidate or agent within 24 h of notice; decision within 24 h. -/
def complaintOnTime (byCandidateOrAgent : Bool) (hoursAfterNotice : Nat) : Prop :=
  byCandidateOrAgent = true ∧ hoursAfterNotice ≤ 24

/-- Source: DL 319-A/1976 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The judge-president decides the complaint within 24 h. -/
def complaintDecisionOnTime (hoursAfterComplaint : Nat) : Prop := hoursAfterComplaint ≤ 24

/-- Source: DL 319-A/1976 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The full list of admitted candidacies is posted when there are no complaints or all have been decided. -/
def admittedListDue (pendingComplaints : Nat) : Bool := pendingComplaints == 0

/-- Source: DL 319-A/1976 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The ballot-order lot is drawn within the 24 h following the art. 14.º n.º 1 deadline. -/
def lotOnTime (hoursAfterDeadline : Nat) : Prop := hoursAfterDeadline ≤ 24

/-- Source: DL 319-A/1976 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The lot does not admit a candidacy: its position counts only if not definitively rejected. -/
def lotPositionEffective (definitivelyRejected : Bool) : Bool := !definitivelyRejected

/-- Source: DL 319-A/1976 [decreto] art. 23 n.ºs 1-2 (vigor 1900-01-01). Admitted candidacies: posted immediately; municipalities and consulates publish by edital, and SGMAI on the Internet, within 2 days. -/
def publicationOnTime (daysAfterReceipt : Nat) : Prop := daysAfterReceipt ≤ 2

/-- Source: DL 319-A/1976 [decreto] art. 23 n.º 3 (vigor 1900-01-01). On election day (day 0) the candidacies are posted again at and inside each polling assembly. -/
def republicationDay : Int := 0

/-- Source: DL 319-A/1976 [decreto] art. 25 n.ºs 1-2 (vigor 1900-01-01). Appeal to the plenary against final decisions: within 24 h of the art. 20.º n.º 3 posting. -/
def appealOnTime (finalDecision : Bool) (hoursAfterPosting : Nat) : Prop :=
  finalDecision = true ∧ hoursAfterPosting ≤ 24

/-- Source: DL 319-A/1976 [decreto] art. 28 (vigor 1900-01-01). The plenary decides definitively within 24 h. -/
def plenaryDecisionOnTime (hours : Nat) : Prop := hours ≤ 24

/-! ### Art. 29.º — withdrawal -/

/-- Source: DL 319-A/1976 [decreto] art. 29 n.º 1 (vigor 2011-12-01). Withdrawal before the first vote: written, notarised signature, filed with the TC president, at hour `h` (from 00:00 of election day) ≤ −72. -/
def withdrawalValid (written notarised toTCPresident : Bool) (h : Int) : Prop :=
  written = true ∧ notarised = true ∧ toTCPresident = true ∧ h ≤ -72

/-- Source: DL 319-A/1976 [decreto] art. 29 n.º 2 (vigor 2011-12-01). A regular declaration is posted at once and notified to the CNE. -/
def withdrawalPostedAndNotified (regular : Bool) : Bool := regular

/-- Source: DL 319-A/1976 [decreto] art. 29 n.º 3 (vigor 2011-12-01). After the first vote, one of the two most-voted may withdraw until 18 h of the 2nd day (hours from 00:00 of the first-vote day). -/
def topTwoWithdrawalOnTime (h : Nat) : Prop := h ≤ 2 * 24 + 18

/-- Source: DL 319-A/1976 [decreto] art. 29 n.º 4 (vigor 2011-12-01). If one of the top two withdrew, the others are called in vote order and must report any withdrawal until 12 h of the 3rd day. -/
def calledCandidateDeadline (topTwoWithdrew : Bool) : Option Nat :=
  if topTwoWithdrew then some (3 * 24 + 12) else none

/-- Source: DL 319-A/1976 [decreto] art. 113-A n.º 2 (vigor 2018-08-18). Edital of the candidates provisionally admitted to the second vote by 18 h of the third day after the vote (hours from 00:00 of the vote day). -/
def runoffEditalDeadline : Nat := 3 * 24 + 18

/-- The art. 29.º n.º 4 call closes 6 h before the art. 113.º-A n.º 2 edital deadline, and after the n.º 3 window. -/
theorem withdrawal_runoff_before_edital :
    calledCandidateDeadline true = some (runoffEditalDeadline - 6) ∧
    ∀ h, topTwoWithdrawalOnTime h → h < 3 * 24 + 12 := by
  refine ⟨by decide, ?_⟩
  intro h hh; unfold topTwoWithdrawalOnTime at hh; omega

/-! ### Arts. 31.º, 34.º — assemblies and editais -/

/-- Source: DL 319-A/1976 [decreto] art. 31 n.ºs 1-2 (vigor 2020-11-12). One assembly per parish; splitting into sections is required when electors are "sensivelmente superior a 1000" (judgment input). -/
def mustSplit (sensivelmenteAcima1000 : Bool) : Bool := sensivelmenteAcima1000

/-- Source: DL 319-A/1976 [decreto] art. 31 n.º 3 (vigor 2020-11-12). The mayor decides split requests by the 35th day before the election. -/
def splitDecisionOnTime (day : Int) : Prop := day ≤ -35

/-- Who appeals the split decision. -/
inductive SplitAppellant | juntaFreguesia (x : Unit) | electors (n : Nat)

/-- Source: DL 319-A/1976 [decreto] art. 31 n.º 4 (vigor 2020-11-12). Appeal within 2 days by the parish council or at least 10 electors; the comarca court decides definitively within 2 days. -/
def splitAppealOnTime (a : SplitAppellant) (daysAfterDecision : Nat) : Prop :=
  (match a with
    | .juntaFreguesia _ => True
    | .electors n => 10 ≤ n) ∧ daysAfterDecision ≤ 2

/-- Source: DL 319-A/1976 [decreto] art. 34 n.ºs 1-3 (vigor 2000-08-29). Editais on day, hour and place of assemblies by the 15th day before (abroad: by the president of the registration committee); on split/annexation they also list who votes where. -/
def assemblyEditalOnTime (day : Int) : Prop := day ≤ -15

/-- Source: DL 319-A/1976 [decreto] art. 34 n.º 2 (vigor 2000-08-29). Competent authority for the assembly editais. -/
def editalAuthority : Place → String
  | .national => "presidente da câmara municipal"
  | .abroad => "presidente da comissão recenseadora"

/-! ### Art. 35.º — desks -/

/-- Source: DL 319-A/1976 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Desk: president, substitute, three vogais (secretary + two escrutinadores). -/
def deskSize : Nat := 1 + 1 + 3

/-- Source: DL 319-A/1976 [decreto] art. 35 n.º 3 (vigor 1900-01-01). A member must read and write Portuguese and belong to the assembly, unless appointed under art. 38.º n.º 2. -/
def canBeMember (readsWritesPT inAssembly appointedUnder38n2 : Bool) : Bool :=
  readsWritesPT && (inAssembly || appointedUnder38n2)

/-- Source: DL 319-A/1976 [decreto] art. 35 n.º 5 a) (vigor 1900-01-01). "Idade superior a 65 anos": more than 65 completed years, or 65 and past the birthday. -/
def over65 (ageYears : Nat) (pastBirthday : Bool) : Bool :=
  decide (65 < ageYears) || (ageYears == 65 && pastBirthday)

/-- Justifying grounds of art. 35.º n.º 5. -/
structure Excuse where
  ageYears : Nat
  pastBirthday : Bool
  illnessCertifiedByHealthDelegate : Bool
  movedToOtherMunicipalityCertified : Bool
  abroadProven : Bool
  urgentWorkCertifiedBySuperior : Bool

/-- Source: DL 319-A/1976 [decreto] art. 35 n.º 5 (vigor 1900-01-01). Any of the grounds a)–e) justifies the impediment. -/
def justified (e : Excuse) : Bool :=
  over65 e.ageYears e.pastBirthday || e.illnessCertifiedByHealthDelegate ||
    e.movedToOtherMunicipalityCertified || e.abroadProven || e.urgentWorkCertifiedBySuperior

/-- Source: DL 319-A/1976 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Service is compulsory save force majeure or just cause (judgment input; the n.º 5 grounds count as just cause). -/
def serviceCompulsory (forcaMaiorOuJustaCausa : Bool) (e : Excuse) : Bool :=
  !(forcaMaiorOuJustaCausa || justified e)

/-- Source: DL 319-A/1976 [decreto] art. 35 n.ºs 6-7 (vigor 1900-01-01). Invocation, where possible, until 3 days before (day ≤ −3), to the mayor, who replaces the member at once. -/
def excuseInvokedOnTime (couldInvoke : Bool) (day : Int) : Prop :=
  couldInvoke = true → day ≤ -3

/-! ### Art. 35.º-A — mobile early-voting desks -/

/-- Source: DL 319-A/1976 [decreto] art. 35-A n.º 1 (vigor 2020-11-12). At least one mobile early-voting desk per municipality (continent and autonomous regions). -/
def minMobileDesks (municipalities : Nat) : Nat := municipalities

/-- Source: DL 319-A/1976 [decreto] art. 35-A n.º 2 (vigor 2020-11-12). The mayor may dispense a desk with no elector registered by the end of the legal period. -/
def mayDispense (registered : Nat) : Bool := registered == 0

/-- Source: DL 319-A/1976 [decreto] art. 35-A n.º 3 (vigor 2020-11-12). Split allowed when registrations are "sensivelmente superior a 500", within 24 h of the SGMAI communication. -/
def maySplitMobile (sensivelmenteAcima500 : Bool) (hoursAfterCommunication : Nat) : Prop :=
  sensivelmenteAcima500 = true ∧ hoursAfterCommunication ≤ 24

/-! ### Art. 38.º — designation of desk members -/

/-- Source: DL 319-A/1976 [decreto] art. 38 n.º 1 (vigor 2020-11-12). Designation by the mayor by the 22nd day before the election. -/
def designationOnTime (day : Int) : Prop := day ≤ -22

/-- Source: DL 319-A/1976 [decreto] art. 38 n.º 3 (vigor 2020-11-12). Edital within 48 h (2 days) of designation; any elector may complain in the 2 following days. -/
def designationEditalOnTime (designation edital : Int) : Prop := designation ≤ edital ∧ edital ≤ designation + 2

/-- Source: DL 319-A/1976 [decreto] art. 38 n.º 3 (vigor 2020-11-12). Complaint window: the two days after the edital, on the ground of breach of legal requisites. -/
def complaintWindow (edital day : Int) (groundRequisites : Bool) : Prop :=
  groundRequisites = true ∧ edital < day ∧ day ≤ edital + 2

/-- Source: DL 319-A/1976 [decreto] art. 38 n.º 4 (vigor 2020-11-12). Decision within 24 h (1 day); if upheld, new designation by lot at the town hall. -/
def designationComplaintDecided (complaint decision : Int) : Prop := complaint ≤ decision ∧ decision ≤ complaint + 1

/-- Source: DL 319-A/1976 [decreto] art. 38 n.º 5 (vigor 2020-11-12). Alvará of appointment by the 12th day before (communication dispensed abroad, n.º 8). -/
def alvaraOnTime (day : Int) : Prop := day ≤ -12

/-- Source: DL 319-A/1976 [decreto] art. 38 n.ºs 6-8 (vigor 2020-11-12). Abroad, the mayor's powers pass to the president of the registration committee and no communication to parishes is due. -/
def communicationToParishesDue : Place → Bool
  | .national => true
  | .abroad => false

/-- Source: DL 319-A/1976 [decreto] art. 38 n.ºs 9-10 (vigor 2020-11-12). Mobile desks: n.º 2 appointments from any parish of the municipality; edital at the town hall; more than one desk allowed for art. 35.º-A n.º 3. -/
def mobileAppointmentPool (sameMunicipality : Bool) : Bool := sameMunicipality

/-- If every step uses its full period, designation (−22), edital (+2), complaint (+2), decision (+1) end on day −17,
five days before the alvará deadline (−12). -/
theorem designation_chain_fits (d e c k : Int) (hd : designationOnTime d) (he : designationEditalOnTime d e)
    (hc : complaintWindow e c true) (hk : designationComplaintDecided c k) :
    k ≤ -17 ∧ alvaraOnTime k := by
  unfold designationOnTime designationEditalOnTime complaintWindow designationComplaintDecided alvaraOnTime at *
  omega

/-! ### Art. 39.º — constitution of the desk -/

/-- Source: DL 319-A/1976 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Constitution before the meeting hour or elsewhere voids all acts and the election. -/
def constitutionNull (hour meetingHour : Nat) (sameplace : Bool) : Bool :=
  decide (hour < meetingHour) || !sameplace

/-- Source: DL 319-A/1976 [decreto] art. 39 n.ºs 2-3 (vigor 1900-01-01). Members must be present one hour before operations start. -/
def memberArrivalDeadline (startHour : Nat) : Nat := startHour - 1

/-! ### Art. 41.º-A — delegates -/

/-- Source: DL 319-A/1976 [decreto] art. 41-A n.º 1 (vigor 1900-01-01). A delegate may be detained during the assembly only for a crime with maximum prison > 3 years and in flagrante delicto. -/
def delegateDetainable (assemblyRunning : Bool) (maxPrisonMonths : Nat) (flagrante : Bool) : Bool :=
  !assemblyRunning || (decide (36 < maxPrisonMonths) && flagrante)

/-- Source: DL 319-A/1976 [decreto] art. 41-A n.º 2 (vigor 1900-01-01). Delegates enjoy the art. 40.º-A right (work exemption). -/
def delegateHasWorkExemption : Bool := true

/-! ### Arts. 42.º, 43.º — rolls and materials -/

/-- Source: DL 319-A/1976 [decreto] art. 42 n.ºs 1-3 (vigor 2020-11-12). Two copies of the rolls (only the section's pages when split) obtained at the latest 2 days before. -/
def rollCopiesOnTime (copies : Nat) (day : Int) : Prop := copies = 2 ∧ day ≤ -2

/-- Source: DL 319-A/1976 [decreto] art. 42 n.º 4 (vigor 2020-11-12). Dematerialised rolls allowed only abroad and if technically suitable. -/
def digitalRollsAllowed (p : Place) (technicallyOk : Bool) : Bool := p == .abroad && technicallyOk

/-- Source: DL 319-A/1976 [decreto] art. 43 n.ºs 1-2 (vigor 2018-08-18). Minutes book, forms, ballots and braille matrices delivered by the mayor until 3 days before. -/
def materialsOnTime (day : Int) : Prop := day ≤ -3

/-! ### Arts. 56.º, 60.º, 64.º — campaign means -/

/-- Source: DL 319-A/1976 [decreto] art. 44 n.º 1 (vigor 1995-04-27). The campaign starts on the 14th day before the election. -/
def campaignStartDay : Int := -14

/-- Source: DL 319-A/1976 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Poster spaces set up by the parish councils until 72 h (3 days) before the campaign starts. -/
def spacesOnTime (day : Int) : Prop := day ≤ campaignStartDay - 3

/-- Source: DL 319-A/1976 [decreto] art. 56 n.º 2 (vigor 1900-01-01). As many reserved spaces as candidacies. -/
def spacesRequired (candidacies : Nat) : Nat := candidacies

theorem spaces_before_campaign (d : Int) : spacesOnTime d ↔ d ≤ -17 := by
  unfold spacesOnTime campaignStartDay; omega

/-- Source: DL 319-A/1976 [decreto] art. 60 n.º 1 (vigor 2026-07-24). Use of radio, TV, press and public buildings is free for candidacies. -/
def mediaUseFree : Bool := true

/-- Source: DL 319-A/1976 [decreto] art. 60 n.ºs 2-3 (vigor 2026-07-24). Compensation tables homologated by the 6th day before the campaign opens; the arbitral commission has SGMAI + IGF + one per station. -/
def tablesHomologatedOnTime (day : Int) : Prop := day ≤ campaignStartDay - 6

/-- Source: DL 319-A/1976 [decreto] art. 60 n.º 3 (vigor 2026-07-24). Size of the arbitral commission for `stations` stations. -/
def commissionSize (stations : Nat) : Nat := 2 + stations

/-- Source: DL 319-A/1976 [decreto] art. 60 n.ºs 5-6 (vigor 2026-07-24). The venue price must not exceed a quarter of a full house at a normal show, and is uniform across candidacies (prices in cents). -/
def venuePriceOk (price capacity ticket : Nat) (pricesForOthers : List Nat) : Prop :=
  4 * price ≤ capacity * ticket ∧ ∀ q ∈ pricesForOthers, q = price

theorem venue_price_quarter (cap t : Nat) : venuePriceOk (cap * t / 4) cap t [] ∧
    ¬ venuePriceOk (cap * t / 4 + 1) cap t [] := by
  unfold venuePriceOk; constructor
  · simp; omega
  · simp; omega

/-- Source: DL 319-A/1976 [decreto] art. 64 n.ºs 1-2 (vigor 1900-01-01). One telephone per district seat; requestable from the decree marking the election; installed within 8 days of the request. -/
def phoneInstalledOnTime (decreeDay requestDay installDay : Int) : Prop :=
  decreeDay ≤ requestDay ∧ requestDay ≤ installDay ∧ installDay ≤ requestDay + 8

/-- Source: DL 319-A/1976 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Phones due to a candidacy. -/
def phonesDue (districtSeats : Nat) : Nat := districtSeats

end Law.Acts.DL_319_A_1976.P021
