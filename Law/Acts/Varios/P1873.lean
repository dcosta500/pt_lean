import Law.Common

/-!
# Varios batch 1873: tourist-information professionals (DLR 19/2011/A), Madeira international business
# centre (DL 352-A/88), military residence supplement (DL 172/94), driving examiners (DL 209/98), natural mineral
# and spring waters (DL 156/98), tow-truck services (DL 193/2001), maritime authority (DL 44/2002), savings
# certificates (DL 122/2002)

## Articles formalized
* DLR 19/2011/A art. 16 (old professional cards keep their effect; 90-day request for the distintivo; recognised
  courses keep equivalence), art. 17 (implementing portaria within 30 days of publication on 2011-06-16, joint
  tourism + labour, plus environment for nature-reserve certification).
* DL 352-A/88 art. 9 (trust acts registered within two months of creation), art. 17 (authorisation lapses on
  renunciation, no incorporation within six months, no start of activity within twelve months of notification),
  art. 21 (sociedade anónima; nominative shares ≥ 51 % of capital), art. 22 (any number of shareholders;
  authorisation for transfers of nominative blocks ≥ 5 %; 51 % floor kept), art. 23 (minimum capital 99 759,58 €).
* DL 172/94 art. 7 (residence supplement 329,43 € / 282,37 € / 235,20 € / 188,25 €, 25 % reduction without family,
  exclusions, exceptional higher value), art. 10 (right acquired on presentation; lapses when the residence is no
  longer more than 50 km away, never before two years).
* DL 209/98 art. 4 (examiner credentials: update course within two years of entry into force, then lapse).
* DL 156/98 art. 3 (recognising authority by origin; foreign certificate ≤ 5 years, renewal before expiry avoids
  new recognition), art. 4 (microbiological limits at source and after bottling; absence tests), art. 8 (sales
  denominations, «gasocarbónica» above 250 mg/l, degassing mentions, mandatory mentions), art. 12 (spring waters:
  pH ≤ 9,5, art. 4 limits, denominations), art. 16 (entry into force 1998-06-07; sell-off of products placed on the
  market until 1998-10-28).
* DL 193/2001 art. 10 (30-day information duty), art. 15 (coima frames), art. 17 (20/20/60 split; regional
  revenue), art. 23 (entry into force 30 days after publication on 2001-06-26).
* DL 44/2002 art. 24 (entry into force 30 days after publication on 2002-03-02).
* DL 122/2002 art. 5 (savings-certificate series: term ≤ 20 years, rate types, periodicities, settlement of interest).

## Modelling choices and readings
* "N dias após a publicação" = publication date + N days (`Date.addDays`). Months/years are added on the calendar
  label, clamped to the month end (`addMonths`). A deadline "no prazo de" is met by an act on or before the end date.
* Entry into force of DLR 19/2011/A and of DL 209/98 is not in this batch's text: parameter `entry`.
* DL 172/94 art. 7: amounts in units of 10⁻⁴ € so the 25 % reduction of n.º 3 stays exact (the text sets no rounding;
  282,37 € and 188,25 € reduced by 25 % are not whole cents: `n3_not_whole_cents`). n.º 2 is read as presupposing
  n.º 1 a) and b) (more than 50 km, effective change of residence): it only reduces the n.º 1 supplement when c) fails.
  The n.º 2 cases overlap (a posting in the Regions more than 100 km away fits a) and b)); since a) > b) > c), taking
  the first listed case equals taking the most favourable one (`n2_first_match_eq_max`, `n2_ordered`), so the overlap is harmless.
  n.º 6 (automatic updating) makes the amounts the DB-text values, i.e. a starting point; n.º 7 (higher value by
  despacho) is an optional input that replaces the amount. n.º 5 (proof) is a Bool input.
* DL 172/94 art. 10: the date from which the residence is no longer more than 50 km away is an input; the right lapses
  from the later of that date and two years after acquisition.
* DL 352-A/88 art. 22 n.º 2: a transfer needs authorisation when the block is ≥ 5 % of capital, and in any case must
  leave the nominative shares at ≥ 51 % (art. 21 n.º 2).
* DL 156/98 art. 4: microorganism counts per ml are naturals; "não devem ultrapassar / não pode exceder" = ≤. Art. 12
  n.º 3 pH in tenths (≤ 95). The treatments of art. 6 n.º 1 b), c), d) (outside the batch) are Bool inputs.
* DL 193/2001 art. 17: shares in percent; rounding of the split is not stated.

## Findings
None.

## Notes (not findings)
* DL 193/2001 art. 16 still gives competence to the DGTT and its director-general, while art. 10 (vigor 2014-03-16)
  already names the IMT, I. P.; art. 17 also allots 20 % to the DGTT. Outdated naming, not a gap in the rule.
* DL 193/2001 art. 15: every collective frame is exactly twice the singular one (`collective_double`).
* DL 193/2001 art. 17: the shares add up to 100 % (`split_total`).
* DLR 19/2011/A art. 18 (read in this session) revokes Portaria 79/2004; art. 16 n.º 3 keeps recognitions made under it.
* DL 172/94 art. 10: within the first two years the right never lapses for loss of distance (`art10_two_year_floor`).

## Left out / triaged
DL 193/2001 art. 16, DL 44/2002 art. 5 and art. 13 (competences only: triaged `organisational`). DL 172/94 art. 7
n.º 5 content of the proof portaria; DL 156/98 art. 3 n.º 4 (publication procedure); DL 122/2002 art. 5 rate levels
(not fixed in the text).
-/

namespace Law.Acts.Varios.P1873

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- A deadline ending on `due` is met by an act on `act` when `act ≤ due`. -/
def metBy (act due : Date) : Bool := decide (act ≤ due)

/-! ## DLR 19/2011/A -/

/-- Source: DLR 19/2011/A [corpo] art. 16 n.º 2 (vigor 1900-01-01). Last day for holders of a card issued before
entry into force (`entry`) to request the distintivo of art. 7 n.º 1: 90 days after entry into force. -/
def distintivoDeadline (entry : Date) : Date := entry.addDays 90

/-- Source: DLR 19/2011/A [corpo] art. 16 n.º 1, 2 (vigor 1900-01-01). A holder of a previously issued card may keep
working; the n.º 2 duty is to request the distintivo (with a copy of the card) within the deadline. -/
def oldCardHolderCompliant (entry : Date) (requestedOn : Option Date) (copyOfCardAttached : Bool) : Bool :=
  match requestedOn with
  | some d => metBy d (distintivoDeadline entry) && copyOfCardAttached
  | none => false

/-- Source: DLR 19/2011/A [corpo] art. 16 n.º 3 (vigor 1900-01-01). A course keeps its recognised study-plan
equivalence when it was recognised before entry into force by a despacho under Portaria 79/2004. -/
def courseKeepsEquivalence (recognisedByDespachoUnderP79 : Bool) (recognisedOn entry : Date) : Bool :=
  recognisedByDespachoUnderP79 && decide (recognisedOn < entry)

/-- Publication date of DLR 19/2011/A (DR header, 2011-06-16). -/
def dlr19Publication : Date := ⟨2011, 6, 16⟩

/-- Source: DLR 19/2011/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). Maximum deadline for the implementing
regulations: 30 days after publication. -/
def regulationDeadline : Date := dlr19Publication.addDays 30

structure Signatories where
  tourism : Bool
  labour : Bool
  environment : Bool
  deriving Repr

/-- Source: DLR 19/2011/A [corpo] art. 17 n.º 1, 2 (vigor 1900-01-01). The portaria is joint (tourism and labour);
when it regulates certification for nature reserves, the environment member must also sign. -/
def portariaProperlyIssued (s : Signatories) (regulatesNatureReserves : Bool) : Bool :=
  s.tourism && s.labour && (!regulatesNatureReserves || s.environment)

theorem regulationDeadline_val : regulationDeadline = ⟨2011, 7, 16⟩ := by decide +kernel

/-! ## DL 352-A/88 -/

/-- Source: DL 352-A/1988 [corpo] art. 9 n.º 1, 2 (vigor 2017-11-19). Acts constituting, modifying or extinguishing a
trust must be registered within two months counted from the trust's creation. -/
def trustRegistrationTimely (created : Date) (registeredOn : Option Date) : Bool :=
  match registeredOn with
  | some d => metBy d (addMonths created 2)
  | none => false

/-- Source: DL 352-A/1988 [corpo] art. 17 (vigor 1900-01-01). At date `t` the authorisation has lapsed when the
applicants expressly renounced it, or the company/branch was not incorporated within six months, or did not start
activity within twelve months, both counted from the notification of the decision granting it. -/
def authorisationLapsed (notified t : Date) (renounced : Bool) (incorporatedOn startedOn : Option Date) : Bool :=
  let late (due : Date) (done : Option Date) : Bool :=
    decide (due < t) && (match done with | some d => !metBy d due | none => true)
  renounced || late (addMonths notified 6) incorporatedOn || late (addMonths notified 12) startedOn

inductive CompanyForm | sociedadeAnonima | other
  deriving DecidableEq, Repr

/-- Source: DL 352-A/1988 [corpo] art. 21 n.º 1, 2 (vigor 1900-01-01). Companies of art. 13 n.º 1 must be sociedades
anónimas with nominative shares making up at least 51 % of the share capital. -/
def formCompliant (form : CompanyForm) (capital nominative : Cents) : Bool :=
  form == .sociedadeAnonima && decide (51 * capital ≤ 100 * nominative)

/-- Source: DL 352-A/1988 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Any number of shareholders is allowed (no
minimum, including a single shareholder). -/
def shareholderCountAllowed (_n : Nat) : Bool := true

/-- Source: DL 352-A/1988 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Transfer of nominative shares: authorisation by
the Governo Regional da Madeira when the block is ≥ 5 % of capital; in every case the 51 % floor of art. 21 n.º 2 must
still hold after the transfer. -/
def transferAllowed (capital block nominativeAfter : Cents) (authorised : Bool) : Bool :=
  (decide (100 * block < 5 * capital) || authorised) && decide (51 * capital ≤ 100 * nominativeAfter)

/-- Source: DL 352-A/1988 [corpo] art. 23 (vigor 2002-01-01). Minimum share capital (the actual amount is fixed by
the Governo Regional, with this floor): 99 759,58 €. -/
def minCapital : Cents := 9975958

/-- Source: DL 352-A/1988 [corpo] art. 23 (vigor 2002-01-01). The capital fixed by the Government must respect the
floor. -/
def capitalCompliant (capital : Cents) : Bool := decide (minCapital ≤ capital)

/-! ## DL 172/94 -/

/-- Amounts in 10⁻⁴ € (hundredths of a cent). -/
abbrev Micro := Int

/-- Source: DL 172/1994 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Full supplement: 329,43 €. -/
def fullAmount : Micro := 3294300
/-- Source: DL 172/1994 [corpo] art. 7 n.º 2 a) (vigor 1900-01-01). 282,37 € (Regions case). -/
def regionsAmount : Micro := 2823700
/-- Source: DL 172/1994 [corpo] art. 7 n.º 2 b) (vigor 1900-01-01). 235,20 € (more than 100 km). -/
def over100Amount : Micro := 2352000
/-- Source: DL 172/1994 [corpo] art. 7 n.º 2 c) (vigor 1900-01-01). 188,25 € (more than 50 km). -/
def over50Amount : Micro := 1882500

structure ResidenceCase where
  distanceKm : Nat               -- distance from the posting to the habitual residence locality
  movedResidence : Bool          -- n.º 1 b)
  accompaniedByFamily : Bool     -- n.º 1 c)
  hasFamily : Bool               -- n.º 3
  regionsCase : Bool             -- n.º 2 a): posted in Azores/Madeira, or resident there and posted to the mainland
  ownHomeWithin50 : Bool         -- n.º 4 a): militar or spouse owns a home within 50 km
  perDiemEntitled : Bool         -- n.º 4 b)
  spouseSameSubsidy : Bool       -- n.º 4 c)
  proofPresented : Bool          -- n.º 5
  exceptionalAmount : Option Micro -- n.º 7: higher value fixed by joint despacho
  deriving Repr

/-- Source: DL 172/1994 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Reduced amount when not accompanied by the family,
first listed applicable case (`none` if none applies). -/
def n2Amount (c : ResidenceCase) : Option Micro :=
  if c.regionsCase then some regionsAmount
  else if c.distanceKm > 100 then some over100Amount
  else if c.distanceKm > 50 then some over50Amount
  else none

/-- Source: DL 172/1994 [corpo] art. 7 n.º 1-3 (vigor 1900-01-01). Amount before exclusions (10⁻⁴ €): full amount
with the family; the n.º 2 amount without it; that amount less 25 % when there is no family (n.º 3). -/
def baseAmount (c : ResidenceCase) : Micro :=
  if c.hasFamily && c.accompaniedByFamily then fullAmount
  else
    let r := (n2Amount c).getD 0
    if c.hasFamily then r else r * 3 / 4

/-- Source: DL 172/1994 [corpo] art. 7 n.º 1, 4, 5, 7 (vigor 1900-01-01). Monthly residence supplement (10⁻⁴ €):
requires more than 50 km and an effective change of residence; nothing in the n.º 4 cases or without proof (n.º 5);
a higher value fixed by despacho (n.º 7) replaces the amount. -/
def residenceSupplement (c : ResidenceCase) : Micro :=
  if c.ownHomeWithin50 || c.perDiemEntitled || c.spouseSameSubsidy || !c.proofPresented then 0
  else if !(c.distanceKm > 50 && c.movedResidence) then 0
  else
    match c.exceptionalAmount with
    | some v => if v > baseAmount c then v else baseAmount c
    | none => baseAmount c

/-- The n.º 2 cases overlap, but the first listed case is always the largest applicable one. -/
theorem n2_first_match_eq_max (c : ResidenceCase) :
    n2Amount c = some (if c.regionsCase then regionsAmount
      else if c.distanceKm > 100 then over100Amount else over50Amount) ∨ n2Amount c = none := by
  unfold n2Amount; split <;> (try split) <;> (try split) <;> simp_all

theorem n2_ordered : over50Amount < over100Amount ∧ over100Amount < regionsAmount ∧ regionsAmount < fullAmount := by
  decide

/-- n.º 3: the 25 % reduction of 282,37 € and 188,25 € is not a whole number of cents. -/
theorem n3_not_whole_cents : (regionsAmount * 3 / 4) % 100 ≠ 0 ∧ (over50Amount * 3 / 4) % 100 ≠ 0 ∧
    regionsAmount * 3 % 4 = 0 ∧ over50Amount * 3 % 4 = 0 := by decide

/-- Without the family (or with none) the amount never exceeds the full n.º 1 amount. -/
theorem base_le_full (c : ResidenceCase) : baseAmount c ≤ fullAmount := by
  unfold baseAmount n2Amount
  split
  · exact Int.le_refl _
  · repeat' split
    all_goals simp [fullAmount, regionsAmount, over100Amount, over50Amount]

/-- Source: DL 172/1994 [corpo] art. 10 n.º 1, 2 (vigor 2024-10-05). The right (alojamento or supplement) is
acquired on the day the militar presents himself (`acquired`) and lasts while the posting subsists; it lapses from
the moment the habitual residence is no longer more than 50 km away (`distanceLostOn`), but never before two years
after acquisition. -/
def rightHolds (acquired t : Date) (postingSubsists : Bool) (distanceLostOn : Option Date) : Bool :=
  decide (acquired ≤ t) && postingSubsists &&
    (match distanceLostOn with
     | some l => !(decide (l ≤ t) && decide (addMonths acquired 24 ≤ t))
     | none => true)

theorem art10_two_year_floor (a t : Date) (l : Option Date) (h1 : a ≤ t) (h2 : t < addMonths a 24) :
    rightHolds a t true l = true := by
  unfold rightHolds
  have h3 : ¬ addMonths a 24 ≤ t := fun h => by
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 h)
  cases l <;> simp [h1, h3]

/-! ## DL 209/98 -/

/-- Source: DL 209/1998 [decreto] art. 4 n.º 1 (vigor 1999-04-26). Holders of an examiner credential must attend the
update course within two years of entry into force (`entry`, a parameter) to revalidate it. -/
def examinerCourseDeadline (entry : Date) : Date := addMonths entry 24

/-- Source: DL 209/1998 [decreto] art. 4 n.º 1, 2 (vigor 1999-04-26). A credential existing at entry into force is
valid at `t` only until the end of the period; its revalidation requires the course within that period. -/
def oldCredentialValid (entry t : Date) : Bool := metBy t (examinerCourseDeadline entry)

def revalidationAvailable (entry : Date) (courseOn : Option Date) : Bool :=
  match courseOn with
  | some d => metBy d (examinerCourseDeadline entry)
  | none => false

/-! ## DL 156/98 -/

inductive WaterOrigin | portuguese | thirdCountryImport
  deriving DecidableEq, Repr

inductive Recogniser | ministerOnIgmProposal | igm
  deriving DecidableEq, Repr

/-- Source: DL 156/1998 [decreto] art. 3 n.º 1, 2 (vigor 1900-01-01). Natural mineral (and spring) waters extracted
in Portugal are recognised by the Minister of the Economy on IGM proposal; natural mineral waters imported directly
from a third country are recognised by the IGM, on certification by the origin country. -/
def recogniser : WaterOrigin → Recogniser
  | .portuguese => .ministerOnIgmProposal
  | .thirdCountryImport => .igm

/-- Source: DL 156/1998 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The origin-country certificate may be valid for
at most five years. -/
def certificateValidityOk (issued expires : Date) : Bool := metBy expires (addMonths issued 60)

/-- Source: DL 156/1998 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A new recognition is needed unless the
certificate is renewed before the end of its term. -/
def newRecognitionNeeded (expires : Date) (renewedOn : Option Date) : Bool :=
  match renewedOn with
  | some d => !decide (d < expires)
  | none => true

/-- Counts per ml at 20-22 °C (72 h) and 37 °C (24 h). -/
structure MicroCounts where
  at22 : Nat
  at37 : Nat
  deriving Repr

/-- Source: DL 156/1998 [decreto] art. 4 n.º 3 (vigor 1900-01-01). At the source: at most 20/ml at 20-22 °C and
5/ml at 37 °C. -/
def sourceCountsOk (c : MicroCounts) : Bool := decide (c.at22 ≤ 20) && decide (c.at37 ≤ 5)

/-- Source: DL 156/1998 [decreto] art. 4 n.º 4 (vigor 1900-01-01). After bottling (measured within the 12 hours
after bottling, water kept at 4 ± 1 °C): at most 100/ml at 20-22 °C and 20/ml at 37 °C. -/
def bottledCountsOk (c : MicroCounts) (measuredWithinHours : Nat) (keptAt4 : Bool) : Bool :=
  decide (measuredWithinHours ≤ 12) && keptAt4 && decide (c.at22 ≤ 100) && decide (c.at37 ≤ 20)

structure AbsenceTests where
  parasitesPathogens : Bool        -- a) any present
  coliformsIn250ml : Bool          -- b) E. coli, other coliforms, faecal streptococci in 250 ml
  sulphiteReducersIn50ml : Bool    -- c) in 50 ml
  pseudomonasIn250ml : Bool        -- d) in 250 ml
  deriving Repr

/-- Source: DL 156/1998 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Both at the source and on the market the water
must be free of every listed organism (in the stated sample volumes). -/
def absenceOk (a : AbsenceTests) : Bool :=
  !a.parasitesPathogens && !a.coliformsIn250ml && !a.sulphiteReducersIn50ml && !a.pseudomonasIn250ml

inductive MineralName | natural | gasosa | reforcadaGasNatural | gaseificada
  deriving DecidableEq, Repr

structure MineralLabel where
  name : MineralName
  usesGasocarbonica : Bool        -- n.º 3 replacement of «gasosa»
  degassingMention : Bool         -- «totalmente/parcialmente desgaseificada»
  composition : Bool              -- n.º 5 a)
  sourceAndPlace : Bool           -- n.º 5 b)
  treatmentInfo : Bool            -- n.º 5 c)
  deriving Repr

/-- Source: DL 156/1998 [decreto] art. 8 n.º 2-5 (vigor 1900-01-01). Label check: «gasocarbónica» only for a
gasosa water with more than 250 mg/l free CO₂; the degassing mention is required after the art. 6 n.º 1 d)
treatment; composition and source always; treatment information when an art. 6 n.º 1 b)/c) treatment was applied. -/
def mineralLabelOk (l : MineralLabel) (freeCO2mgPerL : Nat) (treatedD treatedBC : Bool) : Bool :=
  (!l.usesGasocarbonica || (l.name == .gasosa && decide (freeCO2mgPerL > 250))) &&
  (!treatedD || l.degassingMention) &&
  l.composition && l.sourceAndPlace && (!treatedBC || l.treatmentInfo)

inductive SpringName | nascente | nascenteGaseificada
  deriving DecidableEq, Repr

/-- Source: DL 156/1998 [decreto] art. 12 n.º 2-4 (vigor 1900-01-01). Spring water: the art. 4 microbiological rules
(at the source here), no organoleptic defects, drinking-water quality except pH, which may not exceed 9,5 (pH in
tenths), and only art. 6 treatments. -/
def springWaterOk (src : MicroCounts) (abs : AbsenceTests) (noOrganolepticDefect drinkingQualityExceptPh : Bool)
    (phTenths : Nat) (onlyArt6Treatments : Bool) : Bool :=
  sourceCountsOk src && absenceOk abs && noOrganolepticDefect && drinkingQualityExceptPh &&
    decide (phTenths ≤ 95) && onlyArt6Treatments

/-- Source: DL 156/1998 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Sales denomination of spring water according to
whether it is carbonated. -/
def springName (carbonated : Bool) : SpringName := if carbonated then .nascenteGaseificada else .nascente

/-- Source: DL 156/1998 [decreto] art. 16 (vigor 1900-01-01). In force the day after publication (1998-06-06). -/
def dl156EntryIntoForce : Date := (⟨1998, 6, 6⟩ : Date).addDays 1

/-- Source: DL 156/1998 [decreto] art. 16 (vigor 1900-01-01). Products placed on the market up to 1998-10-28 and
produced and labelled under the former law may still be sold. -/
def oldStockMaySell (placedOnMarket : Date) (producedLabelledUnderOldLaw : Bool) : Bool :=
  producedLabelledUnderOldLaw && metBy placedOnMarket ⟨1998, 10, 28⟩

theorem dl156_entry_val : dl156EntryIntoForce = ⟨1998, 6, 7⟩ := by decide +kernel

/-! ## DL 193/2001 -/

/-- Source: DL 193/2001 [corpo] art. 10 n.º 1 (vigor 2014-03-16). Providers established in Portugal must report a
change to art. 4 n.º 1 a)-c) data, or cessation of activity, to the IMT (or the regional authority) within 30 days of
its occurrence. -/
def infoDutyMet (establishedInPortugal : Bool) (occurred : Date) (reportedOn : Option Date) : Bool :=
  !establishedInPortugal ||
    (match reportedOn with
     | some d => metBy d (occurred.addDays 30)
     | none => false)

inductive Infraction | noAccess | infoDuty | unapprovedVehicle | noSticker | noRegister
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 193/2001 [corpo] art. 15 n.º 1 a)-e) (vigor 2014-03-16). Coima frames (cents) for natural persons
(`collective = false`) and legal persons. -/
def coima : Infraction → Bool → Frame
  | .noAccess, false => ⟨75000, 200000⟩
  | .noAccess, true => ⟨150000, 400000⟩
  | .infoDuty, false => ⟨10000, 30000⟩
  | .infoDuty, true => ⟨20000, 60000⟩
  | .unapprovedVehicle, false => ⟨10000, 30000⟩
  | .unapprovedVehicle, true => ⟨20000, 60000⟩
  | .noSticker, false => ⟨7500, 22500⟩
  | .noSticker, true => ⟨15000, 45000⟩
  | .noRegister, false => ⟨10000, 30000⟩
  | .noRegister, true => ⟨20000, 60000⟩

/-- Source: DL 193/2001 [corpo] art. 15 n.º 2 (vigor 2014-03-16). Negligence and attempt are punishable (general
terms). -/
def punishable (_negligent _attempt : Bool) : Bool := true

theorem collective_double (i : Infraction) :
    (coima i true).lo = 2 * (coima i false).lo ∧ (coima i true).hi = 2 * (coima i false).hi := by
  cases i <;> decide

inductive Recipient | dgtt | inspectingEntity | state | region
  deriving DecidableEq, Repr

/-- Source: DL 193/2001 [corpo] art. 17 n.º 1, 2 (vigor 2014-03-16). Share (percent) of the coima proceeds: 20 %
DGTT, 20 % inspecting entity, 60 % State; coimas collected by regional authorities go wholly to the Region. -/
def proceedsShare (collectedByRegion : Bool) : Recipient → Nat
  | .region => if collectedByRegion then 100 else 0
  | .dgtt => if collectedByRegion then 0 else 20
  | .inspectingEntity => if collectedByRegion then 0 else 20
  | .state => if collectedByRegion then 0 else 60

theorem split_total (b : Bool) :
    proceedsShare b .dgtt + proceedsShare b .inspectingEntity + proceedsShare b .state + proceedsShare b .region
      = 100 := by cases b <;> decide

/-- Source: DL 193/2001 [corpo] art. 23 (vigor 1900-01-01). In force 30 days after publication (2001-06-26). -/
def dl193EntryIntoForce : Date := (⟨2001, 6, 26⟩ : Date).addDays 30

theorem dl193_entry_val : dl193EntryIntoForce = ⟨2001, 7, 26⟩ := by decide +kernel

/-! ## DL 44/2002 -/

/-- Source: DL 44/2002 [corpo] art. 24 (vigor 1900-01-01). In force 30 days after publication (2002-03-02). -/
def dl44EntryIntoForce : Date := (⟨2002, 3, 2⟩ : Date).addDays 30

theorem dl44_entry_val : dl44EntryIntoForce = ⟨2002, 4, 1⟩ := by decide +kernel

/-! ## DL 122/2002 -/

inductive RateKind | fixed | indexed | zeroCoupon
  deriving DecidableEq, Repr

inductive Periodicity | quarterly | semiannual | annual
  deriving DecidableEq, Repr

inductive Settlement | atMaturity | capitalisedToRedemption
  deriving DecidableEq, Repr

structure Series where
  termMonths : Nat
  rate : RateKind
  periodicity : Option Periodicity   -- `none` for zero-coupon issues (no periodic interest)
  settlement : Settlement
  deriving Repr

/-- Source: DL 122/2002 [corpo] art. 5 n.º 1-4 (vigor 1900-01-01). A series is admissible when its redemption term is
at most 20 years and, if it bears interest (fixed or indexed rate), the interest falls due quarterly, semiannually or
annually; interest may be paid at each due date or capitalised and paid at redemption (every `Settlement`). -/
def seriesAdmissible (s : Series) : Bool :=
  decide (s.termMonths ≤ 240) &&
    (match s.rate with
     | .zeroCoupon => true
     | _ => s.periodicity.isSome)

end Law.Acts.Varios.P1873
