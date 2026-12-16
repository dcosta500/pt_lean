import Law.Common

/-!
# Lei 147/1999 (LPCJP — children and young people at risk), batch 014

## Articles formalized ([anexo])
88 (reserved character of the process: who may consult, destruction of commission files),
92 (urgent judicial procedure: 48-hour provisional decision), 98 (commission decision: 8-day period,
agreement or referral to court), 105 (procedural initiative), 108 (social information 8 days / social
report 30 days), 109 (instruction ≤ 4 months), 112 (conference for a negotiated decision: who is
convoked), 114 (judicial debate: 10-day written pleadings, when there is no debate at revision),
120 (majority vote, order of voting), 123 (appeals: appealable decisions, standing, 30-day decision),
124 (appeal pleadings 10 days, suspensive effect).

## Modelling choices and readings
* "com idade superior a 12 anos" / "com mais de 12 anos" (arts. 105, 112, 114; also art. 5 f)) read as
  completed years `> 12`; the input is the age in completed years.
* Day periods are counted as calendar days with `Date.addDays`; hours (art. 92) as elapsed hours;
  months / years with local `addMonths` / `addYears` that keep the day of the month (no normalisation of
  31st / 29 February — immaterial for the comparisons proven here).
* Judgment calls (maturity in art. 88 n.º 4, authorisation by the judge / president, "interesse
  legítimo", "manifestamente improváveis", relevance of other persons in art. 112, the court's own choice
  of the effect of an appeal in art. 124 n.º 2) are `Bool` inputs.
* Art. 88 n.º 6: "maioridade" taken as 18, from the act's own definition in art. 5 a) (read from the DB).
  The extended ages are those of art. 63 n.º 1 d) (continuation requested, 21) and n.º 2 (education /
  training, 25), as art. 88 n.º 6 itself states.
* Art. 88 n.ºs 6 and 9 both fix a destruction date for a commission file archived under art. 21 n.º 2 c);
  we read them cumulatively: the file is destroyed at the earlier date (once destroyed, the other duty is
  moot). `n6_earlier_than_n9_late_archive` / `n9_earlier_than_n6_young_child` show both orders occur.
* Art. 120: the court has three members (art. 115, read from the DB); votes are binary (apply / not
  apply the proposed decision). Equal ages among the social judges: order not stated; we keep the input
  order.
* Art. 114 n.º 5 b): "medida de colocação" = art. 35 n.º 3 (e), f), and g) in its second and third cases).

## Notes (not findings)
* Art. 92 n.º 1 lets the court apply "qualquer uma das medidas previstas no artigo 35.º" provisionally, but
  art. 37 n.º 1 (cautelar measures "nos termos previstos no n.º 1 do artigo 92.º") limits these to a)–f)
  and art. 35 n.º 2 bars g) from being cautelar. The special rule resolves it; `art92_literal_admits_g`
  shows only the literal gap; `art92Allowed` encodes the harmonised reading.
* Art. 105 n.º 2 cites "alínea g) do artigo 11.º" (the letter is in art. 11 n.º 1); harmless slip. It also
  lets a child over 12 request court intervention, while art. 11 n.º 1 g) names only parents, legal
  representative and de facto guardians as requesters; read as art. 105 n.º 2 widening the standing
  (`child_standing_only_via_art105`).
* Art. 123 n.º 2 gives standing to appeal to "a criança ou o jovem" with no age floor, unlike the
  "mais de 12 anos" of arts. 105, 112 and 114 (`appeal_standing_no_age_floor`). Different provisions; noted.
* Art. 88 n.º 6 governs only commission files; judicial files have no destruction rule here.
* Art. 108 n.º 3 is revoked.

## Findings
None.

## Left out
Content of art. 92 n.º 2 (inquiries, police assistance, daytime entry into homes: powers, not a
decidable condition), the identity secrecy of art. 88 n.º 8 beyond the no-notification rule (it refers
to CC art. 1985 and Lei 143/2015 arts. 4–5), the content of agreements under arts. 55–57 (art. 98 n.º 3).
-/

namespace Law.Acts.Lei_147_1999.P014

open Law

/-! ## Calendar helpers -/

/-- Same day of the month, `n` years later (no normalisation). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Same day of the month, `n` months later (no normalisation). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let z := t.m - 1 + n
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-! ## Art. 88 — reserved process -/

/-- Source: Lei 147/1999 [anexo] art. 5 a) (vigor 1900-01-01). Majority age implicit in "criança ou jovem — a pessoa com menos de 18 anos". -/
def majorityAge : Nat := 18

/-- Who asks to consult the process. -/
inductive Requester where
  | commissionMember (intervenes : Bool)
  | parent
  | legalRepresentative
  | deFactoGuardian
  | childOrYoung
  | legitimateInterest
  | other
  deriving DecidableEq, Repr

/-- How the consultation is made. -/
inductive Mode where
  | personal
  | viaLawyer
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 88 n.º 5 (vigor 1900-01-01). Third party with legitimate interest: only if authorised by despacho of the commission president or judge. -/
def thirdPartyMayConsult (legitInterest authorised : Bool) : Bool :=
  legitInterest && authorised

/-- Source: Lei 147/1999 [anexo] art. 88 n.ºs 1-5 (vigor 1900-01-01). May `r` consult the (reserved) process in mode `m`? `authorised` = despacho of the judge / commission president (n.º 4 taking maturity into account, n.º 5); `legitInterest` = manifested legitimate interest. -/
def mayConsult (r : Requester) (m : Mode) (authorised legitInterest : Bool) : Bool :=
  match r with
  | .commissionMember true => true                                          -- n.º 2, first part
  | .commissionMember false => thirdPartyMayConsult legitInterest authorised -- n.º 2 → n.ºs 1 and 5
  | .parent | .legalRepresentative | .deFactoGuardian => true               -- n.º 3
  | .childOrYoung =>                                                         -- n.º 4
      match m with
      | .viaLawyer => true
      | .personal => authorised
  | .legitimateInterest => thirdPartyMayConsult legitInterest authorised    -- n.º 5
  | .other => false                                                         -- n.º 1

/-- A child may always consult through a lawyer, but personally only with authorisation. -/
theorem child_personal_needs_authorisation (li : Bool) :
    mayConsult .childOrYoung .viaLawyer false li = true ∧
    mayConsult .childOrYoung .personal false li = false := by
  simp [mayConsult]

/-- A non-intervening commission member is in the same position as any third party. -/
theorem nonintervening_member_as_third_party (m : Mode) (a li : Bool) :
    mayConsult (.commissionMember false) m a li = mayConsult .legitimateInterest m a li := by
  rfl

/-- Grounds for a commission file's extended retention (art. 63 n.º 1 d) / n.º 2). -/
inductive Retention where
  | standard
  | continuationArt63_1d
  | trainingArt63_2
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 88 n.º 6 (vigor 1900-01-01). Age at which a commission file is destroyed: majority, or 21 / 25 in the cases of art. 63 n.º 1 d) / n.º 2. -/
def destructionAge : Retention → Nat
  | .standard => majorityAge
  | .continuationArt63_1d => 21
  | .trainingArt63_2 => 25

/-- Source: Lei 147/1999 [anexo] art. 88 n.º 9 (vigor 1900-01-01). File archived under art. 21 n.º 2 c) (liminary archiving): destroyed two years after archiving. -/
def liminaryDestruction (archived : Date) : Date := addYears archived 2

/-- Source: Lei 147/1999 [anexo] art. 88 n.ºs 6 and 9 (vigor 1900-01-01). Destruction date of a commission file; under n.º 9 the earlier of the two dates (cumulative reading). -/
def destructionDate (birth : Date) (ret : Retention) (liminaryArchive : Option Date) : Date :=
  let byAge := addYears birth (destructionAge ret)
  match liminaryArchive with
  | none => byAge
  | some a =>
      let n9 := liminaryDestruction a
      if n9 < byAge then n9 else byAge

/-- Source: Lei 147/1999 [anexo] art. 88 n.º 7 (vigor 1900-01-01). Sensitive data collected under art. 13-A n.º 1 is destroyed on archiving because the danger is not proven or no longer subsists. -/
def sensitiveDataDestroyedOnArchive (archived dangerNotProvenOrCeased : Bool) : Bool :=
  archived && dangerNotProvenOrCeased

/-- Source: Lei 147/1999 [anexo] art. 88 n.º 8 (vigor 1900-01-01). After the decision applying measure art. 35 n.º 1 g) becomes final, the biological parents are not notified of later steps, unless a special provision says otherwise. -/
def notifyBiologicalParents (measureG afterFinalDecision specialProvision : Bool) : Bool :=
  !(measureG && afterFinalDecision) || specialProvision

/-- Retention ages are strictly increasing with the ground. -/
theorem destruction_ages_ordered :
    destructionAge .standard < destructionAge .continuationArt63_1d ∧
    destructionAge .continuationArt63_1d < destructionAge .trainingArt63_2 := by
  decide

/-- Archived at 17 (liminary): n.º 6 (majority) comes before n.º 9 (two years). -/
theorem n6_earlier_than_n9_late_archive :
    addYears ⟨2000, 1, 1⟩ (destructionAge .standard) < liminaryDestruction ⟨2017, 6, 1⟩ := by
  decide

/-- Archived at 3: n.º 9 brings destruction forward by many years. -/
theorem n9_earlier_than_n6_young_child :
    liminaryDestruction ⟨2003, 6, 1⟩ < addYears ⟨2000, 1, 1⟩ (destructionAge .standard) := by
  decide

/-- The cumulative reading never keeps a file beyond the age limit of n.º 6. -/
theorem destruction_never_after_age_limit (b : Date) (r : Retention) (o : Option Date) :
    destructionDate b r o ≤ addYears b (destructionAge r) := by
  unfold destructionDate
  cases o with
  | none => exact Nat.le_refl _
  | some a =>
    simp only
    split
    · exact Nat.le_of_lt (by assumption)
    · exact Nat.le_refl _

/-! ## Art. 92 — urgent judicial procedure -/

/-- Measures of art. 35 n.º 1. -/
inductive Measure where
  | a | b | c | d | e | f
  | g (placement : Bool)  -- `false`: person selected for adoption; `true`: foster family or institution
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 92 n.º 1 (vigor 2015-10-01). Provisional decision due within 48 hours of the MP's request. -/
def provisionalDecisionHours : Nat := 48

/-- Source: Lei 147/1999 [anexo] art. 92 n.º 1 (vigor 2015-10-01). Is the provisional decision timely (`hoursElapsed` since the MP's request)? -/
def provisionalTimely (hoursElapsed : Nat) : Bool := hoursElapsed ≤ provisionalDecisionHours

/-- Source: Lei 147/1999 [anexo] art. 92 n.º 1 (vigor 2015-10-01). Literal text: "qualquer uma das medidas previstas no artigo 35.º". -/
def art92Literal (_ : Measure) : Bool := true

/-- Source: Lei 147/1999 [anexo] art. 37 n.º 1 (vigor 2015-10-01). Cautelar measures under art. 92 n.º 1: only art. 35 n.º 1 a) to f). -/
def art37Cautelar : Measure → Bool
  | .g _ => false
  | _ => true

/-- Source: Lei 147/1999 [anexo] art. 92 n.º 1 (vigor 2015-10-01). Harmonised reading: a provisional measure must be one of art. 35 allowed as cautelar by art. 37 n.º 1. -/
def art92Allowed (m : Measure) : Bool := art92Literal m && art37Cautelar m

theorem art92_literal_admits_g (p : Bool) :
    art92Literal (.g p) = true ∧ art92Allowed (.g p) = false := by
  simp [art92Literal, art92Allowed, art37Cautelar]

/-! ## Art. 98 — commission decision -/

/-- Source: Lei 147/1999 [anexo] art. 98 n.º 2 (vigor 2015-10-01). Maximum period the persons of arts. 9 and 10 may ask for before consenting / not opposing. -/
def consentPeriodMaxDays : Nat := 8

/-- Source: Lei 147/1999 [anexo] art. 98 n.º 2 (vigor 2015-10-01). Is a requested period admissible? -/
def consentPeriodOk (requested : Nat) : Bool := requested ≤ consentPeriodMaxDays

inductive CommissionOutcome where
  | archive
  | writtenAgreement      -- n.º 3, arts. 55-57
  | judicialIntervention  -- n.º 4 → art. 11 n.º 1 d)
  | noMeasure
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 98 n.ºs 1, 3, 4 (vigor 2015-10-01). Outcome of the restricted commission's deliberation. -/
def commissionOutcome (dangerConfirmedAndSubsists agreement situationPersists : Bool) :
    CommissionOutcome :=
  if !dangerConfirmedAndSubsists then .archive
  else if agreement then .writtenAgreement
  else if situationPersists then .judicialIntervention
  else .noMeasure

/-! ## Art. 105 — procedural initiative -/

inductive Party where
  | mp | parent | legalRepresentative | deFactoGuardian | child (age : Nat) | other
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 105 n.ºs 1-2 (vigor 2015-10-01). May `p` start judicial proceedings? Others than the MP only in the case of art. 11 n.º 1 g). -/
def mayInitiate (p : Party) (art11gCase : Bool) : Bool :=
  match p with
  | .mp => true
  | .parent | .legalRepresentative | .deFactoGuardian => art11gCase
  | .child age => art11gCase && decide (age > 12)
  | .other => false

/-- Source: Lei 147/1999 [anexo] art. 11 n.º 1 g) (vigor 2015-10-01). Requesters named there: parents, legal representative, de facto guardians (six months without commission decision). -/
def art11gRequester : Party → Bool
  | .parent | .legalRepresentative | .deFactoGuardian => true
  | _ => false

/-- Source: Lei 147/1999 [anexo] art. 11 n.º 1 g) (vigor 2015-10-01). Six months after the commission learned of the situation without any decision. -/
def art11gCase (known today : Date) (decisionTaken : Bool) : Bool :=
  !decisionTaken && decide (addMonths known 6 ≤ today)

theorem child_standing_only_via_art105 :
    mayInitiate (.child 13) true = true ∧ art11gRequester (.child 13) = false := by
  decide

/-! ## Art. 108 / 109 — evidence and duration of instruction -/

inductive SocialEvidence where
  | information | report
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 108 n.º 2 (vigor 2015-10-01). Days for the teams of art. 59 n.º 3 to deliver: information 8, report 30. -/
def socialEvidenceDays : SocialEvidence → Nat
  | .information => 8
  | .report => 30

/-- Source: Lei 147/1999 [anexo] art. 108 n.º 2 (vigor 2015-10-01). Delivery deadline from the judge's request. -/
def socialEvidenceDue (requested : Date) (k : SocialEvidence) : Date :=
  requested.addDays (socialEvidenceDays k)

/-- Source: Lei 147/1999 [anexo] art. 109 (vigor 1900-01-01). Instruction may not exceed four months: last admissible date. -/
def instructionDeadline (start : Date) : Date := addMonths start 4

/-- Source: Lei 147/1999 [anexo] art. 109 (vigor 1900-01-01). Is the instruction still within its time limit on `today`? -/
def instructionWithinLimit (start today : Date) : Bool := decide (today ≤ instructionDeadline start)

/-- A 30-day social report requested late in instruction can overrun the four-month limit. -/
theorem report_can_overrun_instruction :
    instructionDeadline ⟨2025, 1, 10⟩ < socialEvidenceDue ⟨2025, 5, 1⟩ .report ∧
    instructionWithinLimit ⟨2025, 1, 10⟩ ⟨2025, 5, 1⟩ = true := by
  decide

/-! ## Art. 112 / 114 — conference and judicial debate -/

/-- Source: Lei 147/1999 [anexo] art. 112 (vigor 1900-01-01). Is `p` convoked to the conference? Others only if the judge deems their presence relevant. -/
def convokedToConference (p : Party) (deemedRelevant : Bool) : Bool :=
  match p with
  | .mp | .parent | .legalRepresentative | .deFactoGuardian => true
  | .child age => decide (age > 12)
  | .other => deemedRelevant

/-- Source: Lei 147/1999 [anexo] art. 114 n.º 1 (vigor 2015-10-01). Days to plead in writing and offer evidence. -/
def pleadingDays : Nat := 10

/-- Source: Lei 147/1999 [anexo] art. 114 n.º 1 (vigor 2015-10-01). Persons notified to plead (same circle as art. 112 minus third parties). -/
def notifiedToPlead : Party → Bool
  | .mp | .parent | .legalRepresentative | .deFactoGuardian => true
  | .child age => decide (age > 12)
  | .other => false

/-- Source: Lei 147/1999 [anexo] art. 114 n.º 2 (vigor 2015-10-01). The MP must plead in writing whenever it considers measure g) is the one to apply. -/
def mpMustPlead (mpProposes : Measure) : Bool :=
  match mpProposes with
  | .g _ => true
  | _ => false

/-- Source: Lei 147/1999 [anexo] art. 35 n.º 3 (vigor 2015-10-01). Placement measures: e), f), and g) in its foster-family / institution cases. -/
def isPlacement : Measure → Bool
  | .e | .f => true
  | .g p => p
  | _ => false

/-- What the revision under art. 62 decides. -/
inductive RevisionDecision where
  | cessation
  | substitution
  | continuation
  | prorogation (m : Measure)
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 114 n.ºs 1, 5 (vigor 2015-10-01). Is there a judicial debate? Outside revision: when no protection / civil agreement was reached or it is manifestly improbable. At revision (art. 62): only for substitution or prorogation of a placement measure. -/
def debateHeld (revision : Option RevisionDecision) (noAgreementOrImprobable : Bool) : Bool :=
  match revision with
  | none => noAgreementOrImprobable
  | some .substitution => true
  | some (.prorogation m) => isPlacement m
  | some _ => false

/-- Prorogation of a measure in the natural environment never gets a debate; of a placement it always does. -/
theorem prorogation_debate_iff_placement (m : Measure) (x : Bool) :
    debateHeld (some (.prorogation m)) x = isPlacement m := rfl

theorem conference_and_pleading_same_core (p : Party) (h : p ≠ .other) (r : Bool) :
    convokedToConference p r = notifiedToPlead p := by
  cases p <;> simp_all [convokedToConference, notifiedToPlead]

/-! ## Art. 120 — majority and voting order -/

structure SocialJudge where
  age : Nat
  vote : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 120 n.º 2 (vigor 1900-01-01). Voting order: social judges by increasing age, then the presiding judge (`none`). -/
def votingOrder (s1 s2 : SocialJudge) : List (Option SocialJudge) :=
  if s2.age < s1.age then [some s2, some s1, none] else [some s1, some s2, none]

/-- Source: Lei 147/1999 [anexo] art. 120 n.º 2 (vigor 1900-01-01). Majority of the three votes (art. 115: judge + two social judges). -/
def courtDecision (s1 s2 : SocialJudge) (president : Bool) : Bool :=
  let yes := [s1.vote, s2.vote, president].countP id
  decide (yes ≥ 2)

/-- The presiding judge, voting last, is decisive exactly when the social judges split. -/
theorem president_decisive_iff_split (s1 s2 : SocialJudge) :
    (courtDecision s1 s2 true ≠ courtDecision s1 s2 false) ↔ s1.vote ≠ s2.vote := by
  cases h1 : s1.vote <;> cases h2 : s2.vote <;> simp [courtDecision, h1, h2]

/-- The presiding judge always votes last. -/
theorem president_votes_last (s1 s2 : SocialJudge) :
    (votingOrder s1 s2).getLast? = some none := by
  unfold votingOrder; split <;> rfl

/-! ## Arts. 123 / 124 — appeals -/

inductive DecisionKind where
  | measureApplication | measureAlteration | measureCessation
  | siblingContacts      -- art. 62-A n.º 7
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 123 n.º 1 (vigor 2015-10-01). Appealable decisions (definitive or provisional). -/
def appealable : DecisionKind → Bool
  | .other => false
  | _ => true

/-- Source: Lei 147/1999 [anexo] art. 123 n.º 2 (vigor 2015-10-01). Standing to appeal: MP, the child (no age floor), parents, legal representative, de facto guardian. -/
def mayAppeal : Party → Bool
  | .other => false
  | _ => true

theorem appeal_standing_no_age_floor :
    mayAppeal (.child 5) = true ∧ mayInitiate (.child 5) true = false ∧
    notifiedToPlead (.child 5) = false := by
  decide

/-- Source: Lei 147/1999 [anexo] art. 123 n.º 3 (vigor 2015-10-01). Appeal against measure g): decided within 30 days of receipt of the file by the higher court. -/
def appealGDecisionDue (received : Date) : Date := received.addDays 30

/-- Source: Lei 147/1999 [anexo] art. 124 n.º 1 (vigor 2015-10-01). Days for appeal pleadings and for the reply. -/
def appealPleadingDays : Nat := 10

/-- Source: Lei 147/1999 [anexo] art. 124 n.º 2 (vigor 2015-10-01). Is the appeal suspensive? Fixed by law for measure g) and sibling-contact decisions; otherwise set by the lower court (`courtSetsSuspensive`). -/
def appealSuspensive (k : DecisionKind) (appliesG courtSetsSuspensive : Bool) : Bool :=
  if (k == .measureApplication && appliesG) || k == .siblingContacts then true
  else courtSetsSuspensive

theorem g_appeal_always_suspensive (c : Bool) :
    appealSuspensive .measureApplication true c = true ∧
    appealSuspensive .siblingContacts false c = true := by
  simp [appealSuspensive]

end Law.Acts.Lei_147_1999.P014
