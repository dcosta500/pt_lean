import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 147/1999 (LPCJP — children and young people at risk), batch 014

## Articles formalized ([anexo])
88 (reserved character of the process: who may consult, destruction of commission files),
92 (urgent judicial procedure: 48-hour provisional decision), 98 (commission decision: 8-day period,
agreement or referral to court), 105 (procedural initiative), 108 (social information 8 days / social
report 30 days), 109 (instruction ≤ 4 months), 112 (conference for a negotiated decision: who is
convoked), 114 (judicial debate: 10-day written pleadings, dispensation, when there is no debate at
revision),
120 (majority vote, order of voting), 123 (appeals: appealable decisions, standing, 30-day decision),
124 (appeal pleadings 10 days, suspensive effect).

## Modelling choices and readings
* "com idade superior a 12 anos" / "com mais de 12 anos" (arts. 105, 112, 114; also art. 5 f)) read as
  completed years `> 12`; the input is the age in completed years. The other reading counts from the
  day of the 12th birthday, and then a child of 12 may request, is convoked and is notified.
* Months and years between dates follow Código Civil, art. 279 c), by art. 296
  (`Law.Prazos.addMonths`).
* Art. 11 n.º 1 g): «decorridos seis meses» is time elapsed, true from the day after the last one;
  a Sunday or holiday does not move it. The other reading applies art. 279 e) and waits for the next
  working day.
* Art. 108 n.º 2: the 8 and 30 days pass from a Sunday or holiday (Código Civil, art. 279 e)); the
  judicial holidays do not move them, because the process is urgent (art. 102 n.º 1). The 8 days are
  kept as 8; the other reading takes them as one week (art. 279 d)), which is 7.
* Arts. 114 n.º 1, 123 n.º 3 and 124 n.º 1: the process already runs, so these periods follow civil
  procedure (arts. 124 n.º 1 and 126): they run through the judicial holidays (art. 102 n.º 1) and
  the end passes from a Saturday, Sunday or holiday (Lei 41/2013, art. 138). The other reading
  applies Código Civil, art. 279 e), by which a Saturday does not move it.
* Arts. 114 n.º 1 and 124 n.º 1 do not say from when the 10 days run: we count from the notification
  (of the judge, of the decision, or of the appellant's pleadings), whose day is an input.
* Art. 92 n.º 1: the 48 hours are elapsed hours from the request of the MP, since the protection is
  urgent. The other reading is Código Civil, art. 279 d): 48 hours are two days.
* Art. 88 n.º 4: the authorisation is asked for the personal consultation only. The other reading
  asks for it also when the child consults through a lawyer.
* Judgment calls (maturity in art. 88 n.º 4, authorisation by the judge / president, "interesse
  legítimo", "manifestamente improváveis", relevance of other persons in art. 112, the court's own choice
  of the effect of an appeal in art. 124 n.º 2) are `Bool` inputs.
* Art. 88 n.º 6: «maioridade» is that of the Código Civil, 18 (art. 130); art. 5 a) of this act
  defines «criança ou jovem».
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
Also: arts. 92 n.º 3, 114 n.os 3 and 4 and 120 n.º 1; the late practice of an act with a fine (Lei
41/2013, art. 139 n.º 5). The periods of arts. 92 n.º 1 and 98 n.º 2 take hours and a number of
days, not dates, so no last day is computed for them.
-/

namespace Law.Acts.Lei_147_1999.P014

open Law
open Law.Prazos (addMonths calendario cpcEnd passaFim)

/-! ## Calendar helpers -/

/-- Source: Lei 41/2013 [anexo] art. 138 n.os 1-2 (vigor 1900-01-01). Last day of a period of `days`
days in an urgent civil process: it runs through the judicial holidays and passes from a day the
court is closed. -/
def urgentCivilEnd (start : Date) (days : Nat) : Date :=
  Date.ofDays (cpcEnd calendario true start.toDays days)

/-! ## Art. 88 — reserved process -/

/-- Source: DL 47344/1966 [anexo] art. 130 (vigor 1978-04-01). The age of majority of the Código
Civil, at which art. 88 n.º 6 destroys the commission file. -/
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
def liminaryDestruction (archived : Date) : Date := addMonths archived 24

/-- Source: Lei 147/1999 [anexo] art. 88 n.ºs 6 and 9 (vigor 1900-01-01). Destruction date of a commission file; under n.º 9 the earlier of the two dates (cumulative reading). -/
def destructionDate (birth : Date) (ret : Retention) (liminaryArchive : Option Date) : Date :=
  let byAge := addMonths birth (12 * destructionAge ret)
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
    addMonths ⟨2000, 1, 1⟩ (12 * destructionAge .standard) < liminaryDestruction ⟨2017, 6, 1⟩ := by
  decide

/-- Archived at 3: n.º 9 brings destruction forward by many years. -/
theorem n9_earlier_than_n6_young_child :
    liminaryDestruction ⟨2003, 6, 1⟩ < addMonths ⟨2000, 1, 1⟩ (12 * destructionAge .standard) := by
  decide

/-- Born on 29 February 2008: the file goes on 28 February 2026, a date that exists. -/
example : destructionDate ⟨2008, 2, 29⟩ .standard none = ⟨2026, 2, 28⟩ := by decide

/-- The cumulative reading never keeps a file beyond the age limit of n.º 6. -/
theorem destruction_never_after_age_limit (b : Date) (r : Retention) (o : Option Date) :
    destructionDate b r o ≤ addMonths b (12 * destructionAge r) := by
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
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 98 n.ºs 1, 3, 4 (vigor 2015-10-01). Outcome of the restricted
commission's deliberation: without agreement, a situation that no longer subsists is archived. -/
def commissionOutcome (dangerConfirmedAndSubsists agreement situationPersists : Bool) :
    CommissionOutcome :=
  if !dangerConfirmedAndSubsists then .archive
  else if agreement then .writtenAgreement
  else if situationPersists then .judicialIntervention
  else .archive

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

/-- Source: Lei 147/1999 [anexo] art. 11 n.º 1 g) (vigor 2015-10-01). «Decorridos seis meses» after
the commission learned of the situation, with no decision: true only after the last day. -/
def art11gCase (known today : Date) (decisionTaken : Bool) : Bool :=
  !decisionTaken && decide (addMonths known 6 < today)

/-- Known on 14 January 2026: not yet on 14 July. Known on 31 August 2025: from 1 March 2026. -/
example : [14, 15].map (fun d => art11gCase ⟨2026, 1, 14⟩ ⟨2026, 7, d⟩ false) = [false, true] ∧
    art11gCase ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ false = false ∧
    art11gCase ⟨2025, 8, 31⟩ ⟨2026, 3, 1⟩ false = true := by
  decide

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

/-- Source: Lei 147/1999 [anexo] art. 108 n.º 2 (vigor 2015-10-01). Last day to deliver, from the
judge's request, passed from a Sunday or holiday. -/
def socialEvidenceDue (requested : Date) (k : SocialEvidence) : Date :=
  passaFim (requested.addDays (socialEvidenceDays k))

/-- Asked on 5 June 2026: the report is due on Monday, 6 July, as the 30th day is a Sunday; the
information has its 8 days, to Saturday, 13 June. -/
example : socialEvidenceDue ⟨2026, 6, 5⟩ .report = ⟨2026, 7, 6⟩ ∧
    socialEvidenceDue ⟨2026, 6, 5⟩ .information = ⟨2026, 6, 13⟩ := by
  decide +kernel

/-- Source: Lei 147/1999 [anexo] art. 109 (vigor 1900-01-01). Last day of the four months of
instruction, a duration that does not pass. The article does not say from which act: `start` is
taken as the opening of instruction. -/
def instructionDeadline (start : Date) : Date := addMonths start 4

/-- Source: Lei 147/1999 [anexo] art. 109 (vigor 1900-01-01). Is the instruction still within its time limit on `today`? -/
def instructionWithinLimit (start today : Date) : Bool := decide (today ≤ instructionDeadline start)

/-- A 30-day social report requested late in instruction can overrun the four-month limit. -/
theorem report_can_overrun_instruction :
    instructionDeadline ⟨2025, 1, 10⟩ < socialEvidenceDue ⟨2025, 5, 1⟩ .report ∧
    instructionWithinLimit ⟨2025, 1, 10⟩ ⟨2025, 5, 1⟩ = true := by
  decide +kernel

/-! ## Art. 112 / 114 — conference and judicial debate -/

/-- Source: Lei 147/1999 [anexo] art. 112 (vigor 1900-01-01). Is `p` convoked to the conference? Others only if the judge deems their presence relevant. -/
def convokedToConference (p : Party) (deemedRelevant : Bool) : Bool :=
  match p with
  | .mp | .parent | .legalRepresentative | .deFactoGuardian => true
  | .child age => decide (age > 12)
  | .other => deemedRelevant

/-- Source: Lei 147/1999 [anexo] art. 114 n.º 1 (vigor 2015-10-01). Last day to plead in writing and
offer evidence: 10 days from the notification. -/
def pleadingEnd (notified : Date) : Date := urgentCivilEnd notified 10

/-- Notified on 1 July 2026, the 10th day is a Saturday; notified on 20 July, the period runs in
the judicial holidays. -/
example : pleadingEnd ⟨2026, 7, 1⟩ = ⟨2026, 7, 13⟩ ∧
    pleadingEnd ⟨2026, 7, 20⟩ = ⟨2026, 7, 30⟩ := by
  decide +kernel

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

/-- Source: Lei 147/1999 [anexo] art. 114 n.ºs 1, 5 e art. 110 n.ºs 2-3 (vigor 2015-10-01). Is
there a debate? Without agreement, or with one manifestly improbable, unless the judge dispensed it
for an absence in unknown parts (`dispensed`). At revision, only for substitution or prorogation
of a placement. -/
def debateHeld (revision : Option RevisionDecision) (noAgreementOrImprobable dispensed : Bool) :
    Bool :=
  match revision with
  | none => noAgreementOrImprobable && !dispensed
  | some .substitution => true
  | some (.prorogation m) => isPlacement m
  | some _ => false

/-- Prorogation of a measure in the natural environment never gets a debate; of a placement it always does. -/
theorem prorogation_debate_iff_placement (m : Measure) (x dispensed : Bool) :
    debateHeld (some (.prorogation m)) x dispensed = isPlacement m := rfl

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
  | siblingContacts      -- art. 62-A n.º 7: only the decision that authorised them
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

/-- Source: Lei 147/1999 [anexo] art. 123 n.º 3 (vigor 2015-10-01). Last day to decide the appeal
against measure g): 30 days from the receipt of the file by the higher court. -/
def appealGDecisionDue (received : Date) : Date := urgentCivilEnd received 30

/-- The 30th day of 4 June 2026 is a Saturday; that of 10 July is a Sunday in the judicial
holidays, which do not move it further. -/
example : appealGDecisionDue ⟨2026, 6, 4⟩ = ⟨2026, 7, 6⟩ ∧
    appealGDecisionDue ⟨2026, 7, 10⟩ = ⟨2026, 8, 10⟩ := by
  decide +kernel

/-- Source: Lei 147/1999 [anexo] art. 124 n.º 1 (vigor 2015-10-01). Last day of the 10 days for the
appeal pleadings, or for the reply, from the notification that starts them. -/
def appealPleadingEnd (notified : Date) : Date := urgentCivilEnd notified 10

/-- Notified on 1 July 2026: the 10th day is a Saturday. -/
example : appealPleadingEnd ⟨2026, 7, 1⟩ = ⟨2026, 7, 13⟩ := by decide +kernel

/-- Source: Lei 147/1999 [anexo] art. 124 n.º 2 (vigor 2015-10-01). Is the appeal suspensive? By law
if the decision applies g), first or in revision (`appliesG`), or authorised sibling contacts;
otherwise the lower court sets it (`courtSetsSuspensive`). -/
def appealSuspensive (k : DecisionKind) (appliesG courtSetsSuspensive : Bool) : Bool :=
  if appliesG || k == .siblingContacts then true
  else courtSetsSuspensive

/-- Whatever the lower court sets. -/
theorem g_appeal_always_suspensive (k : DecisionKind) (appliesG court : Bool) :
    appealSuspensive k true court = true ∧
    appealSuspensive .siblingContacts appliesG court = true := by
  simp [appealSuspensive]

/-- A revision that replaces residential care by the measure g). -/
example : appealSuspensive .measureAlteration true false = true := by decide

end Law.Acts.Lei_147_1999.P014
