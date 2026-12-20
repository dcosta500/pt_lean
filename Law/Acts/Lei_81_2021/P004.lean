import Law.Common

/-!
# Lei 81/2021, Anexo II (Código Mundial Antidopagem), Parte 1: artigo 10

## Articles formalized
10 (sanctions on individual athletes and other persons): 10.1 disqualification at the event, 10.2 period for
presence/use/possession (2.1, 2.2, 2.6) incl. the recreational-substance rule, 10.3 period for the other violations,
10.4 aggravating circumstances, 10.5 no fault, 10.6 no significant fault, 10.7 assistance / confession / several grounds,
10.8 early admission and case-resolution agreements, 10.9 multiple violations, 10.10 later results, 10.11 prize money,
10.12 financial penalties, 10.13 start and credit, 10.14 conditions during ineligibility, 10.15 automatic publication.

## Modelling choices and readings
* A period of ineligibility is a `Dur`: a number of whole months or `lifetime`. A "advertência, sem período de
  suspensão" is `months 0`. Where the statute leaves the length to "o grau de culpa" or "a gravidade" the definition
  returns the permitted range (`Rng`), never a single value: the choice is a judgment.
* Proof and burden: "se o praticante demonstrar" / "se a organização antidopagem demonstrar" are `Bool` inputs
  ("shown"), not facts about the world.
* 10.2.1/10.2.2: the four-year period needs either a non-specific substance without proof of absence of intent, or a
  specific substance with proof of intent by the ADO; otherwise two years. The 10.2.3 presumption for a specific
  substance prohibited only in competition is rebuttable (`NonIntent.presumed`); the rule for a non-specific one is not
  said to be rebuttable (`NonIntent.deemed`). Its trigger for a specific substance does not mention "contexto não
  relacionado com o rendimento", and is encoded literally.
* 10.2.4.1: "poderá ser reduzido para 1 mês" is permissive, so with a completed treatment programme the range is
  1 to 3 months; and no 10.6 reduction applies (`reduction10_6_allowed`).
* 10.3.1: if the person is protected or recreational (iii) the range is 0 to 24 months; this is taken to prevail over
  i) and ii) when it applies (`iii_contains_i`, `iii_meets_ii` show that the order does not matter at the points
  where they overlap). The "failure to submit to sample collection" limb i) is a `Bool`.
* 10.3.3: "violações que não sejam de substâncias específicas" is read as: the violation does not involve a specific substance.
* 10.4: the cap is the applicable period plus 24 months; it is excluded for 2.7, 2.8, 2.9 and 2.11, when the person
  proves it was not intentional, and in the in-competition recreational case of 10.2.4.2.
* 10.6.2: halves are rounded up to a whole month. "Vitalício" has the floor of 8 years (96 months).
* 10.7.1.1: at most three quarters may be suspended, so a quarter (rounded up) must be served; for a lifetime period, 8
  years. For 10.7.2, 10.7.3 and 10.8.1 the text gives a fraction or an amount of a period that, for lifetime, is not
  a number: `halfFloor`/`quarterFloor` return `none` there (see Findings; 10.8.1 is only noted below).
* 10.8.1: "4 ou mais anos" includes lifetime; the one-year reduction of a lifetime period is not computable
  (`Dur.minus12` leaves it as lifetime).
* 10.9.1.1: the "intervalo entre" the sum and the double is read symmetrically (from the smaller to the larger). The
  asymmetric reading (from the sum up to the double) gives an empty range when the first period is longer than the
  period the second violation would have as a first one (`strict_reading_inverted`).
* 10.9.3.2: "12 meses ou mais" is read from the day of the first notified violation to the same day 12 calendar
  months later (`twelveMonthsApart`); 10.9.4: all violations must lie within ten years of the earliest, inclusive.
* 10.10: the window is from the sample/violation date (inclusive) to before the start of the provisional suspension or
  ineligibility; after the start, 10.13.1 and 10.14.3 apply.
* 10.13: dates are compared through `Date.key`/`toDays`. A credit for provisional suspension is counted in days from
  its effective date to the date up to which it is credited (10.13.2.3: nothing before the effective date). A voluntary
  provisional suspension needs to be in writing (10.13.2.2).
* 10.14.2: "dois últimos meses" is an input in days (`twoMonthsDays`, a calendar fact) and "último quarto" is the
  period divided by four, rounded down.
* 10.11: the prize money recovered is redistributed by position (`redistribute`); the international federation's
  choice on counting it for ranking is not encoded.

## Findings
* `no_floor_for_lifetime`: depends on the reading. 10.7.2 allows a reduction «mas não por um período
  inferior a metade do período de suspensão que seria aplicável» and 10.7.3 not below «um quarto»,
  while 10.6.2 and 10.7.1.1 state 8 years for a lifetime period. 10.9.1.3 admits reducing by art.
  10.7 the periods of multiple violations, lifetime ones included, and gives no minimum.
  - half, or a quarter, of a lifetime is not a length: the reduction is allowed and has no floor;
  - the 8 years apply by analogy, or a lifetime period is not reducible by these two rules. No gap.

## Left out
10.1 second paragraph (factors for disqualifying other results: judgment), 10.7.1.1 second and third paragraphs
(information-sharing agreement; reinstatement and the right to appeal under article 13: procedure), 10.7.1.2 (WADA's
discretion; only its effect on the floor is encoded), 10.7.1.3 (notice to other ADOs, a duty without a condition),
10.12 proportionality (a `Bool` input), 10.14.3 final paragraph (ADO sanctions under 2.9 for helping a person: encoded
only as a flag), the content of the first paragraphs of 10.2, 10.3, 10.4 (headings).
-/

namespace Law.Acts.Lei_81_2021.P004

open Law

/-! ## Durations and ranges -/

/-- A period of ineligibility: whole months (0 is a warning without ineligibility) or lifetime. -/
inductive Dur
  | months (n : Nat)
  | lifetime
  deriving DecidableEq, Repr

namespace Dur

/-- Order on durations: lifetime is the largest. -/
def le : Dur → Dur → Bool
  | _, .lifetime => true
  | .lifetime, .months _ => false
  | .months a, .months b => decide (a ≤ b)

/-- Sum of two durations; anything plus lifetime is lifetime. -/
def add : Dur → Dur → Dur
  | .months a, .months b => .months (a + b)
  | _, _ => .lifetime

/-- The double of a duration. -/
def dbl (d : Dur) : Dur := d.add d

/-- The larger of two durations. -/
def max (a b : Dur) : Dur := if le a b then b else a

/-- The smaller of two durations. -/
def min (a b : Dur) : Dur := if le a b then a else b

/-- Subtract one year (12 months) from a finite period; lifetime stays lifetime (the text gives no number). -/
def minus12 : Dur → Dur
  | .months n => .months (n - 12)
  | .lifetime => .lifetime

/-- Floor given by "not less than one half": `none` for lifetime. Halves are rounded up. -/
def halfFloor : Dur → Option Dur
  | .months n => some (.months ((n + 1) / 2))
  | .lifetime => none

/-- Floor given by "not less than one quarter": `none` for lifetime. Rounded up. -/
def quarterFloor : Dur → Option Dur
  | .months n => some (.months ((n + 3) / 4))
  | .lifetime => none

end Dur

/-- A permitted range of periods, both ends included. -/
structure Rng where
  lo : Dur
  hi : Dur
  deriving DecidableEq, Repr

/-- A period belongs to a range. -/
def Rng.mem (r : Rng) (d : Dur) : Bool := Dur.le r.lo d && Dur.le d r.hi

/-- A single value as a range. -/
def Rng.exactly (d : Dur) : Rng := ⟨d, d⟩

/-- The violations of article 2 of the Code that article 10 distinguishes. -/
inductive Art2
  | a2_1 | a2_2 | a2_3 | a2_4 | a2_5 | a2_6 | a2_7 | a2_8 | a2_9 | a2_10 | a2_11
  deriving DecidableEq, Repr

/-! ## 10.1 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 1 (vigor 1900-01-01). All the athlete's results at the event may be disqualified, by decision of the event organiser, when the violation occurs during or in relation to the event. -/
def eventResultsMayBeDisqualified (violationDuringOrRelatedToEvent organiserDecides : Bool) : Bool :=
  violationDuringOrRelatedToEvent && organiserDecides

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 1.1 (vigor 1900-01-01). If the athlete shows no fault or negligence, results in other competitions may not be disqualified unless they may have been influenced by the violation. -/
def otherCompetitionResultsMayBeDisqualified (noFaultShown possiblyInfluenced : Bool) : Bool :=
  !noFaultShown || possiblyInfluenced

/-! ## 10.2 -/

/-- Facts that decide the period under 10.2 (violations of 2.1, 2.2, 2.6). -/
structure Case102 where
  /-- the violation involves a specific substance -/
  specificSubstance : Bool
  /-- the athlete or other person proved the violation was not intentional -/
  provedNotIntentional : Bool
  /-- the ADO proved the violation was intentional -/
  adoProvedIntentional : Bool

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.3 (vigor 1900-01-01). "Intencional": knew the conduct was a violation, or knew of a significant risk and manifestly disregarded it. -/
def intentionalConduct (knewViolation knewSignificantRisk disregardedRisk : Bool) : Bool :=
  knewViolation || (knewSignificantRisk && disregardedRisk)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.1.1, 2.1.2, 2.2 (vigor 1900-01-01). Base period for 2.1, 2.2, 2.6: 4 years for a non-specific substance unless the person proves no intent, or for a specific substance if the ADO proves intent; otherwise 2 years. -/
def basePeriod102 (c : Case102) : Dur :=
  if c.specificSubstance then
    (if c.adoProvedIntentional then .months 48 else .months 24)
  else
    (if c.provedNotIntentional then .months 24 else .months 48)

/-- How the 10.2.3 rules classify intent. -/
inductive NonIntent
  | none
  | presumed
  | deemed
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.3 (vigor 1900-01-01). Adverse finding for a substance prohibited only in competition: a specific substance used out of competition is presumed not intentional (rebuttable); a non-specific one used out of competition in a context unrelated to performance is not intentional. -/
def nonIntentFrom102_3 (onlyProhibitedInCompetition specificSubstance usedOutOfCompetition unrelatedToPerformance : Bool) : NonIntent :=
  if onlyProhibitedInCompetition && usedOutOfCompetition then
    (if specificSubstance then .presumed else if unrelatedToPerformance then .deemed else .none)
  else .none

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.3 (vigor 1900-01-01). Whether the violation counts as not intentional, given whether the ADO rebutted the presumption. -/
def effectivelyNotIntentional (n : NonIntent) (rebutted : Bool) : Bool :=
  match n with
  | .none => false
  | .presumed => !rebutted
  | .deemed => true

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.4.1 (vigor 1900-01-01). Recreational substance used out of competition and unrelated to performance: 3 months, which may go down to 1 month if an approved treatment programme was completed. -/
def recreationalOutOfCompetition (shownOutOfCompetitionUnrelated treatmentCompleted : Bool) : Option Rng :=
  if shownOutOfCompetitionUnrelated then
    some (if treatmentCompleted then ⟨.months 1, .months 3⟩ else Rng.exactly (.months 3))
  else none

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.4.1 (vigor 1900-01-01). A 3-month period under 10.2.4.1 is not subject to any 10.6 reduction. -/
def reduction10_6_allowed (periodFrom10_2_4_1 : Bool) : Bool := !periodFrom10_2_4_1

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 2.4.2 (vigor 1900-01-01). Recreational substance in competition, context shown unrelated to performance: not intentional for 10.2.1 and not a ground for aggravation under 10.4. -/
def recreationalInCompetitionNotIntentional (inCompetition shownUnrelated : Bool) : Bool :=
  inCompetition && shownUnrelated

/-! ## 10.3 -/

/-- Facts for 10.3.1 (violations of 2.3 or 2.5). -/
structure Case103_1 where
  /-- the violation is a failure to submit to sample collection -/
  failureToSubmit : Bool
  /-- the athlete proved the violation was not intentional -/
  provedNotIntentional : Bool
  /-- the person proved exceptional circumstances justifying a reduction -/
  exceptionalCircumstances : Bool
  /-- the case involves a protected person or a recreational athlete -/
  protectedOrRecreational : Bool

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.1 (vigor 1900-01-01). 2.3 and 2.5: 4 years; i) 2 years for a failure to submit proved unintentional; ii) 2 to 4 years with exceptional circumstances; iii) 0 to 2 years for a protected person or recreational athlete. -/
def range103_1 (c : Case103_1) : Rng :=
  if c.protectedOrRecreational then ⟨.months 0, .months 24⟩
  else if c.failureToSubmit && c.provedNotIntentional then Rng.exactly (.months 24)
  else if !c.failureToSubmit && c.exceptionalCircumstances then ⟨.months 24, .months 48⟩
  else Rng.exactly (.months 48)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.2 (vigor 1900-01-01). 2.4 (whereabouts): 2 years, down to 1 year by fault; no reduction if a pattern of last-minute changes or other conduct raises grave suspicion of avoiding tests. -/
def range103_2 (graveSuspicionOfAvoidingTests : Bool) : Rng :=
  if graveSuspicionOfAvoidingTests then Rng.exactly (.months 24) else ⟨.months 12, .months 24⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.3 (vigor 1900-01-01). 2.7 and 2.8 (trafficking, administration): 4 years to lifetime; with a protected person and by support personnel for a non-specific-substance violation, lifetime. -/
def range103_3 (protectedPerson supportPersonnel specificSubstance : Bool) : Rng :=
  if protectedPerson && supportPersonnel && !specificSubstance then Rng.exactly .lifetime
  else ⟨.months 48, .lifetime⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.3 (vigor 1900-01-01). Significant violations of 2.7 or 2.8 that may also breach non-sporting law must be reported to the competent authorities. -/
def mustReportToAuthorities (art : Art2) (significant mayBreachNonSportsLaw : Bool) : Bool :=
  (art == .a2_7 || art == .a2_8) && significant && mayBreachNonSportsLaw

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.4 (vigor 1900-01-01). 2.9 (complicity): at least 2 years, up to lifetime. -/
def range103_4 : Rng := ⟨.months 24, .lifetime⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.5 (vigor 1900-01-01). 2.10: 2 years, reducible to 1 year according to fault. -/
def range103_5 : Rng := ⟨.months 12, .months 24⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 3.6 (vigor 1900-01-01). 2.11: at least 2 years, up to lifetime. -/
def range103_6 : Rng := ⟨.months 24, .lifetime⟩

/-! ## 10.4 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 4 (vigor 1900-01-01). Aggravation is possible for every violation except 2.7, 2.8, 2.9 and 2.11, when the ADO shows aggravating circumstances, unless the person proves it was not intentional, and not in the 10.2.4.2 case. -/
def aggravationAllowed (art : Art2) (adoShowsAggravating provedNotIntentional recreationalInCompetitionUnrelated : Bool) : Bool :=
  adoShowsAggravating && !provedNotIntentional && !recreationalInCompetitionUnrelated &&
    !(art == .a2_7 || art == .a2_8 || art == .a2_9 || art == .a2_11)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 4 (vigor 1900-01-01). With aggravation the period may be increased by up to 2 years. -/
def aggravatedRange (art : Art2) (adoShowsAggravating provedNotIntentional recreationalInCompetitionUnrelated : Bool)
    (base : Dur) : Rng :=
  if aggravationAllowed art adoShowsAggravating provedNotIntentional recreationalInCompetitionUnrelated
  then ⟨base, base.add (.months 24)⟩ else Rng.exactly base

/-! ## 10.5, 10.6 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 5 (vigor 1900-01-01). No fault or negligence proved: the period of ineligibility is eliminated. -/
def periodAfterNoFault (noFaultProved : Bool) (applicable : Dur) : Dur :=
  if noFaultProved then .months 0 else applicable

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 6.1.1 (vigor 1900-01-01). Specific substance (not recreational) or specific method with no significant fault. -/
def cond10_6_1_1 (specificSubstanceNotRecreational specificMethod noSignificantFault : Bool) : Bool :=
  (specificSubstanceNotRecreational || specificMethod) && noSignificantFault

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 6.1.2 (vigor 1900-01-01). Contaminated product (not a recreational substance) with no significant fault. -/
def cond10_6_1_2 (contaminatedProduct recreationalSubstance noSignificantFault : Bool) : Bool :=
  contaminatedProduct && !recreationalSubstance && noSignificantFault

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 6.1.3 (vigor 1900-01-01). Protected person or recreational athlete, violation not related to recreational substances, with no significant fault. -/
def cond10_6_1_3 (protectedOrRecreational recreationalSubstance noSignificantFault : Bool) : Bool :=
  protectedOrRecreational && !recreationalSubstance && noSignificantFault

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 6.1 (vigor 1900-01-01). For 2.1, 2.2, 2.6 any of the three cases gives a range from a warning to 2 years; the reductions are mutually exclusive, not cumulative. -/
def range10_6_1 (art : Art2) (c1 c2 c3 : Bool) : Option Rng :=
  if (art == .a2_1 || art == .a2_2 || art == .a2_6) && (c1 || c2 || c3)
  then some ⟨.months 0, .months 24⟩ else none

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 6.2 (vigor 1900-01-01). Outside 10.6.1, with no significant fault shown: from half of the otherwise applicable period (at least 8 years if that would be lifetime) up to that period. -/
def range10_6_2 (noSignificantFault : Bool) (applicable : Dur) : Rng :=
  if noSignificantFault then
    ⟨(match applicable with | .months n => .months ((n + 1) / 2) | .lifetime => .months 96), applicable⟩
  else Rng.exactly applicable

/-! ## 10.7 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.1.1 (vigor 1900-01-01). The part of the period that must still be served after suspending for substantial assistance: at least a quarter (3/4 at most suspended), and 8 years when the applicable period is lifetime; WADA may agree to less in exceptional circumstances (10.7.1.2). -/
def minServedAfterAssistance (wadaExceptionalAgreement : Bool) (applicable : Dur) : Nat :=
  if wadaExceptionalAgreement then 0
  else match applicable with
    | .months n => (n + 3) / 4
    | .lifetime => 96

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.1.1 (vigor 1900-01-01). Who may suspend: the ADO before the appeal decision or the end of the appeal period; afterwards only with the authorisation of WADA and of the international federation. -/
def adoMaySuspendForAssistance (appealDecidedOrPeriodEnded wadaAuthorises ifAuthorises : Bool) : Bool :=
  !appealDecidedOrPeriodEnded || (wadaAuthorises && ifAuthorises)

/-- The consequences an ADO imposes. -/
inductive Consequence
  | ineligibility | disqualification | publication | prizeMoney
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.1.1 (vigor 1900-01-01). Disqualification and mandatory public disclosure cannot be suspended for assistance. -/
def suspendableForAssistance : Consequence → Bool
  | .disqualification => false
  | .publication => false
  | _ => true

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.1.1 (vigor 1900-01-01). The ADO that suspended consequences must reinstate them if the person stops cooperating fully and credibly. -/
def mustReinstate (stillCooperatesFullyAndCredibly : Bool) : Bool := !stillCooperatesFullyAndCredibly

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.2 (vigor 1900-01-01). Confession with no other reliable evidence, before notice of a sample collection (or, for violations other than 2.1, before the first notice under article 7): the period may be reduced but not below half. -/
def confessionAllowed (voluntary beforeNotice onlyReliableEvidence : Bool) : Bool :=
  voluntary && beforeNotice && onlyReliableEvidence

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.2 (vigor 1900-01-01). The floor after a confession: half of the applicable period; the text gives none for lifetime. -/
def confessionFloor (applicable : Dur) : Option Dur := applicable.halfFloor

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 7.3 (vigor 1900-01-01). Several grounds: the period is first set under 10.2, 10.3, 10.5, 10.6; a 10.7 reduction or suspension may not go below a quarter of it (none given for lifetime). -/
def floorAfter10_7 (periodAfter10_6 : Dur) : Option Dur := periodAfter10_6.quarterFloor

/-! ## 10.8 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 8.1 (vigor 1900-01-01). One year off a period of 4 or more years (including 10.4 aggravation) for confessing and accepting it within 20 days of the notice of the charge; no further reduction is allowed. -/
def earlyAdmissionPeriod (imposed : Dur) (confessedAndAccepted : Bool) (daysAfterChargeNotice : Nat) : Dur :=
  if confessedAndAccepted && daysAfterChargeNotice ≤ 20 && Dur.le (.months 48) imposed
  then imposed.minus12 else imposed

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 8.1 (vigor 1900-01-01). After the 10.8.1 reduction no other reduction applies. -/
def furtherReductionAllowed (got10_8_1 : Bool) : Bool := !got10_8_1

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 8.2 (vigor 1900-01-01). Case-resolution agreement: the agreed period must still be served for at least half, counted from the earlier of the acceptance of the sanction and the start of a provisional suspension that was respected. -/
def agreementMinServedMonths (agreedMonths : Nat) : Nat := (agreedMonths + 1) / 2

/-- The earlier of two dates. -/
def dateMin (a b : Date) : Date := if a ≤ b then a else b

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 8.2 (vigor 1900-01-01). Date from which the half in 10.8.2 is counted. -/
def agreementServedFrom (acceptedSanction : Date) (respectedProvisional : Option Date) : Date :=
  match respectedProvisional with
  | some d => dateMin acceptedSanction d
  | none => acceptedSanction

/-! ## 10.9 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.1.1 (vigor 1900-01-01). Second violation: the greater of 6 months and a period between the sum of the first period and the period the second would have as a first violation, and the double of the latter. -/
def secondViolationRange (first secondAsFirst : Dur) : Rng :=
  let a := first.add secondAsFirst
  let b := secondAsFirst.dbl
  ⟨Dur.max (.months 6) (Dur.min a b), Dur.max (.months 6) (Dur.max a b)⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.1.1 (vigor 1900-01-01). The asymmetric reading of the range of 9.1.1: from the sum up to the double. -/
def secondViolationRangeStrict (first secondAsFirst : Dur) : Rng :=
  ⟨Dur.max (.months 6) (first.add secondAsFirst), Dur.max (.months 6) secondAsFirst.dbl⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.1.2 (vigor 1900-01-01). Third violation: lifetime, except that if it meets the conditions of 10.5 or 10.6 or is a 2.4 violation, 8 years to lifetime. -/
def thirdViolationRange (meets10_5or10_6 is2_4 : Bool) : Rng :=
  if meets10_5or10_6 || is2_4 then ⟨.months 96, .lifetime⟩ else Rng.exactly .lifetime

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.2 (vigor 1900-01-01). A violation with no fault proved, or sanctioned under 10.2.4.1, is not a violation for 10.9. -/
def countsForMultipleViolations (noFaultProved sanctionedUnder10_2_4_1 : Bool) : Bool :=
  !noFaultProved && !sanctionedUnder10_2_4_1

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.3.1 (vigor 1900-01-01). A violation is a second one only if the ADO proves it came after notice under article 7 (or considerable efforts to notify) of the first; otherwise they are one first violation, sanctioned on the more serious. -/
def isSecondViolation (adoProvesAfterNoticeOrEfforts : Bool) : Bool := adoProvesAfterNoticeOrEfforts

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.3.1 (vigor 1900-01-01). When not a second violation, the sanction is that of the more serious of the two. -/
def singleFirstViolationPeriod (a b : Dur) : Dur := Dur.max a b

/-- Whether two dates are at least twelve calendar months apart. -/
def twelveMonthsApart (a b : Date) : Bool :=
  decide (a.key + 10000 ≤ b.key) || decide (b.key + 10000 ≤ a.key)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.3.2 (vigor 1900-01-01). An additional violation committed before notification, 12 months or more before or after the first notified one, is sanctioned as a stand-alone first violation and served consecutively. -/
def additionalViolationStandsAlone (adoShows : Bool) (additional firstNotified : Date) : Bool :=
  adoShows && twelveMonthsApart additional firstNotified

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.3.3 (vigor 1900-01-01). A 2.5 violation in connection with the control of an underlying violation is a stand-alone first violation, served consecutively. -/
def tamperingServedConsecutively (adoShows connectedToUnderlyingProcedure : Bool) : Bool :=
  adoShows && connectedToUnderlyingProcedure

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.3.4 (vigor 1900-01-01). A second or third violation during a suspension: periods served consecutively. -/
def servedConsecutivelyDuringSuspension (adoShows committedDuringSuspension : Bool) : Bool :=
  adoShows && committedDuringSuspension

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 9.4 (vigor 1900-01-01). Violations count as multiple only if they lie within the same ten-year period (inclusive). -/
def withinTenYears (a b : Date) : Bool :=
  decide (a.key ≤ b.key + 100000) && decide (b.key ≤ a.key + 100000)

/-! ## 10.10, 10.11, 10.12 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 10 (vigor 1900-01-01). A result obtained from the date of the adverse sample (or other violation) until the start of the provisional suspension or ineligibility is disqualified, unless fairness requires otherwise. -/
def laterResultDisqualified (result sampleOrViolation suspensionStart : Date) (fairnessRequiresOtherwise : Bool) : Bool :=
  decide (sampleOrViolation ≤ result) && decide (result < suspensionStart) && !fairnessRequiresOtherwise

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 11 (vigor 1900-01-01). Prize money recovered is redistributed, by position, to the athletes who would have been entitled had the violator not competed. -/
def redistribute (ranking : List Nat) (prizes : List Cents) (violator : Nat) : List (Nat × Cents) :=
  (ranking.filter (· ≠ violator)).zip prizes

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 12 (vigor 1900-01-01). Financial penalties need a rule of the ADO, the maximum applicable period already imposed, and proportionality; they are never a basis for reducing the suspension. -/
def financialPenaltyAllowed (ruleProvides proportional : Bool) (imposed maxApplicable : Dur) : Bool :=
  ruleProvides && proportional && Dur.le maxApplicable imposed

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 12 (vigor 1900-01-01). Cost recovery or financial penalty is no ground for reducing the suspension. -/
def financialPenaltyReducesSuspension : Bool := false

/-! ## 10.13 -/

/-- Dates that decide when a new period starts. -/
structure StartFacts where
  /-- last day of a period of ineligibility the person is already serving -/
  currentBanLastDay : Option Date
  /-- date of the final hearing decision, none if the hearing was waived or there was none -/
  finalHearingDecision : Option Date
  /-- date the suspension was accepted or otherwise imposed -/
  acceptedOrImposed : Date

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13 (vigor 1900-01-01). Start of the period: the day after the current period ends; otherwise the final hearing decision, or the acceptance/imposition date if no hearing. -/
def defaultStart (f : StartFacts) : Date :=
  match f.currentBanLastDay with
  | some d => d.addDays 1
  | none =>
    match f.finalHearingDecision with
    | some h => h
    | none => f.acceptedOrImposed

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.1 (vigor 1900-01-01). Earliest permitted start: with substantial delays not attributable to the person (and not while serving another period) it may go back to the sample date or the date of the last violation. -/
def earliestStart (f : StartFacts) (substantialDelayNotAttributable : Bool) (sampleOrLastViolation : Date) : Date :=
  match f.currentBanLastDay with
  | some _ => defaultStart f
  | none => if substantialDelayNotAttributable then sampleOrLastViolation else defaultStart f

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.1 (vigor 1900-01-01). A start date is permitted when it lies between the earliest start and the default start. -/
def startPermitted (f : StartFacts) (substantialDelayNotAttributable : Bool) (sampleOrLastViolation chosen : Date) : Bool :=
  decide (earliestStart f substantialDelayNotAttributable sampleOrLastViolation ≤ chosen) && decide (chosen ≤ defaultStart f)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.1 (vigor 1900-01-01). Results achieved during the period, retroactive start included, are disqualified. -/
def resultDuringPeriodDisqualified (result start finish : Date) : Bool :=
  decide (start ≤ result) && decide (result ≤ finish)

/-- A provisional suspension, imposed or accepted. -/
structure Provisional where
  effective : Date
  /-- accepted voluntarily rather than imposed -/
  voluntary : Bool
  /-- a voluntary acceptance was given in writing -/
  inWriting : Bool
  /-- the person respected it -/
  respected : Bool

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.2.1, 13.2.2, 13.2.3 (vigor 1900-01-01). Credit in days for a provisional suspension, up to the given date: only if respected (voluntary ones also in writing), and never for any day before its effective date. -/
def creditDays (p : Provisional) (upTo : Date) : Nat :=
  if p.respected && (!p.voluntary || p.inWriting) then upTo.toDays - p.effective.toDays else 0

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.2.1 (vigor 1900-01-01). Credit for a period served under a decision later appealed. -/
def creditServedPendingAppeal (daysServed : Nat) : Nat := daysServed

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.2 (vigor 1900-01-01). Days of ineligibility left after the credits. -/
def remainingDays (total provisionalCredit appealCredit : Nat) : Nat := total - (provisionalCredit + appealCredit)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 13.2.4 (vigor 1900-01-01). Team sports: the period starts at the final hearing decision (or acceptance/imposition if there was no hearing), unless justice requires otherwise; a team's provisional suspension is credited. -/
def teamStart (finalHearingDecision : Option Date) (acceptedOrImposed : Date) (justiceRequiresOtherwise : Bool) : Option Date :=
  if justiceRequiresOtherwise then none else some (finalHearingDecision.getD acceptedOrImposed)

/-! ## 10.14 -/

/-- An activity or competition the person wants to take part in. -/
structure Activity where
  /-- authorised or organised by a signatory, its member, a club of one, a professional league, an event organiser, or national-level elite sport funded by a government -/
  coveredByProhibition : Bool
  /-- an authorised anti-doping education or rehabilitation programme -/
  educationOrRehab : Bool
  /-- a local event not sanctioned by, nor under the authority of, a signatory or member -/
  localEventOutsideSignatories : Bool
  /-- the level could qualify the person, directly or indirectly, for (or earn points for) a national championship or international event -/
  couldQualify : Bool
  /-- involves working with protected persons -/
  involvesProtectedPersons : Bool
  /-- the person takes part as an athlete -/
  asAthlete : Bool

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.1 (vigor 1900-01-01). Participation is barred during ineligibility or provisional suspension, except education/rehabilitation programmes, and except local events as an athlete after 4 years of a period longer than 4 years when the event cannot lead to qualification and involves no protected persons. -/
def participationProhibited (a : Activity) (period : Dur) (monthsServed : Nat) : Bool :=
  a.coveredByProhibition && !a.educationOrRehab &&
    !(!(Dur.le period (.months 48)) && 48 ≤ monthsServed && a.asAthlete && a.localEventOutsideSignatories &&
      !a.couldQualify && !a.involvesProtectedPersons)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.1 (vigor 1900-01-01). The person stays subject to testing and to whereabouts requirements during the period. -/
def remainsSubjectToTesting (underIneligibilityOrProvisional : Bool) : Bool := underIneligibilityOrProvisional

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.2 (vigor 1900-01-01). Return to training: for the shorter of the last two months of the period and its last quarter (days). -/
def trainingWindowDays (periodDays twoMonthsDays : Nat) : Nat := Nat.min twoMonthsDays (periodDays / 4)

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.3 (vigor 1900-01-01). Breach of the participation ban: results disqualified and a new period of the same length as the original added, adjustable by fault down to a warning. -/
def breachNewPeriod (original : Dur) : Rng := ⟨.months 0, original⟩

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.3 (vigor 1900-01-01). The new period by default is as long as the original. -/
def breachDefaultPeriod (original : Dur) : Dur := original

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.3 (vigor 1900-01-01). A person who breaches a provisional suspension gets no credit for it. -/
def provisionalCreditKept (breachedProvisional : Bool) : Bool := !breachedProvisional

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.3 (vigor 1900-01-01). Support personnel or another person who helps someone breach the ban is sanctioned under 2.9. -/
def helperSanctionedUnder2_9 (helpedBreach : Bool) : Bool := helpedBreach

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 14.4 (vigor 1900-01-01). Financial support and sport-related benefits are withheld for any violation without a reduced sanction under 10.5 or 10.6. -/
def financialSupportWithheld (reducedUnder10_5or10_6 : Bool) : Bool := !reducedUnder10_5or10_6

/-! ## 10.15 -/

/-- Source: Lei 81/2021 [anexo2] art. 10 n.º 15 (vigor 1900-01-01). Automatic publication is a mandatory part of every sanction. -/
def withAutomaticPublication (components : List Consequence) : List Consequence :=
  if components.contains .publication then components else components ++ [.publication]

/-! ## Theorems -/

theorem basePeriod_two_or_four (c : Case102) : basePeriod102 c = .months 24 ∨ basePeriod102 c = .months 48 := by
  unfold basePeriod102; split <;> split <;> simp

/-- The four-year period needs an intent not disproved (non-specific) or proved (specific): never reached otherwise. -/
theorem four_years_iff (c : Case102) :
    basePeriod102 c = .months 48 ↔
      ((c.specificSubstance = false ∧ c.provedNotIntentional = false) ∨
       (c.specificSubstance = true ∧ c.adoProvedIntentional = true)) := by
  unfold basePeriod102
  cases c.specificSubstance <;> cases c.provedNotIntentional <;> cases c.adoProvedIntentional <;> simp

/-- A non-specific substance is subject to four years by default, a specific one to two: the burden flips. -/
theorem burden_flips (p i : Bool) :
    basePeriod102 ⟨false, false, i⟩ = .months 48 ∧ basePeriod102 ⟨true, p, false⟩ = .months 24 := by
  simp [basePeriod102]

/-- 10.2.4.1: the reduction to 1 month is only available after treatment; otherwise exactly 3 months. -/
theorem recreational_range (t : Bool) :
    recreationalOutOfCompetition true t = some (if t then ⟨.months 1, .months 3⟩ else Rng.exactly (.months 3)) := by
  simp [recreationalOutOfCompetition]

/-- 10.3.1: when i) applies and the person is also protected or recreational, 2 years lies in the 0-2 years of iii):
the order of precedence does not matter for that case. -/
theorem iii_contains_i : (range103_1 ⟨true, true, false, true⟩).mem (.months 24) = true ∧
    (Rng.exactly (.months 24)).mem (.months 24) = true := by decide

/-- 10.3.1: ii) (2 to 4 years) and iii) (0 to 2 years) share only the point 2 years. -/
theorem iii_meets_ii (d : Dur) :
    ((range103_1 ⟨false, false, true, false⟩).mem d && (range103_1 ⟨false, false, false, true⟩).mem d) = true →
      d = .months 24 := by
  intro h
  cases d with
  | lifetime => simp [range103_1, Rng.mem, Dur.le] at h
  | months n =>
    simp [range103_1, Rng.mem, Dur.le] at h
    have : n = 24 := by omega
    simp [this]

/-- 10.4: the aggravated range never exceeds the base by more than 24 months and never goes below it. -/
theorem aggravation_cap (art : Art2) (a p r : Bool) (base : Dur) :
    Dur.le base (aggravatedRange art a p r base).lo = true ∧
    Dur.le (aggravatedRange art a p r base).hi (base.add (.months 24)) = true := by
  unfold aggravatedRange Rng.exactly
  split
  · cases base <;> simp [Dur.le, Dur.add]
  · cases base <;> simp [Dur.le, Dur.add]

/-- 10.4: no aggravation for 2.7, 2.8, 2.9, 2.11. -/
theorem no_aggravation_for_trafficking (a p r : Bool) (base : Dur) :
    ∀ art, (art = .a2_7 ∨ art = .a2_8 ∨ art = .a2_9 ∨ art = .a2_11) →
      aggravatedRange art a p r base = Rng.exactly base := by
  intro art h
  rcases h with h | h | h | h <;> subst h <;> simp [aggravatedRange, aggravationAllowed]

/-- With a non-specific substance, no proof of absence of intent and aggravation, the ceiling is 6 years. -/
theorem max_period_2_1 (c : Case102) (h1 : c.specificSubstance = false) (h2 : c.provedNotIntentional = false) :
    (aggravatedRange .a2_1 true false false (basePeriod102 c)).hi = .months 72 := by
  simp [aggravatedRange, aggravationAllowed, basePeriod102, h1, h2, Dur.add]

/-- 10.6.1: for any article other than 2.1, 2.2 and 2.6 the reductions do not apply. -/
theorem no_10_6_1_outside (art : Art2) (h : art ≠ .a2_1 ∧ art ≠ .a2_2 ∧ art ≠ .a2_6) (c1 c2 c3 : Bool) :
    range10_6_1 art c1 c2 c3 = none := by
  obtain ⟨h1, h2, h3⟩ := h
  cases art <;> simp_all [range10_6_1]

/-- 10.6.2 followed by a 10.7 reduction: the lowest reachable period is a quarter of a half, so at least an eighth of the base. -/
theorem chain_floor_eighth (n : Nat) :
    ∃ m k, (Dur.months n).halfFloor = some (.months m) ∧ (Dur.months m).quarterFloor = some (.months k) ∧ n ≤ 8 * k := by
  refine ⟨(n + 1) / 2, ((n + 1) / 2 + 3) / 4, rfl, rfl, ?_⟩
  omega

/-- 10.7.1.1 floor is always at most the period, so suspension never exceeds the period. -/
theorem assistance_floor_le (w : Bool) (n : Nat) : minServedAfterAssistance w (.months n) ≤ n := by
  unfold minServedAfterAssistance; split <;> simp <;> omega

/-- 10.7.1.1: a lifetime period keeps at least 8 years unless WADA agrees otherwise. -/
theorem assistance_lifetime_floor : minServedAfterAssistance false .lifetime = 96 := rfl

/-- Finding that depends on the reading: for a lifetime period, the floors of 10.7.2 and 10.7.3 are
undefined if a fraction of a lifetime is not a length, unlike 10.6.2 and 10.7.1.1, which state 8
years (96 months). No gap if the 8 years apply by analogy, or if these rules do not reduce it. -/
theorem no_floor_for_lifetime :
    confessionFloor .lifetime = none ∧ floorAfter10_7 .lifetime = none ∧
    (range10_6_2 true .lifetime).lo = .months 96 ∧ minServedAfterAssistance false .lifetime = 96 := by
  simp [confessionFloor, floorAfter10_7, Dur.halfFloor, Dur.quarterFloor, range10_6_2, minServedAfterAssistance]

/-- 10.7.1.1: disqualification and publication are never suspendable; so no sanction with publication can have it suspended. -/
theorem publication_not_suspendable : suspendableForAssistance .publication = false ∧
    suspendableForAssistance .disqualification = false := ⟨rfl, rfl⟩

/-- 10.8.1: only periods of 4 years or more, and only within 20 days, are reduced; the reduction is exactly one year. -/
theorem early_admission_exact (n d : Nat) (h : d ≤ 20) (hn : 48 ≤ n) :
    earlyAdmissionPeriod (.months n) true d = .months (n - 12) := by
  simp [earlyAdmissionPeriod, Dur.le, Dur.minus12, h, hn]

theorem early_admission_late (n d : Nat) (h : 21 ≤ d) :
    earlyAdmissionPeriod (.months n) true d = .months n := by
  have : ¬ d ≤ 20 := by omega
  simp [earlyAdmissionPeriod, this]

theorem early_admission_short (n d : Nat) (hn : n < 48) :
    earlyAdmissionPeriod (.months n) true d = .months n := by
  have : ¬ 48 ≤ n := by omega
  simp [earlyAdmissionPeriod, Dur.le, this]

theorem max_months (a b : Nat) : Dur.max (.months a) (.months b) = .months (max a b) := by
  unfold Dur.max Dur.le
  by_cases h : a ≤ b <;> simp [h] <;> omega

theorem min_months (a b : Nat) : Dur.min (.months a) (.months b) = .months (min a b) := by
  unfold Dur.min Dur.le
  by_cases h : a ≤ b <;> simp [h] <;> omega

theorem le_max_left' (x y : Dur) : Dur.le x (Dur.max x y) = true := by
  cases x with
  | lifetime => cases y <;> simp [Dur.max, Dur.le]
  | months a =>
    cases y with
    | lifetime => simp [Dur.max, Dur.le]
    | months b => rw [max_months]; simp [Dur.le]; omega

/-- 10.9.1.1: the period for a second violation is never under 6 months. -/
theorem second_violation_min_six (f s : Dur) : Dur.le (.months 6) (secondViolationRange f s).lo = true := by
  unfold secondViolationRange
  exact le_max_left' _ _

/-- 10.9.1.1: with a first period longer than the period the second would have alone, the asymmetric reading
(from the sum to the double) gives an empty range: the sum exceeds the double. -/
theorem strict_reading_inverted (f s : Nat) (h : s < f) (h6 : 6 ≤ s + s) :
    (secondViolationRangeStrict (.months f) (.months s)).lo = .months (f + s) ∧
    (secondViolationRangeStrict (.months f) (.months s)).hi = .months (s + s) ∧ s + s < f + s := by
  refine ⟨?_, ?_, by omega⟩
  · simp only [secondViolationRangeStrict, Dur.add, max_months]
    congr 1; omega
  · simp only [secondViolationRangeStrict, Dur.dbl, Dur.add, max_months]
    congr 1; omega

/-- 10.9.1.1: for the symmetric reading the range is never empty. -/
theorem second_violation_nonempty (f s : Nat) :
    Dur.le (secondViolationRange (.months f) (.months s)).lo (secondViolationRange (.months f) (.months s)).hi = true := by
  simp only [secondViolationRange, Dur.dbl, Dur.add, max_months, min_months, Dur.le]
  simp only [decide_eq_true_eq]
  omega

/-- 10.9.1.2: a third violation is lifetime unless it meets 10.5/10.6 or is a 2.4 violation, then at least 8 years. -/
theorem third_violation_floor (a b : Bool) :
    (thirdViolationRange a b).lo = (if a || b then .months 96 else .lifetime) := by
  unfold thirdViolationRange Rng.exactly; split <;> rfl

/-- 10.9.4: the ten-year window is symmetric in the two dates. -/
theorem within_ten_years_symm (a b : Date) : withinTenYears a b = withinTenYears b a := by
  unfold withinTenYears; exact Bool.and_comm _ _

/-- 10.10: nothing before the sample date and nothing from the start of the suspension on. -/
theorem later_result_window (r s t : Date) (f : Bool) (h : laterResultDisqualified r s t f = true) :
    s ≤ r ∧ r < t := by
  simp [laterResultDisqualified] at h
  exact ⟨h.1.1, h.1.2⟩

/-- 10.11 helper: zipping with enough athletes keeps the total of the prizes. -/
theorem zip_prizes_sum : ∀ (l : List Nat) (p : List Cents), p.length ≤ l.length →
    ((l.zip p).map Prod.snd).sum = p.sum
  | _, [], _ => by simp
  | [], _ :: _, h => by simp at h
  | _ :: l, q :: p, h => by
    simp only [List.zip_cons_cons, List.map_cons, List.sum_cons]
    rw [zip_prizes_sum l p (by simpa using h)]

/-- 10.11: if enough other athletes remain, the whole prize money is redistributed. -/
theorem redistribute_total (r : List Nat) (p : List Cents) (v : Nat)
    (h : p.length ≤ (r.filter (· ≠ v)).length) :
    ((redistribute r p v).map Prod.snd).sum = p.sum := zip_prizes_sum _ _ h

/-- 10.11: the violator never receives redistributed prize money. -/
theorem violator_gets_nothing (r : List Nat) (p : List Cents) (v : Nat) :
    ∀ x ∈ redistribute r p v, x.1 ≠ v := by
  intro x hx
  have := List.of_mem_zip hx
  have h := this.1
  simp [List.mem_filter] at h
  exact h.2

/-- 10.12: a financial penalty is impossible unless the imposed suspension is at least the maximum applicable. -/
theorem financial_needs_max (a b : Bool) (i m : Dur) (h : financialPenaltyAllowed a b i m = true) :
    Dur.le m i = true := by
  simp [financialPenaltyAllowed] at h
  exact h.2

/-- 10.13.2.3: no credit for days before the effective date; credit never exceeds the days since it. -/
theorem credit_not_before_effective (p : Provisional) (u : Date) (h : u.toDays ≤ p.effective.toDays) :
    creditDays p u = 0 := by
  unfold creditDays; split <;> omega

theorem credit_le_elapsed (p : Provisional) (u : Date) : creditDays p u ≤ u.toDays - p.effective.toDays := by
  unfold creditDays; split <;> omega

/-- 10.13.2.1: a provisional suspension that is not respected gives no credit. -/
theorem no_credit_if_not_respected (e : Date) (v w : Bool) (u : Date) :
    creditDays ⟨e, v, w, false⟩ u = 0 := by simp [creditDays]

/-- 10.13.2.2: a voluntary provisional suspension not in writing gives no credit, even if respected. -/
theorem no_credit_unwritten (e : Date) (u : Date) : creditDays ⟨e, true, false, true⟩ u = 0 := by
  simp [creditDays]

/-- 10.13: credit never makes the remaining period negative or larger than the total. -/
theorem remaining_le_total (t c a : Nat) : remainingDays t c a ≤ t := by
  unfold remainingDays; omega

/-- 10.13: while already serving a period, the start is the next day and 10.13.1 cannot bring it forward. -/
theorem no_retroactive_while_serving (f : StartFacts) (d : Date) (h : f.currentBanLastDay = some d) (b : Bool) (s : Date) :
    earliestStart f b s = defaultStart f := by
  simp [earliestStart, h]

/-- 10.14.1: the local-event exception needs a period of more than 4 years. -/
theorem local_exception_needs_over_4_years (a : Activity) (n m : Nat) (hn : n ≤ 48)
    (hc : a.coveredByProhibition = true) (he : a.educationOrRehab = false) :
    participationProhibited a (.months n) m = true := by
  simp [participationProhibited, hc, he, Dur.le, hn]

/-- 10.14.1: a lifetime period is "superior a 4 anos", so the exception is open after 4 years served. -/
theorem local_exception_for_lifetime (a : Activity) (hc : a.coveredByProhibition = true) (he : a.educationOrRehab = false)
    (hl : a.localEventOutsideSignatories = true) (hq : a.couldQualify = false) (hp : a.involvesProtectedPersons = false)
    (ha : a.asAthlete = true) :
    participationProhibited a .lifetime 48 = false := by
  simp [participationProhibited, hc, he, hl, hq, hp, ha, Dur.le]

/-- 10.14.2: the training window is at most two months and at most a quarter of the period. -/
theorem training_window_bounds (p t : Nat) : trainingWindowDays p t ≤ t ∧ trainingWindowDays p t ≤ p / 4 := by
  exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

/-- 10.14.2: the two-month limb binds only for periods of at least four times the two months. -/
theorem training_window_two_months_binds (p t : Nat) (h : 4 * t ≤ p) : trainingWindowDays p t = t := by
  unfold trainingWindowDays; apply Nat.min_eq_left; omega

/-- 10.14.3: the default new period equals the original and lies in the permitted range. -/
theorem breach_default_in_range (d : Dur) : (breachNewPeriod d).mem (breachDefaultPeriod d) = true := by
  cases d <;> simp [breachNewPeriod, breachDefaultPeriod, Rng.mem, Dur.le]

/-- 10.15 with 10.7.1.1: every sanction contains the publication, and that component cannot be suspended. -/
theorem publication_always_present (c : List Consequence) :
    Consequence.publication ∈ withAutomaticPublication c ∧ suspendableForAssistance .publication = false := by
  refine ⟨?_, rfl⟩
  unfold withAutomaticPublication
  split
  · simpa using ‹c.contains .publication = true›
  · simp

end Law.Acts.Lei_81_2021.P004
