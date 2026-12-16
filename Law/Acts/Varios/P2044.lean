import Law.Common

/-!
# Varios 2044: PSP/GNR fee reductions (Portaria 19/2017), ANACOM 2017 results (Portaria 113/2019), ICNF
# organisation caps (Portaria 166/2019), DGEG fees (Portaria 15/2020), restaurant capacity (Portaria 71/2020),
# 2020 commemorative 2-euro coins (Portaria 139/2020), SNS additional-production caps (Portaria 288/2020),
# National Housing Council (Portaria 29/2021), distant-water fishing quotas (Portaria 156-A/2021),
# gillnet and trammel-net fishing (Portaria 227/2023)

## Articles formalized
* Portaria 19/2017 art. 4 (50 % / 50 % / 40 % / 50 % reductions by annex point and requester, n.º 5 exclusions,
  n.º 7 exemption for services 2.3.2 to the GNS).
* Portaria 113/2019 art. 2 (allocation of ANACOM's 2017 net result; arithmetic of every split).
* Portaria 166/2019 anexo art. 2 (≤ 18 núcleo chiefs, ≤ 55 second-level units incl. support units, ≤ 37 peritos).
* Portaria 15/2020 art. 4 (payment within 10 days of receipt of the notice; annual CPI update).
* Portaria 71/2020 art. 2 (capacity limited "em um terço"; both readings).
* Portaria 139/2020 art. 1 (two emissions, year 2020), art. 3 (face-value limits 720 000 / 1 020 000 EUR,
  ≤ 5 000 BNC and ≤ 5 000 proof within the limit).
* Portaria 288/2020 art. 3 (caps 85 % / 65 %, CRI 100 % / 80 %), art. 7 (effects until 31 Dec 2021).
* Portaria 29/2021 anexo art. 3 (28 voting members, non-voting president, 30-day indication, silent assent),
  art. 4 (three-year mandate, vacancy appointments end with the triennium, prorogation), art. 6 (two ordinary
  meetings a year, 15 days' notice save force majeure).
* Portaria 156-A/2021 art. 2 (six Irminger vessels, 12,5 % of the mackerel quota, Norwegian redfish only as
  by-catch, quotas revocable), art. 5 (shrimp alternation and rotation, 31 Dec declaration), art. 7 (quota
  transfer regimes, permanent transfer conditions, five-year registration of a substitute), art. 8 (5 % threshold,
  1 Nov commitment, reduction on breach, 48 hours).
* Portaria 227/2023 art. 3 (¼ mile / 1 mile / 9 m), art. 4 (minimum meshes), art. 6 (¼ mile between caçadas),
  art. 7 (24 h / 72 h), art. 8 (≤ 10 % crustaceans), art. 9 (licensing), art. 10 (majoeiras).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Distances at sea in thousandths of a mile (¼ = 250);
  vessel lengths in cm; meshes in mm; days as `Date.toDays` numbers.
* Portaria 19/2017 art. 4 n.º 5: read as two alternatives (force members in specially regulated situations;
  a protocol value). The annex value then does not apply (`none`). N.º 7 is applied before n.º 1 (lex specialis).
* Portaria 15/2020 art. 4 n.º 1: the article does not say how the 10 days are counted; calendar days are used.
  N.º 3: the rounding of the updated fee is not stated; floor to the cent is used.
* Portaria 71/2020 art. 2: "limitada em um terço" is modelled both as "to one third" (`limitToThird`) and as
  "reduced by one third" (`reducedByThird`); they differ for every capacity ≥ 2 (`capacity_readings_differ`).
* Portaria 288/2020 art. 7: the entry-into-force date is not in the batch; it is an input.
* Portaria 29/2021 art. 4: the triennium is counted from its start date (an input); vacancy appointees leave at
  the same date (`vacancy_term_same_end`).
* Portaria 156-A/2021 art. 5: one rotation sequence over the ten listed vessels, advancing one place a year,
  with Cidade de Amarante (second in the list) in 2021 (n.º 3); the Princesa Santa Joana takes Svalbard in odd
  years and 3M in even years from 2021.
* Portaria 156-A/2021 art. 8 n.º 1: "os remanescentes ... que excedam 5 % da quota disponível" read either as the
  whole remainder when it exceeds 5 % (`poolWhole`) or only the part above 5 % (`poolExcess`); they differ
  (`pool_readings_differ`).
* Portaria 227/2023 art. 3 n.º 2: "entre um quarto de milha e uma milha" taken inclusive at both ends.
  Art. 4: when several exceptions apply, the smallest minimum applies, except the tamboril minimum in n.º 3 b),
  which is a stricter rule for a target fishery and is applied first.

## Findings
None.

## Notes (not findings)
* Portaria 19/2017 art. 4: the annex points of n.ºs 1-5 are pairwise disjoint, so reductions never stack
  (`lists_disjoint`); the only overlap is n.º 7 inside n.º 1 (2.3.2), resolved as an exemption
  (`gns_exempt_even_if_public`).
* Portaria 113/2019 art. 2: 90 % and 10 % of 21 471 765,65 EUR are not whole cents; the text rounds the 90 % share
  down and the 10 % share up, so the two still add up exactly (`split_rounding`, `split_sums`); n.º 2 a)-c) add up to
  b) ii) (`n2_sums`). The ICA transfer "a partir de 2 de janeiro de 2019" predates the publication (2019-04-15);
  it is only a starting date.
* Portaria 156-A/2021 art. 5 n.º 2: the list is not alphabetical under the current names; the text says the
  order is that of the names held "à data da ordenação".
* Portaria 227/2023 art. 4 n.º 7 refers to "os casos referidos nos n.os 1 e 2" for single-wall bottom nets,
  although n.º 2 deals with drift nets; harmless for the 50 % rule as modelled (single-wall only).
* Portaria 227/2023 art. 10: majoeiras with 110 mm miúdo and 500 mm alvitanas meet the 1:4 ratio of art. 4 n.º 5
  (`majoeira_min_meets_ratio`); a miúdo above 125 mm with 500 mm alvitanas would not (`majoeira_ratio_gap`), if
  art. 4 n.º 5 applies to majoeiras. Art. 3 n.º 2 (vessels ≤ 9 m between ¼ and 1 mile) read literally excludes
  majoeiras, operated "como pescador apeado", beyond ¼ mile; they are fixed to the shore anyway.

## Left out
Portaria 19/2017 art. 4 n.º 6 (forensic fees in other regulation) and the annex values; ICNF unit competences;
DGEG electronic payment (n.º 2); the coin designs (art. 2, triaged); the Housing Council's convocation contents
and substitutes; the Annex I/II allocation keys of Portaria 156-A/2021; the EU 2019/1241 meshes for 200-600 m and
the EU species percentages (inputs); signalling of majoeiras (art. 10 e)) and zone demarcation by edital.
-/

namespace Law.Acts.Varios.P2044

open Law

/-! ## Portaria 19/2017 art. 4 -/

/-- Source: Portaria 19/2017 [decreto] art. 4 n.º 1 (vigor 2018-05-16). Annex points halved for public entities. -/
def p19_n1 : List String := ["1.3.2", "1.3.4", "1.3.5", "1.3.6", "2.3.1", "2.3.2", "2.6.1", "2.6.2", "2.6.3"]
/-- Source: Portaria 19/2017 [decreto] art. 4 n.º 2 (vigor 2018-05-16). Annex points halved for children of
civil servants, agents or military of the security forces. -/
def p19_n2 : List String := ["2.8.1", "2.8.2", "2.8.3"]
/-- Source: Portaria 19/2017 [decreto] art. 4 n.º 3 (vigor 2018-05-16). Annex point reduced 40 % for GNR military. -/
def p19_n3 : List String := ["2.9.1"]
/-- Source: Portaria 19/2017 [decreto] art. 4 n.º 4 (vigor 2018-05-16). Annex point halved for PSP agents/chiefs
applying to the officers' course. -/
def p19_n4 : List String := ["2.4.1"]
/-- Source: Portaria 19/2017 [decreto] art. 4 n.º 5 (vigor 2018-05-16). Annex points not applicable to security
force members in specially regulated situations, or when a protocol sets another value. -/
def p19_n5 : List String := ["1.3.7", "2.5.1", "2.5.2", "2.7.1", "2.7.2"]

structure Req19 where
  point : String
  publicEntity : Bool
  childOfCivilOrForceMember : Bool
  gnrMilitary : Bool
  pspAgentOrChiefOfficerCandidate : Bool
  forceMemberSpecialRegulation : Bool
  protocolValue : Bool
  gnrPspToGNS : Bool

/-- Source: Portaria 19/2017 [decreto] art. 4 n.ºs 1-5 e 7 (vigor 2018-05-16). Share of the annex value payable
(milli-percent); `none` = the annex value does not apply (n.º 5); n.º 7: 2.3.2 by GNR/PSP to the GNS is free. -/
def payable19 (r : Req19) : Option Rate :=
  if r.point = "2.3.2" ∧ r.gnrPspToGNS then some 0
  else if r.point ∈ p19_n5 ∧ (r.forceMemberSpecialRegulation ∨ r.protocolValue) then none
  else if r.point ∈ p19_n1 ∧ r.publicEntity then some 50000
  else if r.point ∈ p19_n2 ∧ r.childOfCivilOrForceMember then some 50000
  else if r.point ∈ p19_n3 ∧ r.gnrMilitary then some 60000
  else if r.point ∈ p19_n4 ∧ r.pspAgentOrChiefOfficerCandidate then some 50000
  else some 100000

theorem lists_disjoint : (p19_n1 ++ p19_n2 ++ p19_n3 ++ p19_n4 ++ p19_n5).Nodup := by decide +kernel

theorem payable19_bounds (r : Req19) (s : Rate) (h : payable19 r = some s) : 0 ≤ s ∧ s ≤ 100000 := by
  unfold payable19 at h
  repeat' split at h
  all_goals (first | (cases h; decide) | simp at h)

theorem gns_exempt_even_if_public (r : Req19) (hp : r.point = "2.3.2") (hg : r.gnrPspToGNS = true) :
    payable19 r = some 0 := by simp [payable19, hp, hg]

/-! ## Portaria 113/2019 art. 2 (ANACOM 2017 net result, cents) -/

/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 1 a) (vigor 1900-01-01). Frequency-fee increase to the Treasury. -/
def anacom_a : Cents := 1425823968
/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 1 b) (vigor 1900-01-01). Remainder. -/
def anacom_b : Cents := 2185543811
/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 1 b) i) (vigor 1900-01-01). IGCP interest to special reserves. -/
def anacom_bi : Cents := 38367246
/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 1 b) ii) (vigor 1900-01-01). Base of the 90/10 split and the
90 % share stated as State revenue. -/
def anacom_base : Cents := 2147176565
def anacom_bii : Cents := 1932458908
/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 1 b) iii) (vigor 1900-01-01). 10 % share to special reserves. -/
def anacom_biii : Cents := 214717657
/-- Source: Portaria 113/2019 [corpo] art. 2 n.º 2 a)-c) (vigor 1900-01-01). Transfers out of b) ii): ESA, ICA
(from 2019-01-02), Treasury remainder. -/
def anacom_esa : Cents := 129397802
def anacom_ica : Cents := 638108653
def anacom_treasury : Cents := 1164952453
def anacom_icaFrom : Date := ⟨2019, 1, 2⟩

theorem base_is_difference : anacom_base = anacom_b - anacom_bi := by decide
/-- Exact 90 % is half a cent above the stated share, exact 10 % half a cent below. -/
theorem split_rounding :
    scaled anacom_base 90000 = anacom_bii * 100000 + 50000 ∧
    scaled anacom_base 10000 = anacom_biii * 100000 - 50000 := by decide
theorem split_sums : anacom_bii + anacom_biii = anacom_base := by decide
theorem n2_sums : anacom_esa + anacom_ica + anacom_treasury = anacom_bii := by decide

/-! ## Portaria 166/2019 anexo art. 2 -/

structure IcnfStructure where
  centralUnits : Nat
  nucleoChiefs : Nat
  secondLevelUnits : Nat
  supportUnits : Nat
  peritos : Nat   -- coordinators + peritos + juniors

/-- Source: Portaria 166/2019 [anexo] art. 2 n.ºs 2, 4-6 (vigor 2021-06-30). Ten central units, ≤ 18 núcleo
chiefs, ≤ 55 second-level units including the art. 14 support units, ≤ 37 peritos in total. -/
def icnfValid (s : IcnfStructure) : Prop :=
  s.centralUnits = 10 ∧ s.nucleoChiefs ≤ 18 ∧ s.secondLevelUnits + s.supportUnits ≤ 55 ∧ s.peritos ≤ 37

instance (s : IcnfStructure) : Decidable (icnfValid s) := by unfold icnfValid; infer_instance

/-- Every support unit uses one of the 55 slots. -/
theorem support_units_crowd_out (s : IcnfStructure) (h : icnfValid s) :
    s.secondLevelUnits ≤ 55 - s.supportUnits := by unfold icnfValid at h; omega

/-! ## Portaria 15/2020 art. 4 -/

/-- Source: Portaria 15/2020 [decreto] art. 4 n.º 1 (vigor 2020-01-24). Payment deadline: 10 days after receipt of
the collection notice (calendar days in this model). -/
def p15_payBy (receipt : Nat) : Nat := receipt + 10
def p15_onTime (receipt paid : Nat) : Prop := paid ≤ p15_payBy receipt

/-- Source: Portaria 15/2020 [decreto] art. 4 n.º 3 (vigor 2020-01-24). Annual update by the previous year's CPI
(mainland, excluding housing); `cpi y` is the variation verified in year `y`. Rounding not stated: floor. -/
def p15_fee (base : Cents) (cpi : Nat → Rate) (y0 : Nat) : Nat → Cents
  | 0 => base
  | n + 1 => let f := p15_fee base cpi y0 n; f + (f * cpi (y0 + n)) / 100000

private theorem p15_step (f c : Int) (hf : 0 ≤ f) (hc : 0 ≤ c) : 0 ≤ f ∧ f ≤ f + f * c / 100000 := by
  have : 0 ≤ f * c / 100000 := Int.ediv_nonneg (Int.mul_nonneg hf hc) (by decide)
  omega

/-- With non-negative CPI the fee never decreases. -/
theorem p15_fee_mono (base : Cents) (cpi : Nat → Rate) (y0 n : Nat) (hb : 0 ≤ base)
    (hc : ∀ y, 0 ≤ cpi y) : 0 ≤ p15_fee base cpi y0 n ∧ p15_fee base cpi y0 n ≤ p15_fee base cpi y0 (n + 1) := by
  induction n with
  | zero => exact p15_step base (cpi (y0 + 0)) hb (hc _)
  | succ n ih =>
    have h0 : (0 : Int) ≤ p15_fee base cpi y0 (n + 1) := Int.le_trans ih.1 ih.2
    exact p15_step _ (cpi (y0 + (n + 1))) h0 (hc _)

/-! ## Portaria 71/2020 art. 2 -/

/-- Source: Portaria 71/2020 [corpo] art. 2 (vigor 1900-01-01). Reading A: occupancy limited to one third of the
capacity defined in DL 10/2015 annex art. 133. -/
def limitToThird (capacity occupancy : Nat) : Prop := 3 * occupancy ≤ capacity
/-- Source: Portaria 71/2020 [corpo] art. 2 (vigor 1900-01-01). Reading B: capacity reduced by one third. -/
def reducedByThird (capacity occupancy : Nat) : Prop := 3 * occupancy ≤ 2 * capacity

theorem readingA_stricter (c o : Nat) (h : limitToThird c o) : reducedByThird c o := by
  unfold limitToThird reducedByThird at *; omega

theorem capacity_readings_differ (c : Nat) (hc : 2 ≤ c) :
    reducedByThird c (2 * c / 3) ∧ ¬ limitToThird c (2 * c / 3) := by
  unfold limitToThird reducedByThird; omega

/-! ## Portaria 139/2020 arts. 1 and 3 -/

inductive Coin | coimbra730 | onu75
  deriving DecidableEq, Repr

/-- Source: Portaria 139/2020 [corpo] art. 1 (vigor 1900-01-01). INCM may mint the two commemorative 2-euro coins
in 2020 only. -/
def mintAuthorized (_c : Coin) (year : Nat) : Prop := year = 2020

/-- Source: Portaria 139/2020 [corpo] art. 3 a)-b) (vigor 1900-01-01). Face-value limit of each emission (cents). -/
def emissionLimit : Coin → Cents
  | .coimbra730 => 72000000
  | .onu75 => 102000000

structure Minting where
  normal : Nat
  bnc : Nat
  proof : Nat

/-- Source: Portaria 139/2020 [corpo] art. 3 a)-b) (vigor 1900-01-01). All coins (2 EUR each) within the limit;
special finishes ≤ 5 000 BNC and ≤ 5 000 proof, inside that limit. -/
def mintingValid (c : Coin) (m : Minting) : Prop :=
  200 * ((m.normal + m.bnc + m.proof : Nat) : Int) ≤ emissionLimit c ∧ m.bnc ≤ 5000 ∧ m.proof ≤ 5000

/-- With the special finishes at their maximum, at most 350 000 / 500 000 normal coins remain. -/
theorem max_normal_coins (c : Coin) (m : Minting) (h : mintingValid c m) (hb : m.bnc = 5000)
    (hp : m.proof = 5000) : m.normal ≤ (match c with | .coimbra730 => 350000 | .onu75 => 500000) := by
  cases c <;> simp [mintingValid, emissionLimit] at h ⊢ <;> omega

/-! ## Portaria 288/2020 arts. 3 and 7 -/

inductive Activity | firstConsultations | surgery
  deriving DecidableEq

/-- Source: Portaria 288/2020 [corpo] art. 3 n.ºs 1-3 (vigor 2023-07-05). Maximum share paid to teams for additional
production: 85 % / 65 %, or 100 % / 80 % in Centros de Responsabilidade Integrados. -/
def maxTeamShare : Activity → Bool → Rate
  | .firstConsultations, false => 85000
  | .surgery, false => 65000
  | .firstConsultations, true => 100000
  | .surgery, true => 80000

/-- Source: Portaria 288/2020 [corpo] art. 7 (vigor 1900-01-01). Effects from entry into force (input) until
31 December 2021. -/
def p288_inEffect (entry t : Date) : Prop := entry ≤ t ∧ t ≤ ⟨2021, 12, 31⟩

/-- Team payment within the cap, while the portaria is in effect (exact units 10⁻⁵ cent). -/
def teamPayOk (entry t : Date) (a : Activity) (cri : Bool) (value pay : Cents) : Prop :=
  p288_inEffect entry t ∧ pay * 100000 ≤ scaled value (maxTeamShare a cri)

theorem cri_uplift_15 (a : Activity) : maxTeamShare a true = maxTeamShare a false + 15000 := by
  cases a <;> rfl

theorem p288_expired (entry : Date) (cri : Bool) (a : Activity) (v p : Cents) :
    ¬ teamPayOk entry ⟨2022, 1, 1⟩ a cri v p := by
  intro ⟨⟨_, h⟩, _⟩; exact absurd h (by decide)

/-! ## Portaria 29/2021 anexo arts. 3, 4, 6 -/

/-- Source: Portaria 29/2021 [anexo] art. 3 n.ºs 1-2 (vigor 2022-11-24). Members a) to bb) (28) vote; the
president does not. -/
def councilVotingMembers : Nat := 28
def presidentVotes : Bool := false

/-- Source: Portaria 29/2021 [anexo] art. 3 n.º 4 (vigor 2022-11-24). Entities indicate their representative within
30 days of the president's notification. -/
def indicationDeadline (notified : Nat) : Nat := notified + 30

/-- Source: Portaria 29/2021 [anexo] art. 3 n.º 8 (vigor 2022-11-24). A duly convened representative who neither
attends nor states a position (personally or through the entity) by the meeting is deemed not to object. -/
def deemedNoObjection (dulyConvened attended positionStated : Bool) : Bool :=
  dulyConvened && !attended && !positionStated

/-- Source: Portaria 29/2021 [anexo] art. 4 n.ºs 1-2 (vigor 1900-01-01). Three-year mandate counted from the start
of the triennium; appointments to vacancies end with it. -/
def termEnd (trienniumStart : Date) : Date := ⟨trienniumStart.y + 3, trienniumStart.m, trienniumStart.d⟩

/-- Source: Portaria 29/2021 [anexo] art. 4 n.ºs 1-3 (vigor 1900-01-01). In office from designation until the term
end, prorogued until new members are designated; replacement by the appointing entity at any time ends it. -/
def inOffice (trienniumStart designated t : Date) (newMembersDesignated replaced : Bool) : Prop :=
  designated ≤ t ∧ replaced = false ∧ (t < termEnd trienniumStart ∨ newMembersDesignated = false)

theorem vacancy_term_same_end (s d₁ d₂ t : Date) (h₁ : d₁ ≤ t) (h₂ : d₂ ≤ t) (nm : Bool) :
    inOffice s d₁ t nm false ↔ inOffice s d₂ t nm false := by
  simp [inOffice, h₁, h₂]

/-- Source: Portaria 29/2021 [anexo] art. 6 n.ºs 1-2 (vigor 1900-01-01). Two ordinary meetings a year; convocation at
least 15 days ahead, save force majeure. -/
def ordinaryMeetingsPerYear : Nat := 2
def convocationOk (noticeDay meetingDay : Nat) (forceMajeure : Bool) : Prop :=
  noticeDay + 15 ≤ meetingDay ∨ forceMajeure = true

/-! ## Portaria 156-A/2021 -/

/-- Source: Portaria 156-A/2021 [decreto] art. 2 n.ºs 2 e 5 (vigor 2025-03-04). Irminger redfish split among six
vessels; 12,5 % of the national mackerel quota (8c, 9, 10, CECAF) goes to the Annex II distribution. -/
def irmingerVessels : Nat := 6
def mackerelShare : Rate := 12500

/-- Source: Portaria 156-A/2021 [decreto] art. 2 n.º 4 (vigor 2025-03-04). Norwegian-EEZ redfish only as by-catch of
Annex I vessels fishing cod there, with a special authorisation. -/
def norwayRedfishAllowed (annexI fishingCod specialAuth bycatch : Bool) : Bool :=
  annexI && fishingCod && specialAuth && bycatch

/-- Source: Portaria 156-A/2021 [decreto] art. 2 n.º 8 (vigor 2025-03-04). Quotas are not acquired rights: the
quota in force is the allocated one less any national/EU withdrawal. -/
def quotaInForce (allocated withdrawn : Nat) : Nat := allocated - withdrawn

inductive ShrimpGround | svalbard | nafo3M
  deriving DecidableEq, Repr

/-- Source: Portaria 156-A/2021 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Princesa Santa Joana: Svalbard in 2021,
3M in 2022, alternating. -/
def psjGround (y : Nat) : ShrimpGround := if (y - 2021) % 2 = 0 then .svalbard else .nafo3M

def otherGround : ShrimpGround → ShrimpGround
  | .svalbard => .nafo3M
  | .nafo3M => .svalbard

/-- Source: Portaria 156-A/2021 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Rotation order of the other vessels. -/
def rotation : List String :=
  ["Santa Princesa", "Cidade de Amarante", "Coimbra", "França Morte", "Novo Virgem da Barca", "Lutador",
   "Pascoal", "Atlântico", "Santa Cristina", "Santa Mafalda"]

/-- Source: Portaria 156-A/2021 [decreto] art. 5 n.ºs 2-3 (vigor 1900-01-01). Vessel scheduled for the ground left
by the PSJ in year `y ≥ 2021`: one place a year, Cidade de Amarante in 2021. -/
def scheduledVessel (y : Nat) : String := rotation.getD ((y - 2021 + 1) % 10) ""

/-- Source: Portaria 156-A/2021 [decreto] art. 5 n.ºs 4-5 (vigor 1900-01-01). The scheduled vessel keeps the
authorisation only if its licence holder declares by 31 Dec of the previous year; otherwise it goes to the first
interested vessel following it in the list. -/
def declarationDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩
def shrimpAuthorized (y : Nat) (declared : Option Date) (interested : String → Bool) : Option String :=
  match declared with
  | some d => if d ≤ declarationDeadline y then some (scheduledVessel y) else none
  | none => none
  |>.orElse fun _ =>
    let i := (y - 2021 + 1) % 10
    ((List.range 9).map (fun k => rotation.getD ((i + k + 1) % 10) "")).find? interested

theorem shrimp_2021 : psjGround 2021 = .svalbard ∧ scheduledVessel 2021 = "Cidade de Amarante" ∧
    psjGround 2022 = .nafo3M ∧ scheduledVessel 2022 = "Coimbra" := by decide

theorem psj_alternates (y : Nat) (h : 2021 ≤ y) : psjGround (y + 1) = otherGround (psjGround y) := by
  unfold psjGround otherGround
  have : y + 1 - 2021 = (y - 2021) + 1 := by omega
  rw [this]
  rcases Nat.mod_two_eq_zero_or_one (y - 2021) with h0 | h1
  · simp [h0, Nat.add_mod]
  · simp [h1, Nat.add_mod]

theorem rotation_cycle (y : Nat) (h : 2021 ≤ y) : scheduledVessel (y + 10) = scheduledVessel y := by
  unfold scheduledVessel
  have : y + 10 - 2021 + 1 = (y - 2021 + 1) + 10 := by omega
  rw [this, Nat.add_mod_right]

inductive TransferRegime | priorCommunication | priorAuthorization
  deriving DecidableEq

/-- Source: Portaria 156-A/2021 [decreto] art. 7 n.ºs 2-3 (vigor 1900-01-01). Quota transfer between vessels: prior
communication (joint, if different companies) when the receiving vessel is already authorised/licensed for the
stock; otherwise prior authorisation of the DGRM director-general. -/
def transferRegime (_sameCompany receiverAlreadyAuthorized : Bool) : TransferRegime :=
  if receiverAlreadyAuthorized then .priorCommunication else .priorAuthorization

/-- Source: Portaria 156-A/2021 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Permanent transfer of a withdrawn
vessel's quotas: withdrawal without public aid, receivers of the same company in the same annexes, DGRM
authorisation, no serious infringements in the last two years. -/
def permanentTransferOk (noPublicAid sameCompanySameAnnexes dgrmAuth noSeriousInfr2y : Bool) : Bool :=
  noPublicAid && sameCompanySameAnnexes && dgrmAuth && noSeriousInfr2y

/-- Source: Portaria 156-A/2021 [decreto] art. 7 n.º 7 (vigor 1900-01-01). The substitute must be registered within
five years of the quota transfer. -/
def substituteRegisteredInTime (transfer registration : Date) : Prop :=
  registration ≤ ⟨transfer.y + 5, transfer.m, transfer.d⟩

/-- Source: Portaria 156-A/2021 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A commitment counts only if communicated
to the DGRM by 1 November. -/
def commitmentValid (year : Nat) (communicated : Option Date) : Bool :=
  match communicated with
  | some d => decide (d ≤ ⟨year, 11, 1⟩)
  | none => false

/-- Source: Portaria 156-A/2021 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Reading A: an unused remainder above 5 %
of the available quota goes wholly to the common pool, unless there is a valid commitment. -/
def poolWhole (available unused : Nat) (commitment : Bool) : Nat :=
  if !commitment && 100 * unused > 5 * available then unused else 0
/-- Source: Portaria 156-A/2021 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Reading B: only the part above 5 %
(exact, in hundredths of a unit). -/
def poolExcess (available unused : Nat) (commitment : Bool) : Nat :=
  if !commitment then 100 * unused - 5 * available else 0

theorem pool_readings_differ : poolWhole 100 10 false * 100 = 1000 ∧ poolExcess 100 10 false = 500 := by decide

/-- Source: Portaria 156-A/2021 [decreto] art. 8 n.º 2 (vigor 1900-01-01). On breach of the commitment, next year's
quota is reduced by the unused balance. -/
def nextYearQuota (allocated unusedBalance : Nat) (committed fulfilled : Bool) : Nat :=
  if committed && !fulfilled then allocated - unusedBalance else allocated

/-- Source: Portaria 156-A/2021 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Common balances may be swapped with other
States unless shipowners show interest within 48 hours of the DGRM consultation. -/
def poolSwappable (consultHour : Nat) (interestHour : Option Nat) : Bool :=
  match interestHour with
  | some h => decide (h > consultHour + 48)
  | none => true

theorem commitment_blocks_pool (a u : Nat) : poolWhole a u true = 0 ∧ poolExcess a u true = 0 := by
  simp [poolWhole, poolExcess]

/-! ## Portaria 227/2023 -/

inductive Gear | singleWallBottom | driftPelagic | trammelBottom | majoeira
  deriving DecidableEq, Repr

/-- Source: Portaria 227/2023 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Gillnets banned within ¼ mile of the
coast (majoeiras excepted); between ¼ and 1 mile only vessels ≤ 9 m (`none` = no vessel). Distance in 1/1000 mile. -/
def zoneAllowed (g : Gear) (dist : Nat) (cffCm : Option Nat) : Bool :=
  if dist < 250 then g == .majoeira
  else if dist ≤ 1000 then match cffCm with | some l => decide (l ≤ 900) | none => false
  else true

theorem big_vessel_beyond_mile (g : Gear) (hg : g ≠ .majoeira) (d l : Nat) (h : 900 < l) :
    zoneAllowed g d (some l) = true ↔ 1000 < d := by
  unfold zoneAllowed
  by_cases h1 : d < 250
  · cases g <;> simp_all <;> omega
  · by_cases h2 : d ≤ 1000
    · simp [h1, h2]; omega
    · simp [h1, h2]; omega

structure Mesh4 where
  unlimitedSpecies : Bool
  zoneNorthOrSouth : Bool      -- n.º 1 a) / n.º 3 a) areas (north of São Pedro de Moel, or the south zone)
  southZone : Bool             -- area east of the Cabo de São Vicente meridian
  linguaLocalVRSATaviraTrafaria : Bool
  salmoneteLocalSetubalSinesSesimbra : Bool
  tamborilOver30 : Bool
  month : Nat

/-- Source: Portaria 227/2023 [decreto] art. 4 n.º 1 a)-c) (vigor 2026-09-08). Minimum mesh of single-wall bottom
gillnets: 80 mm; 60 (a), 50 for língua in Jan-Feb and Jun-Dec (b), 60 for salmonete in Jan-Mar and Jun-Dec (c). -/
def minMeshSingle (c : Mesh4) : Nat :=
  let a := if c.unlimitedSpecies && c.zoneNorthOrSouth then 60 else 80
  let b := if c.linguaLocalVRSATaviraTrafaria && (c.month ≤ 2 || 6 ≤ c.month) then 50 else 80
  let cc := if c.salmoneteLocalSetubalSinesSesimbra && (c.month ≤ 3 || 6 ≤ c.month) then 60 else 80
  min a (min b cc)

/-- Source: Portaria 227/2023 [decreto] art. 4 n.º 3 a)-b) (vigor 2026-09-08). Minimum miúdo mesh of bottom trammel
nets: 100 mm; 80 in the south zone; 220 when targeting tamboril (> 30 %). -/
def minMeshTrammel (c : Mesh4) : Nat :=
  if c.tamborilOver30 then 220 else if c.southZone then 80 else 100

/-- Source: Portaria 227/2023 [decreto] art. 4 n.ºs 1-5 e 8 (vigor 2026-09-08). Mesh legality, judged on the smallest
mesh on board; drift nets 35-40 mm (Trafaria only June-September); depths 200-600 m need EU 2019/1241 compliance
(input); trammel alvitanas ≥ 4 × miúdo. -/
def meshOk (g : Gear) (c : Mesh4) (smallestMesh alvitana depth : Nat) (trafaria euCompliant : Bool) : Bool :=
  (decide (depth < 200 ∨ 600 < depth) || euCompliant) &&
  match g with
  | .singleWallBottom => decide (minMeshSingle c ≤ smallestMesh)
  | .driftPelagic => decide (35 ≤ smallestMesh ∧ smallestMesh ≤ 40) && (!trafaria || decide (6 ≤ c.month ∧ c.month ≤ 9))
  | .trammelBottom => decide (minMeshTrammel c ≤ smallestMesh) && decide (4 * smallestMesh ≤ alvitana)
  | .majoeira => decide (110 ≤ smallestMesh ∧ 500 ≤ alvitana)   -- art. 10 n.º 1 d)

/-- Source: Portaria 227/2023 [decreto] art. 4 n.º 7 (vigor 2026-09-08). Until the EU implementing rules: at least
50 % target species for single-wall bottom gillnets. -/
def targetShareOk (targetWeight totalWeight : Nat) : Bool := decide (totalWeight ≤ 2 * targetWeight)

theorem single_mesh_range (c : Mesh4) : 50 ≤ minMeshSingle c ∧ minMeshSingle c ≤ 80 := by
  unfold minMeshSingle; split <;> split <;> split <;> simp_all <;> omega

/-- In March-May the 50 mm língua exception lapses. -/
theorem lingua_spring (c : Mesh4) (h1 : 3 ≤ c.month) (h2 : c.month ≤ 5) : 60 ≤ minMeshSingle c := by
  unfold minMeshSingle; split <;> split <;> split <;> simp_all <;> omega

/-- Source: Portaria 227/2023 [decreto] art. 6 n.ºs 1-2 (vigor 1900-01-01). Minimum ¼ mile between caçadas, except
majoeiras (whose 40 m rule is art. 10 n.º 1 b)). Distances in metres; one mile = `mileM` metres (input). -/
def cacadaSpacingOk (g : Gear) (distM mileM : Nat) : Bool :=
  if g == .majoeira then decide (40 ≤ distM) else decide (mileM ≤ 4 * distM)

/-- Source: Portaria 227/2023 [decreto] art. 7 (vigor 1900-01-01). Soak time ≤ 24 h, or ≤ 72 h with mesh ≥ 100 mm at
depths > 300 m; proven force majeure excepted. -/
def maxSoakHours (mesh depth : Nat) : Nat := if 100 ≤ mesh ∧ 300 < depth then 72 else 24
def soakOk (hours mesh depth : Nat) (forceMajeure : Bool) : Bool :=
  forceMajeure || decide (hours ≤ maxSoakHours mesh depth)

/-- Source: Portaria 227/2023 [decreto] art. 8 (vigor 1900-01-01). Crustaceans only as by-catch, ≤ 10 % of live weight
on board or landed per trip. -/
def crustaceansOk (targeted : Bool) (crust total : Nat) : Bool := !targeted && decide (10 * crust ≤ total)

/-- Source: Portaria 227/2023 [decreto] art. 9 n.ºs 1-2 (vigor 1900-01-01). Vessels ≤ 9 m may hold several art. 4
mesh/target licences where their home capitania allows them; > 9 m vessels get the art. 4 n.º 1 a) (60 mm) licence
only if already licensed for single-wall 60-79 mm nets, or built to replace one. -/
def multiLicenceOk (cffCm : Nat) (portAuthorized : Bool) : Bool := decide (cffCm ≤ 900) && portAuthorized
def licence60Ok (cffCm : Nat) (licensed60to79OrReplacement : Bool) : Bool :=
  decide (cffCm ≤ 900) || licensed60to79OrReplacement

structure MajoeiraOp where
  nets : Nat
  cacadas : Nat
  spacingM : Nat
  netLengthCm : Nat
  netHeightCm : Nat
  miudo : Nat
  alvitana : Nat
  day : Date
  holiday : Bool
  inHomeOrAdjacentCapitania : Bool
  inDouroToNazare : Bool

/-- Source: Portaria 227/2023 [decreto] art. 10 n.º 1 a)-d), f), h) (vigor 1900-01-01). Majoeira conditions: Douro to
Nazaré; ≤ 6 nets, ≤ 3 caçadas, ≥ 40 m apart; net ≤ 10 m × 2 m; mesh ≥ 110 / 500 mm; 1 Oct-30 Apr, never on
Saturdays, Sundays or holidays; home or adjacent capitania. -/
def majoeiraOk (o : MajoeiraOp) : Bool :=
  o.inDouroToNazare && o.inHomeOrAdjacentCapitania &&
  decide (o.nets ≤ 6 ∧ o.cacadas ≤ 3 ∧ 40 ≤ o.spacingM ∧ o.netLengthCm ≤ 1000 ∧ o.netHeightCm ≤ 200 ∧
    110 ≤ o.miudo ∧ 500 ≤ o.alvitana ∧ (10 ≤ o.day.m ∨ o.day.m ≤ 4) ∧ Date.weekday o.day < 5) && !o.holiday

/-- Source: Portaria 227/2023 [decreto] art. 10 n.ºs 1 g) e 2 (vigor 1900-01-01). At most 120 licences, unless a
DGRM despacho published by 31 August of the previous year sets another number. -/
def maxMajoeiraLicences (despacho : Option (Date × Nat)) (licYear : Nat) : Nat :=
  match despacho with
  | some (d, n) => if d ≤ ⟨licYear - 1, 8, 31⟩ then n else 120
  | none => 120

theorem majoeira_min_meets_ratio : 4 * 110 ≤ 500 := by decide

theorem majoeira_ratio_gap (miudo : Nat) (h : 125 < miudo) : ¬ (4 * miudo ≤ 500) := by omega

theorem majoeira_not_on_weekend (o : MajoeiraOp) (h : 5 ≤ Date.weekday o.day) : majoeiraOk o = false := by
  simp [majoeiraOk]; intros; omega

end Law.Acts.Varios.P2044
