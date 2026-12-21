import Law.Common

/-!
# Decreto-Lei n.º 452/99 (Estatuto da Câmara / Ordem dos Técnicos Oficiais de Contas), batch 013

## Articles formalized
* Decree art. 5: transitional jóia (25 €) and monthly quota (5 €) until the competent organ fixes them.
* Annex art. 8: point ceilings (22 / 30 / 11), the turnover-growth exception, derogation, captive points.
* Annex art. 9 n.os 2-5: points counted on the last closed exercise, inactive companies excluded, one-year cure of a
  supervening incompatibility (the points table of n.º 1 is missing from the DB: a parameter `pts`).
* Annex art. 10: annual (end of September) and event (30 days) communication deadlines; turnover definition.
* Annex art. 22: reinscription after voluntary suspension / cancellation (exam only after > 2 years, waivable).
* Annex art. 23: reinscription after expulsion (5 years, then every 3 years after a refusal).
* Annex art. 25: three-year mandates, one office per member.
* Annex art. 27: voluntary representation (one represented per representative, none in electoral assemblies,
  letters kept 5 years).
* Annex art. 30: ordinary sessions calendar; extraordinary session at the request of 3 % with 3/4 of requesters.
* Annex art. 31: notice of at least 15 days (8 in justified exceptional cases).
* Annex art. 32: quorum (majority in first call, any number in second call one hour later).
* Annex art. 33: majority of present and represented; nullity of off-agenda or unlawful deliberations.
* Annex art. 35 n.º 1 a): plan and budget by 30 November.
* Annex art. 45: eligibility (no penalty heavier than advertência, lapses after 5 years, assessed at convocation).
* Annex art. 46: candidacies (singular persons, 60 days before the election, 500 subscribers).
* Annex art. 47: elections in the last quarter of the mandate's final year; interim elections within 3 months.
* Annex art. 49: referendum proposals subscribed by 3 % cannot be altered.
* Annex art. 52 n.º 4: civil liability insurance of at least 50 000 €.
* Annex art. 54 n.º 2: no refusal to sign returns when less than three months remain, absent recognised motive.

## Modelling choices and readings
* Points and percentages are natural numbers; "3 %" is `100 * x ≥ 3 * n`; "três quartos" is `4 * x ≥ 3 * n`.
* Art. 8: the regime a TOC "comprove" is an input (`Regime`), as is "a título principal". A TOC who does not act on a
  principal basis gets 11 points whatever the regime (n.º 3 applies to all).
* Art. 9 n.º 1 table: "(ver tabela no documento original)": the turnover → points map is a parameter.
* Art. 23 n.º 3 and art. 45 n.º 2 periods are counted in whole years since the penalty (inputs).
* Art. 33 n.º 1 "maioria de votos dos membros presentes e representados" is read as more than half of the present
  plus represented members (`art33Passes`); the alternative "more yes than no" reading (`art33PassesVotesCast`)
  differs when there are abstentions (`art33_readings_differ`).
* Art. 54 n.º 2: months remaining to the end of the exercise is an input (0 once the exercise has ended).
* Judgment facts ("motivo justificado", quality-control outcome, "situação comprovada") are Bool inputs.

## Notes (not findings)
* Withdrawn as a finding: art. 8 n.º 4 lets the ceilings be «ultrapassados e mantidos» when the
  excess results «exclusivamente, do aumento do volume de negócios» of the entities already served,
  while art. 9 n.º 4 makes an excess «por efeito do volume de negócios» a supervening
  incompatibility to be cured within one year, saving only «n.º 6 do artigo anterior» (captive
  points). Lei 139/2015 replaced the statute: by its art. 3 n.º 1 it has now «a redação constante do
  anexo I à presente lei», and that anexo has no point ceilings. The database still prints the old
  anexo as in force. `art8n4_vs_art9n4` stays as a property of the old text.
* Art. 8 n.º 5 refers to "limites de pontuação estabelecidos no artigo 9.º", but the ceilings are in art. 8 (art. 9
  only has the points table); harmless cross-reference slip.
* Art. 9 n.º 5 ("qualquer outra causa") covers the turnover case of n.º 4; both give one year.
* Art. 8 n.º 6 is narrower than n.º 2: for captive points an accounting company must have a management made up
  exclusively of TOCs (`art8_captive_narrower_than_n2`).
* Art. 30 n.º 1 c) (triennial, 2nd semester), art. 25 n.º 1 (3 years) and art. 47 n.º 1 (last quarter) agree
  (`art47_within_art30_semester`). Art. 35 a) (30 November) precedes the December session of art. 30 b).
* Art. 45 n.º 3 assesses eligibility at the convocation date, while lists close 60 days before the election (art. 46
  n.º 3) and convocation needs only 15 days' notice (art. 31 n.º 2): eligibility may be assessed after the lists have
  closed (`eligibility_may_postdate_lists`). Odd, but not contradictory.
* With representation (art. 27 n.º 5) a first-call quorum is reachable with just over a quarter of members physically
  present (`quorum_with_quarter_present`); electoral assemblies (n.º 6) need a physical majority.
* Art. 52 n.os 1-3, 5-7, art. 54 n.º 1, art. 10 n.º 3 are open-textured duties; only the decidable parts are encoded.

## Findings
None.

## Left out
* Art. 8 n.º 6-7 "nos termos e condições a definir pela Ordem"; art. 9 n.º 1 table; art. 25 n.º 4 remuneration.
-/

namespace Law.Acts.DL_452_1999.P013
open Law

/-! ## Decree art. 5 — transitional fees -/

/-- Source: DL 452/1999 [decreto] art. 5 (vigor 1900-01-01). Jóia of 25 € until the competent organ fixes it. -/
def defaultJoia : Cents := 2500

/-- Source: DL 452/1999 [decreto] art. 5 (vigor 1900-01-01). Monthly quota of 5 € until the competent organ fixes it. -/
def defaultQuota : Cents := 500

/-- Source: DL 452/1999 [decreto] art. 5 (vigor 1900-01-01). Fee in force: the value fixed by the competent organ,
otherwise the transitional default. -/
def feeInForce (fixed : Option Cents) (default : Cents) : Cents := fixed.getD default

/-! ## Annex art. 8 — point ceilings -/

/-- Working regime proven by the TOC (art. 8 n.os 1-2). -/
inductive Regime
  | employee          -- contrato individual de trabalho (other employers)
  | liberal           -- regime liberal
  | employeeOfToc     -- contract with another TOC, a sociedade de contabilidade or a sociedade profissional de TOC
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 8 n.os 1-3 (vigor 2009-10-31). Point ceiling: 22 for employees, 30 for liberal
or TOC-employed acting on a principal basis, 11 when not on a principal basis. -/
def ceiling (r : Regime) (principal : Bool) : Nat :=
  if !principal then 11 else
  match r with
  | .employee => 22
  | .liberal | .employeeOfToc => 30

/-- Source: DL 452/1999 [anexo] art. 8 n.os 4-5 (vigor 2009-10-31). The ceiling is respected, or the excess may be
kept because it results exclusively from turnover growth of clients already served in the previous exercise (n.º 4),
or a derogation was granted after quality control (n.º 5). -/
def art8Compliant (r : Regime) (principal : Bool) (points : Nat)
    (excessOnlyFromTurnoverGrowth derogationGranted : Bool) : Bool :=
  decide (points ≤ ceiling r principal) || excessOnlyFromTurnoverGrowth || derogationGranted

/-- Employer of a TOC working under contract (art. 8 n.º 6). -/
inductive Employer
  | toc
  | professionalSociety
  | accountingCompany (managementOnlyTocs : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 8 n.º 6 (vigor 2009-10-31). Points may be made captive of the employer only for
these employers, and only on the TOC's express will. -/
def captiveAvailable (e : Employer) (expressWill : Bool) : Bool :=
  expressWill && match e with
    | .toc | .professionalSociety => true
    | .accountingCompany m => m
    | .other => false

/-- Employers that give the 30-point ceiling under art. 8 n.º 2. -/
def n2Employer : Employer → Bool
  | .toc | .professionalSociety | .accountingCompany _ => true
  | .other => false

/-- Source: DL 452/1999 [anexo] art. 8 n.º 7 (vigor 2009-10-31). Captive points cannot be used outside the employer
while the contract lasts and no contrary will is expressed. -/
def mayUsePointsFor (captive contractInForce contraryWill forEmployer : Bool) : Bool :=
  forEmployer || !(captive && contractInForce && !contraryWill)

theorem ceiling_le_30 (r : Regime) (p : Bool) : ceiling r p ≤ 30 := by
  cases r <;> cases p <;> decide

theorem not_principal_lowest (r r' : Regime) (p : Bool) : ceiling r false ≤ ceiling r' p := by
  cases r <;> cases r' <;> cases p <;> decide

theorem art8_captive_narrower_than_n2 :
    n2Employer (.accountingCompany false) = true ∧ captiveAvailable (.accountingCompany false) true = false := by
  decide

/-! ## Annex art. 9 — points -/

/-- A client entity of the TOC. -/
structure Client where
  lastClosedTurnover : Nat   -- n.º 2: thousands of euros, last closed exercise
  inactive : Bool            -- n.º 3: inactive or suspended, proven before the Order
  deriving Repr

/-- Source: DL 452/1999 [anexo] art. 9 n.os 1-3 (vigor 2009-10-31). Accumulated points: the (missing) table `pts`
applied to the last closed exercise's turnover; inactive companies are not counted. -/
def totalPoints (pts : Nat → Nat) : List Client → Nat
  | [] => 0
  | c :: cs => (if c.inactive then 0 else pts c.lastClosedTurnover) + totalPoints pts cs

theorem inactive_client_neutral (pts : Nat → Nat) (cs : List Client) (t : Nat) :
    totalPoints pts (⟨t, true⟩ :: cs) = totalPoints pts cs := by
  simp [totalPoints]

/-- Source: DL 452/1999 [anexo] art. 9 n.os 4-5 (vigor 2009-10-31). A supervening incompatibility must be cured within
one year ("no prazo de um ano"), counted in whole years from the excess. -/
def cureYears : Nat := 1

/-- Source: DL 452/1999 [anexo] art. 9 n.º 4 (vigor 2009-10-31). Exceeding the limits by effect of turnover is a
supervening incompatibility. -/
def art9n4Incompatible (points limit : Nat) (byTurnover : Bool) : Bool :=
  decide (points > limit) && byTurnover

/-- Source: DL 452/1999 [anexo] art. 9 n.º 4 (vigor 2009-10-31). Situation still lawful `yearsSinceExcess` years after
the excess arose: an incompatibility is tolerated only within the one-year cure period. -/
def art9Lawful (points limit : Nat) (byTurnover : Bool) (yearsSinceExcess : Nat) : Bool :=
  !art9n4Incompatible points limit byTurnover || decide (yearsSinceExcess < cureYears)

/-- Not a finding, because Lei 139/2015 art. 3 n.º 1 replaced the wording of the statute. In the old
text, an excess due exclusively to turnover growth of existing clients is allowed to be maintained
by art. 8 n.º 4, yet is an incompatibility under art. 9 n.º 4, unlawful after one year. -/
theorem art8n4_vs_art9n4 (r : Regime) (p : Bool) (points : Nat) (h : points > ceiling r p) :
    art8Compliant r p points true false = true ∧
    art9Lawful points (ceiling r p) true 1 = false := by
  refine ⟨by simp [art8Compliant], ?_⟩
  simp [art9Lawful, art9n4Incompatible, cureYears, h]

/-! ## Annex art. 10 — communications -/

/-- Source: DL 452/1999 [anexo] art. 10 n.º 1 (vigor 2009-10-31). Annual communication due by the end of September. -/
def annualDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DL 452/1999 [anexo] art. 10 n.º 1 (vigor 2009-10-31). Communication within 30 days of the start or
cessation of functions. -/
def eventDeadline (start : Date) : Date := Date.addDays start 30

/-- Source: DL 452/1999 [anexo] art. 10 n.º 1 (vigor 2009-10-31). Timeliness of a communication. -/
def timely (deadline sent : Date) : Bool := decide (sent ≤ deadline)

/-- Source: DL 452/1999 [anexo] art. 10 n.º 2 (vigor 2009-10-31). Turnover: total income in the income statement, or,
at the start of activity, the amount in the start declaration. -/
def turnover (startOfActivity : Bool) (incomeTotal declared : Nat) : Nat :=
  if startOfActivity then declared else incomeTotal

/-! ## Annex arts. 22-23 — reinscription -/

/-- Source: DL 452/1999 [anexo] art. 22 n.os 2-3 (vigor 2009-10-31). The Order may require an exam only when the
suspension lasted more than two years (24 months) and the member did not show work in the profession meanwhile. -/
def examMayBeRequired (suspensionMonths : Nat) (workedInProfession : Bool) : Bool :=
  decide (suspensionMonths > 24) && !workedInProfession

/-- Source: DL 452/1999 [anexo] art. 22 n.os 1, 4-5 (vigor 2009-10-31). Admissible voluntary-reinscription request:
any time, with criminal record certificate; after voluntary cancellation, the art. 15 conditions must be met. -/
def art22RequestAdmissible (afterCancellation criminalRecord art15Met : Bool) : Bool :=
  criminalRecord && (!afterCancellation || art15Met)

/-- Source: DL 452/1999 [anexo] art. 23 n.º 3 (vigor 2009-10-31). After expulsion, a request is possible five years
after the penalty and, after a refusal, every three years. -/
def expulsionRequestAllowed (yearsSincePenalty : Nat) (lastRefusalYear : Option Nat) : Bool :=
  decide (yearsSincePenalty ≥ 5) &&
    match lastRefusalYear with
    | none => true
    | some r => decide (yearsSincePenalty ≥ r + 3)

/-- Source: DL 452/1999 [anexo] art. 23 n.os 1-2 (vigor 2009-10-31). Automatic recovery after suspension; after
compulsory cancellation for loss of an art. 15 n.º 1 condition, request as soon as the impediment ceases. -/
def art23n2RequestAllowed (impedimentCeased : Bool) : Bool := impedimentCeased

theorem expulsion_second_request_at_8 :
    expulsionRequestAllowed 7 (some 5) = false ∧ expulsionRequestAllowed 8 (some 5) = true := by decide

theorem expulsion_never_before_5 (y : Nat) (r : Option Nat) (h : y < 5) :
    expulsionRequestAllowed y r = false := by
  simp [expulsionRequestAllowed]; omega

/-! ## Annex art. 25 — mandates -/

/-- Source: DL 452/1999 [anexo] art. 25 n.º 1 (vigor 2009-10-31). Mandates last three years. -/
def mandateYears : Nat := 3

/-- Source: DL 452/1999 [anexo] art. 25 n.º 2 (vigor 2009-10-31). No member elected to more than one office. -/
def officesOk (officesOfMember : List Nat) : Bool := decide (officesOfMember.length ≤ 1)

/-! ## Annex arts. 27, 30-33 — general assembly -/

/-- Source: DL 452/1999 [anexo] art. 27 n.os 2, 5-6 (vigor 2009-10-31). Representation pairs (representative,
represented) are valid when no representative acts for more than one member, nobody represents themself, and the
assembly is not electoral. -/
def representationValid (electoral : Bool) (pairs : List (Nat × Nat)) : Bool :=
  (pairs.isEmpty || !electoral) &&
  pairs.all (fun p => p.1 != p.2 && (pairs.filter (fun q => q.1 == p.1)).length == 1)

/-- Source: DL 452/1999 [anexo] art. 27 n.º 4 (vigor 2009-10-31). Representation letters kept for five years. -/
def letterRetentionYears : Nat := 5

/-- Source: DL 452/1999 [anexo] art. 30 n.º 2 (vigor 2009-10-31). Extraordinary session at members' request: at least
3 % of the members in full rights. -/
def requestThresholdMet (requesters members : Nat) : Bool := decide (100 * requesters ≥ 3 * members)

/-- Source: DL 452/1999 [anexo] art. 30 n.º 2 (vigor 2009-10-31). A members-requested session functions only with at
least three quarters of the requesters present. -/
def requestedSessionFunctions (requesters presentRequesters : Nat) : Bool :=
  decide (4 * presentRequesters ≥ 3 * requesters)

/-- Source: DL 452/1999 [anexo] art. 30 n.º 1 (vigor 2009-10-31). Ordinary sessions: accounts in Q1 (months 1-3),
plan and budget in December, elections in the 2nd semester (months 7-12) every three years. -/
def ordinaryMonthOk : Nat → Nat → Bool
  | 0, m => decide (1 ≤ m ∧ m ≤ 3)   -- a) relatório e contas
  | 1, m => m == 12                  -- b) plano e orçamento
  | _, m => decide (7 ≤ m ∧ m ≤ 12)  -- c) eleitoral

/-- Source: DL 452/1999 [anexo] art. 31 n.os 2-3 (vigor 2009-10-31). Notice of at least 15 days, or 8 in justified
exceptional cases. -/
def noticeOk (daysNotice : Nat) (exceptionalJustified : Bool) : Bool :=
  decide (daysNotice ≥ if exceptionalJustified then 8 else 15)

/-- Source: DL 452/1999 [anexo] art. 32 n.os 1-3 (vigor 1900-01-01). Quorum: majority of members present or represented
in first call; any number in second call (which may be set one hour later). -/
def quorum (secondCall : Bool) (members presentOrRepresented : Nat) : Bool :=
  secondCall || decide (2 * presentOrRepresented > members)

/-- Source: DL 452/1999 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Second call may be set one hour after the first. -/
def secondCallDelayMinutes : Nat := 60

/-- Source: DL 452/1999 [anexo] art. 33 n.º 1 (vigor 2009-10-31). Adopted by a majority of the present and represented
members. -/
def art33Passes (presentAndRepresented yes : Nat) : Bool := decide (2 * yes > presentAndRepresented)

/-- Alternative reading of art. 33 n.º 1: more yes than no votes. -/
def art33PassesVotesCast (yes no : Nat) : Bool := decide (yes > no)

/-- Source: DL 452/1999 [anexo] art. 33 n.º 2 (vigor 2009-10-31). A deliberation is null if off the agenda or contrary
to the law, the Statute or internal regulations. -/
def deliberationValid (onAgenda lawful : Bool) : Bool := onAgenda && lawful

theorem art33_readings_differ : art33PassesVotesCast 4 3 = true ∧ art33Passes 10 4 = false := by decide

/-- With at most one represented member per present member (art. 27 n.º 5), a first-call quorum needs more than a
quarter of members physically present, and that suffices when everyone present represents someone. -/
theorem quorum_with_quarter_present (members present represented : Nat) (h : represented ≤ present)
    (hq : quorum false members (present + represented) = true) : 4 * present > members := by
  simp [quorum] at hq; omega

theorem quorum_reached_by_quarter : quorum false 100 (26 + 26) = true := by decide

/-! ## Annex art. 35 — plan and budget -/

/-- Source: DL 452/1999 [anexo] art. 35 n.º 1 a) (vigor 2009-10-31). The conselho directivo prepares the plan and
budget for the following year by 30 November. -/
def planDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

theorem plan_before_december_session (y d : Nat) (hd : 1 ≤ d) : planDeadline y < (⟨y, 12, d⟩ : Date) := by
  show y * 10000 + 11 * 100 + 30 < y * 10000 + 12 * 100 + d; omega

/-! ## Annex arts. 45-47 — elections -/

/-- Most serious disciplinary penalty on record. -/
inductive Penalty | none | advertencia | heavier
  deriving DecidableEq, Repr

/-- Source: DL 452/1999 [anexo] art. 45 n.os 1-3 (vigor 2009-10-31). Eligible: effective member with inscription in
force and no penalty heavier than advertência, unless five years have passed since it; assessed at the convocation
date. -/
def eligible (effective inscribed : Bool) (p : Penalty) (yearsSincePenaltyAtConvocation : Nat) : Bool :=
  effective && inscribed &&
    match p with
    | .heavier => decide (yearsSincePenaltyAtConvocation ≥ 5)
    | _ => true

/-- Source: DL 452/1999 [anexo] art. 46 n.os 2-4 (vigor 2009-10-31). Admissible list: only singular persons, submitted
at least 60 days before the election, subscribed by 500 TOCs with inscription in force, complete. -/
def listAdmissible (allSingular complete : Bool) (daysBeforeElection subscribers : Nat) : Bool :=
  allSingular && complete && decide (daysBeforeElection ≥ 60) && decide (subscribers ≥ 500)

/-- Source: DL 452/1999 [anexo] art. 47 n.º 1 (vigor 2009-10-31). Elections in the last quarter of the year in which
the mandate ends. -/
def electionDateOk (mandateEndYear : Nat) (d : Date) : Bool :=
  d.y == mandateEndYear && decide (10 ≤ d.m ∧ d.m ≤ 12)

/-- Source: DL 452/1999 [anexo] art. 47 n.º 2 (vigor 2009-10-31). Interim election within three months of the lack of
quorum or removal (months elapsed since the event). -/
def interimOk (monthsAfterEvent : Nat) : Bool := decide (monthsAfterEvent ≤ 3)

theorem art47_within_art30_semester (y : Nat) (d : Date) (h : electionDateOk y d = true) :
    ordinaryMonthOk 2 d.m = true := by
  simp [electionDateOk, ordinaryMonthOk] at *; omega

/-- Lists close 60 days before the election, but the convocation (eligibility date, art. 45 n.º 3) may be only 15 days
before it (art. 31 n.º 2), so eligibility can be assessed after the lists closed. -/
theorem eligibility_may_postdate_lists :
    listAdmissible true true 60 500 = true ∧ noticeOk 15 false = true ∧ 15 < 60 := by decide

/-! ## Annex art. 49 — internal referendum -/

/-- Source: DL 452/1999 [anexo] art. 49 n.os 3-4 (vigor 2009-10-31). A referendum proposal may be altered unless it was
subscribed by at least 3 % of the singular members in full rights. -/
def referendumAlterable (subscribers members : Nat) : Bool := !decide (100 * subscribers ≥ 3 * members)

/-! ## Annex arts. 52, 54 — duties -/

/-- Source: DL 452/1999 [anexo] art. 52 n.º 4 (vigor 2009-10-31). TOCs with inscription in force hold civil liability
insurance of at least 50 000 €. -/
def insuranceOk (inscribed : Bool) (cover : Cents) : Bool := !inscribed || decide (cover ≥ 5000000)

/-- Source: DL 452/1999 [anexo] art. 54 n.º 2 (vigor 2009-10-31). Refusing to sign returns and statements is lawful
only with a justified motive recognised by the Order or when three or more months remain to the end of the exercise. -/
def refusalLawful (monthsToEndOfExercise : Nat) (motiveRecognised : Bool) : Bool :=
  motiveRecognised || decide (monthsToEndOfExercise ≥ 3)

theorem refusal_after_exercise_needs_motive : refusalLawful 0 false = false := by decide

end Law.Acts.DL_452_1999.P013
