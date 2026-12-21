import Law.Common
import Law.Prazos.Counting

/-!
# DL 155/2015 (regime jurídico da atividade leiloeira), batch 007

## Articles formalized
* 4.º: contents of the authorization request (a)-e)), 5-day conformity check by the DGAE, 10-day correction period
  after the invitation, liminary rejection on failure.
* 5.º: 10-day decision, 30-day period to prove the insurance (no start of activity without it), title within
  5 days of the proof, 30-day communication of changes, new title only for changes of alínea c).
* 6.º: idoneidade: circumstances a)-d) of n.º 2, five-year insolvency window and recovery-scheme exception,
  listed crimes punishable with more than six months, lapse of b) convictions on cancellation of the criminal
  record (n.º 4), extension to administrators of a legal person (n.º 3), caducity of the title reported to the
  date of the supervening circumstance (n.º 6).
* 8.º: minimum 20-day period for requested elements, 60-day communication of cessation, resolution of auction
  contracts in force on caducity.
* 10.º: mandatory insurance / guarantee of at least 200 000 EUR, updated each calendar year by the positive CPI of
  the previous year; annual proof to the DGAE.
* 11.º: duties of the firm, five-year retention of contracts from signature, compulsory books, identification.
* 14.º: 30-day communication of opening / closing of establishments; trespasse / cessão de exploração gives no
  right to the activity without an art. 4.º authorization.
* 15.º: written form, mandatory contents, six-month default duration.
* 16.º: duties (minimum two hours of examination of the goods), prohibitions and their extension to relatives.
* 17.º: free deposit, prohibition of own use, conta de venda within 10 days and payment within 8 days.
* 19.º: electronic auctions: three-day prior notice, irrevocable bids, other requirements.
* 21.º: conditions for precautionary measures, suspension up to one year.
* 23.º: accessory sanctions up to two years, 30-day posting of the decision, costs borne by the offender.
* 25.º: 60 / 30 / 10 % split of the coimas.
* 26.º: mention of the auction firm in the deed, notary's warning, 15-day report to the ASAE.
* 31.º-32.º: entry into force 30 days after publication (2015-08-10), 180-day transitional period from then.

## Modelling choices and readings
* Periods in days are day numbers: a period of `k` days from day `s` ends on `s + k` (start day excluded). The
  counting regime (CPA working-day suspension for the DGAE procedure, CC 279 for the others, transfer of ends
  on closed days) is not modelled. For the "oito dias" of 17 n.º 4 and the "15 dias" of 26 n.º 3, a flag
  `weekReading` applies `Law.Prazos.ccEff` (CC 279 d), one / two weeks) as an alternative reading.
* Months / years use `Law.Prazos.addMonths` (five years = 60 months, six months = 6).
* Rates are milli-percent (`Rate`), so 100 % = 100000; amounts are `Cents`. The CPI update of art. 10 n.º 2 is
  applied each year to the previous minimum (compounded), rounding down to the cent.
* 6 n.º 2 a): "nos últimos cinco anos" = declaration date ≤ assessment date ≤ declaration + 5 years. The
  recovery-scheme exception ("salvo quando...") is read as applying to all of alínea a).
* 6 n.º 2 b): "puníveis com pena de prisão superior a seis meses" is read on the abstract maximum penalty, in
  months (input).
* 16 n.º 2 a): "cônjuge, ascendente ou descendente no 1.º grau" is read as relatives of the sócio or legal
  representative. Persons are classified by `Party`.
* 32: "30 dias após a sua publicação" counted as calendar days from the publication date (excluded). The
  publication date is the one of the DR header (2015-08-10).
* Facts the law leaves to judgment ("fortes indícios", "perigo de destruição de meios de prova", gravity and
  guilt for accessory sanctions, "indícios de exercício da atividade") are `Bool` inputs.

## Findings
* `unfair_competition_never_lapses`: depends on the reading. Art. 6 n.º 4 says that «As condenações
  a que se refere a alínea b) do n.º 2 deixam de ser relevantes» from the final cancellation in the
  criminal record. It does not mention alínea c), the final conviction «pela prática de concorrência
  ilícita ou desleal»; a) and d) are time-bounded or by nature temporary.
  - n.º 4 is exhaustive: whoever had a conviction for a serious crime of b) cancelled is idóneo,
    while whoever was convicted only of unfair competition stays inidóneo for life;
  - n.º 4 extends to c), which is less serious than b), once the conviction is cancelled: it ceases
    to count too. No defect.
* 16 n.º 2 a) / n.º 3: depends on the reading. N.º 2 a) bars the deal when the interested party is a
  «cônjuge, ascendente ou descendente no 1.º grau»; n.º 3 extends the same prohibitions to the
  sócios, the representatives, their spouses and «aos ascendentes ou descendentes de qualquer
  destes», and names no degree.
  - n.º 3 to the letter, any degree: a grandchild of a sócio is outside n.º 2 a) but barred by n.º 3
    (`grandchild_degree_conflict`), so the 1st-degree limit of n.º 2 a) has no effect;
  - n.º 3 with the 1st-degree limit of the prohibitions that it extends: the grandchild is free
    under both (`degree_readings_differ`). No defect.

## Notes (not findings)
* 5 n.º 2 sets a 30-day period to prove the insurance but states no consequence of missing it other than that the
  activity cannot start; `noProofNoStart`.
* 5 n.º 4 b) requires proof of idoneidade with a change of managers, consistent with 6 n.º 3.
* 10 n.º 2: the minimum is per policy "independentemente do número de sinistros ... e do número de lesados", i.e.
  not a per-claim minimum. `minCover_ge_base`, `minCover_mono`: the minimum never falls below 200 000 EUR and
  never decreases (negative CPI is ignored).
* 25: the three shares sum to 100 %; with per-share rounding down a few cents may remain unallocated
  (`split_exact_of_dvd`, `split_le_total`).
* 31 is a spent transitional rule (ended 2016-03-07 on this counting), formalized because it carries a dated
  deadline.

## Left out
The classification of contraordenações referred to in 21 (art. 22, not read) is a `Bool`. The insurance terms of
the annex (10 n.º 1) and the recognition of foreign insurance under DL 92/2010 art. 13 (10 n.º 3) are not read.
The 6 n.º 5 duty to give reasons and the CC deposit regime of 17 n.º 3 are procedural.
-/

namespace Law.Acts.DL_155_2015.P007

open Law

/-! ## Article 4.º — request for authorization -/

/-- Elements of the request form. -/
structure Request where
  identification : Bool      -- a) name / firm and NIF
  seatOrDomicile : Bool      -- b)
  certOrStartDecl : Bool     -- c) certidão permanente / declaração de início de atividade
  criminalRecord : Bool      -- d) of the applicant or of the administrators, directors or managers
  honourDeclaration : Bool   -- e) no circumstance of inidoneidade
  deriving Repr

/-- Source: DL 155/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The request is complete when it carries every
element a)-e). -/
def Request.complete (r : Request) : Bool :=
  r.identification && r.seatOrDomicile && r.certOrStartDecl && r.criminalRecord && r.honourDeclaration

/-- Source: DL 155/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Last day for the DGAE conformity check. -/
def conformityDeadline (submitted : Nat) : Nat := submitted + 5

/-- Source: DL 155/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Last day to correct or complete after the
invitation to improve. -/
def correctionDeadline (invited : Nat) : Nat := invited + 10

inductive Art4Outcome | proceeds | rejectedLiminarly
  deriving DecidableEq, Repr

/-- Source: DL 155/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A complete request proceeds; an incomplete one
proceeds only if the request is completed (`completedOn`, with the corrected request) within 10 days of the
invitation, otherwise it is rejected liminarly. -/
def art4Outcome (r : Request) (invited : Nat) (completedOn : Option (Nat × Request)) : Art4Outcome :=
  if r.complete then .proceeds
  else match completedOn with
    | some (d, r') => if d ≤ correctionDeadline invited && r'.complete then .proceeds else .rejectedLiminarly
    | none => .rejectedLiminarly

theorem late_correction_rejected (r r' : Request) (inv d : Nat) (h : inv + 10 < d) :
    art4Outcome r inv (some (d, r')) = .proceeds → r.complete = true := by
  unfold art4Outcome correctionDeadline
  cases r.complete <;> simp
  intro h1; omega

/-! ## Article 5.º — decision and title -/

/-- Source: DL 155/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Decision within 10 days of the verification of
correct instruction. -/
def decisionDeadline (instructed : Nat) : Nat := instructed + 10

/-- Source: DL 155/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Proof of insurance / guarantee within 30 days
of receipt of the favourable decision. -/
def insuranceProofDeadline (received : Nat) : Nat := received + 30

/-- Source: DL 155/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The activity may start only with a favourable
decision and proof of the insurance, guarantee or equivalent instrument. -/
def mayStartActivity (favourable proofGiven : Bool) : Bool := favourable && proofGiven

theorem noProofNoStart (f : Bool) : mayStartActivity f false = false := by cases f <;> rfl

/-- Source: DL 155/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Title made available within 5 days of receipt
of the proof of insurance. -/
def titleDeadline (proofReceived : Nat) : Nat := proofReceived + 5

/-- Changes to be communicated by a holder of a title (art. 5 n.º 4). -/
inductive Change
  | insurance            -- a) changes to the insurance / guarantee / instrument
  | managers             -- b) change of administrators, directors or managers (legal person)
  | nameFormSeat         -- c) commercial name, legal nature, seat or tax domicile
  deriving DecidableEq, Repr

/-- Source: DL 155/2015 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Communication within 30 days of the change. -/
def changeCommDeadline (occurred : Nat) : Nat := occurred + 30

/-- Source: DL 155/2015 [decreto] art. 5 n.º 4 b) (vigor 1900-01-01). A change of managers must be accompanied by
proof of their idoneidade. -/
def needsIdoneidadeProof : Change → Bool
  | .managers => true
  | _ => false

/-- Source: DL 155/2015 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Only changes of alínea c) give rise to a new
title. -/
def needsNewTitle : Change → Bool
  | .nameFormSeat => true
  | _ => false

/-! ## Article 6.º — idoneidade -/

/-- Crimes listed in art. 6 n.º 2 b) i)-x), and any other crime. -/
inductive CrimeCat
  | patrimony | preciousMetals | criminalAssociation | drugTrafficking | moneyLaundering
  | harmfulAdminOrCorruption | forgery | influenceTrafficking | rgitTaxCustoms | industrialProperty
  | other
  deriving DecidableEq, Repr

structure Conviction where
  cat : CrimeCat
  maxPenaltyMonths : Nat     -- abstract maximum prison penalty
  final : Bool               -- trânsito em julgado
  cancelled : Bool           -- definitive cancellation of the entry in the criminal record
  deriving Repr

/-- Circumstances concerning one natural or legal person. -/
structure Circs where
  insolvencyDeclared : Option Date
  inLiquidationEtc : Bool    -- liquidação, dissolução, cessação, meio preventivo, situação análoga
  insolvencyPending : Bool   -- "o respetivo processo pendente"
  recoveryScheme : Bool      -- PER, SIREVE / extrajudicial recovery, extrajudicial conciliation
  convictions : List Conviction
  unfairCompetitionFinal : Bool
  inhibitedFromTrade : Bool
  deriving Repr

/-- Source: DL 155/2015 [decreto] art. 6 n.º 2 a) (vigor 1900-01-01). Insolvency in the last five years,
liquidation and analogous situations, or a pending process, unless covered by a recovery scheme. -/
def circA (c : Circs) (now : Date) : Bool :=
  let recent := match c.insolvencyDeclared with
    | some t => decide (t ≤ now) && decide (now ≤ Law.Prazos.addMonths t 60)
    | none => false
  (recent || c.inLiquidationEtc || c.insolvencyPending) && !c.recoveryScheme

/-- Source: DL 155/2015 [decreto] art. 6 n.º 2 b), n.º 4 (vigor 1900-01-01). A final conviction for a listed crime
punishable with more than six months, until cancellation of the entry in the criminal record. -/
def relevantB (k : Conviction) : Bool :=
  k.cat != .other && decide (6 < k.maxPenaltyMonths) && k.final && !k.cancelled

/-- Source: DL 155/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Inidoneidade of a person: any of a)-d). -/
def inidoneoSelf (c : Circs) (now : Date) : Bool :=
  circA c now || c.convictions.any relevantB || c.unfairCompetitionFinal || c.inhibitedFromTrade

/-- Source: DL 155/2015 [decreto] art. 6 n.º 1, n.º 3 (vigor 1900-01-01). Idoneidade of the applicant; a legal
person is also inidónea when any administrator, director or manager is. -/
def idoneo (self : Circs) (managers : List Circs) (now : Date) : Bool :=
  !(inidoneoSelf self now || managers.any (fun m => inidoneoSelf m now))

/-- A clean person. -/
def clean : Circs := ⟨none, false, false, false, [], false, false⟩

/-- Finding that depends on the reading: if art. 6 n.º 4 is exhaustive, a cancelled b) conviction no
longer counts, and a c) conviction for unfair competition always does. No defect if n.º 4 extends to
c). -/
theorem unfair_competition_never_lapses (now : Date) (cat : CrimeCat) (months : Nat) :
    idoneo { clean with convictions := [⟨cat, months, true, true⟩] } [] now = true ∧
    idoneo { clean with unfairCompetitionFinal := true } [] now = false := by
  simp [idoneo, inidoneoSelf, circA, clean, relevantB]

theorem recovery_scheme_shields_a (c : Circs) (now : Date) (h : c.recoveryScheme = true) :
    circA c now = false := by
  simp [circA, h]

theorem manager_taints_company (self m : Circs) (ms : List Circs) (now : Date)
    (hm : m ∈ ms) (h : inidoneoSelf m now = true) : idoneo self ms now = false := by
  simp only [idoneo, Bool.not_eq_false', Bool.or_eq_true, List.any_eq_true]
  exact Or.inr ⟨m, hm, h⟩

theorem short_penalty_irrelevant (k : Conviction) (h : k.maxPenaltyMonths ≤ 6) : relevantB k = false := by
  simp [relevantB]; intro _; omega

/-- Source: DL 155/2015 [decreto] art. 6 n.º 6 (vigor 1900-01-01). The title is valid on day `d` if issued by then
and no supervening inidoneidade arose on or before `d` (caducity reported to the date of the circumstance). -/
def titleValidOn (issued : Nat) (supervening : Option Nat) (d : Nat) : Bool :=
  decide (issued ≤ d) && match supervening with
    | some c => decide (d < c)
    | none => true

theorem caducity_retroactive (i c d : Nat) (h : c ≤ d) : titleValidOn i (some c) d = false := by
  simp [titleValidOn]; intro _; omega

/-! ## Article 8.º — control, cessation and caducity -/

/-- Source: DL 155/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A period granted to present missing elements
may not be shorter than 20 days. -/
def elementsPeriodLawful (days : Nat) : Bool := decide (20 ≤ days)

/-- Source: DL 155/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Cessation communicated within 60 days. -/
def cessationCommDeadline (ceased : Nat) : Nat := ceased + 60

/-- Source: DL 155/2015 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Caducity of the title resolves the auction
contracts in force for activity in national territory. -/
def contractResolved (titleLapsed inForce nationalTerritory : Bool) : Bool :=
  titleLapsed && inForce && nationalTerritory

/-! ## Article 10.º — insurance -/

/-- Source: DL 155/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Base minimum: 200 000,00 EUR, in cents. -/
def baseMinCover : Cents := 20000000

/-- Source: DL 155/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Yearly update by the previous year's CPI when
positive (milli-percent), rounded down to the cent. -/
def updateCover (m : Cents) (cpi : Rate) : Cents :=
  if 0 < cpi then m + m * cpi / 100000 else m

/-- Source: DL 155/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Minimum after the successive yearly CPI
figures (oldest first). -/
def minCover (cpis : List Rate) : Cents := cpis.foldl updateCover baseMinCover

/-- Source: DL 155/2015 [decreto] art. 10 n.º 1, n.º 2, n.º 7 (vigor 1900-01-01). The activity requires an insurance,
guarantee or equivalent with capital at least the updated minimum, proved annually to the DGAE. -/
def insuranceCompliant (capital : Cents) (cpis : List Rate) (annualProofSent : Bool) : Bool :=
  decide (minCover cpis ≤ capital) && annualProofSent

theorem updateCover_ge (m : Cents) (cpi : Rate) (hm : 0 ≤ m) : m ≤ updateCover m cpi := by
  unfold updateCover
  split
  · rename_i hc
    have : (0 : Int) ≤ m * cpi / 100000 :=
      Int.ediv_nonneg (Int.mul_nonneg hm (Int.le_of_lt hc)) (by decide)
    exact Int.le_add_of_nonneg_right this
  · exact Int.le_refl m

theorem foldl_ge (l : List Rate) (m : Cents) (hm : 0 ≤ m) : m ≤ l.foldl updateCover m := by
  induction l generalizing m with
  | nil => exact Int.le_refl m
  | cons x xs ih =>
    have h1 := updateCover_ge m x hm
    exact Int.le_trans h1 (ih _ (Int.le_trans hm h1))

theorem minCover_ge_base (l : List Rate) : baseMinCover ≤ minCover l :=
  foldl_ge l baseMinCover (by decide)

theorem minCover_mono (l : List Rate) (cpi : Rate) : minCover l ≤ minCover (l ++ [cpi]) := by
  unfold minCover
  rw [List.foldl_append]
  exact updateCover_ge _ _ (Int.le_trans (by decide) (minCover_ge_base l))

/-! ## Article 11.º — general duties -/

/-- Source: DL 155/2015 [decreto] art. 11 n.º 1 c) (vigor 1900-01-01). Copies of contracts may be discarded only
after five years from signature. -/
def mayDiscardContract (signed today : Date) : Bool := decide (Law.Prazos.addMonths signed 60 ≤ today)

structure FirmDuties where
  regulationAvailable : Bool   -- n.º 1 a) at the venue and on the website
  contractRegister : Bool      -- n.º 1 b)
  entryBook : Bool             -- n.º 2 a)
  exitDiary : Bool             -- n.º 2 b)
  auctionDiary : Bool          -- n.º 2 c)
  staffIdentified : Bool       -- n.º 3
  deriving Repr

/-- Source: DL 155/2015 [decreto] art. 11 n.º 1 a), b), n.º 2, n.º 3 (vigor 1900-01-01). Compliance with the
general duties, compulsory books and identification of staff. -/
def FirmDuties.compliant (f : FirmDuties) : Bool :=
  f.regulationAvailable && f.contractRegister && f.entryBook && f.exitDiary && f.auctionDiary && f.staffIdentified

/-! ## Article 14.º — establishments -/

/-- Source: DL 155/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Opening / closing communicated within 30 days. -/
def establishmentCommDeadline (fact : Nat) : Nat := fact + 30

/-- Source: DL 155/2015 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Acquiring an establishment by trespasse or
cessão de exploração does not confer the right to the activity; only an art. 4.º authorization does. -/
def mayExerciseActivity (hasAuthorization _acquiredEstablishment : Bool) : Bool := hasAuthorization

theorem trespasse_irrelevant (a : Bool) : mayExerciseActivity a true = mayExerciseActivity a false := rfl

/-! ## Article 15.º — auction service contract -/

structure ContractForm where
  written : Bool
  digitalSigned : Bool        -- digital format with electronic signature
  twoCopiesSigned : Bool      -- two copies signed by both parties
  elements : List Bool        -- a)-g) present (g) only when exclusivity is agreed)
  deriving Repr

/-- Source: DL 155/2015 [decreto] art. 15 n.º 1, n.º 2 (vigor 1900-01-01). Written, clear form, either digital with
electronic signature or in two signed copies, with every mandatory element. -/
def ContractForm.valid (c : ContractForm) : Bool :=
  c.written && (c.digitalSigned || c.twoCopiesSigned) && c.elements.all id

/-- Source: DL 155/2015 [decreto] art. 15 n.º 3 (vigor 1900-01-01). A contract silent on duration lasts six months. -/
def contractEnd (start : Date) (agreedEnd : Option Date) : Date :=
  agreedEnd.getD (Law.Prazos.addMonths start 6)

/-! ## Article 16.º — duties towards clients -/

/-- Source: DL 155/2015 [decreto] art. 16 n.º 1 e) (vigor 1900-01-01). Public examination of the goods for at
least two hours (in minutes). -/
def examinationOk (minutes : Nat) : Bool := decide (120 ≤ minutes)

/-- Position of the interested party in a deal on goods covered by the firm's auction contract. -/
inductive Party
  | firm
  | partnerOrRep                 -- sócio or legal representative
  | spouseOfPR
  | linealOfPR (deg : Nat)       -- ascendant / descendant of a sócio or representative, degree ≥ 1
  | linealOfSpouse (deg : Nat)   -- ascendant / descendant of the spouse
  | stranger
  deriving DecidableEq, Repr

/-- Source: DL 155/2015 [decreto] art. 16 n.º 2 a) (vigor 1900-01-01). The firm may not intervene as interested
party, nor when the interested party is a sócio, representative, spouse, or 1st-degree ascendant / descendant. -/
def barredN2a : Party → Bool
  | .firm | .partnerOrRep | .spouseOfPR => true
  | .linealOfPR d => d == 1
  | _ => false

/-- Source: DL 155/2015 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The prohibitions extend to sócios,
representatives, their spouses and the ascendants or descendants of any of these (literal: any degree). -/
def barredN3 : Party → Bool
  | .partnerOrRep | .spouseOfPR => true
  | .linealOfPR d | .linealOfSpouse d => decide (1 ≤ d)
  | _ => false

/-- Alternative reading of n.º 3 limited to the 1st degree, as in n.º 2 a). -/
def barredN3First : Party → Bool
  | .partnerOrRep | .spouseOfPR => true
  | .linealOfPR d | .linealOfSpouse d => d == 1
  | _ => false

def barred (p : Party) : Bool := barredN2a p || barredN3 p

/-- Finding that depends on the reading: with n.º 3 to the letter (any degree), a grandchild of a
sócio is outside n.º 2 a) and inside n.º 3. With the 1st-degree limit (`barredN3First`) he is
outside both. -/
theorem grandchild_degree_conflict : barredN2a (.linealOfPR 2) = false ∧ barredN3 (.linealOfPR 2) = true := by
  decide

/-- From the 2nd degree on, the two readings of n.º 3 give different answers. -/
theorem degree_readings_differ (d : Nat) (h : 2 ≤ d) :
    barredN3 (.linealOfPR d) = true ∧ barredN3First (.linealOfPR d) = false := by
  simp [barredN3, barredN3First]; omega

/-- Source: DL 155/2015 [decreto] art. 16 n.º 2 b), n.º 3 (vigor 1900-01-01). Sale on credit only with the
clients' written authorization. -/
def creditSaleAllowed (writtenAuthorization : Bool) : Bool := writtenAuthorization

/-! ## Article 17.º — sums paid by bidders -/

/-- Source: DL 155/2015 [decreto] art. 17 n.º 1-3 (vigor 1900-01-01). The firm may require prior registration and a
caução; the deposit is free and the firm may not use it for its own benefit. -/
def depositFee : Cents := 0

def depositUseLawful (ownBenefit : Bool) : Bool := !ownBenefit

/-- Source: DL 155/2015 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Conta de venda within 10 days of delivery of
the goods awarded. -/
def accountDeadline (delivered : Nat) : Nat := delivered + 10

/-- Source: DL 155/2015 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Payment within the 8 following days (`weekReading`:
CC 279 d) "oito dias" = one week). -/
def paymentDeadline (weekReading : Bool) (accountGiven : Nat) : Nat :=
  accountGiven + (if weekReading then Law.Prazos.ccEff 8 else 8)

/-! ## Article 19.º — electronic auctions -/

structure EAuction where
  announced : Nat          -- day of disclosure of opening and closing day / time
  opens : Nat
  examPlaceShown : Bool    -- b), when applicable
  resultPublished : Bool   -- d)
  secureAuth : Bool        -- e)
  deriving Repr

/-- Source: DL 155/2015 [decreto] art. 19 a), b), d), e) (vigor 1900-01-01). Disclosure at least three days before
the start, plus the other requirements. -/
def EAuction.compliant (a : EAuction) : Bool :=
  decide (a.announced + 3 ≤ a.opens) && a.examPlaceShown && a.resultPublished && a.secureAuth

/-- Source: DL 155/2015 [decreto] art. 19 c) (vigor 1900-01-01). Bids entered in the system cannot be withdrawn. -/
def bidWithdrawable : Bool := false

/-! ## Article 21.º — precautionary measures -/

inductive Measure | suspension (months : Nat) | closure | seizure
  deriving DecidableEq, Repr

/-- Source: DL 155/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The ASAE may apply a measure on strong
indications of a very serious contraordenação, or danger to evidence or of continuation; suspension up to one year. -/
def measureLawful (strongIndiciaVeryGrave evidenceDanger continuationDanger : Bool) : Measure → Bool
  | .suspension m => (strongIndiciaVeryGrave || evidenceDanger || continuationDanger) && decide (m ≤ 12)
  | _ => strongIndiciaVeryGrave || evidenceDanger || continuationDanger

/-- Source: DL 155/2015 [decreto] art. 21 n.º 2 (vigor 1900-01-01). A measure stays until lifted by the ASAE or a
court. -/
def measureInForce (liftedByAsae liftedByCourt : Bool) : Bool := !(liftedByAsae || liftedByCourt)

/-! ## Article 23.º — accessory sanctions -/

/-- Source: DL 155/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Interdiction or closure, with the coima, up to
two years (in months). -/
def accessoryLawful (withCoima : Bool) (months : Nat) : Bool := withCoima && decide (months ≤ 24)

/-- Source: DL 155/2015 [decreto] art. 23 n.º 2, n.º 3 (vigor 1900-01-01). Extract posted in the establishment for
30 days; publication costs borne by the offender. -/
def postingDays : Nat := 30

def publicationCostBorneByOffender : Bool := true

/-! ## Article 25.º — destination of the coimas -/

/-- Source: DL 155/2015 [decreto] art. 25 (vigor 1900-01-01). Shares of the coimas (milli-percent): State 60 %,
ASAE 30 %, DGAE 10 %. -/
def shareState : Rate := 60000
def shareAsae : Rate := 30000
def shareDgae : Rate := 10000

/-- Split of a total coima (cents) by the shares above, each rounded down. -/
def split (total : Int) : Int × Int × Int :=
  (total * 60000 / 100000, total * 30000 / 100000, total * 10000 / 100000)

theorem split_uses_shares (t : Int) :
    split t = (t * shareState / 100000, t * shareAsae / 100000, t * shareDgae / 100000) := rfl

theorem shares_total : shareState + shareAsae + shareDgae = 100000 := by decide

theorem split_exact_of_dvd (k : Int) :
    (split (10 * k)).1 + (split (10 * k)).2.1 + (split (10 * k)).2.2 = 10 * k := by
  simp only [split]
  have h1 : 10 * k * 60000 / 100000 = 6 * k := by
    rw [show 10 * k * 60000 = 6 * k * 100000 by omega]; exact Int.mul_ediv_cancel _ (by decide)
  have h2 : 10 * k * 30000 / 100000 = 3 * k := by
    rw [show 10 * k * 30000 = 3 * k * 100000 by omega]; exact Int.mul_ediv_cancel _ (by decide)
  have h3 : 10 * k * 10000 / 100000 = k := by
    rw [show 10 * k * 10000 = k * 100000 by omega]; exact Int.mul_ediv_cancel _ (by decide)
  rw [h1, h2, h3]; omega

theorem split_le_total (t : Int) :
    (split t).1 + (split t).2.1 + (split t).2.2 ≤ t := by
  simp only [split]
  omega

/-! ## Article 26.º — notaries -/

/-- Source: DL 155/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The deed must mention whether an auction firm
intervened and, if so, its name and authorization number. -/
def deedMentionOk (firmIntervened mentionsIntervention mentionsNameAndNumber : Bool) : Bool :=
  mentionsIntervention && (!firmIntervened || mentionsNameAndNumber)

/-- Source: DL 155/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Copies sent to the ASAE within 15 days of
detecting signs of unlicensed auction activity (`weekReading`: CC 279 d) "15 dias" = two weeks). -/
def notaryReportDeadline (weekReading : Bool) (detected : Nat) : Nat :=
  detected + (if weekReading then Law.Prazos.ccEff 15 else 15)

/-! ## Articles 31.º-32.º — transitional rule and entry into force -/

/-- Publication date, from the DR header (Série I de 2015-08-10). -/
def publication : Date := ⟨2015, 8, 10⟩

/-- Source: DL 155/2015 [decreto] art. 32 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 155/2015 [decreto] art. 31 (vigor 1900-01-01). Existing auctioneers have 180 days from entry into
force to comply. -/
def transitionalEnd : Date := entryIntoForce.addDays 180

theorem entryIntoForce_date : entryIntoForce = ⟨2015, 9, 9⟩ := by decide +kernel
theorem transitionalEnd_date : transitionalEnd = ⟨2016, 3, 7⟩ := by decide +kernel

end Law.Acts.DL_155_2015.P007
