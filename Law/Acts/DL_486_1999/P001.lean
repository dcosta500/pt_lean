import Law.Common
import Law.Financeiro.CVM
import Law.Prazos.Counting

/-!
# DL 486/1999 — transitional articles and Código dos Valores Mobiliários, arts. 13-A to 25

## Articles formalized
* Approving decree (`[decreto]`): 4, 5, 6, 8, 9, 10 (and 2, which gives the base date of the others).
* Code (`[anexo]`): 13-A, 13-B, 16-A, 19, 21, 21-A, 21-E, 21-I, 21-J, 22-A, 23, 23-A, 23-B, 23-C,
  23-D, 23-E, 24, 25.
Nothing in the batch is triaged.

## Modelling choices and readings
* Calendar dates are `Date` where the statute fixes them. In the general-meeting articles a day is a
  `Nat` index, `pub` being the publication of the notice and `mtg` the day of the meeting. The day of
  the triggering event is not counted, so "21 dias" of notice means `pub + 21 ≤ mtg`. Where a
  weekday matters, the index is that of `Date.toDays`.
* The Code does not say how periods are counted, so the Código Civil applies (art. 296). A period
  for an act that ends on a Sunday or a holiday passes to the first working day (art. 279 e)):
  `ccEnd`, with the calendar `C`. So do the periods of 13-A n.º 7, 19 n.º 1, 22-A n.º 2, 23 n.º 5,
  23-B n.º 2, 23-D n.º 2 and CSC 378 n.º 2. "15 dias" in 23-D n.º 2 are two weeks (art. 279 d)).
  Other reading: 15 days to the letter, one day more, because d) is only for cases of doubt. The 15
  days of 23-E n.º 9 d) are a minimum before the effective date and stay to the letter.
* Notices counted back from the meeting or from another act (21 and 10 days, 23 n.º 4, CSC 378 n.º
  3) do not move, nor do durations (25). The 12 months of 21-E n.º 8 are read as a duration, the
  longest time for which the data may be kept: the text calls the longer one a «prazo de
  conservação». Other reading: a period to erase them, whose end would pass. The 30 days of 23-E
  n.º 5 do not move either: at their end n.º 7 changes the owner of the shares "automaticamente".
  Other reading: they are also a period for the company to buy or sell, and an end on a Sunday or
  a holiday would pass.
* A period in months ends on the same day number, or on the last day of a shorter month.
* Trading days are an arbitrary predicate `T : Nat → Bool`; theorems hold for every calendar unless a
  hypothesis says otherwise.
* Votes, shares and capital are counts compared by cross-multiplication; money is in cents.
* Judgments ("influência dominante", "demora", "sem demora", "relevante") are named `Bool` inputs.
* Member States are numbers, `PT = 0`. In 13-A n.º 1 the 1000 euro limit qualifies only the debt
  securities, not the shares.
* 16-A n.º 1 is stated for a holding made up only of shares in the exempt situation. How exempt and
  other shares are added together is left to the EU law to which n.º 2 refers.

## Findings
* `exit_unreachable_literal` (depends on the reading): 13-A n.º 2 requires the new choice to be
  communicated "nos termos do n.º 7"; the duty to communicate is in n.º 6, and n.º 7 says what
  follows when that is not done "no prazo de três meses". If n.º 7 must itself provide for the
  communication, there is none and the choice of Portugal never ends. If the words mean within the
  time and with the effects of n.º 7, the rule works and there is no defect.
* `proxy_deadline_literal_after_declaration`, `proxy_deadline_literal_before_declaration` (depends
  on the reading): 23 n.º 2 takes the shareholder's deadline to deliver a proxy from 23-B n.º 3,
  which is the deadline for disclosing proposals to the shareholders. The rule can be applied as
  written; the result then falls before or after the deadline to declare participation depending on
  how the meeting was convened. That 23-C n.º 3 was meant is only a hypothesis, and under it there
  is no such variation.
* `company_liability_citation`: 24 n.º 3 sets aside the exclusion of liability "pelo disposto no n.º 4 do
  artigo 72.º" CSC. In the text in force that exclusion is in n.º 5; n.º 4 concerns failure to oppose.

## Readings considered and not claimed
* Decree art. 10 n.º 3 exempts acts of "a conversão a que se refere o n.º 1". N.º 1 does not convert securities,
  but it replaces a legal requirement by the nominative form, which can itself require acts (changes of statutes,
  registrations); the exemption therefore has an object and is modelled as covering n.ºs 1 and 2.

## Other consequences proved (not claimed as errors)
* `default_rule_reaches_seat_issuers`: read literally, 13-A n.º 7 also covers issuers of n.º 1 a),
  which have no choice to make.
* `tradingBook_upward_only_at_exact`: for the 5 % threshold, the trading-book exemption matters on
  the way up only at exactly 5 %.
* `request_after_record_day`: with a 10-day notice, 21-I n.º 5 shortens the period to table
  proposals but not the one to add items to the agenda, which then outlasts the record date. This
  may never matter: such a meeting is convened "exclusivamente" for a capital increase.

## Left out
* Bodies of the articles only cited (CSC 63, 289, 375, 377, 378, 381; CVM 17, 20, 20-A, 29-F to 29-R,
  188, 291, 367), except the rules of CSC 72 n.ºs 4–5, 375 n.º 2, 378 n.ºs 2–3 and 384 n.º 9 b) that are used here.
* The power of the CMVM to issue regulations (23-C n.º 5).
-/

namespace Law.Acts.DL_486_1999.P001

open Law
open Law.Prazos (Cal ccOpen ccEnd roll wd)
open Law.Financeiro.CVM (Frac ladder16 Reaches)

/-! ## 0. Periods in months -/

/-- `t` plus `k` months: same day number, or the last day of the month if there is none. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## 1. Approving decree: entry into force and transition -/

/-- Publication date of the decree and the annexed Code (Diário da República n.º 265/1999). -/
def published : Date := ⟨1999, 11, 13⟩

/-- Source: DL 486/1999 [decreto] art. 2 (vigor 1900-01-01). General date of entry into force of the Code. -/
def codeInForce : Date := ⟨2000, 3, 1⟩

/-- Source: DL 486/1999 [decreto] art. 4 (vigor 1900-01-01). Last day to register the operational regulations with the CMVM. -/
def centralRegulationDeadline : Date := addMonths codeInForce 6

/-- Source: DL 486/1999 [decreto] art. 4 (vigor 1900-01-01). The rules on centralised systems reach the former
Central de Valores Mobiliários progressively ("à medida da"): a rule applies on `t` only once the operational
regulation on its matter is in force (`none` = not yet). -/
def centralRuleApplies (regulationInForce : Option Date) (t : Date) : Bool :=
  match regulationInForce with
  | none => false
  | some r => decide (r ≤ t)

/-- Groups of Code provisions distinguished by the transitional rule on public offers. -/
inductive OfferProvision
  /-- Artigos 187 a 193 (mandatory bids). -/
  | mandatoryBid
  /-- Alíneas g), h) e i) do n.º 2 do artigo 393. -/
  | sanctions393
  /-- Artigos 13, 16, 17, 20 e 21. -/
  | supporting
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [decreto] art. 5 n.º 1 (vigor 1900-01-01). 45 days after the publication of the Code. -/
def earlyOfferDate : Date := published.addDays 45

/-- Source: DL 486/1999 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Entry into force of each group; the supporting
articles are advanced only "na medida em que para estes preceitos seja relevante". -/
def offerProvisionInForceFrom (p : OfferProvision) (neededForThose : Bool) : Date :=
  match p with
  | .mandatoryBid | .sanctions393 => earlyOfferDate
  | .supporting => if neededForThose then earlyOfferDate else codeInForce

/-- Source: DL 486/1999 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The former Code governs a takeover bid whose
preliminary announcement was published up to 28-12-1999 (mandatory bid) or 1-3-2000 (any other bid). -/
def formerCodeGovernsBid (mandatory : Bool) (announcement : Date) : Bool :=
  decide (announcement ≤ if mandatory then earlyOfferDate else ⟨2000, 3, 1⟩)

/-- Source: DL 486/1999 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The mandatory-bid regime does not apply to
acquisitions made within the privatisation operations of a company whose privatisation is started and unfinished. -/
def mandatoryBidRegimeExcluded (started concluded withinPrivatisationOperations : Bool) : Bool :=
  started && !concluded && withinPrivatisationOperations

/-- The two dates that the decree expresses as periods. -/
theorem transition_dates :
    earlyOfferDate = ⟨1999, 12, 28⟩ ∧ centralRegulationDeadline = ⟨2000, 9, 1⟩ := by decide +kernel

/-- Source: DL 486/1999 [decreto] art. 6 n.º 1 (vigor 1900-01-01). From 1-1-2000 a credit institution authorised both
to receive securities for registration and deposit and to execute exchange orders may be a member of any exchange. -/
def mayJoinAnyExchange (t : Date) (creditInstitution mayReceiveSecurities mayExecuteOrders : Bool) : Bool :=
  decide ((⟨2000, 1, 1⟩ : Date) ≤ t) && creditInstitution && mayReceiveSecurities && mayExecuteOrders

/-- Chapters of title V of the Code. -/
inductive TitleVChapter | I | II | III
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [decreto] art. 6 n.ºs 2 e 3 (vigor 1900-01-01). Chapters I and III are in force from 11-12-1999;
chapter II only after the operational regulations of the settlement systems are approved (`none` = not yet). -/
def titleVInForce (c : TitleVChapter) (regulationsApproved : Option Date) (t : Date) : Bool :=
  match c, regulationsApproved with
  | .II, none => false
  | .II, some a => decide (a < t)
  | _, _ => decide ((⟨1999, 12, 11⟩ : Date) ≤ t)

/-- Source: DL 486/1999 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Last day to register the settlement-system
regulations with the CMVM: six months after the Code enters into force. -/
def settlementRegulationDeadline : Date := addMonths codeInForce 6

/-- Source: DL 486/1999 [decreto] art. 8 n.ºs 1 e 2 (vigor 1900-01-01). Last day for the transitional communications. -/
def legacyHoldingDeadline : Date := addMonths codeInForce 3

/-- Source: DL 486/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Who owes the transitional communication: a holder of
a stake that is qualified under the new Code and was not before. The date and circumstances of the acquisition are
irrelevant, so they are not inputs. -/
def legacyHoldingMustReport (qualifiedUnderCode qualifiedBefore : Bool) : Bool :=
  qualifiedUnderCode && !qualifiedBefore

/-- Source: DL 486/1999 [decreto] art. 8 n.º 2 (vigor 1900-01-01). A shareholders' agreement covered by artigo 19 of the
Code and concluded before the Code entered into force is communicated to the CMVM by the same deadline;
`none` = the transitional rule does not apply. -/
def legacyAgreementDeadline (coveredBy19 : Bool) (concluded : Date) : Option Date :=
  if coveredBy19 && decide (concluded < codeInForce) then some legacyHoldingDeadline else none

/-- Source: DL 486/1999 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Last day to set up the guarantee funds or, if they
already exist, to reorganise them. -/
def guaranteeFundDeadline : Date := addMonths codeInForce 12

/-- Source: DL 486/1999 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Income of a guarantee fund or of the investor
guarantee system that stays subject to IRC: only what its own investments of available funds yield. -/
def guaranteeFundTaxableIncome (fromInvestingAvailableFunds _otherIncome : Cents) : Cents :=
  fromInvestingAvailableFunds

/-- Forms of a security relevant to the conversion of registered bearer titles. -/
inductive Form | nominative | bearerRegistered | bearer
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Forms accepted once a law that demanded "nominativos ou
ao portador registados", or only the latter, is adapted: whenever it accepted registered bearer titles, only
nominative ones remain. Other requirements are unchanged. -/
def acceptedForms (byLaw : List Form) : List Form :=
  if Form.bearerRegistered ∈ byLaw ∧ Form.bearer ∉ byLaw then [.nominative] else byLaw

/-- Why bearer securities are subject to registration. -/
structure RegistrationGround where
  law : Bool
  statutes : Bool
  holderOption : Bool
  deriving DecidableEq, Repr

/-- What happens to the securities. -/
inductive Outcome
  | convertToNominative (deadline : Date)
  | bearerWithoutRegistration
  | notCovered
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [decreto] art. 10 n.ºs 2, 4 e 5 (vigor 1900-01-01). Registered bearer securities: conversion within
two years if registration is imposed by law or by the statutes; if by the statutes and not by law, the issuer may keep
them as bearer securities without registration; if by the holder's option, registration simply ends. -/
def registeredBearerOutcome (g : RegistrationGround) (issuerKeepsBearer : Bool) : Outcome :=
  if g.law then .convertToNominative (addMonths codeInForce 24)
  else if g.statutes then
    if issuerKeepsBearer then .bearerWithoutRegistration
    else .convertToNominative (addMonths codeInForce 24)
  else if g.holderOption then .bearerWithoutRegistration
  else .notCovered

/-- Source: DL 486/1999 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Fees due for an act required by, or resulting from, the
adaptation of the legal or statutory requirement (n.º 1) or the conversion of existing securities (n.º 2): none. -/
def conversionFees (actRequiredByOrResultingFromConversion : Bool) (tariff : Cents) : Cents :=
  if actRequiredByOrResultingFromConversion then 0 else tariff

/-! ## 2. Competent Member State and disclosure (13-A, 13-B) -/

/-- A Member State of the European Union, by number. -/
abbrev MS := Nat
/-- Portugal. -/
def PT : MS := 0

/-- An issuer. `admitted` = Member States where its securities are admitted to a regulated market;
`seat = none` = seat outside the Union. `lowDebtNominal` = nominal value of its debt securities, converted to
euro cents at the issue date. -/
structure Issuer where
  shares : Bool
  lowDebtNominal : Option Cents
  seat : Option MS
  admitted : List MS
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 1 (vigor 2022-01-01). Issuer of shares, or of debt securities with a nominal
value under 1000 euro or the equivalent at the issue date. -/
def Issuer.sharesOrSmallDebt (i : Issuer) : Bool :=
  i.shares || (match i.lowDebtNominal with | some v => decide (v < 100000) | none => false)

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 1 a) (vigor 2022-01-01). Competence by seat, without any choice. -/
def competentBySeat (i : Issuer) : Bool :=
  i.sharesOrSmallDebt && i.seat == some PT && !i.admitted.isEmpty

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 1 b) (vigor 2022-01-01). A non-EU issuer may choose Portugal if its
securities are admitted to a regulated market here. -/
def thirdCountryMayChoosePT (i : Issuer) : Bool :=
  i.sharesOrSmallDebt && i.seat.isNone && i.admitted.contains PT

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 3 (vigor 2022-01-01). Issuers of other securities that may choose Portugal:
seat here and admission in any Member State, or admission here. -/
def otherIssuerMayChoosePT (i : Issuer) : Bool :=
  !i.sharesOrSmallDebt && ((i.seat == some PT && !i.admitted.isEmpty) || i.admitted.contains PT)

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 5 (vigor 2022-01-01). States open to a new choice once the securities leave the
regulated market of the chosen State `old`: any State of current admission and, for the issuers of n.º 4 c),
also the State of the seat. `i` is the issuer after the change. -/
def mayChooseNext (i : Issuer) (old : MS) (issuerOf4c : Bool) (s : MS) : Bool :=
  !i.admitted.contains old && (i.admitted.contains s || (issuerOf4c && i.seat == some s))

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 4 (vigor 2022-01-01). Whether the choice of Portugal under n.º 3, made on
`chosen`, is still valid on `t`: three years, unless a) no admission remains in the Union, b) the issuer
now issues shares or small debt, or c) it left the Portuguese market, is admitted in another Member State and
chose another State under n.º 5. `i` is the issuer on `t`. -/
def otherIssuerChoiceValid (chosen t : Date) (i : Issuer) (choseAnother : Bool) : Bool :=
  decide (t ≤ addMonths chosen 36) &&
  !i.admitted.isEmpty &&
  !i.sharesOrSmallDebt &&
  !(!i.admitted.contains PT && !i.admitted.isEmpty && choseAnother)

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 6 (vigor 2022-01-01). Issuers that must communicate and disclose the competent
State: "os emitentes referidos no n.º 1" (by seat or by choice), or those that chose Portugal under n.ºs 3 and 5. -/
def mustCommunicateState (i : Issuer) (chosePT : Bool) : Bool :=
  competentBySeat i || (chosePT && (thirdCountryMayChoosePT i || otherIssuerMayChoosePT i))

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 6 (vigor 2022-01-01). Authorities to be told of the competent State: the CMVM,
those of every State of admission, and that of the State of the seat. Public disclosure is also due (b). -/
def notifiedAuthorities (i : Issuer) : List MS :=
  PT :: (i.admitted ++ i.seat.toList)

/-- Communications on the competent State. -/
structure Communication where
  toCMVM : Bool
  toOtherAuthorities : Bool
  disclosed : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 13-A n.ºs 6 e 7 (vigor 2022-01-01). Whether a communication to the CMVM was made "nos
termos do" paragraph `n`. Only n.º 6 provides for one; n.º 7 states what follows when it is missing. -/
def communicatedUnder (n : Nat) (c : Communication) : Bool :=
  n == 6 && c.toCMVM

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 2 (vigor 2022-01-01). The non-EU issuer's choice of Portugal stays valid unless
it chose another State under n.º 5 and communicated it under paragraph `n`. The text cites `n = 7`; `n = 6` is the likely intent. -/
def thirdCountryChoiceValid (n : Nat) (choseAnother : Bool) (c : Communication) : Bool :=
  !(choseAnother && communicatedUnder n c)

/-- FINDING (depends on the reading). If the paragraph cited (n.º 7) must itself provide for the
communication, the choice of Portugal never ends, whatever the issuer does; if the communication is
that of n.º 6, it ends exactly when the issuer chose another State and told the CMVM. -/
theorem exit_unreachable_literal (another : Bool) (c : Communication) :
    thirdCountryChoiceValid 7 another c = true ∧
    (thirdCountryChoiceValid 6 another c = false ↔ another = true ∧ c.toCMVM = true) := by
  cases another <;> simp [thirdCountryChoiceValid, communicatedUnder]

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 7 (vigor 2022-01-01). Whether the default rule
operates on `t`: three months after the first admission, the communications or the disclosure of
n.º 6 are still missing.

Source: DL 47344/1966 [anexo] arts. 279 c) and e) and 296 (vigor 1900-01-01). -/
def defaultOperates (C : Cal) (firstAdmission t : Date) (c : Communication) : Bool :=
  decide (roll (ccOpen C) (addMonths firstAdmission 3).toDays < t.toDays) &&
    !(c.toCMVM && c.toOtherAuthorities && c.disclosed)

/-- Admission on 5 July 2026: the three months end on Monday, 5 October, a holiday, and the
communication can still be made on the 6th. -/
example :
    defaultOperates Law.Prazos.pt ⟨2026, 7, 5⟩ ⟨2026, 10, 6⟩ ⟨false, false, false⟩ = false ∧
    defaultOperates Law.Prazos.pt ⟨2026, 7, 5⟩ ⟨2026, 10, 7⟩ ⟨false, false, false⟩ = true := by
  decide +kernel

/-- Source: DL 486/1999 [anexo] art. 13-A n.º 7 a) e b) (vigor 2022-01-01). Competent States by default, until the issuer
chooses and discloses: Portugal alone if the securities are admitted only here; if they are admitted here and
elsewhere, every State of admission; if not admitted here, the paragraph says nothing (`[]`). -/
def defaultStates (i : Issuer) : List MS :=
  if i.admitted.contains PT then
    if i.admitted.all (· == PT) then [PT] else i.admitted
  else []

/-- N.º 6 binds all issuers of n.º 1, and n.º 7 refers to the communication "prevista no número anterior" without
distinction. So for a Portuguese company with shares admitted here and in another State `s`, for which n.º 1 a)
fixes Portugal and allows no choice, a missed communication also makes `s` competent. Reading n.º 7 as limited to
issuers that have a choice (it ends when the issuer "proceda à escolha") avoids this. -/
theorem default_rule_reaches_seat_issuers (s : MS) (hs : s ≠ PT) :
    let i : Issuer := ⟨true, none, some PT, [PT, s]⟩
    competentBySeat i = true ∧ thirdCountryMayChoosePT i = false ∧ otherIssuerMayChoosePT i = false ∧
      s ∈ defaultStates i := by
  simp [competentBySeat, thirdCountryMayChoosePT, otherIssuerMayChoosePT, Issuer.sharesOrSmallDebt,
    defaultStates, PT] at hs ⊢
  simp [hs]

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 1 (vigor 2026-09-01). Issuers that send the listed documents to the CMVM:
those for which Portugal is the competent State, and those admitted only in Portugal although it is not. -/
def mustSendToCMVM (portugalCompetent : Bool) (admitted : List MS) : Bool :=
  portugalCompetent || (!admitted.isEmpty && admitted.all (· == PT))

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 1 (vigor 2026-09-01). Latest moment to send: the moment of disclosure, unless
another deadline is specially provided. -/
def sendBy (specialDeadline : Option Nat) (disclosedAt : Nat) : Nat := specialDeadline.getD disclosedAt

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 2 (vigor 2026-09-01). A person who obtained admission without the issuer's consent
and discloses such information must send it to the CMVM at the same time (`sentAt = none`: not sent). -/
def applicantComplies (issuerConsented : Bool) (disclosedAt : Option Nat) (sentAt : Option Nat) : Bool :=
  issuerConsented || disclosedAt.isNone || sentAt == disclosedAt

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 3 (vigor 2026-09-01). Additional information owed to the CMVM by an issuer
admitted in Portugal and in a non-EU State: what is relevant to value the securities and must be given to that
State's authorities. The deadline is the one in the applicable legislation. -/
def owesAdditionalInfo (admittedPT admittedNonEU relevantToValuation requiredByThatState : Bool) : Bool :=
  admittedPT && admittedNonEU && relevantToValuation && requiredByThatState

/-- How a piece of regulated information was disclosed and transmitted. -/
structure Disclosure where
  rapidAccessAcrossEU : Bool
  withinSpecialDeadlines : Bool
  noSpecificCost : Bool
  nonDiscriminatory : Bool
  /-- Sent to the dissemination system of artigo 367. -/
  sentToSystem367 : Bool
  fullUneditedText : Bool
  /-- A notice that the information is available, naming the websites besides the system of artigo 367. -/
  noticeWithWebsites : Bool
  secureMeans : Bool
  failuresCorrectedAtOnce : Bool
  /-- Identifiable as information required by law, with issuer, subject, date and time. -/
  identifiable : Bool
  /-- The CMVM asked for the sender's name, security checks, time, means and any embargo. -/
  cmvmAskedForTransmissionData : Bool
  transmissionDataGiven : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 13-B n.ºs 4 e 5 (vigor 2026-09-01). Compliant disclosure. Only the information of artigos
29-G and 29-J (`periodic`) may be replaced by a notice saying where it can be obtained. -/
def disclosureComplies (d : Disclosure) (periodic : Bool) : Bool :=
  d.rapidAccessAcrossEU && d.withinSpecialDeadlines && d.noSpecificCost && d.nonDiscriminatory &&
  d.sentToSystem367 &&
  (d.fullUneditedText || (periodic && d.noticeWithWebsites)) &&
  d.secureMeans && d.failuresCorrectedAtOnce && d.identifiable &&
  (!d.cmvmAskedForTransmissionData || d.transmissionDataGiven)

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 6 a) (vigor 2026-09-01). The CMVM may have mandatory information disclosed at the
expense of the person bound only if that person refuses to obey its lawful orders. -/
def cmvmMayDiscloseAtTheirExpense (mandatory refusedOrder : Bool) : Bool := mandatory && refusedOrder

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 6 b) (vigor 2026-09-01). Publication through the system of artigo 367 needs only
that the disclosure be mandatory. -/
def cmvmMayPublishInSystem (mandatory : Bool) : Bool := mandatory

/-- Source: DL 486/1999 [anexo] art. 13-B n.ºs 7 e 8 (vigor 2026-09-01). On day `t` the issuer's website is in order for an item
of mandatory information posted on `posted`: kept for one year, or another specially provided end date, and
accessible separately from non-mandatory (advertising) information. -/
def websiteComplies (posted : Date) (specialEnd : Option Date) (t : Date) (online separate : Bool) : Bool :=
  !decide (posted ≤ t ∧ t ≤ specialEnd.getD (addMonths posted 12)) || (online && separate)

/-- Source: DL 486/1999 [anexo] art. 13-B n.º 9 (vigor 2026-09-01). Who counts as issuer for admitted depositary receipts: the
issuer of the represented securities, admitted or not. `represented = none` = not a receipt. -/
def relevantIssuer {α : Type} (issuer : α) (represented : Option α) : α := represented.getD issuer

/-! ## 3. Exemptions from reporting qualified holdings (16-A) -/

/-- The situations of 16-A n.º 1, with the facts on which each depends. -/
inductive ExemptCase
  /-- a) Member of the European System of Central Banks. -/
  | centralBank (actingAsMonetaryAuthority withinListedOperation shortPeriod votesExercised : Bool)
  /-- b) Shares traded only for clearing and settlement; `days` trading days from the transaction. -/
  | clearing (exclusively : Bool) (days : Nat)
  /-- c) Custodian. -/
  | custody (votesOnlyOnWrittenInstructions : Bool)
  /-- d) Market maker. -/
  | marketMaker (actsAsSuch intervenesInManagement influencesIssuer toldCMVMInTime : Bool)
  /-- e) Trading book holding `votes` out of `total`. -/
  | tradingBook (votes total : Nat) (votesExercisedOrUsedToIntervene : Bool)
  /-- f) Stabilisation under EU law. -/
  | stabilisation (underEULaw votesExercisedOrUsedToIntervene : Bool)
  deriving DecidableEq, Repr

/-- The 5 % threshold. -/
def five : Frac := ⟨5, 100⟩

/-- Source: DL 486/1999 [anexo] art. 16-A n.º 1 (vigor 2022-01-01). Whether crossing threshold `f` with shares in the given
situation is exempt from the communications of artigo 16 n.ºs 1 and 5. Alínea d) covers only the 5 % threshold;
`toldCMVMInTime` is the notice as market maker within four trading days (artigo 16 n.º 1). -/
def exemptFor (e : ExemptCase) (f : Frac) : Bool :=
  match e with
  | .centralBank auth op short voted => auth && op && short && !voted
  | .clearing excl days => excl && decide (days ≤ 3)
  | .custody instr => instr
  | .marketMaker acts intervenes influences told =>
      decide (f = five) && acts && !intervenes && !influences && told
  | .tradingBook v c used => decide (v * 100 ≤ c * 5) && !used
  | .stabilisation eu used => eu && !used

/-- Source: DL 486/1999 [anexo] art. 16-A n.º 1 (vigor 2022-01-01). Reporting duty that remains when a holding made up only of
shares in situation `e` passes from `vo` to `vn` votes out of `c`: some threshold is crossed without exemption. -/
def DutyDespiteExemption (e : ExemptCase) (vo vn c : Nat) : Prop :=
  ∃ f ∈ ladder16, exemptFor e f = false ∧
    ((Reaches vn c f ∧ ¬ Reaches vo c f) ∨ (Reaches vo c f ∧ ¬ Reaches vn c f))

/-- Source: DL 486/1999 [anexo] art. 16-A n.º 5 (vigor 2022-01-01). The exemptions, except f), also apply to the financial
instruments of artigo 20 n.º 1 e) and i). -/
def exemptForInstrument (e : ExemptCase) (f : Frac) : Bool :=
  match e with
  | .stabilisation _ _ => false
  | _ => exemptFor e f

/-- Source: DL 486/1999 [anexo] art. 16-A n.º 4 (vigor 2022-01-01). Votes benefiting from an exemption may not be exercised,
except in the custodian's case. `benefits` = an exemption is being relied on. -/
def mayVote (e : ExemptCase) (benefits : Bool) : Bool :=
  match e with
  | .custody _ => true
  | _ => !benefits

/-- A market maker's duties under n.º 3. -/
structure MarketMakerConduct where
  ceased : Bool
  /-- The CMVM was told as soon as the decision to stop was taken. -/
  cessationReportedAtOnce : Bool
  askedToIdentify : Bool
  identifiedByVerifiableMeans : Bool
  ableToIdentify : Bool
  separateAccount : Bool
  askedForContract : Bool
  contractRequired : Bool
  contractProduced : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 16-A n.º 3 (vigor 2022-01-01). Report cessation at once; identify market-making shares on
request, or keep them in a separate account if they cannot be identified; produce the contract, when one is required. -/
def marketMakerComplies (m : MarketMakerConduct) : Bool :=
  (!m.ceased || m.cessationReportedAtOnce) &&
  (if m.ableToIdentify then !m.askedToIdentify || m.identifiedByVerifiableMeans else m.separateAccount) &&
  (!(m.askedForContract && m.contractRequired) || m.contractProduced)

/-- A trading book may not *exceed* 5 % while the duty arises on *reaching* 5 %. An exempt book reaches the
threshold only when it holds exactly 5 %. -/
theorem tradingBook_upward_only_at_exact (v c : Nat) (used : Bool)
    (he : exemptFor (.tradingBook v c used) five = true) (hr : Reaches v c five) : v * 100 = c * 5 := by
  simp [exemptFor, five, Reaches] at he hr
  omega

/-- The market maker is exempt at 5 % only: going from 0 to 10 % of the votes is reportable even if it meets
every condition. -/
theorem marketMaker_reports_ten_percent :
    DutyDespiteExemption (.marketMaker true false false true) 0 10 100 :=
  ⟨⟨10, 100⟩, by decide, by decide, Or.inl ⟨by decide, by decide⟩⟩

/-! ## 4. Shareholders' agreements, control, third-country equivalence (19, 21, 21-A) -/

/-- Source: DL 486/1999 [anexo] art. 19 n.º 1 (vigor 2022-01-01). Agreements to be communicated: those aimed at acquiring,
keeping or increasing a qualified holding in a listed issuer of artigo 13-B n.º 1, or at securing or defeating a
takeover bid. -/
def agreementReportable (listedIssuer aimsAtQualifiedHolding aimsAtBidOutcome : Bool) : Bool :=
  (listedIssuer && aimsAtQualifiedHolding) || aimsAtBidOutcome

/-- Source: DL 486/1999 [anexo] art. 19 n.º 1 (vigor 2022-01-01). Communication to the CMVM by any
one party, within three days after conclusion. The text says "dias", not "dias de negociação".

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def agreementReportedInTime (C : Cal) (concluded : Nat) (reportedByAParty : Option Nat) : Bool :=
  match reportedByAParty with
  | none => false
  | some d => decide (d ≤ ccEnd C concluded 3)

/-- Agreement of 1 October 2026: the three days end on Sunday, the 4th, and Monday is a holiday, so
the last day is Tuesday, the 6th. -/
example :
    let celebrado := Date.toDays ⟨2026, 10, 1⟩
    agreementReportedInTime Law.Prazos.pt celebrado (some (Date.toDays ⟨2026, 10, 6⟩)) = true ∧
    agreementReportedInTime Law.Prazos.pt celebrado (some (Date.toDays ⟨2026, 10, 7⟩)) = false := by
  decide +kernel

/-- Source: DL 486/1999 [anexo] art. 19 n.º 2 (vigor 2022-01-01). Extent of publication ordered by the CMVM: the parts (by index)
of the agreement that are relevant to control of the company. -/
def partsToPublish (parts : List Nat) (relevantToControl : Nat → Bool) : List Nat :=
  parts.filter relevantToControl

/-- Source: DL 486/1999 [anexo] art. 19 n.º 3 (vigor 2022-01-01). A resolution is voidable if taken on votes cast in performance of
an agreement not communicated, or not published although the CMVM ordered it, unless it is proved that it would
have passed without those votes. -/
def resolutionVoidable (communicated publicationOrdered publishedAsOrdered votesUnderAgreement
    provedSameResultWithout : Bool) : Bool :=
  votesUnderAgreement && (!communicated || (publicationOrdered && !publishedAsOrdered)) &&
    !provedSameResultWithout

/-- Relation between a person and a company. `votes` are the person's own, `agreementVotes` the further ones it can
cast under a shareholders' agreement; `appointable` counts the members it can appoint or remove. -/
structure Control where
  canExerciseDominantInfluence : Bool
  votes : Nat
  agreementVotes : Nat
  totalVotes : Nat
  appointableAdmin : Nat
  totalAdmin : Nat
  appointableSupervisory : Nat
  totalSupervisory : Nat
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 21 n.º 2 (vigor 2022-01-01). Cases in which control exists "em qualquer caso": a majority of the
votes, held or exercisable under an agreement, or the power to appoint or remove a majority of the management or
of the supervisory body. -/
def controlInAnyCase (r : Control) : Bool :=
  decide (r.totalVotes < 2 * r.votes) ||
  decide (r.totalVotes < 2 * (r.votes + r.agreementVotes)) ||
  decide (r.totalAdmin < 2 * r.appointableAdmin) ||
  decide (r.totalSupervisory < 2 * r.appointableSupervisory)

/-- Source: DL 486/1999 [anexo] art. 21 n.ºs 1 e 2 (vigor 2022-01-01). Control: the possibility of exercising a dominant influence,
directly or indirectly, or one of the cases of n.º 2. The location of the seat is irrelevant. -/
def control (r : Control) : Bool := r.canExerciseDominantInfluence || controlInAnyCase r

/-- Source: DL 486/1999 [anexo] art. 21 n.º 4 (vigor 2022-01-01). Group relation: as classified by the Código das Sociedades
Comerciais, wherever the seats are. -/
def groupRelation (groupUnderCSC _seatInPortugal : Bool) : Bool := groupUnderCSC

/-- Source: DL 486/1999 [anexo] art. 21-A n.º 1 a) (vigor 1900-01-01). An issuer with its registered office outside the Union is
released from artigos 16 and 17 if the applicable law has the information on qualified holdings disclosed within at
most seven trading days. -/
def releasedFrom16And17 (seatOutsideEU : Bool) (maxTradingDaysToDisclose : Option Nat) : Bool :=
  seatOutsideEU && (match maxTradingDaysToDisclose with | some n => decide (n ≤ 7) | none => false)

/-- Source: DL 486/1999 [anexo] art. 21-A n.º 1 b) (vigor 1900-01-01). Release from artigos 20 n.º 3 and 20-A n.º 1: the applicable
law must bind the manager both to vote independently of the parent in all circumstances and to disregard the
interests of the parent and its controlled entities when a conflict arises. -/
def releasedFromIndependenceRules (seatOutsideEU mustVoteIndependently mustDisregardParentInterests : Bool) : Bool :=
  seatOutsideEU && mustVoteIndependently && mustDisregardParentInterests

/-- Source: DL 486/1999 [anexo] art. 21-A n.º 2 (vigor 1900-01-01). Conditions on the parent for the release of n.º 1 b): the
information duties of artigo 20-A n.ºs 2 and 5, a declaration for each managed entity that artigo 20-A n.º 1 is met,
and proof of artigo 20-A n.ºs 2 c) and 3 if the CMVM asks. -/
def parentComplies (infoDuties : Bool) (declaredFor : List Bool) (cmvmAsked proved : Bool) : Bool :=
  infoDuties && declaredFor.all id && (!cmvmAsked || proved)

/-- The seven-day ceiling equals the four days to notify plus three to disclose that bind domestic issuers.
Counted from the fact itself, the domestic regime can take nine, because knowledge is presumed only after two. -/
theorem equivalence_vs_domestic_worst_case (t : Nat) :
    releasedFrom16And17 true (some (Law.Financeiro.CVM.notifyLag + Law.Financeiro.CVM.discloseLag)) = true ∧
    ∃ k n d, Law.Financeiro.CVM.Compliant t k n d ∧ releasedFrom16And17 true (some (d - t)) = false := by
  refine ⟨by decide, t + 2, t + 6, t + 9, Law.Financeiro.CVM.disclosure_9_tight t, ?_⟩
  have : t + 9 - t = 9 := by omega
  rw [this]; decide

/-! ## 5. Identification of shareholders (21-E) -/

/-- Who can be asked to identify the shareholders. -/
inductive Addressee
  /-- The entity managing the centralised system. -/
  | centralSystem
  /-- An intermediary providing the services of artigo 291 a), or another one in the chain. -/
  | intermediary
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 21-E n.ºs 1 e 5 (vigor 2022-01-01). A listed company may ask at any time, but must ask the
central system first; an intermediary may be asked directly only if that entity delays. -/
def mayAsk (listedShares : Bool) (a : Addressee) (centralSystemAsked centralSystemDelayed : Bool) : Bool :=
  listedShares && (match a with
    | .centralSystem => true
    | .intermediary => centralSystemAsked && centralSystemDelayed)

/-- Minimum information on a shareholder. -/
structure HolderInfo where
  nameAndContact : Bool
  legalPerson : Bool
  /-- Legal-person number or registration number. -/
  legalOrRegistrationNumber : Bool
  /-- Such a number is not available and the unique identifier is given. -/
  uniqueIdentifierInstead : Bool
  numberOfShares : Bool
  heldSince : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 21-E n.ºs 2 e 3 (vigor 2022-01-01). Minimum content of the answer; the same content is owed about
the investor when the shareholder is an intermediary holding in its own name for that investor. -/
def infoComplete (h : HolderInfo) : Bool :=
  h.nameAndContact && (!h.legalPerson || h.legalOrRegistrationNumber || h.uniqueIdentifierInstead) &&
  h.numberOfShares && h.heldSince

/-- Source: DL 486/1999 [anexo] art. 21-E n.ºs 3 e 4 (vigor 2022-01-01). The right extends to the investor's identity, and to the
identification and contacts (with e-mail) of the intermediaries in the chain, when the shareholder is an
intermediary holding in its own name on behalf of an investor. -/
def mayAskAboutInvestor (holderIsIntermediary ownName onBehalfOfInvestor : Bool) : Bool :=
  holderIsIntermediary && ownName && onBehalfOfInvestor

/-- What a recipient of the request does, without delay. -/
inductive Reply
  /-- Tell the requester and, directly, the company. -/
  | answerRequesterAndCompany
  | passToNextIntermediary
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 6 (vigor 2022-01-01). Reply according to whether the recipient has the information. -/
def reply (hasInformation : Bool) : Reply :=
  if hasInformation then .answerRequesterAndCompany else .passToNextIntermediary

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 8 (vigor 2022-01-01). Last day to erase the personal data: 12 months after it becomes known
that the person is no longer shareholder or investor, or a later date if the law provides a longer period. -/
def eraseBy (knownToHaveLeft : Date) (longerLegalPeriodEnd : Option Date) : Date :=
  match longerLegalPeriodEnd with
  | none => addMonths knownToHaveLeft 12
  | some e => if addMonths knownToHaveLeft 12 ≤ e then e else addMonths knownToHaveLeft 12

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 8 (vigor 2022-01-01). The data may be used only for the purposes of n.º 1: direct
communication with shareholders and easing the exercise of rights and their involvement in the company. -/
def useAllowed (communicate exerciseOfRights involvement : Bool) : Bool :=
  communicate || exerciseOfRights || involvement

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 7 (vigor 2022-01-01). Knowing the underlying investor does not affect the shareholder's
rights. -/
def shareholderMayExercise (entitled _companyKnowsInvestor : Bool) : Bool := entitled

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 9 (vigor 2022-01-01). Right to correct identity data: shareholders and investors that are
legal persons, for incomplete or inaccurate data. -/
def mayCorrect (legalPerson incompleteOrInaccurate : Bool) : Bool := legalPerson && incompleteOrInaccurate

/-- Source: DL 486/1999 [anexo] art. 21-E n.º 10 (vigor 2022-01-01). Intermediaries with neither seat nor central administration in the
Union are bound when they serve shares of companies with seat in a Member State admitted to a Portuguese market. -/
def bindsNonEUIntermediary (intermediaryOutsideUnion providesServicesOnTheShares companySeatInEU admittedInPortugal : Bool) :
    Bool :=
  intermediaryOutsideUnion && providesServicesOnTheShares && companySeatInEU && admittedInPortugal

/-! ## 6. Notice and preparation of the general meeting (21-I, 21-J, 23-A, 23-B) -/

/-- Facts for the shorter notice of 21-I n.º 4. -/
structure ShorterNotice where
  /-- Credit institution, investment firm, financial company or central counterparty. -/
  financialIssuer : Bool
  votesFor : Nat
  validVotes : Nat
  /-- Period in days set by the amended statutes. -/
  statutesDays : Nat
  onlyCapitalIncrease : Bool
  correctiveInterventionConditionsMet : Bool
  neededToAvoidResolution : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 21-I n.º 4 (vigor 2025-01-11). Whether a shorter notice is available: a financial issuer, a
two-thirds majority of the valid votes for the amendment, a period of at least 10 days, and the three cumulative
conditions. -/
def ShorterNotice.available (s : ShorterNotice) : Bool :=
  s.financialIssuer && decide (2 * s.validVotes ≤ 3 * s.votesFor) && decide (0 < s.validVotes) &&
  decide (10 ≤ s.statutesDays) &&
  s.onlyCapitalIncrease && s.correctiveInterventionConditionsMet && s.neededToAvoidResolution

/-- Source: DL 486/1999 [anexo] art. 21-I n.ºs 1 e 4 (vigor 2025-01-11). Minimum days between disclosure of the notice and the meeting:
21, or the shorter statutory period where available. -/
def minNotice (s : Option ShorterNotice) : Nat :=
  match s with
  | some s => if s.available then min s.statutesDays 21 else 21
  | none => 21

/-- Source: DL 486/1999 [anexo] art. 21-I n.º 6 (vigor 2025-01-11). Meetings of holders of listed debt securities: always 21 days
(only n.º 1 is extended to them). -/
def minNoticeDebtHolders : Nat := minNotice none

/-- However the statutes are amended, the notice is never under 10 days nor over 21. -/
theorem minNotice_bounds (s : Option ShorterNotice) : 10 ≤ minNotice s ∧ minNotice s ≤ 21 := by
  unfold minNotice
  split
  · split
    · rename_i s h
      simp [ShorterNotice.available] at h
      omega
    · omega
  · omega

/-- Content of the notice, besides that of artigo 377 n.º 5 of the Código das Sociedades Comerciais. -/
structure NoticeContent where
  csc377 : Bool
  /-- a) Procedures to take part, the record date, and that only shareholders on that date may attend and vote. -/
  participationAndRecordDate : Bool
  /-- b) Procedure and deadlines for agenda items, proposals and information rights. -/
  rightsProcedure : Bool
  /-- c) Representation, with the proxy form or where to find it. -/
  proxyProcedure : Bool
  /-- d) Where and how to obtain the full documents and proposals. -/
  documentsPlace : Bool
  /-- The deadlines of the rights plus a reference to the company's website, where the rest is explained. -/
  deadlinesAndWebsiteReference : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 21-I n.ºs 2 e 3 (vigor 2025-01-11). Complete notice; only b) and c) may be replaced by the
deadlines and a reference to the website. -/
def noticeComplete (n : NoticeContent) : Bool :=
  n.csc377 && n.participationAndRecordDate && n.documentsPlace &&
  ((n.rightsProcedure && n.proxyProcedure) || n.deadlinesAndWebsiteReference)

/-- Documents made available for the meeting. -/
structure MeetingDocuments where
  /-- The elements of artigo 289 n.º 1 of the Código das Sociedades Comerciais. -/
  csc289 : Bool
  notice : Bool
  /-- Total shares and votes on the date of the notice, by category where there are several. -/
  totalsByCategory : Bool
  proxyForm : Bool
  postalVoteForm : Bool
  otherDocuments : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 21-J n.º 1 (vigor 2022-01-01). Elements to be available at the seat and on the website; the postal
voting form is not due if the statutes prohibit postal voting. -/
def documentsComplete (d : MeetingDocuments) (postalVotingProhibited : Bool) : Bool :=
  d.csc289 && d.notice && d.totalsByCategory && d.proxyForm && (d.postalVoteForm || postalVotingProhibited) &&
  d.otherDocuments

/-- Source: DL 486/1999 [anexo] art. 21-J n.º 2 (vigor 2022-01-01). Documents available from the day the notice is disclosed and kept on
the website for at least one year. -/
def documentsOnTime (noticeDisclosed availableFrom websiteUntil : Date) : Bool :=
  decide (availableFrom ≤ noticeDisclosed) && decide (addMonths noticeDisclosed 12 ≤ websiteUntil)

/-- Source: DL 486/1999 [anexo] art. 21-J n.º 3 (vigor 2022-01-01). The forms must be sent, free and at once, to a shareholder who asks
when technical reasons keep them off the website. -/
def mustSendForms (formsOffWebsiteForTechnicalReasons requested : Bool) : Bool :=
  formsOffWebsiteForTechnicalReasons && requested

/-- Source: DL 486/1999 [anexo] art. 23-A n.º 1 (vigor 1900-01-01). Shareholders of a listed company holding together at least 2 % of the
capital may request a general meeting, on the other terms of artigo 375 of the Código das Sociedades Comerciais. -/
def mayRequestMeeting (held capital : Nat) : Bool := decide (capital * 2 ≤ held * 100)

/-- General rule for public companies: 5 % of the capital. Source: DL 262/1986 [anexo] art. 375 n.º 2 (vigor 2006-06-30). -/
def mayRequestMeetingCSC (held capital : Nat) : Bool := decide (capital * 5 ≤ held * 100)

/-- Last day to ask for an agenda item: "nos cinco dias seguintes à última publicação de
convocatória". Source: DL 262/1986 [anexo] art. 378 n.º 2 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def agendaRequestDeadline (C : Cal) (pub : Nat) : Nat := ccEnd C pub 5

/-- Source: DL 486/1999 [anexo] art. 23-A n.º 2 a) e b) (vigor 1900-01-01). Admissible request to
add agenda items to a listed company's meeting: the 2 % of n.º 1 and a proposed resolution for
every item, with at least one item.

Source: DL 262/1986 [anexo] art. 378 n.ºs 1 e 2 (vigor 1900-01-01). In writing, to the chair, by the
last day; a request before the notice is allowed («já convocada ou a convocar»). -/
def agendaRequestValid (C : Cal) (held capital : Nat) (inWritingToChair : Bool)
    (itemsWithProposal : List Bool) (pub day : Nat) : Bool :=
  mayRequestMeeting held capital && inWritingToChair && !itemsWithProposal.isEmpty &&
    itemsWithProposal.all id && decide (day ≤ agendaRequestDeadline C pub)

/-- Source: DL 486/1999 [anexo] art. 23-A n.º 2 c) (vigor 1900-01-01). Added items and their proposals are disclosed in the same way as
the notice, as soon as possible and at the latest on the record date. -/
def agendaItemsDisclosedInTime (sameMeansAsNotice withoutAvoidableDelay : Bool) (recordDay disclosed : Nat) : Bool :=
  sameMeansAsNotice && withoutAvoidableDelay && decide (disclosed ≤ recordDay)

/-- Source: DL 486/1999 [anexo] art. 23-B n.º 2 (vigor 2022-01-01) e art. 21-I n.º 5 a) (vigor
2025-01-11). Last day to submit a proposal on an item in the notice: five days after publication of
the notice, or of its addendum, reduced to three with the shorter notice.

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def proposalRequestDeadline (C : Cal) (published : Nat) (shorter : Bool) : Nat :=
  ccEnd C published (if shorter then 3 else 5)

/-- Notice published on 28 April 2026: the five days end on Sunday, 3 May, and pass to Monday. -/
example :
    proposalRequestDeadline Law.Prazos.pt (Date.toDays ⟨2026, 4, 28⟩) false =
      Date.toDays ⟨2026, 5, 4⟩ := by
  decide +kernel

/-- Source: DL 486/1999 [anexo] art. 23-B n.ºs 1 e 2 (vigor 2022-01-01). Admissible request: the 2 %
of artigo 23-A n.º 1, on a matter in the notice or added to it, in writing to the chair, with the
accompanying information, in time. -/
def proposalValid (C : Cal) (held capital : Nat)
    (matterInNotice inWritingToChair withInformation : Bool)
    (published day : Nat) (shorter : Bool) : Bool :=
  mayRequestMeeting held capital && matterInNotice && inWritingToChair && withInformation &&
  decide (published ≤ day ∧ day ≤ proposalRequestDeadline C published shorter)

/-- Days before the meeting by which the disclosure must be made. Source: DL 486/1999 [anexo] art. 23-B n.º 3 (vigor 2022-01-01) e
art. 21-I n.º 5 b) (vigor 2025-01-11); DL 262/1986 [anexo] art. 378 n.º 3 (vigor 1900-01-01). Five days if the meeting was convened
by registered letter, ten if by publication; five in either case with the shorter notice. -/
def disclosureLead (byPublication shorter : Bool) : Nat :=
  if shorter then 5 else if byPublication then 10 else 5

/-- Source: DL 486/1999 [anexo] art. 23-B n.º 3 (vigor 2022-01-01). Admitted proposals and their information are disclosed to the shareholders
in the same way as the notice, as soon as possible and by the maximum deadline. -/
def proposalDisclosedInTime (sameMeansAsNotice withoutAvoidableDelay : Bool) (mtg disclosed : Nat)
    (byPublication shorter : Bool) : Bool :=
  sameMeansAsNotice && withoutAvoidableDelay && decide (disclosed + disclosureLead byPublication shorter ≤ mtg)

/-- The periods fit together in both regimes: a proposal submitted on the last day can still be
disclosed in time if the end moves at most 6 days under the 21-day notice, and 2 under the 10-day
notice (a Sunday followed by a holiday moves it 2 days). Without 21-I n.º 5 the latter would be
impossible: five days to submit, disclosure due on the day of publication. -/
theorem proposal_periods_fit (C : Cal) (pub mtg : Nat) (byPub : Bool) :
    (pub + 21 ≤ mtg → proposalRequestDeadline C pub false ≤ pub + 5 + 6 →
      proposalRequestDeadline C pub false + disclosureLead byPub false ≤ mtg) ∧
    (pub + 10 ≤ mtg → proposalRequestDeadline C pub true ≤ pub + 3 + 2 →
      proposalRequestDeadline C pub true + disclosureLead byPub true ≤ mtg) ∧
    (mtg = pub + 10 →
      ¬ proposalRequestDeadline C pub false + disclosureLead true false ≤ mtg) := by
  have h : pub + 5 ≤ proposalRequestDeadline C pub false := Law.Prazos.roll_ge _ _
  have lead : disclosureLead byPub false ≤ 10 := by cases byPub <;> decide
  have leadShorter : disclosureLead byPub true = 5 := rfl
  have leadPub : disclosureLead true false = 10 := rfl
  omega

/-! ## 7. Taking part and voting (23-C, 23, 22-A, 23-D) -/

/-- Source: DL 486/1999 [anexo] art. 23-C n.º 1 (vigor 2022-01-01). `r` is the 5th trading day before the meeting day `mtg` (the meeting
day itself is not counted); the record date is 00:00 GMT of day `r`. `T` tells which days are trading days. -/
def IsRecordDay (T : Nat → Bool) (mtg r : Nat) : Prop :=
  r < mtg ∧ T r = true ∧ (List.range (mtg - r)).countP (fun i => T (r + i)) = 5

/-- Source: DL 486/1999 [anexo] art. 23-C n.ºs 1 e 2 (vigor 2022-01-01). Right to attend, discuss and vote: at least one vote from shares held
at the record date. A later transfer does not affect it and no blocking of shares may be required. -/
def mayAttendAndVote (votesAtRecordDate : Nat) (_transferredLater _sharesBlocked : Bool) : Bool :=
  decide (1 ≤ votesAtRecordDate)

/-- Source: DL 486/1999 [anexo] art. 23-C n.º 3 (vigor 2022-01-01). Written declaration of the intention to take part, sent (e-mail is enough) to the
intermediary that keeps the account at the latest on the day before the record day `r`. -/
def declaredInTime (inWriting : Bool) (r day : Nat) : Bool := inWriting && decide (day + 1 ≤ r)

/-- Source: DL 486/1999 [anexo] art. 23-C n.º 4 (vigor 2022-01-01). The intermediary so informed passes the intention on to the chair and sends,
by the end of the record day, the number of shares registered for the client at the record date. -/
def intermediaryComplies (informed intentionPassedOn : Bool) (r : Nat) (shareInfoSent : Option Nat) : Bool :=
  !informed || (intentionPassedOn && (match shareInfoSent with | some d => decide (d ≤ r) | none => false))

/-- Source: DL 486/1999 [anexo] art. 23-C n.º 6 (vigor 2022-01-01). A professional holding in its own name for clients may vote differently with
its shares if the steps of n.ºs 3 and 4 were taken and, by the end of the record day, it gives the chair sufficient and
proportionate proof of each client and its number of shares, and of the instructions on each agenda item. -/
def maySplitVotes (professional ownNameForClients steps3And4 clientsAndSharesProved instructionsPerItemProved : Bool)
    (r proofDay : Nat) : Bool :=
  professional && ownNameForClients && steps3And4 && clientsAndSharesProved && instructionsPerItemProved &&
  decide (proofDay ≤ r)

/-- Source: DL 486/1999 [anexo] art. 23-C n.º 7 (vigor 2022-01-01). Someone who declared the intention to take part and transfers the shares between
the record date and the end of the meeting must tell the chair and the CMVM at once (and may still vote). -/
def mustReportTransfer (declared : Bool) (r meetingEnd transfer : Nat) : Bool :=
  declared && decide (r ≤ transfer ∧ transfer ≤ meetingEnd)

/-- In every calendar the record day is at least 5 days before the meeting. -/
theorem record_day_at_least_5 {T : Nat → Bool} {mtg r : Nat} (h : IsRecordDay T mtg r) : r + 5 ≤ mtg := by
  obtain ⟨_, _, hc⟩ := h
  have := List.countP_le_length (p := fun i => T (r + i)) (l := List.range (mtg - r))
  simp at this
  omega

/-- If the market closes at weekends and the meeting is on a weekday, the record day is at least 7
days before the meeting; holidays can only move it earlier. -/
theorem record_day_at_least_7 {T : Nat → Bool} {mtg r : Nat} (h : IsRecordDay T mtg r)
    (hT : ∀ d, T d = true → wd d < 5) (hm : wd mtg < 5) : r + 7 ≤ mtg := by
  unfold wd at hT hm
  have h5 := record_day_at_least_5 h
  obtain ⟨_, h0, hc⟩ := h
  have k0 := hT r h0
  have k1 := hT (r + 1)
  have k2 := hT (r + 2)
  have k3 := hT (r + 3)
  have k4 := hT (r + 4)
  have k5 := hT (r + 5)
  clear hT
  by_cases e5 : mtg = r + 5
  · subst e5
    have hk : r + 5 - r = 5 := by omega
    rw [hk] at hc
    simp [List.range_succ, List.countP_cons] at hc
    cases t1 : T (r + 1) <;> cases t2 : T (r + 2) <;> cases t3 : T (r + 3) <;> cases t4 : T (r + 4) <;>
      simp [h0, t1, t2, t3, t4] at hc k1 k2 k3 k4 <;> omega
  · by_cases e6 : mtg = r + 6
    · subst e6
      have hk : r + 6 - r = 6 := by omega
      rw [hk] at hc
      simp [List.range_succ, List.countP_cons] at hc
      cases t1 : T (r + 1) <;> cases t2 : T (r + 2) <;> cases t3 : T (r + 3) <;> cases t4 : T (r + 4) <;>
        cases t5 : T (r + 5) <;> simp [h0, t1, t2, t3, t4, t5] at hc k1 k2 k3 k4 k5 <;> omega
    · omega

/-- With the 10-day notice of 21-I n.º 4 and a weekday meeting, the last day to ask for an agenda item (5 days, which
21-I n.º 5 does not reduce) falls after the record day, the last day on which added items may be disclosed. A
request made on the last day can then not be disclosed in time. -/
theorem request_after_record_day {T : Nat → Bool} {pub r : Nat} (C : Cal)
    (h : IsRecordDay T (pub + 10) r) (hT : ∀ d, T d = true → wd d < 5) (hm : wd (pub + 10) < 5) :
    r < agendaRequestDeadline C pub ∧
    ∀ disclosed, agendaRequestDeadline C pub ≤ disclosed →
      agendaItemsDisclosedInTime true true r disclosed = false := by
  have h7 := record_day_at_least_7 h hT hm
  have h5 : pub + 5 ≤ agendaRequestDeadline C pub := Law.Prazos.roll_ge _ _
  refine ⟨by omega, fun d hd => ?_⟩
  simp [agendaItemsDisclosedInTime]
  omega

/-- Source: DL 486/1999 [anexo] art. 23 n.º 1 (vigor 2022-01-01). Different proxies for the same meeting are allowed for shares in different
securities accounts. `proxies` lists (account, proxy); the rule gives no right to two proxies for one account. -/
def proxiesAllowed (proxies : List (Nat × Nat)) : Bool :=
  proxies.all fun a => proxies.all fun b => a.1 != b.1 || a.2 == b.2

/-- Source: DL 486/1999 [anexo] art. 23 n.º 2 (vigor 2022-01-01). Last day to deliver the proxy to the chair (e-mail is enough) such that the statutes
may not refuse it, as written: the deadline of artigo 23-B n.º 3, counted back from the meeting. -/
def proxyDeadline (mtg : Nat) (byPublication shorter : Bool) : Nat := mtg - disclosureLead byPublication shorter

/-- Source: DL 486/1999 [anexo] art. 23 n.º 2 (vigor 2022-01-01). The statutes cannot exclude representation of a shareholder who delivers
the proxy within that period. -/
def statutesMayRefuseProxy (delivered mtg : Nat) (byPublication shorter : Bool) : Bool :=
  decide (proxyDeadline mtg byPublication shorter < delivered)

/-- FINDING (first half; depends on the reading, the rule being applicable as written). When the
meeting is convened by registered letter, or with the shorter notice, the proxy deadline taken from
23-B n.º 3 always falls after the last day `p` to declare participation (23-C n.º 3), in every
calendar. -/
theorem proxy_deadline_literal_after_declaration {T : Nat → Bool} {mtg r p : Nat} (h : IsRecordDay T mtg r)
    (hp : p + 1 = r) (byPub shorter : Bool) (hc : byPub = false ∨ shorter = true) :
    p < proxyDeadline mtg byPub shorter := by
  have := record_day_at_least_5 h
  rcases hc with rfl | rfl
  · cases shorter <;> simp [proxyDeadline, disclosureLead] <;> omega
  · simp [proxyDeadline, disclosureLead]; omega

/-- FINDING (second half). When it is convened by publication, the ordinary case, the same deadline falls before it:
for a weekday meeting and a week without holidays (record day 7 days before), two days earlier. -/
theorem proxy_deadline_literal_before_declaration {mtg r p : Nat} (hr : r + 7 = mtg) (hp : p + 1 = r) (h3 : 10 ≤ mtg) :
    proxyDeadline mtg true false + 2 = p := by
  simp [proxyDeadline, disclosureLead]; omega

/-- A request for proxies. -/
structure Solicitation where
  shareholdersAsked : Nat
  /-- The elements of artigo 381 n.º 1 c) of the Código das Sociedades Comerciais. -/
  csc381 : Bool
  /-- a) The votes imputed to the solicitor under artigo 20 n.º 1. -/
  imputedVotes : Bool
  /-- b) The grounds for the way the solicitor will vote. -/
  groundsForVote : Bool
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 23 n.º 3 (vigor 2022-01-01). Content of a request made to more than five shareholders; below that
number this paragraph demands nothing. -/
def solicitationComplies (s : Solicitation) : Bool :=
  decide (s.shareholdersAsked ≤ 5) || (s.csc381 && s.imputedVotes && s.groundsForVote)

/-- Source: DL 486/1999 [anexo] art. 23 n.º 4 (vigor 2022-01-01). The form is sent to the CMVM two days before it goes to the holders of voting rights. -/
def formSentToCMVMInTime (sentToCMVM sentToHolders : Nat) : Bool := decide (sentToCMVM + 2 ≤ sentToHolders)

/-- Source: DL 486/1999 [anexo] art. 23 n.º 5 (vigor 2022-01-01). The solicitor answers within two
days requests by holders of voting rights for relevant information.

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def solicitorAnswersInTime (C : Cal) (relevant : Bool) (asked : Nat) (answered : Option Nat) :
    Bool :=
  !relevant || (match answered with | some d => decide (d ≤ ccEnd C asked 2) | none => false)

/-- Asked on Friday, 6 March 2026: the two days end on Sunday, and Monday is still in time. -/
example :
    let resposta (dia : Date) : Bool :=
      solicitorAnswersInTime Law.Prazos.pt true (Date.toDays ⟨2026, 3, 6⟩) (some dia.toDays)
    resposta ⟨2026, 3, 9⟩ = true ∧ resposta ⟨2026, 3, 10⟩ = false := by
  decide +kernel

/-- Source: DL 486/1999 [anexo] art. 22-A n.º 1 (vigor 2022-01-01). Votes cast electronically: the listed company sends the sender an electronic
confirmation of receipt. -/
def receiptDue (castElectronically : Bool) : Bool := castElectronically

/-- Source: DL 486/1999 [anexo] art. 22-A n.º 2 (vigor 2022-01-01). On request and free of charge,
the investor is told whether the votes were validly recorded and counted, within 30 days after the
meeting, unless the information is already available to the investor.

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def countInfoComplies (C : Cal) (requested alreadyAvailable free : Bool) (mtg : Nat)
    (given : Option Nat) : Bool :=
  !requested || alreadyAvailable ||
    (free && (match given with | some d => decide (d ≤ ccEnd C mtg 30) | none => false))

/-- Meeting on 27 March 2026: the 30 days end on Sunday, 26 April, and pass to the 27th. -/
example :
    let reuniao := Date.toDays ⟨2026, 3, 27⟩
    countInfoComplies Law.Prazos.pt true false true reuniao
      (some (Date.toDays ⟨2026, 4, 27⟩)) = true ∧
    countInfoComplies Law.Prazos.pt true false true reuniao
      (some (Date.toDays ⟨2026, 4, 28⟩)) = false := by
  decide +kernel

/-- Where an intermediary sends a confirmation it receives. -/
inductive Route | directToInvestor | throughChain
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 22-A n.º 3 (vigor 2022-01-01). Without delay, directly to the investor or, if that is not possible, through the
chain of intermediaries. -/
def confirmationRoute (directPossible : Bool) : Route :=
  if directPossible then .directToInvestor else .throughChain

/-- Data on one resolution added to the minutes. -/
structure MinutesEntry where
  votesCast : Nat
  /-- Nominal capital and number of shares to which those votes belong. -/
  capitalRepresented : Nat
  sharesRepresented : Nat
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 23-D n.º 1 (vigor 2022-01-01). The entry is right for the actual `votes`, `capital` and `shares`; the statute asks for
the capital as a percentage, i.e. `capitalRepresented` over the share capital. -/
def minutesEntryCorrect (e : MinutesEntry) (votes capital shares : Nat) : Bool :=
  e.votesCast == votes && e.capitalRepresented == capital && e.sharesRepresented == shares

/-- Source: DL 486/1999 [anexo] art. 23-D n.º 2 (vigor 2022-01-01). Last day to publish the minutes
data on the website: 15 days after the meeting closes or, if the statutes allow votes to be cast
after the meeting (artigo 384 n.º 9 b) CSC), after the final count. The data are those of n.º 1 and
of CSC 63 n.º 2 a), b) and d) to g); c), the names of the shareholders present, is not among them.

Source: DL 47344/1966 [anexo] arts. 279 b), d) and e) and 296 (vigor 1900-01-01). -/
def minutesDeadline (C : Cal) (closed : Nat) (finalCount : Option Nat) : Nat :=
  ccEnd C (finalCount.getD closed) 15

/-- Meeting closed on 22 May 2026: the two weeks end on Friday, 5 June. Closed on the 27th, they end
on 10 June, a holiday, and pass to the 11th. -/
example :
    minutesDeadline Law.Prazos.pt (Date.toDays ⟨2026, 5, 22⟩) none = Date.toDays ⟨2026, 6, 5⟩ ∧
    minutesDeadline Law.Prazos.pt (Date.toDays ⟨2026, 5, 27⟩) none = Date.toDays ⟨2026, 6, 11⟩ := by
  decide +kernel

/-- The final count is due by the 8th day after the meeting (CSC 384 n.º 9 b)), which passes to a
working day if it is a Sunday or a holiday. So the data are public, in every case, by the end of the
two weeks that start on that day. -/
theorem minutes_two_weeks_after_day_8 (C : Cal) (closed : Nat) (finalCount : Option Nat)
    (h : ∀ d, finalCount = some d → d ≤ Law.Prazos.roll (Law.Prazos.ccOpen C) (closed + 8)) :
    minutesDeadline C closed finalCount ≤
      ccEnd C (Law.Prazos.roll (Law.Prazos.ccOpen C) (closed + 8)) 15 := by
  apply Law.Prazos.roll_mono
  have base := Law.Prazos.roll_ge (Law.Prazos.ccOpen C) (closed + 8)
  cases finalCount with
  | none =>
    simp only [Option.getD_none]
    omega
  | some d => simpa using h d rfl

/-! ## 8. Reverse split (23-E) -/

/-- Source: DL 486/1999 [anexo] art. 23-E n.ºs 1 e 2 (vigor 1900-01-01). New shares of a holder of `n` shares with coefficient `p/q`: `n` divided by the
coefficient, rounded down. The coefficient is the same for all shares. -/
def newShares (n p q : Nat) : Nat := n * q / p

/-- Source: DL 486/1999 [anexo] art. 23-E n.ºs 2 e 3 (vigor 1900-01-01). Old shares that do not make up a whole new one, in units of `1/q` of an old share. -/
def oddShares (n p q : Nat) : Nat := n * q % p

/-- Source: DL 486/1999 [anexo] art. 23-E n.º 3 (vigor 1900-01-01). Cash due for the odd shares at `price` cents per old share (calculated under artigo
188), in units of `1/q` cent. -/
def oddSharesCash (n p q : Nat) (price : Cents) : Int := (oddShares n p q : Int) * price

/-- Facts on whether a reverse split may go ahead. -/
structure ReverseSplit where
  admittedToRegulatedMarketOrMTF : Bool
  capitalUnchanged : Bool
  sameCoefficientForAllShares : Bool
  coefficientRespectsInvestorProtection : Bool
  /-- Grounds in the company's interest, coefficient, criterion for the cash, effective date or how it is fixed. -/
  resolutionStatesMinimumContent : Bool
  /-- The notice and the resolution were published in the CMVM dissemination system. -/
  publishedInCMVMSystem : Bool
  resolutionDay : Nat
  effectiveDay : Nat
  /-- Day on which the cash was deposited or a bank guarantee given. -/
  cashSecuredDay : Option Nat
  deriving Repr

/-- Source: DL 486/1999 [anexo] art. 23-E n.ºs 1, 4, 9 e 10 (vigor 1900-01-01). Requirements of the operation: it takes effect at least 15 days after the
resolution, with the cash deposited or guaranteed by the effective date. -/
def reverseSplitRegular (s : ReverseSplit) : Bool :=
  s.admittedToRegulatedMarketOrMTF && s.capitalUnchanged && s.sameCoefficientForAllShares &&
  s.coefficientRespectsInvestorProtection && s.resolutionStatesMinimumContent && s.publishedInCMVMSystem &&
  decide (s.resolutionDay + 15 ≤ s.effectiveDay) &&
  (match s.cashSecuredDay with | some d => decide (d ≤ s.effectiveDay) | none => false)

/-- Who owns odd shares. -/
inductive OddOwner | formerHolder | buyer | company
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 23-E n.ºs 5 e 7 (vigor 1900-01-01). Owner on day `t` of odd
shares: the company buys or sells them on the holders' behalf within 30 days after the effective
day; those not transferred by then become its own automatically. `transfer` = day of the transfer
and whether the company itself was the buyer.

Because of that automatic effect, the end does not pass from a Sunday or a holiday. -/
def oddOwner (effective t : Nat) (transfer : Option (Nat × Bool)) : OddOwner :=
  match transfer with
  | some (d, toCompany) =>
      if d ≤ effective + 30 ∧ d ≤ t then (if toCompany then .company else .buyer)
      else if effective + 30 < t then .company else .formerHolder
  | none => if effective + 30 < t then .company else .formerHolder

/-- Source: DL 486/1999 [anexo] art. 23-E n.º 6 (vigor 1900-01-01). During those 30 days the rights
of the odd shares are suspended, except that of receiving new shares in a capital increase by
incorporation of reserves (artigo 324 n.º 1 a) CSC).

`false` after the 30 days says only that n.º 6 no longer applies. The shares not sold are then the
company's own (n.º 7), and CSC 324 n.º 1 a) suspends the same rights directly. -/
def oddShareRightSuspendedByN6 (effective t : Nat) (isRightToBonusShares : Bool) : Bool :=
  !isRightToBonusShares && decide (effective ≤ t ∧ t ≤ effective + 30)

/-- Source: DL 486/1999 [anexo] art. 23-E n.º 8 (vigor 1900-01-01). What the holder receives for odd shares: the full price, the transfer costs being borne by the
company. It is payable within the normal settlement period of the market where the shares are traded. -/
def oddSharesNetCash (gross _transferCosts : Int) : Int := gross

/-- Source: DL 486/1999 [anexo] art. 23-E n.º 11 (vigor 1900-01-01). The reverse split leaves intact the statutory limit of artigo 384 n.º 2 a) CSC: a clause
giving one vote to several shares must leave at least one vote for each 1000 euro of capital. `capitalPerVote` in cents. -/
def votesClauseStillLawful (capitalPerVote : Cents) : Bool := decide (capitalPerVote ≤ 100000)

/-- A holder is left with no share, and only a claim to cash, exactly when the holding is below the coefficient. The
article sets no minimum level of acceptance or stake for this; its limit is the "princípio de proteção dos
investidores" and the shareholders' resolution. -/
theorem cashed_out_iff (n p q : Nat) (hp : 0 < p) : newShares n p q = 0 ↔ n * q < p := by
  unfold newShares
  rw [Nat.div_eq_zero_iff]
  omega

/-- Two holdings never give more shares separately than together. -/
theorem merging_never_loses (a b p q : Nat) (hp : 0 < p) :
    newShares a p q + newShares b p q ≤ newShares (a + b) p q := by
  unfold newShares
  rw [Nat.le_div_iff_mul_le hp, Nat.add_mul, Nat.add_mul]
  exact Nat.add_le_add (Nat.div_mul_le_self _ _) (Nat.div_mul_le_self _ _)

/-! ## 9. Challenging resolutions and new shares (24, 25) -/

/-- Source: DL 486/1999 [anexo] art. 24 n.º 1 (vigor 2022-01-01). Suspension of a resolution of a listed company may be requested only by shareholders who, alone or
together, hold at least 0,5 % of the capital. -/
def mayRequestSuspension (held capital : Nat) : Bool := decide (capital * 5 ≤ held * 1000)

/-- Source: DL 486/1999 [anexo] art. 24 n.º 2 (vigor 2022-01-01). Any shareholder, with no minimum holding, may call on the management in writing, stating the
defects, not to carry out a resolution considered invalid. -/
def mayWarnManagement (shareholder inWriting defectsStated : Bool) : Bool :=
  shareholder && inWriting && defectsStated

/-- Source: DL 486/1999 [anexo] art. 24 n.º 3 (vigor 2022-01-01). Managers who carried out the resolution without taking the warning
into account are liable for the loss if it is later declared void or annulled. -/
def managersLiable (voidOrAnnulled executed validWarning tookWarningIntoAccount : Bool) : Bool :=
  voidOrAnnulled && executed && validWarning && !tookWarningIntoAccount

/-- Whether paragraph `n` excludes the managers' liability towards the company because they acted on a shareholders'
resolution. Source: DL 262/1986 [anexo] art. 72 n.ºs 4 e 5 (vigor 2006-06-30). Only n.º 5 does ("não tem lugar quando o acto ou omissão
assente em deliberação dos sócios, ainda que anulável"); n.º 4 makes liable whoever failed to oppose. -/
def excludesLiabilityToCompany (n : Nat) (actBasedOnResolution : Bool) : Bool := n == 5 && actBasedOnResolution

/-- Source: DL 486/1999 [anexo] art. 24 n.º 3 (vigor 2022-01-01). Liability towards the company when the Code sets aside, for these managers,
the exclusion in paragraph `setAside` of artigo 72 CSC, so that only the other paragraphs can still exclude it.
The text says `setAside = 4`. -/
def managersLiableToCompany (setAside : Nat) (voidOrAnnulled executed validWarning tookWarningIntoAccount
    actBasedOnResolution : Bool) : Bool :=
  managersLiable voidOrAnnulled executed validWarning tookWarningIntoAccount &&
  [4, 5].all fun n => n == setAside || !excludesLiabilityToCompany n actBasedOnResolution

/-- FINDING (wrong reference: the exclusion is in n.º 5). Carrying out a resolution is always an act
based on it. With n.º 4 set aside, as the text says, the exclusion of n.º 5 ("ainda que anulável")
survives and in the model the managers are not liable to the company; with n.º 5 set aside they are
liable whenever n.º 3 says so. The model does not separate the resolutions that are void, which n.º
5 does not name. -/
theorem company_liability_citation (v e w t : Bool) :
    managersLiableToCompany 4 v e w t true = false ∧
    managersLiableToCompany 5 v e w t true = managersLiable v e w t := by
  cases v <;> cases e <;> cases w <;> cases t <;> decide

/-- The three minimum stakes are nested: 5 % (CSC) gives the 2 % rights of listed companies, and these include the
0,5 % needed to ask for suspension. -/
theorem minority_rights_nested (held capital : Nat) :
    (mayRequestMeetingCSC held capital = true → mayRequestMeeting held capital = true) ∧
    (mayRequestMeeting held capital = true → mayRequestSuspension held capital = true) := by
  simp [mayRequestMeetingCSC, mayRequestMeeting, mayRequestSuspension]
  omega

/-- An action for annulment or declaration of nullity: day filed and day the judgment became final (`none` = pending). -/
structure Challenge where
  filed : Nat
  final : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 25 (vigor 2022-01-01). Whether on day `t` the shares issued
by a listed company are a separate category: for 30 days from the resolution to increase the
capital, or until the final judgment on every action filed within those 30 days. -/
def separateCategory (resolution t : Nat) (challenges : List Challenge) : Bool :=
  decide (resolution ≤ t) &&
  (decide (t ≤ resolution + 30) ||
   challenges.any fun c => decide (c.filed ≤ resolution + 30) &&
     (match c.final with | none => true | some f => decide (t ≤ f)))

/-- Two actions filed in time, on days 10 and 20: the category lasts until the last judgment. -/
example :
    separateCategory 0 150 [⟨10, some 100⟩, ⟨20, some 200⟩] = true ∧
    separateCategory 0 201 [⟨10, some 100⟩, ⟨20, some 200⟩] = false := by
  decide

end Law.Acts.DL_486_1999.P001
