import Law.Common
import Law.Prazos.Counting

/-!
# Acto de Adesão de Portugal (RAR 22/1985, anexo), arts. 220-252: transitional periods, capital movements, agriculture

## Articles formalized
220 (family benefits of Portuguese migrant workers; conventions kept), 221 (establishment and services), 222 (prior
authorisation of direct investment, tacit authorisation after 2 months), 224, 225, 226, 227 (real-estate and capital
transfers), 228, 229, 230 (ceilings in ECU per year), 234 (who may adopt the implementing and the adapting measures),
236 (initial Portuguese prices), 237 (minimal price difference, 3 %), 238 (approximation of prices in 7 phases), 240
(compensatory amounts), 242 (who finances), 243 (customs-duty dismantling tables and introduction of the Common
Customs Tariff), 244 (from 1986-03-01), 245 (quantitative restrictions and quotas), 246 (aids in 7 phases), 248 (national
aids), 249 (MCT period), 250 (ad hoc committee: 54 votes, procedure), 252 (safeguard measures, 24 hours).

## Modelling choices and readings
* ECU amounts are whole ECUs (`Nat`); the text gives "1,5 milhões" = 1 500 000, "15 milhões" = 15 000 000. Duty
  percentages are `Law.Rate` (milli-percent): 85,7 % is `85700`. Prices are integers in an unspecified common unit.
* Divisions by 7, 6, ... in the approximation rules are integer divisions: the text never says how to round, so exact
  results are only claimed when the difference is divisible (`art238_equal_steps`).
* Dates in the text are "until 31 December Y" (last day inclusive): `t ≤ D Y 12 31`.
* The accession date is not stated in these articles; art. 249 n.º 2 ("3 primeiros anos após a adesão") takes it as a
  parameter; every other date is written in the text.
* Facts left to judgment or to other acts (representative periods "a determinar", seriousness of a disturbance, whether
  an aid is justified, annexes XX, XXI and XXII, the weights of art. 148 n.º 2 of the Treaty) are named inputs; none of
  them is filled in.
* Art. 226 n.º 2: the ceiling that applies to a liquidation is the one of the year of the request ("a partir de 1 de
  Janeiro de Y, até ao montante de ..."). Art. 229: the ceiling is read as the total of subscriptions of the year.
* Art. 238 n.º 2: "proporcionalmente ao ... preço comum para a campanha seguinte" is read as multiplying the result of
  the step by (common price of the campaign concerned) / (common price before the approximation).
* Art. 245 n.º 3: the first 20 % / 15 % increase applies at the start of 1987 to the quota of 1986. The text does not say
  whether that quota is the initial one or the one reduced by n.º 5; the two readings differ
  (`art245_leituras_1987`).

## Findings
None. The tables are internally consistent (`ecOnPT_antitone`, `ptOnEC_slower`, `art226_ceiling_covers_period`,
`art222_threshold_covers_period`); the longer Portuguese dismantling of art. 243 n.º 1 b) is a design, not an error.
`art243_n2a_cliff` shows a jump in the duty when the base duty crosses the 15 % band; that is how the text is built and
is not claimed as a defect.

## Left out
Art. 220 n.º 2 texts of the conventions (only the list of provisions is kept), art. 240 n.º 3 a), n.º 4 and n.º 6,
art. 238 n.º 3 b) (review by the Council at the end of the 5th year), art. 243 n.º 4 (acceleration and suspension by
decision), art. 249 n.º 3 (annual report), art. 250 n.os 1 and 3 (composition and convening of the committee), art. 252
n.º 3 (content of definitive measures).
-/

namespace Law.Acts.RAR_22_1985.P005

open Law (Date Rate)
open Law.Prazos (addMonths)

/-- Shorthand for a date. -/
def D (y m d : Nat) : Date := ⟨y, m, d⟩

theorem Date.le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem Date.lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl
theorem D_key (y m d : Nat) : (D y m d).key = y * 10000 + m * 100 + d := rfl

/-- Absolute value of an integer. -/
def iabs (x : Int) : Int := if x < 0 then -x else x

/-- Smaller `a` against `b` helper for a year table: the table `f` is defined on year `y`. -/
def yearIn (lo hi y : Nat) : Bool := decide (lo ≤ y ∧ y ≤ hi)

/-! ## Article 220 -/

/-- A provision of a Community regulation: regulation, article, optional paragraph. -/
structure RegProv where
  reg : String
  art : Nat
  par : Option Nat
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Provisions of Regulations 1408/71 and 574/72 that do not apply to Portuguese workers whose family lives in Portugal. -/
def art220_n1_disapplied : List RegProv :=
  [⟨"1408/71", 73, some 1⟩, ⟨"1408/71", 73, some 3⟩, ⟨"1408/71", 74, some 1⟩, ⟨"1408/71", 75, some 1⟩,
   ⟨"574/72", 86, none⟩, ⟨"574/72", 88, none⟩]

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Provisions that apply by analogy to those workers (second paragraph). -/
def art220_n1_byAnalogy : List RegProv :=
  [⟨"1408/71", 73, some 2⟩, ⟨"1408/71", 74, some 2⟩, ⟨"1408/71", 75, some 2⟩, ⟨"1408/71", 94, some 9⟩,
   ⟨"574/72", 87, none⟩, ⟨"574/72", 89, none⟩, ⟨"574/72", 98, none⟩, ⟨"574/72", 120, none⟩]

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 1 (vigor 1900-01-01). The arrangement lasts until the uniform solution enters into force and at the latest until 1988-12-31. -/
def art220_periodActive (uniformSolutionEntry : Option Date) (t : Date) : Bool :=
  decide (t ≤ D 1988 12 31) &&
    (match uniformSolutionEntry with
     | none => true
     | some e => decide (t < e))

/-- How a regulation provision stands for a given worker. -/
inductive Status220 | notApplicable | applicableByAnalogy | unaffected
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Status of a provision for a Portuguese worker employed in a member state other than Portugal whose family resides in Portugal. -/
def art220_n1_status (p : RegProv) (uniformSolutionEntry : Option Date) (t : Date)
    (portugueseWorker employedInOtherMemberState familyResidesInPortugal : Bool) : Status220 :=
  if art220_periodActive uniformSolutionEntry t && portugueseWorker && employedInOtherMemberState && familyResidesInPortugal then
    if p ∈ art220_n1_disapplied then .notApplicable
    else if p ∈ art220_n1_byAnalogy then .applicableByAnalogy
    else .unaffected
  else .unaffected

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Third paragraph: national legislation paying family benefits whatever the residence of the family is not prejudiced. -/
def art220_n1_nationalLawPreserved (lawPaysRegardlessOfResidence : Bool) : Bool := lawPaysRegardlessOfResidence

/-- Bilateral conventions of art. 220 n.º 2. -/
inductive Conv220 | belgium | germany | spain | luxembourg | netherlands
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 2 (vigor 1900-01-01). The convention provisions kept in force, as (instrument, articles). -/
def art220_n2_keptProvisions : Conv220 → List (String × List Nat)
  | .belgium => [("Convenção Geral 1970-09-14 n.º 2 do art. 28", [28]), ("Acordo Administrativo 1970-09-14", [57, 58, 59])]
  | .germany => [("Convenção 1964-11-06 n.os 1, 2 e 3 do art. 27", [27])]
  | .spain => [("Convenção Geral 1969-06-11", [23, 24]), ("Acordo Administrativo 1970-05-22", [45, 46])]
  | .luxembourg => [("Convenção 1965-02-12", [23]), ("Segundo Acordo Complementar 1979-05-21", [15])]
  | .netherlands => [("Convenção 1979-07-19 n.º 2 do art. 33", [33]), ("Acordo Administrativo 1980-05-09", [36, 37])]

/-- Source: RAR 22/1985 [anexo] art. 220 n.º 2 (vigor 1900-01-01). The listed convention provisions stay applicable to Portuguese workers during the period of n.º 1, notwithstanding art. 6 of Regulation 1408/71. -/
def art220_n2_conventionsKept (uniformSolutionEntry : Option Date) (t : Date) (portugueseWorker : Bool) : Bool :=
  art220_periodActive uniformSolutionEntry t && portugueseWorker

theorem art220_disjoint : ∀ p ∈ art220_n1_disapplied, p ∉ art220_n1_byAnalogy := by decide

theorem art220_period_ends_1988 (e : Option Date) (t : Date) (h : art220_periodActive e t = true) :
    t ≤ D 1988 12 31 := by
  unfold art220_periodActive at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- The conventions stop being kept the day after 1988-12-31 whatever happens to the uniform solution. -/
theorem art220_n2_gone_after_1988 (e : Option Date) (t : Date) (w : Bool) (h : D 1988 12 31 < t) :
    art220_n2_conventionsKept e t w = false := by
  unfold art220_n2_conventionsKept
  have : art220_periodActive e t = false := by
    cases hc : art220_periodActive e t
    · rfl
    · have := art220_period_ends_1988 e t hc
      rw [Date.le_iff] at this
      rw [Date.lt_iff] at h
      omega
  simp [this]

/-! ## Article 221 -/

/-- Sectors of art. 221. -/
inductive Sector221 | travelAgenciesAndTourism | cinema
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 221 (vigor 1900-01-01). Last day on which Portugal may keep restrictions on establishment and services in each sector. -/
def art221_lastDay : Sector221 → Date
  | .travelAgenciesAndTourism => D 1988 12 31
  | .cinema => D 1990 12 31

/-- Source: RAR 22/1985 [anexo] art. 221 (vigor 1900-01-01). May the restriction still be maintained on `t` for the sector? -/
def art221_mayMaintain (s : Sector221) (t : Date) : Bool := decide (t ≤ art221_lastDay s)

theorem art221_cinema_outlasts_travel (t : Date) (h : art221_mayMaintain .travelAgenciesAndTourism t = true) :
    art221_mayMaintain .cinema t = true := by
  simp only [art221_mayMaintain, art221_lastDay, decide_eq_true_eq] at *
  rw [Date.le_iff] at *
  simp only [D_key] at *
  omega

/-! ## Article 222 -/

/-- Source: RAR 22/1985 [anexo] art. 222 n.º 1 (vigor 1900-01-01). Global-value threshold in ECU above which prior authorisation may be required, per year. -/
def art222_threshold : Nat → Option Nat
  | 1986 => some 1500000
  | 1987 => some 1800000
  | 1988 => some 2100000
  | 1989 => some 2400000
  | _ => none

/-- Source: RAR 22/1985 [anexo] art. 222 n.º 1 (vigor 1900-01-01). Portugal may require prior authorisation of a direct investment by a national of another member state, linked to establishment or services, whose global value exceeds the threshold of the year, until 1989-12-31. Art. 222 n.º 2: not for credit institutions. -/
def art222_mayRequireAuthorisation (t : Date) (investorFromOtherMemberState linkedToEstablishmentOrServices
    creditInstitutionSector : Bool) (globalValue : Nat) : Bool :=
  match art222_threshold t.y with
  | none => false
  | some lim =>
    decide (t ≤ D 1989 12 31) && investorFromOtherMemberState && linkedToEstablishmentOrServices &&
      !creditInstitutionSector && decide (lim < globalValue)

/-- Source: RAR 22/1985 [anexo] art. 222 n.º 3 (vigor 1900-01-01). Last day of the period in which the authorities must pronounce: 2 months after the application. -/
def art222_n3_deadline (submitted : Date) : Date := addMonths submitted 2

/-- Source: RAR 22/1985 [anexo] art. 222 n.º 3 (vigor 1900-01-01). The investment is deemed authorised on `t` when the deadline has passed without a pronouncement within it. -/
def art222_n3_deemedAuthorised (submitted : Date) (pronouncedOn : Option Date) (t : Date) : Bool :=
  decide (art222_n3_deadline submitted < t) &&
    (match pronouncedOn with
     | none => true
     | some p => decide (art222_n3_deadline submitted < p))

/-- Source: RAR 22/1985 [anexo] art. 222 n.º 4 (vigor 1900-01-01). Treatment levels (higher is more favourable): investors are not discriminated among themselves and get no less favourable treatment than nationals of third countries. -/
def art222_n4_nonDiscriminatory (investorA investorB thirdCountryNational : Nat) : Bool :=
  investorA == investorB && decide (thirdCountryNational ≤ investorA)

theorem art222_threshold_covers_period (t : Date) (h1 : 1986 ≤ t.y) (h2 : t ≤ D 1989 12 31) :
    (art222_threshold t.y).isSome = true := by
  rw [Date.le_iff, D_key] at h2
  simp only [Date.key] at h2
  have : t.y = 1986 ∨ t.y = 1987 ∨ t.y = 1988 ∨ t.y = 1989 := by omega
  rcases this with h | h | h | h <;> rw [h] <;> rfl

theorem art222_threshold_increasing :
    art222_threshold 1986 = some 1500000 ∧ (∀ y, 1986 ≤ y → y < 1989 →
      ∃ a b, art222_threshold y = some a ∧ art222_threshold (y + 1) = some b ∧ a + 300000 = b) := by
  refine ⟨rfl, fun y h1 h2 => ?_⟩
  have : y = 1986 ∨ y = 1987 ∨ y = 1988 := by omega
  rcases this with h | h | h <;> subst h <;> exact ⟨_, _, rfl, rfl, rfl⟩

/-- A pronouncement on the last day of the period prevents tacit authorisation; a later one does not undo it. -/
theorem art222_n3_boundary (s : Date) :
    art222_n3_deemedAuthorised s (some (art222_n3_deadline s)) (D 9999 12 31 ) = false := by
  simp [art222_n3_deemedAuthorised, Date.lt_iff]

theorem art222_n3_late_pronouncement_irrelevant (s p t : Date) (hp : art222_n3_deadline s < p)
    (ht : art222_n3_deadline s < t) : art222_n3_deemedAuthorised s (some p) t = true := by
  simp [art222_n3_deemedAuthorised, hp, ht]

/-- Example: an application filed on 1986-01-31 must be answered by 1986-03-31 (and 1987-12-31 + 2 months ends on 1988-02-29). -/
theorem art222_n3_examples :
    art222_n3_deadline (D 1986 1 31) = D 1986 3 31 ∧ art222_n3_deadline (D 1987 12 31) = D 1988 2 29 := by decide

/-! ## Article 224 -/

/-- Source: RAR 22/1985 [anexo] art. 224 (vigor 1900-01-01). Portugal may postpone, until 1992-12-31, the liberalisation of direct investments made in other member states by residents in Portugal. -/
def art224_mayPostpone (t : Date) : Bool := decide (t ≤ D 1992 12 31)

/-! ## Article 225 -/

/-- Source: RAR 22/1985 [anexo] art. 225 n.º 1 (vigor 1900-01-01). Until 1990-12-31 Portugal may postpone the liberalisation of transfers for purchases in Portugal, by residents of other member states, of built housing and of land already agricultural. n.º 2: not for emigrating workers, nor for purchases tied to the establishment of self-employed workers emigrating to Portugal. -/
def art225_mayPostpone (t : Date) (housingOrAgriculturalLand buyerIsEmigratingWorker
    purchaseTiedToEstablishmentOfEmigratingSelfEmployed : Bool) : Bool :=
  decide (t ≤ D 1990 12 31) && housingOrAgriculturalLand && !buyerIsEmigratingWorker &&
    !purchaseTiedToEstablishmentOfEmigratingSelfEmployed

/-! ## Article 226 -/

/-- Source: RAR 22/1985 [anexo] art. 226 n.º 2 (vigor 1900-01-01) a). Ceiling in ECU of the proceeds of one liquidation transferable freely, by year from 1 January. -/
def art226_ceiling : Nat → Option Nat
  | 1986 => some 100000
  | 1987 => some 120000
  | 1988 => some 140000
  | 1989 => some 160000
  | 1990 => some 180000
  | _ => none

/-- Source: RAR 22/1985 [anexo] art. 226 n.º 1 (vigor 1900-01-01). Restrictions on transfers of the proceeds of real-estate liquidations may be kept until 1990-12-31. -/
def art226_mayRestrict (t : Date) : Bool := decide (t ≤ D 1990 12 31)

/-- Source: RAR 22/1985 [anexo] art. 226 n.º 2 (vigor 1900-01-01) a). Part of a liquidation transferable at once, in the year of the request. -/
def art226_immediate (liquidation requestYear : Nat) : Nat :=
  match art226_ceiling requestYear with
  | none => liquidation
  | some c => min liquidation c

/-- Source: RAR 22/1985 [anexo] art. 226 n.º 2 (vigor 1900-01-01) b). Balance above the ceiling, released in 5 equal annual instalments. -/
def art226_balance (liquidation requestYear : Nat) : Nat := liquidation - art226_immediate liquidation requestYear

/-- Source: RAR 22/1985 [anexo] art. 226 n.º 2 (vigor 1900-01-01) b). Total transferable once `k` instalments (k = 1 at the request, then one per following year, up to 5) have fallen due; instalment `k` falls due in year `requestYear + k - 1`. -/
def art226_transferable (liquidation requestYear k : Nat) : Nat :=
  art226_immediate liquidation requestYear + art226_balance liquidation requestYear * (min k 5) / 5

theorem art226_ceiling_covers_period (y : Nat) (h1 : 1986 ≤ y) (h2 : y ≤ 1990) :
    (art226_ceiling y).isSome = true := by
  have : y = 1986 ∨ y = 1987 ∨ y = 1988 ∨ y = 1989 ∨ y = 1990 := by omega
  rcases this with h | h | h | h | h <;> subst h <;> rfl

/-- After the fifth instalment the whole liquidation has been transferred, for every amount and year. -/
theorem art226_all_released (liq y : Nat) : art226_transferable liq y 5 = liq := by
  unfold art226_transferable art226_balance art226_immediate
  cases art226_ceiling y <;> simp <;> omega

/-- Transfers never decrease as instalments fall due. -/
theorem art226_transferable_mono (liq y k : Nat) : art226_transferable liq y k ≤ art226_transferable liq y (k + 1) := by
  unfold art226_transferable
  have : art226_balance liq y * min k 5 / 5 ≤ art226_balance liq y * min (k + 1) 5 / 5 :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ (by omega))
  omega

/-- A request of 1990 has its last instalment in 1994, beyond the 1990-12-31 limit of n.º 1 (the instalments are the
"condições" of n.º 2, which the text applies to the maintained restriction). -/
theorem art226_last_instalment_after_period : 1990 + 5 - 1 = 1994 := rfl

/-! ## Article 227 -/

/-- Who invests (art. 227). -/
inductive Investor227 | ordinaryResident | emigratingEmployee | emigratingSelfEmployed
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 227 (vigor 1900-01-01). Until 1992-12-31 Portugal may postpone liberalisation of transfers for real-estate investments in another member state by residents not emigrating under free movement of workers, and by emigrating self-employed workers whose investment is not connected with their establishment. -/
def art227_mayPostpone (t : Date) (who : Investor227) (connectedWithEstablishment : Bool) : Bool :=
  decide (t ≤ D 1992 12 31) &&
    (match who with
     | .ordinaryResident => true
     | .emigratingEmployee => false
     | .emigratingSelfEmployed => !connectedWithEstablishment)

theorem art227_employee_never (t : Date) (c : Bool) : art227_mayPostpone t .emigratingEmployee c = false := by
  simp [art227_mayPostpone]

/-! ## Article 228 -/

/-- Operations of rubric X, points B, C, D, E, F and H of list A. -/
inductive Point228 | B | C | D | E | F | H
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 228 n.º 2 (vigor 1900-01-01). Amount in ECU liberalised from 1 January of each year: points C, D, F (first) and B, E, H (second). -/
def art228_ceiling (p : Point228) (y : Nat) : Option Nat :=
  match p, y with
  | .C, 1986 | .D, 1986 | .F, 1986 => some 25000
  | .C, 1987 | .D, 1987 | .F, 1987 => some 30000
  | .C, 1988 | .D, 1988 | .F, 1988 => some 35000
  | .C, 1989 | .D, 1989 | .F, 1989 => some 40000
  | .C, 1990 | .D, 1990 | .F, 1990 => some 45000
  | .B, 1986 | .E, 1986 | .H, 1986 => some 10000
  | .B, 1987 | .E, 1987 | .H, 1987 => some 12000
  | .B, 1988 | .E, 1988 | .H, 1988 => some 14000
  | .B, 1989 | .E, 1989 | .H, 1989 => some 16000
  | .B, 1990 | .E, 1990 | .H, 1990 => some 18000
  | _, _ => none

/-- Source: RAR 22/1985 [anexo] art. 228 n.º 1 (vigor 1900-01-01). Restrictions on those operations towards other member states may be kept until 1990-12-31. -/
def art228_mayRestrict (t : Date) : Bool := decide (t ≤ D 1990 12 31)

/-- Source: RAR 22/1985 [anexo] art. 228 n.º 2 (vigor 1900-01-01). Is a transfer of `amount` ECU in year `y` for point `p` liberalised? -/
def art228_liberalised (p : Point228) (y amount : Nat) : Bool :=
  match art228_ceiling p y with
  | none => true
  | some c => decide (amount ≤ c)

/-- Every year of the period has a ceiling for every point, and the first group's ceiling is always 2.5 times the second's. -/
theorem art228_ratio : ∀ y ∈ [1986, 1987, 1988, 1989, 1990],
    (art228_ceiling .C y).map (2 * ·) = (art228_ceiling .B y).map (5 * ·) ∧ (art228_ceiling .C y).isSome = true := by decide

/-! ## Article 229 -/

/-- Source: RAR 22/1985 [anexo] art. 229 (vigor 1900-01-01). Maximum subscription (ECU) of Community and EIB securities liberalised, by year from 1 January. -/
def art229_subscriptionCeiling : Nat → Option Nat
  | 1986 => some 15000000
  | 1987 => some 18000000
  | 1988 => some 21000000
  | 1989 => some 24000000
  | 1990 => some 27000000
  | _ => none

/-- Source: RAR 22/1985 [anexo] art. 229 (vigor 1900-01-01). Until 1990-12-31 Portugal may postpone the liberalisation of the operations B 1 and 3 of rubric IV of list B by residents; securities of the Communities and the EIB are liberalised up to the yearly ceiling. -/
def art229_mayPostpone (t : Date) (communityOrEibSecurity : Bool) (subscriptionsOfTheYear : Nat) : Bool :=
  decide (t ≤ D 1990 12 31) &&
    (if communityOrEibSecurity then
      (match art229_subscriptionCeiling t.y with
       | none => true
       | some c => decide (c < subscriptionsOfTheYear))
     else true)

theorem art229_ceiling_steps : ∀ y ∈ [1986, 1987, 1988, 1989],
    (art229_subscriptionCeiling y).map (· + 3000000) = art229_subscriptionCeiling (y + 1) ∧
      (art229_subscriptionCeiling y).isSome = true := by decide

/-! ## Article 230 -/

/-- Source: RAR 22/1985 [anexo] art. 230 n.º 2 (vigor 1900-01-01). Minimum yearly foreign-exchange authorisation per person for tourism, in ECU. -/
def art230_minimum : Nat → Option Nat
  | 1986 => some 500
  | 1987 => some 600
  | 1988 => some 700
  | 1989 => some 800
  | 1990 => some 900
  | _ => none

/-- Source: RAR 22/1985 [anexo] art. 230 n.º 1 (vigor 1900-01-01). Restrictions on tourism transfers may be kept until 1990-12-31 on condition that the yearly authorisation per person is at least the minimum. -/
def art230_restrictionAcceptable (t : Date) (authorisedPerPerson : Nat) : Bool :=
  decide (D 1990 12 31 < t) ||
    (match art230_minimum t.y with
     | none => true
     | some m => decide (m ≤ authorisedPerPerson))

/-! ## Article 234 -/

/-- Kind of measure adopted by the Council under art. 234. -/
inductive Measure234 | implementation | adaptation
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 234 n.º 2 (vigor 1900-01-01). Implementing measures: the Council acts by qualified majority on a proposal of the Commission. n.º 3: adaptations of the chapter's rules made necessary by a change in Community regulation: unanimity, on a proposal of the Commission, after consulting the Assembly. -/
def art234_validMeasure (kind : Measure234) (commissionProposal qualifiedMajority unanimity assemblyConsulted
    necessaryByChangeInCommunityRules : Bool) : Bool :=
  commissionProposal &&
    (match kind with
     | .implementation => qualifiedMajority
     | .adaptation => unanimity && assemblyConsulted && necessaryByChangeInCommunityRules)

theorem art234_adaptation_needs_unanimity (a b c d : Bool) (h : art234_validMeasure .adaptation a b false c d = true) : False := by
  simp [art234_validMeasure] at h

/-! ## Article 236 -/

/-- Source: RAR 22/1985 [anexo] art. 236 (vigor 1900-01-01). Initial Portuguese price. Inputs: the Portuguese price under the previous national regime over a representative period (if defined), the price observed on Portuguese markets over a representative period, the price derived from similar Community products, the common price, and the 1985-86 national price already converted into ECU at the rate in force at the start of the marketing season. -/
def art236_initialPrice (nationalPrice marketPrice similarCommunityPrice : Option Int) (commonPrice price198586InEcu : Int) :
    Option Int :=
  match nationalPrice with
  | some p => if commonPrice < p then some price198586InEcu else some p
  | none =>
    match marketPrice with
    | some m => some m
    | none => similarCommunityPrice

/-- Without a national price, the market price is used first, then the similar Community price. -/
theorem art236_fallback_order (m s : Int) (c e : Int) :
    art236_initialPrice none (some m) (some s) c e = some m ∧ art236_initialPrice none none (some s) c e = some s := ⟨rfl, rfl⟩

/-! ## Article 237 -/

/-- Source: RAR 22/1985 [anexo] art. 237 n.º 2 (vigor 1900-01-01). The difference is "mínima" when it is at most 3 % of the common price. -/
def art237_isMinimal (ptPrice commonPrice : Int) : Bool := decide (iabs (ptPrice - commonPrice) * 100 ≤ 3 * commonPrice)

/-- Source: RAR 22/1985 [anexo] art. 237 n.º 1 (vigor 1900-01-01). If at accession the difference is minimal, the common price may be applied in Portugal. -/
def art237_mayApplyCommonPrice (atAccession : Bool) (ptPrice commonPrice : Int) : Bool :=
  atAccession && art237_isMinimal ptPrice commonPrice

/-- The band is closed at both ends: a Portuguese price from 97 % to 103 % of the common price is minimal. -/
theorem art237_band (pt c : Int) : art237_isMinimal pt c = true ↔ 97 * c ≤ 100 * pt ∧ 100 * pt ≤ 103 * c := by
  unfold art237_isMinimal iabs
  simp only [decide_eq_true_eq]
  split <;> omega

/-! ## Article 238 -/

/-- The common step `p + (c - p) / (8 - k)` used for approximations k = 1..6 (fractions 1/7, 1/6, 1/5, 1/4, 1/3, 1/2). -/
def approxStep (k : Nat) (p c : Int) : Int := p + (c - p) / (8 - (k : Int))

/-- Source: RAR 22/1985 [anexo] art. 238 n.º 2 (vigor 1900-01-01). Price in Portugal after approximation `k` (1..7) when it was below the common price: the first 6 raise it by 1/7, 1/6, 1/5, 1/4, 1/3, 1/2 of the gap to the common price `c` applicable before the approximation, then the result is scaled by `cNext / c`; the 7th applies the common price. -/
def art238_n2_price (k : Nat) (p c cNext : Int) : Int :=
  if 7 ≤ k then c else approxStep k p c * cNext / c

/-- Source: RAR 22/1985 [anexo] art. 238 n.º 3 (vigor 1900-01-01) a). Portuguese price above the common price: kept, but lowered as far as needed so that the gap with the common price does not widen. -/
def art238_n3a_price (prev prevCommon nextCommon : Int) : Int := min prev (prev + (nextCommon - prevCommon))

/-- Source: RAR 22/1985 [anexo] art. 238 n.º 3 (vigor 1900-01-01) a). Further reduction by an amount "a determinar" if the 1985-86 prices widened the gap of 1984-85. -/
def art238_n3a_reabsorption (adapted : Int) (gapWidenedIn198586 : Bool) (reduction : Nat) : Int :=
  if gapWidenedIn198586 then adapted - reduction else adapted

/-- Source: RAR 22/1985 [anexo] art. 238 n.º 4 (vigor 1900-01-01). A decided departure from n.º 2 in approximation `k` may not exceed 10 % of the price change to be made, and is excluded from the last approximation. -/
def art238_n4_deviationAllowed (k : Nat) (priceChange deviation : Int) : Bool :=
  decide (k < 7) && decide (iabs deviation * 10 ≤ iabs priceChange)

/-- Path of the Portuguese price when the common price stays constant. -/
def art238_path (p0 c : Int) : Nat → Int
  | 0 => p0
  | k + 1 => if 7 ≤ k + 1 then c else approxStep (k + 1) (art238_path p0 c k) c

/-- With a constant common price and a gap divisible by 7, each of the 7 approximations closes exactly one seventh of
the original gap, and the 7th reaches the common price. -/
theorem art238_equal_steps (p0 c m : Int) (h : c - p0 = 7 * m) :
    ∀ k, k ≤ 7 → art238_path p0 c k = p0 + k * m := by
  intro k
  induction k with
  | zero => intro _; simp [art238_path]
  | succ k ih =>
    intro hk
    by_cases h7 : 7 ≤ k + 1
    · have : k = 6 := by omega
      subst this
      simp [art238_path]
      omega
    · have ih' := ih (by omega)
      simp only [art238_path, h7, if_false, ih', approxStep]
      have hk' : (k : Int) ≤ 5 := by omega
      have hne : (8 - ((k + 1 : Nat) : Int)) = 7 - (k : Int) := by push_cast; omega
      rw [hne]
      have hd : c - (p0 + k * m) = (7 - (k : Int)) * m := by
        rw [Int.sub_mul]; omega
      rw [hd, Int.mul_ediv_cancel_left _ (by omega)]
      push_cast
      rw [Int.add_mul]; omega

theorem art238_n3a_no_widening (prev prevC nextC : Int) :
    art238_n3a_price prev prevC nextC - nextC ≤ prev - prevC := by
  unfold art238_n3a_price
  omega

/-- A deviation is impossible in the last approximation, whatever its size. -/
theorem art238_n4_not_last (change dev : Int) : art238_n4_deviationAllowed 7 change dev = false := by
  simp [art238_n4_deviationAllowed]

/-! ## Article 240 -/

/-- Source: RAR 22/1985 [anexo] art. 240 n.º 1 (vigor 1900-01-01). Compensatory amount: the difference between the prices fixed for Portugal and the common prices, corrected by the incidence of authorised national aids (signed; the text gives no formula) ; n.º 2: none if the result is "mínimo" (judged by `isMinimal`). -/
def art240_amount (ptPrice commonPrice aidCorrection : Int) (isMinimal : Int → Bool) : Int :=
  let a := iabs (ptPrice - commonPrice) + aidCorrection
  if isMinimal a then 0 else a

/-- Source: RAR 22/1985 [anexo] art. 240 n.º 3 (vigor 1900-01-01) b). A levy or import charge is increased or reduced by the compensatory amount (signed), but customs duties are never reduced. -/
def art240_n3b_adjust (isCustomsDuty : Bool) (levy compensatory : Int) : Int :=
  if isCustomsDuty && decide (compensatory < 0) then levy else levy + compensatory

/-- Source: RAR 22/1985 [anexo] art. 240 n.º 5 (vigor 1900-01-01). The amount collected cannot exceed the total collected on imports from most-favoured-nation third countries, unless the Council derogates. -/
def art240_n5_cap (amount mfnTotal : Int) (councilDerogates : Bool) : Int :=
  if councilDerogates then amount else min amount mfnTotal

theorem art240_customs_never_reduced (levy c : Int) : levy ≤ art240_n3b_adjust true levy c := by
  unfold art240_n3b_adjust
  by_cases h : c < 0 <;> simp [h] <;> omega

/-! ## Article 242 -/

/-- Kinds of expenditure of art. 242. -/
inductive Expenditure242 | compensatoryAmount | internalIntervention | exportRefundThirdCountries | exportRefundOtherMemberStates
  deriving DecidableEq, Repr

/-- Payer. -/
inductive Payer | community | portugal
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 242 n.º 1 (vigor 1900-01-01). Compensatory amounts granted are financed by the Community through the EAGGF Guarantee Section. n.º 2: for the products of art. 259, intervention and refunds remain national until the end of the 1st stage; from the 2nd stage the Community pays intervention and refunds to third countries (refunds towards other member states: the text says nothing, `none`). -/
def art242_payer (what : Expenditure242) (stage : Nat) (productOfArt259 : Bool) : Option Payer :=
  match what with
  | .compensatoryAmount => some .community
  | .internalIntervention | .exportRefundThirdCountries =>
    if productOfArt259 then (if stage ≤ 1 then some .portugal else some .community) else none
  | .exportRefundOtherMemberStates => if productOfArt259 && decide (stage ≤ 1) then some .portugal else none

/-! ## Article 243 -/

/-- A dismantling schedule: from each date, the percentage (milli-percent) of the base duty (or of the initial gap). -/
abbrev Schedule := List (Date × Int)

/-- Level in force on `t`: the last entry whose date has been reached, else the base (100 %). -/
def levelAt (s : Schedule) (t : Date) : Int :=
  s.foldl (fun acc e => if e.1 ≤ t then e.2 else acc) 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) a). Community duties on Portuguese products: from 1986-03-01, 85,7 %, ... 14,2 %, abolished 1992-01-01. -/
def ecOnPT : Schedule :=
  [(D 1986 3 1, 85700), (D 1987 1 1, 71400), (D 1988 1 1, 57100), (D 1989 1 1, 42800), (D 1990 1 1, 28500),
   (D 1991 1 1, 14200), (D 1992 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) a). Orchids, anthuriums, strelitzias, proteas (ex 06.03 A) and tomato preparations (20.02 C): 5 cuts of 20 %. -/
def ecOnPTSpecial : Schedule :=
  [(D 1986 3 1, 80000), (D 1987 1 1, 60000), (D 1988 1 1, 40000), (D 1989 1 1, 20000), (D 1990 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) b). Portuguese duties on products of the Community: 87,5 % ... 12,5 %, abolished 1993-01-01. -/
def ptOnEC : Schedule :=
  [(D 1986 3 1, 87500), (D 1987 1 1, 75000), (D 1988 1 1, 62500), (D 1989 1 1, 50000), (D 1990 1 1, 37500),
   (D 1991 1 1, 25000), (D 1992 1 1, 12500), (D 1993 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) c). Oilseeds, oil fruits and derivatives (Regulation 136/66/CEE) except vegetable oils other than olive oil for human consumption: 90,9 % ... 9 %, abolished 1996-01-01. -/
def oilseedSchedule : Schedule :=
  [(D 1986 3 1, 90900), (D 1987 1 1, 81800), (D 1988 1 1, 72700), (D 1989 1 1, 63600), (D 1990 1 1, 54500),
   (D 1991 1 1, 45400), (D 1992 1 1, 36300), (D 1993 1 1, 27200), (D 1994 1 1, 18100), (D 1995 1 1, 9000),
   (D 1996 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) d). Vegetable oils other than olive oil for human consumption: base duties unchanged during the controls of art. 292, then 83,3 % ... 16,5 % from 1991, abolished 1996-01-01. -/
def vegOilSchedule : Schedule :=
  [(D 1991 1 1, 83300), (D 1992 1 1, 66600), (D 1993 1 1, 49900), (D 1994 1 1, 33200), (D 1995 1 1, 16500),
   (D 1996 1 1, 0)]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) a). Duty applied by the Community to a Portuguese product (milli-percent; integer division, rounding unspecified). -/
def art243_n1a_duty (special : Bool) (baseDuty : Rate) (t : Date) : Rate :=
  baseDuty * levelAt (if special then ecOnPTSpecial else ecOnPT) t / 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) b). Duty applied by Portugal to a product of the Community. -/
def art243_n1b_duty (baseDuty : Rate) (t : Date) : Rate := baseDuty * levelAt ptOnEC t / 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) c). Duty between the Community and Portugal on oilseeds and derivatives. -/
def art243_n1c_duty (baseDuty : Rate) (t : Date) : Rate := baseDuty * levelAt oilseedSchedule t / 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 1 (vigor 1900-01-01) d). Duty between the Community and Portugal on vegetable oils other than olive oil for human consumption. -/
def art243_n1d_duty (baseDuty : Rate) (t : Date) : Rate := baseDuty * levelAt vegOilSchedule t / 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 2 (vigor 1900-01-01) a). Base duty within 15 % of the Common Customs Tariff duty: the CCT duty applies. -/
def withinFifteenPercent (base cct : Int) : Bool := decide (iabs (base - cct) * 100 ≤ 15 * cct)

/-- Dates of the 8 equal fractions (the 8th is 1993-01-01). -/
def art243_n2a_dates : List Date :=
  [D 1986 3 1, D 1987 1 1, D 1988 1 1, D 1989 1 1, D 1990 1 1, D 1991 1 1, D 1992 1 1]

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 2 (vigor 1900-01-01) a). Number of 12,5 % fractions applied by `t` (0 to 7). -/
def art243_n2a_fractions (t : Date) : Nat := (art243_n2a_dates.filter (fun d => decide (d ≤ t))).length

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 2 (vigor 1900-01-01) a). Portuguese duty towards third countries from 1986-03-01. Products of annex XX or with a base duty above the CCT: CCT if within 15 %, else the gap is cut in 8 equal fractions of 12,5 % (7 dates and full CCT from 1993-01-01). Other products: CCT from 1986-03-01. Before that, the base duty. -/
def art243_n2a_duty (annexXX : Bool) (base cct : Int) (t : Date) : Int :=
  if t < D 1986 3 1 then base
  else if !(annexXX || decide (cct < base)) then cct
  else if D 1993 1 1 ≤ t then cct
  else if withinFifteenPercent base cct then cct
  else base - (base - cct) * (art243_n2a_fractions t : Int) / 8

/-- Shared rule of n.º 2 b) and c): gap cut following a schedule, CCT if within 15 %, base duty before the start. -/
def art243_n2_scheduled (s : Schedule) (start : Date) (base cct : Int) (t : Date) : Int :=
  if t < start then base
  else if withinFifteenPercent base cct then cct
  else cct + (base - cct) * levelAt s t / 100000

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 2 (vigor 1900-01-01) b). Oilseeds and derivatives: the gap with the CCT is reduced to 90,9 % ... 9 % of the initial gap; CCT fully from 1996-01-01. -/
def art243_n2b_duty (base cct : Int) (t : Date) : Int := art243_n2_scheduled oilseedSchedule (D 1986 3 1) base cct t

/-- Source: RAR 22/1985 [anexo] art. 243 n.º 2 (vigor 1900-01-01) c). Vegetable oils other than olive oil for human consumption: base duty during the controls, then the gap is reduced to 83,3 % ... 16,5 % from 1991-01-01; CCT fully from 1996-01-01. -/
def art243_n2c_duty (base cct : Int) (t : Date) : Int := art243_n2_scheduled vegOilSchedule (D 1991 1 1) base cct t

/-- Generic monotonicity: a schedule whose levels never increase (and are at most the starting level) gives a level that
never increases with the date. -/
theorem foldl_level_anti (s : Schedule) (t t' : Date) (h : t ≤ t') :
    ∀ (acc acc' : Int), acc' ≤ acc → (∀ e ∈ s, e.2 ≤ acc) → s.Pairwise (fun a b => b.2 ≤ a.2) →
      s.foldl (fun a e => if e.1 ≤ t' then e.2 else a) acc' ≤ s.foldl (fun a e => if e.1 ≤ t then e.2 else a) acc := by
  induction s with
  | nil => intro acc acc' h1 _ _; simpa using h1
  | cons e rest ih =>
    intro acc acc' h1 h2 h3
    simp only [List.foldl_cons]
    have he : e.2 ≤ acc := h2 e (List.mem_cons_self ..)
    have hp := List.pairwise_cons.mp h3
    have h2' : ∀ x ∈ rest, x.2 ≤ acc := fun x hx => h2 x (List.mem_cons_of_mem _ hx)
    by_cases c : e.1 ≤ t
    · have c' : e.1 ≤ t' := by
        have : e.1.key ≤ t.key := c
        have h' : t.key ≤ t'.key := h
        exact Nat.le_trans this h'
      simp only [c, c', if_true]
      exact ih _ _ (Int.le_refl _) (fun x hx => hp.1 x hx) hp.2
    · simp only [c, if_false]
      by_cases c' : e.1 ≤ t'
      · simp only [c', if_true]
        exact ih _ _ he h2' hp.2
      · simp only [c', if_false]
        exact ih _ _ h1 h2' hp.2

theorem levelAt_anti (s : Schedule) (hs : s.Pairwise (fun a b => b.2 ≤ a.2)) (h0 : ∀ e ∈ s, e.2 ≤ 100000)
    (t t' : Date) (h : t ≤ t') : levelAt s t' ≤ levelAt s t :=
  foldl_level_anti s t t' h 100000 100000 (Int.le_refl _) h0 hs

theorem ecOnPT_antitone (t t' : Date) (h : t ≤ t') : levelAt ecOnPT t' ≤ levelAt ecOnPT t :=
  levelAt_anti _ (by decide) (by decide) t t' h

theorem ptOnEC_antitone (t t' : Date) (h : t ≤ t') : levelAt ptOnEC t' ≤ levelAt ptOnEC t :=
  levelAt_anti _ (by decide) (by decide) t t' h

theorem oilseed_antitone (t t' : Date) (h : t ≤ t') : levelAt oilseedSchedule t' ≤ levelAt oilseedSchedule t :=
  levelAt_anti _ (by decide) (by decide) t t' h

theorem vegOil_antitone (t t' : Date) (h : t ≤ t') : levelAt vegOilSchedule t' ≤ levelAt vegOilSchedule t :=
  levelAt_anti _ (by decide) (by decide) t t' h

/-- At every date Portuguese duties on Community goods are at least the Community's duties on Portuguese goods. -/
theorem ptOnEC_slower (t : Date) : levelAt ecOnPT t ≤ levelAt ptOnEC t := by
  simp only [levelAt, ecOnPT, ptOnEC, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd]
  (repeat' split) <;> omega

/-- The special products (5 cuts of 20 %) are freed faster than the general ones. -/
theorem special_faster (t : Date) : levelAt ecOnPTSpecial t ≤ levelAt ecOnPT t := by
  simp only [levelAt, ecOnPTSpecial, ecOnPT, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd]
  (repeat' split) <;> omega

/-- Last dates: all duties are abolished from 1992 (Community, general), 1993 (Portugal), 1996 (oils, oilseeds). -/
theorem abolition_dates (t : Date) :
    (D 1992 1 1 ≤ t → levelAt ecOnPT t = 0) ∧ (D 1993 1 1 ≤ t → levelAt ptOnEC t = 0) ∧
    (D 1996 1 1 ≤ t → levelAt oilseedSchedule t = 0 ∧ levelAt vegOilSchedule t = 0) := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩
  · have h' : (D 1992 1 1).key ≤ t.key := h
    simp only [levelAt, ecOnPT, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd] at *
    (repeat' split) <;> omega
  · have h' : (D 1993 1 1).key ≤ t.key := h
    simp only [levelAt, ptOnEC, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd] at *
    (repeat' split) <;> omega
  · have h' : (D 1996 1 1).key ≤ t.key := h
    constructor
    · simp only [levelAt, oilseedSchedule, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd] at *
      (repeat' split) <;> omega
    · simp only [levelAt, vegOilSchedule, List.foldl, Date.le_iff, D_key, Nat.reduceMul, Nat.reduceAdd] at *
      (repeat' split) <;> omega

/-- The 15 % band is a cliff: on 1986-03-01, with CCT duty 10 %, a base duty of 11,5 % falls to 10 % at once while 11,501 % only
falls to 11,314 %. -/
theorem art243_n2a_cliff :
    art243_n2a_duty false 11500 10000 (D 1986 3 1) = 10000 ∧
    art243_n2a_duty false 11501 10000 (D 1986 3 1) = 11314 := by decide

/-- Products that are not in annex XX and whose base duty is not above the CCT pay the CCT from 1986-03-01. -/
theorem art243_n2a_other_products (base cct : Int) (t : Date) (h1 : D 1986 3 1 ≤ t) (h2 : base ≤ cct) :
    art243_n2a_duty false base cct t = cct := by
  unfold art243_n2a_duty
  have : ¬ t < D 1986 3 1 := by
    rw [Date.lt_iff]; rw [Date.le_iff] at h1; omega
  simp [this, h2]

/-! ## Article 244 -/

/-- Source: RAR 22/1985 [anexo] art. 244 n.º 1 (vigor 1900-01-01). From 1986-03-01 the Community regime of duties, equivalent charges and quantitative restrictions applies in Portugal (products already under a common market organisation excepted where the chapter says otherwise). -/
def art244_n1_applies (t : Date) : Bool := decide (D 1986 3 1 ≤ t)

/-- Source: RAR 22/1985 [anexo] art. 244 n.º 2 (vigor 1900-01-01). For products not under a common market organisation on 1986-03-01, equivalent charges and quantitative restrictions are abolished on that date, except those that are part of a national market organisation, only while strictly necessary to keep it, until the common organisation starts and at the latest 1995-12-31. -/
def art244_n2_chargesAbolished (t : Date) (underCommonOrganisationOn19860301 partOfNationalOrganisation strictlyNecessary : Bool)
    (commonOrganisationStart : Option Date) : Bool :=
  if underCommonOrganisationOn19860301 || decide (t < D 1986 3 1) then false
  else
    let exceptionHolds :=
      partOfNationalOrganisation && strictlyNecessary && decide (t ≤ D 1995 12 31) &&
        (match commonOrganisationStart with
         | none => true
         | some s => decide (t < s))
    !exceptionHolds

/-- Source: RAR 22/1985 [anexo] art. 244 n.º 3 (vigor 1900-01-01). From 1986-03-01 Portugal applies the nomenclature of the Common Customs Tariff. -/
def art244_n3_nomenclatureApplies (t : Date) : Bool := decide (D 1986 3 1 ≤ t)

/-- After 1995-12-31 the exception for national organisations is over, whatever the other facts. -/
theorem art244_n2_no_exception_after_1995 (t : Date) (p s : Bool) (c : Option Date)
    (ht : D 1995 12 31 < t) (h86 : D 1986 3 1 ≤ t) :
    art244_n2_chargesAbolished t false p s c = true := by
  unfold art244_n2_chargesAbolished
  have h1 : ¬ t < D 1986 3 1 := by rw [Date.lt_iff]; rw [Date.le_iff] at h86; omega
  have h2 : ¬ t ≤ D 1995 12 31 := by rw [Date.le_iff]; rw [Date.lt_iff] at ht; omega
  simp [h1, h2]

/-! ## Article 245 -/

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 1 (vigor 1900-01-01). Until 1992-12-31 Portugal may apply quantitative restrictions to imports of the products of annex XXI from third countries. -/
def art245_n1_mayRestrict (t : Date) (productOfAnnexXXI : Bool) : Bool := productOfAnnexXXI && decide (t ≤ D 1992 12 31)

/-- Average of three yearly figures (integer division; the text does not round). -/
def avg3 (a b c : Nat) : Nat := (a + b + c) / 3

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 2 (vigor 1900-01-01) b). Initial quota of 1986: 3 % of the average yearly Portuguese production of the last 3 years with statistics, or the average imports of those years if higher. -/
def art245_initialQuota (production imports : Nat × Nat × Nat) : Nat :=
  max (avg3 production.1 production.2.1 production.2.2 * 3 / 100) (avg3 imports.1 imports.2.1 imports.2.2)

/-- How a quota is expressed. -/
inductive QuotaKind | value | volume
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 3 (vigor 1900-01-01). Minimum yearly increase: 20 % for quotas in value, 15 % for quotas in volume. -/
def art245_minIncreasePercent : QuotaKind → Nat
  | .value => 20
  | .volume => 15

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 3 (vigor 1900-01-01). The next quota is acceptable if it is at least the previous total plus the minimum increase (compounding). -/
def art245_increaseOk (k : QuotaKind) (prev next : Nat) : Bool :=
  decide (prev * (100 + art245_minIncreasePercent k) ≤ next * 100)

/-- Smallest quota allowed after `n` yearly increases (rounded up to the unit). -/
def art245_minQuota (k : QuotaKind) (q0 : Nat) : Nat → Nat
  | 0 => q0
  | n + 1 => (art245_minQuota k q0 n * (100 + art245_minIncreasePercent k) + 99) / 100

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 4 (vigor 1900-01-01). If imports of two consecutive years are each below 90 % of the open annual quota, the restrictions are abolished. -/
def art245_n4_abolished (imports1 quota1 imports2 quota2 : Nat) : Bool :=
  decide (imports1 * 10 < quota1 * 9) && decide (imports2 * 10 < quota2 * 9)

/-- Source: RAR 22/1985 [anexo] art. 245 n.º 5 (vigor 1900-01-01). Quota for 1986-03-01 to 1986-12-31: the initial quota less one sixth. -/
def art245_n5_quota1986 (initial : Nat) : Nat := initial - initial / 6

/-- The quota cannot stall: each compounded minimum is strictly above the previous one when the quota is positive. -/
theorem art245_minQuota_grows (k : QuotaKind) (q0 n : Nat) (h : 0 < q0) :
    art245_minQuota k q0 n < art245_minQuota k q0 (n + 1) := by
  have key : ∀ q, 0 < q → q < (q * (100 + art245_minIncreasePercent k) + 99) / 100 := by
    intro q hq
    cases k <;> simp [art245_minIncreasePercent] <;> omega
  have pos : ∀ m, 0 < art245_minQuota k q0 m := by
    intro m
    induction m with
    | zero => simpa [art245_minQuota] using h
    | succ m ih => exact Nat.lt_trans ih (key _ ih)
  exact key _ (pos n)

/-- Two readings of the 1987 increase for a quota in value: from the initial quota (reading A) or from the 1986 quota
reduced by n.º 5 (reading B). With an initial quota of 600 the minimum for 1987 is 720 under A and 600 under B (no net growth over
the initial quota). -/
theorem art245_leituras_1987 :
    (art245_minQuota .value 600 1 = 720) ∧ (art245_minQuota .value (art245_n5_quota1986 600) 1 = 600) := by decide

/-! ## Article 246 -/

/-- Source: RAR 22/1985 [anexo] art. 246 n.º 2 (vigor 1900-01-01) a). Level of Community aid in Portugal from 1986-03-01: based on the national aid of a representative period, not above the Community aid of that date; none if no similar aid existed. -/
def art246_initialLevel (hadNationalAid : Bool) (representativeNationalAid communityAid : Nat) : Nat :=
  if hadNationalAid then min representativeNationalAid communityAid else 0

/-- Source: RAR 22/1985 [anexo] art. 246 n.º 2 (vigor 1900-01-01) b). First campaign: either 1/7 of the Community aid for the following campaign, or the gap to it closed by 1/7. -/
def art246_firstCampaign (introduceAtSeventh : Bool) (current community : Int) : Int :=
  if introduceAtSeventh then community / 7 else approxStep 1 current community

/-- Source: RAR 22/1985 [anexo] art. 246 n.º 2 (vigor 1900-01-01) c). Campaigns 2 to 6: the gap to the Community aid closed by 1/6, 1/5, 1/4, 1/3, 1/2; d) from the 7th campaign the Community level applies in full. -/
def art246_campaign (k : Nat) (current community : Int) : Int :=
  if 7 ≤ k then community else approxStep k current community

/-- When no national aid existed (starting at 0), the two options of b) coincide. -/
theorem art246_options_coincide (c : Int) : art246_firstCampaign true 0 c = art246_firstCampaign false 0 c := by
  simp [art246_firstCampaign, approxStep]

/-- If the Portuguese aid is not above the Community one, option "gap by 1/7" is at least as favourable as "1/7 of the Community aid". -/
theorem art246_second_option_at_least (p c : Int) (h : p ≤ c) (h0 : 0 ≤ p) :
    art246_firstCampaign true p c ≤ art246_firstCampaign false p c := by
  unfold art246_firstCampaign approxStep
  simp
  omega

/-! ## Article 248 -/

/-- Source: RAR 22/1985 [anexo] art. 248 n.º 1 (vigor 1900-01-01). Portugal may be authorised, in justified exceptional cases and at its own budget's expense, to reintroduce temporary production aids granted under the previous national regime whose removal before accession caused serious consequences on production. n.º 2: only transitionally (by the end of the transitional measures), in principle degressive. -/
def art248_mayReintroduce (exceptionalAndJustified grantedUnderPreviousRegime removalCausedSeriousConsequences
    councilAuthorised atPortugueseBudgetExpense : Bool) (t transitionalMeasuresEnd : Date) : Bool :=
  exceptionalAndJustified && grantedUnderPreviousRegime && removalCausedSeriousConsequences && councilAuthorised &&
    atPortugueseBudgetExpense && decide (t ≤ transitionalMeasuresEnd)

/-! ## Article 249 -/

/-- Source: RAR 22/1985 [anexo] art. 249 n.º 1 (vigor 1900-01-01). The complementary trade mechanism (MCT) applies from 1986-03-01 until 1995-12-31. -/
def art249_mctApplies (t : Date) : Bool := decide (D 1986 3 1 ≤ t ∧ t ≤ D 1995 12 31)

/-- Source: RAR 22/1985 [anexo] art. 249 n.º 2 (vigor 1900-01-01). The list of annex XXII may be completed during the first 3 years after accession (taken to end on the third anniversary). -/
def art249_listMayBeCompleted (accession t : Date) : Bool := decide (accession ≤ t ∧ t ≤ addMonths accession 36)

/-- The MCT period coincides with the last day on which art. 244 n.º 2 allows a national organisation to keep its charges. -/
theorem art249_mct_matches_244 (t : Date) (h : art249_mctApplies t = true) : t ≤ D 1995 12 31 := by
  simp only [art249_mctApplies, decide_eq_true_eq] at h
  exact h.2

/-! ## Article 250 -/

/-- Source: RAR 22/1985 [anexo] art. 250 n.º 4 (vigor 1900-01-01). The ad hoc committee delivers its opinion by a majority of 54 votes (weights given by art. 148 n.º 2 of the Treaty, not in this text; the chairman does not vote). -/
def art250_opinionAdopted (votesInFavour : Nat) : Bool := decide (54 ≤ votesInFavour)

/-- Result of the procedure of n.º 5. -/
inductive Outcome250 | commissionAppliesNow | councilMeasures | commissionAppliesProposal | noMeasures | pending
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 250 n.º 5 (vigor 1900-01-01). The Commission applies its measures at once if they conform to the committee's opinion; otherwise, or without opinion, it refers to the Council, which approves by qualified majority; if one month after referral the Council has not approved, the Commission adopts the proposal, unless the Council has pronounced by simple majority against it. -/
def art250_n5_outcome (opinionGiven conformsToOpinion councilApprovedByQualifiedMajority councilAgainstBySimpleMajority : Bool)
    (referral today : Date) : Outcome250 :=
  if opinionGiven && conformsToOpinion then .commissionAppliesNow
  else if councilApprovedByQualifiedMajority then .councilMeasures
  else if decide (addMonths referral 1 < today) then
    (if councilAgainstBySimpleMajority then .noMeasures else .commissionAppliesProposal)
  else .pending

/-- Silence of the Council lets the Commission act once the month has passed. -/
theorem art250_n5_silence (referral today : Date) (h : addMonths referral 1 < today) :
    art250_n5_outcome false false false false referral today = .commissionAppliesProposal := by
  simp [art250_n5_outcome, h]

/-! ## Article 252 -/

/-- Source: RAR 22/1985 [anexo] art. 252 n.º 1 (vigor 1900-01-01). Safeguard decisions of the Commission are open when imports increased significantly and the indicative import limit of the marketing season (or part of it) has been reached or exceeded. -/
def art252_n1_commissionMayDecide (significantIncrease limitReachedOrExceeded : Bool) : Bool :=
  significantIncrease && limitReachedOrExceeded

/-- Source: RAR 22/1985 [anexo] art. 252 n.º 2 (vigor 1900-01-01). In a serious market disturbance a member state may take precautionary measures itself if the Commission has not decided within 24 hours of the request (`now`, `decisionAt` are hours since receipt). -/
def art252_n2_stateMayAct (seriousDisturbance : Bool) (now : Nat) (decisionAt : Option Nat) : Bool :=
  seriousDisturbance && decide (24 < now) &&
    (match decisionAt with
     | none => true
     | some h => decide (24 < h))

/-- Source: RAR 22/1985 [anexo] art. 252 n.º 2 (vigor 1900-01-01). The state's measures stay applicable until the Commission has decided. -/
def art252_n2_measuresRemain (now : Nat) (decisionAt : Option Nat) : Bool :=
  match decisionAt with
  | none => true
  | some h => decide (now < h)

/-- Source: RAR 22/1985 [anexo] art. 252 n.º 4 (vigor 1900-01-01). Treatment (higher is more favourable) of products from Portugal or the present Community must not be less favourable than that of most-favoured-nation third-country products. -/
def art252_n4_ok (treatmentOfPortugueseOrCommunity treatmentOfMfnThirdCountries : Nat) : Bool :=
  decide (treatmentOfMfnThirdCountries ≤ treatmentOfPortugueseOrCommunity)

/-- A state cannot act on its own during the first 24 hours. -/
theorem art252_n2_not_before_24 (s : Bool) (now : Nat) (d : Option Nat) (h : now ≤ 24) :
    art252_n2_stateMayAct s now d = false := by
  simp [art252_n2_stateMayAct]
  omega

end Law.Acts.RAR_22_1985.P005
