import Law.Common

/-!
# Lei 13/1999 (Recenseamento eleitoral), batch 011

## Formalized
Arts. 3, 5, 22, 23, 25, 26, 27, 29, 35, 51, 57, 58, 59, 60, 62, 64, 65, 68, 80, 81, 83, 84, 85.

## Modelling choices and readings
* Electoral calendar: a day is counted as `DaysBefore` the vote (0 = polling day). "Até ao 44.º dia anterior" means
  `d ≥ 44`; a period of `n` days starting on day `k` before the vote ends on day `k - n`.
* "Maiores de 17 anos" (arts. 3, 27) is read as "aged 17 or more", consistent with art. 35 n.º 1 ("que completem
  17 anos são inscritos").
* Art. 5 n.º 3: for a referendum convened less than 60 days before the vote, updating is suspended from the day after
  the convocation ("se ocorrer em prazo mais curto" read as: the convocation happens with less than 60 days' notice).
  For an election the text gives only the 60th day; when an election is convened later than that, the suspension is
  simply already running at convocation (note, not a finding).
* Art. 5 n.º 4 and art. 35 n.º 2 overlap: citizens auto-registered at 17 already appear in the books if they turn 18 by
  polling day. n.º 4 matters for those who must promote their own registration (e.g. art. 27 n.os 4 and 5).
  For a referendum convened exactly 55 days before, n.º 4 adds no day (`art5_n4_redundant_referendum55`): harmless.
* Art. 22 n.º 2 and art. 29 n.º 2: "primeiros 5 dias úteis do ano civil" is an input `businessDayOfYear` (the ordinal
  business day), since the calendar of holidays is outside the batch.
* Art. 23 n.º 3: the one-year term runs from 10 January of a year to (excluding) 10 January of the next.
* Art. 27 n.º 7: "24 meses" from the expiry date is the same day two years later; n.º 8 notification is due no later
  than 180 days before that date (compared through `Date.toDays`). The citizens of art. 4 (voluntary registration) are
  a Bool input.
* Art. 51: registration dates are `Option Date`; a `none` date is the case "não sendo possível apurar a inscrição mais
  recente" (n.º 4), where the last communication to the BDRE (`commOrder`) prevails. Two or more registrations sharing
  the latest date are the n.º 2 case (holder opts within 20 days, else DGAI decides: a judgment input).
* Arts. 83-85: a sentence is a pair (prison months, fine days), 0 meaning absent. "prisão até X ou multa até Y"
  (arts. 83, 84) admits exactly one of the two; art. 85 reads "prisão até 2 anos **e** com pena de multa até 240 dias",
  which literally makes the penalties cumulative (`art85_cumulative_vs_art84`). This is noted, not a finding: it is
  a legislative choice, even if unusual next to art. 84 and art. 92.
* Art. 65 n.º 1 says the court decides "definitivamente", while art. 61 n.º 4 (read from the DB) gives an appeal to the
  Tribunal Constitucional from the comarca court, and art. 62 counts that appeal's deadline. "Definitivamente" is read
  as "on the merits", not as excluding art. 61 n.º 4 (note).
* Art. 81: the procedure is time-barred at the earlier of 3 years from the act and 1 year from knowledge of it.
  Years are added as same day/month (29 February edge not treated).

## Findings
* `freeze_overtakes_tc_appeal`: depends on the reading. Using every maximum period of arts. 57
  n.º 3, 60 n.º 3, 62 and 65 n.º 1, a reclamation lodged on the last day of exposition (day 34) can
  reach the Tribunal Constitucional on day 18. Art. 59 says that the books «não podem ser alterados
  nos 15 dias anteriores a qualquer acto eleitoral ou referendo». With only the comarca level the
  chain ends on day 22 (`comarca_chain_fits`), outside the freeze.
  - Art. 65 n.º 1 («no prazo de quatro dias») also governs the appeal to the TC, and art. 59 bars
    every alteration: the TC can decide on day 14, when the books can no longer be altered. If
    art. 65 n.º 1 does not govern that appeal, the TC has no period here, and only the filing day
    and the two days after it are outside the freeze (`tc_filing_outside_freeze_iff`).
  - Art. 59 bars only new alterations, not the execution of a court decision on a reclamation lodged
    in time: the day of the decision does not matter. No defect. No theorem encodes this reading.

## Left out
Art. 3 n.º 1 and art. 29 n.º 1 (rights stated without decidable conditions beyond the inputs); the channels of art. 3
n.º 3 beyond who may use them; art. 25 n.os 2, 3 and 6 (judgment and powers); art. 57 n.º 5 (optional online access);
the general part of criminal law (minimum penalties, concurrence).
-/

namespace Law.Acts.Lei_13_1999.P011

open Law

/-- Days before the vote (0 = polling day). -/
abbrev DaysBefore := Nat

/-! ## Art. 3.º — Oficiosidade e obrigatoriedade -/

/-- A citizen as relevant to art. 3. -/
structure Citizen3 where
  national : Bool
  age : Nat
  residesAbroad : Bool

/-- Source: Lei 13/1999 [decreto] art. 3 n.º 2 (vigor 2020-11-12). Every national aged 17 or more is registered ex officio and automatically in the BDRE. -/
def art3AutoRegistered (c : Citizen3) : Bool := c.national && decide (17 ≤ c.age)

/-- Channels of art. 3 n.º 3. -/
inductive Art3Channel where
  /-- commission of the consular district, of the country (embassy only) or of the consular post area -/
  | consularCommission
  /-- electronic means of the electoral administration (SG-MAI) -/
  | electronic
  /-- the citizen card procedure (n.º 4) -/
  | citizenCardProcedure
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 3 n.º 3 e 4 (vigor 2020-11-12). Nationals residing abroad may, at any moment and through any of the listed channels, change their registration option or cancel it. -/
def art3MayChangeOrCancel (c : Citizen3) (_ch : Art3Channel) : Bool := c.national && c.residesAbroad

/-! ## Art. 5.º — Permanência e actualidade -/

/-- Kind of poll. -/
inductive Poll where
  | election
  | referendum
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 5 n.º 3 (vigor 2018-08-14). First day (counted before the vote) on which updating is suspended: the 60th day, or for a referendum convened with less than 60 days' notice the day after the convocation. -/
def art5SuspensionStart (p : Poll) (convocation : DaysBefore) : DaysBefore :=
  match p with
  | .election => 60
  | .referendum => if convocation < 60 then convocation - 1 else 60

/-- Source: Lei 13/1999 [decreto] art. 5 n.º 3 (vigor 2018-08-14). Updating is suspended from the start day until the poll. -/
def art5Suspended (p : Poll) (convocation d : DaysBefore) : Bool :=
  decide (d ≤ art5SuspensionStart p convocation)

/-- Source: Lei 13/1999 [decreto] art. 5 n.º 4 (vigor 2018-08-14). If the poll was convened at least 55 days before, citizens turning 18 by polling day may still register until the 55th day. -/
def art5LateRegistration (convocation d : DaysBefore) (turns18ByPoll : Bool) : Bool :=
  decide (55 ≤ convocation) && turns18ByPoll && decide (55 ≤ d)

/-- Source: Lei 13/1999 [decreto] art. 5 n.º 3 e 4 (vigor 2018-08-14). A new registration can be made on day `d` if updating is not suspended, or under the n.º 4 exception. -/
def art5RegistrationOpen (p : Poll) (convocation d : DaysBefore) (turns18ByPoll : Bool) : Bool :=
  !art5Suspended p convocation d || art5LateRegistration convocation d turns18ByPoll

/-- Source: Lei 13/1999 [decreto] art. 5 n.º 5 a) (vigor 2018-08-14). Voluntary registration and data processing require the holder's consent. -/
def art5VoluntaryRegistrationValid (consentGiven : Bool) : Bool := consentGiven

/-! ## Art. 22.º — Composição -/

/-- An entity that may appoint a delegate to a registration commission. -/
structure Entity22 where
  isParty : Bool
  isCitizensGroup : Bool
  hasSeatInAR : Bool
  representedInParishAssembly : Bool

/-- Source: Lei 13/1999 [decreto] art. 22 n.º 1 a) b) (vigor 1900-01-01). In Portugal: parties with seats in the AR and parties or citizens' groups represented in the parish assembly; abroad: only parties with seats in the AR. -/
def art22MayAppointDelegate (abroad : Bool) (e : Entity22) : Bool :=
  if abroad then e.isParty && e.hasSeatInAR
  else (e.isParty && e.hasSeatInAR) || ((e.isParty || e.isCitizensGroup) && e.representedInParishAssembly)

/-- An official at a consular or diplomatic post. -/
structure Official22 where
  careerConsular : Bool
  diplomatic : Bool
  ambassador : Bool

/-- Source: Lei 13/1999 [decreto] art. 22 n.º 1 b) (vigor 1900-01-01). Abroad, the commission is made of career consular officials or, if none exist, diplomatic officials other than the ambassador. -/
def art22OfficialMember (careerConsularExist : Bool) (o : Official22) : Bool :=
  if careerConsularExist then o.careerConsular else o.diplomatic && !o.ambassador

/-- Windows of art. 22 n.º 2. -/
inductive Art22Window where
  /-- the `n`-th business day of the civil year -/
  | yearStart (businessDayOfYear : Nat)
  /-- `n` days after the official proclamation of the AR election results -/
  | afterARProclamation (days : Nat)
  /-- `n` days after the installation of the parish assembly -/
  | afterParishInstallation (days : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Delegate names communicated in the first 5 business days of the year or within 30 days of the proclamation or installation; otherwise the party is taken to waive them. -/
def art22IndicationTimely : Art22Window → Bool
  | .yearStart n => decide (1 ≤ n ∧ n ≤ 5)
  | .afterARProclamation k => decide (k ≤ 30)
  | .afterParishInstallation k => decide (k ≤ 30)

/-- Source: Lei 13/1999 [decreto] art. 22 n.º 2 e 3 (vigor 1900-01-01). A delegate is validly appointed if indicated in time and, for citizens' groups, chosen among the members elected to the parish assembly. -/
def art22DelegateValid (w : Art22Window) (isCitizensGroup electedToParishAssembly : Bool) : Bool :=
  art22IndicationTimely w && (!isCitizensGroup || electedToParishAssembly)

/-- Source: Lei 13/1999 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Parish councils and diplomatic missions notify parties and groups at least 15 days in advance. -/
def art22NotificationTimely (daysNotice : Nat) : Bool := decide (15 ≤ daysNotice)

/-! ## Art. 23.º — Membros das comissões recenseadoras -/

/-- A prospective member. -/
structure Member23 where
  activeElectoralCapacity : Bool
  registeredInUnit : Bool
  /-- number of other registration commissions the person sits on -/
  otherCommissions : Nat
  isPartyOrGroupDelegate : Bool
  /-- official or agent of the entity next to which the commission works -/
  officialOfHostEntity : Bool

/-- Source: Lei 13/1999 [decreto] art. 23 n.º 1 e 2 (vigor 1900-01-01). Capacity and registration in the unit; no seat on another commission; no delegate who is an official of the host entity. -/
def art23Eligible (m : Member23) : Bool :=
  m.activeElectoralCapacity && m.registeredInUnit && m.otherCommissions == 0 &&
  !(m.isPartyOrGroupDelegate && m.officialOfHostEntity)

/-- Source: Lei 13/1999 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Delegates appointed for year `y` serve one year from 10 January (replaceable at any time). -/
def art23InTerm (y : Nat) (t : Date) : Bool :=
  decide ((⟨y, 1, 10⟩ : Date) ≤ t) && decide (t < (⟨y + 1, 1, 10⟩ : Date))

/-! ## Art. 25.º — Local de funcionamento -/

/-- Situation of a party represented in the AR regarding a new post abroad. -/
inductive PartyStaffing where
  | canStaff
  | didNotIndicateDelegate
  | cannotStaff
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 25 n.º 4 (vigor 2008-10-26). A new post abroad (and its continuance) requires that every AR party can staff it, unless the absence is due to the party not indicating a delegate. -/
def art25NewPostAbroadAllowed (parties : List PartyStaffing) : Bool :=
  parties.all (fun p => p != .cannotStaff)

/-- Source: Lei 13/1999 [decreto] art. 25 n.º 5 a) b) (vigor 2008-10-26). Creation, area and extinction of posts are announced (edital in Portugal, Diário da República abroad) by 31 December of each year. -/
def art25AnnouncedTimely (year : Nat) (announced : Date) : Bool :=
  decide (announced ≤ (⟨year, 12, 31⟩ : Date))

/-! ## Art. 26.º — Recursos relativos a postos de recenseamento -/

/-- Where the post is. -/
inductive Region where
  | mainland
  | autonomousRegion
  | abroad
  deriving DecidableEq, Repr

/-- Appeal bodies of art. 26 n.º 2. -/
inductive AppealBody26 where
  | electoralAdministrationSGMAI
  | representativeOfRepublic
  | ambassador
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 26 n.º 1 (vigor 2018-08-14). Appeal against creation or extinction of a post: at least 25 voters within 10 days in Portugal, at least 5 voters within 30 days abroad. -/
def art26Admissible (r : Region) (voters daysAfterDecision : Nat) : Bool :=
  match r with
  | .abroad => decide (5 ≤ voters ∧ daysAfterDecision ≤ 30)
  | _ => decide (25 ≤ voters ∧ daysAfterDecision ≤ 10)

/-- Source: Lei 13/1999 [decreto] art. 26 n.º 2 a) b) c) (vigor 2018-08-14). Body to which the appeal is lodged. -/
def art26Body : Region → AppealBody26
  | .mainland => .electoralAdministrationSGMAI
  | .autonomousRegion => .representativeOfRepublic
  | .abroad => .ambassador

/-- Source: Lei 13/1999 [decreto] art. 26 n.º 1, 3 e 4 (vigor 2018-08-14). Longest span from decision to the Tribunal Constitucional ruling: filing period, 5 days to decide, 5 days to appeal, 10 days for the TC. -/
def art26MaxSpan (r : Region) : Nat :=
  (match r with | .abroad => 30 | _ => 10) + 5 + 5 + 10

/-! ## Art. 27.º — Inscrições dos eleitores -/

/-- Status relevant to art. 27. -/
inductive Status27 where
  | portuguese
  | brazilianWithEqualPoliticalRights
  | otherForeigner
  deriving DecidableEq, Repr

/-- A person as relevant to art. 27. -/
structure Person27 where
  status : Status27
  age : Nat
  residesInPortugal : Bool
  /-- holds a citizen card (Portuguese holding only the old identity card: `false`) -/
  holdsCitizenCard : Bool

/-- How a person enters the roll. -/
inductive Mode27 where
  | automatic
  | promotesOwn
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 27 n.º 1, 2, 4 e 5 (vigor 2020-11-12). Portuguese with citizen card and resident Brazilians with equality status (17+) are registered automatically; Portuguese with only an identity card and resident foreigners (17+) promote their own registration. -/
def art27Mode (p : Person27) : Mode27 :=
  if p.age < 17 then .none else
  match p.status with
  | .portuguese => if p.holdsCitizenCard then .automatic else .promotesOwn
  | .brazilianWithEqualPoliticalRights => if p.residesInPortugal then .automatic else .none
  | .otherForeigner => if p.residesInPortugal then .promotesOwn else .none

/-- Source: Lei 13/1999 [decreto] art. 27 n.º 7 (vigor 2020-11-12). Date on which the registration of an art. 4 citizen becomes inactive: 24 months after the expiry of the last national identity document. -/
def art27InactivationDate (expiry : Date) : Date := ⟨expiry.y + 2, expiry.m, expiry.d⟩

/-- Source: Lei 13/1999 [decreto] art. 27 n.º 7 e 9 (vigor 2020-11-12). Inactive if an art. 4 citizen, 24 months have passed since expiry without revalidation, and no reactivation (new or revalidated card, or voluntary registration). -/
def art27Inactive (art4Citizen : Bool) (expiry now : Date) (reactivated : Bool) : Bool :=
  art4Citizen && decide (art27InactivationDate expiry ≤ now) && !reactivated

/-- Source: Lei 13/1999 [decreto] art. 27 n.º 8 (vigor 2020-11-12). The voter must be notified at the last known address 180 days before the end of the 24 months (notification on or before that day). -/
def art27NotificationTimely (expiry notified : Date) : Bool :=
  decide (notified.toDays + 180 ≤ (art27InactivationDate expiry).toDays)

/-! ## Art. 29.º — Direitos dos partidos políticos e grupos de cidadãos eleitores -/

/-- Source: Lei 13/1999 [decreto] art. 29 n.º 1 c) (vigor 2008-10-26). Copy of the books, if the party or group provides the means and bears the costs. -/
def art29CopyRight (providesMeans bearsCosts : Bool) : Bool := providesMeans && bearsCosts

/-- Source: Lei 13/1999 [decreto] art. 29 n.º 2 (vigor 2008-10-26). Collaborators indicated in the first five business days of the civil year. -/
def art29CollaboratorsTimely (businessDayOfYear : Nat) : Bool :=
  decide (1 ≤ businessDayOfYear ∧ businessDayOfYear ≤ 5)

/-- Source: Lei 13/1999 [decreto] art. 29 n.º 3 (vigor 2008-10-26). Commission decisions on information requests, reclamations and protests within two days. -/
def art29DecisionTimely (daysAfterRequest : Nat) : Bool := decide (daysAfterRequest ≤ 2)

/-! ## Art. 35.º — Inscrição de eleitores com 17 anos -/

/-- Date on which a person born on `b` turns `n`. -/
def turnsOn (b : Date) (n : Nat) : Date := ⟨b.y + n, b.m, b.d⟩

/-- Source: Lei 13/1999 [decreto] art. 35 n.º 1 (vigor 2018-08-14). From 17, with no other impediment, the citizen is in the BDRE provisionally (until 18). -/
def art35Provisional (birth today : Date) (impeded : Bool) : Bool :=
  !impeded && decide (turnsOn birth 17 ≤ today) && decide (today < turnsOn birth 18)

/-- Source: Lei 13/1999 [decreto] art. 35 n.º 2 (vigor 2018-08-14). A citizen registered at 17 appears in the books of a poll if 18 by polling day. -/
def art35InBooks (birth pollDay : Date) (impeded : Bool) : Bool :=
  !impeded && decide (turnsOn birth 18 ≤ pollDay)

/-! ## Art. 51.º — Inscrições múltiplas -/

/-- A registration found in the BDRE. -/
structure Reg51 where
  id : Nat
  /-- registration date, `none` if it cannot be established -/
  date : Option Date
  /-- order of communication to the BDRE (higher = later) -/
  commOrder : Nat

/-- Latest communicated registration (n.º 4). -/
def lastCommunicated : List Reg51 → Option Reg51
  | [] => none
  | r :: rs => match lastCommunicated rs with
    | none => some r
    | some s => if r.commOrder ≥ s.commOrder then some r else some s

/-- Latest date key among registrations with a known date. -/
def maxDateKey (rs : List Reg51) : Nat :=
  rs.foldl (fun acc r => match r.date with | some d => max acc d.key | none => acc) 0

/-- Source: Lei 13/1999 [decreto] art. 51 n.º 1, 2, 3 e 4 (vigor 2008-10-26). Surviving registration: the most recent; if several share the latest date, the holder's option within 20 days, else the DGAI's reasoned choice; if the most recent cannot be established, the last communicated to the BDRE. -/
def art51Survivor (rs : List Reg51) (holderChoice : Option Nat) (daysToAnswer : Nat) (dgaiChoice : Nat) :
    Option Nat :=
  if rs.any (fun r => r.date.isNone) then (lastCommunicated rs).map (·.id)
  else
    let top := rs.filter (fun r => r.date.map (·.key) == some (maxDateKey rs))
    match top with
    | [] => none
    | [r] => some r.id
    | _ =>
      match holderChoice with
      | some c => if daysToAnswer ≤ 20 && top.any (·.id == c) then some c else some dgaiChoice
      | none => some dgaiChoice

/-! ## Arts. 57.º-59.º — Exposição, cópias e inalterabilidade -/

/-- Source: Lei 13/1999 [decreto] art. 57 n.º 1 (vigor 2008-10-26). DGAI makes the lists of changes available by the 44th day before the poll. -/
def art57ListsTimely (d : DaysBefore) : Bool := decide (44 ≤ d)

/-- Source: Lei 13/1999 [decreto] art. 57 n.º 3 (vigor 2008-10-26). The lists are displayed between the 39th and the 34th day before the poll. -/
def art57OnDisplay (d : DaysBefore) : Bool := decide (34 ≤ d ∧ d ≤ 39)

/-- Source: Lei 13/1999 [decreto] art. 58 n.º 1 (vigor 2020-11-12). Rectifications communicated to the BDRE within five days after the reclamation and appeal periods are exhausted. -/
def art58RectificationTimely (daysAfterExhaustion : Nat) : Bool := decide (daysAfterExhaustion ≤ 5)

/-- Source: Lei 13/1999 [decreto] art. 58 n.º 3 (vigor 2020-11-12). Where books cannot be printed locally, printing is requested from the DGAI by the 44th day before the poll. -/
def art58PrintRequestTimely (d : DaysBefore) : Bool := decide (44 ≤ d)

/-- Source: Lei 13/1999 [decreto] art. 59 (vigor 1900-01-01). The books cannot be altered in the 15 days before any poll. -/
def art59Frozen (d : DaysBefore) : Bool := decide (d ≤ 15)

/-! ## Arts. 60.º-65.º — Reclamações e recursos -/

/-- Source: Lei 13/1999 [decreto] art. 60 n.º 1 (vigor 2008-10-26). Any voter or party may lodge a written reclamation during display. -/
def art60ReclamationAdmissible (d : DaysBefore) (written : Bool) : Bool := art57OnDisplay d && written

/-- Source: Lei 13/1999 [decreto] art. 60 n.º 2 (vigor 2008-10-26). The voter whose registration is challenged may answer within two days. -/
def art60AnswerTimely (daysAfterNotice : Nat) : Bool := decide (daysAfterNotice ≤ 2)

/-- Source: Lei 13/1999 [decreto] art. 60 n.º 3 (vigor 2008-10-26). DGAI decides in the two days following presentation. -/
def art60DecisionDay (lodged : DaysBefore) : DaysBefore := lodged - 2

/-- Source: Lei 13/1999 [decreto] art. 62 (vigor 2008-10-26). Appeal within five days of the posting of the DGAI decision or of the comarca court decision. -/
def art62LastFilingDay (decision : DaysBefore) : DaysBefore := decision - 5

/-- Source: Lei 13/1999 [decreto] art. 64 n.º 2 e 3 (vigor 2008-10-26). DGAI, the challenged voter and parties or groups with seats in local bodies may answer within two days of notification. -/
def art64AnswerTimely (daysAfterNotice : Nat) : Bool := decide (daysAfterNotice ≤ 2)

/-- Source: Lei 13/1999 [decreto] art. 65 n.º 1 (vigor 2008-10-26). The court decides within four days of the filing. -/
def art65DecisionDay (filed : DaysBefore) : DaysBefore := filed - 4

/-- Source: Lei 13/1999 [decreto] art. 65 n.º 3 (vigor 2008-10-26). A decision changing the book is communicated to the DGAI within one day. -/
def art65CommunicationDay (decision : DaysBefore) : DaysBefore := decision - 1

/-- Worst case: reclamation on the last display day, then every maximum period. -/
def chainDgaiDecision : DaysBefore := art60DecisionDay 34
def chainComarcaDecision : DaysBefore := art65DecisionDay (art62LastFilingDay chainDgaiDecision)
def chainTcFiling : DaysBefore := art62LastFilingDay chainComarcaDecision
def chainTcDecision : DaysBefore := art65DecisionDay chainTcFiling

/-! ## Art. 68.º — Certidões -/

/-- Source: Lei 13/1999 [decreto] art. 68 (vigor 1900-01-01). Registration certificates must be issued within three days of the request. -/
def art68Timely (daysAfterRequest : Nat) : Bool := decide (daysAfterRequest ≤ 3)

/-! ## Arts. 80.º-85.º — Penas -/

/-- Source: Lei 13/1999 [decreto] art. 80 (vigor 1900-01-01). Accessory suspension of the political rights of CRP arts. 49, 50, 52 n.º 3, 124 n.º 1 and 207: six months to five years. -/
def art80SuspensionAdmits (months : Nat) : Bool := decide (6 ≤ months ∧ months ≤ 60)

/-- Same day and month `n` years later. -/
def plusYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: Lei 13/1999 [decreto] art. 81 (vigor 1900-01-01). Proceedings are time-barred three
years after the act or one year after knowledge of it, whichever comes first.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def art81Prescribed (act knowledge now : Date) : Bool :=
  decide (plusYears act 3 < now) || decide (plusYears knowledge 1 < now)

/-- Act on 10 March 2022: known on 1 May 2022, the last day is 1 May 2023; known on 1 February
2025, it is 10 March 2025. -/
example :
    art81Prescribed ⟨2022, 3, 10⟩ ⟨2022, 5, 1⟩ ⟨2023, 5, 1⟩ = false ∧
    art81Prescribed ⟨2022, 3, 10⟩ ⟨2022, 5, 1⟩ ⟨2023, 5, 2⟩ = true ∧
    art81Prescribed ⟨2022, 3, 10⟩ ⟨2025, 2, 1⟩ ⟨2025, 3, 10⟩ = false ∧
    art81Prescribed ⟨2022, 3, 10⟩ ⟨2025, 2, 1⟩ ⟨2025, 3, 11⟩ = true := by
  decide

/-- A sentence: months of prison and days of fine (0 = not imposed). -/
structure Sentence where
  prisonMonths : Nat
  fineDays : Nat
  deriving DecidableEq, Repr

/-- "prisão até `m` meses ou multa até `f` dias": exactly one penalty, within its bound. -/
def eitherAdmits (m f : Nat) (s : Sentence) : Bool :=
  (decide (0 < s.prisonMonths ∧ s.prisonMonths ≤ m) && s.fineDays == 0) ||
  (s.prisonMonths == 0 && decide (0 < s.fineDays ∧ s.fineDays ≤ f))

/-- "prisão até `m` meses e multa até `f` dias": both penalties, each within its bound. -/
def bothAdmits (m f : Nat) (s : Sentence) : Bool :=
  decide (0 < s.prisonMonths ∧ s.prisonMonths ≤ m ∧ 0 < s.fineDays ∧ s.fineDays ≤ f)

/-- Conducts of art. 83. -/
inductive Art83Act where
  /-- n.º 1: registering without electoral capacity -/
  | withoutCapacity
  /-- n.º 2: registering in a constituency other than that of the residence on the identity document -/
  | wrongConstituency
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 83 n.º 1 e 2 (vigor 2008-10-26). n.º 1: prison up to 6 months or fine up to 60 days; n.º 2: prison up to 1 year or fine up to 120 days. -/
def art83Admits : Art83Act → Sentence → Bool
  | .withoutCapacity => eitherAdmits 6 60
  | .wrongConstituency => eitherAdmits 12 120

/-- Source: Lei 13/1999 [decreto] art. 84 (vigor 1900-01-01). Inducing by violence, threat or fraud a voter not to register or to register outside the residence constituency. -/
def art84Offence (violenceThreatOrFraud inducedNoRegistration inducedWrongConstituency : Bool) : Bool :=
  violenceThreatOrFraud && (inducedNoRegistration || inducedWrongConstituency)

/-- Source: Lei 13/1999 [decreto] art. 84 (vigor 1900-01-01). Prison up to 2 years or fine up to 240 days. -/
def art84Admits : Sentence → Bool := eitherAdmits 24 240

/-- Source: Lei 13/1999 [decreto] art. 85 (vigor 2008-10-26). Obstructing the detection of multiple registrations: prison up to 2 years and fine up to 240 days (cumulative, as written). -/
def art85Admits : Sentence → Bool := bothAdmits 24 240

/-! ## Theorems -/

/-- Art. 3 n.º 2 and art. 27 n.º 1 agree for nationals holding a citizen card: automatic exactly from 17. -/
theorem art3_art27_agree (age : Nat) (abroad res : Bool) :
    art3AutoRegistered ⟨true, age, abroad⟩ = true ↔
      art27Mode ⟨.portuguese, age, res, true⟩ = .automatic := by
  by_cases h : age < 17 <;> simp [art3AutoRegistered, art27Mode, h] <;> omega

/-- Only Portuguese citizens and Brazilians with equal political rights are ever registered automatically. -/
theorem art27_other_foreigners_never_automatic (p : Person27) (h : p.status = .otherForeigner) :
    art27Mode p ≠ .automatic := by
  simp only [art27Mode, h]
  split <;> (try split) <;> simp

/-- For a referendum convened with less than 60 days' notice, suspension starts later than for an election. -/
theorem art5_referendum_starts_later (c : Nat) (h : c < 60) :
    art5SuspensionStart .referendum c < art5SuspensionStart .election c := by
  show (if c < 60 then c - 1 else 60) < 60
  rw [if_pos h]; omega

/-- For a referendum convened exactly 55 days before, n.º 4 adds no registration day: wherever it applies, registration is already open under n.º 3. -/
theorem art5_n4_redundant_referendum55 (d : Nat) (t : Bool) :
    art5RegistrationOpen .referendum 55 d t = !art5Suspended .referendum 55 d := by
  by_cases h : 55 ≤ d <;> simp [art5RegistrationOpen, art5LateRegistration, art5Suspended, art5SuspensionStart, h]
  omega

/-- Late registrations under art. 5 n.º 4 end (day 55) before the DGAI lists of art. 57 n.º 1 are due (day 44). -/
theorem art5_late_registration_before_lists (c d : Nat) (h : art5LateRegistration c d true = true) :
    art57ListsTimely d = true := by
  unfold art5LateRegistration at h
  unfold art57ListsTimely
  simp at h ⊢
  exact Nat.le_trans (by decide) h.2

/-- Abroad, a citizens' group can never appoint a delegate (art. 22 n.º 1 b)). -/
theorem art22_abroad_no_groups (e : Entity22) (h : e.isParty = false) :
    art22MayAppointDelegate true e = false := by
  simp [art22MayAppointDelegate, h]

/-- Art. 26: any appeal admissible in Portugal would be admissible abroad (fewer voters, longer period). -/
theorem art26_abroad_easier (r : Region) (v k : Nat) (h : art26Admissible r v k = true) :
    art26Admissible .abroad v k = true := by
  cases r <;> simp [art26Admissible] at * <;> omega

/-- A registration with all dates known and a single latest one survives regardless of the holder or the DGAI. -/
theorem art51_unique_latest (a b : Date) (h : a.key < b.key) (c : Option Nat) (n g : Nat) :
    art51Survivor [⟨1, some a, 0⟩, ⟨2, some b, 0⟩] c n g = some 2 := by
  have hm : max a.key b.key = b.key := Nat.max_eq_right (Nat.le_of_lt h)
  have hne : a.key ≠ b.key := by omega
  simp [art51Survivor, maxDateKey, hm, hne]

/-- Comarca level only: the worst-case chain ends (communication to the DGAI) on day 22, before the art. 59 freeze. -/
theorem comarca_chain_fits :
    art65CommunicationDay chainComarcaDecision = 22 ∧ art59Frozen (art65CommunicationDay chainComarcaDecision) = false := by
  decide

/-- Finding that depends on the reading: with both appeal levels and art. 65 n.º 1 applied to each,
the TC can be seized on day 18 and decide on day 14, inside the 15-day freeze of art. 59. If art. 59
also bars the execution of a court decision, a decision in the appellant's favour cannot alter the
books. If it does not, there is no defect. -/
theorem freeze_overtakes_tc_appeal :
    chainTcFiling = 18 ∧ chainTcDecision = 14 ∧ art59Frozen chainTcDecision = true := by
  decide

/-- Whatever deadline governs the TC, only the filing day (18) and the two days after it are outside
the freeze. -/
theorem tc_filing_outside_freeze_iff (k : Nat) :
    art59Frozen (chainTcFiling - k) = false ↔ k < 3 := by
  simp [art59Frozen, chainTcFiling, chainComarcaDecision, chainDgaiDecision, art62LastFilingDay,
    art65DecisionDay, art60DecisionDay]
  omega

/-- Art. 81: whatever the date of knowledge, proceedings are time-barred once three years have
passed since the act. -/
theorem art81_three_year_cap (act knowledge now : Date) (h : plusYears act 3 < now) :
    art81Prescribed act knowledge now = true := by
  simp [art81Prescribed, h]

/-- Art. 83: the n.º 2 frame contains the n.º 1 frame. -/
theorem art83_n2_wider (s : Sentence) (h : art83Admits .withoutCapacity s = true) :
    art83Admits .wrongConstituency s = true := by
  simp [art83Admits, eitherAdmits] at *; omega

/-- Arts. 84 and 85 share the same bounds but art. 85 joins them with "e": the two frames are disjoint, so a fine
alone (admitted under art. 84) is never admitted under art. 85. -/
theorem art85_cumulative_vs_art84 (s : Sentence) :
    ¬ (art84Admits s = true ∧ art85Admits s = true) ∧ art84Admits ⟨0, 240⟩ = true ∧ art85Admits ⟨0, 240⟩ = false := by
  refine ⟨?_, by decide, by decide⟩
  simp [art84Admits, art85Admits, eitherAdmits, bothAdmits]
  omega

end Law.Acts.Lei_13_1999.P011
