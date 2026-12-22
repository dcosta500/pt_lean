import Law.Common

/-!
# Varios batch 1878: DLR 18/98/M (forest-fire prevention, Madeira), DLR 49/2006/A art. 6, DL 25/91 (sociedades
# de desenvolvimento regional), DL 176/95 (life insurance transparency), DL 188/2001 (SILOPOR), DL 72-G/2003
# (BADGE/BFDGE/NOGE), DL 225/2003 art. 10, DL 3/2010 arts. 3-A, 3-B (payment fees)

## Articles formalized
* DLR 18/1998/M arts. 4 (duty to remove cutting residues within 15 days of the end of the cutting), 6 (competent
  authority by type of land; 30-day answer with tacit refusal; presence of one entity for alínea b) burns; 8-16 h
  window), 9 (weather bans: fuel humidity < 12 %, air > 24 ºC, strong wind, any east wind; override of arts. 5-7),
  10 (coima frames by offence and person; negligence/attempt halve the maximum; doubling when a fire results).
* DLR 49/2006/A art. 6 (180-day deadline for the staff tables; start date a parameter).
* DL 25/1991 arts. 7 (beneficiary condition; 60 % participation floor after the third complete year, with renewal
  for cash capital increases; 75 % / 12-year rotation rule; 2.5 × own-funds cap on b)-f) net of convertibles),
  9 (borrowing terms and caps; unused c) headroom added to b)), 11 (prohibited operations; 2-year disposal of
  foreclosed real estate unless the Banco de Portugal authorises), 14 (consultative council composition, 3-year
  terms, at least one ordinary meeting per semester).
* DL 176/1995 arts. 5-A (ICAE qualification; 30-day resolution and renunciation rights; registered-letter
  requirement), 7 (advertising rules), 27 (entry into force: 90 days after 1995-07-26, arts. 7-9, 19, 20, 23 the day
  after).
* DL 188/2001 arts. 1 (dissolution effective 2000-06-19; 7-day registration; liquidation extension), 4 (workers'
  rights; 5-year maintenance of the company agreement), 7-A (transfer; 18-month
  tender deadline), 7-B (5-year maintenance of the company agreement).
* DL 72-G/2003 arts. 2 (scope and the 10 000 l exclusion), 5 (sunsets 2004-12-31 / 2005-12-31), 6 (NOGE detection
  limit 0,2 mg/6 dm²; validated or adequate method), 9 (accessory sanctions up to two years).
* DL 225/2003 art. 10 (accessory sanctions, b)-f) at most two years from the final decision).
* DL 3/2010 arts. 3-A (fee-free thresholds 30 € / 150 € per month / 25 transfers per month; caps 0,2 % and 0,3 %),
  3-B (fee cap 10 % IAS).

Triaged: DL 72-G/2003 art. 10 (competence of ASAE, organisational).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; last day X + N calendar days.
* Temperatures in tenths of ºC, humidity in tenths of a percentage point, times of day in minutes after midnight.
* DLR 18/98/M art. 10 n.º 5 «agravadas até ao dobro»: the maximum is doubled, the minimum unchanged. N.º 4 halves
  the maximum; the minimum is kept. Both may apply together.
* DL 25/1991 art. 7 n.º 3: "terceiro exercício completo posterior à constituição": the first complete financial year
  is an input. N.º 5 «75 % das participações» read by value; holding time counted in whole months (> 144 months).
* DL 3/2010 art. 3-A n.º 1 joins the three limits with «ou». Two readings are encoded: `exemptAny` (literal: free if
  any limit is respected) and `exemptAll` (free only while no limit is exceeded); they differ
  (`art3A_readings_differ`). The fee caps of n.º 2 are applied to whichever operations the chosen reading leaves
  outside n.º 1.
* DL 188/2001: the act has no entry-into-force article in the DB; the entry date is a parameter. DLR 49/2006/A art. 6
  n.º 1 does not say from when the 180 days run: parameter.
* Judgement facts («reconhecida necessidade», «gravidade», method adequacy, danger to people) are `Bool` inputs.

## Findings
* DLR 18/1998/M art. 9 n.º 1 vs art. 10 (depends on the reading): art. 9 provides that «são
  proibidas fogueiras ou queimadas» under the weather conditions listed, «Independentemente do
  previsto nos artigos 5.º a 7.º», but art. 10 sanctions only arts. 3 (n.os 1, 2), 4, 5 and 6. If
  art. 9 is a prohibition apart from art. 5, a burn in November (outside the art. 5 n.º 2 season, so
  no licence is needed) that does not endanger people or property (art. 5 n.º 1) but takes place at
  25 ºC or with an east wind breaches art. 9 and carries no coima under the act
  (`art9_breach_without_coima`). If the conditions of art. 9 are cases of the danger that art. 5
  n.º 1 already forbids («possam pôr em causa a segurança de pessoas e bens»), art. 10 n.º 3
  punishes them and the defect disappears. `breachesArt5` and `burnCoima` encode the first reading,
  with the danger as an input apart from the weather; no definition encodes the second.

## Notes (not findings)
* DL 176/1995 art. 5-A: n.º 7 grants an unconditional 30-day renunciation, so every n.º 6 renunciation is also in
  time under n.º 7 (`art5A_n6_within_n7`); n.º 6 matters only for the full-refund regime.
* DL 72-G/2003 art. 6 limits NOGE components, but art. 5 n.º 1 only permits NOGE until 2004-12-31: after that date
  art. 6 has nothing left to apply to (`art6_moot_after_2004`).
* DL 3/2010 art. 3-A n.º 2 caps only debit-card / immediate-transfer and credit-card operations; other operations
  above the thresholds have no cap in the article.
* DL 188/2001 art. 4 n.º 3 and art. 7-B n.º 2 each keep the SILOPOR company agreement for five years, from
  different concession contracts (art. 7 n.º 1 and art. 7-A n.os 6-7); successive windows, not a conflict.
* DL 25/1991 art. 9 n.º 1 a) and d) refer to limits in the CSC and for commercial companies: parameters.

## Left out
* DLR 18/98/M art. 9 n.º 2: only the source of the weather data.
* DLR 49/2006/A art. 6 n.º 2: with the publication of the diploma of n.º 1 the staff stay in their
  services, «data a partir da qual podem ser afectos a outros serviços e organismos». That date only
  opens a possibility: there is no period to count.
* DL 25/1991 art. 7 n.º 2 (regional policy priorities to be weighed) is a judgement, and n.º 8
  (concentration of risks) refers to the limits of the credit institutions; art. 14 n.os 3 and 5:
  invitations and hearings of the conselho consultivo.
* DL 176/1995 art. 5-A n.os 3-4: information duties whose contents the supervisors set.
* DL 188/2001 art. 1 n.º 3 (law that governs the liquidation) is a reference; art. 7-A n.os 1, 2, 5,
  7 and 8: object, contents and approval of the transfer; art. 7-B n.º 1: the new company «sucede na
  posição da SILOPOR, S. A., nos contratos vigentes a esta afetos», and the workers keep their
  rights, with nothing to compute.
* DL 72-G/2003 art. 9 n.º 2: subsidiary application of the RJCE, a reference.
* DL 3/2010 art. 3-A n.º 3 (proportional and non-discriminatory fees) is a judgement, and n.º 4 a
  definition by reference to Regulamento (UE) 2015/751.
-/

namespace Law.Acts.Varios.P1878
open Law

/-- Calendar months added, day clamped to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` is on or before the last day of a period of `n` days counted from `event`. -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## DLR 18/1998/M -/

/-- Source: DLR 18/1998/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Maximum period (days) to collect, remove,
destroy or transform residues, counted from the end of the cutting. -/
def residuesDays : Nat := 15

/-- Source: DLR 18/1998/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). Whoever cuts, fells or thins trees complies iff
the residues were removed/destroyed/transformed (`handled`) on a day within 15 days of the end of the cutting. -/
def residuesCompliant (endOfCutting : Date) (handledOn : Option Date) : Bool :=
  match handledOn with
  | none => false
  | some d => withinDays endOfCutting d residuesDays

/-- Type of land for DLR 18/98/M art. 6. -/
inductive LandKind | forest | uncultivatedInForest | agriculturalInForest | other
  deriving DecidableEq, Repr

inductive FireAuthority | ifcn | camaraMunicipal
  deriving DecidableEq, Repr

/-- Source: DLR 18/1998/M [corpo] art. 6 n.º 1 (vigor 2026-04-09). Who may authorise an exception to the
1 April-31 October ban: IFCN in forest land and in uncultivated/agricultural land inside forest land, the câmara
elsewhere. -/
def fireAuthority : LandKind → FireAuthority
  | .other => .camaraMunicipal
  | _ => .ifcn

/-- Source: DLR 18/1998/M [corpo] art. 6 n.º 1 b) (vigor 2026-04-09). The câmara may authorise only after its
inspectors verified a «situação de reconhecida necessidade» and after communication to the SRPC. -/
def camaraMayAuthorise (necessityVerified communicatedToSRPC : Bool) : Bool :=
  necessityVerified && communicatedToSRPC

inductive LicenceOutcome | granted | refused | tacitRefusal | pending
  deriving DecidableEq, Repr

/-- Source: DLR 18/1998/M [corpo] art. 6 n.º 2 (vigor 2026-04-09). Answer due within 30 days of the entry of the
request; no communication within the period is a tacit refusal. -/
def licenceOutcome (filed today : Date) (answer : Option (Date × Bool)) : LicenceOutcome :=
  match answer with
  | some (d, ok) =>
    if withinDays filed d 30 then (if ok then .granted else .refused)
    else if withinDays filed today 30 then .pending else .tacitRefusal
  | none => if withinDays filed today 30 then .pending else .tacitRefusal

/-- Source: DLR 18/1998/M [corpo] art. 6 n.º 3 (vigor 2026-04-09). For n.º 1 b) burns the câmara warns the
firemen, the Regional Secretariat and the PSP, and at least one of them must be present. -/
def art6n3Ok (warned : Bool) (firemen secretariat psp : Bool) : Bool :=
  warned && (firemen || secretariat || psp)

/-- Source: DLR 18/1998/M [corpo] art. 6 n.º 4 (vigor 2026-04-09). Licensed burns must take place between 8 and
16 h (minutes after midnight). -/
def licensedHoursOk (startMin endMin : Nat) : Bool :=
  decide (8 * 60 ≤ startMin ∧ startMin ≤ endMin ∧ endMin ≤ 16 * 60)

/-- Weather at the place of the burn. -/
structure Weather where
  fuelHumidityTenths : Int   -- humidity of fine dead fuels, tenths of a percentage point
  airTempTenths : Int        -- tenths of ºC
  strongWind : Bool
  eastWind : Bool            -- any wind from the east quadrant
  deriving Repr

/-- Source: DLR 18/1998/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). Burns are banned when fuel humidity is below
12 %, air temperature above 24 ºC, with strong winds or any east wind. -/
def weatherBan (w : Weather) : Bool :=
  decide (w.fuelHumidityTenths < 120) || decide (w.airTempTenths > 240) || w.strongWind || w.eastWind

/-- Source: DLR 18/1998/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Burns banned between 1 April and 31 October. -/
def inBanSeason (d : Date) : Bool := decide (4 ≤ d.m ∧ d.m ≤ 10)

/-- Source: DLR 18/1998/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). A burn is lawful iff it is not dangerous
(art. 5 n.º 1), is outside the season or licensed under art. 6, and no art. 9 weather condition holds
(«independentemente do previsto nos artigos 5.º a 7.º»). -/
def burnLawful (d : Date) (dangerous licensed : Bool) (w : Weather) : Bool :=
  !dangerous && (!inBanSeason d || licensed) && !weatherBan w

/-- An art. 6 licence never overrides the weather ban. -/
theorem licence_does_not_override_weather (d : Date) (dg : Bool) (w : Weather) (h : weatherBan w = true) :
    burnLawful d dg true w = false := by
  simp [burnLawful, h]

/-- Offences of DLR 18/98/M art. 10. -/
inductive Offence | cleaning | residues | fires
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DLR 18/1998/M [corpo] art. 10 n.os 1-3 (vigor 2026-04-09). Coima frames: art. 3 n.os 1-2: 150-2 500 €
(individuals), 300-25 000 € (legal persons); art. 4 and arts. 5-6: 150-3 000 € / 500-30 000 €. -/
def baseFrame : Offence → (legalPerson : Bool) → Frame
  | .cleaning, false => ⟨15000, 250000⟩
  | .cleaning, true => ⟨30000, 2500000⟩
  | .residues, false => ⟨15000, 300000⟩
  | .residues, true => ⟨50000, 3000000⟩
  | .fires, false => ⟨15000, 300000⟩
  | .fires, true => ⟨50000, 3000000⟩

/-- Source: DLR 18/1998/M [corpo] art. 10 n.os 4-5 (vigor 2026-04-09). Negligence or attempt: maximum halved;
a fire resulting from the offence: coima raised up to double (maximum doubled). -/
def frame (o : Offence) (legalPerson negligentOrAttempt fireResulted : Bool) : Frame :=
  let b := baseFrame o legalPerson
  let mx := if negligentOrAttempt then b.max / 2 else b.max
  ⟨b.min, if fireResulted then 2 * mx else mx⟩

/-- Every frame, in every combination, is non-empty (the halved maximum stays above the minimum). -/
theorem frames_nonempty (o : Offence) (lp n f : Bool) : (frame o lp n f).min ≤ (frame o lp n f).max := by
  cases o <;> cases lp <;> cases n <;> cases f <;> decide

/-- Negligence plus a resulting fire brings the maximum back exactly to the base maximum. -/
theorem negligent_fire_equals_base (o : Offence) (lp : Bool) :
    (frame o lp true true).max = (baseFrame o lp).max := by
  cases o <;> cases lp <;> decide

/-- A concrete burn conduct, with the provisions it breaches. -/
structure BurnConduct where
  date : Date
  dangerous : Bool
  licensed : Bool
  weather : Weather

/-- Breach of art. 5 (n.º 1 danger, n.º 2 season without art. 6 licence). -/
def breachesArt5 (c : BurnConduct) : Bool := c.dangerous || (inBanSeason c.date && !c.licensed)

/-- Source: DLR 18/1998/M [corpo] art. 10 n.º 3 (vigor 2026-04-09). Coima frame for a burn: only breaches of arts. 5
and 6 are sanctioned; nothing in art. 10 covers art. 9. -/
def burnCoima (c : BurnConduct) (legalPerson : Bool) : Option Frame :=
  if breachesArt5 c then some (frame .fires legalPerson false false) else none

/-- Finding (depends on the reading): if art. 9 is a prohibition apart from art. 5, a non-dangerous
November burn at 25 ºC is unlawful under art. 9 but carries no coima. If its conditions are cases of
the danger of art. 5 n.º 1, the coima is that of art. 10 n.º 3. -/
theorem art9_breach_without_coima :
    let c : BurnConduct := ⟨⟨2025, 11, 10⟩, false, false, ⟨300, 250, false, false⟩⟩
    burnLawful c.date c.dangerous c.licensed c.weather = false ∧ burnCoima c false = none := by
  decide

/-! ## DLR 49/2006/A -/

/-- Source: DLR 49/2006/A [corpo] art. 6 n.º 1 (vigor 1900-01-01). The staff tables of art. 2 n.º 1 must be drawn
up within at most 180 days of `start` (start not stated in the article: parameter). -/
def staffTablesInTime (start done : Date) : Bool := withinDays start done 180

/-! ## DL 25/1991 (SDR) -/

/-- Source: DL 25/1991 [corpo] art. 7 n.º 1 (vigor 1994-10-12). Active operations are open only to beneficiaries
with seat, main establishment or relevant activity in the SDR's area; c) credit to liberal professionals only for
installation or equipment, in specialities of marked regional interest. -/
def beneficiaryEligible (seatInArea mainEstInArea activityInArea : Bool) : Bool :=
  seatInArea || mainEstInArea || activityInArea

/-- Source: DL 25/1991 [corpo] art. 7 n.º 3 (vigor 1994-10-12). Deadline year for the 60 % floor: end of the third
complete financial year after constitution (`firstComplete` = first complete year). -/
def floorDeadlineYear (firstComplete : Nat) : Nat := firstComplete + 2

/-- Source: DL 25/1991 [corpo] art. 7 n.os 3-4 (vigor 1994-10-12). From the deadline year on, participations plus
bonds convertible within one year must be at least 60 % of own funds, excluding cash capital increases still within
their renewed window (until the end of the second following year). -/
def floorMet (year firstComplete : Nat) (ownFunds pendingCashIncrease invested : Cents) : Bool :=
  if year < floorDeadlineYear firstComplete then true
  else decide (100 * invested ≥ 60 * (ownFunds - pendingCashIncrease))

/-- Source: DL 25/1991 [corpo] art. 7 n.º 4 (vigor 1994-10-12). A cash capital increase in year `i` is outside the
floor until the end of year `i + 2`. -/
def increasePending (increaseYear year : Nat) : Bool := decide (year < increaseYear + 2)

/-- A participation held by an SDR: value and months held (consecutively or not). -/
structure Holding where
  value : Cents
  monthsHeld : Nat

/-- Source: DL 25/1991 [corpo] art. 7 n.º 5 (vigor 1994-10-12). At least 75 % of participations (by value) must
not have been held for more than 12 years. -/
def rotationOk (hs : List Holding) : Bool :=
  let total : Int := (hs.map (·.value)).foldl (· + ·) 0
  let old : Int := ((hs.filter (fun h => decide (h.monthsHeld > 144))).map (·.value)).foldl (· + ·) 0
  decide (100 * old ≤ 25 * total)

/-- Balances of art. 7 n.º 1 operations b)-f). -/
structure ActiveBalances where
  credit : Cents          -- b)
  liberalCredit : Cents   -- c)
  acquiredCredit : Cents  -- d)
  guarantees : Cents      -- e)
  bonds : Cents           -- f), including convertibles
  convertibles : Cents    -- part of f) that is convertible bonds

/-- Source: DL 25/1991 [corpo] art. 7 n.os 6-7 (vigor 1994-10-12). The balance of b)-f), net of convertible bonds,
may not exceed 2.5 times own funds. -/
def activeCapOk (b : ActiveBalances) (ownFunds : Cents) : Bool :=
  decide (2 * (b.credit + b.liberalCredit + b.acquiredCredit + b.guarantees + b.bonds - b.convertibles)
    ≤ 5 * ownFunds)

/-- Source: DL 25/1991 [corpo] art. 9 n.º 1 (vigor 1994-10-12). Term conditions: bonds and term financing at least
two years (24 months); current-account credit less than two years. -/
def bondTermOk (months : Nat) : Bool := decide (months ≥ 24)
/-- Source: DL 25/1991 [corpo] art. 9 n.º 1 c) (vigor 1994-10-12). Current-account credit: term below two years. -/
def currentAccountTermOk (months : Nat) : Bool := decide (months < 24)

/-- Source: DL 25/1991 [corpo] art. 9 n.os 1 b), c) and 2 (vigor 1994-10-12). Financing b) up to twice own funds,
plus the unused part of the c) limit; current-account credit c) up to 15 % of own funds. -/
def borrowingOk (ownFunds financing currentAccount : Cents) : Bool :=
  decide (0 ≤ currentAccount ∧ 100 * currentAccount ≤ 15 * ownFunds ∧
    100 * financing ≤ 200 * ownFunds + (15 * ownFunds - 100 * currentAccount))

/-- The combined b) + c) borrowing never exceeds 215 % of own funds, and b) alone can reach it. -/
theorem borrowing_combined_cap (fp f c : Cents) (h : borrowingOk fp f c = true) : 100 * (f + c) ≤ 215 * fp := by
  simp [borrowingOk] at h; unfold Cents at *; omega

theorem financing_alone_reaches_215 : borrowingOk 100 215 0 = true := by decide

/-- Source: DL 25/1991 [corpo] art. 11 a), b) (vigor 1994-10-12). Prohibited counterparties: credit institutions,
financial companies and real-estate companies, except agricultural, tourist, forest or hunting exploitation. -/
inductive Counterparty | creditInstitution | financialCompany | realEstate (exceptedExploitation : Bool) | other
  deriving DecidableEq, Repr

/-- Source: DL 25/1991 [corpo] art. 11 b) (vigor 1994-10-12). Participation, credit or guarantees to the
counterparty are prohibited. -/
def counterpartyBarred : Counterparty → Bool
  | .creditInstitution => true
  | .financialCompany => true
  | .realEstate excepted => !excepted
  | .other => false

/-- Source: DL 25/1991 [corpo] art. 11 c) (vigor 1994-10-12). Real estate beyond the SDR's premises is allowed only
when received in satisfaction of a debt, and must then be sold within two years unless the Banco de Portugal, in
exceptional cases, authorises longer. -/
def realEstateOk (forPremises fromDebtRecovery : Bool) (acquired today : Date) (bdpExtension : Bool) : Bool :=
  forPremises || (fromDebtRecovery && (bdpExtension || decide (today ≤ addMonths acquired 24)))

/-- Source: DL 25/1991 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Consultative council members: chairs of the board,
of the general meeting and of the audit board, the planning ministry's representative (or the regional
government's, when the seat is in an autonomous region), and the local authorities' representative. -/
def councilMembers (seatInAutonomousRegion : Bool) : List String :=
  ["presidente CA", "presidente mesa AG", "presidente conselho fiscal",
   if seatInAutonomousRegion then "representante governo regional" else "representante MPAT",
   "representante autarquias"]

/-- Source: DL 25/1991 [corpo] art. 14 n.os 2, 4 (vigor 1900-01-01). Members d), e) serve renewable 3-year terms;
at least one ordinary meeting per semester (so at least two per year). -/
def memberTermYears : Nat := 3
/-- Source: DL 25/1991 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Ordinary meetings held in a semester are enough. -/
def meetingsOk (ordinaryInSemester : Nat) : Bool := decide (ordinaryInSemester ≥ 1)

theorem council_has_five (s : Bool) : (councilMembers s).length = 5 := by cases s <;> rfl

/-! ## DL 176/1995 -/

/-- Source: DL 176/1995 [corpo] art. 5-A n.os 1-2 (vigor 2007-11-01). Unit-linked insurance is ICAE; other life
contracts may be qualified by an ISP rule. -/
def isICAE (unitLinked qualifiedByISP : Bool) : Bool := unitLinked || qualifiedByISP

/-- Source: DL 176/1995 [corpo] art. 5-A n.º 8 (vigor 2007-11-01). Resolution/renunciation is effective only if sent
by registered letter to the insurer's seat or branch. -/
def noticeEffective (registeredLetter toSeatOrBranch : Bool) : Bool := registeredLetter && toSeatOrBranch

inductive ExitRegime | fullRefund | art183 | none
  deriving DecidableEq, Repr

/-- Source: DL 176/1995 [corpo] art. 5-A n.os 5-7 (vigor 2007-11-01). Exit within 30 days of receipt of the policy:
full refund if the proposal lacks the prospectus mention (n.º 5) or the conditions do not match the information
(n.º 6); otherwise renunciation under the art. 183 regime (n.º 7). -/
def exitRegime (icae : Bool) (policyReceived sent : Date) (registered toSeat : Bool)
    (mentionMissing nonConforming : Bool) : ExitRegime :=
  if !icae || !noticeEffective registered toSeat || !withinDays policyReceived sent 30 then .none
  else if mentionMissing || nonConforming then .fullRefund else .art183

/-- An in-time n.º 6 renunciation is always also within the n.º 7 window; n.º 6 only changes the refund. -/
theorem art5A_n6_within_n7 (r s : Date) (reg ts mm : Bool) :
    exitRegime true r s reg ts mm true ≠ .none → exitRegime true r s reg ts mm false ≠ .none := by
  unfold exitRegime; cases reg <;> cases ts <;> cases mm <;> simp [noticeEffective] <;> split <;> simp_all

/-- Source: DL 176/1995 [corpo] art. 7 (vigor 1900-01-01). Advertising complies iff: a mentioned profit-sharing
rate comes with its base (n.º 1); quantified future results carry a highlighted «exemplo» (n.º 2); unit-linked
material states that sums vary and that a minimum capital may not be guaranteed (n.º 3). -/
def advertOk (mentionsRate showsBase quantifiesFuture exampleHighlighted unitLinked variabilityStated : Bool) :
    Bool :=
  (!mentionsRate || showsBase) && (!quantifiesFuture || exampleHighlighted) && (!unitLinked || variabilityStated)

/-- Source: DL 176/1995 [corpo] art. 27 (vigor 1900-01-01). Publication date (from the DR header) 1995-07-26; the act
enters into force 90 days later; arts. 7-9, 19, 20, 23 on the day after publication. -/
def dl176Publication : Date := ⟨1995, 7, 26⟩

/-- Source: DL 176/1995 [corpo] art. 27 (vigor 1900-01-01). Entry into force of article `art` (as a label). -/
def dl176EntryIntoForce (art : Nat) : Date :=
  if art ∈ [7, 8, 9, 19, 20, 23] then Date.addDays dl176Publication 1 else Date.addDays dl176Publication 90

/-- Source: DL 176/1995 [corpo] art. 27 (vigor 1900-01-01). The act applies to contracts concluded or renewed from
its entry into force. -/
def dl176AppliesToContract (art : Nat) (concludedOrRenewed : Date) : Bool :=
  decide (dl176EntryIntoForce art ≤ concludedOrRenewed)

example : dl176EntryIntoForce 1 = ⟨1995, 10, 24⟩ := by decide +kernel
example : dl176EntryIntoForce 7 = ⟨1995, 7, 27⟩ := by decide +kernel

/-! ## DL 188/2001 (SILOPOR) -/

/-- Source: DL 188/2001 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Dissolution effective (retroactively) on
2000-06-19. -/
def silopordDissolution : Date := ⟨2000, 6, 19⟩

/-- Source: DL 188/2001 [corpo] art. 1 n.º 2 (vigor 1900-01-01). No public deed; registration requested within 7 days
of the act's entry into force (parameter). -/
def registrationInTime (entryIntoForce requested : Date) : Bool := withinDays entryIntoForce requested 7

/-- Source: DL 188/2001 [corpo] art. 1 n.º 4 (vigor 1900-01-01). The general meeting may extend liquidation beyond
the CSC art. 150 term only as far as needed to finish the operations (including the concession). -/
def extensionValid (gmResolution neededForCompletion : Bool) : Bool := gmResolution && neededForCompletion

/-- Source: DL 188/2001 [corpo] art. 4 n.os 1-3 (vigor 2003-02-17). Workers keep their rights during liquidation;
the company agreement stays in force for five years from the concession contract. -/
def agreementInForceArt4 (concessionSigned today : Date) : Bool :=
  decide (concessionSigned ≤ today ∧ today < addMonths concessionSigned 60)

/-- Source: DL 188/2001 [corpo] art. 7-A n.º 6 (vigor 2025-03-19). APL must launch the international public tender
for the new company's capital within one year and six months after the transfer. -/
def tenderInTime (transfer launched : Date) : Bool := decide (launched ≤ addMonths transfer 18)

/-- Source: DL 188/2001 [corpo] art. 7-A n.os 3-4 (vigor 2025-03-19). Consideration is fixed from the ROC valuation of
the activity and the valuation of non-concession assets, both confirmed by the DGTF; APL takes over the debt. -/
def considerationValid (rocAgreed dgtfConfirmedA assetsAgreed dgtfConfirmedB : Bool) : Bool :=
  rocAgreed && dgtfConfirmedA && assetsAgreed && dgtfConfirmedB

/-- Source: DL 188/2001 [corpo] art. 7-B n.º 2 (vigor 2025-03-19). The company agreement stays in force for five
years from the concession contract of art. 7-A n.os 6-7. -/
def agreementInForceArt7B (concessionSigned today : Date) : Bool := agreementInForceArt4 concessionSigned today

/-! ## DL 72-G/2003 -/

inductive Substance | badge | bfdge | noge
  deriving DecidableEq, Repr

inductive Material | plastic | coated | adhesive
  deriving DecidableEq, Repr

/-- Source: DL 72-G/2003 [decreto] art. 2 n.os 1-3 (vigor 1900-01-01). The act applies to finished plastic, coated
or adhesive materials in contact with food made from BADGE/BFDGE/NOGE, except containers/tanks over 10 000 l (and
their pipes) with «revestimentos resistentes». -/
def inScope (foodContact containsSubstance : Bool) (capacityL : Nat) (resistantCoating : Bool) : Bool :=
  foodContact && containsSubstance && !(decide (capacityL > 10000) && resistantCoating)

/-- Source: DL 72-G/2003 [decreto] art. 5 (vigor 1900-01-01). Use/presence permitted until 2004-12-31 (BFDGE, NOGE)
and 2005-12-31 (BADGE). -/
def permittedUntil : Substance → Date
  | .badge => ⟨2005, 12, 31⟩
  | _ => ⟨2004, 12, 31⟩

def permitted (s : Substance) (d : Date) : Bool := decide (d ≤ permittedUntil s)

/-- Source: DL 72-G/2003 [decreto] art. 6 n.os 1-3 (vigor 1900-01-01). NOGE components (>2 aromatic rings, ≥1 epoxy;
chlorohydrin derivatives < 1000 Da) must not be detectable at 0,2 mg/6 dm² (= 200 µg/6 dm²), using a validated
method or, if none exists, one with adequate performance. -/
def nogeOk (measuredUgPer6dm2 : Nat) (validatedMethod validatedExists adequateMethod : Bool) : Bool :=
  decide (measuredUgPer6dm2 < 200) && (validatedMethod || (!validatedExists && adequateMethod))

/-- After 2004 NOGE may not be used at all, so the art. 6 limit no longer has an object. -/
theorem art6_moot_after_2004 (d : Date) (h : (⟨2004, 12, 31⟩ : Date) < d) : permitted .noge d = false := by
  have hk : (⟨2004, 12, 31⟩ : Date).key < d.key := h
  unfold permitted permittedUntil
  simp only [decide_eq_false_iff_not]
  show ¬ (d.key ≤ (⟨2004, 12, 31⟩ : Date).key)
  simp only [Date.key] at hk ⊢; omega

inductive Accessory72G | lossOfEquipment | activityBan | closure
  deriving DecidableEq, Repr

/-- Source: DL 72-G/2003 [decreto] art. 9 n.º 1 (vigor 2021-07-28). Accessory sanctions, alongside the coima and
according to gravity and fault: loss of equipment; activity ban or closure for up to two years (24 months). -/
def accessory72GOk (withCoima justifiedByGravity : Bool) : Accessory72G → Nat → Bool
  | .lossOfEquipment, _ => withCoima && justifiedByGravity
  | _, months => withCoima && justifiedByGravity && decide (months ≤ 24)

/-! ## DL 225/2003 -/

inductive Accessory225 | lossOfObjects | professionBan | subsidyLoss | fairsBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 225/2003 [decreto] art. 10 n.os 1-2 (vigor 1900-01-01). Accessory sanctions cumulative with the coima;
b) to f) last at most two years from the final conviction; a) has no duration. -/
def accessory225Ok (withCoima : Bool) (s : Accessory225) (months : Nat) : Bool :=
  withCoima && (s == .lossOfObjects || decide (months ≤ 24))

/-- Source: DL 225/2003 [decreto] art. 10 n.º 2 (vigor 1900-01-01). End of a b)-f) sanction of `months` from the date
of trânsito em julgado. -/
def accessory225End (finalDecision : Date) (months : Nat) : Date := addMonths finalDecision months

/-! ## DL 3/2010 -/

/-- Monthly usage of a third-party payment app, including the current operation. -/
structure AppUsage where
  amount : Cents          -- this operation
  monthTransferred : Cents
  monthTransfers : Nat

/-- Source: DL 3/2010 [corpo] art. 3-A n.º 1 (vigor 2024-10-21). Literal reading of «ou»: no fee if any one of the
limits (30 €/operation, 150 €/month, 25 transfers/month) is respected. -/
def exemptAny (u : AppUsage) : Bool :=
  decide (u.amount ≤ 3000) || decide (u.monthTransferred ≤ 15000) || decide (u.monthTransfers ≤ 25)

/-- Source: DL 3/2010 [corpo] art. 3-A n.º 1 (vigor 2024-10-21). Cumulative reading: no fee only while none of the
three limits is exceeded. -/
def exemptAll (u : AppUsage) : Bool :=
  decide (u.amount ≤ 3000) && decide (u.monthTransferred ≤ 15000) && decide (u.monthTransfers ≤ 25)

theorem art3A_readings_differ :
    exemptAny ⟨1000, 20000, 30⟩ = true ∧ exemptAll ⟨1000, 20000, 30⟩ = false := by decide

theorem exemptAll_implies_any (u : AppUsage) : exemptAll u = true → exemptAny u = true := by
  simp [exemptAll, exemptAny]; omega

inductive Instrument | debitOrInstant | credit | other
  deriving DecidableEq, Repr

/-- Source: DL 3/2010 [corpo] art. 3-A n.º 2 (vigor 2024-10-21). Fee cap above the limits: 0,2 % (debit card or
immediate transfer), 0,3 % (credit card), in milli-percent; no cap stated for other operations. -/
def feeCapRate : Instrument → Option Rate
  | .debitOrInstant => some 200
  | .credit => some 300
  | .other => none

/-- Source: DL 3/2010 [corpo] art. 3-A n.os 1-2 (vigor 2024-10-21). A fee is lawful iff the operation is not exempt
(under the chosen reading) and the fee is within the cap (exact: fee × 100 000 ≤ amount × rate). -/
def feeLawful (exempt : AppUsage → Bool) (u : AppUsage) (i : Instrument) (fee : Cents) : Bool :=
  if fee ≤ 0 then true
  else if exempt u then false
  else match feeCapRate i with
    | some r => decide (fee * 100000 ≤ scaled u.amount r)
    | none => true

/-- The credit-card cap is 1.5 times the debit cap for any amount. -/
theorem credit_cap_above_debit (a : Cents) :
    scaled a 200 * 3 = scaled a 300 * 2 := by unfold scaled; omega

/-- Source: DL 3/2010 [corpo] art. 3-B (vigor 1900-01-01). Fee for heir-qualification procedures on a demand
deposit account: at most 10 % of the IAS (parameter). -/
def heirFeeLawful (ias fee : Cents) : Bool := decide (fee * 100 ≤ ias * 10)

end Law.Acts.Varios.P1878
