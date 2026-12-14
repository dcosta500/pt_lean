import Law.Common

/-!
# LO 1/2001 (Lei Eleitoral das Autarquias Locais), arts. 169 to 192: electoral offences

## Articles formalized (LO 1/2001 [anexo])
arts. 169, 170 (n.º 1 and 2), 171, 172, 173, 174 (n.º 1 and 2), 175 (n.º 1 and the n.º 2 exception), 176, 177 (n.º 1 and 2),
178, 179, 180 (a, b, c), 181, 182, 183, 184, 185, 186, 187 (n.º 1 and 2), 188, 189, 190, 191, 192.

## Modelling choices and readings
* Every offence is a function from Boolean facts (the elements of the offence, as the article lists them) to the
  sentencing frame (`Option Frame`): `none` means the article does not punish the facts, `some f` that it does, with frame `f`.
* A `Frame` has an optional prison bound (in months) and an optional fine bound (in days of multa). The statute says
  "pena de prisão ... ou pena de multa": the two are alternatives, so a sentence is one `Sanction`, either prison or multa.
* "até N" is read as a range `0 .. N` (the statute gives no lower bound; the general minimum of the Código Penal is not
  imported). "de A a B" is `A .. B`. "não inferior a N dias" is `N ..` with no upper bound in this text.
* Art. 171 says "pena de prisão de 2 anos ou a pena de multa de 240 dias" without "até". The literal reading is a fixed
  sentence (24 months exactly, 240 days exactly); the alternative is the "até" reading used by arts. 169, 172 and others.
  The definition keeps the literal reading; `art171_literal_vs_ceiling` shows exactly what differs.
* Art. 185 applies only "se pena mais grave lhe não couber por força de outra disposição legal"; this is the Boolean input
  `heavierPenaltyElsewhere`. Art. 186's civil consequences (nullity of the sanction, automatic readmission on dismissal) are returned
  as `Art186Effects`.
* Art. 177 n.º 2 and art. 180: the 50 m distance is a number of metres (`≤ 50`, non-strict as "até 50 m").
* Persons (employee of the post, member of the mesa, agente de autoridade, ...) are Boolean inputs; judgments such as
  "sem causa justificativa", "abusivamente", "fraudulentamente", "gravemente" are Boolean inputs, not decided here.
* Art. 179 and art. 180 a) lists are limbs: any one of them suffices.

## Findings
None. Overlaps noted by theorems (`art177_overlap`, `art171_literal_vs_ceiling`) depend on readings and are not claimed as defects.

## Left out
Concurrence of offences, the Código Penal general part (attempt, minimum lengths, conversion of days of multa), and the
accessory penalties of other articles of the Lei.
-/

namespace Law.Acts.LO_1_2001.P034

/-- Bounds on a sentence length; `hi = none` means no upper bound stated in the text. -/
structure Bounds where
  lo : Nat
  hi : Option Nat
  deriving DecidableEq, Repr

/-- `n` lies within the bounds. -/
def Bounds.admits (b : Bounds) (n : Nat) : Bool :=
  match b.hi with
  | none => b.lo ≤ n
  | some h => b.lo ≤ n && n ≤ h

/-- Bounds are consistent (lower not above upper). -/
def Bounds.wf (b : Bounds) : Bool :=
  match b.hi with
  | none => true
  | some h => b.lo ≤ h

/-- "até N". -/
def upTo (n : Nat) : Bounds := ⟨0, some n⟩
/-- "de A a B". -/
def between (a b : Nat) : Bounds := ⟨a, some b⟩
/-- "não inferior a N". -/
def atLeast (n : Nat) : Bounds := ⟨n, none⟩

/-- A sentencing frame: prison in months and/or multa in days, as alternatives. -/
structure Frame where
  prison : Option Bounds
  multa : Option Bounds
  deriving DecidableEq, Repr

/-- A concrete sanction: months of prison or days of multa. -/
inductive Sanction
  | prison (months : Nat)
  | multa (days : Nat)
  deriving DecidableEq, Repr

/-- The frame permits this sanction. -/
def Frame.admits (f : Frame) : Sanction → Bool
  | .prison m => match f.prison with | none => false | some b => b.admits m
  | .multa d => match f.multa with | none => false | some b => b.admits d

/-- Both bounds of the frame are consistent. -/
def Frame.wf (f : Frame) : Bool :=
  (match f.prison with | none => true | some b => b.wf) && (match f.multa with | none => true | some b => b.wf)

/-- Prison up to `m` months or multa up to `d` days. -/
def upToFrame (m d : Nat) : Frame := ⟨some (upTo m), some (upTo d)⟩

/-- The frame applies only when the offence holds. -/
def when' (b : Bool) (f : Frame) : Option Frame := if b then some f else none

/-- Source: LO 1/2001 [anexo] art. 169 (vigor 1900-01-01). False declarations on the legal conditions for accepting candidacies: prison up to 1 year or multa up to 120 days. -/
def art169 (falseDeclarationOnCandidacyConditions : Bool) : Option Frame :=
  when' falseDeclarationOnCandidacyConditions (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 170 n.º 1 (vigor 2020-08-22). Accepting candidacy on more than one list for the same local body: prison up to 1 year or multa up to 120 days. -/
def art170n1 (listsAccepted : Nat) : Option Frame :=
  when' (2 ≤ listsAccepted) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 170 n.º 2 (vigor 2020-08-22). Agreeing to propose more than one citizens' list for the same body: multa up to 30 days only. -/
def art170n2 (citizenListsProposed : Nat) : Option Frame :=
  when' (2 ≤ citizenListsProposed) ⟨none, some (upTo 30)⟩

/-- Source: LO 1/2001 [anexo] art. 171 (vigor 1900-01-01). Coercing a citizen not to run or to withdraw (violence, threat of violence or grave harm, or threat of job loss); literal reading: prison of 2 years or multa of 240 days. -/
def art171 (violence threatViolenceOrGraveHarm threatJobLoss constrainsNotToRunOrToWithdraw : Bool) : Option Frame :=
  when' ((violence || threatViolenceOrGraveHarm || threatJobLoss) && constrainsNotToRunOrToWithdraw)
    ⟨some (between 24 24), some (between 240 240)⟩

/-- Source: LO 1/2001 [anexo] art. 172 (vigor 1900-01-01). Breach, in office, of the legal duties of neutrality or impartiality: prison up to 2 years or multa up to 240 days. -/
def art172 (inOffice dutyBreached : Bool) : Option Frame :=
  when' (inOffice && dutyBreached) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 173 (vigor 1900-01-01). Using a party, coalition or group name, acronym or symbol during the campaign to harm or insult: prison up to 1 year or multa up to 120 days. -/
def art173 (duringCampaign intentToHarmOrInsult usesNameSigleOrSymbol : Bool) : Option Frame :=
  when' (duringCampaign && intentToHarmOrInsult && usesNameSigleOrSymbol) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 174 n.º 1 (vigor 1900-01-01). Gravely disturbing a meeting, rally, demonstration or propaganda parade by violence or tumult: prison up to 1 year or multa up to 120 days. -/
def art174n1 (byViolenceOrTumult gravelyDisturbs : Bool) : Option Frame :=
  when' (byViolenceOrTumult && gravelyDisturbs) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 174 n.º 2 (vigor 1900-01-01). Preventing the holding or continuation of such an event in the same manner: prison up to 2 years or multa up to 240 days. -/
def art174n2 (byViolenceOrTumult preventsHoldingOrContinuation : Bool) : Option Frame :=
  when' (byViolenceOrTumult && preventsHoldingOrContinuation) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 175 n.º 1 and n.º 2 (vigor 1900-01-01). Stealing, destroying, defacing or covering electoral propaganda material: prison up to 1 year or multa up to 120 days; not punished if the material was put up on a home or establishment without the agent's consent. -/
def art175 (damagesOrCoversPropaganda affixedWithoutConsentOfOccupier : Bool) : Option Frame :=
  when' (damagesOrCoversPropaganda && !affixedWithoutConsentOfOccupier) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 176 (vigor 1900-01-01). Postal employee diverting, retaining or not delivering circulars, posters or propaganda: prison 6 months to 3 years or multa 60 to 360 days. -/
def art176 (postalEmployee divertsRetainsOrNotDelivers : Bool) : Option Frame :=
  when' (postalEmployee && divertsRetainsOrNotDelivers) ⟨some (between 6 36), some (between 60 360)⟩

/-- Source: LO 1/2001 [anexo] art. 177 n.º 1 (vigor 1900-01-01). Electoral propaganda on voting day or the day before, by any means: multa of not less than 100 days (no prison). -/
def art177n1 (propagandaOnVotingDayOrDayBefore : Bool) : Option Frame :=
  when' propagandaOnVotingDayOrDayBefore ⟨none, some (atLeast 100)⟩

/-- Source: LO 1/2001 [anexo] art. 177 n.º 2 (vigor 1900-01-01). Propaganda on voting day inside the polling place or within 50 m: prison up to 6 months or multa of not less than 60 days. -/
def art177n2 (onVotingDay : Bool) (distanceToPollingPlaceMetres : Nat) (insidePollingPlace : Bool) : Option Frame :=
  when' (onVotingDay && (insidePollingPlace || distanceToPollingPlaceMetres ≤ 50))
    ⟨some (upTo 6), some (atLeast 60)⟩

/-- Source: LO 1/2001 [anexo] art. 178 (vigor 1900-01-01). Taking, retaining or blocking distribution of ballots so they miss their legal deadline: prison 6 months to 3 years or multa of not less than 60 days. -/
def art178 (subtractsRetainsOrBlocksBallots : Bool) : Option Frame :=
  when' subtractsRetainsOrBlocksBallots ⟨some (between 6 36), some (atLeast 60)⟩

/-- Source: LO 1/2001 [anexo] art. 179 (vigor 1900-01-01). Electoral fraud, limbs a) impersonating a voter, b) multiple voting or any act leading to a false count, c) falsifying count, publication or official minutes: prison up to 2 years or multa up to 240 days. -/
def art179 (impersonatesVoter votesMoreThanOnceOrFalsifiesCount falsifiesResultPublicationOrMinutes : Bool) : Option Frame :=
  when' (impersonatesVoter || votesMoreThanOnceOrFalsifiesCount || falsifiesResultPublicationOrMinutes) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 180 a) (vigor 1900-01-01). At a polling place or within 50 m, using coercion, fraud or ascendancy to learn a voter's vote: prison up to 1 year or multa up to 120 days. -/
def art180a (distanceMetres : Nat) (coercesOrDeceivesOrUsesAscendancyToLearnVote : Bool) : Option Frame :=
  when' (distanceMetres ≤ 50 && coercesOrDeceivesOrUsesAscendancyToLearnVote) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 180 b) (vigor 1900-01-01). At a polling place or within 50 m, revealing how one voted or will vote: multa up to 60 days. -/
def art180b (distanceMetres : Nat) (revealsOwnVote : Bool) : Option Frame :=
  when' (distanceMetres ≤ 50 && revealsOwnVote) ⟨none, some (upTo 60)⟩

/-- Source: LO 1/2001 [anexo] art. 180 c) (vigor 1900-01-01). At a polling place or within 50 m, telling another how a voter voted: multa up to 60 days. -/
def art180c (distanceMetres : Nat) (revealsAnotherVote : Bool) : Option Frame :=
  when' (distanceMetres ≤ 50 && revealsAnotherVote) ⟨none, some (upTo 60)⟩

/-- Source: LO 1/2001 [anexo] art. 181 (vigor 1900-01-01). Polling-board member helping admit someone without the right to vote there, or helping exclude someone who has it: prison up to 2 years or multa up to 240 days. -/
def art181 (boardMember contributesToWrongfulAdmission contributesToWrongfulExclusion : Bool) : Option Frame :=
  when' (boardMember && (contributesToWrongfulAdmission || contributesToWrongfulExclusion)) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 182 (vigor 1900-01-01). Head of a service or business operating on voting day refusing staff time off enough to vote: prison up to 1 year or multa up to 120 days. -/
def art182 (responsibleForOperatingServiceOrBusiness refusesSufficientTimeToVote : Bool) : Option Frame :=
  when' (responsibleForOperatingServiceOrBusiness && refusesSufficientTimeToVote) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 183 (vigor 1900-01-01). Authority agent abusively, on voting day, removing or holding a voter away from home so as not to vote: prison up to 2 years or multa up to 240 days. -/
def art183 (authorityAgent abusively onVotingDay removesOrHoldsVoterToPreventVote : Bool) : Option Frame :=
  when' (authorityAgent && abusively && onVotingDay && removesOrHoldsVoterToPreventVote) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 184 (vigor 1900-01-01). Public-power holder, public official or minister of religion abusing office to coerce or induce voters: prison up to 2 years or multa up to 240 days. -/
def art184 (publicPowerHolderOrOfficialOrMinisterOfReligion abusesOffice toCoerceOrInduceVote : Bool) : Option Frame :=
  when' (publicPowerHolderOrOfficialOrMinisterOfReligion && abusesOffice && toCoerceOrInduceVote) (upToFrame 24 240)

/-- Source: LO 1/2001 [anexo] art. 185 (vigor 1900-01-01). Coercing a voter by violence or threat to vote, not to vote or to vote a certain way: prison up to 5 years (no multa), only if no heavier penalty applies under another provision. -/
def art185 (violenceOrThreat coercesVoter heavierPenaltyElsewhere : Bool) : Option Frame :=
  when' (violenceOrThreat && coercesVoter && !heavierPenaltyElsewhere) ⟨some (upTo 60), none⟩

/-- Civil effects added by art. 186: the sanction is null, and a dismissal is followed by automatic readmission. -/
structure Art186Effects where
  sanctionNull : Bool
  automaticReadmission : Bool
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 186 (vigor 1900-01-01). Applying or threatening job sanctions, or blocking employment, over voting or campaigning: prison up to 2 years or multa up to 240 days, plus nullity of the sanction and automatic readmission if a dismissal took place. -/
def art186 (appliesOrThreatensEmploymentSanction forElectoralReason dismissalTookEffect : Bool) :
    Option (Frame × Art186Effects) :=
  if appliesOrThreatensEmploymentSanction && forElectoralReason then
    some (upToFrame 24 240, ⟨true, dismissalTookEffect⟩)
  else none

/-- Source: LO 1/2001 [anexo] art. 187 n.º 1 (vigor 1900-01-01). Fraudulently leading a voter to vote, preventing or steering the vote, or buying or selling a vote: prison up to 1 year or multa up to 120 days. -/
def art187n1 (fraudulentlyInducesOrPreventsOrSteersVote buysOrSellsVote : Bool) : Option Frame :=
  when' (fraudulentlyInducesOrPreventsOrSteersVote || buysOrSellsVote) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 187 n.º 2 (vigor 1900-01-01). A voter accepting a benefit from the sale of his vote: the same penalties as n.º 1. -/
def art187n2 (voterAcceptsBenefitForVote : Bool) : Option Frame :=
  when' voterAcceptsBenefitForVote (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 188 (vigor 1900-01-01). Person appointed to a polling board or counting assembly who, without justified cause, does not take up, does not perform or abandons the duty: prison up to 1 year or multa up to 120 days. -/
def art188 (appointed noJustifiedCause doesNotTakeUpOrPerformOrAbandons : Bool) : Option Frame :=
  when' (appointed && noJustifiedCause && doesNotTakeUpOrPerformOrAbandons) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 189 (vigor 1900-01-01). Polling-board chair not showing the ballot box to the voters: prison up to 1 year or multa up to 120 days. -/
def art189 (boardChair doesNotShowBallotBox : Bool) : Option Frame :=
  when' (boardChair && doesNotShowBallotBox) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 190 (vigor 1900-01-01). Companion of a voter with notorious illness or physical disability who does not faithfully ensure the expression or secrecy of the vote: prison up to 1 year or multa up to 120 days. -/
def art190 (accompaniesVoterWithNotoriousDisability doesNotEnsureFidelityOrSecrecy : Bool) : Option Frame :=
  when' (accompaniesVoterWithNotoriousDisability && doesNotEnsureFidelityOrSecrecy) (upToFrame 12 120)

/-- Source: LO 1/2001 [anexo] art. 191 (vigor 1900-01-01). Fraudulently inserting a ballot before or after voting, seizing the ballot box with uncounted ballots, or seizing any ballot between opening and general count: prison up to 3 years or multa up to 360 days. -/
def art191 (fraudulentlyInsertsBallot seizesBoxWithUncountedBallots seizesBallotsBetweenOpeningAndGeneralCount : Bool) : Option Frame :=
  when' (fraudulentlyInsertsBallot || seizesBoxWithUncountedBallots || seizesBallotsBetweenOpeningAndGeneralCount)
    (upToFrame 36 360)

/-- Source: LO 1/2001 [anexo] art. 192 (vigor 1900-01-01). Polling or counting board member falsifying the election (discharge notes, misreading ballots, adding or removing votes, any falsification): prison up to 2 years or multa up to 240 days. -/
def art192 (boardMember falsifiesElection : Bool) : Option Frame :=
  when' (boardMember && falsifiesElection) (upToFrame 24 240)

/-! ## Theorems -/

/-- Every frame defined in this batch is well formed. -/
theorem frames_wf :
    [upToFrame 12 120, upToFrame 24 240, upToFrame 36 360, upToFrame 12 120,
     (⟨none, some (upTo 30)⟩ : Frame), ⟨some (between 24 24), some (between 240 240)⟩,
     ⟨some (between 6 36), some (between 60 360)⟩, ⟨none, some (atLeast 100)⟩,
     ⟨some (upTo 6), some (atLeast 60)⟩, ⟨some (between 6 36), some (atLeast 60)⟩,
     ⟨none, some (upTo 60)⟩, ⟨some (upTo 60), none⟩].all Frame.wf = true := by decide

/-- Art. 174: preventing the event (n.º 2) is punished at least as heavily as disturbing it (n.º 1): every sanction n.º 1 admits, n.º 2 admits. -/
theorem art174_n2_dominates (s : Sanction) :
    (upToFrame 12 120).admits s = true → (upToFrame 24 240).admits s = true := by
  cases s <;> simp [upToFrame, Frame.admits, upTo, Bounds.admits] <;> omega

/-- Art. 174: the converse fails: n.º 2 admits 24 months, n.º 1 does not. -/
theorem art174_n1_strictly_lighter :
    (upToFrame 24 240).admits (.prison 24) = true ∧ (upToFrame 12 120).admits (.prison 24) = false := by decide

/-- Art. 187 n.º 2: the voter who accepts the benefit faces the same frame as the briber, for all inputs. -/
theorem art187_n2_same_frame (a b : Bool) (c : Bool) :
    (art187n2 c = art187n1 a b) ∨ c = false ∨ (a = false ∧ b = false) := by
  cases a <;> cases b <;> cases c <;> simp [art187n2, art187n1, when']

/-- Art. 175 n.º 2: propaganda affixed without the occupier's consent is never punished under n.º 1. -/
theorem art175_exception (d : Bool) : art175 d true = none := by
  cases d <;> simp [art175, when']

/-- Art. 185: the only offence of the batch without a multa alternative and with the highest prison ceiling (60 months). -/
theorem art185_no_fine_highest_prison :
    (art185 true true false = some ⟨some (upTo 60), none⟩) ∧
    (∀ f, art185 true true false = some f → f.admits (.multa 1) = false) ∧
    (upToFrame 36 360).admits (.prison 60) = false := by
  refine ⟨by decide, ?_, by decide⟩
  intro f h
  simp [art185, when'] at h
  subst h; rfl

/-- Art. 185: it gives way to a heavier penalty elsewhere. -/
theorem art185_subsidiary (v c : Bool) : art185 v c true = none := by
  cases v <;> cases c <;> simp [art185, when']

/-- Art. 177 n.º 2 and 180: the 50 m limit is inclusive (50 m inside, 51 m outside). -/
theorem art177n2_boundary :
    (art177n2 true 50 false).isSome = true ∧ (art177n2 true 51 false).isSome = false := by decide

/-- Art. 177: propaganda on voting day within 50 m of the polling place falls under both n.º 1 and n.º 2, whose frames differ
(n.º 1: multa at least 100 days, no prison; n.º 2: prison up to 6 months, or multa at least 60 days). Whether n.º 2 displaces n.º 1
is a reading question; if both applied, a 60-day fine would be admitted by n.º 2 but not by n.º 1. -/
theorem art177_overlap :
    (art177n1 true).isSome = true ∧ (art177n2 true 10 false).isSome = true ∧
    ((art177n2 true 10 false).map (·.admits (.multa 60)) = some true) ∧
    ((art177n1 true).map (·.admits (.multa 60)) = some false) := by decide

/-- Art. 171: the literal fixed-sentence reading and the "até" ceiling reading give different answers at 23 months and at 100 days. -/
theorem art171_literal_vs_ceiling :
    ((art171 true false false true).map (·.admits (.prison 23)) = some false) ∧
    ((upToFrame 24 240).admits (.prison 23) = true) ∧
    ((art171 true false false true).map (·.admits (.multa 100)) = some false) ∧
    ((upToFrame 24 240).admits (.multa 100) = true) ∧
    ((art171 true false false true).map (·.admits (.prison 24)) = some true) := by decide

/-- Art. 171 requires both a means and the constraining result; neither alone is punished. -/
theorem art171_needs_both :
    art171 false false false true = none ∧ art171 true true true false = none := by decide

/-- Art. 176 and 178: the lower bound of 6 months excludes short prison, but 176 permits a multa of 60 days while 178 allows any
multa from 60 days up (no ceiling in the text). -/
theorem art176_vs_178_fine_ceiling :
    (art176 true true).map (·.admits (.multa 361)) = some false ∧
    (art178 true).map (·.admits (.multa 361)) = some true := by decide

/-- Art. 186: when a dismissal took effect, readmission is automatic; the nullity of the sanction is unconditional on that. -/
theorem art186_effects (d : Bool) :
    (art186 true true d).map (·.2) = some ⟨true, d⟩ := by
  simp [art186]

/-- Art. 180: b) and c) never admit prison; only a) does. -/
theorem art180_prison_only_a :
    (art180a 0 true).map (·.admits (.prison 12)) = some true ∧
    (art180b 0 true).map (·.admits (.prison 1)) = some false ∧
    (art180c 0 true).map (·.admits (.prison 1)) = some false := by decide

/-- Art. 170: accepting one list alone is no offence; two is the threshold. -/
theorem art170_threshold :
    art170n1 1 = none ∧ (art170n1 2).isSome = true ∧ art170n2 1 = none ∧ (art170n2 2).isSome = true := by decide

end Law.Acts.LO_1_2001.P034
