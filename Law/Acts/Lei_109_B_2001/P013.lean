import Law.Common

/-!
# Lei 109-B/2001 (Orçamento do Estado para 2002): cativações, property sales, budget changes, local finance,
# social-security transfers, legislative authorizations, ISP, health-product fee, liabilities and EU advances

## Articles formalized
* 2: captive shares (8 % of the LPM, 17 % of the APAD appropriation) and the Minister's release (n.º 3).
* 3: sale of State property (prior authorization, floor of 30 % to the ministry, 25 %/75 % split for Defence,
  100 % for Justice, direct sale only after a deserted auction or to SAGESTAMO subsidiaries, n.º 7 exclusions,
  quarterly report within 30 days).
* 4: the 71 budget-change authorizations as a table of limits (exact amount, ceiling, 10 % of the LPM amount,
  amount effectively transferred, or no amount limit).
* 6: keeping CGA enrolment until 31-12-2001 (two eligibility routes) and the 60-day request period.
* 8: retention of transfers (vencido and exigível debts to listed creditors, 5 % cap for the regions,
  municipalities only under Lei 42/98 art. 8).
* 9: municipal share in State taxes, FFF amount, 2,75 % rate for 2002.
* 14: metropolitan areas (split of 1 995 191 €, quarterly processing by the 15th of the first month).
* 17: 0,2 % retention of the three municipal funds and its destination.
* 24, 25, 28: social-security transfer ceilings (28 n.º 2: additional uncapped share of RMG balances).
* 33 n.º 2 c): permanent-establishment duration thresholds of the authorization (120 / 30 / 120-in-12-months days).
* 39 n.º 6 c), d): natural-gas exemption categories and the 74,82-149,64 € interval for the heating product.
* 52: 180-day authorization period.
* 55: fee of 2 % (cosmetics) / 0,4 % (other health products) on sales volume.
* 59, 60 with 69: assumption of liabilities and settlements, sub-ceilings of art. 60 and the joint
  1 444 000 000 € ceiling of art. 69.
* 61: ceilings on EU-fund advances (900 M€ / 300 M€, compensation, 240 M€ FSE), regularization by end of 2003.

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentage caps compared exactly by cross-multiplication.
* Entry into force: art. 86, 1-1-2002. Periods with no stated trigger (6 n.º 3 is "a contar da data de entrada em
  vigor"; 52 has none) are counted in calendar days from 1-1-2002, day of entry excluded.
* 3 n.º 8/9 are read as special regimes applying instead of the 30 % floor of n.º 1; `specialRegimes_meet_floor`
  shows they never give the ministry less than the floor, so there is no conflict.
* 4: "até ao montante de" is ≤; "uma verba de"/"a verba de" (items 10, 27, 62, 71) is an exact amount.
* 6 n.º 2 is read as an alternative route (member of the same gabinetes whose retirement event falls in the window),
  not requiring being in office on the entry into force of Lei 169/99. The faculty of n.º 1 ends on 31-12-2001,
  before this law entered into force (1-1-2002): it operates retroactively, through the request of n.º 3.
  `faculty_ends_before_entry` records this; it is intended regularization, not a finding.
* 8 n.º 2: the annual transfer under Lei 13/98 art. 30 is a parameter (that act was not read).
* 39 n.º 6 d): the unit of the 74,82 / 149,64 € values is not stated in the text; they are kept as euro amounts.
  The intervals of n.º 2-4 are a table missing from the DB ("ver tabela no documento original") and are not encoded.
* 61 n.º 4: "compensação entre si" is read as pooling the two ceilings of n.º 3 when authorized
  (`compensation_widens`). N.º 5 says "número anterior" but means the limits of n.º 3 (drafting slip, no effect).
* 52: "l80 dias" in the DB is read as 180 (OCR artefact).

## Findings
None.

## Left out
2 n.º 3 degree of release (discretionary), 3 n.º 2 option-right procedure and n.º 3/4/6 (despachos, Despacho
Normativo 27-A/2001, DGP valuation), 4 items' purposes, 9 per-municipality amounts (mapa X, not in the text),
33 n.º 1 and n.º 2 a), b), d)-h) (direction of the authorization without a decidable rule), 39 n.º 1-5 and 6 a), b),
55 n.º 1 b), c) and n.º 2 (remissions), 60 a)-g), j) beyond the date conditions.
-/

namespace Law.Acts.Lei_109_B_2001.P013

open Law

/-- Source: Lei 109-B/2001 [decreto] art. 86 (vigor 1900-01-01). Entry into force: 1 January 2002. -/
def entryIntoForce : Date := ⟨2002, 1, 1⟩

/-! ## Article 2 — cativações -/

/-- Appropriations made captive by art. 2. -/
inductive CaptiveLine | lpm | apad
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 2 n.º 1 e 2 (vigor 1900-01-01). Captive share (milli-percent):
8 % of the Lei de Programação Militar appropriation, 17 % of the APAD appropriation. -/
def captiveRate : CaptiveLine → Rate
  | .lpm => 8000
  | .apad => 17000

/-- Source: Lei 109-B/2001 [decreto] art. 2 n.º 1-3 (vigor 1900-01-01). Amount usable (units of 10⁻⁵ cent):
total minus the captive part, plus what the Minister of Finance releases (at most the captive part). -/
def usable (l : CaptiveLine) (total released : Cents) : Int :=
  total * 100000 - scaled total (captiveRate l) + max 0 (min released (scaled total (captiveRate l)))

theorem usable_le_total (l : CaptiveLine) (t r : Int) (ht : 0 ≤ t) :
    usable l t r ≤ t * 100000 := by
  cases l <;> simp [usable, scaled, captiveRate] <;> omega

/-! ## Article 3 — sale of State property -/

/-- Regime applicable to the proceeds of a sale. -/
inductive SaleRegime | general | defence | justice
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 3 n.º 1, 8 e 9 (vigor 1900-01-01). Minimum share (milli-percent)
of the proceeds going to the ministry/services concerned: ≥ 30 % in general, 75 % (remainder after 25 % State
revenue) for Defence property, 100 % (IGFPJ) for Justice property. -/
def ministryMinShare : SaleRegime → Rate
  | .general => 30000
  | .defence => 75000
  | .justice => 100000

/-- Source: Lei 109-B/2001 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A distribution of proceeds is lawful when
the share to the ministry is at least the minimum of its regime (Defence and Justice: exactly as fixed). -/
def distributionOk (r : SaleRegime) (proceeds toMinistry : Cents) : Bool :=
  match r with
  | .general => decide (toMinistry * 100000 ≥ scaled proceeds 30000) && decide (toMinistry ≤ proceeds)
  | _ => decide (toMinistry * 100000 = scaled proceeds (ministryMinShare r))

theorem specialRegimes_meet_floor (r : SaleRegime) : ministryMinShare r ≥ ministryMinShare .general := by
  cases r <;> decide

/-- Source: Lei 109-B/2001 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Cases excluded from n.º 1-6. -/
inductive Excluded | ssPropertyArt27 | igfcssFEFSS | securitization | bancoDeTerras
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 3 n.º 1, 4, 5, 7 e 10 (vigor 1900-01-01). Whether a sale by the
chosen procedure is lawful: excluded assets (n.º 7) are outside the article; sales to SAGESTAMO subsidiaries may be
by direct award without formalities (n.º 10); otherwise prior Finance authorization is needed, and direct award only
after a deserted public auction and by authorizing despacho (n.º 5). -/
def saleLawful (excluded : Option Excluded) (toSagestamoSubsidiary financeAuthorized directAward
    auctionDeserted : Bool) : Bool :=
  excluded.isSome || toSagestamoSubsidiary ||
    (financeAuthorized && (!directAward || auctionDeserted))

/-- Source: Lei 109-B/2001 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Deadline of the quarterly report on
sales and acquisitions: 30 days after the end of the quarter `q` (1-4) of year `y`. -/
def reportDeadline (y q : Nat) : Date :=
  let qEnd : Date := match q with
    | 1 => ⟨y, 3, 31⟩ | 2 => ⟨y, 6, 30⟩ | 3 => ⟨y, 9, 30⟩ | _ => ⟨y, 12, 31⟩
  qEnd.addDays 30

example : reportDeadline 2002 1 = ⟨2002, 4, 30⟩ := by decide
example : reportDeadline 2002 4 = ⟨2003, 1, 30⟩ := by decide

/-! ## Article 4 — budget-change authorizations (2002) -/

/-- Kind of amount limit attached to an authorization. -/
inductive Limit
  | exact (c : Cents)          -- "uma verba de"
  | upTo (c : Cents)           -- "até ao montante de"
  | pctOfLpm (r : Rate)        -- n.º 26: 10 % of the amount available in 2002 under Lei 50/98
  | effectivelyTransferred     -- n.º 20-22: up to the amount actually received / strictly necessary
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 4 (vigor 1900-01-01). Amount limit of each of the 71 authorizations
(euros in cents). -/
def limit4 : Nat → Limit
  | 9 => .upTo 1250000000 | 10 => .exact 299278700 | 20 => .effectivelyTransferred
  | 21 => .effectivelyTransferred | 22 => .effectivelyTransferred
  | 23 => .upTo 1496393700 | 24 => .upTo 237826800 | 25 => .upTo 179567200 | 26 => .pctOfLpm 10000
  | 27 => .exact 124699500 | 28 => .upTo 249398900
  | 31 => .upTo 371604400 | 32 => .upTo 124699500 | 33 => .upTo 149639400 | 34 => .upTo 548677600
  | 35 => .upTo 249398900 | 36 => .upTo 2074001700 | 37 => .upTo 4389421500 | 38 => .upTo 224459100
  | 39 => .upTo 49879800 | 40 => .upTo 60000000 | 41 => .upTo 8030646100 | 42 => .upTo 2967847500
  | 43 => .upTo 12500000 | 44 => .upTo 410261300 | 45 => .upTo 250000000 | 46 => .upTo 250000000
  | 47 => .upTo 473858000 | 48 => .upTo 74819700 | 49 => .upTo 320727000 | 50 => .upTo 3500000000
  | 52 => .upTo 14963900 | 53 => .upTo 24441100 | 54 => .upTo 847956400 | 55 => .upTo 99759600
  | 56 => .upTo 118449700 | 58 => .upTo 498797900 | 59 => .upTo 74819700 | 60 => .upTo 124699500
  | 61 => .upTo 334942800 | 62 => .exact 149639400 | 63 => .upTo 50000000
  | 65 => .upTo 36079700 | 66 => .upTo 164603300 | 67 => .upTo 24939900 | 68 => .upTo 35913400
  | 69 => .upTo 124699500 | 71 => .exact 22445900
  | _ => .none

/-- Source: Lei 109-B/2001 [decreto] art. 4 (vigor 1900-01-01). Whether a transfer of `amount` under item `n`
(1-71) respects its limit; `lpmAvailable` is the 2002 amount under Lei 50/98 (item 26), `received` the amount
effectively transferred to the fund (items 20-22). -/
def transferOk (n : Nat) (amount lpmAvailable received : Cents) : Bool :=
  decide (1 ≤ n ∧ n ≤ 71) && decide (0 ≤ amount) &&
  match limit4 n with
  | .exact c => decide (amount = c)
  | .upTo c => decide (amount ≤ c)
  | .pctOfLpm r => decide (amount * 100000 ≤ scaled lpmAvailable r)
  | .effectivelyTransferred => decide (amount ≤ received)
  | .none => true

/-- The five zoo contributions (items 65-69) together cap at 3 862 358 €. -/
theorem zoo_total :
    [65, 66, 67, 68, 69].foldl (fun s n => match limit4 n with | .upTo c => s + c | _ => s) 0
      = 386235800 := by rfl

/-! ## Article 6 — CGA enrolment of members of personal support offices -/

/-- Source: Lei 109-B/2001 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). End of the period in which CGA
enrolment and contributions may be kept. -/
def cgaKeepUntil : Date := ⟨2001, 12, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). Eligibility: member of a gabinete of
Lei 169/99 art. 74 n.º 6 who was in office when that law entered into force (n.º 1), or whose retirement event
occurred between that entry into force (`lei169Entry`, a parameter) and 31-12-2001 (n.º 2). -/
def eligible6 (memberOfGabinete inOfficeAtLei169Entry : Bool) (retirementEvent : Option Date)
    (lei169Entry : Date) : Bool :=
  memberOfGabinete &&
    (inOfficeAtLei169Entry ||
      match retirementEvent with
      | some d => decide (lei169Entry ≤ d) && decide (d ≤ cgaKeepUntil)
      | none => false)

/-- Source: Lei 109-B/2001 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Last day to file the request at the CGA:
60 days counted from the entry into force (1-1-2002). -/
def requestDeadline6 : Date := entryIntoForce.addDays 60

/-- Source: Lei 109-B/2001 [decreto] art. 6 (vigor 1900-01-01). The faculty is granted when eligible and the
request is filed within the period. -/
def faculty6 (memberOfGabinete inOffice : Bool) (retirementEvent : Option Date) (lei169Entry filed : Date) :
    Bool :=
  eligible6 memberOfGabinete inOffice retirementEvent lei169Entry && decide (filed ≤ requestDeadline6)

example : requestDeadline6 = ⟨2002, 3, 2⟩ := by unfold requestDeadline6 entryIntoForce; decide

theorem faculty_ends_before_entry : cgaKeepUntil < entryIntoForce := by decide

/-! ## Article 8 — retention of transfers -/

inductive Creditor | cga | adse | sns | socialSecurity | dgt | taxes | euFunds | other
  deriving DecidableEq, Repr

inductive Debtor | autonomousBody | region | municipality
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). Whether a retention of `retained`
is allowed: the debt must be vencido and exigível and owed to a listed creditor; for the regions at most 5 % of the
annual transfer under Lei 13/98 art. 30 (`annualTransfer`, parameter); for municipalities only on the terms of
Lei 42/98 art. 8 (`lfl8Satisfied`), without prejudice to the expropriations regime. -/
def retentionOk (d : Debtor) (c : Creditor) (dueAndExigible lfl8Satisfied : Bool)
    (retained annualTransfer : Cents) : Bool :=
  dueAndExigible && c != .other &&
  match d with
  | .autonomousBody => true
  | .region => decide (retained * 100000 ≤ scaled annualTransfer 5000)
  | .municipality => lfl8Satisfied

/-! ## Article 9 — local authorities' share in State taxes -/

/-- Source: Lei 109-B/2001 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Global municipal share in State taxes
(distribution per municipality in mapa X). -/
def municipalShare : Cents := 207312127700

/-- Source: Lei 109-B/2001 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Global amount of the FFF. -/
def fff : Cents := 16992797400

/-- Source: Lei 109-B/2001 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Rate of Lei 42/98 arts. 14.º-A n.º 1 and
15 n.º 4 for 2002 (milli-percent), applied only in that year. -/
def rate2002 (year : Nat) : Option Rate := if year = 2002 then some 2750 else none

/-! ## Article 14 — metropolitan areas -/

/-- Source: Lei 109-B/2001 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Appropriation for the Juntas
Metropolitanas: total, Lisboa, Porto. -/
def amTotal : Cents := 199519100
def amLisboa : Cents := 109735500
def amPorto : Cents := 89783600

theorem am_split_consistent : amLisboa + amPorto = amTotal := by decide

/-- Source: Lei 109-B/2001 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Processing deadline of quarter `q`
(1-4): the 15th of the first month of the quarter. -/
def amProcessingDeadline (y q : Nat) : Date := ⟨y, 3 * (q - 1) + 1, 15⟩

/-! ## Article 17 — retention on municipal funds -/

/-- Source: Lei 109-B/2001 [decreto] art. 17 (vigor 1900-01-01). Retention of 0,2 % of FBM + FGM + FCM of each
mainland municipality (units of 10⁻⁵ cent); none for island municipalities. -/
def retention17 (mainland : Bool) (fbm fgm fcm : Cents) : Int :=
  if mainland then scaled (fbm + fgm + fcm) 200 else 0

inductive Recipient17 | ccr | metroArea | none
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 17 (vigor 1900-01-01). Destination of the retention: the regional
coordination commission, or the metropolitan area for municipalities of the AML/AMP. -/
def recipient17 (mainland inAmlOrAmp : Bool) : Recipient17 :=
  if !mainland then .none else if inAmlOrAmp then .metroArea else .ccr

/-! ## Articles 24, 25, 28 — social-security transfers -/

/-- Source: Lei 109-B/2001 [decreto] art. 24 (vigor 1900-01-01). Ceiling of the transfer for the reform of
social security. -/
def cap24 : Cents := 24939900

/-- Source: Lei 109-B/2001 [decreto] art. 25 (vigor 1900-01-01). Ceiling of the transfer for the Comissão
Nacional de Família. -/
def cap25 : Cents := 39903800

/-- Source: Lei 109-B/2001 [decreto] art. 24 e 25 (vigor 1900-01-01). A transfer respects a ceiling. -/
def withinCap (cap amount : Cents) : Bool := decide (0 ≤ amount ∧ amount ≤ cap)

/-- Source: Lei 109-B/2001 [decreto] art. 28 n.º 1 e 2 (vigor 1900-01-01). Transfer to the Fundo de Solidariedade
para Emigrantes: at most 498 798 € as social action (n.º 1), plus an additional share of RMG balances fixed by joint
despacho (n.º 2), which may not exceed the balances. -/
def transfer28Ok (base additional rmgBalance : Cents) (jointDespacho : Bool) : Bool :=
  withinCap 49879800 base && decide (0 ≤ additional) &&
    (additional == 0 || (jointDespacho && decide (additional ≤ rmgBalance)))

/-! ## Article 33 — legislative authorization on the permanent establishment -/

inductive PEActivity | constructionSite | naturalResources | services
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 33 n.º 2 c) (vigor 1900-01-01). Duration (days) that must be exceeded
for a permanent establishment under the authorized revision: 120 / 30 / 120 in any 12-month period. -/
def peThreshold : PEActivity → Nat
  | .constructionSite => 120
  | .naturalResources => 30
  | .services => 120

/-- Source: Lei 109-B/2001 [decreto] art. 33 n.º 2 c) (vigor 1900-01-01). PE exists when the duration is
"superior a" the threshold; for services, `days` is the maximum over any 12-month window. -/
def isPE (a : PEActivity) (days : Nat) : Bool := decide (days > peThreshold a)

theorem pe_boundary (a : PEActivity) : isPE a (peThreshold a) = false ∧ isPE a (peThreshold a + 1) = true := by
  cases a <;> decide

/-! ## Article 39 n.º 6 — ISP authorizations -/

/-- Source: Lei 109-B/2001 [decreto] art. 39 n.º 6 c) (vigor 1900-01-01). Vehicles for which natural gas used as
fuel may be exempted: public-service vehicles (municipal fleets, municipal services and companies, public-service
concessionaires) and unregistered vehicles. -/
def gasExemptionEligible (publicService unregistered : Bool) : Bool := publicService || unregistered

/-- Source: Lei 109-B/2001 [decreto] art. 39 n.º 6 d) (vigor 1900-01-01). The unit rate of the heating product
must lie in [74,82 €; 149,64 €]. -/
def heatingRateOk (r : Cents) : Bool := decide (7482 ≤ r ∧ r ≤ 14964)

theorem heating_max_twice_min : (14964 : Int) = 2 * 7482 := by decide

/-! ## Article 52 — authorization period -/

/-- Source: Lei 109-B/2001 [decreto] art. 52 (vigor 1900-01-01). Last day of the 180-day period to legislate on
the extinction of the Liga dos Combatentes stamp (counted from the entry into force). -/
def deadline52 : Date := entryIntoForce.addDays 180

example : deadline52 = ⟨2002, 6, 30⟩ := by unfold deadline52 entryIntoForce; decide

/-! ## Article 55 — fee on health products -/

inductive HealthProduct | cosmeticHygiene | homeopathic | nonActiveDevice | inVitroDiagnostic
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 55 n.º 1 a) (vigor 1900-01-01). Fee rate (milli-percent): 2 % for
cosmetics and body-hygiene products, 0,4 % for the other health products. -/
def feeRate55 : HealthProduct → Rate
  | .cosmeticHygiene => 2000
  | _ => 400

/-- Source: Lei 109-B/2001 [decreto] art. 55 n.º 1 a) (vigor 1900-01-01). Fee on the sales volume of the
entity placing the product on the market (units of 10⁻⁵ cent). -/
def fee55 (p : HealthProduct) (salesVolume : Cents) : Int := scaled salesVolume (feeRate55 p)

theorem cosmetics_five_times (s : Int) (p : HealthProduct) (hp : p ≠ .cosmeticHygiene) :
    fee55 .cosmeticHygiene s = 5 * fee55 p s := by
  cases p <;> simp_all [fee55, scaled, feeRate55] <;> omega

/-! ## Articles 59, 60, 69 — liabilities and settlements -/

/-- Source: Lei 109-B/2001 [decreto] art. 69 (vigor 1900-01-01). Additional net direct borrowing to finance the
operations of arts. 59 and 60: at most 1 444 000 000 €. -/
def cap69 : Cents := 144400000000

/-- Settlement heads of art. 60. -/
inductive Head60 | a | b | c | d | e | f | g | h | i | j | l | m
  deriving DecidableEq, Repr

/-- Source: Lei 109-B/2001 [decreto] art. 60 h), i), l), m) (vigor 1900-01-01). Sub-ceilings of art. 60:
11 500 000 € (porte pago), 1 500 000 € (Acórdão TC 867/96), 444 000 000 € (SNS), 25 000 000 € (CP). -/
def cap60 : Head60 → Option Cents
  | .h => some 1150000000
  | .i => some 150000000
  | .l => some 44400000000
  | .m => some 2500000000
  | _ => none

/-- Source: Lei 109-B/2001 [decreto] art. 60 g), h), m) (vigor 1900-01-01). Date condition: responsibilities or
commitments contracted until 31-12-2000. -/
def needsContractedBy2000 : Head60 → Bool
  | .g | .h | .m => true
  | _ => false

/-- Source: Lei 109-B/2001 [decreto] art. 60 (vigor 1900-01-01). Whether a settlement of `amount` under head `k`
is within its sub-ceiling and date condition. -/
def settlementOk (k : Head60) (amount : Cents) (contracted : Date) : Bool :=
  decide (0 ≤ amount) &&
  (match cap60 k with | some c => decide (amount ≤ c) | none => true) &&
  (!needsContractedBy2000 k || decide (contracted ≤ ⟨2000, 12, 31⟩))

/-- Source: Lei 109-B/2001 [decreto] art. 59 (vigor 1900-01-01). Acquisitions of credits / assumptions of
liabilities (art. 59) and art. 60 settlements together stay within the art. 69 ceiling. -/
def jointCeilingOk (art59 art60 : Cents) : Bool := decide (art59 + art60 ≤ cap69)

/-- The explicit art. 60 sub-ceilings (482 000 000 €) fit within the art. 69 ceiling, leaving 962 000 000 €. -/
theorem subcaps_within_69 :
    (1150000000 + 150000000 + 44400000000 + 2500000000 : Int) = 48200000000 ∧
    cap69 - 48200000000 = 96200000000 := by decide

/-! ## Article 61 — advances of EU funds -/

/-- Source: Lei 109-B/2001 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Treasury operations for QCA II/III must
be regularized by the end of the 2003 budget year. -/
def regularizationDeadline61 : Date := ⟨2003, 12, 31⟩

/-- Source: Lei 109-B/2001 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Ceilings at each moment: FEDER /
community initiatives / Cohesion Fund 900 000 000 €; FEOGA, IFOP and FEOGA-Garantia advances 300 000 000 €. -/
def capFeder : Cents := 90000000000
def capFeoga : Cents := 30000000000

/-- Source: Lei 109-B/2001 [decreto] art. 61 n.º 3 e 4 (vigor 1900-01-01). Outstanding advances `a` (FEDER
group) and `b` (FEOGA group, including the n.º 5 advances already made under Lei 30-C/2000) are within the limits;
with the compensation authorized by the competent member of Government the two ceilings are pooled. -/
def advancesOk (a b : Cents) (compensationAuthorized : Bool) : Bool :=
  decide (0 ≤ a ∧ 0 ≤ b) &&
    (if compensationAuthorized then decide (a + b ≤ capFeder + capFeoga)
     else decide (a ≤ capFeder ∧ b ≤ capFeoga))

theorem compensation_widens (a b : Int) : advancesOk a b false = true → advancesOk a b true = true := by
  intro h
  simp only [advancesOk, capFeder, capFeoga, Bool.and_eq_true, decide_eq_true_eq, if_true, if_false,
    Bool.false_eq_true] at h ⊢
  exact ⟨h.1, Int.add_le_add h.2.1 h.2.2⟩

theorem compensation_example :
    advancesOk 100000000000 10000000000 false = false ∧ advancesOk 100000000000 10000000000 true = true :=
  ⟨rfl, rfl⟩

/-- Source: Lei 109-B/2001 [decreto] art. 61 n.º 6 (vigor 1900-01-01). FSE advances under QCA II/III borne by
the social-security budget: at most 240 000 000 €. -/
def fseAdvanceOk (x : Cents) : Bool := withinCap 24000000000 x

end Law.Acts.Lei_109_B_2001.P013
