import Law.Common
import Law.Saude.Medicamento

/-!
# DL 48-A/2010 (regime geral das comparticipações do Estado no preço dos medicamentos), batch 007

All text read from `data/dre.sqlite3`, acts `DL 48-A/2010` and, for art. 30, `DL 97/2015`.

## Articles formalized
* `anexo` art. 19 (vigor 2010-10-02, wording of DL 106-A/2010): the special co-payment regime for
  low-income pensioners. n.º 1: income ceiling of 14 × the higher of the previous year's RMMG and the
  current IAS, and the +5 % (escalão A) / +15 % (escalões B, C, D) increase; n.º 2: 95 % for every
  escalão when the PVP is at or below the fifth lowest price of the homogeneous group; n.º 3: proof of
  the status; n.º 4: income = household income / number of members; n.º 5: cancellation when the proof
  fails; n.º 6: 24-month loss after proven abuse; n.ºs 7–8: homogeneous group and "generic on the
  market". DL 97/2015 art. 40 b) revoked the general regime of anexo I, but its art. 39 n.º 3 kept
  this special regime «em vigor até à sua substituição nos termos previstos no presente
  decreto-lei». (The DB note on art. 19 cites art. 39 n.º 2 for this; n.º 2 is about regulations.)
  The DB gives arts. 39 and 40 as revoked by DL 118/2026 since 2026-07-01, but still shows art. 19
  as in force, so it is formalized as live. What DL 118/2026 did to it was not checked: its text is
  not in the DB.
* `anexo` art. 30 (vigor 2014-08-26, wording of Lei 51/2014). n.º 1, in force in the DB: offence
  and coima frame (min 2 000 €; max = the lower of 15 % of turnover and 180 000 €). n.ºs 2 and 4,
  revoked from 2015-07-01: attempt and negligence, split of the proceeds 60 % State / 40 %
  INFARMED. The DB shows the whole article as in force, but DL 97/2015 art. 40 b) revoked the
  regime of anexo I «com exceção do n.º 1 do seu artigo 30.º e dos seus artigos 30.º-A e 30.º-B».
  DL 97/2015 has the same two rules (art. 32 n.º 3, art. 33 n.º 7), which the DB gives as revoked
  from 2026-07-01; `provisionInForce` says which act has them in force on each day.
* DL 97/2015 art. 33 n.º 3, only for the coima of art. 30 n.º 1: both limits halved for negligence.
* `anexo` art. 30-A (vigor 2014-08-26): which turnover counts (previous exercise, as declared for
  IRS/IRC; accounts for IRC-exempt legal persons; second previous exercise when the declaration is not
  yet available by the end of the hearing period; only the fixed limits for short periods and the
  first exercise).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). RMMG and IAS are parameters; the base
  co-payment rate of each escalão is a parameter (it is not set in art. 19; the article that set it in
  anexo I is revoked in the DB).
* n.º 4 per-capita income is compared exactly: `household ≤ ceiling × members` (no rounding).
* "15 % do volume de negócios" is compared exactly: `100 × coima ≤ 15 × turnover`.
* n.º 2 is read as *replacing* the n.º 1 rate ("é de 95 % para o conjunto dos escalões") for the cheap
  medicines it covers.
* Judgment facts (proof accepted, abuse proven, conduct facts) are `Bool` inputs.
* The day given to `provisionInForce` is the one whose law applies; the module does not choose
  between the day of the facts and a later one. `none` means that the DB has no special rule in
  force, not that there is none: DL 118/2026 may have one. The general rules stay in force
  (DL 433/1982 [corpo]): art. 8 n.º 1, «Só é punível o facto praticado com dolo ou, nos casos
  especialmente previstos na lei, com negligência», and art. 13 n.º 1, «A tentativa só pode ser
  punida quando a lei expressamente o determinar».
* DL 97/2015 is read in the only wording that the DB has, the last before its revocation.

## Findings
* `art30_frame_inverted`, `art30_frame_empty_iff`: art. 30 n.º 1 sets a «coima entre (euro) 2 000
  e 15 % do volume de negócios do responsável ou (euro) 180 000, consoante o que for inferior».
  Whenever 15 % of the turnover is below 2 000 € (turnover below 13 333,34 €; in particular zero
  turnover in the previous exercise), the maximum is below the minimum and the written frame is
  empty. Art. 30-A n.º 4 falls back to the fixed limits only for a short period or the first
  exercise, so it does not cover this case. «Consoante o que for inferior» is read as choosing the
  maximum only, since the minimum is stated apart. Whether this is still a defect depends on what
  art. 30 n.º 1 punishes today. The duty it names, that of art. 13, was revoked; DL 97/2015
  art. 32 n.º 2 a) moved the reference to «n.os 1, 2 e 4 do artigo 17.º», and the DB gives both
  that art. 32 and that art. 17 as revoked by DL 118/2026 since 2026-07-01. If DL 118/2026 kept
  art. 30 n.º 1 for a duty in force, the defect stands; if it revoked or replaced it, the frame no
  longer applies to new facts. The text of DL 118/2026 is not in the DB, so this is still to be
  checked.

## Notes (not findings)
* Art. 30 n.º 1 defines the offence by reference to «n.º 1 do artigo 13.º» and to «qualquer
  infração ao disposto nesse artigo». The DB shows anexo art. 13 revoked by DL 97/2015 art. 40
  from 2015-07-01; alínea b) of that article kept art. 30 n.º 1 and arts. 30-A and 30-B, and from
  then until 2026-06-30 the reference was read as one to DL 97/2015 art. 17. Formalized as
  written, with the conduct facts as inputs.
* DL 97/2015 art. 33 n.º 3 halves the minimum too («os montantes mínimos e máximos»). DL 433/1982
  art. 17 n.º 4, the general rule, limits only the maximum for negligence.
* `art30A_first_exercise_wider`: a first-exercise (or short-period) infringer faces the 180 000 € cap,
  while an established infringer with turnover below 1 200 000 € faces a lower one. Policy choice.
* Art. 30-A n.º 3 has no fallback if the second previous exercise has no declaration either (e.g. an
  offence in the second exercise before the first declaration exists); modelled as `unresolved`.
* `art19_n2_lowers_rate_iff`: n.º 2 lowers the rate below the n.º 1 rate exactly when base + increase
  exceeds 95 %; whether that happens depends on base rates set outside art. 19.
* Art. 19 n.º 9 (quarterly update of the fifth lowest price by INFARMED) is procedural; the price is an input.

## Left out
Art. 19 n.º 3 portaria details; art. 30 n.ºs 3 and 5 (competence, autos de notícia), revoked from
2015-07-01 like n.ºs 2 and 4; DL 97/2015 art. 33 n.º 4 (attempt: coima «especialmente atenuada»);
the general rule gives its frame, DL 433/1982 art. 18 n.º 3: «Quando houver lugar à atenuação
especial da punição por contra-ordenação, os limites máximo e mínimo da coima são reduzidos para
metade».
-/

namespace Law.Acts.DL_48_A_2010.P007

open Law

/-! ## Art. 19 — special regime for pensioners -/

inductive Escalao | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 1 (vigor 2010-10-02). Income ceiling: 14 × the previous
year's RMMG, or 14 × the IAS in force when the IAS exceeds that amount. -/
def incomeCeiling (rmmgPrevYear ias : Cents) : Cents :=
  14 * (if ias > rmmgPrevYear then ias else rmmgPrevYear)

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 4 (vigor 2010-10-02). Per-capita income (household
income ÷ members) does not exceed the ceiling; compared exactly. -/
def incomeWithinCeiling (rmmgPrevYear ias household : Cents) (members : Nat) : Prop :=
  0 < members ∧ household ≤ incomeCeiling rmmgPrevYear ias * (members : Int)

instance (r i h : Cents) (m : Nat) : Decidable (incomeWithinCeiling r i h m) := by
  unfold incomeWithinCeiling; exact inferInstance

structure Pensioner where
  isPensioner : Bool
  household : Cents
  members : Nat
  /-- n.º 3: status proved by a document of the competent official services -/
  proofAccepted : Bool
  /-- n.º 6: date on which a proven abuse became known, if any -/
  abuseKnown : Option Date

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 6 (vigor 2010-10-02). Proven abuse: the benefit is lost for
24 months after the fact becomes known. -/
def abuseBanActive (p : Pensioner) (today : Date) : Bool :=
  match p.abuseKnown with
  | none => false
  | some k => decide (k ≤ today) && decide (today < Law.Saude.Medicamento.addMonths k 24)

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 1 (vigor 2010-10-02). Eligibility for the special regime,
with the proof of n.º 3, the cancellation of n.º 5 (proof fails ⇒ benefit cancelled) and the ban of n.º 6. -/
def eligible (rmmgPrevYear ias : Cents) (p : Pensioner) (today : Date) : Bool :=
  p.isPensioner && decide (incomeWithinCeiling rmmgPrevYear ias p.household p.members)
    && p.proofAccepted && !abuseBanActive p today

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 1 (vigor 2010-10-02). Increase: +5 % for escalão A,
+15 % for escalões B, C and D (milli-percent). -/
def increase : Escalao → Rate
  | .A => 5000
  | _ => 15000

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 7 (vigor 2010-10-02). Homogeneous group: same composition,
pharmaceutical form, dosage and route, with at least one generic on the market. -/
structure HomogeneousGroup where
  sameCompositionFormDosageRoute : Bool
  genericsOnMarket : Nat

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 8 (vigor 2010-10-02). A generic is "on the market" if it has
effective sales or, per the holder's notice, its marketing starts by the date INFARMED draws up the lists. -/
def genericOnMarket (effectiveSales : Bool) (notifiedStart : Option Date) (listDate : Date) : Bool :=
  effectiveSales || match notifiedStart with
    | some s => decide (s ≤ listDate)
    | none => false

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 7 (vigor 2010-10-02). -/
def HomogeneousGroup.valid (g : HomogeneousGroup) : Bool :=
  g.sameCompositionFormDosageRoute && decide (0 < g.genericsOnMarket)

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 2 (vigor 2010-10-02). The 95 % rate for all escalões. -/
def cheapRate : Rate := 95000

/-- Source: DL 48-A/2010 [anexo] art. 19 n.º 2 (vigor 2010-10-02). Applies when the medicine is in a
homogeneous group and its PVP is ≤ the fifth lowest price of that group. -/
def cheapMedicine (g : HomogeneousGroup) (pvp fifthLowest : Cents) : Bool :=
  g.valid && decide (pvp ≤ fifthLowest)

/-- Source: DL 48-A/2010 [anexo] art. 19 n.ºs 1–2 (vigor 2010-10-02). State co-payment rate for a
pensioner: base rate of the escalão, plus the n.º 1 increase if eligible, replaced by 95 % under n.º 2. -/
def stateRate (base : Escalao → Rate) (isEligible : Bool) (e : Escalao) (cheap : Bool) : Rate :=
  if !isEligible then base e
  else if cheap then cheapRate
  else base e + increase e

/-- An eligible pensioner never gets less than the escalão base under n.º 1. -/
theorem art19_n1_not_below_base (base : Escalao → Rate) (e : Escalao) :
    base e ≤ stateRate base true e false := by
  cases e <;> simp [stateRate, increase] <;> ((try simp only [Rate] at *); omega)

/-- n.º 2 lowers the rate below the n.º 1 rate exactly when base + increase exceeds 95 %. -/
theorem art19_n2_lowers_rate_iff (base : Escalao → Rate) (e : Escalao) :
    stateRate base true e true < stateRate base true e false ↔ 95000 < base e + increase e := by
  simp [stateRate, cheapRate]

/-- The ceiling is never below 14 × the previous year's RMMG. -/
theorem art19_ceiling_ge_rmmg (r i : Cents) : 14 * r ≤ incomeCeiling r i := by
  unfold incomeCeiling; split <;> ((try simp only [Cents] at *); omega)

/-- A larger household with the same total income is more likely eligible (per-capita reading). -/
theorem art19_more_members_helps (r i h : Cents) (m m' : Nat) (hm : m ≤ m') (hr : 0 ≤ r) :
    incomeWithinCeiling r i h m → incomeWithinCeiling r i h m' := by
  unfold incomeWithinCeiling
  intro ⟨h0, h1⟩
  have hc : 0 ≤ incomeCeiling r i := by unfold incomeCeiling; split <;> ((try simp only [Cents] at *); omega)
  refine ⟨by ((try simp only [Cents] at *); omega), ?_⟩
  have : incomeCeiling r i * (m : Int) ≤ incomeCeiling r i * (m' : Int) :=
    Int.mul_le_mul_of_nonneg_left (by ((try simp only [Cents] at *); omega)) hc
  ((try simp only [Cents] at *); omega)

/-- The abuse ban lasts exactly 24 months: active the day the abuse is known, over on the day 24 months later. -/
example : abuseBanActive ⟨true, 0, 1, true, some ⟨2024, 3, 15⟩⟩ ⟨2024, 3, 15⟩ = true := by decide
example : abuseBanActive ⟨true, 0, 1, true, some ⟨2024, 3, 15⟩⟩ ⟨2026, 3, 14⟩ = true := by decide
example : abuseBanActive ⟨true, 0, 1, true, some ⟨2024, 3, 15⟩⟩ ⟨2026, 3, 15⟩ = false := by decide

/-! ## Art. 30 — offence and coima frame -/

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 1 (vigor 2014-08-26). Minimum coima, 2 000 €. -/
def coimaMin : Cents := 200000

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 1 (vigor 2014-08-26). Absolute cap, 180 000 €. -/
def coimaCap : Cents := 18000000

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 1 (vigor 2014-08-26). Turnover share for the maximum, 15 %. -/
def turnoverShare : Rate := 15000

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 1 (vigor 2014-08-26). The conduct only: effective
marketing of some presentation not started on the date notified under art. 13 n.º 1, or any other
breach of art. 13.

Intent and negligence are governed by art. 30 n.º 2, then by DL 97/2015 art. 32 n.º 3, and by
DL 433/1982 art. 8 n.º 1. -/
def offence (notStartedOnNotifiedDate otherArt13Breach : Bool) : Bool :=
  notStartedOnNotifiedDate || otherArt13Breach

/-- The act that has the rules of art. 30 n.ºs 2 and 4. -/
inductive Provision
  /-- art. 30 n.ºs 2 and 4 themselves -/
  | dl48A2010
  /-- DL 97/2015 art. 32 n.º 3 and art. 33 n.º 7 -/
  | dl97of2015
  deriving DecidableEq, Repr

/-- Source: DL 97/2015 [corpo] art. 40 b) (vigor 2026-07-01). Art. 30 n.ºs 2 and 4 are revoked from
2015-07-01, and the DB gives DL 97/2015 arts. 32 and 33 as revoked from 2026-07-01: `none` from then
on. For days from 2014-08-26, when the wording of art. 30 starts. -/
def provisionInForce (day : Date) : Option Provision :=
  if day < ⟨2015, 7, 1⟩ then some .dl48A2010
  else if day < ⟨2026, 7, 1⟩ then some .dl97of2015
  else none

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 2 (vigor 2014-08-26). Revoked from 2015-07-01; then
DL 97/2015 art. 32 n.º 3. Whether attempt and negligence are punishable; `none`: no special rule in
the DB. -/
def attemptAndNegligencePunishable (day : Date) : Option Bool :=
  (provisionInForce day).map fun _ => true

/-- Which turnover art. 30-A yields. -/
inductive Turnover
  | amount (v : Cents)
  /-- art. 30-A n.º 4: only the fixed limits of art. 30 n.º 1 -/
  | limitsOnly
  /-- no rule in art. 30-A (no declaration for either previous exercise) -/
  | unresolved
  deriving DecidableEq, Repr

structure Infringer where
  /-- legal person exempt from IRC (n.º 2) -/
  ircExempt : Bool
  /-- previous exercise, as reflected in the accounts (n.º 2) -/
  accountsPrev : Cents
  /-- previous exercise, as declared for IRS/IRC, if the declaration exists by the end of the hearing period -/
  declaredPrev : Option Cents
  /-- second previous exercise, as declared (n.º 3) -/
  declaredPrev2 : Option Cents
  /-- the turnover to consider covers less than the infringer's economic year (n.º 4) -/
  shortPeriod : Bool
  /-- offence committed in the first exercise of activity (n.º 4) -/
  firstExercise : Bool

/-- Source: DL 48-A/2010 [anexo] art. 30-A n.ºs 1–4 (vigor 2014-08-26). Turnover for the art. 30 maximum. -/
def turnover (a : Infringer) : Turnover :=
  if a.firstExercise || a.shortPeriod then .limitsOnly
  else if a.ircExempt then .amount a.accountsPrev
  else match a.declaredPrev, a.declaredPrev2 with
    | some v, _ => .amount v
    | none, some v => .amount v
    | none, none => .unresolved

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 1 (vigor 2014-08-26), with art. 30-A n.º 4. A coima `c`
lies in the legal frame: at least 2 000 €, at most 180 000 €, and (when a turnover is known) at most 15 %
of it. -/
def inFrame (t : Turnover) (c : Cents) : Prop :=
  coimaMin ≤ c ∧ c ≤ coimaCap ∧
    match t with
    | .amount v => 100000 * c ≤ turnoverShare * v
    | _ => True

instance (t : Turnover) (c : Cents) : Decidable (inFrame t c) := by
  unfold inFrame; cases t <;> exact inferInstance

/-- Source: DL 97/2015 [corpo] art. 33 n.º 3 (vigor 2026-07-01). Frame for negligence, both limits
halved: `c` is in it when `2 × c` is in the frame of art. 30 n.º 1. Only for days on which
`provisionInForce` gives `dl97of2015`; the DB gives the rule as revoked from 2026-07-01. -/
def inFrameNegligenceDL97 (t : Turnover) (c : Cents) : Prop := inFrame t (2 * c)

/-- Source: DL 48-A/2010 [anexo] art. 30 n.º 4 (vigor 2014-08-26). Revoked from 2015-07-01; then
DL 97/2015 art. 33 n.º 7. Split of the proceeds (exact, in units of 10⁻⁵ cent): 60 % State, 40 %
INFARMED; `none`: no special rule in the DB. -/
def proceedsSplit (day : Date) (c : Cents) : Option (Int × Int) :=
  (provisionInForce day).map fun _ => (scaled c 60000, scaled c 40000)

/-- Some coima satisfies the written frame exactly when 15 % of the turnover reaches 2 000 €, that
is, from 13 333,34 € on; below that the maximum is below the minimum. -/
theorem art30_frame_empty_iff (v : Cents) :
    (∃ c, inFrame (.amount v) c) ↔ 20000000 ≤ 15 * v := by
  simp only [inFrame, coimaMin, coimaCap, turnoverShare]
  constructor
  · rintro ⟨c, h1, _, h3⟩; ((try simp only [Cents, Rate] at *); omega)
  · intro h; exact ⟨200000, by ((try simp only [Cents] at *); omega), by ((try simp only [Cents] at *); omega), by ((try simp only [Cents] at *); omega)⟩

/-- With zero turnover in the previous exercise (e.g. a holder that never marketed anything) the
written frame is empty. -/
theorem art30_frame_inverted : ∀ c, ¬ inFrame (.amount 0) c := by
  intro c ⟨h1, _, h3⟩
  simp only [coimaMin, turnoverShare] at *
  ((try simp only [Cents, Rate] at *); omega)

/-- The limits-only frame of art. 30-A n.º 4 is always non-empty. -/
theorem art30A_limits_only_nonempty : inFrame .limitsOnly coimaMin := by decide

/-- A first-exercise infringer can be fined up to 180 000 €, more than any established infringer with
turnover below 1 200 000 € (whose 15 % cap is lower). -/
theorem art30A_first_exercise_wider (v : Cents) (hv : v < 120000000) :
    inFrame .limitsOnly coimaCap ∧ ¬ inFrame (.amount v) coimaCap := by
  refine ⟨by decide, ?_⟩
  intro ⟨_, _, h3⟩
  simp only [coimaCap, turnoverShare] at h3
  ((try simp only [Cents, Rate] at *); omega)

/-- Above 1 200 000 € of turnover the fixed 180 000 € cap binds: the frame no longer grows. -/
theorem art30_cap_binds (v : Cents) (hv : 120000000 ≤ v) (c : Cents) :
    inFrame (.amount v) c ↔ inFrame .limitsOnly c := by
  simp only [inFrame, coimaMin, coimaCap, turnoverShare]
  constructor
  · rintro ⟨h1, h2, _⟩; exact ⟨h1, h2, trivial⟩
  · rintro ⟨h1, h2, _⟩; exact ⟨h1, h2, by ((try simp only [Cents, Rate] at *); omega)⟩

/-- For negligence under DL 97/2015, the fixed limits are 1 000 € and 90 000 €. -/
theorem negligence_limits_only_iff (c : Cents) :
    inFrameNegligenceDL97 .limitsOnly c ↔ 100000 ≤ c ∧ c ≤ 9000000 := by
  simp only [inFrameNegligenceDL97, inFrame, coimaMin, coimaCap, and_true, Cents] at *
  omega

/-- While one of the two acts has the rule, the State and INFARMED shares add up to the whole
coima. -/
theorem art30_split_total (day : Date) (c : Cents) (state infarmed : Int)
    (h : proceedsSplit day c = some (state, infarmed)) :
    state + infarmed = scaled c 100000 := by
  simp only [proceedsSplit, Option.map_eq_some_iff, Prod.mk.injEq] at h
  obtain ⟨_, _, hs, hi⟩ := h
  simp only [scaled, Cents, Rate] at *
  omega

/-- From 2026-07-01 the DB has no special rule in force on attempt, negligence or the proceeds. -/
theorem no_rule_from_july_2026 (day : Date) (c : Cents) (h : ⟨2026, 7, 1⟩ ≤ day) :
    attemptAndNegligencePunishable day = none ∧ proceedsSplit day c = none := by
  have h1 : ¬ day < ⟨2026, 7, 1⟩ := Nat.not_lt.mpr h
  have h2 : ¬ day < ⟨2015, 7, 1⟩ := fun hd => h1 (Nat.lt_trans hd (by decide))
  simp [attemptAndNegligencePunishable, proceedsSplit, provisionInForce, h1, h2]

/-- n.º 3 fallback: the second previous exercise is used only when the previous declaration is missing. -/
theorem art30A_n3_fallback (a : Infringer) (h1 : a.firstExercise = false) (h2 : a.shortPeriod = false)
    (h3 : a.ircExempt = false) (h4 : a.declaredPrev = none) :
    turnover a = match a.declaredPrev2 with | some v => .amount v | none => .unresolved := by
  simp [turnover, h1, h2, h3, h4]
  cases a.declaredPrev2 <;> rfl

end Law.Acts.DL_48_A_2010.P007
