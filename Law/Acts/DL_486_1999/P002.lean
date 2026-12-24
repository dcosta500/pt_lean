import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# Código dos Valores Mobiliários (`DL 486/1999 [anexo]`), batch 002

## Formalized
* **26** annulled capital increase of a listed company. **26-B** votes on the remuneration policy.
  **26-G** remuneration report. **26-L** proxy advisers.
* **29-F** languages of regulated information. **29-G** annual report. **29-I** report on payments to public
  administrations. **29-J** half-yearly information. **29-K** other information. **29-L** waiver by the CMVM.
  **29-M** exempt issuers. **29-N** equivalence for issuers from outside the EU. **29-R** managers' transactions.
* **29-T / 29-V** disclosure and aggregation of transactions with related parties.
* **32** investor associations. **44** record of the issue. **48** conversion. **51** reconstruction.
  **64-A** issuers in liquidation or insolvency. **77** refusal of registration. **79** rectification and
  challenge. **89** operational rules.

Triaged: 29-O (list of matters for CMVM regulations).

## Units and inputs
Money in cents; votes are share counts; percentages are compared by cross-multiplication. Facts left to judgment
are `Bool` inputs. A nominal value in another currency is given as its euro equivalent at the date of issue.

## Readings
* Periods exclude the day of the event and end on the matching day (Código Civil 279.º b), c)), through
  `Date.addDays`, `addMonths`, `addYears`. The last day of a period for an act moves off a Sunday
  or a holiday (279.º e)): 26 n.º 3, 26-L n.º 9, 29-G n.º 1, 29-I n.º 1, 29-J n.º 1, 29-L n.º 2, 44
  n.º 2, 64-A n.º 4 and 77 n.º 3. Judicial holidays count too for the acts in court of 51 n.º 5 and
  79 n.º 3. Durations do not move: 26-G n.º 5, 26-L n.º 5, the 10 years of 29-G n.º 1, 48 n.º 1 and
  51 n.º 3.
* "15 dias": two weeks under Código Civil 279.º d), or 15 working days if the CPA (87.º) governs. 26-L n.º 9 uses
  the first; for 29-L n.º 2 both are given (`waiverDeadlineCivil`, `waiverDeadlineCPA`).
* 26 n.º 4: the text asks for a written demand in n.º 3, but n.º 4 only speaks of creditors who "se tenham
  dirigido à sociedade"; n.º 4 is encoded without the written form.
* 26-G n.º 5: the 10 years are counted from the publication.
* 29-F n.º 3 is read as "Portugal and at least one other Member State". Read literally ("mais do que um
  Estado-Membro") it would overlap with n.º 4, which is the special rule for securities not admitted in Portugal.
* 29-F n.º 8 is read with its own market condition ("num ou mais Estados-Membros"), not that of n.º 7.
* 29-K n.º 2: "no final de cada mês civil" is read as the moment to which the number refers, so
  `votesDisclosureDay` does not move. The other reading takes it as a deadline, and a month that
  ends on a Sunday or holiday would then give the next working day.
* 29-M n.ºs 1 and 3: "apenas" is read over all the debt issued, so debt for less than one year, to
  which the section does not apply (n.º 3), still counts and can take the exemption away. The other
  reading leaves that debt out of the test.
* 29-K n.º 1 f): "exceda" is strictly above the limit and "se torne inferior" strictly below.
* 29-L: "artigos anteriores" is read within the same section (29-F to 29-K).
* 29-V: only transactions that fail 29-S n.º 1 and are not exempt under 29-U are added up.
* 44 n.º 2, 48 n.º 1, 77 n.º 3: the text does not say when the period starts. It is counted from the change, from
  the decision and from the provisional registration.
* 51 n.º 3: the 45 days run from the later of the publication and the last communication to a holder.
* 64-A n.º 2 c): the declaration of insolvency is accepted as a trigger for any issuer ("nos demais
  casos" is not modelled); n.º 4 takes the earliest event.
* 64-A n.º 1: "liquidação" is read in the sense of n.º 2 b). No event of n.º 2 is a solvent
  voluntary dissolution, so for one the six months of n.º 4 have no start, but n.º 1 applies at
  once, without a period.
* 29-I n.º 1: "decorridos seis meses a contar do termo de cada exercício" is read as a deadline of
  six months. To the letter it would be a first day with no last one, but the duty is "anualmente",
  so this is loose drafting and not a conflict.
* 79 n.º 3: the 90 days and the three years are both limits to bring an action, so Sundays, holidays
  and judicial holidays move their ends (Código Civil 279.º e) and 296.º). Two other readings: the
  three years are an outer limit that ends the right, like a prescription, and do not move; the
  application may be filed during the judicial holidays, so they are not equated to Sundays.

## Findings
None. The three candidates of the author (29-I n.º 1, 44 n.º 3, 64-A n.º 1) are withdrawn: see the
readings above and the observation below.

## Observation on the consolidated text (not a finding)
* 44 n.º 3: the consolidated text reproduces the register "quanto aos elementos referidos nas
  alíneas a), b) e c) do número anterior e suas alterações", and n.º 2 has no alíneas. The
  republication annexed to Lei 35/2018 (Anexo IV) says "quanto aos elementos referidos nas alíneas
  a), b) e c) do n.º 1 e suas alterações". The difference is in the consolidation, not in the law;
  `reproducedItems` is applied to the items of n.º 1.

* 26-G n.º 2 d): "sociedades pertencentes ao mesmo grupo, na aceção da alínea g) do n.º 1 do artigo
  2.º do Decreto-Lei n.º 158/2009". In the DB that alínea defines "'Empresas coligadas', duas ou
  mais empresas em relação de grupo", and "'Grupo'" is alínea i). The result is the same, and the
  DB has no earlier wording to tell when the letter was right. Art. 245-C has the same reference.

## Noted, not claimed as findings
* `mixed_debt_issuer_not_exempt`: 29-M n.º 1 b) and c) each say "apenas"; an issuer with one security of each kind
  meets neither, although each security alone would exempt it.
* `single_market_old_debt_freer`: in a single Member State, old debt of 50 000 euros has the free language choice of
  29-F n.º 7 but new debt of 100 000 euros has not. It depends on the reading of n.º 8 given above.
* 79 n.º 3 counts the three years from "a data do registo", which a refusal lacks: a refusal has only the 90 days.
* `equivalence_silent_on_decreases`: 29-N n.º 1 g) accepts a foreign law that does not report decreases.
* 26-L: the DB row starts with a copy of the text of 26-K. Only the text of 26-L proper is encoded.
* 26-L n.º 8 is encoded as it stands; it does not say "também", and the article has no express rule for advisers
  with their seat in the Union.

## Left out
* 26-G n.º 3 and n.º 7, 29-F n.º 1 (final part), 29-G n.º 5, 29-N n.º 2, 3 and 5, 29-R n.ºs 1 to 3, 29-T n.º 4, 51 n.º 2,
  64-A n.ºs 3 and 7: purposes, responsibilities, powers and references with nothing to compute.
* 29-J n.º 2 (content of the interim management report), n.º 5 a), d), e) and n.º 6: accounting
  content left to judgment.
* 89 n.º 1: the managing entity approves and applies the rules; nothing to compute.
-/

namespace Law.Acts.DL_486_1999.P002
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Prazos (Cal pt roll ccOpen ccEnd ccEndJuizo)

/-- Last day of a period of `k` months for an act, moved off a Sunday or a holiday.

Source: DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def fimMeses (C : Cal) (start : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths start k).toDays

/-! ## 26 — annulment of a capital increase -/

/-- Valuation of the shares to be amortised. -/
structure ExpertValuation where
  realValue : Cents
  qualified : Bool
  independent : Bool
  designatedByCMVM : Bool

/-- Source: DL 486/1999 [anexo] art. 26 n.º 1 (vigor 2022-01-01). The annulment of the increase amortises the new
shares when the company has shares admitted to a regulated market and the new shares were admitted too. -/
def newSharesAmortised (increaseAnnulled issuerListed newSharesAdmitted : Bool) : Bool :=
  increaseAnnulled && issuerListed && newSharesAdmitted

/-- Source: DL 486/1999 [anexo] art. 26 n.º 2 (vigor 2022-01-01). The consideration is the real value of the shares set
by a qualified and independent expert designated by the CMVM (paid by the company); `none` without such a valuation. -/
def amortisationConsideration (amortised : Bool) (v : ExpertValuation) : Option Cents :=
  if amortised && v.qualified && v.independent && v.designatedByCMVM then some v.realValue else none

/-- Last day for creditors to demand guarantees.

Source: DL 486/1999 [anexo] art. 26 n.º 3 (vigor 2022-01-01); DL 47344/1966 [anexo] art. 279 c), e)
(vigor 1900-01-01). -/
def creditorDeadline (C : Cal) (annulmentRegistered : Date) : Nat :=
  fimMeses C annulmentRegistered 6

/-- A creditor of the company. -/
structure Creditor where
  constituted : Date
  approached : Option Date
  inWriting : Bool
  unmatured : Bool
  paidOrGuaranteed : Bool

/-- Source: DL 486/1999 [anexo] art. 26 n.º 3 (vigor 2022-01-01). May the creditor claim guarantees? The right must be
older than the registration of the annulment, the debt not yet due, and the demand written and within six months. -/
def mayDemandGuarantee (C : Cal) (annulmentRegistered : Date) (c : Creditor) : Bool :=
  decide (c.constituted < annulmentRegistered) && c.unmatured && c.inWriting &&
    match c.approached with
    | some d => decide (d.toDays ≤ creditorDeadline C annulmentRegistered)
    | none => false

/-- Source: DL 486/1999 [anexo] art. 26 n.º 4 (vigor 2022-01-01). Does the creditor hold up the payment to shareholders?
Yes if it is an earlier creditor that approached the company in time and is neither paid nor guaranteed. -/
def blocksPayment (C : Cal) (annulmentRegistered : Date) (c : Creditor) : Bool :=
  decide (c.constituted < annulmentRegistered) && !c.paidOrGuaranteed &&
    match c.approached with
    | some d => decide (d.toDays ≤ creditorDeadline C annulmentRegistered)
    | none => false

/-- Source: DL 486/1999 [anexo] art. 26 n.º 4 (vigor 2022-01-01). The consideration may be paid only after the six months
have passed and once no creditor of that group is left unpaid and without guarantee. -/
def considerationPayable (C : Cal) (annulmentRegistered today : Date) (cs : List Creditor) : Bool :=
  decide (creditorDeadline C annulmentRegistered < today.toDays) &&
    cs.all (fun c => !blocksPayment C annulmentRegistered c)

/-- The six months must be waited out even if the company has no creditors at all. -/
theorem no_payment_within_six_months (C : Cal) (reg today : Date) (cs : List Creditor)
    (h : today.toDays ≤ creditorDeadline C reg) : considerationPayable C reg today cs = false := by
  have : ¬ creditorDeadline C reg < today.toDays := Nat.not_lt.mpr h
  simp [considerationPayable, this]

/-- Registered on 16 February 2026: the six months end on Sunday 16 August and move to Monday, so a
creditor is heard on the 17th and the consideration waits until the 18th. -/
example :
    mayDemandGuarantee pt ⟨2026, 2, 16⟩
      ⟨⟨2025, 5, 1⟩, some ⟨2026, 8, 17⟩, true, true, false⟩ = true ∧
    considerationPayable pt ⟨2026, 2, 16⟩ ⟨2026, 8, 17⟩ [] = false ∧
    considerationPayable pt ⟨2026, 2, 16⟩ ⟨2026, 8, 18⟩ [] = true := by decide +kernel

/-! ## 26-B — votes on the remuneration policy -/

/-- Who submits the policy. -/
inductive PolicyProposer | remunerationCommittee | boardOfDirectors
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 26-B n.º 1 and 2 (vigor 2022-01-01). The remuneration committee submits the policy,
or the board of directors when no committee was designated. -/
def policyProposer (committeeDesignated : Bool) : PolicyProposer :=
  if committeeDesignated then .remunerationCommittee else .boardOfDirectors

/-- The last vote of the general meeting on a policy. -/
structure PolicyVote where
  date : Date
  approved : Bool

/-- What has to be on the agenda. -/
inductive PolicySubmission | newProposal | revisedPolicy
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 26-B n.º 1 and 2 (vigor 2022-01-01). What must be submitted to a general meeting,
given the last vote and the date of the meeting after it. A rejected proposal must come back revised at the
next meeting. Otherwise a proposal is due on a relevant change of the policy in force, or when waiting for the
following meeting would exceed four years since the last one; it is due at once if there was none. -/
def policyDue (lastVote : Option PolicyVote) (relevantChange : Bool) (followingMeeting : Date) :
    Option PolicySubmission :=
  match lastVote with
  | none => some .newProposal
  | some v =>
    if !v.approved then some .revisedPolicy
    else if relevantChange || decide (addYears v.date 4 < followingMeeting) then some .newProposal
    else none

/-! ## 26-G — remuneration report -/

/-- Minimum content listed in 26-G n.º 2 a) to g). -/
inductive RemunerationItem
  | totalByComponent | complianceWithPolicy | fiveYearComparison | groupRemuneration
  | sharesAndOptions | clawback | deviationsAndDerogations
  deriving DecidableEq, Repr

/-- All seven items of n.º 2. -/
def remunerationItems : List RemunerationItem :=
  [.totalByComponent, .complianceWithPolicy, .fiveYearComparison, .groupRemuneration,
   .sharesAndOptions, .clawback, .deviationsAndDerogations]

/-- The report, seen through the conditions of the article. -/
structure RemunerationReport where
  clearAndComprehensive : Bool
  /-- Items given for each member of the management and supervisory bodies. -/
  items : List RemunerationItem
  /-- Recently appointed and former members are included. -/
  coversNewAndFormerMembers : Bool
  /-- Financial years covered by the yearly comparison of c), shown together. -/
  yearsCompared : Nat
  explainsUseOfPreviousVote : Bool
  specialCategoryData : Bool
  familyData : Bool

/-- Source: DL 486/1999 [anexo] art. 26-G n.º 1, 2, 4 and 9 (vigor 2022-01-01). Requirements of the yearly report of a
company with shares on a regulated market: all items for every member, including new and former ones, a
comparison over the last five years, how the previous vote was taken into account, and no special categories of
personal data nor data on the family situation. -/
def remunerationReportOk (r : RemunerationReport) : Bool :=
  r.clearAndComprehensive && r.coversNewAndFormerMembers && remunerationItems.all (r.items.contains ·) &&
  decide (5 ≤ r.yearsCompared) && r.explainsUseOfPreviousVote && !r.specialCategoryData && !r.familyData

/-- Where the information on remuneration may be presented. -/
inductive ReportForm | separateReport | chapterOfGovernanceReport | other
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 26-G n.º 8 (vigor 2022-01-01). The report may be replaced by a chapter of the annual
corporate governance report. -/
def reportFormOk : ReportForm → Bool
  | .other => false
  | _ => true

/-- Source: DL 486/1999 [anexo] art. 26-G n.º 4, 5 and 6 (vigor 2022-01-01). Yearly steps: the report goes to the annual
general meeting that follows the financial year, the auditor checks that the required information was given,
and the report is published on the issuer's website after the meeting. -/
def remunerationStepsOk (submittedToNextAnnualMeeting auditorChecked : Bool) (meeting published : Date) : Bool :=
  submittedToNextAnnualMeeting && auditorChecked && decide (meeting ≤ published)

/-- Source: DL 486/1999 [anexo] art. 26-G n.º 5 (vigor 2022-01-01). State of the website on a day after publication: for
10 years the report must be online; later it may stay only without the members' personal data. -/
def websiteOk (published today : Date) (online hasPersonalData : Bool) : Bool :=
  if today ≤ addYears published 10 then online else !(online && hasPersonalData)

/-! ## 26-L — proxy advisers -/

/-- Yearly public statement of a proxy adviser about its code of conduct. -/
structure CodeStatement where
  free : Bool
  onWebsite : Bool
  refersToCode : Bool
  reportsApplication : Bool
  /-- Clear and reasoned explanation for having no code, or for departing from it. -/
  explanation : Bool
  namesPartsNotFollowed : Bool
  /-- Alternative measures are stated, or there are none. -/
  statesAlternativesIfAny : Bool

/-- Comply or explain: an adviser with a code refers
to it and reports on its application, and if it departs from a recommendation says which parts, why, and with what
alternative measures; an adviser without a code explains why. The yearly, free disclosure on the
website is asked only of an adviser with a code: n.º 1 states it for the code, and n.º 2 does not
repeat it for the explanation.

Source: DL 486/1999 [anexo] art. 26-L n.º 1, 2 and 3 (vigor 2022-01-01). -/
def codeStatementOk (appliesCode departsFromCode : Bool) (s : CodeStatement) : Bool :=
  if appliesCode then
    s.free && s.onWebsite && s.refersToCode && s.reportsApplication &&
      (!departsFromCode || (s.namesPartsNotFollowed && s.explanation && s.statesAlternativesIfAny))
  else s.explanation

/-- Information of 26-L n.º 4 a) to g). -/
inductive AdviserItem
  | methodsAndModels | informationSources | qualityProcedures | nationalConditions
  | votingPolicies | dialogue | conflictPolicy
  deriving DecidableEq, Repr

/-- All seven items of n.º 4. -/
def adviserItems : List AdviserItem :=
  [.methodsAndModels, .informationSources, .qualityProcedures, .nationalConditions,
   .votingPolicies, .dialogue, .conflictPolicy]

/-- Source: DL 486/1999 [anexo] art. 26-L n.º 4 (vigor 2022-01-01). The yearly public information on how research, advice and
voting recommendations are prepared must have at least the seven items. -/
def adviserInformationComplete (given : List AdviserItem) : Bool := adviserItems.all (given.contains ·)

/-- Source: DL 486/1999 [anexo] art. 26-L n.º 5 and 6 (vigor 2022-01-01). Must the information of n.º 4 be freely available
on the website on this day? Yes for at least three years from publication, unless it is part of the statement
on the code of conduct (n.º 1). -/
def adviserInformationMustBeOnline (published today : Date) (partOfCodeStatement : Bool) : Bool :=
  !partOfCodeStatement && decide (published ≤ today) && decide (today ≤ addYears published 3)

/-- Source: DL 486/1999 [anexo] art. 26-L n.º 7 (vigor 2022-01-01). An actual or potential conflict of interest, or a business
relation able to influence the work, is disclosed to clients at once, with the measures taken. -/
def conflictDisclosureOk (conflictOrRelation disclosedAtOnce measuresStated : Bool) : Bool :=
  !conflictOrRelation || (disclosedAtOnce && measuresStated)

/-- Source: DL 486/1999 [anexo] art. 26-L n.º 8 (vigor 2022-01-01). Advisers from outside the Union covered by the article:
neither the registered office nor the central administration in the Union, and activity through an establishment
in Portugal. -/
def thirdCountryAdviserCovered (seatInEU centralAdministrationInEU actsThroughPTEstablishment : Bool) : Bool :=
  !seatInEU && !centralAdministrationInEU && actsThroughPTEstablishment

/-- Source: DL 486/1999 [anexo] art. 26-L n.º 9 (vigor 2022-01-01). Last day (day number) to send the identification data to
the CMVM: 15 days from the start of activity, counted as two weeks. -/
def adviserRegistrationDeadline (C : Cal) (activityStarted : Date) : Nat :=
  Law.Prazos.ccEnd C activityStarted.toDays 15

/-! ## 29-F — languages -/

/-- Where a piece of information comes from. `art29 c` is article 29-c of the Code. -/
inductive InformationSource
  | art13A | art17 | art29 (letter : Char)
  | euLegislation (ownMandatoryLanguageRule : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 1 (vigor 2026-09-01). What counts as regulated information: that of 13.º-A,
17.º, 29.º-G to 29.º-K, 29.º-Q and 29.º-R, and other information under EU law without its own language rule. -/
def isRegulatedInformation : InformationSource → Bool
  | .art13A => true
  | .art17 => true
  | .art29 c => ['G', 'H', 'I', 'J', 'K', 'Q', 'R'].contains c
  | .euLegislation ownRule => !ownRule
  | .other => false

/-- A language in which the information was disclosed, with its status. -/
structure Language where
  portuguese : Bool
  english : Bool
  acceptedByCMVM : Bool
  /-- Accepted by the authority of the issuer's home Member State. -/
  acceptedByHomeState : Bool
  /-- Accepted by the authorities of all the (other) Member States where the securities are admitted. -/
  acceptedByOtherStates : Bool
  /-- "Idioma de uso corrente nos mercados financeiros internacionais". -/
  customaryInFinance : Bool
  deriving DecidableEq, Repr

/-- The four language regimes of n.ºs 2 to 5. -/
inductive LanguageRegime | onlyPortugal | portugalAndOthers | onlyOthers | foreignHomeState
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 2, 3, 4 and 5 (vigor 2026-09-01). Which paragraph governs, by home Member State
and by the regulated markets where the securities are admitted (`otherStates`: number of other Member States).
`none` when the article does not reach the issuer. -/
def languageRegime (portugalIsHome admittedInPortugal : Bool) (otherStates : Nat) : Option LanguageRegime :=
  match portugalIsHome, admittedInPortugal with
  | true, true => some (if otherStates = 0 then .onlyPortugal else .portugalAndOthers)
  | true, false => if otherStates = 0 then none else some .onlyOthers
  | false, true => some .foreignHomeState
  | false, false => none

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 2 (vigor 2026-09-01). Portuguese; English unless the CMVM objects; or another
language accepted by the CMVM. -/
def okForPortugal (cmvmOpposesEnglish : Bool) (l : Language) : Bool :=
  l.portuguese || (l.english && !cmvmOpposesEnglish) || (!l.english && l.acceptedByCMVM)

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 2, 3, 4 and 5 (vigor 2026-09-01). Do the languages used satisfy the regime?
Where two conditions are cumulative (n.ºs 3 and 4) one language may meet both. -/
def languagesOk (cmvmOpposesEnglish : Bool) (used : List Language) : LanguageRegime → Bool
  | .onlyPortugal => used.any (okForPortugal cmvmOpposesEnglish)
  | .portugalAndOthers => used.any (okForPortugal cmvmOpposesEnglish) &&
      used.any (fun l => l.acceptedByOtherStates || l.customaryInFinance)
  | .onlyOthers => used.any (fun l => l.acceptedByOtherStates || l.customaryInFinance) &&
      used.any (fun l => l.portuguese || l.customaryInFinance)
  | .foreignHomeState => used.any (fun l => l.portuguese || l.customaryInFinance)

/-- Who has to disclose. -/
inductive DisclosureDebtor | issuer | personWhoRequestedAdmission
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 6 (vigor 2026-09-01). Without the issuer's consent to the admission, the duties
fall on the person who requested it. -/
def disclosureDebtor (issuerConsented : Bool) : DisclosureDebtor :=
  if issuerConsented then .issuer else .personWhoRequestedAdmission

/-- The cut-off date used in 29-F n.º 8 and 29-M n.º 1 c). -/
def oldDebtCutoff : Date := ⟨2010, 12, 31⟩

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 7 (vigor 2026-09-01). Debt securities of at least 100 000 euros each (at the
date of issue) admitted to regulated markets in more than one Member State. -/
def largeDebtRule (unitNominal : Cents) (memberStates : Nat) : Bool :=
  decide (10000000 ≤ unitNominal) && decide (1 < memberStates)

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 8 (vigor 2026-09-01). The same rule for debt securities of at least 50 000 euros
each already admitted in one or more Member States before 31 December 2010, for their remaining life. -/
def oldDebtRule (unitNominal : Cents) (memberStates : Nat) (admitted maturity today : Date) : Bool :=
  decide (5000000 ≤ unitNominal) && decide (1 ≤ memberStates) && decide (admitted < oldDebtCutoff) &&
    decide (today ≤ maturity)

/-- Source: DL 486/1999 [anexo] art. 29-F n.º 7 a) and b) (vigor 2026-09-01). Languages open to that debt: one accepted by the
home authority and by the authorities of the other markets, or one customary in international finance. -/
def okForLargeDebt (used : List Language) : Bool :=
  used.any (fun l => (l.acceptedByHomeState && l.acceptedByOtherStates) || l.customaryInFinance)

/-- One version in English is enough for every issuer within the article, if English is customary in international
finance and the CMVM does not object. -/
theorem english_alone_suffices (l : Language) (r : LanguageRegime) (he : l.english = true)
    (hc : l.customaryInFinance = true) : languagesOk false [l] r = true := by
  cases r <;> simp [languagesOk, okForPortugal, he, hc]

/-- In a single Member State, debt of 50 000 euros admitted before the cut-off has the free choice of n.º 7, and debt
of 100 000 euros admitted later has not (with n.º 8 read by its own market condition). -/
theorem single_market_old_debt_freer :
    oldDebtRule 5000000 1 ⟨2009, 5, 4⟩ ⟨2039, 5, 4⟩ ⟨2026, 12, 9⟩ = true ∧
    largeDebtRule 10000000 1 = false ∧
    oldDebtRule 10000000 1 ⟨2020, 5, 4⟩ ⟨2039, 5, 4⟩ ⟨2026, 12, 9⟩ = false := by decide

/-! ## 29-G, 29-I, 29-J — periodic reports -/

/-- Source: DL 486/1999 [anexo] art. 29-G n.º 1 (vigor 2022-01-01). Issuers concerned, through 13.º-B n.º 1: Portugal is the home
Member State, or the securities are admitted to regulated markets only in Portugal. -/
def periodicInformationIssuer (portugalIsHome onlyAdmittedInPortugal : Bool) : Bool :=
  portugalIsHome || onlyAdmittedInPortugal

/-- Last day to disclose the annual report, even if the general meeting has not approved the
accounts.

Source: DL 486/1999 [anexo] art. 29-G n.º 1 (vigor 2022-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def annualReportDeadline (C : Cal) (yearEnd : Date) : Nat := fimMeses C yearEnd 4

/-- For 2027 the four months end on Sunday 30 April 2028 and 1 May is a holiday: the last day is
the 2nd. -/
example : annualReportDeadline pt ⟨2027, 12, 31⟩ = toDays ⟨2028, 5, 2⟩ := by decide +kernel

/-- Documents disclosed with the annual report. -/
structure AnnualDocuments where
  /-- a) management report, accounts, legal certification and other required documents. -/
  accountsAndManagementReport : Bool
  /-- b) auditor's report, disclosed in full. -/
  auditorReportInFull : Bool
  /-- n.º 2 a) the auditor's opinion on the forecasts. -/
  auditorOpinionOnForecasts : Bool
  /-- n.º 2 b) the elements of the legal certification of accounts. -/
  auditorCertificationElements : Bool
  /-- c) statement of each responsible person, with name and function. -/
  responsibilityStatements : Bool
  /-- d) non-financial statement. -/
  nonFinancialStatement : Bool

/-- Source: DL 486/1999 [anexo] art. 29-G n.º 1 and 2 (vigor 2022-01-01). Content of the annual disclosure. The non-financial
statement is needed only if applicable, and the certification elements in the auditor's report only if no other
law requires the legal certification. -/
def annualReportComplete (nonFinancialApplicable certificationRequiredElsewhere : Bool) (d : AnnualDocuments) : Bool :=
  d.accountsAndManagementReport && d.auditorReportInFull && d.auditorOpinionOnForecasts &&
  (certificationRequiredElsewhere || d.auditorCertificationElements) && d.responsibilityStatements &&
  (!nonFinancialApplicable || d.nonFinancialStatement)

/-- Form of accounts and the law they follow. -/
inductive AccountsForm | individualUnderNationalLaw | consolidatedUnderEULaw
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-G n.º 3 and 4 (vigor 2022-01-01). Issuers bound to consolidate disclose individual and
consolidated accounts; the others only individual accounts. -/
def annualAccountsForms (mustConsolidate : Bool) : List AccountsForm :=
  if mustConsolidate then [.individualUnderNationalLaw, .consolidatedUnderEULaw] else [.individualUnderNationalLaw]

/-- Source: DL 486/1999 [anexo] art. 29-G n.º 6 (vigor 2022-01-01). The documents go to the CMVM as soon as they are made available
to the shareholders, here read as no later than that day. -/
def annualReportSentOk (availableToShareholders sentToCMVM : Date) : Bool :=
  decide (sentToCMVM ≤ availableToShareholders)

/-- Source: DL 486/1999 [anexo] art. 29-G n.º 1, art. 29-I n.º 1 and art. 29-J n.º 1 (vigor 2022-01-01). The three reports stay
available to the public for at least 10 years, counted here from disclosure: first day they may be removed is the next. -/
def availableUntil (disclosed : Date) : Date := addYears disclosed 10

/-- Source: DL 486/1999 [anexo] art. 29-I n.º 1 and 2 (vigor 2022-01-01). Must the issuer publish a yearly report on payments to
public administrations (at consolidated level)? Only if active in extraction or in logging of primary forests. -/
def paymentsReportDue (extractiveIndustry primaryForestLogging : Bool) : Bool :=
  extractiveIndustry || primaryForestLogging

/-- Last day to disclose the payments report ("decorridos seis meses a contar do termo de cada
exercício", read as a deadline like the "no máximo" of 29-J, since the duty is yearly).

Source: DL 486/1999 [anexo] art. 29-I n.º 1 (vigor 2022-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def paymentsReportDeadline (C : Cal) (yearEnd : Date) : Nat := fimMeses C yearEnd 6

/-- Source: DL 486/1999 [anexo] art. 29-I n.º 1 (vigor 2022-01-01). -/
def paymentsReportTimely (C : Cal) (yearEnd disclosed : Date) : Bool :=
  decide (disclosed.toDays ≤ paymentsReportDeadline C yearEnd)

/-- For 2023 the six months end on Sunday 30 June 2024: Monday 1 July is in time, the 2nd is not. -/
example :
    paymentsReportTimely pt ⟨2023, 12, 31⟩ ⟨2024, 7, 1⟩ = true ∧
    paymentsReportTimely pt ⟨2023, 12, 31⟩ ⟨2024, 7, 2⟩ = false := by decide +kernel

/-- Last day for the half-yearly information of issuers of shares and debt (and as soon as possible
before that).

Source: DL 486/1999 [anexo] art. 29-J n.º 1 (vigor 2022-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def halfYearDeadline (C : Cal) (firstHalfEnd : Date) : Nat := fimMeses C firstHalfEnd 3

/-- Parts of the half-yearly information. -/
inductive HalfYearPart
  | condensedStatements | interimManagementReport | responsibilityStatements
  | internationalStandards | condensedBalanceAndIncome | explanatoryNotes
  | relatedPartyTransactions | relatedPartyChanges
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-J n.º 1, 3, 4 and 5 (vigor 2022-01-01). Minimum parts. Issuers that consolidate follow the
international standards for interim reports; the others give at least a condensed balance sheet and income
statement with notes. Share issuers add the main related-party transactions, and if they consolidate also
the changes to what the last annual report said. -/
def halfYearParts (mustConsolidate sharesIssuer : Bool) : List HalfYearPart :=
  [.condensedStatements, .interimManagementReport, .responsibilityStatements] ++
  (if mustConsolidate then [.internationalStandards] else [.condensedBalanceAndIncome, .explanatoryNotes]) ++
  (if sharesIssuer then [.relatedPartyTransactions] else []) ++
  (if sharesIssuer && mustConsolidate then [.relatedPartyChanges] else [])

/-- Source: DL 486/1999 [anexo] art. 29-J n.º 3 b) and n.º 4 (vigor 2022-01-01). Must the individual accounts be disclosed for the
half-year? For issuers that consolidate only if they contain significant information. -/
def halfYearIndividualAccounts (mustConsolidate individualSignificant : Bool) : Bool :=
  !mustConsolidate || individualSignificant

/-- Source: DL 486/1999 [anexo] art. 29-J n.º 5 c) (vigor 2022-01-01). The end of the «período
homólogo do exercício precedente»: the last day of a month gives the last day of that month, also
in February. -/
def samePeriodEnd (halfEnd : Date) : Date :=
  let last := daysInMonth (halfEnd.y - 1) halfEnd.m
  let isMonthEnd := halfEnd.d = daysInMonth halfEnd.y halfEnd.m
  ⟨halfEnd.y - 1, halfEnd.m, if isMonthEnd then last else min halfEnd.d last⟩

/-- Source: DL 486/1999 [anexo] art. 29-J n.º 5 b) and c) (vigor 2022-01-01). Comparative figures without consolidation: the balance
sheet against the end of the preceding year, the income statement against the same period of that year (given by
its two limits). -/
def comparativeDates (precedingYearEnd halfStart halfEnd : Date) : Date × (Date × Date) :=
  (precedingYearEnd, (⟨halfStart.y - 1, halfStart.m, min halfStart.d (daysInMonth (halfStart.y - 1) halfStart.m)⟩,
    samePeriodEnd halfEnd))

/-- A half-year that ends in February compares with the whole of the earlier February. -/
example :
    samePeriodEnd ⟨2025, 2, 28⟩ = ⟨2024, 2, 29⟩ ∧ samePeriodEnd ⟨2024, 2, 29⟩ = ⟨2023, 2, 28⟩ ∧
    samePeriodEnd ⟨2026, 6, 30⟩ = ⟨2025, 6, 30⟩ := by decide

/-! ## 29-K — other information -/

/-- Duties of disclosure of the section, as 29-K, 29-L and 29-M refer to them. -/
inductive Duty
  | g_annualReport | h_governanceReport | i_paymentsReport | j_halfYear
  | k1a_meetings | k1b_rights | k1c_bondholders | k1d_shareIssue | k1e_admissionElements
  | k1f_ownShares | k1g_accountsResolution
  | k2_votesAndCapital
  | q_insideInformation
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-K n.º 1 (vigor 2022-01-01). Facts that the entities of 13.º-B n.º 1 must tell the public
at once: alíneas a) to g). -/
def immediateDisclosure : Duty → Bool
  | .k1a_meetings | .k1b_rights | .k1c_bondholders | .k1d_shareIssue | .k1e_admissionElements
  | .k1f_ownShares | .k1g_accountsResolution => true
  | _ => false

/-- Source: DL 486/1999 [anexo] art. 29-K n.º 1 f) (vigor 2022-01-01). Is a change of own shares from `old` to `new` votes out of
`total` disclosed? Yes if the percentage goes above, or falls below, 5 % or 10 % of the voting rights. -/
def ownSharesDisclosed (old new total : Nat) : Bool :=
  [5, 10].any fun p =>
    (decide (old * 100 ≤ total * p) && decide (total * p < new * 100)) ||
    (decide (total * p ≤ old * 100) && decide (new * 100 < total * p))

/-- Source: DL 486/1999 [anexo] art. 29-K n.º 2 (vigor 2022-01-01). Day on which a share issuer discloses the total votes and the
capital: the end of the calendar month in which the number of votes changed, read as the moment to
which the number refers and not moved off a Sunday or holiday (see the header). -/
def votesDisclosureDay (changed : Date) : Date := ⟨changed.y, changed.m, daysInMonth changed.y changed.m⟩

/-- Reaching exactly 5 % from below is not disclosed; the first vote above is. -/
theorem own_shares_at_the_limit :
    ownSharesDisclosed 400 500 10000 = false ∧ ownSharesDisclosed 500 501 10000 = true ∧
    ownSharesDisclosed 501 500 10000 = false ∧ ownSharesDisclosed 500 499 10000 = true := by decide

/-! ## 29-L — waiver -/

/-- Source: DL 486/1999 [anexo] art. 29-L n.º 1 (vigor 2022-01-01). Duties whose disclosure the CMVM may waive: not those of 29.º-G to
29.º-J and 29.º-Q, nor alíneas a) to d) and f) of n.º 1 and n.º 2 of 29.º-K. -/
def waivable : Duty → Bool
  | .g_annualReport | .h_governanceReport | .i_paymentsReport | .j_halfYear | .q_insideInformation => false
  | .k1a_meetings | .k1b_rights | .k1c_bondholders | .k1d_shareIssue | .k1f_ownShares => false
  | .k2_votesAndCapital => false
  | .k1e_admissionElements | .k1g_accountsResolution => true

/-- Source: DL 486/1999 [anexo] art. 29-L n.º 1 (vigor 2022-01-01). May the CMVM grant the waiver? Disclosure must be against the
public interest and able to cause serious harm to the issuer, and silence must not mislead the public on
facts essential for valuing the securities. -/
def mayWaive (d : Duty) (againstPublicInterest seriousHarm misleadsPublic : Bool) : Bool :=
  waivable d && againstPublicInterest && seriousHarm && !misleadsPublic

/-- Source: DL 486/1999 [anexo] art. 29-L n.º 2 (vigor 2022-01-01). Last day (day number) for the CMVM to answer, with the 15 days
counted as two weeks. -/
def waiverDeadlineCivil (C : Cal) (received : Date) : Nat := Law.Prazos.ccEnd C received.toDays 15

/-- Source: DL 486/1999 [anexo] art. 29-L n.º 2 (vigor 2022-01-01). The same deadline with the 15 days counted as working days. -/
def waiverDeadlineCPA (C : Cal) (received : Date) : Nat := Law.Prazos.cpaEnd C false received.toDays 15

/-- Source: DL 486/1999 [anexo] art. 29-L n.º 2 (vigor 2022-01-01). The waiver counts as granted when no decision was communicated up
to the deadline. Days are day numbers. -/
def waiverDeemedGranted (deadline : Nat) (decisionCommunicated : Option Nat) (today : Nat) : Bool :=
  decide (deadline < today) &&
    match decisionCommunicated with
    | some d => decide (deadline < d)
    | none => true

/-- Of the duties of the section, only two can be waived: changes to the elements required for admission, and the
resolution of the general meeting on the accounts. -/
theorem only_two_duties_waivable (d : Duty) :
    waivable d = true ↔ d = .k1e_admissionElements ∨ d = .k1g_accountsResolution := by
  cases d <;> simp [waivable]

/-- The civil count never ends later than the administrative count, for every calendar and date of receipt. -/
theorem civil_waiver_not_later (C : Cal) (received : Date) :
    waiverDeadlineCivil C received ≤ waiverDeadlineCPA C received := by
  have h1 := Law.Prazos.addC_ge C.biz received.toDays 15
  have h2 : received.toDays + Law.Prazos.ccEff 15 ≤ Law.Prazos.addC C.biz received.toDays 15 := by
    have : Law.Prazos.ccEff 15 = 14 := rfl
    omega
  have hsub : ∀ z, C.opn z = true → Law.Prazos.ccOpen C z = true := by
    intro z hz
    have hb := Law.Prazos.opn_sub_biz C z hz
    simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hb
    have hw : Law.Prazos.isSun z = false := by
      simp only [Law.Prazos.isSun, beq_eq_false_iff_ne]; omega
    simp [Law.Prazos.ccOpen, hw, hb.2]
  have h3 : Law.Prazos.roll (Law.Prazos.ccOpen C) (received.toDays + Law.Prazos.ccEff 15)
      ≤ Law.Prazos.roll C.opn (received.toDays + Law.Prazos.ccEff 15) :=
    Law.Prazos.roll_sub C.opn (Law.Prazos.ccOpen C) hsub _
  have h4 : Law.Prazos.roll C.opn (received.toDays + Law.Prazos.ccEff 15)
      ≤ Law.Prazos.roll C.opn (Law.Prazos.addC C.biz received.toDays 15) :=
    Law.Prazos.roll_mono C.opn h2
  unfold waiverDeadlineCivil waiverDeadlineCPA Law.Prazos.ccEnd Law.Prazos.cpaEnd
  simp only [Bool.false_eq_true, if_false]
  exact Nat.le_trans h3 h4

/-! ## 29-M — exempt issuers -/

/-- Kinds of issuer relevant to 29-M. -/
inductive IssuerKind
  /-- The Portuguese State and its regional and local authorities. -/
  | portugueseState
  /-- The other bodies of n.º 1 a): other States and their authorities, international public bodies with a Member
  State, the ECB, the EFSF and similar euro-area stability mechanisms, national central banks of Member States. -/
  | otherPublicBody
  | ordinary
  deriving DecidableEq, Repr

/-- A security issued by the issuer. -/
inductive Security
  /-- Debt: unit nominal value, issue date, admission to a regulated market, maturity. -/
  | debt (unitNominal : Cents) (issued : Date) (admitted : Option Date) (maturity : Date)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-M n.º 1 b) (vigor 2026-09-01). Debt on a regulated market of at least 100 000 euros a unit. -/
def largeDebt : Security → Bool
  | .debt n _ (some _) _ => decide (10000000 ≤ n)
  | _ => false

/-- Source: DL 486/1999 [anexo] art. 29-M n.º 1 c) (vigor 2026-09-01). Debt of at least 50 000 euros a unit, admitted to a regulated
market before 31 December 2010, during its remaining life. -/
def oldDebt (today : Date) : Security → Bool
  | .debt n _ (some a) m => decide (5000000 ≤ n) && decide (a < oldDebtCutoff) && decide (today ≤ m)
  | _ => false

/-- Source: DL 486/1999 [anexo] art. 29-M n.º 1 (vigor 2026-09-01). Is the issuer exempt from 29.º-G, 29.º-H and 29.º-J? Public bodies are
(a), and so are issuers that issue only debt of kind b) or only debt of kind c). Debt for less than
one year (n.º 3) counts for "apenas" (see the header). -/
def exemptFromPeriodicReports (k : IssuerKind) (issues : List Security) (today : Date) : Bool :=
  decide (k ≠ .ordinary) ||
    (!issues.isEmpty && (issues.all largeDebt || issues.all (oldDebt today)))

/-- Source: DL 486/1999 [anexo] art. 29-M n.º 3 (vigor 2026-09-01). Does the section apply in respect of this security? Not to debt
issued for less than one year, unless special legislation says otherwise. -/
def sectionCovers (specialLegislation : Bool) : Security → Bool
  | .debt _ issued _ maturity => specialLegislation || !decide (maturity < addYears issued 1)
  | .other => true

/-- Source: DL 486/1999 [anexo] art. 29-M n.º 1, 2 and 3 (vigor 2026-09-01). Does a duty of the section apply to the issuer? The Portuguese
State and its regional and local authorities are also free from 29.º-K n.º 1 b) and d) and n.º 2. -/
def dutyApplies (k : IssuerKind) (issues : List Security) (specialLegislation : Bool) (today : Date) (d : Duty) : Bool :=
  issues.any (sectionCovers specialLegislation) &&
    match d with
    | .g_annualReport | .h_governanceReport | .j_halfYear => !exemptFromPeriodicReports k issues today
    | .k1b_rights | .k1d_shareIssue | .k2_votesAndCapital => decide (k ≠ .portugueseState)
    | _ => true

/-- An issuer with one new security of 100 000 euros and one old security of 50 000 euros is not exempt, although an
issuer of either one alone is. -/
theorem mixed_debt_issuer_not_exempt :
    let new := Security.debt 10000000 ⟨2020, 5, 4⟩ (some ⟨2020, 5, 4⟩) ⟨2040, 5, 4⟩
    let old := Security.debt 5000000 ⟨2009, 5, 4⟩ (some ⟨2009, 5, 4⟩) ⟨2039, 5, 4⟩
    exemptFromPeriodicReports .ordinary [new] ⟨2026, 12, 9⟩ = true ∧
    exemptFromPeriodicReports .ordinary [old] ⟨2026, 12, 9⟩ = true ∧
    exemptFromPeriodicReports .ordinary [new, old] ⟨2026, 12, 9⟩ = false := by decide

/-- One security that is not debt is enough to lose the exemption, for every ordinary issuer. -/
theorem shares_lose_exemption (issues : List Security) (today : Date) (h : Security.other ∈ issues) :
    exemptFromPeriodicReports .ordinary issues today = false := by
  have h1 : issues.all largeDebt = false := List.all_eq_false.mpr ⟨_, h, by simp [largeDebt]⟩
  have h2 : issues.all (oldDebt today) = false := List.all_eq_false.mpr ⟨_, h, by simp [oldDebt]⟩
  simp [exemptFromPeriodicReports, h1, h2]

/-! ## 29-N — equivalence for issuers from outside the Union -/

/-- What the law of the issuer's country requires, item by item. -/
structure ForeignLaw where
  /-- a) the annual management report has the analysis, risks, later events and outlook listed there. -/
  managementReportContent : Bool
  /-- b) persons responsible for the financial information and its conformity. -/
  responsiblePersons : Bool
  requiresIndividualAccounts : Bool
  requiresConsolidatedAccounts : Bool
  /-- c) consolidated accounts show minimum capital, own-capital requirements and liquidity needs. -/
  consolidatedShowsCapitalAndLiquidity : Bool
  /-- c) for share issuers, also the computation of dividends and the ability to pay them. -/
  consolidatedShowsDividends : Bool
  /-- d) individual accounts under the international standards recognised in the EU or equivalent national ones. -/
  individualUnderEquivalentStandards : Bool
  /-- e) condensed statements with an interim report: analysis of the period and outlook for the next six months. -/
  interimReportContent : Bool
  /-- e) for share issuers, main related-party transactions, unless they are disclosed continuously. -/
  interimRelatedParties : Bool
  /-- f) place, calendar and agenda of the general meeting. -/
  meetingInformation : Bool
  /-- g) highest share of own shares the issuer may hold, in milli-percent. -/
  ownSharesCap : Rate
  /-- g) the public is told whenever 5 % (or 10 %) is reached or exceeded. -/
  noticeAt5 : Bool
  noticeAt10 : Bool
  /-- h) days allowed to disclose votes and capital after a change. -/
  votesNoticeDays : Option Nat

/-- Duties from which 29-N n.º 1 may release the issuer. -/
inductive EquivalentDuty
  | a_managementReport | b_responsibilityStatements | c_individualAccountsOfGroup | d_individualAccounts
  | e_interimReport | f_meetings | g_ownShares | h_votesAndCapital
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 29-N n.º 1 (vigor 2022-01-01). Is an issuer with its registered office outside the Union released from
the duty? a) management report; b) responsibility statements (annual and half-yearly); c) accounts in
individual form beside the consolidated ones; d) accounts of issuers that do not consolidate; e) interim
management report; f) meetings; g) own shares; h) votes and capital. The duty to send information to the CMVM stays. -/
def releasedByEquivalence (seatOutsideEU sharesIssuer : Bool) (f : ForeignLaw) (d : EquivalentDuty) : Bool :=
  seatOutsideEU &&
    match d with
    | .a_managementReport => f.managementReportContent
    | .b_responsibilityStatements => f.responsiblePersons
    | .c_individualAccountsOfGroup => !f.requiresIndividualAccounts && f.consolidatedShowsCapitalAndLiquidity &&
        (!sharesIssuer || f.consolidatedShowsDividends)
    | .d_individualAccounts => !f.requiresConsolidatedAccounts && f.individualUnderEquivalentStandards
    | .e_interimReport => f.interimReportContent && (!sharesIssuer || f.interimRelatedParties)
    | .f_meetings => f.meetingInformation
    | .g_ownShares => f.noticeAt5 &&
        (decide (f.ownSharesCap ≤ 5000) || (decide (f.ownSharesCap ≤ 10000) && f.noticeAt10))
    | .h_votesAndCapital =>
        match f.votesNoticeDays with
        | some n => decide (n ≤ 30)
        | none => false

/-- Source: DL 486/1999 [anexo] art. 29-N n.º 4 (vigor 2022-01-01). For d), the individual accounts are audited and, if not drawn up under
the standards named there, presented as restated financial information. -/
def individualAccountsPresentationOk (audited underNamedStandards restated : Bool) : Bool :=
  audited && (underNamedStandards || restated)

/-- The notice that g) asks of the foreign law: only when a threshold (in %) is "alcançado ou superado". -/
def foreignOwnSharesNotice (thresholds : List Nat) (old new total : Nat) : Bool :=
  thresholds.any fun p => decide (old * 100 < total * p) && decide (total * p ≤ new * 100)

/-- A foreign law with exactly the notice of g) never reports a decrease of own shares, while 29-K n.º 1 f) does when the
holding falls below a limit. -/
theorem equivalence_silent_on_decreases (thresholds : List Nat) (old new total : Nat) (h : new ≤ old) :
    foreignOwnSharesNotice thresholds old new total = false ∧ ownSharesDisclosed 600 400 10000 = true := by
  refine ⟨?_, by decide⟩
  simp only [foreignOwnSharesNotice, List.any_eq_false, Bool.and_eq_true, decide_eq_true_eq]
  intro p _ hp
  omega

/-- The 30 days of h) never end before the end-of-month date of 29-K n.º 2: at most 30 days separate a change from the
end of its month. -/
theorem month_end_within_thirty_days (changed : Date) (h : 1 ≤ changed.d) :
    (votesDisclosureDay changed).d ≤ changed.d + 30 := by
  have := Law.Civil.GeralObrigacoes.dim_le changed.y changed.m
  simp only [votesDisclosureDay]; omega

/-! ## 29-R — managers' transactions -/

/-- Source: DL 486/1999 [anexo] art. 29-R n.º 4 (vigor 2022-01-01). Issuers and managers keep a copy of the notification to managers and
closely associated persons for five years, counted here from the notification. -/
def mustKeepNotification (notified today : Date) : Bool :=
  decide (notified ≤ today) && decide (today ≤ addYears notified 5)

/-- Source: DL 486/1999 [anexo] art. 29-R n.º 5 (vigor 2022-01-01). Managers may not trade in the period before an interim or annual
financial report that the issuer must disclose. The length of the period is set by EU law (`closedDays`), as
are the exceptions (`euException`). Days are day numbers. -/
def managerTradingBanned (closedDays tradeDay reportDay : Nat) (reportMandatory euException : Bool) : Bool :=
  reportMandatory && !euException && decide (reportDay ≤ tradeDay + closedDays) && decide (tradeDay < reportDay)

/-! ## 29-T, 29-V — related parties -/

/-- Source: DL 486/1999 [anexo] art. 29-T n.º 1 and 3 (vigor 2022-01-01). Assets against which the 2,5 % is measured: the consolidated assets,
or the individual assets if the company has no consolidated accounts. For a transaction of a subsidiary (n.º 3) only
consolidated assets are named. -/
def referenceAssets (consolidated : Option Cents) (individual : Cents) (bySubsidiary : Bool) : Option Cents :=
  match consolidated with
  | some c => some c
  | none => if bySubsidiary then none else some individual

/-- Is the value at least 2,5 % of the assets? -/
def reachesThreshold (assets value : Cents) : Bool := decide (assets * 25 ≤ value * 1000)

/-- A transaction with a related party of the listed company. -/
structure RelatedTransaction where
  party : Nat
  date : Date
  /-- Label of the financial year. -/
  financialYear : Nat
  value : Cents
  /-- Ordinary activity and market conditions (29-S n.º 1). -/
  ordinaryAndAtMarket : Bool
  /-- Covered by an exemption of 29-U. -/
  exempt : Bool
  /-- Already subject to the duties of 29-S and 29-T. -/
  alreadySubject : Bool

/-- Source: DL 486/1999 [anexo] art. 29-T n.º 1 and 3 (vigor 2022-01-01). Must the transaction, taken alone, be disclosed? Yes if it
reaches 2,5 % of the reference assets, fails the requirements of 29.º-S n.º 1 and is not exempt. -/
def singleDisclosureDue (assets : Option Cents) (t : RelatedTransaction) : Bool :=
  !t.ordinaryAndAtMarket && !t.exempt &&
    match assets with
    | some a => reachesThreshold a t.value
    | none => false

/-- Source: DL 486/1999 [anexo] art. 29-T n.º 1 (vigor 2022-01-01). The disclosure comes at the latest when the transaction is made. -/
def relatedDisclosureTimely (madeOn disclosedOn : Date) : Bool := decide (disclosedOn ≤ madeOn)

/-- Content of the disclosure, 29-T n.º 2. -/
structure RelatedDisclosure where
  party : Bool
  relationship : Bool
  dateAndValue : Bool
  fairnessReasons : Bool
  supervisoryOpinion : Bool

/-- Source: DL 486/1999 [anexo] art. 29-T n.º 2 (vigor 2022-01-01). Minimum content; the opinion of the supervisory body is needed only when
it was negative. -/
def relatedDisclosureComplete (opinionNegative : Bool) (d : RelatedDisclosure) : Bool :=
  d.party && d.relationship && d.dateAndValue && d.fairnessReasons && (!opinionNegative || d.supervisoryOpinion)

/-- Transactions that can be added up for a party. -/
def countable (party : Nat) (t : RelatedTransaction) : Bool :=
  t.party == party && !t.ordinaryAndAtMarket && !t.exempt && !t.alreadySubject

/-- Is the transaction in the 12 months that start on `start`? -/
def inWindow (start : Date) (t : RelatedTransaction) : Bool :=
  decide (start ≤ t.date) && decide (t.date < addMonths start 12)

/-- Source: DL 486/1999 [anexo] art. 29-V (vigor 2022-01-01). Total of the transactions with the same related party in the 12 months from
`start`, leaving out those already subject to the duties. -/
def windowTotal (party : Nat) (start : Date) (ts : List RelatedTransaction) : Cents :=
  ((ts.filter (fun t => countable party t && inWindow start t)).map (·.value)).sum

/-- Source: DL 486/1999 [anexo] art. 29-V (vigor 2022-01-01). The same total over one financial year. -/
def yearTotal (party year : Nat) (ts : List RelatedTransaction) : Cents :=
  ((ts.filter (fun t => countable party t && t.financialYear == year)).map (·.value)).sum

/-- Source: DL 486/1999 [anexo] art. 29-V (vigor 2022-01-01). Do the added transactions with a party reach the 2,5 % of 29.º-T? Any 12-month
period (it is enough to try those that start on a transaction) or any financial year will do. -/
def aggregateDisclosureDue (assets : Cents) (party : Nat) (ts : List RelatedTransaction) : Bool :=
  ts.any fun t => countable party t &&
    (reachesThreshold assets (windowTotal party t.date ts) ||
     reachesThreshold assets (yearTotal party t.financialYear ts))

/-- Splitting does not help: if all the parts fall in the 12 months that start with one of them and their sum reaches
2,5 %, the duty arises, whatever the number and size of the parts. -/
theorem split_does_not_escape (assets : Cents) (party : Nat) (ts : List RelatedTransaction) (first : RelatedTransaction)
    (hf : first ∈ ts) (hc : ∀ t ∈ ts, countable party t = true) (hw : ∀ t ∈ ts, inWindow first.date t = true)
    (hv : assets * 25 ≤ (ts.map (·.value)).sum * 1000) : aggregateDisclosureDue assets party ts = true := by
  have e : ts.filter (fun t => countable party t && inWindow first.date t) = ts :=
    List.filter_eq_self.mpr (fun t ht => by simp [hc t ht, hw t ht])
  refine List.any_eq_true.mpr ⟨first, hf, ?_⟩
  simp [hc first hf, windowTotal, e, reachesThreshold, hv]

/-- Two halves of 1,5 % each are added when eleven months apart across a year end, and not when exactly twelve months
apart in different financial years. -/
theorem twelve_months_apart :
    let a : RelatedTransaction := ⟨1, ⟨2025, 6, 10⟩, 2025, 1500, false, false, false⟩
    aggregateDisclosureDue 100000 1 [a, ⟨1, ⟨2026, 5, 10⟩, 2026, 1500, false, false, false⟩] = true ∧
    aggregateDisclosureDue 100000 1 [a, ⟨1, ⟨2026, 6, 10⟩, 2026, 1500, false, false, false⟩] = false := by decide

/-! ## 32 — investor associations -/

/-- An association that claims the rights of the Code. -/
structure InvestorAssociation where
  nonProfit : Bool
  lawfullyConstituted : Bool
  registeredAtCMVM : Bool
  /-- a) main statutory object: protecting investors in financial instruments. -/
  mainObjectInvestorProtection : Bool
  /-- b) members who are natural persons and not professional investors. -/
  nonProfessionalNaturalMembers : Nat
  /-- c) start of effective activity. -/
  activeSince : Date

/-- Source: DL 486/1999 [anexo] art. 32 (vigor 1900-01-01). Associations that enjoy the rights given to investor associations: non-profit,
lawfully constituted, with the requirements checked by registration at the CMVM: object, at least 100
non-professional natural persons as members, and more than one year of effective activity. -/
def investorAssociationQualifies (a : InvestorAssociation) (today : Date) : Bool :=
  a.nonProfit && a.lawfullyConstituted && a.registeredAtCMVM && a.mainObjectInvestorProtection &&
  decide (100 ≤ a.nonProfessionalNaturalMembers) && decide (addYears a.activeSince 1 < today)

/-! ## 44 — record of the issue -/

/-- Contents of the record, 44 n.º 1 a) to g). -/
inductive IssueRecordItem
  | a_issuer | b_characteristics | c_quantity | d_payments | e_changes | f_firstHolder | g_serialNumbers
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Items of the record of the issue. The serial numbers (g) concern only
securities represented by certificates. -/
def issueRecordItems (certificated : Bool) : List IssueRecordItem :=
  [.a_issuer, .b_characteristics, .c_quantity, .d_payments, .e_changes, .f_firstHolder] ++
    (if certificated then [.g_serialNumbers] else [])

/-- Last day to record a change (alínea e) of n.º 1), counted here from the change.

Source: DL 486/1999 [anexo] art. 44 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def changeRecordDeadline (C : Cal) (changed : Date) : Nat := ccEnd C changed.toDays 30

/-- Where the record is reproduced. -/
inductive ReproductionAccount | managerOfCentralisedSystem | registeringIntermediary
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 44 n.º 3 a) and b) (vigor 1900-01-01). The issuer's account where the record is reproduced: at the manager of
the centralised system if the securities are in it; at the intermediary that registers book-entry securities
under 63.º; otherwise none. -/
def reproductionAccount (inCentralisedSystem singleIntermediaryUnder63 : Bool) : Option ReproductionAccount :=
  if inCentralisedSystem then some .managerOfCentralisedSystem
  else if singleIntermediaryUnder63 then some .registeringIntermediary
  else none

/-- Source: DL 486/1999 [anexo] art. 44 n.º 3 (vigor 1900-01-01). Items reproduced, with their changes: alíneas a), b) e c) of
the list of items (read as those of n.º 1, see the header). -/
def reproducedItems (itemsOfParagraph : List IssueRecordItem) : List IssueRecordItem :=
  itemsOfParagraph.filter [IssueRecordItem.a_issuer, .b_characteristics, .c_quantity].contains

/-! ## 48 — conversion -/

/-- Source: DL 486/1999 [anexo] art. 48 n.º 1 and 2 (vigor 1900-01-01). Is the issuer's decision to convert the form of representation valid?
No legal or statutory prohibition, a reasonable period of at most one year (counted here from the decision),
and publication. The issuer bears the costs (n.º 3). -/
def conversionDecisionOk (prohibited periodReasonable published : Bool) (decided periodEnd : Date) : Bool :=
  !prohibited && periodReasonable && published && decide (periodEnd ≤ addYears decided 1)

/-- Who pays. -/
inductive CostBearer | issuer | holder
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 48 n.º 3 (vigor 1900-01-01). The issuer pays for the conversion. -/
def conversionCosts : CostBearer := .issuer

/-! ## 51 — reconstruction -/

/-- Source: DL 486/1999 [anexo] art. 51 n.º 1 and 3 (vigor 2022-01-01). May lost or destroyed book-entry or deposited securities be
reconstructed on this day? There must be backup documents and records, and at least 45 days must have passed since
the plan was published and since it was communicated to each presumed holder. `none`: not yet done. -/
def reconstructionAllowed (backupRecords : Bool) (published : Option Date) (communicated : List (Option Date))
    (today : Date) : Bool :=
  let passed : Option Date → Bool
    | some d => decide (addDays d 45 < today)
    | none => false
  backupRecords && passed published && communicated.all passed

/-- Source: DL 486/1999 [anexo] art. 51 n.º 4 (vigor 2022-01-01). Any interested person may oppose, by asking for judicial reform of the
securities, once the plan has been published and communicated. -/
def mayOppose (interested requestsJudicialReform : Bool) (published lastCommunicated today : Date) : Bool :=
  interested && requestsJudicialReform && decide (published ≤ today) && decide (lastCommunicated ≤ today)

/-- Are the certificates held to be converted into book-entry securities? Yes if all those in
centralised deposit were destroyed and the records are intact, unless the issuer asks for judicial
reform in time. It is the final outcome: before the 90 days are over the issuer may still ask.

Source: DL 486/1999 [anexo] art. 51 n.º 5 (vigor 2022-01-01); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01), as an act in court. -/
def deemedConverted (C : Cal) (allCertificatesDestroyed recordsIntact : Bool)
    (managerCommunication : Date) (reformRequested : Option Date) : Bool :=
  allCertificatesDestroyed && recordsIntact &&
    match reformRequested with
    | some d => !decide (d.toDays ≤ ccEndJuizo C managerCommunication.toDays 90)
    | none => true

/-- Told on 20 April 2026: the 90 days end on 19 July, in the judicial holidays, and move to 1
September. -/
example :
    deemedConverted pt true true ⟨2026, 4, 20⟩ (some ⟨2026, 9, 1⟩) = false ∧
    deemedConverted pt true true ⟨2026, 4, 20⟩ (some ⟨2026, 9, 2⟩) = true := by decide +kernel

/-- A single presumed holder who was not told stops the reconstruction, for any date. -/
theorem missing_communication_blocks (b : Bool) (p : Option Date) (cs : List (Option Date)) (today : Date)
    (h : none ∈ cs) : reconstructionAllowed b p cs today = false := by
  unfold reconstructionAllowed
  have : cs.all (fun o => match o with | some d => decide (addDays d 45 < today) | none => false) = false :=
    List.all_eq_false.mpr ⟨none, h, by simp⟩
  simp only [this, Bool.and_false]

/-! ## 64-A — issuers in liquidation or insolvency -/

/-- Source: DL 486/1999 [anexo] art. 64-A n.º 1 (vigor 2026-09-01). Must the securities be registered with the issuer or an intermediary that
represents it? Yes when an issuer of securities admitted to trading is in liquidation or insolvency. -/
def mustRegisterWithIssuer (securitiesAdmittedToTrading inLiquidation insolvent : Bool) : Bool :=
  securitiesAdmittedToTrading && (inLiquidation || insolvent)

/-- Events that can start the change of registration. -/
inductive CessationEvent
  /-- Resolution or other bank recovery measure. -/
  | bankResolution (foreseeableEndOfActivity : Bool)
  /-- Authorisation withdrawn or registration cancelled. -/
  | authorisationWithdrawn (specialCessationRegime : Bool)
  | insolvencyDeclared
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 64-A n.º 2 (vigor 2026-09-01). Does the event oblige the issuer to change the registration? a) a measure
that foreseeably ends the activity; b) withdrawal or cancellation, if a special regime applies; c) declaration of
insolvency. -/
def triggersChange : CessationEvent → Bool
  | .bankResolution foreseeableEnd => foreseeableEnd
  | .authorisationWithdrawn special => special
  | .insolvencyDeclared => true

/-- Earliest of a list of dates. -/
def earliest : List Date → Option Date
  | [] => none
  | d :: ds => match earliest ds with
    | some e => some (if d ≤ e then d else e)
    | none => some d

/-- Last day to change the registration, from the first of the events of n.º 2. `none` when no such
event happened.

Source: DL 486/1999 [anexo] art. 64-A n.º 4 (vigor 2026-09-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def changeDeadline (C : Cal) (events : List (CessationEvent × Date)) : Option Nat :=
  (earliest ((events.filter (fun e => triggersChange e.1)).map (·.2))).map (fimMeses C · 6)

/-- Source: DL 486/1999 [anexo] art. 64-A n.º 5 (vigor 2026-09-01). Fees due for the acts needed for the change: none, whatever the usual charge. -/
def changeFees (_usualCharge : Cents) : Cents := 0

/-- Source: DL 486/1999 [anexo] art. 64-A n.º 6 (vigor 2026-09-01). Must the periodic statement of 85.º n.º 4 a) still be sent to a holder? Only if
something changed since the last one or the holder asks. -/
def statementStillDue (changedSinceLast requestedByHolder : Bool) : Bool := changedSinceLast || requestedByHolder

/-! ## 77 — refusal of registration -/

/-- A request for registration, seen through the grounds of 77 n.º 1 and n.º 2. -/
structure RegistrationRequest where
  factSubjectToRegistration : Bool
  entityCompetent : Bool
  applicantEntitled : Bool
  manifestNullity : Bool
  documentsManifestlyInadequate : Bool
  /-- f) already registered as provisional because of doubts that were not removed. -/
  provisionalDoubtsNotRemoved : Bool
  /-- n.º 2: the documents are insufficient. -/
  documentsInsufficient : Bool

/-- Source: DL 486/1999 [anexo] art. 77 n.º 1 (vigor 1900-01-01). The six grounds for refusal, a) to f). -/
def registrationRefused (r : RegistrationRequest) : Bool :=
  !r.factSubjectToRegistration || !r.entityCompetent || !r.applicantEntitled || r.manifestNullity ||
  r.documentsManifestlyInadequate || r.provisionalDoubtsNotRemoved

/-- Source: DL 486/1999 [anexo] art. 77 n.º 2 (vigor 1900-01-01). May the registration be made as provisional? Only if it must not be refused and
the documents are insufficient. -/
def provisionalAllowed (r : RegistrationRequest) : Bool := !registrationRefused r && r.documentsInsufficient

/-- Has a provisional registration lapsed? Yes if its cause was not removed within 30 days, counted
here from the registration.

Source: DL 486/1999 [anexo] art. 77 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def provisionalLapsed (C : Cal) (registered today : Date) (causeRemoved : Option Date) : Bool :=
  let last := ccEnd C registered.toDays 30
  decide (last < today.toDays) &&
    match causeRemoved with
    | some d => !decide (d.toDays ≤ last)
    | none => true

/-- Registered on 4 September 2026: the 30 days end on Sunday 4 October, the 5th is a holiday, and
the cause may still be removed on the 6th. -/
example :
    provisionalLapsed pt ⟨2026, 9, 4⟩ ⟨2026, 10, 6⟩ none = false ∧
    provisionalLapsed pt ⟨2026, 9, 4⟩ ⟨2026, 10, 7⟩ none = true ∧
    provisionalLapsed pt ⟨2026, 9, 4⟩ ⟨2026, 10, 7⟩ (some ⟨2026, 10, 6⟩) = false := by
  decide +kernel

/-! ## 79 — rectification and challenge -/

/-- Who may start a rectification. -/
inductive RectificationInitiative | registeringEntity | interestedPerson | other
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 79 n.º 1 (vigor 1900-01-01). The registering entity rectifies of its own motion or at the request of the
interested persons. -/
def mayRectify : RectificationInitiative → Bool
  | .other => false
  | _ => true

/-- Source: DL 486/1999 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Date from which the rectification counts: that of the rectified registration,
but for rights of third parties in good faith only the date of the rectification itself. -/
def rectificationEffectiveFrom (registered rectified : Date) (goodFaithThirdPartyRight : Bool) : Date :=
  if goodFaithThirdPartyRight then rectified else registered

/-- Source: DL 486/1999 [anexo] art. 79 n.º 3 (vigor 1900-01-01). Is a challenge in the ordinary courts in time? Up to 90 days after the challenger
learned of the fact, and while three years have not passed since the date of the registration. `registered` is
`none` for a refusal, which has no such date. -/
def challengeTimely (C : Cal) (knowledge : Date) (registered : Option Date) (filed : Date) : Bool :=
  decide (filed.toDays ≤ Law.Prazos.ccEndJuizo C knowledge.toDays 90) &&
    match registered with
    | some r => decide (filed.toDays ≤ Law.Prazos.ccEndJuizo C (addYears r 3).toDays 0)
    | none => true

/-- The three years end on 1 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
    (challengeTimely pt ⟨2025, 7, 1⟩ (some ⟨2022, 8, 1⟩)) = [true, false] := by decide +kernel

/-- The three years cut the 90 days short for those who learn late: someone who learns of the
registration after the end of the three years can never challenge it. -/
theorem late_knowledge_no_challenge (C : Cal) (k r filed : Date)
    (h1 : Law.Prazos.ccEndJuizo C (addYears r 3).toDays 0 < k.toDays)
    (h2 : k.toDays ≤ filed.toDays) : challengeTimely C k (some r) filed = false := by
  have := Nat.not_le.mpr (Nat.lt_of_lt_of_le h1 h2)
  simp [challengeTimely, this]

/-! ## 89 — operational rules of the centralised system -/

/-- Was the CMVM told in time of new or changed operational rules? The rules, with a short
explanatory analysis, are sent at least 15 working days before the intended date of entry into
force, counted back from it: 15 from the day of sending, which counts, to its eve («com
antecedência mínima de 15 dias úteis face à pretendida data de entrada em vigor»).

Source: DL 486/1999 [anexo] art. 89 n.º 2 (vigor 2022-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def rulesNoticeOk (C : Cal) (withAnalysis : Bool) (sent entryIntoForce : Date) : Bool :=
  withAnalysis && decide (Law.Prazos.addC C.biz (sent.toDays - 1) 15 < entryIntoForce.toDays)

/-- For entry into force on Friday 20 March 2026, Sunday the 1st is too late and Friday 27 February
is in time. -/
example :
    rulesNoticeOk Law.Prazos.pt true ⟨2026, 3, 1⟩ ⟨2026, 3, 20⟩ = false ∧
    rulesNoticeOk Law.Prazos.pt true ⟨2026, 2, 27⟩ ⟨2026, 3, 20⟩ = true := by decide +kernel

/-- Source: DL 486/1999 [anexo] art. 89 n.º 3 (vigor 2022-01-01). The managing entity discloses the rules with their date of entry into force. -/
def rulesDisclosureOk (disclosed statesEntryIntoForce : Bool) : Bool := disclosed && statesEntryIntoForce

end Law.Acts.DL_486_1999.P002
