import Law.Common

/-!
# Varios batch 1984: entry-into-force and deadline rules of several Leis, Lei 32/2003 (TV ownership transparency),
# Lei 19/2008 (proxies register, whistleblowers), Lei 38/2018 (gender identity), Lei 72/2019 (Azores land),
# Lei 1-A/2020 art. 5, LO 3/2014 (EFSE) and Portaria 197/2006 art. 3

## Validity
Lei 27/2007 art. 98 n.º 1 a) revoked Lei 32/2003 from 2007-08-04 (it sets no date of its own, and
Lei 74/98 art. 2 n.º 2 gives «no 5.º dia após a publicação», which was on 2007-07-30), but kept
its arts. 4 and 5 «em vigor até à entrada em vigor do novo regime jurídico que regula a
transparência da propriedade e a concentração da titularidade nos meios de comunicação social»
(n.º 2). The DB still prints art. 5 as in force and does not name the new regime. This module
reads it as in place by 2015-10-27 at the latest: on that day Lei 78/2015 art. 20, whose text is
not in the DB, revoked the later transparency rules of Lei 27/2007 art. 4; those on concentration
are in its art. 4-B since 2011-05-11. For art. 5 of Lei 32/2003 this module formalizes the text
before that regime.

## Articles formalized
* Lei 27/2002 art. 5 (entry into force 60 days after publication; two parts the day after).
* Lei 32/2003 art. 5 (nominative shares of TV SAs; annual disclosure; qualified participation; 10 % presumption).
* Lei 19/2008 art. 1 (mandatory registration of irrevocable proxies with powers to transfer immovables; 90-day
  regulation deadline), art. 4 (whistleblower protection: one-year presumption of abusive sanction; anonymity until
  the accusation; transfer on request after it).
* Lei 10/2009 art. 10 (IVA authorization: reverse charge for public contracts ≥ 5 000 € with public acquirers; 60 days
  after the Council's approval of the derogation).
* Lei 36/2011 art. 5 (Regulamento: 90 days after entry into force, 30-day public discussion, revision at most every
  three years), art. 10 (entry into force 90 days after publication).
* Lei 130/2015 art. 6 (entry into force 30 days after publication).
* Lei 38/2018 art. 7 (who may request the change), art. 9 (8 working days; no medical proof; appeal), art. 10
  (prior rights unaffected; 30 days to start updating identity documents), art. 11 n.º 2 (270 days for the DGS
  model), art. 12 n.º 3 (180 days for the education measures).
* Lei 72/2019 art. 3 (potestative acquisition right for 10 years from publication, held by the owner of the more
  valuable component, judicial exercise), art. 6 (two-year plans; fallback regularization; new destaques without the
  10-year interval), art. 9 (30-day incentives resolution), art. 11 (entry into force 30 days after publication).
* Lei 1-A/2020 art. 5 (telematic participation counts for quorum, recorded in the minutes; public tests by
  videoconference with agreement and technical conditions).
* LO 3/2014 art. 3 (EFSE composition, two-thirds election with absolute-majority floor, four-year mandate, 10 days to
  take office, casting vote), art. 4 (30-day advance notice of expiry; annual report by 31 January), art. 5 (prior
  EFSE opinion as condition of challenge; 30 days; challenge periods run from the opinion), art. 6 (duties: 30 days,
  hearing by 31 March, recusal of administrative judges, lasting secrecy), art. 8 (register of interests: 15-day
  update; ineligibility or loss of mandate).
* Portaria 197/2006 art. 3 (documents of the request; Minho justification; restrictions announced 8 days ahead).

Nothing triaged.

## Modelling choices and readings
* Publication dates are those of the DB headers (Lei 27/2002: 2002-11-08; Lei 36/2011: 2011-06-21; Lei 130/2015:
  2015-09-04; Lei 72/2019: 2019-09-02). "N dias após a publicação" / "no prazo de N dias a contar da publicação" is
  read as: the day of publication is not counted and the act is in force on publication + N. The other reading (in
  force the day after the period ends) shifts every date by one day.
* Deadlines whose trigger the article does not state (Lei 38/2018 arts. 11 n.º 2, 12 n.º 3; Lei 72/2019 art. 6 n.º 1;
  Lei 19/2008 art. 1) take the trigger date as a parameter; deadlines in years end on the same day and month.
* Working days (Lei 38/2018 art. 9 n.º 1): Monday to Friday minus a holiday predicate supplied by the caller.
* Judgments ("influência significativa", "idoneidade", "condições técnicas", "motivo" for revision) are `Bool` inputs.
  "Presume-se" (Lei 32/2003 art. 5 n.º 5; Lei 19/2008 art. 4 n.º 2) is a rebuttable presumption: a `rebutted` input.
* Lei 32/2003 percentages are milli-percent (10 % = 10000).
* LO 3/2014 art. 3 n.º 2: elected iff 3·votes ≥ 2·present and 2·votes > deputies in office. The number of deputies in
  office is a parameter. With 230 in office the absolute-majority floor binds whenever fewer than 173 are present
  (`twoThirds_suffices_from_173`, `floor_binds_at_172`).

## Findings
* Lei 38/2018 art. 9 n.º 1: depends on the reading. The conservador has eight working days «a contar
  da data de apresentação do requerimento, verificados os requisitos de legitimidade previstos nos
  n.os 1 e 2 do artigo 7.º»; art. 7 n.º 3, on intersex persons («a partir do momento que se
  manifeste a respetiva identidade de género»), is not cited.
  - n.º 3 as an autonomous ground and the reference as exhaustive: an intersex person under 16 has
    standing (`intersex_under16_has_standing`), but no deadline applies to the request
    (`art9_deadline_omits_intersex_route`);
  - n.º 3 only fixes the moment of the request, within the requirements of n.os 1 and 2: the
    reference is complete;
  - n.º 3 as an autonomous ground, with the eight working days for every request, because they count
    from its presentation. No defect in the last two.
  `legitimacyN3` as an autonomous ground is a choice of this module.
* `no_opinion_blocks_challenge`, `late_opinion_still_required` (depend on the reading): by LO 3/2014
  art. 5 n.º 1 the challenge of a refusal on State-secret grounds «está condicionada ao prévio
  pedido pelo interessado e emissão de parecer pela EFSE», and by n.º 3 its periods «só começam a
  contar a partir da data da emissão do parecer da EFSE». N.º 2 and art. 6 n.º 1 b) give the EFSE 30
  days, but no paragraph says what follows if it stays silent. If only an issued opinion opens the
  challenge, the silence of the EFSE blocks it with no limit of time. If the lack of the opinion
  stops nothing after the 30 days, the challenge goes on and the defect disappears. The general rule
  of the Código do Procedimento Administrativo (DL 4/2015, anexo) goes that way: by art. 92 n.º 5,
  without a mandatory opinion in time, «deve o procedimento prosseguir e ser decidido». It is not
  certain that it applies to a condition of access to the court.

## Notes (not findings)
* Lei 38/2018 art. 7 n.º 2 does not repeat n.º 1's conditions of identity mismatch and non-interdiction; n.º 2 is
  encoded as written. Art. 7 n.º 1 excludes interdicted adults with no other route
  (`interdicted_adult_no_route_unless_intersex`); that is the text's choice.
* Lei 72/2019 art. 3 n.º 2: if the two components have exactly equal value neither owner has the right
  (`equal_values_no_holder`); with valuations under the Código das Expropriações this is a corner case.
* LO 3/2014: the annual report goes to the Assembleia by 31 January (art. 4 n.º 2 h)) and is presented in hearing by
  31 March (art. 6 n.º 1 d)); two different acts, consistent (`report_before_hearing`). The 30 days of art. 5 n.º 2 and
  art. 6 n.º 1 b) coincide (`opinion_deadlines_agree`). With three members voting, the casting vote of art. 3 n.º 6
  can only matter with an abstention or absence (`no_tie_with_three_votes`).
* Lei 1-A/2020 art. 5 is a COVID-era measure; it is formalized as stated (the text sets no end date).

## Left out
Lei 32/2003 art. 5 n.º 4 (CVM arts. 20 and 21 imputation of holdings: an input), the content of the Regulamento (Lei
36/2011 art. 5 n.º 2), the programmatic duties of Lei 38/2018 arts. 11 n.º 1 and 12 n.º 1-2, LO 3/2014 art. 4 n.º 2
a)-g) except c), the list of elements of the register of interests (art. 8 n.º 1), Lei 72/2019 art. 4 valuation.
-/

namespace Law.Acts.Varios.P1984

open Law

/-- Same day and month `k` years later (deadlines counted in years). -/
def addYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Entry-into-force rules -/

def pubLei27_2002 : Date := ⟨2002, 11, 8⟩

/-- Parts of Lei 27/2002 with a special start. -/
inductive Lei27Part
  | art2n1c
  | hospitalManagementChapterIII
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 27/2002 [decreto] art. 5 (vigor 1900-01-01). In force 60 days after publication, except art. 2 n.º 1 c) and chapter III of the hospital management regime, in force the day after publication. -/
def lei27InForceFrom : Lei27Part → Date
  | .other => pubLei27_2002.addDays 60
  | _ => pubLei27_2002.addDays 1

theorem lei27_dates :
    lei27InForceFrom .other = ⟨2003, 1, 7⟩ ∧ lei27InForceFrom .art2n1c = ⟨2002, 11, 9⟩ := by decide +kernel

def pubLei36_2011 : Date := ⟨2011, 6, 21⟩

/-- Source: Lei 36/2011 [corpo] art. 10 (vigor 1900-01-01). The law enters into force 90 days after publication. -/
def lei36InForce : Date := pubLei36_2011.addDays 90

def pubLei130_2015 : Date := ⟨2015, 9, 4⟩

/-- Source: Lei 130/2015 [decreto] art. 6 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def lei130InForce : Date := pubLei130_2015.addDays 30

def pubLei72_2019 : Date := ⟨2019, 9, 2⟩

/-- Source: Lei 72/2019 [corpo] art. 11 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def lei72InForce : Date := pubLei72_2019.addDays 30

theorem entry_dates :
    lei36InForce = ⟨2011, 9, 19⟩ ∧ lei130InForce = ⟨2015, 10, 4⟩ ∧ lei72InForce = ⟨2019, 10, 2⟩ := by decide +kernel

/-! ## Lei 32/2003 art. 5 -/

/-- Source: Lei 32/2003 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Shares of a TV operator that must be an SA are compulsorily nominative. -/
def sharesMustBeNominative (tvOperator mustBeSA : Bool) : Bool := tvOperator && mustBeSA

/-- Source: Lei 32/2003 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Annual disclosure duty met in a calendar year: holders list, special rights, holdings elsewhere, together with the report and accounts and editorial statute, in a national general-information periodical of largest circulation. -/
def disclosureMet (holdersAndRightsListed holdingsElsewhereListed withReportAccountsStatute
    inLargestNationalPeriodical publishedThisYear : Bool) : Bool :=
  holdersAndRightsListed && holdingsElsewhereListed && withReportAccountsStatute &&
    inLargestNationalPeriodical && publishedThisYear

/-- Source: Lei 32/2003 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Significant influence is presumed from 10 % of the capital or of the voting rights (milli-percent). -/
def influencePresumed (capitalShare voteShare : Rate) : Bool :=
  decide (capitalShare ≥ 10000) || decide (voteShare ≥ 10000)

/-- Source: Lei 32/2003 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Qualified participation: one enabling significant influence on management; at or above 10 % this is presumed unless rebutted, below it must be shown. Holdings are aggregated per CVM arts. 20-21 (n.º 4) by the caller. -/
def qualifiedParticipation (capitalShare voteShare : Rate) (rebutted influenceShown : Bool) : Bool :=
  if influencePresumed capitalShare voteShare then !rebutted else influenceShown

theorem ten_percent_cliff (r : Bool) :
    qualifiedParticipation 10000 0 false r = true ∧ qualifiedParticipation 9999 9999 false false = false := by
  cases r <;> decide

/-! ## Lei 19/2008 -/

/-- Source: Lei 19/2008 [corpo] art. 1 (vigor 1900-01-01). Registration in the proxies database is mandatory for irrevocable proxies containing powers to transfer ownership of immovables. -/
def proxyRegistrationMandatory (irrevocable powersToTransferImmovables : Bool) : Bool :=
  irrevocable && powersToTransferImmovables

/-- Source: Lei 19/2008 [corpo] art. 1 (vigor 1900-01-01). The Government regulates the database within 90 days from the law's entry into force. -/
def proxyRegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: Lei 19/2008 [corpo] art. 4 n.º 1 (vigor 2015-04-27). Protected whistleblowers: public administration, State-sector companies or private-sector workers reporting infractions known in or because of their functions. -/
def protectedWhistleblower (coveredWorker reportedInfraction knownThroughFunctions : Bool) : Bool :=
  coveredWorker && reportedInfraction && knownThroughFunctions

/-- Source: Lei 19/2008 [corpo] art. 4 n.º 2 (vigor 2015-04-27). A disciplinary sanction applied up to one year after the report is presumed abusive unless proven otherwise. -/
def sanctionPresumedAbusive (isProtected : Bool) (reportDate sanctionDate : Date) : Bool :=
  isProtected && decide (reportDate ≤ sanctionDate) && decide (sanctionDate ≤ addYears reportDate 1)

/-- Source: Lei 19/2008 [corpo] art. 4 n.º 2 (vigor 2015-04-27). The sanction is treated as abusive when presumed and the presumption is not rebutted. -/
def sanctionAbusive (isProtected : Bool) (reportDate sanctionDate : Date) (rebutted : Bool) (otherwiseProven : Bool) : Bool :=
  if sanctionPresumedAbusive isProtected reportDate sanctionDate then !rebutted else otherwiseProven

/-- Source: Lei 19/2008 [corpo] art. 4 n.º 3 a) (vigor 2015-04-27). Anonymity holds until the accusation, but never towards the investigators. -/
def identityHidden (isProtected accusationMade requesterIsInvestigator : Bool) : Bool :=
  isProtected && !accusationMade && !requesterIsInvestigator

/-- Source: Lei 19/2008 [corpo] art. 4 n.º 3 b) (vigor 2015-04-27). After the accusation the worker is transferred on request, without the employer being able to refuse. -/
def transferGranted (isProtected accusationMade requested : Bool) : Bool :=
  isProtected && accusationMade && requested

theorem abusive_window_one_year :
    sanctionPresumedAbusive true ⟨2020, 3, 1⟩ ⟨2021, 3, 1⟩ = true ∧
    sanctionPresumedAbusive true ⟨2020, 3, 1⟩ ⟨2021, 3, 2⟩ = false := by decide +kernel

/-! ## Lei 10/2009 art. 10 -/

/-- Source: Lei 10/2009 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The authorized reverse-charge rule covers supplies under public contracts of at least 5 000 € whose acquirer is the State or another public-law legal person. -/
def reverseChargeCovered (contractValue : Cents) (acquirerIsStateOrPublicPerson : Bool) : Bool :=
  decide (contractValue ≥ 500000) && acquirerIsStateOrPublicPerson

/-- Source: Lei 10/2009 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The authorization must be used within 60 days after the Council approves the derogation request (art. 395 of Directive 2006/112/CE). -/
def ivaAuthorizationInTime (councilApproval use : Date) : Bool :=
  decide (councilApproval ≤ use) && decide (use ≤ councilApproval.addDays 60)

theorem reverse_charge_threshold_inclusive :
    reverseChargeCovered 500000 true = true ∧ reverseChargeCovered 499999 true = false := by decide +kernel

/-! ## Lei 36/2011 art. 5 -/

/-- Source: Lei 36/2011 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The Regulamento is presented within 90 days after entry into force. -/
def regulamentoPresentationDeadline : Date := lei36InForce.addDays 90

/-- Source: Lei 36/2011 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Public discussion lasts 30 days from its start. -/
def publicDiscussionEnd (start : Date) : Date := start.addDays 30

/-- Source: Lei 36/2011 [corpo] art. 5 n.º 6 (vigor 1900-01-01). The Regulamento must be revised at most three years after its last approval or revision, or earlier when the evolution of open standards justifies it. -/
def revisionDue (lastApprovalOrRevision today : Date) (evolutionJustifies : Bool) : Bool :=
  evolutionJustifies || decide (addYears lastApprovalOrRevision 3 ≤ today)

theorem regulamento_deadline : regulamentoPresentationDeadline = ⟨2011, 12, 18⟩ := by decide +kernel

/-! ## Lei 38/2018 -/

/-- Facts relevant to legitimacy (art. 7). -/
structure Applicant where
  portuguese : Bool
  age : Nat
  interdictedForPsychicAnomaly : Bool
  identityDiffersFromBirthSex : Bool
  intersex : Bool
  identityManifested : Bool
  deriving DecidableEq, Repr

/-- How the request is made. -/
inductive Route
  | adultOwnRequest
  | minorViaRepresentatives
  | intersex
  deriving DecidableEq, Repr

/-- Source: Lei 38/2018 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Portuguese adults, not interdicted or incapacitated for psychic anomaly, whose gender identity differs from the sex assigned at birth. -/
def legitimacyN1 (a : Applicant) : Bool :=
  a.portuguese && decide (18 ≤ a.age) && !a.interdictedForPsychicAnomaly && a.identityDiffersFromBirthSex

/-- Source: Lei 38/2018 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Portuguese aged 16 to 18 may request through their legal representatives. -/
def legitimacyN2 (a : Applicant) : Bool :=
  a.portuguese && decide (16 ≤ a.age) && decide (a.age < 18)

/-- Source: Lei 38/2018 [corpo] art. 7 n.º 3 (vigor 1900-01-01). An intersex person may request from the moment the gender identity manifests itself. -/
def legitimacyN3 (a : Applicant) : Bool := a.intersex && a.identityManifested

/-- Source: Lei 38/2018 [corpo] art. 7 n.º 2 (vigor 1900-01-01). For 16-17-year-olds the registrar must hold an in-person hearing and obtain a doctor's or psychologist's report attesting only decision capacity and informed will. -/
def minorRequestComplete (requestedByRepresentatives inPersonHearing reportOnCapacityOnly consentFreeAndInformed : Bool) : Bool :=
  requestedByRepresentatives && inPersonHearing && reportOnCapacityOnly && consentFreeAndInformed

/-- Source: Lei 38/2018 [corpo] art. 7 (vigor 1900-01-01). Routes available to an applicant. -/
def routes (a : Applicant) : List Route :=
  (if legitimacyN1 a then [.adultOwnRequest] else []) ++
  (if legitimacyN2 a then [.minorViaRepresentatives] else []) ++
  (if legitimacyN3 a then [.intersex] else [])

/-- Source: Lei 38/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The eight-working-day duty to register applies when the legitimacy requirements of art. 7 n.os 1 and 2 are verified (n.º 3 is not cited). -/
def art9DutyApplies (a : Applicant) (minorFormalitiesMet : Bool) : Bool :=
  legitimacyN1 a || (legitimacyN2 a && minorFormalitiesMet)

def isWorkingDay (isHoliday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !isHoliday d

/-- Next working day strictly after `d` (searching at most `fuel` + 1 days). -/
def nextWorkingDay (isHoliday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | f + 1 => let e := d.addDays 1; if isWorkingDay isHoliday e then e else nextWorkingDay isHoliday e f

/-- `n` working days after `d`. -/
def addWorkingDays (isHoliday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextWorkingDay isHoliday (addWorkingDays isHoliday d n) 30

/-- Source: Lei 38/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The registrar registers within at most eight working days from submission. -/
def decisionDeadline (isHoliday : Date → Bool) (submitted : Date) : Date :=
  addWorkingDays isHoliday submitted 8

/-- Source: Lei 38/2018 [corpo] art. 9 n.º 2 (vigor 1900-01-01). No proof of medical procedures (surgery, sterilization, hormone therapy) or psychological/psychiatric treatment may be required as basis of the decision. -/
def requirementAdmissible (requiresMedicalOrPsychProof : Bool) : Bool := !requiresMedicalOrPsychProof

/-- Source: Lei 38/2018 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Hierarchical appeal to the IRN president lies against an unfavourable decision or against non-compliance with the deadlines. -/
def appealAvailable (unfavourable deadlineMissed : Bool) : Bool := unfavourable || deadlineMissed

/-- Source: Lei 38/2018 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The person must start updating identity documents within 30 days of the averbamento. -/
def idUpdateDeadline (averbamento : Date) : Date := averbamento.addDays 30

/-- Source: Lei 38/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Rights constituted and obligations assumed before recognition are unaffected: the set of prior rights is the same after the change. -/
def priorRightsAfterChange {α : Type} (priorRights : List α) : List α := priorRights

/-- Source: Lei 38/2018 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The DGS defines the intervention model within at most 270 days (trigger supplied by the caller). -/
def dgsModelDeadline (start : Date) : Date := start.addDays 270

/-- Source: Lei 38/2018 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The ministers adopt the administrative measures for n.º 1 within at most 180 days (trigger supplied by the caller). -/
def educationMeasuresDeadline (start : Date) : Date := start.addDays 180

theorem eight_working_days_example :
    decisionDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 23⟩ := by decide +kernel

theorem under16_non_intersex_no_route (a : Applicant) (h : a.age < 16) (hi : a.intersex = false) :
    routes a = [] := by
  have h1 : legitimacyN1 a = false := by
    simp only [legitimacyN1]; have : ¬ 18 ≤ a.age := by omega
    simp [this]
  have h2 : legitimacyN2 a = false := by
    simp only [legitimacyN2]; have : ¬ 16 ≤ a.age := by omega
    simp [this]
  simp [routes, h1, h2, legitimacyN3, hi]

theorem interdicted_adult_no_route_unless_intersex (a : Applicant) (h18 : 18 ≤ a.age)
    (hint : a.interdictedForPsychicAnomaly = true) (hi : a.intersex = false) : routes a = [] := by
  have h2 : legitimacyN2 a = false := by
    simp only [legitimacyN2]; have : ¬ a.age < 18 := by omega
    simp [this]
  simp [routes, legitimacyN1, hint, h2, legitimacyN3, hi]

/-- With art. 7 n.º 3 read as an autonomous ground (a choice of this module), an intersex child of
10 has standing. -/
theorem intersex_under16_has_standing :
    routes ⟨true, 10, false, true, true, true⟩ = [.intersex] := by decide +kernel

/-- Finding that depends on the reading: if art. 9 n.º 1 covers only the requests of art. 7 n.os 1
and 2, it sets no registration duty or deadline for an applicant under 16. Only an intersex
applicant can have standing at that age, and only if art. 7 n.º 3 is an autonomous ground. -/
theorem art9_deadline_omits_intersex_route (a : Applicant) (m : Bool) (h : a.age < 16) :
    art9DutyApplies a m = false := by
  have h1 : legitimacyN1 a = false := by
    simp only [legitimacyN1]; have : ¬ 18 ≤ a.age := by omega
    simp [this]
  have h2 : legitimacyN2 a = false := by
    simp only [legitimacyN2]; have : ¬ 16 ≤ a.age := by omega
    simp [this]
  simp [art9DutyApplies, h1, h2]

/-! ## Lei 72/2019 -/

/-- Source: Lei 72/2019 [corpo] art. 3 n.º 1 (vigor 2025-03-28). The right may be exercised within 10 years from publication (2019-09-02). -/
def acquisitionWindowOpen (d : Date) : Bool :=
  decide (pubLei72_2019 ≤ d) && decide (d ≤ addYears pubLei72_2019 10)

/-- Holder of the potestative right. -/
inductive Holder
  | landOwner
  | improvementOwner
  deriving DecidableEq, Repr

/-- Source: Lei 72/2019 [corpo] art. 3 n.º 2 (vigor 2025-03-28). The owner of the component of greater value (art. 4) holds the right and compensates the other at the assessed value. -/
def rightHolder (landValue improvementValue : Cents) : Option Holder :=
  if landValue > improvementValue then some .landOwner
  else if improvementValue > landValue then some .improvementOwner
  else none

/-- Source: Lei 72/2019 [corpo] art. 3 n.º 2 (vigor 2025-03-28). Compensation owed by the holder: the value of the other component. -/
def compensation (landValue improvementValue : Cents) : Option Cents :=
  match rightHolder landValue improvementValue with
  | some .landOwner => some improvementValue
  | some .improvementOwner => some landValue
  | none => none

/-- Forum of exercise (art. 3 n.º 3, art. 5). -/
inductive Forum
  | court
  | arbitralTribunal
  | outOfCourt
  deriving DecidableEq, Repr

/-- Source: Lei 72/2019 [corpo] art. 3 n.º 3 (vigor 2025-03-28). Exercise is judicial, without prejudice to arbitration under art. 5; an out-of-court exercise is not valid. -/
def validExercise (claimant : Holder) (landValue improvementValue : Cents) (d : Date) (f : Forum) : Bool :=
  acquisitionWindowOpen d && rightHolder landValue improvementValue == some claimant && f != .outOfCourt

theorem window_end :
    acquisitionWindowOpen ⟨2029, 9, 2⟩ = true ∧ acquisitionWindowOpen ⟨2029, 9, 3⟩ = false := by decide +kernel

theorem equal_values_no_holder (v : Cents) : rightHolder v v = none := by
  simp [rightHolder]

/-- Source: Lei 72/2019 [corpo] art. 6 n.º 1 (vigor 2025-03-28). Municipalities draw up the detail plans within at most two years (trigger supplied by the caller). -/
def detailPlanDeadline (start : Date) : Date := addYears start 2

/-- Regularization path of art. 6. -/
inductive RegPath
  | detailPlan
  | rjueRegularization
  deriving DecidableEq, Repr

/-- Source: Lei 72/2019 [corpo] art. 6 n.º 2 (vigor 2025-03-28). Without a detail plan (not drawn up, or impossible given the few buildings) RJUE regularization of illegal or extraordinary works is used. -/
def regPath (planExists : Bool) : RegPath := if planExists then .detailPlan else .rjueRegularization

/-- Source: Lei 72/2019 [corpo] art. 6 n.º 3 (vigor 2025-03-28). In those extraordinary regularizations new destaques are allowed without the 10-year interval between destaques. -/
def destaqueAllowed (path : RegPath) (tenYearIntervalMet otherConditions : Bool) : Bool :=
  otherConditions && (path == .rjueRegularization || tenYearIntervalMet)

/-- Source: Lei 72/2019 [corpo] art. 9 (vigor 1900-01-01). The Azores Government Council fixes the incentives within 30 days after entry into force. -/
def incentivesDeadline : Date := lei72InForce.addDays 30

theorem incentives_deadline : incentivesDeadline = ⟨2019, 11, 1⟩ := by decide +kernel

/-! ## Lei 1-A/2020 art. 5 -/

/-- Source: Lei 1-A/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Members taking part by telematic means count for quorum and votes; the form of participation must be recorded in the minutes. -/
def countsForQuorum (presentInPerson participatesTelematically : Bool) : Bool :=
  presentInPerson || participatesTelematically

/-- Source: Lei 1-A/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Minutes are regular only if they record how each telematic member took part. -/
def minutesRegular (anyTelematic formRecorded : Bool) : Bool := !anyTelematic || formRecorded

/-- Source: Lei 1-A/2020 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Public tests may be held by videoconference when jury and candidate agree and the technical conditions exist. -/
def videoTestAllowed (juryAgrees candidateAgrees technicalConditions : Bool) : Bool :=
  juryAgrees && candidateAgrees && technicalConditions

/-! ## LO 3/2014 (EFSE) -/

/-- Source: LO 3/2014 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The EFSE has three members: a president from the listed top careers with experience in classified matters, and two lawyers in full civil and political rights, of recognised probity. -/
def compositionValid (presidentFromListedCareer presidentExperienced : Bool)
    (otherLawyers : List (Bool × Bool × Bool)) : Bool :=
  presidentFromListedCareer && presidentExperienced && otherLawyers.length == 2 &&
    otherLawyers.all (fun (law, rights, probity) => law && rights && probity)

/-- Source: LO 3/2014 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Elected by two thirds of the deputies present, not less than the absolute majority of deputies in office. -/
def elected (votesFor present inOffice : Nat) : Bool :=
  decide (2 * present ≤ 3 * votesFor) && decide (inOffice < 2 * votesFor)

theorem twoThirds_suffices_from_173 (p v : Nat) (hp : 173 ≤ p) (h : 2 * p ≤ 3 * v) : elected v p 230 = true := by
  simp [elected]; omega

theorem floor_binds_at_172 : 2 * 172 ≤ 3 * 115 ∧ elected 115 172 230 = false := by decide +kernel

/-- Source: LO 3/2014 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Four-year mandate. -/
def mandateEnd (start : Date) : Date := addYears start 4

/-- Source: LO 3/2014 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Members take office before the President of the Assembleia within 10 days of election. -/
def takeOfficeDeadline (election : Date) : Date := election.addDays 10

/-- Source: LO 3/2014 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Deliberation outcome; on a tie the president (or substitute) has the casting vote. -/
def deliberation (yes no : Nat) (presidentSidesYes : Bool) : Bool :=
  if yes > no then true else if no > yes then false else presidentSidesYes

theorem no_tie_with_three_votes (y n : Nat) (h : y + n = 3) (b c : Bool) :
    deliberation y n b = deliberation y n c := by
  have : y ≠ n := by omega
  unfold deliberation; split <;> (try rfl); split <;> (try rfl); omega

/-- Source: LO 3/2014 [corpo] art. 4 n.º 2 c) (vigor 1900-01-01). The classifying entity must be notified of expiry at least 30 days before the expiry date. -/
def expiryNoticeInTime (notice expiry : Date) : Bool := decide (notice.addDays 30 ≤ expiry)

/-- Source: LO 3/2014 [corpo] art. 4 n.º 2 h) (vigor 1900-01-01). The annual report on year `y` is presented to the Assembleia by 31 January of `y + 1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: LO 3/2014 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The EFSE gives its opinion within 30 days of receiving the request. -/
def opinionDeadline (received : Date) : Date := received.addDays 30

/-- Source: LO 3/2014 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A reclamação or contentious challenge of a refusal on State-secret grounds requires the prior request and the issued EFSE opinion. -/
def challengeAdmissible (requested : Bool) (opinionIssued : Option Date) : Bool :=
  requested && opinionIssued.isSome

/-- Source: LO 3/2014 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The challenge period (of `days` days under the general regime) runs only from the date the opinion is issued. -/
def challengePeriodEnd (opinionIssued : Option Date) (days : Nat) : Option Date :=
  opinionIssued.map (·.addDays days)

/-- Source: LO 3/2014 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Members must issue the art. 5 opinions within 30 days. -/
def opinionDutyMet (received issued : Date) : Bool := decide (issued ≤ received.addDays 30)

/-- Source: LO 3/2014 [corpo] art. 6 n.º 1 d) (vigor 1900-01-01). The annual report is presented in hearing before the constitutional affairs committee by 31 March each year. -/
def hearingDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: LO 3/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Members who are administrative judges must declare impediment in challenges of refusals of access or of lifting secrecy based on State-secret classification. -/
def mustDeclareImpediment (isAdministrativeJudge stateSecretCase : Bool) : Bool :=
  isAdministrativeJudge && stateSecretCase

/-- Source: LO 3/2014 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The secrecy duty of n.º 1 c) applies during and after the mandate. -/
def secrecyDuty (wasMember : Bool) (_mandateEnded : Bool) : Bool := wasMember

theorem opinion_deadlines_agree (r i : Date) : opinionDutyMet r i = decide (i ≤ opinionDeadline r) := rfl

theorem report_before_hearing (y : Nat) : annualReportDeadline y < hearingDeadline y := by
  show Date.key _ < Date.key _; simp [Date.key, annualReportDeadline, hearingDeadline]

/-- Finding (depends on the reading): if only an issued opinion opens the challenge, without one it
is never admissible and its period never starts, whatever the delay of the EFSE. There is no defect
if the lack of the opinion stops nothing after the 30 days. -/
theorem no_opinion_blocks_challenge (d : Nat) :
    challengeAdmissible true none = false ∧ challengePeriodEnd none d = none := ⟨rfl, rfl⟩

/-- Finding (depends on the reading, as the previous one): after the 30 days of the EFSE the opinion
is still required. -/
theorem late_opinion_still_required (r : Date) :
    opinionDutyMet r ⟨r.y + 1, r.m, r.d⟩ = false → challengeAdmissible true none = false := fun _ => rfl

/-- Source: LO 3/2014 [corpo] art. 8 n.º 2 (vigor 2015-08-29). The register of interests is updated within at most 15 days of a supervening change. -/
def registerUpdateInTime (change update : Date) : Bool := decide (update ≤ change.addDays 15)

/-- Consequence of art. 8 n.º 3. -/
inductive RegisterConsequence
  | none
  | ineligible
  | mandateCeases
  deriving DecidableEq, Repr

/-- Source: LO 3/2014 [corpo] art. 8 n.º 3 (vigor 2015-08-29). Non-compliance with n.os 1-2 makes a candidate ineligible or ends a member's mandate. -/
def registerConsequence (isMember registerComplete : Bool) (change : Option Date) (update : Option Date) (today : Date) :
    RegisterConsequence :=
  let lateUpdate : Bool := match change, update with
    | some c, some u => !registerUpdateInTime c u
    | some c, none => decide (c.addDays 15 < today)
    | none, _ => false
  if !registerComplete || lateUpdate then (if isMember then .mandateCeases else .ineligible) else .none

/-! ## Portaria 197/2006 art. 3 -/

/-- Source: Portaria 197/2006 [corpo] art. 3 n.º 1 (vigor 2010-05-04). The request to the DGPA is in writing with certificates of registration with social security and the tax administration for fishing. -/
def requestComplete (inWriting socialSecurityCert taxCert : Bool) : Bool := inWriting && socialSecurityCert && taxCert

/-- Source: Portaria 197/2006 [corpo] art. 3 n.º 2 (vigor 2010-05-04). For the river Minho case (art. 2 n.º 3) the request also needs the justification of difficulty reaching the auction, confirmed by the maritime authority, and information on the usual landing port and period. -/
def minhoRequestComplete (base justification confirmedByMaritimeAuthority portAndPeriodInfo : Bool) : Bool :=
  base && justification && confirmedByMaritimeAuthority && portAndPeriodInfo

/-- Source: Portaria 197/2006 [corpo] art. 3 n.º 3 (vigor 2010-05-04). A DGPA restriction of landing ports or hours applies only if announced by harbour-master edict at least eight days in advance. -/
def restrictionApplies (edict effective : Date) : Bool := decide (edict.addDays 8 ≤ effective)

end Law.Acts.Varios.P1984
