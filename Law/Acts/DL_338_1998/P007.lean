import Law.Common

/-!
# DL 338/1998 — APSS, Administração dos Portos de Setúbal e Sesimbra, S. A., batch 007

## Articles formalized
* [decreto] art. 8 (jurisdiction area: Sesimbra meridian band; Setúbal estuary limits in Hayford-Gauss
  coordinates; redefinition needs the three named ministries and the prior art. 11 valuation; water management left
  to INAG / regional environment directorate),
* [decreto] art. 11 (capital altered by mere registration; valuation within 180 days of entry into force unless
  extended by the Finance Minister; valuator designated and result approved by both ministers),
* [decreto] art. 14 (accounts sent to the two ministers ≥ 30 days before the annual AGM; quarterly report of the
  fiscal único),
* [decreto] art. 15 (first AGM within 30 days of entry into force; holdover of the old organs until election),
* [decreto] art. 25 (effects on third parties without registration; registration within 90 days, free of fees;
  later statute amendments: deliberation + escritura + registration),
* [decreto] art. 26 (entry into force 30 days after publication, published 1998-11-03 → 1998-12-03),
* [anexo] art. 7 (AGM triggers incl. a 5 % shareholder request; 3-year mesa; 30-day notice by registered letter
  with agenda; 51 % quorum for elections),
* [anexo] art. 8 (AGM authorisation of real-estate deals and investments above 10 % of capital, n.º 2 g)),
* [anexo] art. 9 (board: president + up to 4 vogais, shared with APL, S. A.; 3-year renewable term; deputy),
* [anexo] art. 14 (weekly meetings, convening, majority quorum, absolute majority of votes cast, casting vote),
* [anexo] art. 15 (fiscal único: ROC or SROC, 3-year term),
* [anexo] art. 17 (≥ 10 % to legal reserve until the legal amount; dividend by majority of votes cast;
  profit sharing ≤ 10 %).

## Modelling choices and readings
* Dates use `Law.Date`. "N dias após" is `addDays d N` (calendar days; no rule on suspension in the text).
  Publication date 1998-11-03 is taken from the DRE header of the act (Diário da República n.º 254/1998).
* Coordinates are kept in Hayford-Gauss centimetres (M = -74532,42 → `-7453242`). Art. 8 n.º 2 a)'s NW line
  "com rumo de 250 gr" is geometry we do not encode; only the meridian/parallel limits are encoded, as necessary
  conditions for membership of the wet zone (`inSetubalInnerWaterBounds`).
* [anexo] art. 7 n.º 1 lists four triggers ("uma vez por ano ..., quando ... e sempre que ..."); read as a
  disjunction: the annual accounts meeting, a ≥ 5 % shareholder request, or a board / fiscal único decision.
* Percentages are compared exactly by cross-multiplication. "exceda ... 10 %" is strict (> 10 %); "pelo menos
  5 %" and "pelo menos 51 %" are ≥.
* [anexo] art. 14 n.º 3: casting vote read as deciding ties only (votes cast = for + against; abstentions are not
  votes cast).
* [anexo] art. 17 n.º 1 a): the reserve floor is min(10 % of the result, shortfall to the legally required amount);
  the required amount is a parameter (not in this act). n.º 2: the ≤ 10 % profit share is of the same positive
  result. Nothing applies to a non-positive result.

## Notes (not findings)
* [decreto] art. 8 n.º 2 a) ends the wet zone in the Alcácer canal at meridian (-49999,00), while b.1) and b.2)
  end the land zone at (-49000,00): the land strip runs 999,00 m further east than the water
  (`alcacer_land_beyond_water`). Probably a typo, but land and water limits can lawfully differ, so it removes
  no rule; noted only.
* b.3) (coordinate system) is drafted as a sub-paragraph of b) though it applies to n.os 1 and 2; drafting slip.
* [anexo] art. 14 n.º 1 extraordinary meetings "mediante solicitação de dois dos restantes membros": with
  [anexo] art. 9 n.º 1 "até quatro vogais" a board with fewer than two vogais can never trigger this route
  (`request_route_needs_two_vogais`); weekly ordinary meetings make it harmless.
* With a two-member board (president + 1 vogal), quorum needs both and the president's casting vote makes his
  position always prevail (`two_member_board_president_decides`). A consequence of the text, not an error.
* [anexo] art. 9 n.º 3 gives no substitute if the president has designated none; encoded as `none` → no deputy.

## Findings
None.

## Left out
[anexo] art. 8 n.º 1 and n.º 2 a)–f), h), i) (competence list without decidable condition); [anexo] art. 14
n.º 4 (minutes); [decreto] art. 14 n.º 1 b) contents ("elementos adequados", judgment).
-/

namespace Law.Acts.DL_338_1998.P007

open Law

/-! ## [decreto] art. 26 — entry into force -/

/-- Source: DL 338/1998 [decreto] art. 26 (vigor 1900-01-01). Publication date of the act (DR n.º 254/1998,
Série I-A, 1998-11-03) — the trigger of art. 26. -/
def publication : Date := ⟨1998, 11, 3⟩

/-- Source: DL 338/1998 [decreto] art. 26 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨1998, 12, 3⟩ := by decide +kernel

/-! ## [decreto] art. 11 — capital and valuation -/

/-- Source: DL 338/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Deadline of the asset valuation: 180 days after
entry into force, plus any extension (days) the Finance Minister considers justified. -/
def valuationDeadline (extensionDays : Nat) : Date := entryIntoForce.addDays (180 + extensionDays)

/-- Source: DL 338/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Timely valuation: concluded by the deadline;
an extension counts only if granted by the Finance Minister. -/
def valuationTimely (concluded : Date) (extensionDays : Nat) (extensionGrantedByFinanceMinister : Bool) : Bool :=
  decide (concluded ≤ valuationDeadline (if extensionGrantedByFinanceMinister then extensionDays else 0))

/-- Source: DL 338/1998 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The valuation is valid when made by an entity
designated by both ministers (Finance; Equipment, Planning and Territory) and its result approved by both. -/
def valuationValid (designatedByFinance designatedByEquipment approvedByFinance approvedByEquipment : Bool) : Bool :=
  designatedByFinance && designatedByEquipment && approvedByFinance && approvedByEquipment

/-- Source: DL 338/1998 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A capital change following the valuation or
the IGF report on the 1997 accounts takes effect with registration alone ("sem outra formalidade"). -/
def capitalChangeEffective (followsValuationOrIGFReport registered : Bool) : Bool :=
  followsValuationOrIGFReport && registered

theorem valuation_deadline_no_extension : valuationDeadline 0 = ⟨1999, 6, 1⟩ := by decide +kernel

/-- Without a ministerial grant the extension is ignored, whatever its length. -/
theorem extension_needs_grant (c : Date) (k : Nat) : valuationTimely c k false = valuationTimely c 0 true := by
  simp [valuationTimely]

/-! ## [decreto] art. 8 — jurisdiction area -/

/-- A point in Hayford-Gauss coordinates, in centimetres (M eastward, P northward). -/
structure HG where
  M : Int
  P : Int
  deriving DecidableEq, Repr

/-- Source: DL 338/1998 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Sesimbra: western meridian (-86000,00). -/
def sesimbraWest : Int := -8600000
/-- Source: DL 338/1998 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Sesimbra: eastern meridian (-84600,00). -/
def sesimbraEast : Int := -8460000

/-- Source: DL 338/1998 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Sesimbra jurisdiction: the public maritime
strip between the two meridians (with its quays and works), or the wet area enclosed by the outer breakwater and
the meridian (-84600,00); `inMaritimePublicStrip` and `insideOuterBreakwater` are factual inputs. -/
def inSesimbraArea (p : HG) (inMaritimePublicStrip insideOuterBreakwater : Bool) : Bool :=
  (inMaritimePublicStrip && decide (sesimbraWest ≤ p.M) && decide (p.M ≤ sesimbraEast)) ||
  (insideOuterBreakwater && decide (p.M ≤ sesimbraEast))

/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Point 1 (M = -74532,42; P = -135300,00). -/
def point1 : HG := ⟨-7453242, -13530000⟩
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Point 2 (M = -67400,00; P = -135300,00). -/
def point2 : HG := ⟨-6740000, -13530000⟩
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Southern closing parallel (-135300,00). -/
def setubalSouthParallel : Int := -13530000
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Outer eastern meridian (-67400,00). -/
def setubalOuterEast : Int := -6740000
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Inner N limit in the Marateca: parallel
(-126000,00). -/
def maratecaParallel : Int := -12600000
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Inner E limit of the wet zone in the
Alcácer do Sal canal: meridian (-49999,00). -/
def alcacerWaterMeridian : Int := -4999900
/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 b.1) (vigor 1900-01-01). E limit of the land zone in the Alcácer
canal: meridian (-49000,00) (same in b.2)). -/
def alcacerLandMeridian : Int := -4900000

/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Necessary bounds for the estuary wet zone:
north of the southern parallel, west of the Alcácer meridian, and, inside the Marateca inlet, south of its
parallel (`inMarateca` is a factual input). The NW line at 250 gr from Outão is not encoded. -/
def inSetubalInnerWaterBounds (p : HG) (inMarateca : Bool) : Bool :=
  decide (setubalSouthParallel ≤ p.P) && decide (p.M ≤ alcacerWaterMeridian) &&
  (!inMarateca || decide (p.P ≤ maratecaParallel))

/-- Source: DL 338/1998 [decreto] art. 8 n.º 2 b.2) (vigor 1900-01-01). Left-bank land zone: from meridian
(-49000,00) round Tróia to meridian (-67400,00), within the legal maximum width (factual input). -/
def inLeftBankLandZone (p : HG) (onLeftBankWithinLegalWidth : Bool) : Bool :=
  onLeftBankWithinLegalWidth && decide (setubalOuterEast ≤ p.M) && decide (p.M ≤ alcacerLandMeridian)

/-- Source: DL 338/1998 [decreto] art. 8 n.º 3 (vigor 1900-01-01). A redefinition of the jurisdiction area is
regular only when articulated among the ministries named (Equipment/Planning/Territory; Agriculture/Rural
Development/Fisheries; Environment — read as all of them) and preceded by the art. 11 valuation. Until then the n.º 1–2 area applies ("até à sua redefinição"). -/
def redefinitionValid (allNamedMinistriesArticulated art11ValuationDone : Bool) : Bool :=
  allNamedMinistriesArticulated && art11ValuationDone

/-- Source: DL 338/1998 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Water management (including quality supervision)
in the APSS area belongs to INAG and the regional environment directorate, not to APSS. -/
inductive WaterAuthority | inagAndDRA | apss deriving DecidableEq, Repr

/-- Source: DL 338/1998 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Competent entity for water management. -/
def waterManagementAuthority : WaterAuthority := .inagAndDRA

/-- The Sesimbra band is 1 400 m wide. -/
theorem sesimbra_band_width : sesimbraEast - sesimbraWest = 140000 := by decide

/-- The seaward closing segment runs west→east from point 1 to point 2 along the southern parallel, 7 132,42 m,
ending exactly on the outer eastern meridian, which is also the end of the b.2) land zone. -/
theorem closing_segment :
    point1.P = setubalSouthParallel ∧ point2.P = setubalSouthParallel ∧ point2.M = setubalOuterEast ∧
    point2.M - point1.M = 713242 := by decide

/-- The land zone in the Alcácer canal ends 999 m east of the wet zone: there are land-zone points east of every
wet-zone point (note, not a finding). -/
theorem alcacer_land_beyond_water :
    alcacerLandMeridian - alcacerWaterMeridian = 99900 ∧
    inLeftBankLandZone ⟨-4950000, -14000000⟩ true = true ∧
    inSetubalInnerWaterBounds ⟨-4950000, -14000000⟩ false = false := by decide

/-! ## [decreto] art. 14 — information to the ministers -/

/-- Source: DL 338/1998 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Management report and accounts (and the other
elements of b)) must reach both ministers at least 30 days before the annual AGM. -/
def accountsSentInTime (sent agm : Date) (sentToFinance sentToEquipment : Bool) : Bool :=
  sentToFinance && sentToEquipment && decide (sent.addDays 30 ≤ agm)

/-- Source: DL 338/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The fiscal único reports quarterly: the number
of reports due after `quarters` complete quarters, and compliance. -/
def fiscalReportsCompliant (quarters reportsSent : Nat) : Bool := decide (quarters ≤ reportsSent)

/-! ## [decreto] art. 15 — first AGM and transition -/

/-- Source: DL 338/1998 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The first AGM meets within 30 days of entry
into force to elect the organs and appoint the remuneration committee. -/
def firstAGMTimely (meeting : Date) : Bool :=
  decide (entryIntoForce ≤ meeting) && decide (meeting ≤ entryIntoForce.addDays 30)

/-- Source: DL 338/1998 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The former board and audit committee of the
APSS keep their powers until the election date of the new organs (`none`: not yet elected). -/
def formerOrgansInOffice (today : Date) (election : Option Date) : Bool :=
  match election with
  | none => true
  | some e => decide (today < e)

theorem firstAGM_last_day : entryIntoForce.addDays 30 = ⟨1999, 1, 2⟩ := by decide +kernel

/-! ## [decreto] art. 25 — statutes and registration -/

/-- Source: DL 338/1998 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The transformation and statutes bind third
parties independently of registration. -/
def effectiveAgainstThirdParties (_registered : Bool) : Bool := true

/-- Source: DL 338/1998 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Registration is due on request within the 90
days after entry into force. -/
def registrationTimely (requested : Date) : Bool := decide (requested ≤ entryIntoForce.addDays 90)

/-- Source: DL 338/1998 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Fees and emoluments for that registration (cents). -/
def registrationFees : Cents := 0

/-- Source: DL 338/1998 [decreto] art. 25 n.º 3 (vigor 1900-01-01). A later statute amendment is fully effective when
deliberated under the statutes, compliant with commercial law and this act, reduced to escritura and registered
(capital changes under art. 11 excepted: see `capitalChangeEffective`). -/
def amendmentEffective (deliberatedPerStatutes compliant escritura registered : Bool) : Bool :=
  deliberatedPerStatutes && compliant && escritura && registered

theorem registration_last_day : entryIntoForce.addDays 90 = ⟨1999, 3, 3⟩ := by decide +kernel

/-- The art. 11 capital change needs strictly less than a general amendment: no escritura. -/
theorem art11_lighter_than_art25 :
    capitalChangeEffective true true = true ∧ amendmentEffective true true false true = false := by decide

/-! ## [anexo] art. 7 — general meeting -/

/-- Source: DL 338/1998 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Shareholders may require a meeting when their
shares are at least 5 % of the capital. -/
def canRequireMeeting (sharesHeld capital : Cents) : Bool := decide (scaled capital 5000 ≤ sharesHeld * 100000)

/-- Source: DL 338/1998 [anexo] art. 7 n.º 1 (vigor 1900-01-01). The AGM meets: annually for the accounts, at the
request of ≥ 5 % shareholders, or whenever the board or the fiscal único deems it necessary. -/
def meetingDue (annualAccounts : Bool) (requestingShares capital : Cents) (shareholderRequest boardDeems fiscalDeems : Bool) :
    Bool :=
  annualAccounts || (shareholderRequest && canRequireMeeting requestingShares capital) || boardDeems || fiscalDeems

/-- Source: DL 338/1998 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Term of the mesa (president and secretary), years. -/
def mesaTermYears : Nat := 3

/-- Source: DL 338/1998 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Valid convocation: at least 30 days ahead, by
registered letter, stating the agenda. -/
def convocationValid (sent meeting : Date) (registeredLetter agendaStated : Bool) : Bool :=
  registeredLetter && agendaStated && decide (sent.addDays 30 ≤ meeting)

/-- Source: DL 338/1998 [anexo] art. 7 n.º 4 (vigor 1900-01-01). An electoral AGM may deliberate only with
shareholders holding at least 51 % of the capital present or represented. -/
def electionQuorum (presentShares capital : Cents) : Bool := decide (scaled capital 51000 ≤ presentShares * 100000)

/-- The 30-day notice and the 30-day sending of the accounts to the ministers ([decreto] art. 14) can be met
on the same day: a convocation valid for a meeting also leaves the accounts deadline open on that day. -/
theorem notice_and_accounts_same_day (sent agm : Date) :
    convocationValid sent agm true true = accountsSentInTime sent agm true true := by
  simp [convocationValid, accountsSentInTime]

/-- The election quorum is monotone in the shares present. -/
theorem electionQuorum_mono (a b c : Cents) (h : a ≤ b) (ha : electionQuorum a c = true) :
    electionQuorum b c = true := by
  simp only [electionQuorum, scaled, decide_eq_true_eq] at *
  unfold Cents at *; omega

/-! ## [anexo] art. 8 — AGM authorisation threshold -/

/-- Source: DL 338/1998 [anexo] art. 8 n.º 2 g) (vigor 1900-01-01). Acquisition or sale of real estate, or an
investment, needs AGM authorisation when its value exceeds 10 % of the share capital. -/
def needsAGMAuthorisation (value capital : Cents) : Bool := decide (scaled capital 10000 < value * 100000)

/-- Exactly 10 % does not need authorisation; one cent more does. -/
theorem agm_threshold_cliff (k : Int) :
    needsAGMAuthorisation k (10 * k) = false ∧ needsAGMAuthorisation (k + 1) (10 * k) = true := by
  simp only [needsAGMAuthorisation, scaled, decide_eq_true_eq, decide_eq_false_iff_not]
  constructor <;> omega

/-! ## [anexo] art. 9 — board composition -/

/-- Source: DL 338/1998 [anexo] art. 9 n.º 1 (vigor 2025-11-14). The board has a president and up to four vogais,
and is common with the Administração do Porto de Lisboa, S. A. (cumulative functions). -/
def boardValid (hasPresident : Bool) (vogais : Nat) (sameBoardAsAPL : Bool) : Bool :=
  hasPresident && decide (vogais ≤ 4) && sameBoardAsAPL

/-- Source: DL 338/1998 [anexo] art. 9 n.º 2 (vigor 2025-11-14). Term of board members, years (renewable). -/
def boardTermYears : Nat := 3

/-- Source: DL 338/1998 [anexo] art. 9 n.º 3 (vigor 2025-11-14). Who replaces the absent president: the vogal he
designated (`none` if no designation: the text gives no fallback). -/
def presidentDeputy (presidentPresent : Bool) (designated : Option Nat) : Option Nat :=
  if presidentPresent then none else designated

/-! ## [anexo] art. 14 — board meetings and voting -/

/-- Source: DL 338/1998 [anexo] art. 14 n.º 1 (vigor 1900-01-01). An extraordinary meeting is properly convened by
the president, on his own initiative or at the request of two of the other members. -/
def extraordinaryConvened (presidentConvenes ownInitiative : Bool) (otherMembersRequesting : Nat) : Bool :=
  presidentConvenes && (ownInitiative || decide (2 ≤ otherMembersRequesting))

/-- Source: DL 338/1998 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Ordinary meetings: one per week. -/
def ordinaryMeetingsPerWeek : Nat := 1

/-- Source: DL 338/1998 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def boardQuorum (members present : Nat) : Bool := decide (members < 2 * present)

/-- Source: DL 338/1998 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Resolution passes with an absolute majority of
votes cast; on a tie the chair (president or substitute) decides. -/
def boardResolutionPasses (members present votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  boardQuorum members present &&
    (decide (votesFor + votesAgainst < 2 * votesFor) || (decide (votesFor = votesAgainst) && chairVotesFor))

/-- The "two other members" route is unreachable with fewer than two vogais. -/
theorem request_route_needs_two_vogais (vogais : Nat) (h : vogais < 2) (r : Nat) (hr : r ≤ vogais) :
    extraordinaryConvened true false r = false := by
  simp [extraordinaryConvened]; omega

/-- Two-member board (president + one vogal): quorum needs both, and when both vote the outcome is always the
president's vote. -/
theorem two_member_board_president_decides (pres vogal : Bool) :
    boardQuorum 2 1 = false ∧
    boardResolutionPasses 2 2 ((if pres then 1 else 0) + (if vogal then 1 else 0))
      ((if pres then 0 else 1) + (if vogal then 0 else 1)) pres = pres := by
  cases pres <;> cases vogal <;> decide

/-! ## [anexo] art. 15 — fiscal único -/

/-- Source: DL 338/1998 [anexo] art. 15 (vigor 1900-01-01). The fiscal único must be a ROC or an SROC, elected by
the AGM, for three years. -/
def fiscalUnicoValid (isROCorSROC electedByAGM : Bool) (termYears : Nat) : Bool :=
  isROCorSROC && electedByAGM && decide (termYears = 3)

/-! ## [anexo] art. 17 — application of results -/

/-- An application of a positive result. -/
structure Allocation where
  legalReserve : Cents
  otherLegal : Cents
  dividend : Cents
  otherPurposes : Cents
  profitSharing : Cents
  deriving Repr

/-- Source: DL 338/1998 [anexo] art. 17 n.º 1 a) (vigor 1900-01-01). Legal-reserve floor met: at least 10 % of the
result, or the whole remaining shortfall to the legally required amount if smaller. -/
def reserveFloorMet (result shortfall reserve : Cents) : Bool :=
  decide (result ≤ 10 * reserve) || decide (shortfall ≤ reserve)

/-- Source: DL 338/1998 [anexo] art. 17 n.º 1 (vigor 1900-01-01) and n.º 2. A valid application of a positive,
approved result: parts non-negative and summing to the result, reserve floor met, dividend voted by a majority of
votes cast, and profit sharing (if any) decided by the AGM and ≤ 10 % of the result. -/
def allocationValid (result shortfall : Cents) (a : Allocation) (dividendVotesFor dividendVotesCast : Nat)
    (sharingDecidedByAGM : Bool) : Bool :=
  decide (0 < result) &&
  decide (0 ≤ a.legalReserve ∧ 0 ≤ a.otherLegal ∧ 0 ≤ a.dividend ∧ 0 ≤ a.otherPurposes ∧ 0 ≤ a.profitSharing) &&
  decide (a.legalReserve + a.otherLegal + a.dividend + a.otherPurposes + a.profitSharing = result) &&
  reserveFloorMet result shortfall a.legalReserve &&
  (decide (a.dividend = 0) || decide (dividendVotesCast < 2 * dividendVotesFor)) &&
  (decide (a.profitSharing = 0) || (sharingDecidedByAGM && decide (10 * a.profitSharing ≤ result)))

/-- The reserve floor and the profit-sharing cap are always jointly satisfiable: 10 % to staff and the remaining
90 % to the reserve is valid for any positive result and any shortfall. -/
theorem floor_and_cap_compatible (r s : Int) (hr : 0 < r) :
    allocationValid r s ⟨r - r / 10, 0, 0, 0, r / 10⟩ 0 0 true = true := by
  have h1 : 0 ≤ r / 10 := by omega
  have h2 : r / 10 ≤ r := by omega
  have h3 : r ≤ 10 * (r - r / 10) := by omega
  have h4 : 10 * (r / 10) ≤ r := by omega
  simp [allocationValid, reserveFloorMet, hr, h1, h2, h3, h4]

/-- Once the legal reserve is complete (shortfall 0), nothing need go to it. -/
theorem reserve_complete_no_floor (r : Cents) : reserveFloorMet r 0 0 = true := by
  simp [reserveFloorMet]

end Law.Acts.DL_338_1998.P007
