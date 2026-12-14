import Law.Common

/-!
# DL 319-A/1976 (Presidential election law): electoral offences arts. 139–153, certidões, retention

## Articles formalized (text from `data/dre.sqlite3`)
* arts. 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 153: each offence is a
  decidable predicate on a structure of facts, returning the penalty frame (`Option Frame`;
  `none` = the article does not apply).
* art. 158 (certidões within 3 days), art. 159.º-C (5-year retention of candidacy papers, then optional
  destruction of some of them).

## Modelling choices and readings
* Money is in escudos (`$00` = 1 escudo; "100$00" is `100`), prison in months ("seis meses" = 6,
  "prisão maior de dois a oito anos" = 24 to 96). The statute never says how the fine and the prison
  term are combined other than "e" (both) / "ou"; every "prisão ... e multa" is therefore both.
* `Frame.prisonMin = 0` means the article states no minimum ("prisão até seis meses"); the general
  minimum of the Código Penal of the time is NOT filled in from outside the text.
  `prisonMax = 0` means the article imposes no prison; `fineMax = 0` that it imposes no fine.
* Facts the text leaves to judgment ("injustificadamente", "dolosamente", "gravemente", "fraudulentamente")
  are `Bool` inputs. The purposive elements (to constrain or induce a vote) are `Bool` inputs too.
* Art. 150 n.º 1 says fine "de 500$00 e 20000$00": read as "a" (500 to 20000).
* Art. 150 n.º 3 ("os que se introduzirem munidos de armas") is read literally: it does not require
  that the person was unentitled or refused to leave, which n.º 2 requires.
* Art. 144 n.º 2 ("será este punido também"): read as additional to n.º 1, so it needs both the
  non-exhibition and the foreign ballots (`art144_2`); the alternative reading (foreign ballots alone)
  is `art144_2Alt` and `art144_readings_differ` shows the exact case where they differ.
* Art. 140 n.º 2 aggravates the penalty without giving any figure: `art140Aggravated` is the condition
  only; the frame returned is the n.º 1 frame.
* Art. 159.º-C: "5 anos a contar da data de tomada de posse": the period ends on the same calendar day
  five years later; destruction is allowed strictly after that day and only for the documents of
  art. 15 n.ºs 1 and 4 (the text says nothing about destroying other documents).

## Findings
None. (`overlap_139_140` shows two articles cover coercion at the polling place with frames 6 vs 96
months; the statute does not say which prevails, but ordinary rules on concurrent offences may resolve
it, so it is recorded as an observation, not as a defect.)

## Left out
Which authority issues the certidões and the consequences of missing the 3 days (art. 158) are not
stated in the article.
-/

namespace Law.Acts.DL_319_A_1976.P004

/-- A penalty frame: prison in months, fine in escudos. -/
structure Frame where
  prisonMin : Nat := 0
  prisonMax : Nat := 0
  fineMin : Nat := 0
  fineMax : Nat := 0
  deriving DecidableEq, Repr

/-- "prisão maior de dois a oito anos". -/
def prisaoMaior : Frame := { prisonMin := 24, prisonMax := 96 }

/-- Well-formed frame: minimum not above maximum. -/
def Frame.wf (f : Frame) : Prop := f.prisonMin ≤ f.prisonMax ∧ f.fineMin ≤ f.fineMax

instance (f : Frame) : Decidable f.wf := by unfold Frame.wf; infer_instance

/-- `f` is at least as severe as `g` at both ends of both scales. -/
def Frame.dominates (f g : Frame) : Prop :=
  g.prisonMin ≤ f.prisonMin ∧ g.prisonMax ≤ f.prisonMax ∧ g.fineMin ≤ f.fineMin ∧ g.fineMax ≤ f.fineMax

instance (f g : Frame) : Decidable (f.dominates g) := by unfold Frame.dominates; infer_instance

/-! ## Art. 139 -/

/-- Facts for art. 139. `distance` is in metres from the polling station (0 = inside). -/
structure Art139 where
  distance : Nat
  coercionArtificeOrAscendant : Bool
  revealsCandidacy : Bool

/-- Source: DL 319-A/1976 [decreto] art. 139 n.º 1 (vigor 1900-01-01). At the polling station or within
500 m, coercion, artifice or use of ascendancy over the elector: prison up to 6 months. -/
def art139_1 (x : Art139) : Option Frame :=
  if x.distance ≤ 500 ∧ x.coercionArtificeOrAscendant then some { prisonMax := 6 } else none

/-- Source: DL 319-A/1976 [decreto] art. 139 n.º 2 (vigor 1900-01-01). At the polling station or within
500 m, revealing which candidacy one is voting for or voted for: fine 100$00 to 1000$00. -/
def art139_2 (x : Art139) : Option Frame :=
  if x.distance ≤ 500 ∧ x.revealsCandidacy then some { fineMin := 100, fineMax := 1000 } else none

theorem art139_outside_500m (x : Art139) (h : 500 < x.distance) :
    art139_1 x = none ∧ art139_2 x = none := by
  simp [art139_1, art139_2]; omega

/-! ## Art. 140 -/

/-- Facts for art. 140. -/
structure Art140 where
  violenceOrThreat : Bool
  deceitFalseNewsOrOtherUnlawfulMeans : Bool
  /-- the aim: to constrain or induce the elector to vote for a candidacy or to abstain -/
  aimsToConstrainOrInduce : Bool
  threatWithWeapon : Bool
  violenceByMoreThanTwoPersons : Bool

/-- Source: DL 319-A/1976 [decreto] art. 140 n.º 1 (vigor 1900-01-01). Violence, threat, deceit, fraudulent
artifice, false news or other unlawful means to constrain or induce an elector to vote for a candidacy or
abstain: prisão maior (2 to 8 years). -/
def art140_1 (x : Art140) : Option Frame :=
  if (x.violenceOrThreat ∨ x.deceitFalseNewsOrOtherUnlawfulMeans) ∧ x.aimsToConstrainOrInduce
  then some prisaoMaior else none

/-- Source: DL 319-A/1976 [decreto] art. 140 n.º 2 (vigor 1900-01-01). The penalty of n.º 1 is aggravated if
the threat is made with a weapon or the violence is exercised by more than two persons (no figure given). -/
def art140Aggravated (x : Art140) : Bool :=
  (art140_1 x).isSome && (x.threatWithWeapon || x.violenceByMoreThanTwoPersons)

/-- Aggravation requires the n.º 1 offence. -/
theorem art140_aggravated_needs_offence (x : Art140) (h : art140Aggravated x = true) :
    art140_1 x ≠ none := by
  intro h0; simp [art140Aggravated, h0] at h

/-! ## Art. 141 -/

/-- Who commits art. 141. -/
inductive PublicActor
  | citizenWithPublicPower | civilServantOrAgent | ministerOfReligion | other
  deriving DecidableEq, Repr

/-- Facts for art. 141. -/
structure Art141 where
  actor : PublicActor
  /-- abusing the functions or using them in their exercise -/
  usesFunctionsToConstrainOrInduce : Bool

/-- Source: DL 319-A/1976 [decreto] art. 141 (vigor 1900-01-01). A citizen invested with public power, an official
or agent of the State or other public body, or a minister of any religion, who uses the functions to
constrain or induce electors to vote for a candidacy or abstain: prisão maior (2 to 8 years). -/
def art141 (x : Art141) : Option Frame :=
  if x.actor ≠ PublicActor.other ∧ x.usesFunctionsToConstrainOrInduce then some prisaoMaior else none

/-! ## Art. 142 -/

/-- Facts for art. 142. -/
structure Art142 where
  dismissedOrThreatened : Bool
  blockedEmploymentOrThreatened : Bool
  otherAbusiveSanctionOrThreatened : Bool
  /-- the aim: the person votes or not, because he voted or not for a candidacy, or abstained or took
  part in the campaign -/
  linkedToVoteOrCampaign : Bool
  /-- the dismissal or other abusive sanction was actually carried out -/
  sanctionCarriedOut : Bool

/-- Source: DL 319-A/1976 [decreto] art. 142 (vigor 1900-01-01). Dismissal, blocking employment or any other abusive
sanction (or threats) tied to voting or the campaign: prison up to 2 years (24 months) and fine up to 20000$00. -/
def art142 (x : Art142) : Option Frame :=
  if (x.dismissedOrThreatened ∨ x.blockedEmploymentOrThreatened ∨ x.otherAbusiveSanctionOrThreatened)
      ∧ x.linkedToVoteOrCampaign
  then some { prisonMax := 24, fineMax := 20000 } else none

/-- Source: DL 319-A/1976 [decreto] art. 142 (vigor 1900-01-01). "sem prejuízo da imediata readmissão do empregado se o
despedimento ou outra sanção abusiva tiver chegado a efectivar-se": immediate reinstatement is due
when the offence is made out and the sanction was carried out. -/
def art142ReinstatementDue (x : Art142) : Bool :=
  (art142 x).isSome && x.sanctionCarriedOut

/-! ## Art. 143 -/

/-- Facts for art. 143. -/
structure Art143 where
  /-- offering, promising or granting a job or other advantage, because of the election, to an elector
  or (by agreement with him) a third person; disguise as expenses is irrelevant -/
  offersPromisesOrGrantsAdvantage : Bool
  /-- the person is the elector who accepts such a benefit -/
  electorAcceptsBenefit : Bool

/-- Penalty: prison up to 2 years and fine 5000$00 to 50000$00. -/
def corruptionFrame : Frame := { prisonMax := 24, fineMin := 5000, fineMax := 50000 }

/-- Source: DL 319-A/1976 [decreto] art. 143 n.º 1 (vigor 1900-01-01). Offering, promising or granting a job or
advantage because of the election (even disguised as travel, food, drink or campaign expenses):
prison up to 2 years and fine 5000$00 to 50000$00. -/
def art143_1 (x : Art143) : Option Frame :=
  if x.offersPromisesOrGrantsAdvantage then some corruptionFrame else none

/-- Source: DL 319-A/1976 [decreto] art. 143 n.º 2 (vigor 1900-01-01). The elector who accepts any such benefit gets
the same penalty. -/
def art143_2 (x : Art143) : Option Frame :=
  if x.electorAcceptsBenefit then some corruptionFrame else none

/-! ## Art. 144 -/

/-- Facts for art. 144. -/
structure Art144 where
  isPresidentOfBoard : Bool
  exhibitedUrnBeforeVoting : Bool
  /-- ballots entered the urn that were not introduced by the president -/
  foreignBallotsInUrn : Bool

/-- Source: DL 319-A/1976 [decreto] art. 144 n.º 1 (vigor 1900-01-01). The president of the board who does not show
the urn to the electors before voting starts: fine 1000$00 to 10000$00. -/
def art144_1 (x : Art144) : Option Frame :=
  if x.isPresidentOfBoard ∧ ¬ x.exhibitedUrnBeforeVoting then some { fineMin := 1000, fineMax := 10000 }
  else none

/-- Source: DL 319-A/1976 [decreto] art. 144 n.º 2 (vigor 1900-01-01). If ballots not introduced by the president
enter the urn, he is "punido também" with prison up to 6 months: read as in addition to n.º 1, so it
needs the n.º 1 offence. -/
def art144_2 (x : Art144) : Option Frame :=
  if (art144_1 x).isSome ∧ x.foreignBallotsInUrn then some { prisonMax := 6 } else none

/-- Alternative reading of n.º 2: the foreign ballots suffice, even if the urn was shown. -/
def art144_2Alt (x : Art144) : Option Frame :=
  if x.isPresidentOfBoard ∧ x.foreignBallotsInUrn then some { prisonMax := 6 } else none

/-- The two readings of n.º 2 differ exactly when the president showed the urn and foreign ballots
entered anyway; in every other case they agree. -/
theorem art144_readings_differ (x : Art144) :
    art144_2 x ≠ art144_2Alt x ↔
      (x.isPresidentOfBoard = true ∧ x.exhibitedUrnBeforeVoting = true ∧ x.foreignBallotsInUrn = true) := by
  cases x with | mk a b c => cases a <;> cases b <;> cases c <;> simp [art144_2, art144_2Alt, art144_1]

/-! ## Art. 145 -/

/-- When a ballot paper is taken, relative to the election. -/
inductive Moment
  | beforeOpening | openingToCount | afterGeneralCount
  deriving DecidableEq, Repr

/-- Facts for art. 145. -/
structure Art145 where
  fraudulentlyIntroducesBallotsBeforeVoting : Bool
  fraudulentlyIntroducesBallotsAfterVotingStart : Bool
  /-- seizes the urn holding ballots collected and not yet counted -/
  seizesUrnWithUncountedBallots : Bool
  seizesOneOrMoreBallots : Bool
  seizureMoment : Moment

/-- A ballot is taken inside the window "desde a abertura da assembleia eleitoral até ao apuramento
geral da eleição". -/
def inSeizureWindow (m : Moment) : Bool := m == Moment.openingToCount

/-- Source: DL 319-A/1976 [decreto] art. 145 (vigor 1900-01-01). Fraudulently putting ballots in the urn before or after
voting starts, seizing the urn with uncounted ballots, or seizing any ballot between the opening of the
assembly and the general count: prisão maior (2 to 8 years). -/
def art145 (x : Art145) : Option Frame :=
  if x.fraudulentlyIntroducesBallotsBeforeVoting ∨ x.fraudulentlyIntroducesBallotsAfterVotingStart
      ∨ x.seizesUrnWithUncountedBallots
      ∨ (x.seizesOneOrMoreBallots ∧ inSeizureWindow x.seizureMoment)
  then some prisaoMaior else none

/-- A ballot seizure before the assembly opens or after the general count is not covered by the third
limb (it can only be caught by the other limbs). -/
theorem art145_seizure_outside_window (x : Art145)
    (h1 : x.fraudulentlyIntroducesBallotsBeforeVoting = false)
    (h2 : x.fraudulentlyIntroducesBallotsAfterVotingStart = false)
    (h3 : x.seizesUrnWithUncountedBallots = false) (h4 : x.seizureMoment ≠ Moment.openingToCount) :
    art145 x = none := by
  simp [art145, inSeizureWindow, h1, h2, h3]
  intro _ ; simpa using h4

/-! ## Art. 146 -/

/-- The kind of body the offender belongs to. -/
inductive Body
  | pollingBoard | districtOrGeneralCountAssembly | none
  deriving DecidableEq, Repr

/-- Facts for art. 146. -/
structure Art146 where
  body : Body
  /-- all acts below are required to be done "dolosamente" (n.º 1) -/
  intentional : Bool
  dischargeMarkOnNonVoterOrConsents : Bool
  noDischargeMarkOnVoter : Bool
  swapsCandidacyReadingBallots : Bool
  subtractsOrAddsVotes : Bool
  otherwiseFalsifiesElection : Bool

/-- At least one of the prohibited acts of n.º 1. -/
def art146Act (x : Art146) : Bool :=
  x.dischargeMarkOnNonVoterOrConsents || x.noDischargeMarkOnVoter || x.swapsCandidacyReadingBallots
    || x.subtractsOrAddsVotes || x.otherwiseFalsifiesElection

/-- Source: DL 319-A/1976 [decreto] art. 146 n.º 1 (vigor 1900-01-01). A polling-board member who intentionally marks
discharge on an elector who did not vote (or consents), omits it on one who voted, swaps the candidacy
read, subtracts or adds votes, or otherwise falsifies the election: prisão maior (2 to 8 years). -/
def art146_1 (x : Art146) : Option Frame :=
  if x.body = Body.pollingBoard ∧ x.intentional ∧ art146Act x then some prisaoMaior else none

/-- Source: DL 319-A/1976 [decreto] art. 146 n.º 2 (vigor 1900-01-01). The same penalties for a member of the
district or general count assembly who commits any act of n.º 1. -/
def art146_2 (x : Art146) : Option Frame :=
  if x.body = Body.districtOrGeneralCountAssembly ∧ x.intentional ∧ art146Act x
  then some prisaoMaior else none

/-! ## Art. 147 -/

/-- Facts for art. 147. -/
structure Art147 where
  /-- stops a candidacy delegate entering or leaving a polling station, or tries in any way to oppose the
  exercise of their powers -/
  obstructsDelegate : Bool
  offenderIsPresidentOfBoard : Bool

/-- Source: DL 319-A/1976 [decreto] art. 147 n.º 1 (vigor 1900-01-01). Obstructing a candidacy delegate: prison 6
months to 2 years. -/
def art147_1 (x : Art147) : Option Frame :=
  if x.obstructsDelegate then some { prisonMin := 6, prisonMax := 24 } else none

/-- Source: DL 319-A/1976 [decreto] art. 147 n.º 2 (vigor 1900-01-01). If the offender is the president of the board:
prisão maior (2 to 8 years). -/
def art147_2 (x : Art147) : Option Frame :=
  if x.obstructsDelegate ∧ x.offenderIsPresidentOfBoard then some prisaoMaior else none

/-- The president's frame replaces the general one and is strictly heavier; its minimum equals the
maximum of n.º 1 (24 months), so the two frames touch at exactly 24 months. -/
theorem art147_president_heavier :
    (Frame.dominates prisaoMaior { prisonMin := 6, prisonMax := 24 }) ∧
    prisaoMaior.prisonMin = 24 := by
  decide

/-! ## Art. 148 -/

/-- Source: DL 319-A/1976 [decreto] art. 148 (vigor 1900-01-01). The president of the polling or election board who
unjustifiedly refuses to receive a complaint, protest or counter-protest: prison up to 1 year and fine
1000$00 to 5000$00. -/
def art148 (isPresident refuses justified : Bool) : Option Frame :=
  if isPresident ∧ refuses ∧ ¬ justified then some { prisonMax := 12, fineMin := 1000, fineMax := 5000 }
  else none

/-! ## Art. 149 -/

/-- Source: DL 319-A/1976 [decreto] art. 149 (vigor 1900-01-01). A candidate, mandatário, district representative or
candidacy delegate who seriously disturbs the regular running of the election operations: prison up
to 1 year and fine 100$00 to 10000$00. -/
def art149 (isCandidateOrRepresentative seriouslyDisturbs : Bool) : Option Frame :=
  if isCandidateOrRepresentative ∧ seriouslyDisturbs then
    some { prisonMax := 12, fineMin := 100, fineMax := 10000 }
  else none

/-! ## Art. 150 -/

/-- Facts for art. 150. -/
structure Art150 where
  disturbsWithInsultsThreatsOrViolence : Bool
  causesTumult : Bool
  entersDuringOperationsWithoutRight : Bool
  refusesToLeaveAfterSummons : Bool
  entersArmed : Bool

/-- Source: DL 319-A/1976 [decreto] art. 150 n.º 1 (vigor 1900-01-01). Disturbing the regular running of a polling
station with insults, threats or violence causing tumult: prison up to 2 years and fine 500$00 to
20000$00 (text: "500$00 e 20000$00", read as "a"). -/
def art150_1 (x : Art150) : Option Frame :=
  if x.disturbsWithInsultsThreatsOrViolence ∧ x.causesTumult
  then some { prisonMax := 24, fineMin := 500, fineMax := 20000 } else none

/-- Source: DL 319-A/1976 [decreto] art. 150 n.º 2 (vigor 1900-01-01). Entering a polling station during the operations
without the right to and refusing to leave after being summoned by the president: fine 500$00 to
5000$00. -/
def art150_2 (x : Art150) : Option Frame :=
  if x.entersDuringOperationsWithoutRight ∧ x.refusesToLeaveAfterSummons
  then some { fineMin := 500, fineMax := 5000 } else none

/-- Source: DL 319-A/1976 [decreto] art. 150 n.º 3 (vigor 1900-01-01). Entering the stations armed: the fine of n.º 2,
aggravated by prison up to 3 months (read literally: no need to refuse to leave); the arms are seized
whatever the penalty. -/
def art150_3 (x : Art150) : Option Frame :=
  if x.entersArmed then some { prisonMax := 3, fineMin := 500, fineMax := 5000 } else none

/-- Weapons are seized immediately whenever n.º 3 applies. -/
def art150_3Seizure (x : Art150) : Bool := x.entersArmed

/-- n.º 3 is always heavier than n.º 2 (same fine, plus prison). -/
theorem art150_3_dominates_2 :
    Frame.dominates { prisonMax := 3, fineMin := 500, fineMax := 5000 } { fineMin := 500, fineMax := 5000 } := by
  decide

/-! ## Art. 151 -/

/-- Source: DL 319-A/1976 [decreto] art. 151 (vigor 1900-01-01). When the armed force has been requisitioned in the cases
of art. 85 n.º 3 and its commander unjustifiedly fails to appear: prison up to 1 year. -/
def art151 (requisitionedUnderArt85_3 commanderFailsToAppear justified : Bool) : Option Frame :=
  if requisitionedUnderArt85_3 ∧ commanderFailsToAppear ∧ ¬ justified then some { prisonMax := 12 }
  else none

/-! ## Art. 153 -/

/-- Documents of the election covered by art. 153. -/
structure Art153 where
  actsOnDocument : Bool
  /-- document is an electoral roll, ballot, minutes of a polling or count assembly, or any other
  document concerning the election -/
  isElectionDocument : Bool
  /-- spoils, replaces, suppresses, destroys or falsely composes it -/
  tampers : Bool

/-- Source: DL 319-A/1976 [decreto] art. 153 (vigor 1900-01-01). Tampering with, replacing, suppressing, destroying
or falsely composing electoral rolls, ballots, minutes or other election documents: prisão maior (2 to
8 years). -/
def art153 (x : Art153) : Option Frame :=
  if x.actsOnDocument ∧ x.isElectionDocument ∧ x.tampers then some prisaoMaior else none

/-! ## Observations across the batch -/

/-- A single act can satisfy both art. 139 n.º 1 (at the polling place) and art. 140 n.º 1 (violence to
induce an elector) with maxima of 6 and 96 months. The statute does not say which prevails. -/
theorem overlap_139_140 :
    ∃ a b, art139_1 a = some { prisonMax := 6 } ∧ art140_1 b = some prisaoMaior := by
  refine ⟨⟨0, true, false⟩, ⟨true, false, true, false, false⟩, ?_, ?_⟩ <;> decide

/-- Every frame in the batch is well formed. -/
theorem frames_wf :
    prisaoMaior.wf ∧ corruptionFrame.wf ∧
    ({ prisonMax := 6 } : Frame).wf ∧ ({ fineMin := 100, fineMax := 1000 } : Frame).wf ∧
    ({ prisonMax := 24, fineMax := 20000 } : Frame).wf ∧
    ({ prisonMin := 6, prisonMax := 24 } : Frame).wf ∧
    ({ prisonMax := 24, fineMin := 500, fineMax := 20000 } : Frame).wf := by
  decide

/-! ## Art. 158: certidões -/

/-- Which certificates art. 158 makes obligatory. -/
inductive CertKind
  | forCandidacyFiling | districtOrGeneralCount | other
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 158 (vigor 1985-11-27). Certificates for the candidacy filing and the
district and general count must be issued, on request of any interested person. -/
def certMandatory (k : CertKind) : Bool := k != CertKind.other

/-- Source: DL 319-A/1976 [decreto] art. 158 (vigor 1985-11-27). The certificate must be issued within 3 days; the
text does not say 3 days from what, so the request date is taken: `daysTaken` since the request. -/
def certOnTime (k : CertKind) (daysTaken : Nat) : Bool := !certMandatory k || decide (daysTaken ≤ 3)

/-- Compliance with the deadline is only required of the two listed kinds. -/
theorem cert_other_never_late (d : Nat) : certOnTime CertKind.other d = true := by
  simp [certOnTime, certMandatory]

/-! ## Art. 159.º-C: retention of candidacy papers -/

/-- Source: DL 319-A/1976 [decreto] art. 159-C n.º 1 (vigor 1985-11-27). All candidacy papers must be kept for 5 years
from the date the elected candidate takes office; this is the last day of the retention period. -/
def retentionEnd (posse : Law.Date) : Law.Date := ⟨posse.y + 5, posse.m, posse.d⟩

/-- Source: DL 319-A/1976 [decreto] art. 159-C n.º 1 (vigor 1985-11-27). Candidacy papers must still be kept on `today`. -/
def mustKeep (posse today : Law.Date) : Bool := decide (today ≤ retentionEnd posse)

/-- Source: DL 319-A/1976 [decreto] art. 159-C n.º 2 (vigor 1985-11-27). After the period, the documentation on the
elements of art. 15 n.ºs 1 and 4 may be destroyed (`relatesToArt15n1n4`); nothing is said about
other papers. -/
def mayDestroy (posse today : Law.Date) (relatesToArt15n1n4 : Bool) : Bool :=
  !mustKeep posse today && relatesToArt15n1n4

/-- Destruction is never allowed while the retention period runs, and after it only for the art. 15
n.ºs 1 and 4 documents. -/
theorem destroy_iff (posse today : Law.Date) (r : Bool) :
    mayDestroy posse today r = true ↔ retentionEnd posse < today ∧ r = true := by
  simp [mayDestroy, mustKeep, Law.Date.instLE, Law.Date.instLT] <;> omega

end Law.Acts.DL_319_A_1976.P004
