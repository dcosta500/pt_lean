import Law.Common

/-!
# Varios batch 1841: DL 225/2009 (financial aid to local government in calamities), Lei 113/2009 (protection of
# minors: criminal record checks), Lei 104/2019 (SIOE), LO 1/2026 (nationality regulation), DL 19/82 (non-scheduled
# air transport), DL 195/99 (deposits for essential public services), DL 34/2018 (integration of Portugal 2020
# staff), DL 66/2018 (conversion of foreign final grades)

## Articles formalized
* DL 225/2009 art. 8 (CCDR opinion within 15 days of the application; forwarded for Government authorisation),
  art. 13 (yearly ceiling of 1 % of the FEF of mainland municipalities; exclusive purpose; lapse when unused).
* Lei 113/2009 art. 2 (certificate duty at recruitment and yearly; content of the certificate; contraordenação with
  the RGCO art. 17 limits, negligence; 40 %/60 % split of the coimas; crime of admitting a person under the art.
  69-B CP accessory penalty: prison up to 1 year or fine up to 120 days; accessory penalties of 2 to 5 years),
  art. 4 (cancellation 25 years after extinction with no new conviction; non-transcription by the TEP and its
  conditions; psychiatric expertise by three specialists; scope of art. 13 Lei 37/2015 non-transcription).
* Lei 104/2019 art. 6 (structure of the SIOE information, medical-exam age buckets), art. 7 (30-day update of
  the characterisation; yearly aggregated information on the previous year), art. 10 (10 % retention and its
  restitution; communication within 5 working days).
* LO 1/2026 [decreto] art. 4 (amendments to the nationality regulation within 90 days of publication).
* DL 19/82 art. 5 (documents and the absence of the listed facts), art. 7 (at least 90 % Portuguese staff unless
  the minister fixes another percentage), art. 13 (licence up to 10 years, extension requested 6 months before the
  term), art. 16 (communication within 10 days), art. 28 (classification of the contraordenações, cancellation,
  48-hour order to cease, intermediary).
* DL 195/99 art. 3 (use of the deposit bars interruption unless the consumer fails to reconstitute it after a demand
  of at least 10 working days), arts. 6-A to 6-E (restitution campaign deadlines, deposit of unclaimed sums, claim at
  the DGC, coima 500 € to 5 000 €, 60 %/40 % split), art. 7 (entry into force 90 days after publication; 60 days
  to comply).
* DL 34/2018 art. 2 (scope: cumulative requirements, at least 70 % of normal working time), art. 7 (positions equal
  to workers; competitions opened within 60 days of entry into force), art. 9 (compensating supplement, its
  reduction by pay rises, loss and keeping in mobility).
* DL 66/2018 art. 7 (linear conversion formula with half-up rounding).

## Modelling choices and readings
* "N dias" are calendar days added to the trigger date (the trigger day not counted); "N meses" are calendar
  months with the day clamped. Working days (DL 195/99 art. 3, Lei 104/2019 art. 10) are abstract day indices.
* Publication dates come from the DB header of each act. DL 34/2018 enters into force the day after publication
  (art. 17, read from the DB): 2018-05-16. DL 195/99 is published 1999-06-08.
* Lei 113/2009 art. 2 n.º 8: the limits are those of DL 433/82 art. 17 (read from the DB): natural persons
  3,74 € to 3 740,98 €, legal persons up to 44 891,81 €; negligence (n.º 9) maxima 1 870,49 € and 22 445,91 €.
  Art. 17 states no minimum for legal persons: the model returns `none` for that minimum.
* DL 225/2009 art. 13: "1 % do FEF" is compared exactly (`100 * amount ≤ fef`).
* DL 66/2018 art. 7: grades are natural numbers on a common scale (e.g. hundredths); the formula is applied for
  `Cmin ≤ C ≤ Cmax`; half-up rounding of `10·x/d` is `(20x + d) / (2d)`.
* Judgment facts (favourable prognosis, "sensivelmente diminuto o perigo", "sempre que as circunstâncias o
  aconselhem", reiterated and unjustified default) are `Bool` inputs.

## Findings
* DL 19/82 art. 5 n.º 1 b) IV: «Condenação por trânsito em julgado, em pena inferior a 6 meses de
  prisão por crime contra a saúde pública ou a economia nacional». A conviction of less than 6
  months for these crimes must be shown absent, but one of 6 months or more is not among the listed
  facts (III covers only property crimes): `dl19_heavier_conviction_not_listed`. Only the wording of
  the list is wrong. The heavier conviction can still be an obstacle: the documents are listed by
  way of example («designadamente», n.º 1), and art. 4 a) requires «Idoneidade e eficácia
  comerciais».
* DL 195/99 art. 6-B n.º 2: the suppliers deposit the unclaimed sums «nos dois meses posteriores ao
  prazo previsto no n.º 8 do artigo 6.º», and art. 6 n.º 8 is «(Revogado)» in the text in force.
  Only the reference is stale, and it had a target: Portaria 1340/2008 (preamble) describes the
  180-day period to claim of the wording of DL 100/2007, and its art. 3 shows that by 2008 the
  unclaimed sums already formed the capital of the fund. `dl195_lawful_deposit_blocks_claim` is not
  a finding: the conflict with the «31 de julho de 2016» of art. 6-C n.º 1 comes from the choice of
  this module to read the reference as art. 6-A n.º 8.
* Lei 113/2009 art. 2 n.º 6 has a wrong reference: the certificate also shows the decisions of
  foreign courts «equivalentes às previstas nas alíneas do n.º 3», but n.º 3 has no alíneas. The
  decisions are listed in those of n.º 4, which n.º 6 should cite (`lei113_foreign_literal_empty`).
  The rule is not empty: n.º 6 says that those decisions «constam também» in the certificate, and
  only n.º 4 lists the decisions to which they can be equivalent (`lei113_foreignIncludedN4`).

## Notes (not findings)
* Lei 113/2009 art. 4: the DB text has two n.º 3; the first (referring to Lei 57/98) is the pre-2015 text left in
  the consolidation (DB artefact). Only the second n.º 3 and n.ºs 4-6 are encoded. Art. 2 n.º 5 and art. 4 n.º 2
  still refer to Lei 57/98 (replaced by Lei 37/2015); not encoded beyond the flag.
* Lei 104/2019 art. 6 n.º 2 f) i)/ii): exams on workers "com menos de 50 anos" and "com mais de 50 anos" leave
  workers aged exactly 50 in neither count (`lei104_age50_in_no_bucket`); a reporting gap that the portaria of n.º 3
  can fill, so a note.
* DL 34/2018 art. 2 n.º 2 b) says "atividades referidas no número anterior" for the activities of alínea a).
* DL 195/99 art. 6-A n.º 7 lets the supplier issue declarations until 2016-07-08 while consumers must ask by
  2016-06-30 (n.º 8): consistent (8 days to answer the last request).

## Left out
The structure and content lists of Lei 104/2019 art. 7 n.ºs 1-2 (descriptive), the content of the portarias, the
technical rules of DL 66/2018 art. 7 n.º 4, the coima amounts of DL 10/2004 for DL 19/82 art. 28 (not read here).
-/

namespace Law.Acts.Varios.P1841

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months (for `k` not exceeding the months since year 0), clamping the day. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- Add `n` years (same day and month). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- `act` is on or before `last`. -/
def onOrBefore (act last : Date) : Bool := decide (act ≤ last)

/-! ## DL 225/2009 -/

/-- Source: DL 225/2009 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Last day for the CCDR opinion: 15 days from the
presentation of the application. -/
def dl225_opinionDeadline (presented : Date) : Date := presented.addDays 15

/-- Source: DL 225/2009 [corpo] art. 8 n.º 1-2 (vigor 1900-01-01). Opinion issued on time, and then sent for
authorisation of the Government members for finance and local authorities (authorisation needs the opinion). -/
structure Dl225Opinion where
  timely : Bool
  readyForAuthorisation : Bool
  deriving Repr, DecidableEq

/-- Source: DL 225/2009 [corpo] art. 8 n.º 1-2 (vigor 1900-01-01). Status of an application presented on `p` whose
opinion is issued on `issued` (`none` = not yet issued). -/
def dl225_opinion (p : Date) (issued : Option Date) : Dl225Opinion :=
  match issued with
  | none => ⟨false, false⟩
  | some d => ⟨onOrBefore d (dl225_opinionDeadline p), true⟩

/-- Source: DL 225/2009 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The yearly spending authorisation is at most
1 % of the FEF of the mainland municipalities for that year (exact comparison). -/
def dl225_withinCeiling (fef authorised : Cents) : Bool := decide (100 * authorised ≤ fef)

/-- Source: DL 225/2009 [corpo] art. 13 n.º 1-2 (vigor 1900-01-01). A use of the amount is lawful only for financial
aid to local government after a declaration of calamity, within the ceiling and within the year. -/
def dl225_useLawful (fef authorised used : Cents) (calamityAid : Bool) : Bool :=
  dl225_withinCeiling fef authorised && calamityAid && decide (0 ≤ used ∧ used ≤ authorised)

/-- Source: DL 225/2009 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The unused part lapses: nothing carries over. -/
def dl225_carriedOver (_authorised _used : Cents) : Cents := 0

theorem dl225_ceiling_monotone (f₁ f₂ a : Cents) (h : f₁ ≤ f₂) :
    dl225_withinCeiling f₁ a = true → dl225_withinCeiling f₂ a = true := by
  intro h'
  unfold dl225_withinCeiling at *
  rw [decide_eq_true_iff] at *
  unfold Cents at *
  omega

/-- No use for another purpose is lawful, whatever the amounts. -/
theorem dl225_only_calamity (fef a u : Cents) : dl225_useLawful fef a u false = false := by
  simp [dl225_useLawful]

/-! ## Lei 113/2009 art. 2 -/

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 1-2 (vigor 2015-09-23). Whether the entity must ask for the criminal
record certificate: at recruitment and then yearly, for any activity (paid or not, public or private) involving
regular contact with minors. -/
inductive Lei113Moment | recruitment | yearlyAfterRecruitment
  deriving Repr, DecidableEq

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 1-2 (vigor 2015-09-23). The certificate duty applies iff the activity
involves regular contact with minors (remuneration irrelevant). -/
def lei113_mustRequestCertificate (regularContactWithMinors _paid : Bool) (_m : Lei113Moment) : Bool :=
  regularContactWithMinors

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 4 (vigor 2015-09-23). Categories of decisions listed in n.º 4 a) to c). -/
inductive Lei113Decision
  | convictionArt152or152AorChV      -- a)
  | accessoryOrSecurityMeasure       -- b) arts. 69-B n.º 1, 69-C, 152 CP, security measures interdicting
  | consequenceNotCancelling         -- c)
  | other
  deriving Repr, DecidableEq

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 4 (vigor 2015-09-23). The decision must appear in the certificate
asked by private persons for the purposes of n.ºs 1 and 2 (in addition to the Lei 37/2015 information). -/
def lei113_inCertificate : Lei113Decision → Bool
  | .other => false
  | _ => true

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 6 (vigor 2015-09-23). The reference as written, "nas
alíneas do n.º 3", which has none; kept to compare. It is not the rule. -/
def lei113_foreignIncludedLiteral (_equivalentTo : Lei113Decision) : Bool := false

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 6 (vigor 2015-09-23). The rule, with the reference to
the alíneas of n.º 4: a foreign decision is in the n.º 1 certificate when equivalent to a listed
one. -/
def lei113_foreignIncludedN4 (equivalentTo : Lei113Decision) : Bool := lei113_inCertificate equivalentTo

/-- Finding: the alíneas of n.º 3 that art. 2 n.º 6 cites do not exist; the reference should be to
those of n.º 4. The foreign decisions equivalent to these are in the certificate all the same. -/
theorem lei113_foreign_literal_empty :
    (∀ d, lei113_foreignIncludedLiteral d = false) ∧
    lei113_foreignIncludedN4 .convictionArt152or152AorChV = true := by
  refine ⟨fun _ => rfl, rfl⟩

/-- Offender kind for the coima frame. -/
inductive Offender | natural | legal
  deriving Repr, DecidableEq

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1-3 (vigor 2002-01-01). General coima limits (cents): natural persons
3,74 € to 3 740,98 € (negligence 1 870,49 €); legal persons up to 44 891,81 € (negligence 22 445,91 €); no minimum
is stated for legal persons (`none`). -/
def rgco17_limits : Offender → Bool → Option Cents × Cents
  | .natural, false => (some 374, 374098)
  | .natural, true => (some 374, 187049)
  | .legal, false => (none, 4489181)
  | .legal, true => (none, 2244591)

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 8-9 (vigor 2015-09-23). Coima frame for failing the duties of n.ºs 1 and
2 (negligence punishable): the RGCO art. 17 limits. `negligent = true` for negligence. -/
def lei113_coimaFrame (o : Offender) (negligent : Bool) : Option Cents × Cents := rgco17_limits o negligent

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 8-9 (vigor 2015-09-23). A coima is within the frame. -/
def lei113_coimaValid (o : Offender) (negligent : Bool) (c : Cents) : Bool :=
  let (mn, mx) := lei113_coimaFrame o negligent
  decide (mn.getD 0 ≤ c ∧ c ≤ mx)

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 11 (vigor 2015-09-23). Split of a coima: 40 % to the applying service,
60 % to the State (exact, scaled by 100). -/
def lei113_split (c : Cents) : Int × Int := (40 * c, 60 * c)

theorem lei113_split_total (c : Cents) : (lei113_split c).1 + (lei113_split c).2 = 100 * c := by
  simp [lei113_split]; omega

/-- Negligence never allows a higher coima than intent, for either kind of offender. -/
theorem lei113_negligence_le (o : Offender) (c : Cents) :
    lei113_coimaValid o true c = true → lei113_coimaValid o false c = true := by
  intro h'
  cases o <;> simp only [lei113_coimaValid, lei113_coimaFrame, rgco17_limits, Option.getD] at * <;>
    rw [decide_eq_true_iff] at * <;> unfold Cents at * <;> omega

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 13 (vigor 2015-09-23). The crime: intentional admission of a person
convicted in the art. 69-B CP accessory penalty to an activity with regular contact with minors. -/
def lei113_crime (intentional admitsConvicted69B regularContact : Bool) : Bool :=
  intentional && admitsConvicted69B && regularContact

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 13 (vigor 2015-09-23). Penalty: prison up to 1 year (12 months) or fine
up to 120 days. -/
inductive Lei113Penalty | prisonMonths (n : Nat) | fineDays (n : Nat)
  deriving Repr, DecidableEq

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 13 (vigor 2015-09-23). The penalty is within the legal maximum. -/
def lei113_penaltyValid : Lei113Penalty → Bool
  | .prisonMonths n => decide (1 ≤ n ∧ n ≤ 12)
  | .fineDays n => decide (1 ≤ n ∧ n ≤ 120)

/-- Source: Lei 113/2009 [corpo] art. 2 n.º 14 a), c) (vigor 2015-09-23). Interdiction and closure periods are fixed
between two and five years. -/
def lei113_accessoryYearsValid (years : Nat) : Bool := decide (2 ≤ years ∧ years ≤ 5)

/-! ## Lei 113/2009 art. 4 -/

/-- Source: Lei 113/2009 [corpo] art. 4 n.º 1 (vigor 2015-09-23). Cancellation date of a conviction for a chapter V
crime: 25 years after the extinction of the penalty or measure, provided no new conviction for a crime meanwhile
(`none` = no cancellation under this rule). -/
def lei113_cancellation (extinction : Date) (newConvictionMeanwhile : Bool) : Option Date :=
  if newConvictionMeanwhile then none else some (addYears extinction 25)

/-- Source: Lei 113/2009 [corpo] art. 4 n.º 4-5 (vigor 2015-09-23). Non-transcription by the TEP at the holder's
request: principal and accessory penalties extinct, favourable prognosis, small danger to minors, always after a
psychiatric expertise by three specialists. -/
def lei113_nonTranscription (principalExtinct accessoryExtinct favourablePrognosis smallDanger : Bool)
    (expertsInExpertise : Nat) : Bool :=
  principalExtinct && accessoryExtinct && favourablePrognosis && smallDanger && expertsInExpertise == 3

/-- Source: Lei 113/2009 [corpo] art. 4 n.º 6 (vigor 2015-09-23). A non-transcription decided under art. 13 of Lei
37/2015 operates only for certificates not intended for the art. 2 purposes. -/
def lei113_art13NonTranscriptionOperates (certificateForArt2 : Bool) : Bool := !certificateForArt2

theorem lei113_new_conviction_blocks (e : Date) : lei113_cancellation e true = none := rfl

theorem lei113_no_expertise_no_decision (a b c d : Bool) (n : Nat) (h : n ≠ 3) :
    lei113_nonTranscription a b c d n = false := by
  simp [lei113_nonTranscription, h]

/-! ## Lei 104/2019 -/

/-- Source: Lei 104/2019 [corpo] art. 6 n.º 2 f) i)-ii) (vigor 2024-01-01). Bucket of a medical exam by worker age:
`some false` = under 50 (i), `some true` = over 50 (ii), `none` = in neither. -/
def lei104_examBucket (age : Nat) : Option Bool :=
  if age < 50 then some false else if age > 50 then some true else none

theorem lei104_age50_in_no_bucket : lei104_examBucket 50 = none := rfl

/-- Source: Lei 104/2019 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Last day to register in SIOE the update of the
characterisation: 30 days from the act of creation, change or extinction. -/
def lei104_updateDeadline (act : Date) : Date := act.addDays 30

/-- Source: Lei 104/2019 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The aggregated information registered in a year
refers to the previous year. -/
def lei104_referenceYear (registrationYear : Nat) : Nat := registrationYear - 1

/-- Source: Lei 104/2019 [corpo] art. 10 n.º 1 a), n.º 3 (vigor 1900-01-01). Amount retained from a monthly budget
allocation or transfer (exact, scaled by 100: 10 %) while the default is not cured; returned in full after the
complete information is given. -/
def lei104_retention (monthlyTransfer : Cents) (inDefault : Bool) : Int :=
  if inDefault then 10 * monthlyTransfer else 0

/-- Source: Lei 104/2019 [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). HR and procurement processes addressed to the
finance and public administration area are not processed while in default. -/
def lei104_processesHandled (inDefault : Bool) : Bool := !inDefault

/-- Source: Lei 104/2019 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Reiterated and unjustified default is sufficient
ground to end the service commission of the responsible manager. -/
def lei104_groundForCessation (reiterated unjustified : Bool) : Bool := reiterated && unjustified

/-- Source: Lei 104/2019 [corpo] art. 10 n.º 6 (vigor 1900-01-01). The managing entity communicates the defaulting
employer to the DGO within 5 working days of the end of the deadline (working-day indices). -/
def lei104_communicationTimely (deadlineEndWd communicationWd : Nat) : Bool :=
  decide (communicationWd ≤ deadlineEndWd + 5)

theorem lei104_retention_cured (t : Cents) : lei104_retention t false = 0 := rfl

/-! ## LO 1/2026 -/

/-- Source: LO 1/2026 [decreto] art. 4 (vigor 1900-01-01). Publication (DR n.º 95/2026, 2026-05-18). -/
def lo1_2026_publication : Date := ⟨2026, 5, 18⟩

/-- Source: LO 1/2026 [decreto] art. 4 (vigor 1900-01-01). The Government amends the Nationality Regulation
within 90 days of publication. -/
def lo1_2026_regulationDeadline : Date := lo1_2026_publication.addDays 90

theorem lo1_2026_deadline_date : lo1_2026_regulationDeadline = ⟨2026, 8, 16⟩ := by decide +kernel

/-! ## DL 19/82 -/

/-- Source: DL 19/1982 [corpo] art. 5 n.º 1 b) (vigor 1991-03-23). Facts in the record of the applicant (or of its
managers) relevant to the list of n.º 1 b). Sentences in months. -/
structure Dl19Record where
  legalTradeProhibition : Bool
  insolvencyInhibitionNotLifted : Bool
  /-- final, non-suspended conviction for an intentional property crime, prison months; `none` = none -/
  propertyCrimeMonths : Option Nat
  /-- final conviction for a crime against public health or the national economy, prison months -/
  healthEconomyCrimeMonths : Option Nat
  unfairCompetitionConviction : Bool
  rehabilitated : Bool
  deriving Repr, DecidableEq

/-- Source: DL 19/1982 [corpo] art. 5 n.º 1 b) I-V (vigor 1991-03-23). Some listed fact is present (the certificates
must prove their absence). III: prison not less than 1 year; IV (literal): prison less than 6 months; III-V yield to
rehabilitation. -/
def dl19_listedFactPresent (r : Dl19Record) : Bool :=
  r.legalTradeProhibition || r.insolvencyInhibitionNotLifted ||
  (!r.rehabilitated &&
    ((match r.propertyCrimeMonths with | some n => decide (12 ≤ n) | none => false) ||
     (match r.healthEconomyCrimeMonths with | some n => decide (n < 6) | none => false) ||
     r.unfairCompetitionConviction))

/-- Source: DL 19/1982 [corpo] art. 5 n.º 1-3 (vigor 1991-03-23). The application is complete when the documents
(deed, certificates, operations and maintenance manuals, viability study) are attached and no listed fact appears. -/
def dl19_applicationComplete (deed manuals viabilityStudy : Bool) (r : Dl19Record) : Bool :=
  deed && manuals && viabilityStudy && !dl19_listedFactPresent r

/-- Finding: IV lists a 5-month conviction for a crime against public health, but not a 3-year one.
This says nothing about the licence itself: art. 4 a) still requires commercial suitability, and the
list is not exhaustive. -/
theorem dl19_heavier_conviction_not_listed :
    let base : Dl19Record := ⟨false, false, none, none, false, false⟩
    dl19_listedFactPresent { base with healthEconomyCrimeMonths := some 5 } = true ∧
    dl19_listedFactPresent { base with healthEconomyCrimeMonths := some 36 } = false := by
  decide

/-- Source: DL 19/1982 [corpo] art. 7 (vigor 1900-01-01). Staff composition: at least 90 % Portuguese nationals, or
the different percentage fixed by the minister (percent). -/
def dl19_staffOk (portuguese total : Nat) (ministerPercent : Option Nat) : Bool :=
  decide (100 * portuguese ≥ ministerPercent.getD 90 * total)

/-- Source: DL 19/1982 [corpo] art. 13 n.º 1 (vigor 1900-01-01). A licence is granted for at most 10 years
(successive extensions allowed). -/
def dl19_termValid (years : Nat) : Bool := decide (1 ≤ years ∧ years ≤ 10)

/-- Source: DL 19/1982 [corpo] art. 13 n.º 2 (vigor 1900-01-01). An extension request is timely when made at least
6 months before the end of the current term. -/
def dl19_extensionRequestTimely (termEnd request : Date) : Bool := onOrBefore request (subMonths termEnd 6)

/-- Source: DL 19/1982 [corpo] art. 16 (vigor 1988-05-19). Changes to the articles or supervening facts affecting
the requirements of arts. 4, 5 n.º 2 and 6 must be communicated to the DGAC within 10 days. -/
def dl19_communicationTimely (fact communication : Date) : Bool := onOrBefore communication (fact.addDays 10)

/-- Source: DL 19/1982 [corpo] art. 28 n.º 1-2 (vigor 2004-08-24). Infractions and their DL 10/2004 class. -/
inductive Dl19Infraction
  | violatesLicenceConditions   -- n.º 1 a)
  | noCommunicationArt16        -- n.º 1 b)
  | noPriorAuthorisationArt19   -- n.º 1 c)
  | exploitedByOther            -- n.º 1 d)
  | unlicensed                  -- n.º 1 e)
  | invalidLicence              -- n.º 2 a)
  | interruptionOneYearOrMore   -- n.º 2 b)
  | violatesTransportConditions -- n.º 2 c)
  deriving Repr, DecidableEq

inductive Dl19Class | veryGrave | grave
  deriving Repr, DecidableEq

/-- Source: DL 19/1982 [corpo] art. 28 n.º 1-2 (vigor 2004-08-24). Classification. -/
def dl19_class : Dl19Infraction → Dl19Class
  | .violatesLicenceConditions | .noCommunicationArt16 | .noPriorAuthorisationArt19
  | .exploitedByOther | .unlicensed => .veryGrave
  | .invalidLicence | .interruptionOneYearOrMore | .violatesTransportConditions => .grave

/-- Source: DL 19/1982 [corpo] art. 28 n.º 2 b) (vigor 2004-08-24). Unauthorised interruption of non-scheduled
service is an infraction from one year (months ≥ 12). -/
def dl19_interruptionInfraction (months : Nat) (authorised : Bool) : Bool := !authorised && decide (12 ≤ months)

/-- Source: DL 19/1982 [corpo] art. 28 n.º 3 (vigor 2004-08-24). The licence may be cancelled for n.º 1 a)-d) and
n.º 2 b). -/
def dl19_cancellable : Dl19Infraction → Bool
  | .violatesLicenceConditions | .noCommunicationArt16 | .noPriorAuthorisationArt19
  | .exploitedByOther | .interruptionOneYearOrMore => true
  | _ => false

/-- Source: DL 19/1982 [corpo] art. 28 n.º 4-5 (vigor 2004-08-24). For n.º 1 e) and n.º 2 a): order to cease within
48 hours, else seizure; on recidivism, immediate seizure. Returns whether seizure applies. -/
def dl19_seizure (i : Dl19Infraction) (hoursSinceNotice : Nat) (ceased recidivist : Bool) : Bool :=
  match i with
  | .unlicensed | .invalidLicence => recidivist || (decide (hoursSinceNotice > 48) && !ceased)
  | _ => false

/-- Source: DL 19/1982 [corpo] art. 28 n.º 6 (vigor 2004-08-24). An intermediary agent who contracted the transport
is fined as for a very grave infraction in cases n.º 1 d), e) and n.º 2 a). -/
def dl19_intermediaryFined (i : Dl19Infraction) (viaIntermediary : Bool) : Bool :=
  viaIntermediary && (i == .exploitedByOther || i == .unlicensed || i == .invalidLicence)

/-- Every cancellable infraction except the interruption is very grave. -/
theorem dl19_cancellable_class (i : Dl19Infraction) (h : dl19_cancellable i = true)
    (h2 : i ≠ .interruptionOneYearOrMore) : dl19_class i = .veryGrave := by
  cases i <;> simp_all [dl19_cancellable, dl19_class]

/-! ## DL 195/99 -/

/-- Source: DL 195/1999 [corpo] art. 3 n.º 2-4 (vigor 1900-01-01). Interruption of supply after the deposit was
used: allowed only if the supplier demanded in writing reconstitution within a period of at least 10 working days
and the consumer did not reconstitute it. -/
def dl195_interruptionAllowed (depositUsed : Bool) (demandPeriodWd : Option Nat) (reconstituted : Bool) : Bool :=
  if !depositUsed then true
  else match demandPeriodWd with
    | some p => decide (10 ≤ p) && !reconstituted
    | none => false

/-- Using the deposit bars interruption even when it does not cover the debt, unless a demand was ignored. -/
theorem dl195_used_no_demand (r : Bool) : dl195_interruptionAllowed true none r = false := rfl

theorem dl195_short_demand (p : Nat) (h : p < 10) (r : Bool) :
    dl195_interruptionAllowed true (some p) r = false := by
  simp [dl195_interruptionAllowed]; omega

/-- Source: DL 195/1999 [corpo] art. 6-A n.º 8 (vigor 2016-02-23). Consumers ask for the declaration until
2016-06-30. -/
def dl195_requestDeadline : Date := ⟨2016, 6, 30⟩

/-- Source: DL 195/1999 [corpo] art. 6-A n.º 7 (vigor 2016-02-23). Suppliers issue the declaration on request until
2016-07-08. -/
def dl195_issueDeadline : Date := ⟨2016, 7, 8⟩

/-- Source: DL 195/1999 [corpo] art. 6-A n.º 6-8 (vigor 2016-02-23). A request is timely, and a timely request must
be answered by the issue deadline. -/
def dl195_declarationDue (request : Date) : Option Date :=
  if onOrBefore request dl195_requestDeadline then some dl195_issueDeadline else none

/-- Source: DL 195/1999 [corpo] art. 6-B n.º 2 (vigor 2007-04-07). Last day for depositing unclaimed sums: two
months after the deadline of "n.º 8 do artigo 6.º", read as art. 6-A n.º 8. -/
def dl195_depositDeadline : Date := addMonths dl195_requestDeadline 2

/-- Source: DL 195/1999 [corpo] art. 6-C n.º 1 (vigor 2016-02-23). Last day of the consumer's claim at the DGC. -/
def dl195_dgcDeadline : Date := ⟨2016, 7, 31⟩

/-- Source: DL 195/1999 [corpo] art. 6-B n.º 2 (vigor 2007-04-07). A deposit on `d` is lawful when within the two
months after the request deadline. -/
def dl195_depositLawful (d : Date) : Bool := decide (dl195_requestDeadline < d) && onOrBefore d dl195_depositDeadline

/-- Source: DL 195/1999 [corpo] art. 6-C n.º 1-2 (vigor 2016-02-23). A claim on `c` is admissible when the deposit
(made on `deposit`) is done, the claim is by 2016-07-31 and the consumer holds the art. 6-A n.º 7 declaration. -/
def dl195_claimAdmissible (deposit c : Date) (hasDeclaration : Bool) : Bool :=
  onOrBefore deposit c && onOrBefore c dl195_dgcDeadline && hasDeclaration

theorem dl195_deposit_deadline_date : dl195_depositDeadline = ⟨2016, 8, 30⟩ := by decide

/-- Not a finding: the conflict comes from reading the stale reference of art. 6-B n.º 2 as art. 6-A
n.º 8, a choice of this module (see the header). With it, a deposit on 2016-08-15 leaves no
admissible claim date. -/
theorem dl195_lawful_deposit_blocks_claim :
    dl195_depositLawful ⟨2016, 8, 15⟩ = true ∧
    ∀ c : Date, dl195_claimAdmissible ⟨2016, 8, 15⟩ c true = false := by
  refine ⟨by decide, fun c => ?_⟩
  simp only [dl195_claimAdmissible, onOrBefore, dl195_dgcDeadline, LE.le, Date.key]
  cases h1 : decide (2016 * 10000 + 8 * 100 + 15 ≤ c.y * 10000 + c.m * 100 + c.d) <;>
  cases h2 : decide (c.y * 10000 + c.m * 100 + c.d ≤ 2016 * 10000 + 7 * 100 + 31) <;> simp_all <;> omega

/-- Source: DL 195/1999 [corpo] art. 6-D (vigor 2015-01-16). Coima for breach of art. 6-A n.ºs 1 to 7:
500 € to 5 000 €. -/
def dl195_coimaValid (c : Cents) : Bool := decide (50000 ≤ c ∧ c ≤ 500000)

/-- Source: DL 195/1999 [corpo] art. 6-D (vigor 2015-01-16). Only n.ºs 1-7 of art. 6-A are sanctioned (n.º 8 binds
consumers). -/
def dl195_sanctionedNumber (n : Nat) : Bool := decide (1 ≤ n ∧ n ≤ 7)

/-- Source: DL 195/1999 [corpo] art. 6-E n.º 2 (vigor 2015-01-16). Split: 60 % State, 40 % instructing entity
(exact, scaled by 100). -/
def dl195_split (c : Cents) : Int × Int := (60 * c, 40 * c)

/-- Source: DL 195/1999 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Publication (DR n.º 132/1999, 1999-06-08); entry
into force 90 days later. -/
def dl195_entryIntoForce : Date := (⟨1999, 6, 8⟩ : Date).addDays 90

/-- Source: DL 195/1999 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The entities of art. 2 n.º 3 comply within 60 days
of the entry into force. -/
def dl195_complianceDeadline : Date := dl195_entryIntoForce.addDays 60

theorem dl195_entry_dates :
    dl195_entryIntoForce = ⟨1999, 9, 6⟩ ∧ dl195_complianceDeadline = ⟨1999, 11, 5⟩ := by decide +kernel

/-! ## DL 34/2018 -/

/-- Source: DL 34/2018 [corpo] art. 2 n.º 1-2 (vigor 1900-01-01). Scope: general-career functions in Portugal 2020
structures and, cumulatively, a) fixed-term or service contract for EU-funds activities, b) those activities take at
least 70 % of normal working time, c) pay funded by technical assistance. -/
def dl34_inScope (generalCareer fixedTermOrServiceContract tecAssistanceFunded : Bool)
    (activityHours normalHours : Nat) : Bool :=
  generalCareer && fixedTermOrServiceContract && decide (100 * activityHours ≥ 70 * normalHours) &&
  tecAssistanceFunded

/-- Source: DL 34/2018 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Also covered: fixed-term or service contract in the
RCM 15/2014 structures, within their allocations. -/
def dl34_inScopeRcm (fixedTermOrServiceContract withinAllocation : Bool) : Bool :=
  fixedTermOrServiceContract && withinAllocation

/-- Source: DL 34/2018 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Full-time positions in the competitions equal the
number of workers covered. -/
def dl34_positions (workersCovered : Nat) : Nat := workersCovered

/-- Source: DL 34/2018 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Competitions open within 60 days of the entry into
force (art. 17: day after publication 2018-05-15, i.e. 2018-05-16). -/
def dl34_openingDeadline : Date := (⟨2018, 5, 16⟩ : Date).addDays 60

theorem dl34_opening_date : dl34_openingDeadline = ⟨2018, 7, 15⟩ := by decide +kernel

/-- Source: DL 34/2018 [corpo] art. 9 n.º 3 (vigor 2023-10-05). Initial supplement: the difference when the new base
pay is lower than the previous one. -/
def dl34_initialSupplement (previousBase newBase : Cents) : Cents := max 0 (previousBase - newBase)

/-- Source: DL 34/2018 [corpo] art. 9 n.º 4-5 (vigor 2023-10-05). Supplement after positioning raises totalling
`raises` (reduced, not below 0) and after the general update coefficient (applied as an added amount). -/
def dl34_supplement (initial raises generalUpdate : Cents) : Cents := max 0 (initial - raises) + generalUpdate

/-- Source: DL 34/2018 [corpo] art. 9 n.º 6-9 (vigor 2023-10-05). The supplement is due (12 monthly payments)
while the worker exercises the functions, or is in mobility at the Agência, the art. 6-A programmes, or a CCDR
exclusively on regional EU-funds programmes. -/
def dl34_supplementDue (exercisesFunctions inQualifyingMobility : Bool) : Bool :=
  exercisesFunctions || inQualifyingMobility

/-- The supplement plus the raises never leave the worker below the pre-integration base when no general update
occurs (while raises do not exceed the initial supplement). -/
theorem dl34_no_loss (prev new raises : Cents)
    (hr : raises ≤ dl34_initialSupplement prev new) :
    new + raises + dl34_supplement (dl34_initialSupplement prev new) raises 0 ≥ prev := by
  unfold Cents at *
  simp only [dl34_supplement, dl34_initialSupplement] at *; omega

/-! ## DL 66/2018 -/

/-- Source: DL 66/2018 [corpo] art. 7 n.º 2-3 (vigor 1900-01-01). Converted final grade on the 0-20 scale:
`10·(C − Cmin)/(Cmax − Cmin) + 10`, rounded half up. `none` when the formula does not apply (`Cmax ≤ Cmin` or `C`
outside `[Cmin, Cmax]`). -/
def dl66_convert (c cmin cmax : Nat) : Option Nat :=
  if cmin < cmax ∧ cmin ≤ c ∧ c ≤ cmax then
    let x := c - cmin
    let d := cmax - cmin
    some (10 + (20 * x + d) / (2 * d))
  else none

/-- The converted grade lies between 10 and 20. -/
theorem dl66_bounds (c cmin cmax : Nat) (h1 : cmin < cmax) (h2 : cmin ≤ c) (h3 : c ≤ cmax) :
    ∃ g, dl66_convert c cmin cmax = some g ∧ 10 ≤ g ∧ g ≤ 20 := by
  refine ⟨10 + (20 * (c - cmin) + (cmax - cmin)) / (2 * (cmax - cmin)),
    by simp [dl66_convert, h1, h2, h3], Nat.le_add_right _ _, ?_⟩
  have hd : 0 < 2 * (cmax - cmin) := by omega
  have : (20 * (c - cmin) + (cmax - cmin)) / (2 * (cmax - cmin)) < 11 := by
    rw [Nat.div_lt_iff_lt_mul hd]; omega
  omega

/-- Higher foreign grades never convert to lower Portuguese grades. -/
theorem dl66_monotone (c₁ c₂ cmin cmax : Nat) (h1 : cmin < cmax) (h2 : cmin ≤ c₁) (h12 : c₁ ≤ c₂)
    (h3 : c₂ ≤ cmax) :
    ∃ g₁ g₂, dl66_convert c₁ cmin cmax = some g₁ ∧ dl66_convert c₂ cmin cmax = some g₂ ∧ g₁ ≤ g₂ := by
  refine ⟨10 + (20 * (c₁ - cmin) + (cmax - cmin)) / (2 * (cmax - cmin)),
    10 + (20 * (c₂ - cmin) + (cmax - cmin)) / (2 * (cmax - cmin)),
    by simp [dl66_convert, h1, h2, Nat.le_trans h12 h3],
    by simp [dl66_convert, h1, Nat.le_trans h2 h12, h3], ?_⟩
  have : 20 * (c₁ - cmin) + (cmax - cmin) ≤ 20 * (c₂ - cmin) + (cmax - cmin) := by omega
  have := Nat.div_le_div_right (c := 2 * (cmax - cmin)) this
  omega

/-- Example: 14 on a 10-20 pass scale maps to 14; 3.5 on a 2-5 scale (in tenths: 35, 20, 50) maps to 15. -/
theorem dl66_examples : dl66_convert 14 10 20 = some 14 ∧ dl66_convert 35 20 50 = some 15 := by decide

end Law.Acts.Varios.P1841
