import Law.Common

/-!
# Varios batch 2010: DL 73/2024 arts. 3, 4, 6; DL 117/2024 arts. 3-A, 4; DL 60/2024 arts. 4, 8;
# DL 1/2025 arts. 3, 7; DL 82/2025 art. 4; Decreto do PR 70/2019 art. 2; DR 8/1990 arts. 2, 8

## Articles formalized
* DL 73/2024 art. 3 (Passe Ferroviário Verde valid 30 consecutive days from purchase), art. 4 (flat 20 € VAT
  included, no stacking of discounts, operators' shares add up to the price), art. 6 (Passe Ferroviário Nacional
  valid until 2024-10-31).
* DL 117/2024 art. 3-A (effects from 2024-12-31, four-year term, procedures started inside the term keep the regime,
  extension needs the report presented and discussed in the AR), art. 4 (entry into force 30 days after publication;
  RJIGT art. 199 the day after publication).
* DL 60/2024 art. 4 (death 250 × RMMG; permanent invalidity 150 × RMMG + 2,8 × RMMG per remaining year of service,
  capped at 250 × RMMG; remainder paid if death follows; RMMG at the date of the facts), art. 8 (retroactivity of two
  years for military of the Armed Forces, with deduction of DL 503/99 indemnities).
* DL 1/2025 art. 3 n.º 1 (2025 revision of the TRU levels: level 5 = BRAP, levels 6 to 39 + 56,58 €, above 39
  + 2,15 %), art. 7 n.º 1 (ajudas de custo indexed to the TRU + 5 %).
* DL 82/2025 art. 4 n.ºs 1, 2 (nine listed municipalities may join within 16 months, by AM deliberation on CM
  proposal; communication within 10 days).
* Decreto do PR 70/2019 art. 2 (Portugal's MLI positions): covered treaties (a), the lists of f), g) i), g) ii),
  n) ii), n) iii); the arbitration rules of q) i), q) ii), u) i) to v) and w).
* DR 8/1990 art. 2 n.ºs 1, 4 to 7 (number of receptacles, who pays, who repairs, 30-day term), art. 8 (15-day notice
  before works that remove receptacles).

## Modelling choices and readings
* Money in cents; percentages applied exactly, so revised values are in units of 10⁻⁵ cent (DL 1/2025 does not say
  how to round). DL 60/2024 amounts are in tenths of a cent (index 2,8 = 28 tenths).
* DL 73/2024 art. 3: «30 dias consecutivos a partir da data da sua aquisição» is read with the purchase day as day 1
  (last valid day = purchase + 29). The other reading (purchase day not counted) gives one more day.
* DL 117/2024 art. 3-A n.º 2: «quatro anos contados a partir da data da respetiva produção de efeitos»: both readings
  are given (effects day counted: last day 2028-12-30; not counted: 2028-12-31), `lastDay`.
* "N dias após / no prazo de N dias a contar de" a date: last day = date + N (start day not counted).
* DL 60/2024: years of service still possible are whole years (input); the text does not address fractions. Neither
  DL 60/2024 nor DL 82/2025 has an entry-into-force article in the DB, so that date is a parameter. Art. 8 n.º 1:
  «dois anos antes» = same day and month two years earlier; for militarizados (art. 1 n.º 2) n.º 1 gives no
  retroactivity, so they are covered only for facts from entry into force. Art. 8 n.º 2: the deduction is read as
  floored at zero (nothing says a negative balance is reclaimed).
* DL 82/2025 art. 4 n.º 1: «16 meses a contar da entrada em vigor» ends on the corresponding day 16 months later
  (clipped to month end), inclusive.
* DR 8/1990 art. 2 n.º 7: the 30-day term covers repair and placement in buildings in places where placement was not
  obligatory, counted from the operator's notice.

## Findings
none.

## Notes (not findings)
* DL 117/2024: effects from 2024-12-31 (art. 3-A n.º 4) but general entry into force 2025-01-29 (art. 4 n.º 1, DR date
  2024-12-30): the regime has 29 days of retroactive effect; RJIGT art. 199 enters into force exactly on the effects
  date (`art199_entry_eq_effects`, `entry_after_effects`). Deliberate, not a defect.
* DL 73/2024: the Verde pass produces effects from 2024-10-21 (art. 8, read in this session) while the Nacional pass
  stays valid until 2024-10-31 (art. 6): an 11-day overlap (`overlap_days`). A transition, not a conflict.
* DL 1/2025 art. 3: the update keeps the TRU strictly increasing across levels 39/40 only if level 40 is at least
  2 631,63 € (where 2,15 % reaches 56,58 €; `boundary_order_kept`, `boundary_order_can_invert`). That is exactly the
  split point of art. 4 n.ºs 2, 3 (2 631,62 / 2 631,63 €, read in this session). Levels 1 to 4 are not revised by
  art. 3 (the anexo marks them «(a)» BRAP). The anexo in the DB is the version of DL 29-A/2026 (level 5 = 934,99 €),
  not the 2025 revision, and art. 2 (BRAP 878,41 €) is revoked by DL 29-A/2026 art. 7; BRAP is therefore a parameter.
* Decreto do PR 70/2019 art. 2: Canada and Switzerland are listed both in g) i) and in g) ii)
  (`dividend_lists_overlap`); the two lists concern individual provisions, and a treaty may hold several, so this is
  not a contradiction. Lists n) ii) and n) iii) are disjoint (`map_lists_disjoint`); only the United Kingdom treaty is
  in neither (`map_lists_missing`). The text uses «v)» twice (sub-item of u) and the item after u)): DB/drafting slip.

## Left out
DL 1/2025 art. 3 n.º 2 (publication of the anexo), art. 7 n.ºs 2, 3 (limits and update by portaria); DL 82/2025 art. 4
n.º 3 (portaria); DL 60/2024 art. 4 beneficiaries (art. 2); Decreto do PR 70/2019 art. 2 b) to e), h) to m), n) i),
n) iv) to vii), o), p), r) to t), v) (reservations and options with no further decidable content here); DR 8/1990
art. 2 n.ºs 2, 3 (revoked).
-/

namespace Law.Acts.Varios.P2010

open Law

/-! ## DL 73/2024: Passe Ferroviário Verde -/

/-- Source: DL 73/2024 [corpo] art. 3 (vigor 1900-01-01). Validity of the pass in consecutive days. -/
def verdeValidityDays : Nat := 30

/-- Source: DL 73/2024 [corpo] art. 3 (vigor 1900-01-01). A pass bought on `bought` is valid on day `t` (purchase day
is day 1 of the 30 consecutive days). -/
def verdeValidOn (bought t : Date) : Bool :=
  decide (bought.toDays ≤ t.toDays) && decide (t.toDays < bought.toDays + verdeValidityDays)

/-- Source: DL 73/2024 [corpo] art. 3 (vigor 1900-01-01). Last valid day under the reading used here. -/
def verdeLastDay (bought : Date) : Date := bought.addDays (verdeValidityDays - 1)

/-- A pass bought on 2024-10-21 is valid through 2024-11-19 and not on 2024-11-20. -/
theorem verde_window_example :
    verdeLastDay ⟨2024, 10, 21⟩ = ⟨2024, 11, 19⟩ ∧ verdeValidOn ⟨2024, 10, 21⟩ ⟨2024, 11, 19⟩ = true ∧
      verdeValidOn ⟨2024, 10, 21⟩ ⟨2024, 11, 20⟩ = false := by decide

/-- Source: DL 73/2024 [corpo] art. 4 (vigor 2026-09-26). Price of the pass in cents, VAT included, the same for every
buyer: discounts the buyer may hold elsewhere do not stack on it. -/
def verdePrice (_otherDiscountEntitlement : Bool) : Cents := 2000

theorem verde_price_flat (a b : Bool) : verdePrice a = verdePrice b := rfl

/-- Source: DL 73/2024 [corpo] art. 4 (vigor 2026-09-26). The operators' agreed shares must split exactly the price. -/
def validOperatorSplit (shares : List Cents) : Prop :=
  (∀ s ∈ shares, 0 ≤ s) ∧ shares.foldr (· + ·) 0 = verdePrice false

/-- Source: DL 73/2024 [corpo] art. 6 (vigor 1900-01-01). Last day of validity of the Passe Ferroviário Nacional. -/
def nacionalLastDay : Date := ⟨2024, 10, 31⟩

/-- Source: DL 73/2024 [corpo] art. 6 (vigor 1900-01-01). The Nacional pass is still valid on `t`. -/
def nacionalValidOn (t : Date) : Bool := decide (t ≤ nacionalLastDay)

/-- Source: DL 73/2024 [corpo] art. 8 (vigor 1900-01-01). Effects date of DL 73/2024 (outside this batch). -/
def verdeEffects : Date := ⟨2024, 10, 21⟩

theorem overlap_days : nacionalLastDay.toDays + 1 - verdeEffects.toDays = 11 := by decide

/-! ## DL 117/2024: term of the RJIGT amendment -/

/-- Publication date of DL 117/2024 (DR n.º 252/2024 of 2024-12-30, header shown by `show`). -/
def pub117 : Date := ⟨2024, 12, 30⟩

/-- Source: DL 117/2024 [corpo] art. 4 n.º 1 (vigor 1900-01-01). General entry into force: 30 days after publication. -/
def entry117 : Date := pub117.addDays 30

/-- Source: DL 117/2024 [corpo] art. 4 n.º 2 (vigor 1900-01-01). RJIGT art. 199 enters into force the day after
publication. -/
def entryArt199 : Date := pub117.addDays 1

/-- Source: DL 117/2024 [corpo] art. 3-A n.º 4 (vigor 2025-04-14). Effects date. -/
def effects117 : Date := ⟨2024, 12, 31⟩

/-- Source: DL 117/2024 [corpo] art. 3-A n.º 2 (vigor 2025-04-14). Four-year term from the effects date; `countStart`
chooses whether the effects day is the first day of the term. -/
def lastDay (countStart : Bool) : Date :=
  if countStart then ⟨2028, 12, 30⟩ else ⟨2028, 12, 31⟩

/-- Source: DL 117/2024 [corpo] art. 3-A n.ºs 2, 3 (vigor 2025-04-14). The regime governs an act on day `t` for a
procedure started on `procStart`: inside the term, or for a procedure started inside the term under the decree. -/
def regimeGoverns (countStart : Bool) (procStart t : Date) (startedUnderDecree : Bool) : Bool :=
  (decide (effects117 ≤ t) && decide (t ≤ lastDay countStart)) ||
  (startedUnderDecree && decide (effects117 ≤ procStart) && decide (procStart ≤ lastDay countStart))

/-- Source: DL 117/2024 [corpo] art. 3-A n.º 1 (vigor 2025-04-14). Extension is preceded by a Government evaluation
report presented and discussed in the AR. -/
def extensionAllowed (reportPresented reportDiscussed reportGroundsDecision : Bool) : Bool :=
  reportPresented && reportDiscussed && reportGroundsDecision

theorem art199_entry_eq_effects : entryArt199 = effects117 := by decide +kernel

theorem entry_after_effects : entry117 = ⟨2025, 1, 29⟩ ∧ entry117.toDays - effects117.toDays = 29 := by
  decide +kernel

/-- A procedure started inside the term stays under the regime after the term ends. -/
theorem started_inside_survives (cs : Bool) (p t : Date) (hp1 : effects117 ≤ p) (hp2 : p ≤ lastDay cs) :
    regimeGoverns cs p t true = true := by
  simp [regimeGoverns, hp1, hp2]

/-! ## DL 60/2024: special compensation of military personnel -/

/-- Source: DL 60/2024 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Death compensation, in tenths of a cent:
250 × RMMG (RMMG in cents, at the date of the facts, n.º 5). -/
def deathComp (rmmg : Cents) : Int := 2500 * rmmg

/-- Source: DL 60/2024 [corpo] art. 4 n.ºs 2, 3 (vigor 1900-01-01). Invalidity multiple of the RMMG in tenths:
150 plus 2,8 per year of service still possible before the age limit for the reserve, capped at 250. -/
def invalidityTenths (yearsLeft : Nat) : Nat := min 2500 (1500 + 28 * yearsLeft)

/-- Source: DL 60/2024 [corpo] art. 4 n.ºs 2, 3, 5 (vigor 1900-01-01). Permanent invalidity compensation in tenths of
a cent. -/
def invalidityComp (rmmg : Cents) (yearsLeft : Nat) : Int := rmmg * (invalidityTenths yearsLeft : Int)

/-- Source: DL 60/2024 [corpo] art. 4 n.º 4 (vigor 1900-01-01). If death follows the invalidity from the same facts,
the beneficiaries receive the remaining difference. -/
def deathAfterInvalidity (rmmg : Cents) (yearsLeft : Nat) : Int :=
  deathComp rmmg - invalidityComp rmmg yearsLeft

theorem invalidity_between (y : Nat) : 1500 ≤ invalidityTenths y ∧ invalidityTenths y ≤ 2500 := by
  unfold invalidityTenths; omega

/-- The 250 × cap binds from 36 remaining years on (35 years give 248 ×). -/
theorem cap_binds_iff (y : Nat) : invalidityTenths y = 2500 ↔ 36 ≤ y := by
  unfold invalidityTenths; omega

theorem remainder_nonneg (r : Cents) (h : 0 ≤ r) (y : Nat) : 0 ≤ deathAfterInvalidity r y := by
  unfold deathAfterInvalidity deathComp invalidityComp
  unfold Cents at *
  have := (invalidity_between y).2
  have h2 : r * (invalidityTenths y : Int) ≤ r * 2500 :=
    Int.mul_le_mul_of_nonneg_left (by omega) h
  omega

theorem invalidity_plus_remainder (r : Cents) (y : Nat) :
    invalidityComp r y + deathAfterInvalidity r y = deathComp r := by
  unfold deathAfterInvalidity; omega

inductive Personnel | military | militarized
  deriving DecidableEq, Repr

/-- Source: DL 60/2024 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The decree covers facts on `facts` given its entry into
force `entry` (a parameter): from two years before for military of the Armed Forces, from entry otherwise. -/
def coversInTime (p : Personnel) (entry facts : Date) : Bool :=
  decide (entry ≤ facts) || (p == .military && decide ((⟨entry.y - 2, entry.m, entry.d⟩ : Date) ≤ facts))

/-- Source: DL 60/2024 [corpo] art. 8 n.º 2 (vigor 1900-01-01). For retroactive facts, the DL 503/99 indemnity already
received for the same facts is deducted (floored at zero). -/
def payable (entry facts : Date) (comp received503 : Int) : Int :=
  if facts < entry then max 0 (comp - received503) else comp

theorem militarized_no_retro (entry facts : Date) (h : facts < entry) :
    coversInTime .militarized entry facts = false := by
  simp only [coversInTime]
  have : ¬ entry ≤ facts := fun h2 => by
    change entry.key ≤ facts.key at h2
    change facts.key < entry.key at h
    omega
  simp [this]

/-! ## DL 1/2025: TRU revision and ajudas de custo -/

/-- Source: DL 1/2025 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Revised amount of a TRU level, in 10⁻⁵ cent, from the
old amount `old` (cents) and the BRAP (cents, parameter): level 5 → BRAP; levels 6 to 39 → + 56,58 €; above 39 →
+ 2,15 %. Levels 1 to 4 are not revised by this article (`none`). -/
def revisedLevel (brap : Cents) (level : Nat) (old : Cents) : Option Int :=
  if level = 5 then some (brap * 100000)
  else if 6 ≤ level ∧ level ≤ 39 then some ((old + 5658) * 100000)
  else if 39 < level then some (old * 102150)
  else none

theorem levels_below_5_unrevised (b o : Cents) (l : Nat) (h : l < 5) : revisedLevel b l o = none := by
  unfold revisedLevel
  have h1 : l ≠ 5 := by omega
  have h2 : ¬ (6 ≤ l ∧ l ≤ 39) := by omega
  have h3 : ¬ 39 < l := by omega
  simp [h1, h2, h3]

/-- The jump 39 → 40 stays increasing whenever level 40 is at least 2 631,63 €. -/
theorem boundary_order_kept (b old39 old40 : Cents) (h : old39 < old40) (h40 : 263163 ≤ old40) :
    ∃ v39 v40, revisedLevel b 39 old39 = some v39 ∧ revisedLevel b 40 old40 = some v40 ∧ v39 < v40 := by
  refine ⟨(old39 + 5658) * 100000, old40 * 102150, by simp [revisedLevel], by simp [revisedLevel], ?_⟩
  unfold Cents at *; omega

/-- Below that point the uniform increment can overtake the percentage. -/
theorem boundary_order_can_invert :
    ∃ old39 old40 : Cents, old39 < old40 ∧
      ∃ v39 v40, revisedLevel 0 39 old39 = some v39 ∧ revisedLevel 0 40 old40 = some v40 ∧ v40 < v39 :=
  ⟨99999, 100000, by decide, (99999 + 5658) * 100000, 100000 * 102150, by decide, by decide, by decide⟩

/-- Source: DL 1/2025 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Ajudas de custo referenced to the annual pay update or
to the TRU levels rise 5 % (result in 10⁻⁵ cent); others are not touched by this rule (`none`). -/
def updatedAllowance (indexedToTRU : Bool) (old : Cents) : Option Int :=
  if indexedToTRU then some (old * 105000) else none

/-! ## DL 82/2025: joining the southern Grande Porto water system -/

inductive Municipality
  | mangualde | nelas | oliveiraDeFrades | penalvaDoCastelo | saoPedroDoSul | satao | valeDeCambra | viseu
  | vouzela | other
  deriving DecidableEq, Repr

/-- Source: DL 82/2025 [corpo] art. 4 n.º 1 (vigor 2026-08-05). Municipalities given the right to join. -/
def listed (m : Municipality) : Bool := m != .other

/-- Add calendar months, clipping the day to the month's end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 82/2025 [corpo] art. 4 n.º 1 (vigor 2026-08-05). Joining is valid when a listed municipality's
assembly deliberates, on the câmara's proposal, within 16 months of entry into force (`entry`, a parameter). -/
def mayJoin (m : Municipality) (cmProposal : Bool) (entry deliberation : Date) : Bool :=
  listed m && cmProposal && decide (entry ≤ deliberation) && decide (deliberation ≤ addMonths entry 16)

/-- Source: DL 82/2025 [corpo] art. 4 n.º 2 (vigor 2026-08-05). Last day to communicate the deliberation to the
Government member for the environment: 10 days after approval. -/
def communicationDeadline (approval : Date) : Date := approval.addDays 10

example : addMonths ⟨2025, 6, 4⟩ 16 = ⟨2026, 10, 4⟩ := by decide

/-! ## Decreto do PR 70/2019 art. 2: Portugal's MLI positions -/

/-- Jurisdictions of the 79 covered tax agreements listed in art. 2 a). -/
inductive Juris
  | algeria | andorra | austria | bahrain | barbados | belgium | brazil | bulgaria | capeVerde | canada | chile
  | china | colombia | coteDIvoire | croatia | cuba | cyprus | czechia | denmark | estonia | ethiopia | finland
  | france | georgia | germany | greece | guineaBissau | hongKong | hungary | iceland | india | indonesia | ireland
  | israel | italy | japan | korea | kuwait | latvia | lithuania | luxembourg | macau | malta | mexico | moldova
  | montenegro | morocco | mozambique | netherlands | norway | oman | pakistan | panama | peru | poland | qatar
  | romania | russia | sanMarino | saoTome | saudiArabia | senegal | singapore | slovakia | slovenia | southAfrica
  | spain | sweden | switzerland | timorLeste | tunisia | turkey | ukraine | uae | uk | usa | uruguay | venezuela
  | vietnam
  deriving DecidableEq, Repr

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 a) (vigor 1900-01-01). Covered tax agreements,
in the order of i) to lxxix). -/
def covered : List Juris :=
  [algeria, andorra, austria, bahrain, barbados, belgium, brazil, bulgaria, capeVerde, canada, chile, china, colombia,
   coteDIvoire, croatia, cuba, cyprus, czechia, denmark, estonia, ethiopia, finland, france, georgia, germany, greece,
   guineaBissau, hongKong, hungary, iceland, india, indonesia, ireland, israel, italy, japan, korea, kuwait, latvia,
   lithuania, luxembourg, macau, malta, mexico, moldova, montenegro, morocco, mozambique, netherlands, norway, oman,
   pakistan, panama, peru, poland, qatar, romania, russia, sanMarino, saoTome, saudiArabia, senegal, singapore,
   slovakia, slovenia, southAfrica, spain, sweden, switzerland, timorLeste, tunisia, turkey, ukraine, uae, uk, usa,
   uruguay, venezuela, vietnam]

theorem covered_count : covered.length = 79 ∧ covered.Nodup := by decide

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 f) (vigor 1900-01-01). Treaties holding a
provision of MLI art. 7 n.º 2. -/
def pptProvision : List Juris :=
  [andorra, bahrain, barbados, chile, colombia, coteDIvoire, ethiopia, finland, france, georgia, greece, hongKong,
   japan, mexico, moldova, montenegro, oman, panama, peru, qatar, sanMarino, saoTome, saudiArabia, senegal,
   switzerland, timorLeste, uae, vietnam]

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 g) i) (vigor 1900-01-01). Treaties whose dividend
provisions already set a minimum holding period (MLI art. 8 reserved). -/
def dividendHoldingReserved : List Juris :=
  [algeria, andorra, brazil, bulgaria, canada, czechia, hungary, iceland, india, japan, korea, malta, morocco, norway,
   pakistan, poland, romania, russia, slovakia, southAfrica, switzerland, turkey, ukraine, usa]

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 g) ii) (vigor 1900-01-01). Treaties with an MLI
art. 8 n.º 1 provision not covered by the reservation. -/
def dividendNotified : List Juris :=
  [bahrain, barbados, canada, chile, croatia, cuba, ethiopia, finland, georgia, hongKong, israel, kuwait, moldova,
   montenegro, oman, panama, peru, qatar, sanMarino, saoTome, saudiArabia, senegal, slovenia, spain, switzerland,
   timorLeste, uae, uk, uruguay, vietnam]

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 n) ii) (vigor 1900-01-01). Treaties setting a
mutual-agreement filing term shorter than three years. -/
def mapUnder3 : List Juris :=
  [austria, belgium, brazil, capeVerde, canada, france, germany, greece, hungary, indonesia, ireland, italy, korea,
   luxembourg, mozambique, russia, spain, switzerland, tunisia]

open Juris in
/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 n) iii) (vigor 1900-01-01). Treaties setting a
mutual-agreement filing term of at least three years. -/
def mapAtLeast3 : List Juris :=
  [algeria, andorra, bahrain, barbados, bulgaria, chile, china, colombia, coteDIvoire, croatia, cuba, cyprus, czechia,
   denmark, estonia, ethiopia, finland, georgia, guineaBissau, hongKong, iceland, india, israel, japan, kuwait, latvia,
   lithuania, macau, malta, mexico, moldova, montenegro, morocco, netherlands, norway, oman, pakistan, panama, peru,
   poland, qatar, romania, sanMarino, saoTome, saudiArabia, senegal, singapore, slovakia, slovenia, southAfrica,
   sweden, timorLeste, turkey, ukraine, uae, usa, uruguay, venezuela, vietnam]

/-- Filing-term class of a covered treaty under n) ii) / iii). -/
inductive MapTerm | under3 | atLeast3 | unspecified
  deriving DecidableEq, Repr

/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 n) ii), iii) (vigor 1900-01-01). Classification
of a treaty by its mutual-agreement filing term. -/
def mapTerm (j : Juris) : MapTerm :=
  if mapUnder3.contains j then .under3 else if mapAtLeast3.contains j then .atLeast3 else .unspecified

theorem map_lists_disjoint : ∀ j ∈ mapUnder3, j ∉ mapAtLeast3 := by decide

theorem map_lists_missing : covered.filter (fun j => mapTerm j == .unspecified) = [Juris.uk] := by decide

theorem dividend_lists_overlap :
    dividendHoldingReserved.filter (fun j => dividendNotified.contains j) = [Juris.canada, Juris.switzerland] := by
  decide

/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 q) i) (vigor 1900-01-01). Term after which an
unresolved mutual-agreement case may go to arbitration (replaces the two years of MLI art. 19 n.º 1 b)). -/
def arbitrationTermYears : Nat := 3

/-- A case for arbitration under Part VI of the MLI. -/
structure ArbCase where
  /-- Article of the OECD Model the issue is analogous to. -/
  oecdArticle : Nat
  untaxedOnlyByDomesticLaw : Bool
  personSanctionedForFraud : Bool
  involvesAntiAbuseRules : Bool
  arbitrableUnderEUInstrument : Bool
  courtDecisionBeforeRequest : Bool
  submittedBeforeMLIInForce : Bool
  bothAuthoritiesAgree : Bool

/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 q) ii), u) i) to v), w) (vigor 1900-01-01).
Whether an issue may be submitted to arbitration under Portugal's reservations. -/
def arbitrable (c : ArbCase) : Bool :=
  decide (c.oecdArticle = 5 ∨ c.oecdArticle = 7 ∨ c.oecdArticle = 9) && !c.untaxedOnlyByDomesticLaw && !c.personSanctionedForFraud &&
  !c.involvesAntiAbuseRules && !c.arbitrableUnderEUInstrument && !c.courtDecisionBeforeRequest &&
  (!c.submittedBeforeMLIInForce || c.bothAuthoritiesAgree)

/-- Source: Decreto do Presidente da República 70/2019 [corpo] art. 2 q) ii) (vigor 1900-01-01). A court decision on
the issue after the request and before the panel's decision is communicated ends the arbitration. -/
def arbitrationEnds (courtDecisionAfterRequest decisionCommunicated : Bool) : Bool :=
  courtDecisionAfterRequest && !decisionCommunicated

theorem arbitrable_only_5_7_9 (c : ArbCase) (h : arbitrable c = true) :
    c.oecdArticle = 5 ∨ c.oecdArticle = 7 ∨ c.oecdArticle = 9 := by
  unfold arbitrable at h
  revert h
  cases hd : decide (c.oecdArticle = 5 ∨ c.oecdArticle = 7 ∨ c.oecdArticle = 9)
  · simp
  · intro _; exact of_decide_eq_true hd

/-! ## DR 8/1990: postal receptacles -/

/-- Source: DR 8/1990 [decreto] art. 2 n.ºs 1, 4 (vigor 1900-01-01). The receptacle duty applies to buildings to be
built anywhere and to existing buildings in places where receptacles were already obligatory. -/
def receptacleDuty (newBuilding inObligatoryPlace : Bool) : Bool := newBuilding || inObligatoryPlace

/-- Source: DR 8/1990 [decreto] art. 2 n.ºs 1, 4 (vigor 1900-01-01). Number of receptacles: one per autonomous fraction
(horizontal property or not) plus one for the administration when that entity is legally provided for. -/
def receptaclesRequired (autonomousFractions : Nat) (administrationProvided : Bool) : Nat :=
  autonomousFractions + (if administrationProvided then 1 else 0)

/-- Source: DR 8/1990 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Amount owners may charge occupants for acquisition,
placement or use of receptacles. -/
def chargeableToOccupants (_cost : Cents) : Cents := 0

inductive Party | owner | occupant
  deriving DecidableEq, Repr

/-- Source: DR 8/1990 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Who pays later repairs: the owner if the owner lives
in the building, otherwise the occupant. -/
def repairsBorneBy (ownerOccupied : Bool) : Party := if ownerOccupied then .owner else .occupant

/-- Source: DR 8/1990 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Last day to repair, or to place receptacles in
buildings in places where placement was not obligatory: 30 days after the operator's notice. -/
def repairOrPlaceDeadline (notice : Date) : Date := notice.addDays 30

/-- Source: DR 8/1990 [decreto] art. 8 (vigor 1900-01-01). Notice to the operator of works that require removing
receptacles is timely when given at least 15 days before the works. -/
def worksNoticeTimely (notice worksStart : Date) : Bool := decide (notice.toDays + 15 ≤ worksStart.toDays)

end Law.Acts.Varios.P2010
