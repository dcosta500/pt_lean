import Law.Common

/-!
# Varios 1868: Lei 11/1996 (non-permanent parish officers), Lei 64/2011 (CReSAP), Lei 7/2012 (court-fee incentive),
Lei 75/2021 (right to be forgotten), Portaria 8-B/2007 (unemployment benefit), Portaria 148/2014 (private-security
training), Portaria 157/2016 (Rede Rural Nacional support)

## Articles formalized
* Lei 11/1996 art. 7 (monthly compensation: 12 / 10 / 9 % of the reference remuneration by electorate; 80 % for
  treasurers and secretaries; only outside the permanent regime), art. 8 (attendance vouchers: 7 % and 5 % of the
  art. 7 n.º 1 amount), art. 9 (time off: 36 h for the president; 27 / 18 / 18 h for two / two / one members;
  24 h notice).
* Lei 64/2011 anexo art. 5 (composition: 3-5 permanent members, 2 substitutes per non-permanent member, 20-50 experts,
  10 % INA), art. 6 (5 / 4 / 3-year terms, cooling-off of an equal period, president gender alternation, 33 % of each
  gender among permanent members), art. 8 (cessation causes; vacancy filled within 15 days), art. 14 (majority of
  members present with casting vote; two-thirds attendance quorum for art. 11 a), c), g)).
* Lei 7/2012 art. 5 (fee waiver for proceedings filed by publication and extinguished within one year of entry into
  force), art. 9 (entry into force 45 days after publication on 2012-02-13).
* Lei 75/2021 art. 2 (definitions; 60 % disability threshold), art. 3 (protections; 10 / 5 / 2-year waiting periods;
  extension to natural-person business credit), art. 7 n.º 1 (one-year regulation deadline).
* Portaria 8-B/2007 art. 7 (24-month window plus month-of-unemployment and unused-holiday days), art. 9 (calendar-year
  counting of five-year groups, event year included), art. 18 (suspension of the claim period).
* Portaria 148/2014 art. 7 (when refresher training is compulsory), art. 19-A (180 h), art. 22 (200 h, 60 h refresher
  over 7 of the 16 subjects, 30-day instruction, 12.º ano), art. 23 (5 / 10 working days), art. 28 (90 days).
* Portaria 157/2016 art. 8 (eligibility; dissemination plan at most two years), art. 11 (3-year record keeping or
  longer legal period; interim report for plans over 18 months; start proof with extension), art. 12 (100 % grant;
  3 % flat rate for indirect costs).

## Modelling choices and readings
* Percentages are `Rate` (milli-percent). The art. 7/8 rates are composed exactly (`derived_rates_exact`).
* The reference remuneration of the câmara president (art. 7 n.º 1) and the prazo de garantia / claim period of
  DL 220/2006 (art. 22, 77, not read) are parameters.
* «mais de dois anos» (Portaria 148/2014 art. 7 n.º 4 b)) and «um ano após» (Lei 7/2012 art. 5) are calendar
  anniversaries (same day and month, later year).
* Lei 64/2011 art. 5 n.º 6: «10 % da bolsa» is read as a floor, `10 * ina ≥ bolsa` (rounded up). Art. 6 n.º 4:
  «representação mínima de 33 %» is read as `100 * count ≥ 33 * n` for each gender. Terms are in months.
* Lei 64/2011 art. 14 n.º 1: «maioria dos membros presentes» read literally as more than half of those present
  (abstentions count against); the casting vote applies on an exact half.
* Portaria 8-B/2007 art. 7 n.º 2: neutralised months are skipped, so the 24-month window extends back by their
  number (the «períodos ... anteriores e posteriores» relevant). Art. 9 n.º 2: the event year counts when it has a
  registration.
* Portaria 8-B/2007 art. 18 n.º 1 a): the suspension itself comes from DL 220/2006 art. 77 n.º 3 (not read); only the
  outcome (stays suspended / resumes on the deliberation date) and the start of suspension in b) are encoded.
* Working-day deadlines are working-day indices; calendar-day deadlines use `Date.addDays`.

## Notes (not findings)
* Lei 75/2021 art. 3 n.º 1 b) already bars credit institutions and insurers from collecting the originating health
  information with no waiting period, while n.º 2 bars a wider list of entities only after 10 / 5 / 2 years. Read
  together, the waiting periods bite only on the entities outside n.º 1 (or n.º 1 is read as qualified by n.º 2);
  both encoded separately, not claimed as a finding.
* Lei 75/2021 art. 3 n.º 2 b) (five years before age 21) applies to «patologia superada» only; mitigated cases stay at
  two years of treatment (c)).
* Portaria 157/2016 art. 11 n.º 1 j) (interim report for plans over 18 months) only bites for 19-24 month plans,
  since art. 8 n.º 3 caps plans at two years (`interim_report_window`).
* Portaria 148/2014 art. 22 n.º 4 j) lacks its final semicolon; immaterial.

## Findings
* `art9_overlap_exactly_20000`, `art9_readings_differ_at_20000` (depend on the reading): Lei 11/1996
  art. 9 a) covers the «freguesias com 20000 ou mais eleitores» and b) those «com mais de 5000 e até
  20000 eleitores», so exactly 20 000 electors is in both. If both apply, the two members other than
  the president have 27 h under a) and 18 h under b). If a), which names that number as its lower
  bound, prevails over b), they have 27 h and the defect disappears; art. 7 n.º 1, on the monthly
  compensation, does put 20 000 only in the top bracket («mais de 5000 e menos de 20000 eleitores»
  in b)), `art7_20000_top_only`. No paragraph of art. 9 says which prevails.

## Left out
* Lei 64/2011 [decreto] art. 6 (transitional regime, spent on 2013-12-31): triaged `superseded`.
* Qualitative appointment criteria (Lei 64/2011 art. 5 n.º 2-4), lists of course subjects other than the art. 22
  refresher subset, the documentary obligations of Portaria 157/2016 art. 11 n.º 1 a), c)-i), k) (Bool inputs only).
-/

namespace Law.Acts.Varios.P1868

open Law

/-! ## Lei 11/1996 -/

/-- Source: Lei 11/1996 [corpo] art. 7 n.º 1 (vigor 2004-08-18). Index of the president's monthly compensation
(milli-percent of the remuneration of a câmara president of a municipality under 10 000 electors), by electorate:
a) ≥ 20 000 -> 12 %; b) > 5 000 and < 20 000 -> 10 %; c) the rest -> 9 %. -/
def presidentRate (electors : Nat) : Rate :=
  if electors ≥ 20000 then 12000 else if electors > 5000 then 10000 else 9000

/-- Source: Lei 11/1996 [corpo] art. 7 n.º 1 (vigor 2004-08-18). Monthly compensation of a junta president not in
the permanent regime (none if permanent); units 10⁻⁵ cent. -/
def presidentComp (refRemun : Cents) (electors : Nat) (permanent : Bool) : Option Int :=
  if permanent then none else some (scaled refRemun (presidentRate electors))

/-- Source: Lei 11/1996 [corpo] art. 7 n.º 2 (vigor 2004-08-18). Treasurers and secretaries not in the permanent
regime: 80 % of the president's compensation (index composed exactly). -/
def officerRate (electors : Nat) : Rate := presidentRate electors * 80 / 100

/-- Source: Lei 11/1996 [corpo] art. 7 n.º 2 (vigor 2004-08-18). Treasurer / secretary compensation, none if
permanent. -/
def officerComp (refRemun : Cents) (electors : Nat) (permanent : Bool) : Option Int :=
  if permanent then none else some (scaled refRemun (officerRate electors))

/-- Source: Lei 11/1996 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Attendance voucher per meeting for junta members
who are not treasurer or secretary: 7 % of the art. 7 n.º 1 amount. -/
def vogalVoucherRate (electors : Nat) : Rate := presidentRate electors * 7 / 100

/-- Source: Lei 11/1996 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Attendance voucher per meeting for members of the
assembleia de freguesia: 5 % of the art. 7 n.º 1 amount. -/
def assemblyVoucherRate (electors : Nat) : Rate := presidentRate electors * 5 / 100

/-- Source: Lei 11/1996 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Vouchers are per ordinary or extraordinary
meeting; total for `meetings` meetings (units 10⁻⁵ cent). -/
def vouchersTotal (refRemun : Cents) (rate : Rate) (meetings : Nat) : Int := scaled refRemun rate * meetings

theorem derived_rates_exact (e : Nat) :
    presidentRate e * 80 % 100 = 0 ∧ presidentRate e * 7 % 100 = 0 ∧ presidentRate e * 5 % 100 = 0 := by
  unfold presidentRate; split <;> (try split) <;> decide

theorem presidentRate_monotone (a b : Nat) (h : a ≤ b) : presidentRate a ≤ presidentRate b := by
  unfold presidentRate Rate at *
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- For the compensation of art. 7 n.º 1, exactly 20 000 electors is only in the top bracket, unlike
in art. 9. -/
theorem art7_20000_top_only : presidentRate 20000 = 12000 ∧ presidentRate 19999 = 10000 ∧
    presidentRate 5000 = 9000 ∧ presidentRate 5001 = 10000 := by decide

/-- Source: Lei 11/1996 [corpo] art. 9 a) (vigor 1900-01-01). Bracket a): 20 000 or more electors. -/
def art9A (e : Nat) : Prop := e ≥ 20000
/-- Source: Lei 11/1996 [corpo] art. 9 b) (vigor 1900-01-01). Bracket b): more than 5 000 and up to 20 000. -/
def art9B (e : Nat) : Prop := 5000 < e ∧ e ≤ 20000

/-- Source: Lei 11/1996 [corpo] art. 9 (vigor 1900-01-01). Monthly time off (hours) for the president and for each
of the other members entitled, with the number of such members; `aFirst` selects which bracket prevails where a)
and b) overlap. Only members not in the permanent regime. -/
structure TimeOff where
  presidentHours : Nat
  otherMembers : Nat
  otherHours : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 11/1996 [corpo] art. 9 a)-c) (vigor 1900-01-01). Time off by bracket. -/
def timeOff (aFirst : Bool) (e : Nat) : TimeOff :=
  let a : TimeOff := ⟨36, 2, 27⟩
  let b : TimeOff := ⟨36, 2, 18⟩
  let c : TimeOff := ⟨36, 1, 18⟩
  if aFirst then (if e ≥ 20000 then a else if e > 5000 then b else c)
  else (if 5000 < e ∧ e ≤ 20000 then b else if e ≥ 20000 then a else c)

/-- Source: Lei 11/1996 [corpo] art. 9 (vigor 1900-01-01). The employer must be warned 24 hours ahead; hours are
on a common clock; entitlement only outside the permanent regime. -/
def timeOffAllowed (permanent : Bool) (noticeHour absenceHour : Nat) : Bool :=
  !permanent && decide (noticeHour + 24 ≤ absenceHour)

/-- Finding (depends on the reading): the brackets a) and b) of art. 9 share exactly 20 000
electors. There is no defect if a) prevails there. -/
theorem art9_overlap_exactly_20000 (e : Nat) : (art9A e ∧ art9B e) ↔ e = 20000 := by
  unfold art9A art9B; omega

/-- Finding (depends on the reading): at 20 000 electors the two other members have 27 h if a)
prevails and 18 h if b) does. For any other number the choice changes nothing. -/
theorem art9_readings_differ_at_20000 :
    (timeOff true 20000).otherHours = 27 ∧ (timeOff false 20000).otherHours = 18 ∧
    ∀ e, e ≠ 20000 → timeOff true e = timeOff false e := by
  refine ⟨by decide, by decide, ?_⟩
  intro e h
  unfold timeOff
  by_cases h1 : e ≥ 20000
  · have h3 : ¬(5000 < e ∧ e ≤ 20000) := by omega
    simp [h1, h3]
  · by_cases h2 : e > 5000
    · have h3 : (5000 < e ∧ e ≤ 20000) := by omega
      simp [h1, h2, h3.2]
    · have h3 : ¬(5000 < e ∧ e ≤ 20000) := by omega
      simp [h1, h2]

/-! ## Lei 64/2011 (anexo A, CReSAP) -/

/-- Source: Lei 64/2011 [anexo] art. 5 n.º 1, 5, 6 (vigor 2015-10-01). Valid composition: one president, 3 to 5
permanent members, one non-permanent member per ministry with two substitutes each, an expert pool of 20 to 50 of
whom at least 10 % are indicated by INA. -/
def validComposition (permanentVogais ministries nonPermanent substitutes pool inaExperts : Nat) : Bool :=
  decide (3 ≤ permanentVogais ∧ permanentVogais ≤ 5 ∧ nonPermanent = ministries ∧
    substitutes = 2 * nonPermanent ∧ 20 ≤ pool ∧ pool ≤ 50 ∧ 10 * inaExperts ≥ pool ∧ inaExperts ≤ pool)

theorem ina_experts_needed (pool : Nat) (h1 : 20 ≤ pool) (h2 : pool ≤ 50) :
    (∀ i, 10 * i ≥ pool → 2 ≤ i) ∧ 10 * ((pool + 9) / 10) ≥ pool ∧ (pool + 9) / 10 ≤ 5 := by
  refine ⟨fun i hi => by omega, by omega, by omega⟩

inductive Office | president | permanentVogal | nonPermanent | expert
  deriving DecidableEq, Repr

/-- Source: Lei 64/2011 [anexo] art. 6 n.º 1-2 (vigor 2015-10-01). Term in months: president 5 years, permanent
members 4 years, non-permanent members, substitutes and experts 3 years. -/
def termMonths : Office → Nat
  | .president => 60
  | .permanentVogal => 48
  | .nonPermanent => 36
  | .expert => 36

/-- Source: Lei 64/2011 [anexo] art. 6 n.º 1-2 (vigor 2015-10-01). The same holder cannot be reappointed to the
same office before an equal period has elapsed since the end of the term (month indices). -/
def mayReappoint (o : Office) (prevEnd newStart : Nat) : Bool := decide (prevEnd + termMonths o ≤ newStart)

inductive Gender | f | m
  deriving DecidableEq, Repr

/-- Source: Lei 64/2011 [anexo] art. 6 n.º 4 (vigor 2015-10-01). Gender alternation in the president's appointment
and at least 33 % of each gender among the permanent members. -/
def genderRulesOk (prevPresident newPresident : Gender) (women men : Nat) : Bool :=
  decide (prevPresident ≠ newPresident) && decide (100 * women ≥ 33 * (women + men)) &&
    decide (100 * men ≥ 33 * (women + men))

/-- With 3 permanent members the split is 1/2 or 2/1; with 4 it must be 2/2; with 5 it must be 2/3 or 3/2. -/
theorem gender_quota_splits :
    (∀ w : Fin 4, (decide (100 * w.val ≥ 33 * 3) && decide (100 * (3 - w.val) ≥ 33 * 3)) =
      (w.val == 1 || w.val == 2)) ∧
    (∀ w : Fin 5, (decide (100 * w.val ≥ 33 * 4) && decide (100 * (4 - w.val) ≥ 33 * 4)) = (w.val == 2)) ∧
    (∀ w : Fin 6, (decide (100 * w.val ≥ 33 * 5) && decide (100 * (5 - w.val) ≥ 33 * 5)) =
      (w.val == 2 || w.val == 3)) := by
  decide +kernel

inductive Cessation | termEnd | death | permanentIncapacity | longIncapacity | resignation | supervening
  deriving DecidableEq, Repr

/-- Source: Lei 64/2011 [anexo] art. 8 n.º 1 b) (vigor 1900-01-01). Resignation is effective only by written
declaration to the Commission; the other causes operate by themselves. -/
def cessationEffective (c : Cessation) (writtenDeclaration : Bool) : Bool :=
  match c with
  | .resignation => writtenDeclaration
  | _ => true

/-- Source: Lei 64/2011 [anexo] art. 8 n.º 2 (vigor 1900-01-01). A vacancy for an art. 8 n.º 1 cause other than the
end of the term must be filled within 15 days of its occurrence. -/
def vacancyDeadline (c : Cessation) (occurred : Date) : Option Date :=
  if c = .termEnd then none else some (occurred.addDays 15)

/-- Source: Lei 64/2011 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Deliberation by majority of members present
(more than half), president's casting vote on an exact half. -/
def deliberationPasses (present yes : Nat) (presidentYes : Bool) : Bool :=
  decide (2 * yes > present) || (decide (2 * yes = present) && presidentYes)

/-- Source: Lei 64/2011 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Matters of art. 11 a), c) and g) need at least
two thirds of the members present. -/
def quorumOk (reinforcedMatter : Bool) (members present : Nat) : Bool :=
  !reinforcedMatter || decide (3 * present ≥ 2 * members)

/-- Abstentions count against: 3 yes, 2 no, 2 abstentions out of 7 present fails. -/
theorem abstentions_block : deliberationPasses 7 3 true = false := by decide

/-! ## Lei 7/2012 -/

/-- Source: Lei 7/2012 [decreto] art. 9 (vigor 1900-01-01). Publication date (DR n.º 31/2012 of 2012-02-13). -/
def publication7_2012 : Date := ⟨2012, 2, 13⟩

/-- Source: Lei 7/2012 [decreto] art. 9 (vigor 1900-01-01). Entry into force 45 days after publication. -/
def entryIntoForce7_2012 : Date := publication7_2012.addDays 45

theorem entryIntoForce7_2012_eq : entryIntoForce7_2012 = ⟨2012, 3, 29⟩ := by decide +kernel

/-- Calendar anniversary `n` years later. -/
def plusYears (t : Date) (n : Nat) : Date := { t with y := t.y + n }

inductive ExtinctionAct | withdrawClaim | withdrawInstance | confession | settlement
  deriving DecidableEq, Repr

/-- Source: Lei 7/2012 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Fee waiver: the proceeding entered court (or
arises from an injunction requested) by the publication date and ends by withdrawal, confession or settlement
presented within one year of entry into force; the waiver covers the party(ies) whose act ended it. -/
def feeWaiver (filedOrRequested : Date) (act : Option ExtinctionAct) (actDate : Date) : Bool :=
  act.isSome && decide (filedOrRequested ≤ publication7_2012) &&
    decide (actDate ≤ plusYears entryIntoForce7_2012 1)

/-- Source: Lei 7/2012 [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). Consequences of the waiver: no refund of costs
already paid; no bill of costs unless justified reason; remuneration of intervening entities and enforcement
agents remains due. -/
structure WaiverEffects where
  refund : Bool
  billDrawnUp : Bool
  agentFeesDue : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 7/2012 [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). Effects of a granted waiver. -/
def waiverEffects (justifiedReason : Bool) : WaiverEffects := ⟨false, justifiedReason, true⟩

theorem waiver_last_day :
    feeWaiver ⟨2012, 2, 13⟩ (some .settlement) ⟨2013, 3, 29⟩ = true ∧
    feeWaiver ⟨2012, 2, 13⟩ (some .settlement) ⟨2013, 3, 30⟩ = false ∧
    feeWaiver ⟨2012, 2, 14⟩ (some .settlement) ⟨2012, 6, 1⟩ = false := by decide

/-! ## Lei 75/2021 -/

/-- Source: Lei 75/2021 [corpo] art. 2 n.º 1 b) (vigor 2026-05-02). Overcame disability: proven past disability of
at least 60 % and present incapacity below that threshold after recovery. -/
def overcameDisability (pastPct presentPct : Nat) (proven recovered : Bool) : Bool :=
  proven && recovered && decide (pastPct ≥ 60) && decide (presentPct < 60)

inductive Situation
  /-- art. 2 n.º 1 a)/b): overcome, with age at the pathology. -/
  | overcome (ageAtPathology : Nat)
  /-- art. 2 n.º 1 c): mitigated (ongoing effective treatment). -/
  | mitigated
  deriving DecidableEq, Repr

/-- Source: Lei 75/2021 [corpo] art. 3 n.º 2 a)-c) (vigor 2026-05-02). Waiting period in months: 10 years after the
end of the protocol; 5 years if the overcome pathology occurred before 21; 2 years of continued effective
protocol for mitigated situations. -/
def waitingMonths : Situation → Nat
  | .overcome age => if age < 21 then 60 else 120
  | .mitigated => 24

/-- Source: Lei 75/2021 [corpo] art. 3 n.º 2 (vigor 2026-05-02). Pre-contractual collection of the health
information is barred once the waiting period has run uninterruptedly. -/
def collectionBarred (s : Situation) (monthsElapsed : Nat) (uninterrupted : Bool) : Bool :=
  uninterrupted && decide (monthsElapsed ≥ waitingMonths s)

/-- Source: Lei 75/2021 [corpo] art. 3 n.º 1 (vigor 2026-05-02). For consumers who overcame or mitigated the
situation: no premium increase or exclusion of cover, and no collection by credit institutions or insurers of the
originating health information (no waiting period stated). -/
def art3n1Protected (overcomeOrMitigated isConsumer : Bool) : Bool := overcomeOrMitigated && isConsumer

/-- Source: Lei 75/2021 [corpo] art. 3 n.º 1, 3 (vigor 2026-05-02). Contracts covered: housing or consumer credit
and associated insurance; also business credit taken by a natural person and its associated insurance. -/
inductive Contract | housingCredit | consumerCredit | businessCredit (naturalPerson : Bool) | associatedInsurance
  deriving DecidableEq, Repr

/-- Source: Lei 75/2021 [corpo] art. 3 n.º 1, 3 (vigor 2026-05-02). Whether the contract is within scope. -/
def inScope : Contract → Bool
  | .housingCredit | .consumerCredit | .associatedInsurance => true
  | .businessCredit np => np

theorem waiting_order (a : Nat) :
    waitingMonths .mitigated < waitingMonths (.overcome a) ∧ waitingMonths (.overcome a) ≤ 120 := by
  by_cases h : a < 21 <;> simp [waitingMonths, h]

/-- Cliff at 21: a pathology at 20 waits half as long as one at 21. -/
theorem age21_cliff : waitingMonths (.overcome 20) = 60 ∧ waitingMonths (.overcome 21) = 120 := by decide

/-- Source: Lei 75/2021 [corpo] art. 7 n.º 1 (vigor 2024-01-01). The Government regulates within one year of the
law's entry into force (date is a parameter). -/
def regulationDeadline (entryIntoForce : Date) : Date := plusYears entryIntoForce 1

/-! ## Portaria 8-B/2007 -/

/-- Source: Portaria 8-B/2007 [corpo] art. 7 n.º 1-2 (vigor 2026-08-28). Months looked back: the 24 civil months
before unemployment, extended by the months neutralised under n.º 2 (provisional invalidity pension, occupational
risks). -/
def windowMonths (neutralisedMonths : Nat) : Nat := 24 + neutralisedMonths

/-- Source: Portaria 8-B/2007 [corpo] art. 7 n.º 1 a)-b) (vigor 2026-08-28). The prazo de garantia (`required`
days, DL 220/2006 art. 22, a parameter) is met from the window; only if needed, days worked in the month of
unemployment and accrued untaken holidays are added. -/
def guaranteeMet (required windowDays monthDays holidayDays : Nat) : Bool :=
  decide (windowDays ≥ required) || decide (windowDays + monthDays + holidayDays ≥ required)

/-- Source: Portaria 8-B/2007 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). Calendar years with a registration in any
mandatory regime counted up to and including the year of the event; number of complete five-year groups. -/
def fiveYearGroups (recordYears : List Nat) (eventYear : Nat) : Nat :=
  ((recordYears.filter (· ≤ eventYear)).eraseDups.length) / 5

/-- A single registration in the event year can complete a group. -/
theorem event_year_completes_group :
    fiveYearGroups [2016, 2017, 2018, 2019] 2020 = 0 ∧
    fiveYearGroups [2016, 2017, 2018, 2019, 2020] 2020 = 1 := by decide

inductive SviOutcome | confirmed | notConfirmed
  deriving DecidableEq, Repr

inductive ClaimPeriod | staysSuspended | resumesOn (deliberation : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 8-B/2007 [corpo] art. 18 n.º 1 a)-b) (vigor 1900-01-01). Request to the incapacity-verification
system on day `requestDay` of the claim period: after day 30 the period is suspended from the request date (b));
in both cases a confirmation keeps it suspended and a non-confirmation restarts the count on the deliberation
date. Returns (suspended from the request date by b), outcome). -/
def art18 (requestDay : Nat) (o : SviOutcome) (deliberationDay : Nat) : Bool × ClaimPeriod :=
  (decide (requestDay > 30),
    match o with
    | .confirmed => .staysSuspended
    | .notConfirmed => .resumesOn deliberationDay)

/-- Source: Portaria 8-B/2007 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Days of the claim period that run in an
interval, excluding days under a provisional invalidity / occupational-risk pension. -/
def runningDays (days pensionDays : Nat) : Nat := days - pensionDays

/-- Source: Portaria 8-B/2007 [corpo] art. 18 n.º 3 (vigor 1900-01-01). For prisoners in open regime who became
unemployed during imprisonment, the claim period starts the day after imprisonment ends. -/
def claimStartPrisoner (imprisonmentEnd : Date) : Date := imprisonmentEnd.addDays 1

/-! ## Portaria 148/2014 -/

/-- Source: Portaria 148/2014 [decreto] art. 7 n.º 4 (vigor 2021-12-18). Refresher training is compulsory on card
renewal, or on a card application when the last specialty training is more than two years old. -/
def refresherRequired (renewal application : Bool) (lastTraining request : Date) : Bool :=
  renewal || (application && decide (plusYears lastTraining 2 < request))

/-- Source: Portaria 148/2014 [decreto] art. 7 n.º 3 (vigor 2021-12-18). Refresher contents follow the initial
course and last no less than annex II (`annexHours`, not in the text). -/
def refresherDurationOk (hours annexHours : Nat) : Bool := decide (hours ≥ annexHours)

/-- Source: Portaria 148/2014 [decreto] art. 19-A n.º 3 (vigor 2021-12-18). The initial security-coordinator course
(base + specific module) lasts at least 180 hours. -/
def coordinatorCourseOk (hours : Nat) : Bool := decide (hours ≥ 180)

/-- Source: Portaria 148/2014 [decreto] art. 22 n.º 4 (vigor 2021-12-18). Subjects a) to p) of the director course. -/
def directorSubjects : List Char := ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p']

/-- Source: Portaria 148/2014 [decreto] art. 22 n.º 7 (vigor 2021-12-18). Subjects of the refresher course. -/
def directorRefresherSubjects : List Char := ['a','d','e','i','k','n','o']

/-- Source: Portaria 148/2014 [decreto] art. 22 n.º 4, 5, 7 (vigor 2021-12-18). Director course: initial at least
200 h over all subjects of n.º 4, refresher at least 60 h over those of n.º 7; admission needs the 12.º ano. -/
def directorCourseOk (refresher : Bool) (hours : Nat) (subjects : List Char) (has12thGrade : Bool) : Bool :=
  if refresher then decide (hours ≥ 60) && directorRefresherSubjects.all (subjects.contains ·)
  else has12thGrade && decide (hours ≥ 200) && directorSubjects.all (subjects.contains ·)

/-- Source: Portaria 148/2014 [decreto] art. 22 n.º 6 (vigor 2021-12-18). A higher-education security degree is
recognised only if it covers all the n.º 4 subjects. -/
def degreeRecognised (subjects : List Char) : Bool := directorSubjects.all (subjects.contains ·)

/-- Source: Portaria 148/2014 [decreto] art. 22 n.º 3 (vigor 2021-12-18). PSP instructs accreditation within 30
days. -/
def accreditationDeadline (filed : Date) : Date := filed.addDays 30

theorem refresher_subset :
    directorRefresherSubjects.all (directorSubjects.contains ·) = true ∧
    directorRefresherSubjects.length = 7 ∧ directorSubjects.length = 16 := by decide

/-- Source: Portaria 148/2014 [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). Universities notify the
DSP at least 5 working days before the course starts and send certificates within 10 working days of
its end (working-day indices), and not before it: «após a conclusão dos cursos». -/
def art23Ok (notifyWd startWd endWd certWd : Nat) : Bool :=
  decide (notifyWd + 5 ≤ startWd) && decide (endWd ≤ certWd) && decide (certWd ≤ endWd + 10)

/-- A course that ends on index 40: certificates sent on that day are in time, on index 39 not. -/
example : art23Ok 1 10 40 40 = true ∧ art23Ok 1 10 40 39 = false := by decide

/-- Source: Portaria 148/2014 [decreto] art. 28 (vigor 1900-01-01). Entry into force 90 days after publication
(DR n.º 137/2014 of 2014-07-18). -/
def entryIntoForce148_2014 : Date := (⟨2014, 7, 18⟩ : Date).addDays 90

theorem entryIntoForce148_2014_eq : entryIntoForce148_2014 = ⟨2014, 10, 16⟩ := by decide +kernel

/-! ## Portaria 157/2016 -/

/-- Source: Portaria 157/2016 [decreto] art. 8 n.º 1, 3 (vigor 1900-01-01). Eligibility of an operation: fits the
art. 2 objectives and art. 6 types, coherent with RRN plans, starts after the application date; for intervention
area art. 3 n.º 1 a), a dissemination plan of at most two years (24 months). -/
def operationEligible (fitsObjectivesTypes coherent : Bool) (application start : Date)
    (areaA : Bool) (planMonths : Nat) : Bool :=
  fitsObjectivesTypes && coherent && decide (application < start) && (!areaA || decide (planMonths ≤ 24))

/-- Source: Portaria 157/2016 [decreto] art. 11 n.º 1 b) (vigor 2021-03-06). Record retention: three years from
closure (or the Commission's acceptance), or a longer period fixed by national or State-aid law. -/
def retentionYears (otherLegalYears : Nat) : Nat := max 3 otherLegalYears

/-- Source: Portaria 157/2016 [decreto] art. 11 n.º 1 j) (vigor 2021-03-06). Interim report at the end of the first
year for area a) operations whose dissemination plan lasts more than 18 months. -/
def interimReportRequired (areaA : Bool) (planMonths : Nat) : Bool := areaA && decide (planMonths > 18)

/-- Source: Portaria 157/2016 [decreto] art. 11 n.º 1 l), n.º 2 (vigor 2021-03-06). Start of execution proved by a
payment request (not an advance) within the set deadline, which the manager may extend in justified exceptional
cases. -/
def startProved (requestDay deadline extension : Nat) (isAdvance extended : Bool) : Bool :=
  !isAdvance && decide (requestDay ≤ deadline + (if extended then extension else 0))

theorem interim_report_window (p : Nat) :
    (operationEligible true true ⟨2020,1,1⟩ ⟨2020,1,2⟩ true p && interimReportRequired true p) = true ↔
    19 ≤ p ∧ p ≤ 24 := by
  have hd : decide ((⟨2020,1,1⟩ : Date) < ⟨2020,1,2⟩) = true := by decide
  simp only [operationEligible, interimReportRequired, hd, Bool.true_and, Bool.not_true, Bool.false_or,
    Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Source: Portaria 157/2016 [decreto] art. 12 n.º 1-2 (vigor 1900-01-01). Non-repayable grant of 100 % of
eligible expenditure. -/
def grant (eligible : Cents) : Cents := eligible

/-- Source: Portaria 157/2016 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Indirect costs at a flat 3 % of the direct
personnel costs claimed (units 10⁻⁵ cent). -/
def indirectCosts (directPersonnel : Cents) : Int := scaled directPersonnel 3000

end Law.Acts.Varios.P1868
